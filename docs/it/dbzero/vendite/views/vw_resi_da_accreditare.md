{% include-markdown "it/dbzero/vendite/manual/vw_resi_da_accreditare.md" %}
# 🔍 View `vw_resi_da_accreditare`

> 📝 **Descrizione**
>
> La coda degli accrediti: le righe di reso per cui il conto della merce dichiara un accredito ancora dovuto. È la proiezione di vendite.fn_resi_da_accreditare(NULL, NULL), dove sta la regola: chi legge per documento chiama la funzione coi suoi documenti, chi legge tutto (la lista della coda, vendite.vw_dash_backlog_documenti) legge la vista. Le colonne sono proiettate per nome, coi varchar ricastati alla loro lunghezza. gia_accreditato e blocco_codice dicono se il verbo di accredito si può premere; annullo_blocco_codice dice perché l'annullo dell'accredito è bloccato, NULL se ammesso, dal primo motivo di script.fn_check_accredito_annullabile, la stessa funzione che ferma il verbo. security_invoker: chi legge vede il suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_resi_da_accreditare
WITH (security_invoker=on) AS
SELECT resi_riga_id,
    reso_id,
    reso_uid,
    (reso_numero)::character varying(32) AS reso_numero,
    data,
    emittente_fiscale_id,
    billing_account_id,
    (ba_codice)::character varying(30) AS ba_codice,
    destinatario_soggetto_ruolo_id,
    destinatario_denominazione,
    articolo_id,
    (descrizione)::character varying(200) AS descrizione,
    quantita,
    qta_operativa,
    uom_operativa_id,
    (motivo)::character varying(255) AS motivo,
    ddt_riga_id,
    ddt_id,
    (ddt_numero)::character varying(20) AS ddt_numero,
    ordine_riga_id,
    tenuti,
    fatturati,
    accredito_dovuto,
    etichetta,
    gia_accreditato,
    blocco_codice,
    annullo_blocco_codice,
    reso_anno,
    reso_progressivo,
    ddt_anno,
    (ddt_serie)::character varying(8) AS ddt_serie,
    ddt_progressivo
   FROM vendite.fn_resi_da_accreditare(NULL::bigint[], NULL::bigint[]) q(resi_riga_id, reso_id, reso_uid, reso_numero, data, emittente_fiscale_id, billing_account_id, ba_codice, destinatario_soggetto_ruolo_id, destinatario_denominazione, articolo_id, descrizione, quantita, qta_operativa, uom_operativa_id, motivo, ddt_riga_id, ddt_id, ddt_numero, ordine_riga_id, tenuti, fatturati, accredito_dovuto, etichetta, gia_accreditato, blocco_codice, annullo_blocco_codice, reso_anno, reso_progressivo, ddt_anno, ddt_serie, ddt_progressivo);
```

</div>


---
{% include-markdown "signature-core.md" %}
