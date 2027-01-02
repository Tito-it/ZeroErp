# ⚙️ Funzione `fn_lookup_pipeline_task_policy`

```sql
CREATE FUNCTION fn_lookup_pipeline_task_policy(p_pipeline_id bigint, p_task_code character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_lookup_pipeline_task_policy(p_pipeline_id bigint, p_task_code character varying)
 RETURNS TABLE(policy_id bigint, annullabile boolean, resume_mode character varying, meta jsonb)
 LANGUAGE sql
 STABLE ROWS 1
AS $function$
    -- CERCA e basta: chi non trova non riceve righe. Il raise sta nei
    -- due involucri (fn_get_pipeline_task_policy,
    -- fn_resolve_lotto_task_execution_mode).
    -- Solo la regola ACCESA: una regola spenta e' una regola che manca.
    SELECT p.id, p.annullabile, p.resume_mode, p.meta
      FROM vendite.fatturazione_pipeline_task_policy p
     WHERE p.pipeline_id = p_pipeline_id
       AND p.task_code   = p_task_code
       AND p.attivo IS TRUE;
$function$

COMMENT ON FUNCTION vendite.fn_lookup_pipeline_task_policy(p_pipeline_id bigint, p_task_code character varying)
IS 'LOOKUP: la regola di ripresa accesa di un processo dentro un passo della fatturazione (vendite.fatturazione_pipeline_task_policy). Una riga se c''e'', nessuna se manca o e'' spenta; con un parametro NULL nessuna riga. Non solleva: il raise E_CONFIG_MANCANTE sta nei suoi due involucri, vendite.fn_get_pipeline_task_policy e vendite.fn_resolve_lotto_task_execution_mode, che la chiamano. La chiama anche vendite.fn_pipeline_processi_senza_policy. STABLE, LANGUAGE sql.';
```

</div>

---
{% include-markdown "signature-core.md" %}
