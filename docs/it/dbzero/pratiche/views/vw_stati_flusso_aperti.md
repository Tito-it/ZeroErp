{% include-markdown "it/dbzero/pratiche/manual/vw_stati_flusso_aperti.md" %}
# 🔍 View `vw_stati_flusso_aperti`

> 📝 **Descrizione**
>
> Gli stati di uno step ancora aperto: quelli che hanno almeno una transizione in uscita attiva in config.transizioni_stati_flussi_pratiche. Uno stato che non c'e' e' terminale: lo step e' concluso. Nessuno stato e' scritto per nome; uno step sospeso o in errore e' ancora aperto. Sede unica della regola: la leggono pratiche.fn_pratica_flussi_aperti, e con lei la chiusura della pratica, e pratiche.fn_agenda_voci. Si usa come insieme: stato_id IN (SELECT stato_id FROM ...). La gemella per la pratica e' pratiche.vw_stati_pratica_vivi. security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pratiche.vw_stati_flusso_aperti
WITH (security_invoker=true) AS
SELECT id AS stato_id,
    codice_interno
   FROM config.stati_flussi_pratiche sf
  WHERE (EXISTS ( SELECT 1
           FROM config.transizioni_stati_flussi_pratiche t
          WHERE ((t.stato_da_id = sf.id) AND t.attivo)));
```

</div>


---
{% include-markdown "signature-core.md" %}
