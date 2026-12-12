{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_veste.md" %}
# ⚙️ Funzione `fn_crea_veste`

```sql
CREATE FUNCTION fn_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo: creare la veste esterna di una credenziale su un
    --   ruolo, spenta o accesa. Ritorna l'id della riga di
    --   anagrafiche.identita_digitali.
    --
    -- Regole:
    --   - un argomento obbligatorio NULL, o un tipo che non e'
    --     CLIENTE ne' FORNITORE_PORTALE:
    --     E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - l'azienda la giudica il guard di coerenza (solo e
    --     sempre per CLIENTE); il conto con l'azienda il guard
    --     differito; unicita' e revoca i loro guard.
    --   - nessun permesso: lo decide chi chiama.
    -- =========================================================
    IF p_auth_user_id IS NULL OR p_soggetto_ruolo_id IS NULL OR p_attivo IS NULL
       OR p_ruolo_applicativo IS NULL
       OR p_ruolo_applicativo NOT IN ('CLIENTE', 'FORNITORE_PORTALE') THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('auth_user_id',                p_auth_user_id,
                               'soggetto_ruolo_id',           p_soggetto_ruolo_id,
                               'ruolo_applicativo',           p_ruolo_applicativo,
                               'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id,
                               'attivo',                      p_attivo),
            NULL::uuid,
            'anagrafiche.fn_crea_veste',
            'argomento mancante o veste che non e'' esterna');
    END IF;

    RETURN (script.fn_scrivi_riga_da_jsonb(
                'anagrafiche.identita_digitali'::regclass,
                jsonb_build_object('auth_user_id',                p_auth_user_id,
                                   'soggetto_ruolo_id',           p_soggetto_ruolo_id,
                                   'ruolo_applicativo',           p_ruolo_applicativo,
                                   'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id,
                                   'attivo',                      p_attivo))
            ->> 'id')::bigint;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
IS 'Madre: crea la veste esterna di una credenziale su un ruolo (una riga di anagrafiche.identita_digitali), spenta o accesa, e ne rende l''id. CLIENTE con la sua azienda (p_emittente_soggetto_ruolo_id), FORNITORE_PORTALE senza. Un argomento obbligatorio NULL o un altro tipo: E_SCRIPT_CHIAMATA_NON_VALIDA. Il resto lo dicono i guard della tabella: la coerenza fra tipo, ruolo e azienda (E_VESTE_AZIENDA_INCOERENTE, i tipi ritirati), l''unicita'' e la revoca per quaterna, e a fine transazione il conto del cliente con l''azienda (E_VESTE_AZIENDA_SENZA_CONTO). Nessun permesso: la chiamano il verbo dell''invito (anagrafiche.fn_invita_veste, col guard), la madre della conferma di una domanda d''iscrizione (anagrafiche.fn_applica_conferma_iscrizione, dietro il token o il guard dell''operatore) e i dati di sviluppo. INVOKER, senza EXECUTE per l''applicazione e per PUBLIC. Scrive con script.fn_scrivi_riga_da_jsonb.';
```

</div>

---
{% include-markdown "signature-core.md" %}
