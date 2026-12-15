{% include-markdown "it/dbzero/pagamenti/manual/vw_eccedenze_da_sistemare.md" %}
# 🔍 View `vw_eccedenze_da_sistemare`

> 📝 **Descrizione**
>
> L'elenco del processo rimborsi: i documenti che hanno incassato (o restituito) piu' del dovuto, una riga per documento. Si accoppia con pagamenti.sistemazioni: la vista dice che cosa c'e' da fare, la tabella che cosa si e' deciso. La regola dell'eccedenza, il verso e la parte disponibile sono di pagamenti.fn_get_eccedenze_fatture, chiesta una volta sull'insieme dei documenti con almeno un movimento; un documento a totale zero con un residuo e' nell'elenco. residuo = il saldo col suo segno; eccedenza = il suo valore assoluto; eccedenza_disponibile = la parte che nessuna decisione confermata ha ancora impegnato; chi_e_in_credito = CLIENTE se il residuo e' negativo, AZIENDA se positivo. eccedenza_cliente = la posizione NETTA del cliente presso quell'emittente, sommata sui suoi documenti in eccedenza: positiva se in credito e' il cliente, negativa se lo e' l'azienda. documenti_cliente = quanti sono. I due contatori sistemazioni_in_bozza e sistemazioni_confermate segnalano e non filtrano: un documento sparisce quando il denaro e' registrato, perche' i saldi si leggono e non si conservano. security_invoker: la vista legge tabelle con le policy, e ognuno vede i documenti del suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pagamenti.vw_eccedenze_da_sistemare
WITH (security_invoker=on) AS
WITH candidate AS (
         SELECT f.id AS fattura_id,
            f.numero,
            f.data,
            f.totale_a_pagare,
            f.emittente_soggetto_ruolo_id,
            f.billing_account_id,
            ba.soggetto_ruolo_id AS cliente_soggetto_ruolo_id
           FROM (vendite.fatture f
             JOIN anagrafiche.billing_account ba ON ((ba.id = f.billing_account_id)))
          WHERE ((f.totale_a_pagare IS NOT NULL) AND (EXISTS ( SELECT 1
                   FROM pagamenti.vendite_movimenti m
                  WHERE ((m.fattura_id = f.id) AND (m.attivo IS TRUE)))))
        ), con_eccedenza AS (
         SELECT c.fattura_id,
            c.numero,
            c.data,
            c.totale_a_pagare,
            c.emittente_soggetto_ruolo_id,
            c.billing_account_id,
            c.cliente_soggetto_ruolo_id,
            e.saldo,
            e.eccedenza,
            e.eccedenza_disponibile,
            e.chi_e_in_credito
           FROM (candidate c
             JOIN pagamenti.fn_get_eccedenze_fatture(ARRAY( SELECT cd.fattura_id
                   FROM candidate cd)) e(fattura_id, saldo, eccedenza, eccedenza_disponibile, chi_e_in_credito) ON ((e.fattura_id = c.fattura_id)))
          WHERE (e.eccedenza > (0)::numeric)
        )
 SELECT fattura_id,
    numero AS fattura_numero,
    data AS fattura_data,
    emittente_soggetto_ruolo_id,
    cliente_soggetto_ruolo_id,
    billing_account_id,
    totale_a_pagare,
    saldo AS residuo,
    eccedenza,
    chi_e_in_credito,
    sum((- saldo)) OVER (PARTITION BY cliente_soggetto_ruolo_id, emittente_soggetto_ruolo_id) AS eccedenza_cliente,
    count(*) OVER (PARTITION BY cliente_soggetto_ruolo_id, emittente_soggetto_ruolo_id) AS documenti_cliente,
    ( SELECT count(*) AS count
           FROM pagamenti.sistemazioni s
          WHERE ((s.fattura_origine_id = ce.fattura_id) AND ((s.stato)::text = 'BOZZA'::text))) AS sistemazioni_in_bozza,
    ( SELECT count(*) AS count
           FROM pagamenti.sistemazioni s
          WHERE ((s.fattura_origine_id = ce.fattura_id) AND ((s.stato)::text = 'CONFERMATA'::text))) AS sistemazioni_confermate,
    eccedenza_disponibile
   FROM con_eccedenza ce;
```

</div>


---
{% include-markdown "signature-core.md" %}
