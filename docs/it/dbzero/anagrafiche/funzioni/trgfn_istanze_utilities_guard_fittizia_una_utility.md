{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_utilities_guard_fittizia_una_utility.md" %}
# ⚙️ Funzione `trgfn_istanze_utilities_guard_fittizia_una_utility`

```sql
CREATE FUNCTION trgfn_istanze_utilities_guard_fittizia_una_utility()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    PERFORM anagrafiche.fn_guard_istanza_fittizia_una_utility(NEW.id);
    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility()
IS 'Trigger AFTER UPDATE su anagrafiche.istanze_utilities, quando l''istanza diventa fittizia: delega
ad anagrafiche.fn_guard_istanza_fittizia_una_utility (E_ISTANZA_FITTIZIA_PIU_UTILITY).';
```

</div>

---
{% include-markdown "signature-core.md" %}
