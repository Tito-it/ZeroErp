# ⚙️ Funzione `fn_invita_veste`

```sql
CREATE FUNCTION fn_invita_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_invita_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente anagrafiche.identita_digitali.revocata_da_user_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: l'amministratore invita la credenziale
    --   p_auth_user_id sul ruolo p_soggetto_ruolo_id con la
    --   veste p_ruolo_applicativo (CLIENTE sull'azienda
    --   p_emittente_soggetto_ruolo_id, o FORNITORE_PORTALE).
    --   La veste nasce spenta. Ritorna il suo id.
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

    -- La veste dell'invito e' spenta: la accende il link.
    RETURN anagrafiche.fn_crea_veste(p_auth_user_id, p_soggetto_ruolo_id, p_ruolo_applicativo,
                                     p_emittente_soggetto_ruolo_id, false);
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_invita_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
IS 'Verbo: l''amministratore invita una credenziale su un ruolo. Crea la veste spenta (la accende il link dell''invito, anagrafiche.fn_accendi_veste) e ne rende l''id: CLIENTE sull''azienda p_emittente_soggetto_ruolo_id, che il backend prende dall''azienda di lavoro dell''operatore, o FORNITORE_PORTALE senza azienda. Permesso: anagrafiche.fn_guard_gestione_veste sul tipo e sull''azienda, dall''utente della sessione (E_PERMESSO_NEGATO, E_SCOPE_EMITTENTE): l''operatore di un''azienda non crea una veste su un''altra. La veste con l''azienda vuole la porta principale dell''azienda, da cui parte il link (script.fn_url_porta_principale): senza, E_AZIENDA_SENZA_PORTA. Il resto lo dice la madre, anagrafiche.fn_crea_veste, coi guard della tabella. SECURITY DEFINER, search_path fissato: la madre non e'' eseguibile dall''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
