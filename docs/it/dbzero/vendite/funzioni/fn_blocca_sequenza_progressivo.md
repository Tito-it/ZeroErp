# ⚙️ Funzione `fn_blocca_sequenza_progressivo`

```sql
CREATE FUNCTION fn_blocca_sequenza_progressivo(p_registro_id bigint, p_serie character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_blocca_sequenza_progressivo(p_registro_id bigint, p_serie character varying)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Serializzare chi scrive i contatori di una sequenza
    --   (registro, serie), fino alla fine della transazione.
    --
    -- 🔴 La chiave NON porta l'anno: il cancello delle date
    --   legge il massimo ATTRAVERSO GLI ANNI, e il seme di un
    --   secchio legge gli altri secchi. Con l'anno nella chiave
    --   due transazioni su anni diversi prenderebbero lock
    --   diversi e passerebbero entrambe.
    -- ⚠️ Forma a DUE argomenti (namespace + chiave). La chiave e'
    --   quella che il motore usava gia': cambiarla mentre una
    --   sessione col corpo vecchio la tiene la renderebbe muta.
    -- =========================================================
    IF p_registro_id IS NULL OR p_registro_id <= 0 OR p_serie IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_blocca_sequenza_progressivo',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'detail',        'registro maggiore di zero e serie obbligatori',
                'p_registro_id', p_registro_id,
                'p_serie',       p_serie),
            NULL::uuid,
            'vendite.fn_blocca_sequenza_progressivo',
            'p_registro_id, p_serie (obbligatori)');
    END IF;

    PERFORM pg_advisory_xact_lock(
        hashtext('registri_fatturazione_progressivi'),
        hashtext(p_registro_id::text || '|' || p_serie::text));
END;
$function$

COMMENT ON FUNCTION vendite.fn_blocca_sequenza_progressivo(p_registro_id bigint, p_serie character varying)
IS 'Prende il lock transazionale della sequenza (registro, serie) dei contatori dei registri: pg_advisory_xact_lock a due argomenti, namespace registri_fatturazione_progressivi e chiave registro|serie. La chiave non porta l''anno: il cancello delle date e il seme di un secchio leggono attraverso gli anni, e con l''anno due transazioni su anni diversi passerebbero entrambe. Lo prendono il motore (vendite.fn_get_next_progressivo), prima del cancello e del contatore, e il guard della tabella (vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra) su un INSERT, prima di leggere il seme. Solleva E_VENDITE_CHIAMATA_NON_VALIDA per un registro assente o non positivo o una serie NULL.';
```

</div>

---
{% include-markdown "signature-core.md" %}
