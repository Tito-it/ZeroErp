{% include-markdown "it/dbzero/dbops/manual/fn_lucchetto_colonne.md" %}
# ⚙️ Funzione `fn_lucchetto_colonne`

```sql
CREATE FUNCTION fn_lucchetto_colonne(p_tabella regclass, p_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_lucchetto_colonne(p_tabella regclass, p_id text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: le colonne di p_tabella che non si modificano sulla riga
--   p_id. Unisce il lucchetto vivo (dbops.vw_non_editable_fields: le
--   colonne che un trigger di lock montato blocca, codice_interno
--   compreso) e le regole condizionali attive di
--   dbops.lock_columns_conditional che valgono per la riga.
--   Ogni condition_expr si valuta con EXECUTE ... USING p_id: il $1
--   e' un parametro, il cast al tipo della chiave lo scrive
--   l'espressione ($1::uuid, $1::bigint).
--   p_id NULL e' una domanda senza riga (sullo stato, su una
--   tabella): una regola condizionale attiva conta come bloccata.
--   Una tabella che non esiste: array vuoto.
DECLARE
    v_schema  pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella pg_catalog.pg_class.relname%TYPE;
    v_colonna dbops.lock_columns_conditional.column_name%TYPE;
    v_expr    dbops.lock_columns_conditional.condition_expr%TYPE;
    v_colonne dbops.lock_columns_conditional.column_name%TYPE[];
    -- L'esito di una condition_expr: calcolato, nessuna colonna.
    v_vale    boolean;
BEGIN
    SELECT n.nspname, c.relname
      INTO v_schema, v_tabella
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = p_tabella;

    IF NOT FOUND THEN
        RETURN ARRAY[]::text[];
    END IF;

    -- 1. Il lucchetto incondizionato, vivo.
    SELECT COALESCE(array_agg(f.column_name), ARRAY[]::text[])
      INTO v_colonne
      FROM dbops.vw_non_editable_fields f
     WHERE f.target_schema = v_schema::text
       AND f.target_table  = v_tabella::text;

    -- 2. Le regole condizionali attive, sulla riga.
    FOR v_colonna, v_expr IN
        SELECT l.column_name, l.condition_expr
          FROM dbops.lock_columns_conditional l
         WHERE l.schema_name = v_schema::text
           AND l.table_name  = v_tabella::text
           AND l.enabled IS TRUE
         ORDER BY l.column_name, l.id
    LOOP
        IF p_id IS NULL THEN
            v_vale := true;
        ELSE
            -- Concatenazione diretta: un % nell'espressione
            -- romperebbe format(). $1 e' parametrico (USING).
            EXECUTE 'SELECT (' || v_expr || ')'
               USING p_id
                INTO v_vale;
        END IF;

        IF v_vale IS TRUE THEN
            v_colonne := array_append(v_colonne, v_colonna);
        END IF;
    END LOOP;

    RETURN ARRAY(
        SELECT DISTINCT u.colonna
          FROM unnest(v_colonne) AS u(colonna)
         ORDER BY u.colonna);
END;
$function$

COMMENT ON FUNCTION dbops.fn_lucchetto_colonne(p_tabella regclass, p_id text)
IS 'Il lucchetto di colonna di una riga: array ordinato e senza doppi delle colonne di p_tabella che non si modificano sulla riga p_id. Unisce le colonne bloccate da un trigger di lock vivo (dbops.vw_non_editable_fields, codice_interno compreso) e quelle delle regole condizionali attive di dbops.lock_columns_conditional che valgono per la riga: ogni condition_expr si valuta con EXECUTE ... USING p_id (il $1 dell''espressione e'' un parametro; il cast al tipo della chiave lo scrive l''espressione, per esempio $1::uuid o $1::bigint). p_id NULL e'' una domanda senza riga: una regola condizionale attiva conta come bloccata, senza valutarla. Una tabella che non esiste da'' un array vuoto. STABLE, SECURITY INVOKER: una condition_expr legge e non scrive. La chiamano dbops.fn_non_editable_fields (il form, per schema e nome), script.fn_doc_testata_in_stato e script.fn_doc_colonna_modificabile (le capability dei documenti).';
```

</div>

---
{% include-markdown "signature-core.md" %}
