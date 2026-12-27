{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_billing_account_guard_conto_gia_presente.md" %}
# ⚙️ Funzione `trgfn_billing_account_guard_conto_gia_presente`

```sql
CREATE FUNCTION trgfn_billing_account_guard_conto_gia_presente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_guard_conto_gia_presente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    PERFORM anagrafiche.fn_guard_istanza_conto_gia_presente(NEW.istanza_utility_id, NEW.utility_id);
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_guard_conto_gia_presente()
IS 'Trigger BEFORE INSERT su anagrafiche.billing_account: delega ad anagrafiche.fn_guard_istanza_conto_gia_presente (E_ISTANZA_CONTO_GIA_PRESENTE). Dopo la coerenza fra il soggetto del conto e quello dell''istanza: su un''istanza di un altro soggetto parla quella. Solo INSERT: la coppia (istanza, utility) del billing account non cambia (E_BA_ISTANZA_IMMUTABILE).';
```

</div>

---
{% include-markdown "signature-core.md" %}
