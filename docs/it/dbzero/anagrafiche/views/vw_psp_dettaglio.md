{% include-markdown "it/dbzero/anagrafiche/manual/vw_psp_dettaglio.md" %}
# 🔍 View `vw_psp_dettaglio`

> 📝 **Descrizione**
>
> Una riga per PSP (anagrafiche.psp) col suo soggetto: codice, descrizione, attivo, ruolo, ragione sociale e identificativi fiscali del soggetto, date di audit, e canali_attivi, i canali di pagamenti.enti_incasso accesi e non ritirati sul ruolo del PSP che chi legge vede (i canali hanno la row security; il guard di spegnimento anagrafiche.trgfn_psp_guard_enti_incasso_attivi li conta tutti). Sorgente della lista configurabile pagamenti.psp. security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_psp_dettaglio
WITH (security_invoker=true) AS
SELECT p.id,
    p.uid,
    p.codice,
    p.descrizione,
    p.attivo,
    p.soggetto_ruolo_id,
    s.id AS soggetto_id,
    s.ragione_sociale_completa,
    s.codice_fiscale,
    s.partita_iva,
    s.id_fiscale_univoco_cf_piva,
    p.data_insert,
    p.data_update,
    COALESCE(c.canali_attivi, (0)::bigint) AS canali_attivi
   FROM (((anagrafiche.psp p
     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = p.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
     LEFT JOIN ( SELECT e.soggetto_ruolo_id,
            count(*) AS canali_attivi
           FROM pagamenti.enti_incasso e
          WHERE ((e.attivo IS TRUE) AND (NOT script.fn_e_obsoleto(e.obsoleto_dal)))
          GROUP BY e.soggetto_ruolo_id) c ON ((c.soggetto_ruolo_id = p.soggetto_ruolo_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
