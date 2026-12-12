{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_billing_account_guard_fittizia_una_utility.md" %}
# ⚙️ Funzione `trgfn_billing_account_guard_fittizia_una_utility`

```sql
CREATE FUNCTION trgfn_billing_account_guard_fittizia_una_utility()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_guard_fittizia_una_utility()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    PERFORM anagrafiche.fn_guard_istanza_fittizia_una_utility(NEW.istanza_utility_id);
    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_guard_fittizia_una_utility()
IS 'Trigger AFTER INSERT su anagrafiche.billing_account: delega ad
anagrafiche.fn_guard_istanza_fittizia_una_utility (E_ISTANZA_FITTIZIA_PIU_UTILITY). Solo INSERT: la
coppia (istanza, utility) del billing account non cambia (E_BA_ISTANZA_IMMUTABILE).';
```

</div>

---
{% include-markdown "signature-core.md" %}
