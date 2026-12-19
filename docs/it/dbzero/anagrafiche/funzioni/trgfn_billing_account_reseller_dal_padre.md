# ⚙️ Funzione `trgfn_billing_account_reseller_dal_padre`

```sql
CREATE FUNCTION trgfn_billing_account_reseller_dal_padre()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_reseller_dal_padre()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Alla nascita di un figlio senza reseller, proporgli
    --   quello del padre: una famiglia ha un reseller solo.
    --   Non solleva (a01): il reseller diverso, e quello
    --   ritirato, li giudicano i guard che vengono dopo.
    -- =========================================================
    IF NEW.reseller_soggetto_ruolo_id IS NULL
       AND NEW.parent_account_id IS NOT NULL THEN
        NEW.reseller_soggetto_ruolo_id :=
            anagrafiche.fn_reseller_del_billing_account(NEW.parent_account_id);
    END IF;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_reseller_dal_padre()
IS 'Trigger BEFORE INSERT su anagrafiche.billing_account (a01, default proposto): un figlio che nasce senza reseller prende quello del padre (anagrafiche.fn_reseller_del_billing_account). Un reseller indicato non si tocca. Non solleva: il reseller diverso da quello del padre lo rifiuta anagrafiche.fn_guard_albero_ba_reseller, quello ritirato il guard generico del ritirato. Solo alla nascita: in modifica il padre preso da un figlio senza reseller lo giudica il guard della famiglia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
