# ⚙️ Funzione `fn_pipeline_processi_senza_policy`

```sql
CREATE FUNCTION fn_pipeline_processi_senza_policy(p_utility_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_pipeline_processi_senza_policy(p_utility_id integer)
 RETURNS TABLE(pipeline_id bigint, task_code character varying)
 LANGUAGE sql
 STABLE
AS $function$
    -- Solo i passi ACCESI scritti per questa utility: il passo comune
    -- (utility vuota) e' dell'installazione, non del business.
    -- `processi` e' un elenco di {fase, task, params}: conta il nome del
    -- processo, una volta per passo. Un valore che non e' un elenco non ha
    -- processi.
    SELECT fp.id, t.task_code
      FROM vendite.fatturazione_pipeline fp
     CROSS JOIN LATERAL (
            SELECT DISTINCT (e.elemento ->> 'task')::varchar AS task_code
              FROM jsonb_array_elements(
                       CASE WHEN jsonb_typeof(fp.processi) = 'array'
                            THEN fp.processi ELSE '[]'::jsonb END) AS e(elemento)
             WHERE e.elemento ->> 'task' IS NOT NULL) t
     WHERE fp.attivo IS TRUE
       AND fp.utility_id = p_utility_id
       AND NOT EXISTS (
             SELECT 1
               FROM vendite.fn_lookup_pipeline_task_policy(fp.id, t.task_code))
     ORDER BY fp.id, t.task_code;
$function$

COMMENT ON FUNCTION vendite.fn_pipeline_processi_senza_policy(p_utility_id integer)
IS 'LETTORE: i processi nominati dai passi di fatturazione accesi scritti per l''utility (vendite.fatturazione_pipeline.processi) che non hanno la regola di ripresa accesa: l''orchestratore li esegue senza registrarne la corsa, e a un rilancio non sa se saltarli o riprenderli. Una riga per passo e processo; nessuna riga se l''utility non ha passi suoi, o se e'' NULL. La regola la decide vendite.fn_lookup_pipeline_task_policy, chiamata e non riscritta. I passi comuni a tutte le utility non entrano. La chiama anagrafiche.fn_business_pronto. STABLE, LANGUAGE sql.';
```

</div>

---
{% include-markdown "signature-core.md" %}
