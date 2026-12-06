{% include-markdown "it/dbzero/dbops/manual/fn_codice_maiuscolo_perimetro.md" %}
# ⚙️ Funzione `fn_codice_maiuscolo_perimetro`

```sql
CREATE FUNCTION fn_codice_maiuscolo_perimetro(p_schemas text[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_codice_maiuscolo_perimetro(p_schemas text[] DEFAULT NULL::text[])
 RETURNS TABLE(schema_name text, table_name text, rel regclass, nel_perimetro boolean, in_eccezione boolean, trigger_vivi text[], azione text)
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: lo stato atteso dei due trigger CODICE_MAIUSCOLO (forma,
    --   giudizio) contro quello vivo, tabella per tabella, e l'azione
    --   che li allinea.
    WITH ambito AS (
        SELECT DISTINCT btrim(s) AS nspname
          FROM unnest(dbops.fn_resolve_scope(p_schemas)) AS u(s)
         WHERE btrim(s) <> 'storico'
    ),
    candidate AS (
        SELECT c.oid AS relid
          FROM pg_catalog.pg_class c
          JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
          JOIN ambito am ON am.nspname = n.nspname
          JOIN pg_catalog.pg_attribute a
            ON a.attrelid = c.oid
           AND a.attname = 'codice'
           AND a.attnum > 0
           AND NOT a.attisdropped
           AND a.attgenerated = ''
          JOIN pg_catalog.pg_type t ON t.oid = a.atttypid
         WHERE c.relkind = 'r'
           AND t.typcategory = 'S'
           AND dbops.fn_table_in_scope(n.nspname, c.relname)
    ),
    vivi AS (
        SELECT tg.tgrelid AS relid,
               array_agg(tg.tgname::text ORDER BY tg.tgname) AS nomi,
               -- la firma di un montaggio: nome e argomenti
               array_agg(tg.tgname::text || '(' ||
                         array_to_string(dbops.fn_trigger_argomenti(tg.tgargs), ',') || ')'
                         ORDER BY tg.tgname) AS firme
          FROM pg_catalog.pg_trigger tg
          JOIN pg_catalog.pg_proc p ON p.oid = tg.tgfoid
          JOIN pg_catalog.pg_namespace pn ON pn.oid = p.pronamespace
          JOIN pg_catalog.pg_class c ON c.oid = tg.tgrelid
          JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
          JOIN ambito am ON am.nspname = n.nspname
         WHERE NOT tg.tgisinternal
           AND pn.nspname = 'script'
           AND p.proname = 'trgfn_codice_maiuscolo'
         GROUP BY tg.tgrelid
    ),
    -- La regola accesa che copre la tabella: ne da' i due nomi.
    regola AS (
        SELECT DISTINCT ON (ca.relid)
               ca.relid,
               n.nspname::text AS sch,
               c.relname::text AS tbl,
               rr.name_template::jsonb AS tmpl
          FROM candidate ca
          JOIN pg_catalog.pg_class c ON c.oid = ca.relid
          JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
          JOIN dbops.automation_rules_tbl rr
            ON rr.enabled
           AND upper(btrim(rr.rule_type)) = 'CODICE_MAIUSCOLO'
           AND dbops.fn_schema_match(rr.target_schema, n.nspname)
           AND (rr.target_table = '*all' OR c.relname = rr.target_table)
         ORDER BY ca.relid, rr.priority, rr.id
    ),
    attesi AS (
        SELECT r.relid,
               array_agg(x.nome || '(' || x.passaggio || ')' ORDER BY x.nome) AS firme
          FROM regola r
          CROSS JOIN LATERAL (
              VALUES (dbops.fn_name_from_template(r.tmpl ->> 'forma',
                                                  r.sch, r.tbl, NULL, NULL, NULL, NULL),
                      'forma'),
                     (dbops.fn_name_from_template(r.tmpl ->> 'giudizio',
                                                  r.sch, r.tbl, NULL, NULL, NULL, NULL),
                      'giudizio')
          ) AS x(nome, passaggio)
         GROUP BY r.relid
    ),
    stato AS (
        SELECT n.nspname::text AS schema_name,
               c.relname::text AS table_name,
               c.oid::regclass AS rel,
               (ca.relid IS NOT NULL) AS nel_perimetro,
               (e.id IS NOT NULL) AS in_eccezione,
               COALESCE(v.nomi, ARRAY[]::text[]) AS trigger_vivi,
               COALESCE(v.firme, ARRAY[]::text[]) AS firme_vive,
               at.firme AS firme_attese
          FROM (SELECT relid FROM candidate UNION SELECT relid FROM vivi) AS u
          JOIN pg_catalog.pg_class c ON c.oid = u.relid
          JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
          LEFT JOIN candidate ca ON ca.relid = u.relid
          LEFT JOIN vivi v ON v.relid = u.relid
          LEFT JOIN attesi at ON at.relid = u.relid
          LEFT JOIN dbops.automazione_codice_eccezioni e
            ON e.schema_name = n.nspname
           AND e.table_name = c.relname
           AND e.column_name = 'codice'
    )
    SELECT s.schema_name,
           s.table_name,
           s.rel,
           s.nel_perimetro,
           s.in_eccezione,
           s.trigger_vivi,
           CASE
               WHEN s.nel_perimetro AND NOT s.in_eccezione
                    AND cardinality(s.trigger_vivi) = 0 THEN 'CREA'
               WHEN s.nel_perimetro AND NOT s.in_eccezione
                    AND s.firme_vive IS DISTINCT FROM s.firme_attese THEN 'RIGENERA'
               WHEN NOT (s.nel_perimetro AND NOT s.in_eccezione)
                    AND cardinality(s.trigger_vivi) > 0 THEN 'TOGLIE'
           END AS azione
      FROM stato s
     ORDER BY s.schema_name, s.table_name;
$function$

COMMENT ON FUNCTION dbops.fn_codice_maiuscolo_perimetro(p_schemas text[])
IS 'Automazione CODICE_MAIUSCOLO: per ogni tabella dell''ambito che ha una colonna codice, o che ha gia'' un montaggio di script.trgfn_codice_maiuscolo, dice se i due montaggi sono DOVUTI, quali trigger su quella funzione sono vivi e l''azione che li allinea. Il dovuto sono due montaggi: forma (fase a01) e giudizio (fase a15), coi nomi dei due template (chiavi forma e giudizio) della regola CODICE_MAIUSCOLO accesa che copre la tabella, la prima per priority e id, e l''argomento che dice il passaggio. Azioni: CREA (dovuto, nessuno vivo), RIGENERA (dovuto, e i vivi non sono esattamente i due attesi per nome e argomento: uno solo, uno senza argomento, un nome che il registro ha cambiato; senza una regola accesa il dovuto non ha nome ed esce RIGENERA), TOGLIE (non dovuto, vivo), NULL (a posto). Perimetro: relkind r, schemi di dbops.fn_resolve_scope(p_schemas) meno storico, dbops.fn_table_in_scope, colonna codice di tipo stringa non generata. Dovuto = nel perimetro e non in dbops.automazione_codice_eccezioni (regola per esclusione). Il trigger vivo si riconosce dalla funzione, il nome si confronta col dovuto; i vivi si cercano solo negli schemi della corsa. E'' la sede unica della regola: la leggono dbops.fn_run_automations_codice_maiuscolo, la convergenza di ogni migrate (90_end), il pgTAP di presidio e la bonifica delle righe gia'' scritte.';
```

</div>

---
{% include-markdown "signature-core.md" %}
