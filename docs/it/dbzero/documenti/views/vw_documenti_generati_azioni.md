{% include-markdown "it/dbzero/documenti/manual/vw_documenti_generati_azioni.md" %}
# 🔍 View `vw_documenti_generati_azioni`

> 📝 **Descrizione**
>
> Le azioni di riga sui documenti stampati: una riga per documento (documento_generato_id). invia_email_blocco_reason / invia_email_blocco_reason_key: il primo motivo di script.fn_check_invia_email_documento, la check che config.fn_email_bozza_da_documento solleva (AZIENDA_NON_SCELTA, SUPERATO, FATTURA_NON_INVIATA_SDI, SENZA_FILE, in quest'ordine). NULL = il gesto si puo' proporre. E' la superficie dell'azione INVIA_EMAIL_DOCUMENTO nel registro config.azioni_riga. security_invoker: ognuno vede i documenti del suo perimetro. Si filtra per documento_generato_id; le colonne del documento stanno in documenti.documenti_generati.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW documenti.vw_documenti_generati_azioni
WITH (security_invoker=true) AS
SELECT d.id AS documento_generato_id,
    ((inv.motivi -> 0) ->> 'reason'::text) AS invia_email_blocco_reason,
    ((inv.motivi -> 0) ->> 'reason_key'::text) AS invia_email_blocco_reason_key
   FROM (documenti.documenti_generati d
     CROSS JOIN LATERAL ( SELECT script.fn_check_invia_email_documento(d.id) AS motivi) inv);
```

</div>


---
{% include-markdown "signature-core.md" %}
