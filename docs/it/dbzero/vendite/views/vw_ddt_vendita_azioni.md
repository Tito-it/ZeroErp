{% include-markdown "it/dbzero/vendite/manual/vw_ddt_vendita_azioni.md" %}
# 🔍 View `vw_ddt_vendita_azioni`

> 📝 **Descrizione**
>
> L'azione «conferma la vendita» sulle bolle, una riga per bolla: le due colonne del motivo (vuote se l'azione e' ammessa), da vendite.fn_check_ddt_vendita_confermabile, la stessa funzione del verbo vendite.fn_ddt_conferma_vendita. Con loro cliente_sospeso (il cliente del conto e' sospeso oggi), vendita_confermata (il segno che vale per l'emissione: quello degli ordini che la bolla evade, o il suo se non nasce da un ordine, vendite.fn_ddt_vendita_confermata) e il segno scritto sulla bolla, quando e da chi. security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_ddt_vendita_azioni
WITH (security_invoker=true) AS
SELECT d.id AS ddt_id,
    anagrafiche.fn_cliente_sospeso_del_billing_account(d.billing_account_id) AS cliente_sospeso,
    vendite.fn_ddt_vendita_confermata(d.id) AS vendita_confermata,
    d.vendita_confermata_at,
    d.vendita_confermata_da_auth_user_id,
    ((chk.motivi -> 0) ->> 'reason'::text) AS vendita_conferma_blocco_reason,
    ((chk.motivi -> 0) ->> 'reason_key'::text) AS vendita_conferma_blocco_reason_key
   FROM (vendite.ddt d
     CROSS JOIN LATERAL ( SELECT vendite.fn_check_ddt_vendita_confermabile(d.id) AS motivi) chk);
```

</div>


---
{% include-markdown "signature-core.md" %}
