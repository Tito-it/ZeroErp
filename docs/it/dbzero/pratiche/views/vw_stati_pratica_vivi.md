{% include-markdown "it/dbzero/pratiche/manual/vw_stati_pratica_vivi.md" %}
# 🔍 View `vw_stati_pratica_vivi`

> 📝 **Descrizione**
>
> Gli stati di una pratica ancora viva: quelli che hanno almeno una transizione in uscita attiva in config.transizioni_stati_pratiche. Uno stato che non c'e' e' terminale: la pratica e' conclusa e i suoi flussi sono fermi. Nessuno stato e' scritto per nome. Sede unica della regola: la leggono la coda di lavoro, l'agenda, le richieste all'amministratore e il guard pratiche.trgfn_flussi_guard_pratica_terminale. Si usa come insieme: stato_id IN (SELECT stato_id FROM ...). security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pratiche.vw_stati_pratica_vivi
WITH (security_invoker=true) AS
SELECT id AS stato_id,
    codice_interno
   FROM config.stati_pratiche sp
  WHERE (EXISTS ( SELECT 1
           FROM config.transizioni_stati_pratiche t
          WHERE ((t.stato_da_id = sp.id) AND t.attivo)));
```

</div>


---
{% include-markdown "signature-core.md" %}
