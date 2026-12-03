{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_billing_account_gen_codice.md" %}
# ⚙️ Funzione `trgfn_billing_account_gen_codice`

```sql
CREATE FUNCTION trgfn_billing_account_gen_codice()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_gen_codice()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$ BEGIN   IF (NEW.codice IS NULL OR btrim(NEW.codice::text) = '') THEN     NEW.codice := script.fn_generate_codice('billing_account');   END IF;   RETURN NEW; END; $function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_gen_codice()
IS 'Trigger BEFORE INSERT OR UPDATE su anagrafiche.billing_account: se il codice manca o e'' vuoto lo genera script.fn_generate_codice(''billing_account''). Un codice dato da chi scrive resta il suo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
