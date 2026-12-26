{% include-markdown "it/dbzero/script/manual/fn_audit_summary.md" %}
# ⚙️ Funzione `fn_audit_summary`

```sql
CREATE FUNCTION fn_audit_summary(p_audit_source_code text, p_storico_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_audit_summary(p_audit_source_code text, p_storico_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_storico_table   dbops.audit_sources.storico_table%TYPE;
    v_storico_pk_col  dbops.audit_sources.storico_pk_col%TYPE;
    v_storico_schema  text;
    v_storico_name    text;
    v_snapshot        jsonb;
    v_prev            jsonb;
    v_diff            jsonb;
    v_summary         text;
    -- Le colonne fuori dal confronto della madre (script.fn_colonne_fuori_confronto):
    --   le tecniche, che cambiano a ogni salvataggio, e le generate, vuote nelle
    --   versioni scritte da un trigger BEFORE e calcolate in quelle AFTER.
    --   data_insert e user_insert restano: un loro cambio e' un cambio vero.
    v_audit_cols      text[];
    -- text: lo schema della madre, dalla versione (origine_schema di shadow diverse)
    v_origine_schema  text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Diff lazy on-read fra lo snapshot p_storico_id e lo
    --   snapshot precedente (stessa riga originale, ordinato
    --   per valid_from). Nessun pre-calcolo trigger-time.
    --
    -- Algoritmo:
    --   1. Guard parametri.
    --   2. Lookup dbops.audit_sources per dispatch dinamico.
    --   3. EXECUTE format(): trova snapshot + LAG(prev) sulla
    --      storia della stessa riga: storico_pk_col e
    --      origine_schema, perche' due madri omonime
    --      scrivono nella stessa shadow.
    --   4. jsonb_object_keys + filtro audit cols + filtro
    --      "valore cambiato" (IS DISTINCT FROM = NULL-safe).
    --   5. Compose summary "<N> modifiche".
    -- =========================================================

    -- Guard parametri (errori applicativi -> log + raise via
    -- script.fn_log_and_raise_error per coerenza con il resto
    -- del progetto: codici stabili, audit log, fallback i18n).
    IF p_audit_source_code IS NULL
       OR length(trim(p_audit_source_code)) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_audit_summary',
            'E_AUDIT_SUMMARY_PARAM_NON_VALIDO',
            jsonb_build_object(
                'param', 'p_audit_source_code',
                'value', p_audit_source_code
            ),
            NULL::uuid,
            'p_audit_source_code',
            coalesce(p_audit_source_code, 'NULL')
        );
    END IF;
    IF p_storico_id IS NULL OR p_storico_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_audit_summary',
            'E_AUDIT_SUMMARY_PARAM_NON_VALIDO',
            jsonb_build_object(
                'param', 'p_storico_id',
                'value', p_storico_id
            ),
            NULL::uuid,
            'p_storico_id',
            coalesce(p_storico_id::text, 'NULL')
        );
    END IF;

    -- Lookup metadata storico target.
    SELECT storico_table, storico_pk_col
      INTO v_storico_table, v_storico_pk_col
      FROM dbops.audit_sources
     WHERE code = p_audit_source_code
       AND attivo = true;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_audit_summary',
            'E_AUDIT_SOURCE_NON_TROVATO',
            jsonb_build_object(
                'audit_source_code', p_audit_source_code
            ),
            NULL::uuid,
            p_audit_source_code
        );
    END IF;

    -- Split "schema.table". Le storico tables sono controllate
    -- (seedate da CSV), nessun punto nel nome -> split_part
    -- e' sufficiente. Per maggiore robustezza in futuro si
    -- puo' passare a regclass + lookup pg_class.
    v_storico_schema := split_part(v_storico_table, '.', 1);
    v_storico_name   := split_part(v_storico_table, '.', 2);

    -- Dispatch dinamico: trova snapshot + prev tramite LAG.
    -- format(%I) sanifica gli identificatori (no SQL injection
    -- anche se i valori arrivassero da fonte non controllata).
    EXECUTE format(
        $sql$
        WITH target AS (
            SELECT %1$I AS row_id, origine_schema
              FROM %2$I.%3$I
             WHERE id = $1
        ),
        ranked AS (
            SELECT s.id,
                   s.snapshot,
                   s.origine_schema,
                   LAG(s.snapshot)
                       OVER (ORDER BY s.valid_from, s.id) AS prev
              FROM %2$I.%3$I s
              JOIN target t ON s.%1$I = t.row_id
                           AND s.origine_schema = t.origine_schema
        )
        SELECT snapshot, prev, origine_schema FROM ranked WHERE id = $1
        $sql$,
        v_storico_pk_col,
        v_storico_schema,
        v_storico_name
    )
    INTO v_snapshot, v_prev, v_origine_schema
    USING p_storico_id;

    IF v_snapshot IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_audit_summary',
            'E_AUDIT_SNAPSHOT_NON_TROVATO',
            jsonb_build_object(
                'audit_source_code', p_audit_source_code,
                'storico_id',        p_storico_id
            ),
            NULL::uuid,
            p_audit_source_code,
            p_storico_id::text
        );
    END IF;

    -- La madre: lo schema dalla versione (origine_schema, NOT NULL in ogni
    -- shadow), il nome dalla shadow, che ha il nome della madre. Una madre che
    -- non c'e' piu' da' le sole tecniche.
    v_audit_cols := script.fn_colonne_fuori_confronto(
                        to_regclass(format('%I.%I', v_origine_schema, v_storico_name)));

    -- Calcolo diff. NULL-safe via IS DISTINCT FROM.
    -- Itera sull'UNION dei keys di v_snapshot e v_prev: cosi'
    -- copre sia i campi aggiunti (chiave solo in snapshot,
    -- old=null new=val) sia i campi rimossi (chiave solo in
    -- prev, old=val new=null) sia gli update (chiave in
    -- entrambi, valore diverso). Se v_prev IS NULL (primo
    -- snapshot, tipo_operazione=1 INIZIALE), il primo SELECT
    -- domina e la WHERE include tutti i field non-audit.
    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'field', field_name,
                'old',   v_prev->field_name,
                'new',   v_snapshot->field_name
            )
            ORDER BY field_name
        ),
        '[]'::jsonb
    )
      INTO v_diff
      FROM (
          SELECT jsonb_object_keys(v_snapshot) AS field_name
          UNION
          SELECT jsonb_object_keys(COALESCE(v_prev, '{}'::jsonb))
      ) keys
     WHERE NOT (field_name = ANY(v_audit_cols))
       AND (
              v_prev IS NULL
           OR (v_prev->field_name) IS DISTINCT FROM (v_snapshot->field_name)
       );

    v_summary := format(
        '%s modifiche',
        jsonb_array_length(v_diff)
    );

    RETURN jsonb_build_object(
        'summary', v_summary,
        'diff',    v_diff
    );
END;
$function$

COMMENT ON FUNCTION script.fn_audit_summary(p_audit_source_code text, p_storico_id bigint)
IS 'Il diff fra una versione dello storico e la precedente della stessa riga, calcolato in lettura. La stessa riga è lo stesso id nello stesso origine_schema: due madri omonime scrivono nella stessa tabella di storico. La tabella di storico e la sua colonna di riga si leggono da dbops.audit_sources (storico_table, storico_pk_col), per codice. Restituisce jsonb {summary: "<N> modifiche", diff: [{field, old, new}, ...]}. Fuori dal confronto le colonne di script.fn_colonne_fuori_confronto per la madre (lo schema dalla versione, origine_schema, il nome dalla tabella di storico): le tecniche, che cambiano a ogni salvataggio, e le generate, vuote nelle versioni scritte da un trigger BEFORE e calcolate in quelle AFTER; una generata deriva dalle altre colonne, che il diff mostra. Una madre che non esiste più dà le sole tecniche. data_insert e user_insert ci sono, perché un loro cambio è un cambio vero. Il confronto è NULL-safe (IS DISTINCT FROM). Non scrive niente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
