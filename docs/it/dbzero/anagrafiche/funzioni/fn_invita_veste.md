{% include-markdown "it/dbzero/anagrafiche/manual/fn_invita_veste.md" %}
# ⚙️ Funzione `fn_invita_veste`

```sql
CREATE FUNCTION fn_invita_veste(p_email text, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_riusa_auth_user_id integer, p_nome text, p_cognome text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_invita_veste(p_email text, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_riusa_auth_user_id integer, p_nome text, p_cognome text)
 RETURNS TABLE(identita_id bigint, auth_user_id integer, riusata boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente   anagrafiche.identita_digitali.revocata_da_user_id%TYPE;
    v_au       anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_riusata  boolean;  -- un esito: nessuna colonna
    v_trovata  anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_soggetto anagrafiche.soggetti_ruoli.soggetto_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: l'amministratore invita l'email p_email sul ruolo
    --   p_soggetto_ruolo_id con la veste p_ruolo_applicativo
    --   (CLIENTE sull'azienda p_emittente_soggetto_ruolo_id, o
    --   FORNITORE_PORTALE). La credenziale la trova o la crea
    --   il database; la veste nasce spenta. Rende la veste, la
    --   credenziale e se e' stata riusata.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_invita_veste');
    -- Il permesso, prima di scrivere: il tipo e l'azienda della veste.
    PERFORM anagrafiche.fn_guard_gestione_veste(v_utente, p_ruolo_applicativo,
                                                p_emittente_soggetto_ruolo_id);
    -- Il link dell'invito parte dalla porta principale dell'azienda:
    --   senza, l'invito non parte (E_AZIENDA_SENZA_PORTA).
    IF p_emittente_soggetto_ruolo_id IS NOT NULL THEN
        PERFORM script.fn_url_porta_principale(p_emittente_soggetto_ruolo_id);
    END IF;

    -- La credenziale dell'email, sotto il lucchetto sull'email.
    SELECT c.auth_user_id, c.riusata
      INTO v_au, v_riusata
      FROM anagrafiche.fn_applica_credenziale_dell_email(
               p_email         := p_email,
               p_username      := NULL,
               p_password_hash := NULL,
               p_nome          := p_nome,
               p_cognome       := p_cognome) c;

    IF v_riusata THEN
        -- L'altra persona, dove si sa dire: la veste e' su una persona
        --   fisica. Sul referente di una societa' decide il consenso.
        SELECT sr.soggetto_id INTO v_soggetto
          FROM anagrafiche.soggetti_ruoli sr
         WHERE sr.id = p_soggetto_ruolo_id;
        IF v_soggetto IS NOT NULL THEN
            PERFORM anagrafiche.fn_guard_credenziale_stessa_persona(
                v_au, v_soggetto, NULL, p_email, 'anagrafiche.fn_invita_veste');
        END IF;
        v_trovata := v_au;
    END IF;

    -- Il consenso al riuso, come per l'operatore.
    PERFORM anagrafiche.fn_guard_riuso_credenziale_confermato(
        p_email, v_trovata, p_riusa_auth_user_id, 'anagrafiche.fn_invita_veste');

    -- La veste della quaterna, se c'e' gia': si riusa com'e'.
    --   Dopo la madre della credenziale, sotto il suo lucchetto
    --   sull'email. Fra due vesti (nate prima della cura) vince
    --   l'accesa, poi la piu' vecchia.
    SELECT idg.id
      INTO identita_id
      FROM anagrafiche.identita_digitali idg
     WHERE idg.auth_user_id = v_au
       AND idg.soggetto_ruolo_id = p_soggetto_ruolo_id
       AND idg.ruolo_applicativo = p_ruolo_applicativo
       AND idg.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM p_emittente_soggetto_ruolo_id
     ORDER BY idg.attivo DESC, idg.id
     LIMIT 1;

    -- Senza, la veste dell'invito nasce spenta: la accende il link.
    IF NOT FOUND THEN
        identita_id := anagrafiche.fn_crea_veste(v_au, p_soggetto_ruolo_id, p_ruolo_applicativo,
                                                 p_emittente_soggetto_ruolo_id, false);
    END IF;
    auth_user_id := v_au;
    riusata      := v_riusata;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_invita_veste(p_email text, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_riusa_auth_user_id integer, p_nome text, p_cognome text)
IS 'Verbo: l''amministratore invita un''email su un ruolo, con la veste CLIENTE sull''azienda p_emittente_soggetto_ruolo_id o FORNITORE_PORTALE senza azienda. Permesso: anagrafiche.fn_guard_gestione_veste sul tipo e sull''azienda, prima di scrivere; la veste con l''azienda vuole la porta principale (E_AZIENDA_SENZA_PORTA). La credenziale la trova o la crea la madre anagrafiche.fn_applica_credenziale_dell_email: se nuova, username di default e password inutilizzabile (la persona la sceglie dal link). Quella che c''e'' si riusa solo col consenso (p_riusa_auth_user_id, E_CREDENZIALE_DA_CONFERMARE) e mai se e'' di un''altra persona fisica rispetto al soggetto della veste (E_CREDENZIALE_ALTRA_PERSONA). Se la quaterna (credenziale, ruolo anagrafico, tipo, azienda) ha gia'' la veste, la rende com''e'' (spenta, accesa o revocata) senza crearne un''altra: e'' un reinvio, e il link lo emette anagrafiche.fn_emetti_invito_veste, che rifiuta la veste accesa. Altrimenti la veste nasce spenta (anagrafiche.fn_crea_veste) e la accende il link. Rende la veste, la credenziale e se la credenziale e'' stata riusata. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
