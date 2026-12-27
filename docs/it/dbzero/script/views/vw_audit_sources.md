{% include-markdown "it/dbzero/script/manual/vw_audit_sources.md" %}
# 🔍 View `vw_audit_sources`

> 📝 **Descrizione**
>
> Le tabelle dello storico consultabili dal drawer di amministrazione, dal registro dbops.audit_sources, solo le attive: code, label_key, area_funzionale, storico_table. ⚠️ code e' l'identita' logica della sorgente, quella su cui l'API ordina e filtra; il nome fisico della tabella e' storico_table, e chi costruisce una query dinamica legge quello, mai code: i due possono differire. ⛔ Chi modifica questa vista usa CREATE OR REPLACE: un DROP porterebbe via i GRANT dei ruoli applicativi.

> 🔐 **Sicurezza**: definer (default delle viste) — le tabelle sotto si leggono con i privilegi dell'owner `zeroerp_owner`, e la RLS che vale e' la sua, non quella di chi interroga.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW script.vw_audit_sources AS
SELECT code,
    label_key,
    area_funzionale,
    storico_table
   FROM dbops.audit_sources
  WHERE (attivo = true)
  ORDER BY code;
```

</div>


---
{% include-markdown "signature-core.md" %}
