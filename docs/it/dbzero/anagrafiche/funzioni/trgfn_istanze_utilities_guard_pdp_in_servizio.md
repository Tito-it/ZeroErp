{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_utilities_guard_pdp_in_servizio.md" %}
# ⚙️ Funzione `trgfn_istanze_utilities_guard_pdp_in_servizio`

```sql
CREATE FUNCTION trgfn_istanze_utilities_guard_pdp_in_servizio()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF TG_OP = 'INSERT' OR NEW.pdp_id IS DISTINCT FROM OLD.pdp_id THEN
        PERFORM anagrafiche.fn_guard_pdp_in_servizio(NEW.pdp_id, 'pdp_id');
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio()
IS 'BEFORE INSERT OR UPDATE su anagrafiche.istanze_utilities: un''istanza non nasce e non passa
su un punto di prelievo staccato o dismesso (anagrafiche.fn_guard_pdp_in_servizio,
E_PDP_FUORI_SERVIZIO). L''istanza che c''e'' gia'' resta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
