{% include-markdown "it/dbzero/script/manual/fn_identita_di_sessione.md" %}
# ⚙️ Funzione `fn_identita_di_sessione`

```sql
CREATE FUNCTION fn_identita_di_sessione(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_identita_di_sessione(p_chi text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    -- text: il valore della GUC com'e' scritto, prima di leggerlo come id
    v_guc text := NULLIF(current_setting('app.current_identita_id', true), '');
BEGIN
    -- Scopo: la veste della richiesta, cioe' l'identita_digitali.id che il
    --   backend scrive in app.current_identita_id.
    --   Assente o vuota: NULL, e decide chi legge.
    --   Un valore che non e' l'id di una veste: chiamante rotto,
    --   E_SCRIPT_CHIAMATA_NON_VALIDA.
    IF v_guc IS NULL THEN
        RETURN NULL;
    END IF;

    -- Il CASE garantisce l'ordine: il dominio di bigint si chiede solo su un
    -- intero positivo senza zeri in testa.
    IF (CASE WHEN v_guc ~ '^[1-9][0-9]*$' THEN NOT pg_catalog.pg_input_is_valid(v_guc, 'bigint')
             ELSE TRUE END) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            COALESCE(p_chi, 'script.fn_identita_di_sessione'),
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('app_current_identita_id', v_guc),
            NULL::uuid,
            COALESCE(p_chi, 'script.fn_identita_di_sessione'),
            'app.current_identita_id non e'' l''id di una veste');
    END IF;

    RETURN v_guc::bigint;
END;
$function$

COMMENT ON FUNCTION script.fn_identita_di_sessione(p_chi text)
IS 'BB: la veste della richiesta, cioè l''anagrafiche.identita_digitali.id che il backend scrive in app.current_identita_id, letto da una sede sola. GUC assente o vuota: NULL, e che cosa voglia dire «nessuna veste» lo decide chi legge. Un valore che non è l''id di una veste (non solo cifre, zeri in testa, zero, oltre il massimo di bigint): E_SCRIPT_CHIAMATA_NON_VALIDA, col valore in context.app_current_identita_id. Non dice se la veste esiste o è utilizzabile: lo dicono script.fn_get_identita_ba_perimetro e script.fn_get_identita_sr_perimetro. p_chi: chi legge (schema.funzione, oppure schema.tabella.policy), per il log e per la frase; senza, il BB stesso. Gemella di script.fn_utente_di_sessione e di script.fn_ruolo_applicativo_di_sessione. plpgsql, STABLE, INVOKER, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
