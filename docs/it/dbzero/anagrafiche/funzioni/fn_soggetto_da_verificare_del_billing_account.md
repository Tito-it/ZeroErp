{% include-markdown "it/dbzero/anagrafiche/manual/fn_soggetto_da_verificare_del_billing_account.md" %}
# ⚙️ Funzione `fn_soggetto_da_verificare_del_billing_account`

```sql
CREATE FUNCTION fn_soggetto_da_verificare_del_billing_account(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_soggetto_da_verificare_del_billing_account(p_billing_account_id bigint)
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
BEGIN ATOMIC
 SELECT anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(p_billing_account_id) AS fn_soggetto_da_verificare_del_billing_account_visibile;
END

COMMENT ON FUNCTION anagrafiche.fn_soggetto_da_verificare_del_billing_account(p_billing_account_id bigint)
IS 'Il soggetto del billing account, se porta il segno da_verificare (anagrafiche.soggetti.da_verificare); NULL se e'' verificato, se il conto non c''e'' o se l''id e'' NULL. Pura, non solleva. E'' la porta della regola: chiama il nucleo, anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile, che dentro la porta legge come il proprietario. SECURITY DEFINER: legge anche il conto fuori dal perimetro di chi chiama, e risponde solo l''id del soggetto da verificare. La leggono i freni dei documenti fiscali, script.fn_check_fattura_emettibile e shop.trgfn_ricevute_guard_soggetto_da_verificare. Il cruscotto dell''emissione chiama il nucleo, non la porta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
