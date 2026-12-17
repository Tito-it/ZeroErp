{% include-markdown "it/dbzero/pagamenti/manual/vw_rate_fuori_capienza.md" %}
# 🔍 View `vw_rate_fuori_capienza`

> 📝 **Descrizione**
>
> Le rate il cui residuo e' uscito dalla banda: i pagamenti in piu', o nel verso sbagliato, che altrimenti non si ritroverebbero. motivo dice quale dei due casi: SOVRA_INCASSATA, il residuo ha cambiato segno rispetto all'importo della rata (e' entrato piu' del dovuto, o si e' rimborsato piu' del credito); MOVIMENTO_CONTRARIO, il residuo supera l'importo della rata in valore assoluto (il denaro e' andato nel verso opposto). La banda si misura su segno e valore assoluto, quindi vale anche per una rata negativa; il verso lo dice il segno di importo_rata, non la natura del documento. Si guardano le rate con un movimento, quelle dei documenti con un movimento senza rata, e quelle con una riga forzata. Contano i movimenti registrati: in_lavorazione e' una colonna da leggere, non un criterio, e lo stesso righe_forzate e motivi_forzatura, che dicono chi l'aveva gia' accettato. Il saldo arriva da pagamenti.fn_get_saldi_rate, chiesto una volta sull'insieme delle rate. security_invoker: ognuno vede le rate del suo perimetro; l'opzione va ripetuta a ogni CREATE OR REPLACE VIEW, che altrimenti la toglie.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pagamenti.vw_rate_fuori_capienza
WITH (security_invoker=on) AS
WITH candidate AS (
         SELECT s.id AS scadenza_id,
            s.fattura_id,
            s.numero_rata,
            s.data_scadenza,
            s.importo
           FROM vendite.fatture_scadenze s
          WHERE ((EXISTS ( SELECT 1
                   FROM pagamenti.vendite_movimenti m
                  WHERE ((m.scadenza_id = s.id) AND (m.attivo IS TRUE)))) OR (EXISTS ( SELECT 1
                   FROM pagamenti.vendite_contabili_righe cr
                  WHERE ((cr.scadenza_id = s.id) AND (cr.attivo IS TRUE) AND (cr.forzata IS TRUE)))) OR (EXISTS ( SELECT 1
                   FROM pagamenti.vendite_movimenti m
                  WHERE ((m.fattura_id = s.fattura_id) AND (m.scadenza_id IS NULL) AND (m.attivo IS TRUE)))))
        )
 SELECT
        CASE
            WHEN ((sign(x.saldo) <> sign(c.importo)) AND (x.saldo <> (0)::numeric)) THEN 'SOVRA_INCASSATA'::text
            ELSE 'MOVIMENTO_CONTRARIO'::text
        END AS motivo,
    c.scadenza_id,
    c.fattura_id,
    f.anno,
    f.serie,
    f.numero AS fattura_numero,
    f.billing_account_id,
    f.emittente_soggetto_ruolo_id,
    c.numero_rata,
    c.data_scadenza,
    c.importo AS importo_rata,
    (c.importo - x.saldo) AS registrato,
    x.saldo AS residuo,
    x.incassato,
    x.in_lavorazione,
    fz.righe_forzate,
    fz.motivi_forzatura,
    vendite.fn_numero_documento_fattura(f.numero, f.serie) AS numero_documento,
    nd.codice_interno AS natura_doc_codice_interno,
    nd.descrizione AS natura_doc_descrizione
   FROM ((((candidate c
     JOIN vendite.fatture f ON ((f.id = c.fattura_id)))
     JOIN config.nature_doc_fiscale nd ON ((nd.id = f.natura_doc_id)))
     JOIN pagamenti.fn_get_saldi_rate(ARRAY( SELECT cd.scadenza_id
           FROM candidate cd)) x(scadenza_id, saldo, in_lavorazione, incassato, has_movimenti) ON ((x.scadenza_id = c.scadenza_id)))
     LEFT JOIN LATERAL ( SELECT (count(*))::integer AS righe_forzate,
            string_agg(NULLIF(btrim(cr.motivo_forzatura), ''::text), ' · '::text ORDER BY cr.id) AS motivi_forzatura
           FROM pagamenti.vendite_contabili_righe cr
          WHERE ((cr.scadenza_id = c.scadenza_id) AND (cr.attivo IS TRUE) AND (cr.forzata IS TRUE))) fz ON (true))
  WHERE (((sign(x.saldo) <> sign(c.importo)) AND (x.saldo <> (0)::numeric)) OR (abs(x.saldo) > abs(c.importo)));
```

</div>


---
{% include-markdown "signature-core.md" %}
