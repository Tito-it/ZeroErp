{% include-markdown "it/dbzero/anagrafiche/manual/vw_stiva_movimenti_dettaglio.md" %}
# 🔍 View `vw_stiva_movimenti_dettaglio`

> 📝 **Descrizione**
>
> Le righe del registro dei movimenti di plafond di un titolo IVA, per il drawer di dettaglio: il movimento, il tipo di titolo, il legame dell'annullo nei due versi (che cosa annulla, chi lo annulla, coi flag is_annullo e is_annullato) e il motivo di blocco dell'annullo. annullo_blocco_codice e la sua reason_key vengono da script.fn_check_annullo_movimento_titolo_iva, la stessa che anagrafiche.fn_annulla_movimento_titolo_iva interroga per sollevare: pulsante spento e rifiuto non possono divergere. La colonna porta il reason (codice macchina), non il codice d'errore; NULL = annullo ammesso. Il perimetro passa da anagrafiche.soggetti_titoli_iva, da cui arrivano azienda e soggetto. La vista proietta e il chiamante filtra: nessun filtro e nessun ordinamento. La check si invoca una volta per riga (LATERAL), come per ogni azione di riga. security_invoker=on.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_stiva_movimenti_dettaglio
WITH (security_invoker=on) AS
SELECT m.id,
    m.titolo_iva_id,
    t.soggetto_id,
    t.emittente_fiscale_id,
    tt.codice_interno AS tipo_titolo_codice_interno,
    tt.descrizione AS tipo_titolo_descrizione,
    m.tipo_movimento,
    m.imponibile,
    m.data_movimento,
    m.fattura_id,
    m.fattura_riga_id,
    m.motivo,
    m.annulla_movimento_id,
    ann.id AS annullato_da_movimento_id,
    (ann.id IS NOT NULL) AS is_annullato,
    (m.annulla_movimento_id IS NOT NULL) AS is_annullo,
    blk.reason AS annullo_blocco_codice,
    blk.reason_key AS annullo_blocco_reason_key,
    m.meta,
    m.tx_id,
    m.data_insert,
    m.user_insert,
    m.data_update,
    m.user_update
   FROM ((((anagrafiche.soggetti_titoli_iva_movimenti m
     JOIN anagrafiche.soggetti_titoli_iva t ON ((t.id = m.titolo_iva_id)))
     LEFT JOIN config.tipi_titolo_iva tt ON ((tt.id = t.tipo_titolo_iva_id)))
     LEFT JOIN anagrafiche.soggetti_titoli_iva_movimenti ann ON ((ann.annulla_movimento_id = m.id)))
     CROSS JOIN LATERAL ( SELECT (((script.fn_check_annullo_movimento_titolo_iva(m.id) -> 0) ->> 'reason'::text))::character varying AS reason,
            (((script.fn_check_annullo_movimento_titolo_iva(m.id) -> 0) ->> 'reason_key'::text))::character varying AS reason_key) blk);
```

</div>


---
{% include-markdown "signature-core.md" %}
