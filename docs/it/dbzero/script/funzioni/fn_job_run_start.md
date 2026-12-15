{% include-markdown "it/dbzero/script/manual/fn_job_run_start.md" %}
# ⚙️ Funzione `fn_job_run_start`

```sql
CREATE FUNCTION fn_job_run_start(p_jobname text, p_origine character varying, p_stepname text, p_lock_key text, p_agent_host text, p_processo_codice text, p_auth_user_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_job_run_start(p_jobname text, p_origine character varying DEFAULT 'CRON'::character varying, p_stepname text DEFAULT NULL::text, p_lock_key text DEFAULT NULL::text, p_agent_host text DEFAULT NULL::text, p_processo_codice text DEFAULT NULL::text, p_auth_user_id integer DEFAULT NULL::integer)
 RETURNS TABLE(id bigint, run_uuid uuid, acquired boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
  -- `boolean` esplicito: l'esito della presa del lock, nessuna
  -- colonna lo porta.
  v_acquired boolean := true;
  v_id   maintenance.job_run_log.id%TYPE;
  v_uuid maintenance.job_run_log.run_uuid%TYPE;
BEGIN
  -- origine e' validata dal CHECK colonna (chk_job_run_log_origine) all'INSERT.
  -- p_processo_codice e' validato dalla FK fk_job_run_log_processi: un
  -- codice non registrato in dbops.processi fa fallire l'INSERT (fail-loud
  -- voluto). ⚠️ NULL resta ammesso finche' dura la transizione dei chiamanti.
  IF p_lock_key IS NOT NULL THEN
    v_acquired := pg_try_advisory_lock(script.fn_chiave_lucchetto_job_run(p_lock_key));
    IF NOT v_acquired THEN
      -- ⚠️ L'attore va scritto ANCHE sulla riga di skip: senza, ogni
      --   sovrapposizione lascerebbe un run senza attore e terrebbe
      --   accesa la vista di presidio per un caso che non e' un difetto.
      -- ⭐ La riga si dichiara SALTATA, chiusa e senza esito
      --   (ok NULL): con ok = TRUE ogni lettore la conterebbe
      --   come una corsa riuscita. Il message e' solo testo.
      INSERT INTO maintenance.job_run_log
          (jobname, stepname, origine, saltata, ended_at, message, agent_host,
           processo_codice, auth_user_id, ruolo_sessione)
      VALUES (p_jobname, p_stepname, p_origine, TRUE, clock_timestamp(),
              'skip: another run in progress',
              COALESCE(p_agent_host, inet_client_addr()::text),
              p_processo_codice, p_auth_user_id, session_user)
      RETURNING job_run_log.id, job_run_log.run_uuid INTO v_id, v_uuid;
      RETURN QUERY SELECT v_id, v_uuid, FALSE;
      RETURN;
    END IF;
  END IF;

  -- ⚠️ Il lucchetto e' di SESSIONE: se l'apertura fallisce (la FK sul
  --   processo, il CHECK sull'origine) il ROLLBACK non lo toglie, e nessuno
  --   chiamera' script.fn_job_run_end. Si rilascia qui, come in
  --   maintenance.fn_run_and_log. OTHERS non comprende l'annullamento
  --   dell'istruzione ne' un ASSERT: si nominano.
  BEGIN
    INSERT INTO maintenance.job_run_log
        (jobname, stepname, origine, agent_host,
         processo_codice, auth_user_id, ruolo_sessione)
    VALUES (p_jobname, p_stepname, p_origine,
            COALESCE(p_agent_host, inet_client_addr()::text),
            p_processo_codice, p_auth_user_id,
            -- chi si e' collegato: la funzione e' DEFINER
            session_user)
    RETURNING job_run_log.id, job_run_log.run_uuid INTO v_id, v_uuid;
  EXCEPTION WHEN OTHERS OR query_canceled OR assert_failure THEN
    IF p_lock_key IS NOT NULL THEN
      PERFORM pg_advisory_unlock(script.fn_chiave_lucchetto_job_run(p_lock_key));
    END IF;
    RAISE;
  END;
  RETURN QUERY SELECT v_id, v_uuid, TRUE;
END;
$function$

COMMENT ON FUNCTION script.fn_job_run_start(p_jobname text, p_origine character varying, p_stepname text, p_lock_key text, p_agent_host text, p_processo_codice text, p_auth_user_id integer)
IS 'Apre una riga su maintenance.job_run_log per un processo HEADLESS (management command / cron / systemd), con un
lucchetto di sessione anti-sovrapposizione opzionale (p_lock_key, il nome della corsia; la chiave la da''
script.fn_chiave_lucchetto_job_run). Scrive l''attore su ogni riga: p_processo_codice (FK verso dbops.processi),
p_auth_user_id (l''utente tecnico dei soli processi DOMINIO) e ruolo_sessione = session_user, chi si e'' collegato
(la funzione e'' DEFINER). Col lucchetto occupato la riga nasce SALTATA (chiusa, ok NULL) e la funzione torna
acquired = false: il chiamante salta il lavoro e NON chiude la corsa (script.fn_job_run_end la rifiuta). Se
l''apertura della corsa fallisce o viene annullata, il lucchetto si rilascia e l''errore si propaga;
altrimenti resta preso fino a script.fn_job_run_end o alla fine della connessione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
