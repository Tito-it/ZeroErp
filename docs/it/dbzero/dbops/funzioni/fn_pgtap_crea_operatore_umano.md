{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_crea_operatore_umano.md" %}
# ⚙️ Funzione `fn_pgtap_crea_operatore_umano`

```sql
CREATE FUNCTION fn_pgtap_crea_operatore_umano(p_etichetta text, p_super_admin boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_operatore_umano(p_etichetta text DEFAULT 'pgTAP'::text, p_super_admin boolean DEFAULT false)
 RETURNS TABLE(auth_user_id integer, identita_id bigint, risorsa_umana_id bigint, soggetto_ruolo_id bigint, soggetto_id uuid)
 LANGUAGE plpgsql
AS $function$
-- Scopo: dare a una fixture pgTAP un OPERATORE UMANO — persona
--   fisica, risorsa umana, utente, identita' OPERATORE ATTIVA — dal
--   percorso di produzione (le regole di anagrafiche.fn_crea_operatore,
--   dalla fixture dbops.fn_pgtap_fixture_crea_operatore, poi
--   l'attivazione dell'invito), volendo super admin.
-- Uso:
--   CREATE TEMP TABLE tmp_sa AS
--   SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('albero', true);
-- ⚠️ Nasce SENZA azienda, come in produzione: per legarlo a un
--   emittente si chiama dbops.fn_pgtap_sposta_scope_operatore.
--   Un super admin senza azienda e' il caso NORMALE (multi-emittente).
-- ⚠️ Non apre il contesto, ed esce con i vincoli IMMEDIATE.
-- ⛔ Cio' che scrive si legge in un'ISTRUZIONE SEPARATA: un JOIN
--   (o una funzione STABLE, come script.fn_is_super_admin) nella
--   stessa istruzione della chiamata vede la snapshot di PRIMA.
DECLARE
    v_cf        anagrafiche.soggetti.codice_fiscale%TYPE;
    v_user_id   anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_identita  anagrafiche.identita_digitali.id%TYPE;
    v_ru_id     anagrafiche.risorse_umane.id%TYPE;
    v_sr_id     anagrafiche.risorse_umane.soggetto_ruolo_id%TYPE;
    v_sog_id    anagrafiche.risorse_umane.soggetto_id%TYPE;
    v_qualifica config.qualifiche.id%TYPE;
BEGIN
    -- Libero ADESSO: si chiede qui, subito prima di scriverlo, e
    -- una volta sola (due chiamate prima della scrittura
    -- rispondono lo stesso numero).
    -- Coerente col cognome, il nome e il sesso scritti qui sotto
    --   (lotto L1 dell'iscrizione).
    v_cf := dbops.fn_pgtap_cf_libero('Operatore ' || p_etichetta, 'pgTAP', 'M');

    SELECT q.id INTO v_qualifica
      FROM config.qualifiche q
     WHERE q.codice_interno = 'DIPENDENTE';

    IF v_qualifica IS NULL THEN
        RAISE EXCEPTION
            'fn_pgtap_crea_operatore_umano: la qualifica DIPENDENTE non e'' a catalogo (config.qualifiche)';
    END IF;

    -- ⛔ LA FINESTRA DIFFERITA. La madre scrive il soggetto
    --   persona fisica e SOLO al passo 4 i suoi indirizzi; il guard
    --   degli indirizzi obbligatori e' DEFERRABLE, e col preambolo
    --   dei pgTAP (IMMEDIATE) scatta sul soggetto ancora nudo. Nel
    --   percorso reale la chiusura e' il COMMIT.
    SET CONSTRAINTS ALL DEFERRED;

    -- Rev 20260925-45: la madre ritorna una TABLE (si legge con FROM).
    SELECT m.auth_user_id
      INTO v_user_id
      FROM dbops.fn_pgtap_fixture_crea_operatore(
        p_cognome                     := 'Operatore ' || p_etichetta,
        p_nome                        := 'pgTAP',
        p_codice_fiscale              := v_cf,
        -- ⭐ Rev 20261009-30: l'operatore e' un privato (PR), e per un PR il
        --   sesso e' obbligatorio: la madre non ha piu' il default 'M'. Una
        --   fixture lo sceglie, e lo dice (brief-db-sesso-senza-default).
        p_sesso                       := 'M',
        -- Username ed email dal codice fiscale: libero lui,
        -- liberi loro (quindi la credenziale e' sempre NUOVA).
        p_username                    := 'pgtap_' || lower(v_cf),
        p_email                       := 'pgtap_' || lower(v_cf) || '@example.com',
        -- Una fixture non fa login: basta che non sia vuoto.
        p_password_hash               := 'pgtap-nessun-login',
        p_qualifica_id                := v_qualifica,
        p_is_super_admin              := p_super_admin,
        p_indirizzo_resid_dettaglio_id
            := dbops.fn_pgtap_crea_indirizzo_dettaglio(p_etichetta)) m;

    -- Saga completa: i guard differiti scattano QUI, su un
    -- operatore finito.
    SET CONSTRAINTS ALL IMMEDIATE;

    -- ⭐ Rev 20260925-45 — L'INVITO ACCETTATO. La madre crea la veste
    --   OPERATORE SPENTA (regola unica dell'invito, R-2); in esercizio
    --   la accende il backend al consumo del token. Il builder
    --   promette un operatore pronto a lavorare: fa lui quel passo,
    --   con la stessa scrittura, in un posto solo per tutte le fixture.
    -- Rev 20261018-64: l'accensione la fa il BB anagrafiche.fn_accendi_veste
    --   (regola del 2). La madre ha appena creato la veste: una sola.
    PERFORM anagrafiche.fn_accendi_veste(idg.id, v_user_id,
                                         ARRAY['OPERATORE']::config.ruolo_applicativo[])
       FROM anagrafiche.identita_digitali idg
      WHERE idg.auth_user_id = v_user_id
        AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
        AND NOT idg.attivo;

    -- Una sola riga per costruzione:
    -- uq_identita_digitali_auth_user_ruolo_attivo e' UNIQUE su
    -- (auth_user_id, ruolo_applicativo) WHERE attivo.
    SELECT idg.id, ru.id, ru.soggetto_ruolo_id, ru.soggetto_id
      INTO v_identita, v_ru_id, v_sr_id, v_sog_id
      FROM anagrafiche.identita_digitali idg
      JOIN anagrafiche.risorse_umane ru
        ON ru.soggetto_ruolo_id = idg.soggetto_ruolo_id
     WHERE idg.auth_user_id = v_user_id
       AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
       AND idg.attivo;

    -- ⚠️ Guard sul RISULTATO: una tupla con un NULL dentro
    --   manderebbe il chiamante a cercare il difetto tre passi piu'
    --   in la'.
    IF v_identita IS NULL THEN
        RAISE EXCEPTION
            'fn_pgtap_crea_operatore_umano: la fixture ha risposto auth_user_id = % ma non si legge nessuna identita'' OPERATORE attiva con una risorsa umana',
            v_user_id;
    END IF;

    RETURN QUERY
    SELECT v_user_id, v_identita, v_ru_id, v_sr_id, v_sog_id;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_operatore_umano(p_etichetta text, p_super_admin boolean)
IS 'Fixture pgTAP: un OPERATORE UMANO (persona fisica, risorsa umana, utente, identità OPERATORE attiva), volendo SUPER_ADMIN (secondo parametro), costruito con dbops.fn_pgtap_fixture_crea_operatore: le regole della creazione sono quelle del verbo anagrafiche.fn_crea_operatore, senza il suo permesso, e solo dove sono ammessi i dati di sviluppo. Aggiunge ciò che una fixture non sceglie bene da sé: la finestra differita (il guard degli indirizzi del soggetto è DEFERRABLE e gli indirizzi arrivano all''ultimo passo), un codice fiscale libero e lo username derivato, il sesso esplicito, un indirizzo di dettaglio. La creazione lascia la veste OPERATORE spenta, come per un invito; il builder fa il passo che in esercizio fa l''attivazione dell''invito e la accende con anagrafiche.fn_accendi_veste. Diverso da dbops.fn_pgtap_crea_emittente_operatore, che costruisce un utente TECNICO legato alla sua azienda: questo nasce SENZA azienda, come in produzione. Per legarlo a un emittente: dbops.fn_pgtap_sposta_scope_operatore. ⚠️ Non apre il contesto; esce con i vincoli IMMEDIATE. ⛔ Ciò che scrive si legge in un''istruzione SEPARATA: un JOIN o una funzione STABLE (script.fn_is_super_admin) nella stessa istruzione della chiamata vede la snapshot di prima.';
```

</div>

---
{% include-markdown "signature-core.md" %}
