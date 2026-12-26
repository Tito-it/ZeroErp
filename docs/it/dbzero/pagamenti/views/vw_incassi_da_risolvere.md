{% include-markdown "it/dbzero/pagamenti/manual/vw_incassi_da_risolvere.md" %}
# 🔍 View `vw_incassi_da_risolvere`

> 📝 **Descrizione**
>
> Gli incassi rimasti aperti dopo la registrazione: le righe sotto una distinta registrata (is_registrata) che si ripensano (script.fn_check_riga_ripensabile risponde vuoto) e non chiedono la fattura, con la situazione DA_ATTRIBUIRE (denaro nostro di cliente ignoto: stato con movimento che non chiede la fattura) o NON_NOSTRO (scartata con lo scarto ancora aperto). Ne escono, perche' la check le esclude, le righe eliminate o ripensate, gli storni e le scartate chiuse. chiusura_scarto_blocco_reason e chiusura_scarto_blocco_reason_key portano il primo motivo di script.fn_check_scarto_chiudibile (NULL se lo scarto si chiude; NON_SCARTATA per il denaro da attribuire). Il gesto che chiude la riga e' il ripensamento (pagamenti.fn_ripensa_righe), e per la scartata anche la chiusura (pagamenti.fn_chiudi_scartata). security_invoker: l'operatore vede le righe del suo perimetro, con la policy delle righe e delle distinte.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pagamenti.vw_incassi_da_risolvere
WITH (security_invoker=true) AS
SELECT cr.id AS contabile_riga_id,
    cr.contabile_id,
    c.codice AS contabile_codice,
    c.emittente_soggetto_ruolo_id,
    c.centro_riscossione_id,
    c.ente_incasso_id,
    c.data_contabile,
    cr.riferimento_ente,
    cr.data_pagamento,
    cr.data_valuta,
    cr.data_operazione,
    cr.importo,
    cr.motivo_sospeso,
        CASE
            WHEN (st.ha_movimento IS TRUE) THEN 'DA_ATTRIBUIRE'::text
            ELSE 'NON_NOSTRO'::text
        END AS situazione,
    ((chi.motivi -> 0) ->> 'reason'::text) AS chiusura_scarto_blocco_reason,
    ((chi.motivi -> 0) ->> 'reason_key'::text) AS chiusura_scarto_blocco_reason_key,
    c.anno AS contabile_anno,
    c.progressivo AS contabile_progressivo
   FROM (((((pagamenti.vendite_contabili_righe cr
     JOIN pagamenti.vendite_contabili c ON ((c.id = cr.contabile_id)))
     JOIN pagamenti.vendite_contabili_stati cs ON ((cs.id = c.stato_id)))
     JOIN pagamenti.vendite_contabili_righe_stati st ON ((st.id = cr.stato_id)))
     CROSS JOIN LATERAL ( SELECT script.fn_check_riga_ripensabile(cr.id) AS motivi) rip)
     CROSS JOIN LATERAL ( SELECT script.fn_check_scarto_chiudibile(cr.id) AS motivi) chi)
  WHERE ((cs.is_registrata IS TRUE) AND ((st.ha_movimento IS NOT TRUE) OR (st.richiede_abbinamento IS FALSE)) AND (rip.motivi = '[]'::jsonb));
```

</div>


---
{% include-markdown "signature-core.md" %}
