{% include-markdown "it/dbzero/vendite/manual/vw_ordini_vendita_azioni.md" %}
# 🔍 View `vw_ordini_vendita_azioni`

> 📝 **Descrizione**
>
> L'azione «conferma la vendita» sugli ordini, una riga per ordine: le due colonne del motivo (vuote se l'azione e' ammessa), da vendite.fn_check_ordine_vendita_confermabile, la stessa funzione del verbo vendite.fn_ordine_conferma_vendita. Con loro cio' che serve a decidere se mostrare il gesto: cliente_sospeso (il cliente del conto e' sospeso oggi, anagrafiche.fn_cliente_sospeso_del_billing_account) e il segno gia' scritto, quando e da chi. A un cliente sospeso le bolle dell'ordine si emettono solo dopo la conferma. security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_ordini_vendita_azioni
WITH (security_invoker=true) AS
SELECT o.id AS ordine_id,
    anagrafiche.fn_cliente_sospeso_del_billing_account(o.billing_account_id) AS cliente_sospeso,
    o.vendita_confermata_at,
    o.vendita_confermata_da_auth_user_id,
    ((chk.motivi -> 0) ->> 'reason'::text) AS vendita_conferma_blocco_reason,
    ((chk.motivi -> 0) ->> 'reason_key'::text) AS vendita_conferma_blocco_reason_key
   FROM (vendite.ordini o
     CROSS JOIN LATERAL ( SELECT vendite.fn_check_ordine_vendita_confermabile(o.id) AS motivi) chk);
```

</div>


---
{% include-markdown "signature-core.md" %}
