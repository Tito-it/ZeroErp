{% include-markdown "it/dbzero/script/manual/fn_chiave_lucchetto_job_run.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_job_run`

```sql
CREATE FUNCTION fn_chiave_lucchetto_job_run(p_lock_key text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_chiave_lucchetto_job_run(p_lock_key text)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT pg_catalog.hashtextextended('script.job_run:' || p_lock_key, 0);
$function$

COMMENT ON FUNCTION script.fn_chiave_lucchetto_job_run(p_lock_key text)
IS 'La chiave del lucchetto di sessione (pg_advisory_lock) di una corsia dei lavori headless: p_lock_key e'' il nome
della corsia scelto dal chiamante. Sede unica: script.fn_job_run_start lo prende e script.fn_job_run_end lo
rilascia, e due copie della chiave che divergono lascerebbero il lucchetto preso senza errore. Lo spazio e''
distinto da quello di maintenance.fn_run_and_log: i due canali sono indipendenti. Una corsia NULL da'' NULL
(nessun lucchetto). Resta eseguibile dall''app: e'' un calcolo che non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
