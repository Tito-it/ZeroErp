{% include-markdown "it/dbzero/anagrafiche/manual/fn_soggetto_da_verificare_del_billing_account_visibile.md" %}
# ⚙️ Funzione `fn_soggetto_da_verificare_del_billing_account_visibile`

```sql
CREATE FUNCTION fn_soggetto_da_verificare_del_billing_account_visibile(p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(p_billing_account_id bigint)
 RETURNS uuid
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT s.id
    FROM ((anagrafiche.billing_account ba
      JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = ba.soggetto_ruolo_id)))
      JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
   WHERE ((ba.id = fn_soggetto_da_verificare_del_billing_account_visibile.p_billing_account_id) AND s.da_verificare);
END

COMMENT ON FUNCTION anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(p_billing_account_id bigint)
IS 'Il soggetto del billing account, se porta il segno da_verificare (anagrafiche.soggetti.da_verificare), per quanto chi chiama vede: e'' il corpo della regola. NULL se e'' verificato, se il conto non c''e'', se l''id e'' NULL o se il conto e'' fuori dal perimetro di chi chiama. Pura, non solleva. SECURITY INVOKER: la chiama il cruscotto dell''emissione, vendite.vw_dash_competenza_gruppi, che resta nella catena della RLS. I freni la raggiungono dalla porta DEFINER, anagrafiche.fn_soggetto_da_verificare_del_billing_account.';
```

</div>

---
{% include-markdown "signature-core.md" %}
