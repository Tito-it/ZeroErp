{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_utilities_guard_pdp_con_cliente.md" %}
# ⚙️ Funzione `trgfn_istanze_utilities_guard_pdp_con_cliente`

```sql
CREATE FUNCTION trgfn_istanze_utilities_guard_pdp_con_cliente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_utilities_guard_pdp_con_cliente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    PERFORM anagrafiche.fn_guard_istanza_pdp_con_cliente(
        NEW.id, OLD.pdp_id, NEW.pdp_id);
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_utilities_guard_pdp_con_cliente()
IS 'BEFORE UPDATE su anagrafiche.istanze_utilities, quando pdp_id cambia: delega ad
anagrafiche.fn_guard_istanza_pdp_con_cliente (E_ISTANZA_PDP_CON_CLIENTE).';
```

</div>

---
{% include-markdown "signature-core.md" %}
