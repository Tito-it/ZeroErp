# ⚙️ Funzione `trgfn_billing_account_guard_reseller_storia`

```sql
CREATE FUNCTION trgfn_billing_account_guard_reseller_storia()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_guard_reseller_storia()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Il reseller cambia (lo dice il WHEN): si giudica la storia.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'trgfn_billing_account_guard_reseller_storia',
        anagrafiche.fn_check_ba_reseller_modificabile(NEW.id));
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_guard_reseller_storia()
IS 'Trigger BEFORE UPDATE OF reseller_soggetto_ruolo_id su anagrafiche.billing_account (a05), quando il valore cambia: un billing account con documenti non cambia reseller (E_BA_RESELLER_CON_STORIA, da anagrafiche.fn_check_ba_reseller_modificabile). Per un altro reseller si apre un billing account nuovo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
