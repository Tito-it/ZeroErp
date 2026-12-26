{% include-markdown "it/dbzero/anagrafiche/manual/vw_resellers_dettaglio.md" %}
# 🔍 View `vw_resellers_dettaglio`

> 📝 **Descrizione**
>
> Una riga per reseller (anagrafiche.resellers), cioe' per soggetto e azienda, col suo soggetto: codice, descrizione, attivo, ritiro (obsoleto_dal), ruolo, ragione sociale e identificativi fiscali del soggetto, l'azienda della riga (emittente_soggetto_ruolo_id, emittente_ragione_sociale), date di audit. Sorgente della lista configurabile anagrafiche.resellers e del dettaglio del reseller. security_invoker: vale la row security di anagrafiche.resellers, e l'operatore vede i reseller delle aziende del suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_resellers_dettaglio
WITH (security_invoker=true) AS
SELECT r.id,
    r.uid,
    r.codice,
    r.descrizione,
    r.attivo,
    r.obsoleto_dal,
    r.soggetto_ruolo_id,
    s.id AS soggetto_id,
    s.ragione_sociale_completa,
    s.codice_fiscale,
    s.partita_iva,
    s.id_fiscale_univoco_cf_piva,
    r.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    r.data_insert,
    r.data_update
   FROM ((((anagrafiche.resellers r
     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = r.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
     JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = r.emittente_soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
