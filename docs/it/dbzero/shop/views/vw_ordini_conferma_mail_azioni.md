# 🔍 View `vw_ordini_conferma_mail_azioni`

> 📝 **Descrizione**
>
> La conferma per mail degli ordini nati dal negozio, una riga per ordine: lo stato che si mostra (shop.fn_stato_invio: DA_FARE, IN_INVIO, SPEDITA, FALLITA), i tentativi e l'ultimo errore del processo, e le due colonne dell'azione «fai ripartire» (motivo e chiave di testo, vuote se e' ammessa), da shop.fn_check_conferma_mail_ripartibile, la stessa funzione del verbo shop.fn_conferma_mail_riparti. Un ordine scritto da un operatore non ha una riga: non ha una conferma da mandare. security_invoker: l'operatore vede i carrelli dei clienti che vede.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW shop.vw_ordini_conferma_mail_azioni
WITH (security_invoker=true) AS
SELECT k.ordine_id,
    k.id AS carrello_id,
    shop.fn_stato_invio(k.conferma_stato, k.conferma_email_id) AS conferma_mail_stato,
    k.conferma_tentativi AS conferma_mail_tentativi,
    k.conferma_ultimo_errore AS conferma_mail_ultimo_errore,
    ((rip.motivi -> 0) ->> 'reason'::text) AS riparti_blocco_reason,
    ((rip.motivi -> 0) ->> 'reason_key'::text) AS riparti_blocco_reason_key
   FROM (shop.carrelli k
     CROSS JOIN LATERAL ( SELECT shop.fn_check_conferma_mail_ripartibile(k.ordine_id) AS motivi) rip)
  WHERE (k.ordine_id IS NOT NULL);
```

</div>


---
{% include-markdown "signature-core.md" %}
