{% include-markdown "it/dbzero/maintenance/manual/proc_automations_lock_columns_job.md" %}
# ⚙️ Procedura `proc_automations_lock_columns_job`

```sql
CREATE PROCEDURE proc_automations_lock_columns_job()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE PROCEDURE maintenance.proc_automations_lock_columns_job()
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'topology', 'pg_temp'
AS $procedure$
  BEGIN
    -- La famiglia dei guard di riga: il lucchetto delle colonne, il
    -- guard delle date di validita' (DATE_VALIDITA), il codice in
    -- maiuscolo (CODICE_MAIUSCOLO), il seed di primo impianto
    -- (SEED_PRIMO_IMPIANTO) e la chiave che il padre non ha
    -- (PADRI_ESISTENTI). Ogni runner converge: crea, rigenera, toglie.
    PERFORM maintenance.fn_run_and_log(
      p_jobname  := 'automations_lock_columns',
      p_stepname := 'run_automations_lock_columns',
      p_sql      := 'SELECT dbops.fn_run_automations_lock_columns(''SCHEDULED'', NULL, false); ' ||
                   'SELECT dbops.fn_run_automations_date_validita(''SCHEDULED'', NULL, false); ' ||
                   'SELECT dbops.fn_run_automations_codice_maiuscolo(''SCHEDULED'', NULL, false); ' ||
                   'SELECT dbops.fn_run_automations_seed_primo_impianto(''SCHEDULED'', NULL, false); ' ||
                   'SELECT dbops.fn_run_automations_padri_esistenti(''SCHEDULED'', NULL, false);',
      p_lock_key := hashtext('automations_lock_columns')
    );
  END;
$procedure$

COMMENT ON PROCEDURE maintenance.proc_automations_lock_columns_job()
IS 'Wrapper del processo automations_lock_columns: in una sola corsa esegue in modo SCHEDULED, su tutto l''ambito, cinque runner della famiglia dei trigger di riga che nascono dalla struttura delle tabelle, passando da maintenance.fn_run_and_log, che registra la corsa in maintenance.job_run_log sotto il codice del processo e tiene un advisory lock contro due corse sovrapposte. Non aggiunge logica. dbops.fn_run_automations_lock_columns porta i trigger di lock di colonna al registro dichiarato, e se un lock vivo blocca una colonna che il registro non nomina si ferma con E_LOCK_COLUMNS prima di ogni DDL; dbops.fn_run_automations_date_validita monta, sulle tabelle con valido_dal e valido_al, il guard che rifiuta una fine precedente all''inizio; dbops.fn_run_automations_codice_maiuscolo porta il trigger che salva il codice in maiuscolo, tranne le eccezioni di dbops.automazione_codice_eccezioni; dbops.fn_run_automations_seed_primo_impianto porta il guard del seed di primo impianto; dbops.fn_run_automations_padri_esistenti porta, su ogni tabella con una FK monocolonna, il trigger che rifiuta una chiave che il padre non ha, tranne le eccezioni di dbops.automazione_padri_eccezioni. Ognuno crea, rigenera e toglie. Le istruzioni stanno nella stessa transazione e lasciano una riga sola nel giornale: se una si ferma, le successive quella volta non girano. Lo chiamano il job pgAgent automations_lock_columns e la convergenza del rilascio (dbops.processi.ci_ordine). SECURITY DEFINER: gira come il proprietario, non come il ruolo con cui si collega pgAgent.';
```

</div>

---
{% include-markdown "signature-core.md" %}
