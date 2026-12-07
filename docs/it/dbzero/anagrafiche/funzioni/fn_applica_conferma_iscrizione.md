# ⚙️ Funzione `fn_applica_conferma_iscrizione`

```sql
CREATE FUNCTION fn_applica_conferma_iscrizione(p_iscrizione_id bigint, p_password_hash text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_applica_conferma_iscrizione(p_iscrizione_id bigint, p_password_hash text DEFAULT NULL::text)
 RETURNS TABLE(esito character varying, motivo text, auth_user_id integer, identita_id bigint, serve_invito boolean)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi        text := 'anagrafiche.fn_applica_conferma_iscrizione';  -- un nome: nessuna colonna
    v_isc        anagrafiche.iscrizioni%ROWTYPE;
    v_utente     anagrafiche.iscrizioni.esito_da_user_id%TYPE;
    v_attesa     anagrafiche.iscrizioni.stato%TYPE;
    -- la decisione: una riga di una funzione, nessuna colonna
    v_dec        record;
    v_soggetto   anagrafiche.soggetti.id%TYPE;
    v_nuovo      boolean;  -- il soggetto nasce qui: una scelta, nessuna colonna
    v_cliente    anagrafiche.iscrizioni.cliente_id%TYPE;
    v_sr         anagrafiche.soggetti_ruoli.id%TYPE;
    -- le condizioni di partenza del cliente, dai parametri: nessuna colonna sola
    v_cond       record;
    v_ind_sog    anagrafiche.indirizzi_soggetti.id%TYPE;
    v_auth       anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_riusata    boolean;  -- dalla madre della credenziale: nessuna colonna
    v_veste      anagrafiche.identita_digitali.id%TYPE;
    v_attiva     anagrafiche.identita_digitali.attivo%TYPE;
    v_accendi    boolean;  -- una scelta: nessuna colonna
    v_esito_at   anagrafiche.iscrizioni.esito_at%TYPE := now();
    v_ttl        integer;  -- ttl della regola CLEANUP_AT: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Applicare la conferma (nessuno in sessione, domanda
    --   IN_ATTESA) o l'approvazione (l'operatore in sessione,
    --   domanda in RICHIESTA) della domanda p_iscrizione_id:
    --   soggetto, cliente, credenziale, veste, esito. Rende
    --   l'esito della domanda, il motivo, la credenziale, la
    --   veste e se il backend deve mandare l'invito.
    --
    -- Regole:
    --   - domanda che non c'e', o conferma su una domanda non in
    --     attesa: E_SCRIPT_CHIAMATA_NON_VALIDA (il token l'ha
    --     gia' detto); approvazione su una domanda non in
    --     richiesta: E_ISCRIZIONE_NON_IN_RICHIESTA;
    --   - alla conferma: RICHIESTA passa all'operatore,
    --     RIFIUTATA chiude col motivo; una credenziale nuova
    --     senza password: E_ISCRIZIONE_PASSWORD_MANCANTE;
    --   - all'approvazione: RIFIUTATA (la revoca) chiude;
    --     altrimenti si crea come alla conferma, e una
    --     credenziale nuova riceve la veste spenta e l'invito.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(v_chi);
    v_attesa := CASE WHEN v_utente IS NULL THEN 'IN_ATTESA' ELSE 'RICHIESTA' END;

    -- 1. La domanda.
    SELECT i.*
      INTO v_isc
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id
       FOR UPDATE;

    IF NOT FOUND OR (v_utente IS NULL AND v_isc.stato <> v_attesa) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id,
                               'stato', v_isc.stato),
            NULL::uuid,
            v_chi, 'domanda inesistente o non in attesa');
    END IF;

    IF v_isc.stato <> v_attesa THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_NON_IN_RICHIESTA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id,
                               'stato', v_isc.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 2. Il lucchetto sulla chiave del soggetto (F-7, F-10).
    PERFORM pg_advisory_xact_lock(
        hashtext('anagrafiche.fn_applica_conferma_iscrizione'),
        hashtext(v_isc.stato_id::text || ' '
                 || script.fn_id_fiscale_univoco_cf_piva(v_isc.codice_fiscale, v_isc.partita_iva)));

    -- 3. La decisione, sotto il lucchetto.
    SELECT d.* INTO v_dec
      FROM anagrafiche.fn_esito_conferma_iscrizione(p_iscrizione_id) d;

    SELECT r.ttl_days INTO v_ttl
      FROM dbops.fn_cleanup_at_regola('anagrafiche', 'iscrizioni') r
     WHERE r.motivo_salto IS NULL;

    IF v_dec.esito = 'RIFIUTATA' THEN
        UPDATE anagrafiche.iscrizioni i
           SET stato            = 'RIFIUTATA',
               motivo           = v_dec.motivo,
               esito_at         = v_esito_at,
               esito_da_user_id = v_utente,
               cleanup_at       = CASE WHEN v_ttl IS NOT NULL
                                       THEN v_esito_at + make_interval(days => v_ttl) END
         WHERE i.id = p_iscrizione_id;

        esito        := 'RIFIUTATA';
        motivo       := v_dec.motivo;
        auth_user_id := v_dec.auth_user_id;
        serve_invito := false;
        RETURN NEXT;
        RETURN;
    END IF;

    IF v_dec.esito = 'RICHIESTA' AND v_utente IS NULL THEN
        UPDATE anagrafiche.iscrizioni i
           SET stato      = 'RICHIESTA',
               motivo     = v_dec.motivo,
               cleanup_at = NULL
         WHERE i.id = p_iscrizione_id;

        esito        := 'RICHIESTA';
        motivo       := v_dec.motivo;
        auth_user_id := v_dec.auth_user_id;
        serve_invito := false;
        RETURN NEXT;
        RETURN;
    END IF;

    -- Alla conferma la credenziale nuova vuole la password (Q-L8-5).
    IF v_utente IS NULL AND v_dec.auth_user_id IS NULL
       AND NULLIF(btrim(p_password_hash), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_PASSWORD_MANCANTE',
            jsonb_build_object('campo', 'password',
                               'iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 4. Il soggetto: se non c'e', nasce da verificare (R-1).
    v_soggetto := v_dec.soggetto_id;
    v_nuovo    := v_soggetto IS NULL;
    IF v_nuovo THEN
        v_soggetto := anagrafiche.fn_crea_soggetto_da_iscrizione(p_iscrizione_id);

        UPDATE anagrafiche.soggetti s
           SET da_verificare = true
         WHERE s.id = v_soggetto;
    END IF;

    -- 5. Il cliente dell'azienda della domanda (F-11), se non c'e'.
    v_sr := script.fn_get_or_create_soggetto_ruolo(v_soggetto, 'CL');

    IF NOT EXISTS (
           SELECT 1
             FROM anagrafiche.clienti c
             JOIN anagrafiche.emittenti_fiscali_billing_account e
               ON e.billing_account_id = c.billing_account_id
            WHERE c.soggetto_ruolo_id = v_sr
              AND e.emittente_soggetto_ruolo_id = v_isc.emittente_soggetto_ruolo_id) THEN
        SELECT pc.* INTO v_cond
          FROM anagrafiche.fn_iscrizione_cliente_proposto(v_isc.emittente_soggetto_ruolo_id) pc;
        -- Il ruolo cliente nuovo di un soggetto che c'era: l'indirizzo
        -- di fatturazione e' quello del soggetto, gia' verificato
        -- (Q-L8-14). Un ruolo che ha gia' indirizzi li tiene.
        IF NOT v_nuovo AND NOT EXISTS (
               SELECT 1 FROM anagrafiche.indirizzi ir WHERE ir.soggetto_ruolo_id = v_sr) THEN
            SELECT x.id
              INTO v_ind_sog
              FROM anagrafiche.indirizzi_soggetti x
              JOIN config.tipi_indirizzi t ON t.id = x.tipo_indirizzo_id
             WHERE x.soggetto_id = v_soggetto
               AND t.codice_interno IN ('FATT', 'DOMFISC', 'SEDELEG')
             ORDER BY array_position(ARRAY['FATT', 'DOMFISC', 'SEDELEG'], t.codice_interno::text), x.id
             LIMIT 1;
            IF v_ind_sog IS NOT NULL THEN
                PERFORM anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo(
                    v_sr, v_ind_sog, ARRAY['FATT'], NULL);
            END IF;
        END IF;
        SELECT cc.cliente_id
          INTO v_cliente
          FROM anagrafiche.fn_crea_cliente(
                   p_soggetto_id                 := v_soggetto,
                   p_utility_id                  := v_isc.utility_id,
                   p_campi                       := jsonb_strip_nulls(jsonb_build_object(
                       'modalita_pagamento_id', v_cond.modalita_pagamento_id,
                       'termine_pagamento_id',  v_cond.termine_pagamento_id)),
                   p_billing_account             := jsonb_strip_nulls(jsonb_build_object(
                       'canale_origine',       'PORTALE',
                       'categoria_cliente_id', v_cond.categoria_cliente_id,
                       'fatturazione_ordini',  v_cond.fatturazione_ordini,
                       'valuta_id',            v_cond.valuta_id)),
                   -- Il soggetto appena nato: il ruolo cliente prende gli
                   -- indirizzi della domanda (Q-L8-10). Un soggetto che c'era
                   -- no: una domanda anonima non scrive sui suoi dati (il ruolo
                   -- ha la copia di sopra).
                   p_indirizzi                   := CASE WHEN v_nuovo THEN v_isc.indirizzi
                                                         ELSE '[]'::jsonb END,
                   p_emittente_soggetto_ruolo_id := v_isc.emittente_soggetto_ruolo_id) cc;
    END IF;

    -- 6. La credenziale dell'email (L7).
    SELECT cr.auth_user_id, cr.riusata
      INTO v_auth, v_riusata
      FROM anagrafiche.fn_applica_credenziale_dell_email(
               v_isc.email,
               NULL,
               CASE WHEN v_utente IS NULL THEN NULLIF(btrim(p_password_hash), '') END,
               v_isc.nome,
               v_isc.cognome) cr;

    -- 7. La veste CLIENTE sull'azienda: accesa alla conferma e con una
    --    credenziale che c'era; spenta, con l'invito, all'approvazione
    --    di una credenziale nuova (Q-L8-8).
    v_accendi := v_utente IS NULL OR v_riusata;

    SELECT idg.id, idg.attivo
      INTO v_veste, v_attiva
      FROM anagrafiche.identita_digitali idg
     WHERE idg.auth_user_id = v_auth
       AND idg.soggetto_ruolo_id = v_sr
       AND idg.ruolo_applicativo = 'CLIENTE'
       AND idg.emittente_soggetto_ruolo_id = v_isc.emittente_soggetto_ruolo_id
     ORDER BY idg.attivo DESC, idg.id DESC
     LIMIT 1;

    IF v_veste IS NULL THEN
        v_veste := anagrafiche.fn_crea_veste(
            v_auth, v_sr, 'CLIENTE', v_isc.emittente_soggetto_ruolo_id, v_accendi);
        v_attiva := v_accendi;
    ELSIF NOT v_attiva AND v_accendi THEN
        PERFORM anagrafiche.fn_accendi_veste(v_veste, v_auth, ARRAY['CLIENTE']::config.ruolo_applicativo[]);
        v_attiva := true;
    END IF;

    -- 8. La domanda confermata.
    UPDATE anagrafiche.iscrizioni i
       SET stato            = 'CONFERMATA',
           soggetto_id      = v_soggetto,
           cliente_id       = v_cliente,
           esito_at         = v_esito_at,
           esito_da_user_id = v_utente,
           cleanup_at       = CASE WHEN v_ttl IS NOT NULL
                                   THEN v_esito_at + make_interval(days => v_ttl) END
     WHERE i.id = p_iscrizione_id;

    esito        := 'CONFERMATA';
    motivo       := v_dec.motivo;
    auth_user_id := v_auth;
    identita_id  := v_veste;
    serve_invito := NOT v_attiva;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_applica_conferma_iscrizione(p_iscrizione_id bigint, p_password_hash text)
IS 'Madre della conferma di una domanda d''iscrizione: la conferma col token (nessuno in sessione, domanda IN_ATTESA) e l''approvazione dell''operatore (l''operatore in sessione, domanda in RICHIESTA). Blocca la domanda, prende il lucchetto sulla chiave del soggetto (stato, script.fn_id_fiscale_univoco_cf_piva) e decide con anagrafiche.fn_esito_conferma_iscrizione. Alla conferma una RICHIESTA passa all''operatore col suo motivo e una RIFIUTATA chiude; all''approvazione chiude solo la revoca. Poi: il soggetto, se non c''e'', dalle porte di creazione con gli indirizzi della domanda e da verificare; il cliente sotto l''azienda della domanda con l''utility scelta, se non lo e'' gia'' (il ruolo cliente di un soggetto nuovo prende gli indirizzi della domanda, quello di un soggetto che c''era l''indirizzo del soggetto come Fatturazione), con le condizioni di partenza dei parametri dell''azienda (anagrafiche.fn_iscrizione_cliente_proposto) e il conto PORTALE; la credenziale dell''email (anagrafiche.fn_applica_credenziale_dell_email), che alla conferma vuole la password se e'' nuova (E_ISCRIZIONE_PASSWORD_MANCANTE) e all''approvazione nasce con la password inutilizzabile; la veste CLIENTE sull''azienda, accesa, oppure spenta all''approvazione di una credenziale nuova (serve_invito: il backend manda l''invito); la domanda CONFERMATA con la scadenza della regola CLEANUP_AT. Rende esito, motivo, credenziale, veste e serve_invito. Interna: l''app non la esegue.';
```

</div>

---
{% include-markdown "signature-core.md" %}
