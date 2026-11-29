{% include-markdown "it/dbzero/anagrafiche/manual/vw_vettori_dettaglio.md" %}
# 🔍 View `vw_vettori_dettaglio`

> 📝 **Descrizione**
>
> Una riga per vettore (anagrafiche.vettori) col suo soggetto: codice, descrizione, attivo, ruolo, ragione sociale e identificativi fiscali del soggetto, date di audit. Sorgente della lista configurabile anagrafiche.vettori. security_invoker: chi legge vede il suo perimetro, se una delle tabelle prende la row security.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_vettori_dettaglio
WITH (security_invoker=true) AS
SELECT v.id,
    v.uid,
    v.codice,
    v.descrizione,
    v.attivo,
    v.soggetto_ruolo_id,
    s.id AS soggetto_id,
    s.ragione_sociale_completa,
    s.codice_fiscale,
    s.partita_iva,
    s.id_fiscale_univoco_cf_piva,
    v.data_insert,
    v.data_update
   FROM ((anagrafiche.vettori v
     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = v.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
