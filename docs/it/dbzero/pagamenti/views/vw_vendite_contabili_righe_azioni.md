{% include-markdown "it/dbzero/pagamenti/manual/vw_vendite_contabili_righe_azioni.md" %}
# 🔍 View `vw_vendite_contabili_righe_azioni`

> 📝 **Descrizione**
>
> Le azioni di riga sulle righe contabili dopo la registrazione: una riga per riga contabile (contabile_riga_id, con la sua contabile_id). ripensamento_blocco_reason / ripensamento_blocco_reason_key: il primo motivo di script.fn_check_riga_ripensabile, la check che pagamenti.fn_ripensa_righe solleva (DISTINTA_NON_REGISTRATA, NON_ATTIVA, STORNO, GIA_RIPENSATA, SCARTO_CHIUSO, STATO). chiusura_scarto_blocco_reason / chiusura_scarto_blocco_reason_key: il primo motivo di script.fn_check_scarto_chiudibile, la check che pagamenti.fn_chiudi_scartata solleva (DISTINTA_NON_REGISTRATA, NON_ATTIVA, NON_SCARTATA, GIA_CHIUSA, RIPENSATA). NULL = il gesto si puo' proporre. Una riga c'e' se chi legge vede la riga e la sua distinta: chi vede la riga solo dall'emittente della fattura non la trova, e non ha azioni da proporre. E' la superficie delle azioni RIPENSA_RIGA_CONTABILE e CHIUDI_SCARTO_RIGA_CONTABILE nel registro config.azioni_riga. security_invoker: l'operatore vede le righe del suo perimetro. Si filtra per contabile_riga_id o contabile_id; le colonne della riga stanno nelle viste di dettaglio della distinta e in pagamenti.vw_incassi_da_risolvere.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pagamenti.vw_vendite_contabili_righe_azioni
WITH (security_invoker=true) AS
SELECT cr.id AS contabile_riga_id,
    c.id AS contabile_id,
    ((rip.motivi -> 0) ->> 'reason'::text) AS ripensamento_blocco_reason,
    ((rip.motivi -> 0) ->> 'reason_key'::text) AS ripensamento_blocco_reason_key,
    ((chi.motivi -> 0) ->> 'reason'::text) AS chiusura_scarto_blocco_reason,
    ((chi.motivi -> 0) ->> 'reason_key'::text) AS chiusura_scarto_blocco_reason_key
   FROM (((pagamenti.vendite_contabili_righe cr
     JOIN pagamenti.vendite_contabili c ON ((c.id = cr.contabile_id)))
     CROSS JOIN LATERAL ( SELECT script.fn_check_riga_ripensabile(cr.id) AS motivi) rip)
     CROSS JOIN LATERAL ( SELECT script.fn_check_scarto_chiudibile(cr.id) AS motivi) chi);
```

</div>


---
{% include-markdown "signature-core.md" %}
