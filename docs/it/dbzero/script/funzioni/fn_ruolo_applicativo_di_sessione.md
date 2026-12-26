{% include-markdown "it/dbzero/script/manual/fn_ruolo_applicativo_di_sessione.md" %}
# ⚙️ Funzione `fn_ruolo_applicativo_di_sessione`

```sql
CREATE FUNCTION fn_ruolo_applicativo_di_sessione(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_ruolo_applicativo_di_sessione(p_chi text DEFAULT NULL::text)
 RETURNS config.ruolo_applicativo
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    -- text: il valore della GUC com'e' scritto, prima di leggerlo come veste
    v_guc text := NULLIF(current_setting('app.ruolo_applicativo', true), '');
BEGIN
    -- Scopo: il tipo della veste della richiesta, che il backend scrive in
    --   app.ruolo_applicativo.
    --   Assente o vuota: NULL, e decide chi legge.
    --   Un valore fuori dall'enum: chiamante rotto,
    --   E_SCRIPT_CHIAMATA_NON_VALIDA.
    IF v_guc IS NULL THEN
        RETURN NULL;
    END IF;

    IF NOT pg_catalog.pg_input_is_valid(v_guc, 'config.ruolo_applicativo') THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            COALESCE(p_chi, 'script.fn_ruolo_applicativo_di_sessione'),
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('app_ruolo_applicativo', v_guc),
            NULL::uuid,
            COALESCE(p_chi, 'script.fn_ruolo_applicativo_di_sessione'),
            'app.ruolo_applicativo non e'' una veste');
    END IF;

    RETURN v_guc::config.ruolo_applicativo;
END;
$function$

COMMENT ON FUNCTION script.fn_ruolo_applicativo_di_sessione(p_chi text)
IS 'BB: il tipo della veste della richiesta, cioè il valore che il backend scrive in app.ruolo_applicativo, letto da una sede sola. GUC assente o vuota: NULL, e che cosa voglia dire «nessuna veste» lo decide chi legge (il cancello di una policy resta chiuso, i permessi rispondono per la credenziale). Un valore fuori da config.ruolo_applicativo: E_SCRIPT_CHIAMATA_NON_VALIDA, col valore in context.app_ruolo_applicativo. p_chi: chi legge (schema.funzione, oppure schema.tabella.policy), per il log e per la frase; senza, il BB stesso. Gemella di script.fn_utente_di_sessione e di script.fn_identita_di_sessione. Non è script.fn_veste_della_sessione, che legge la veste dalle tabelle prima che le GUC siano scritte. plpgsql, STABLE, INVOKER, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
