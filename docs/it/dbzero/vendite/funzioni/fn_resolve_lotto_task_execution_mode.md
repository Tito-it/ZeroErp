{% include-markdown "it/dbzero/vendite/manual/fn_resolve_lotto_task_execution_mode.md" %}
# ⚙️ Funzione `fn_resolve_lotto_task_execution_mode`

```sql
CREATE FUNCTION fn_resolve_lotto_task_execution_mode(p_lotto_id bigint, p_pipeline_id bigint, p_stato_doc_fiscale_id bigint, p_task_code character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_resolve_lotto_task_execution_mode(p_lotto_id bigint, p_pipeline_id bigint, p_stato_doc_fiscale_id bigint, p_task_code character varying)
 RETURNS TABLE(execution_mode text, annullabile boolean, resume_mode character varying, last_task_stato character varying, last_tentativo smallint, policy_meta jsonb, run_meta jsonb)
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- la riga del lookup: policy_id, annullabile, resume_mode, meta
    v_policy   RECORD;
    v_last_run vendite.fatturazione_lotti_task_runs%ROWTYPE;
BEGIN
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_resolve_lotto_task_execution_mode', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_lotto_id', 'valore', p_lotto_id), NULL::uuid, 'p_lotto_id obbligatorio e > 0');
    END IF;
    IF p_pipeline_id IS NULL OR p_pipeline_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_resolve_lotto_task_execution_mode', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_pipeline_id', 'valore', p_pipeline_id), NULL::uuid, 'p_pipeline_id obbligatorio e > 0');
    END IF;
    IF p_task_code IS NULL OR btrim(p_task_code) = '' THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_resolve_lotto_task_execution_mode', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_task_code', 'valore', p_task_code), NULL::uuid, 'p_task_code obbligatorio');
    END IF;

    -- La regola la cerca il lookup, che guarda solo quella accesa.
    SELECT k.policy_id, k.annullabile, k.resume_mode, k.meta
      INTO v_policy
      FROM vendite.fn_lookup_pipeline_task_policy(p_pipeline_id, p_task_code) k;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_resolve_lotto_task_execution_mode', 'E_CONFIG_MANCANTE',
            jsonb_build_object('pipeline_id', p_pipeline_id, 'task_code', p_task_code), NULL::uuid,
            concat('policy task pipeline:', p_pipeline_id, ' task:', p_task_code));
    END IF;

    SELECT r.* INTO v_last_run FROM vendite.fatturazione_lotti_task_runs r
     WHERE r.lotto_id = p_lotto_id AND r.task_code = p_task_code
       AND r.stato_doc_fiscale_id IS NOT DISTINCT FROM p_stato_doc_fiscale_id
     ORDER BY r.tentativo DESC, r.id DESC LIMIT 1;

    IF NOT FOUND THEN
        RETURN QUERY SELECT 'RUN'::TEXT, v_policy.annullabile, v_policy.resume_mode,
            NULL::CHARACTER VARYING, NULL::SMALLINT, COALESCE(v_policy.meta, '{}'::JSONB), '{}'::JSONB;
        RETURN;
    END IF;

    RETURN QUERY SELECT
        CASE WHEN v_last_run.task_stato = 'COMPLETATO' THEN 'SKIP'
             WHEN v_last_run.task_stato IN ('IN_ESECUZIONE', 'ERRORE') THEN
                 -- La ripresa dentro il processo e' il solo modo RESUME: la
                 --   ripresa a livello di passo vive nell'orchestratore.
                 CASE WHEN v_policy.resume_mode = 'RESUME_TASK' THEN 'RESUME' ELSE 'RESET_REQUIRED' END
             WHEN v_last_run.task_stato = 'ANNULLATO' THEN 'RUN' ELSE 'RUN' END::TEXT,
        v_policy.annullabile, v_policy.resume_mode, v_last_run.task_stato,
        v_last_run.tentativo, COALESCE(v_policy.meta, '{}'::JSONB), COALESCE(v_last_run.meta, '{}'::JSONB);
END;
$function$

COMMENT ON FUNCTION vendite.fn_resolve_lotto_task_execution_mode(p_lotto_id bigint, p_pipeline_id bigint, p_stato_doc_fiscale_id bigint, p_task_code character varying)
IS 'Dice come trattare un processo di un passo quando un lotto parte o riparte, dalla sua regola di ripresa accesa (vendite.fn_lookup_pipeline_task_policy) e dalla sua ultima corsa (vendite.fatturazione_lotti_task_runs): nessuna corsa o ANNULLATO: RUN; COMPLETATO: SKIP; IN_ESECUZIONE o ERRORE: RESUME se resume_mode e'' RESUME_TASK, altrimenti RESET_REQUIRED. Regola mancante o spenta: E_CONFIG_MANCANTE. Lotto, pipeline o processo non validi: E_PARAMETRO_INVALIDO. Guarda un processo alla volta: se a monte qualcosa e'' stato rieseguito nello stesso giro lo sa solo l''orchestratore, che in quel caso non tiene conto dello SKIP.';
```

</div>

---
{% include-markdown "signature-core.md" %}
