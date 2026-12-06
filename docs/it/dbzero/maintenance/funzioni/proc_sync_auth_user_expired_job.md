{% include-markdown "it/dbzero/maintenance/manual/proc_sync_auth_user_expired_job.md" %}
# ⚙️ Procedura `proc_sync_auth_user_expired_job`

```sql
CREATE PROCEDURE proc_sync_auth_user_expired_job()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE PROCEDURE maintenance.proc_sync_auth_user_expired_job()
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'topology', 'pg_temp'
AS $procedure$
BEGIN
    PERFORM maintenance.fn_run_and_log(
        p_jobname  := 'sync_auth_user_expired_daily',
        p_stepname := 'run_sync_auth_user_expired',
        p_sql      := 'SELECT anagrafiche.fn_sync_auth_user_expired();');
END
$procedure$

COMMENT ON PROCEDURE maintenance.proc_sync_auth_user_expired_job()
IS 'La procedura del job pgAgent sync_auth_user_expired_daily: esegue anagrafiche.fn_sync_auth_user_expired, che riallinea django.auth_user.is_active alle vesti utilizzabili oggi nei due versi, passando dal giornale (maintenance.fn_run_and_log): ogni corsa lascia la sua riga, e i presidi dei processi la vedono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
