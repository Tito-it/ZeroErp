{% include-markdown "it/dbzero/dbops/manual/fn_tabelle_id_riservato.md" %}
# ⚙️ Funzione `fn_tabelle_id_riservato`

```sql
CREATE FUNCTION fn_tabelle_id_riservato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_tabelle_id_riservato()
 RETURNS TABLE(schema_tabella text, nome_tabella text, sequenza text, primo_id_installazione bigint)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il perimetro della regola «i numeri bassi dell'id sono del
--   programma, quelli alti dell'installazione», e la soglia di ogni
--   tabella.
-- Perimetro: le tabelle di dbops.seed_tabelle_per_id che esistono e
--   hanno una colonna id intera.
-- sequenza NULL: l'id non ha un generatore (ne' identity ne' serial),
--   quindi nessuna riga nasce senza l'id scritto.
DECLARE
    -- Il primo numero dell'installazione; sotto e' del programma.
    c_primo_id         CONSTANT bigint := 100000;
    -- Dove l'id e' smallint il massimo e' 32.767.
    c_primo_id_piccolo CONSTANT bigint := 10000;
BEGIN
    RETURN QUERY
    SELECT r.schema_name,
           r.table_name,
           pg_catalog.pg_get_serial_sequence(
               pg_catalog.format('%I.%I', r.schema_name, r.table_name), 'id'),
           CASE WHEN a.atttypid = 'pg_catalog.int2'::pg_catalog.regtype
                THEN c_primo_id_piccolo
                ELSE c_primo_id
           END
      FROM dbops.seed_tabelle_per_id r
      JOIN pg_catalog.pg_namespace n
        ON n.nspname = r.schema_name
      JOIN pg_catalog.pg_class c
        ON c.relnamespace = n.oid
       AND c.relname = r.table_name
       AND c.relkind IN ('r', 'p')
      JOIN pg_catalog.pg_attribute a
        ON a.attrelid = c.oid
       AND a.attname = 'id'
       AND a.attnum > 0
       AND NOT a.attisdropped
     WHERE a.atttypid IN ('pg_catalog.int2'::pg_catalog.regtype,
                          'pg_catalog.int4'::pg_catalog.regtype,
                          'pg_catalog.int8'::pg_catalog.regtype)
     ORDER BY r.schema_name, r.table_name;
END;
$function$

COMMENT ON FUNCTION dbops.fn_tabelle_id_riservato()
IS 'Le tabelle in cui l''id e'' diviso fra programma e installazione: quelle iscritte a dbops.seed_tabelle_per_id (il loro CSV di seed porta l''id), che esistono e hanno una colonna id intera. Per ognuna: schema, nome, la sequenza dell''id (nome qualificato; NULL se l''id non ha un generatore, cioe'' nessuna riga nasce senza l''id scritto e non c''e'' niente da riservare) e primo_id_installazione, il primo numero che una riga creata dall''installazione puo'' prendere: 100000, oppure 10000 dove l''id e'' smallint. Sotto quella soglia i numeri sono del programma, cioe'' degli id dei CSV di seed; da li'' in su dell''installazione, che li prende dalla sequenza. Cosi'' una riga nuova del seed non arriva mai sull''id di una riga creata dall''installazione. Le sequenze le porta alla soglia un passo di fine migrazione, a ogni migrate e senza mai arretrare; il presidio e'' db/pgtap/dbops/test-id-riservato-seed-per-id-v1.sql.';
```

</div>

---
{% include-markdown "signature-core.md" %}
