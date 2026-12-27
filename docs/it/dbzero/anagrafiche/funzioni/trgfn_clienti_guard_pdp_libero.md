{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_clienti_guard_pdp_libero.md" %}
# ⚙️ Funzione `trgfn_clienti_guard_pdp_libero`

```sql
CREATE FUNCTION trgfn_clienti_guard_pdp_libero()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_guard_pdp_libero()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_campo text := 'istanza_utility_id';  -- il nome della colonna da accendere
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.pdp_id IS NOT DISTINCT FROM OLD.pdp_id THEN
            IF NEW.periodo IS NOT DISTINCT FROM OLD.periodo THEN
                RETURN NEW;
            END IF;
            -- Il punto e' quello di prima: a sovrapporsi e' una data.
            v_campo := CASE WHEN NEW.data_attivazione IS DISTINCT FROM OLD.data_attivazione
                            THEN 'data_attivazione' ELSE 'data_chiusura' END;
        END IF;
    END IF;

    PERFORM anagrafiche.fn_guard_pdp_libero_nel_periodo(
        NEW.pdp_id, NEW.periodo, NEW.id, v_campo, NEW.istanza_utility_id);
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_guard_pdp_libero()
IS 'Trigger BEFORE INSERT OR UPDATE su anagrafiche.clienti: delega ad anagrafiche.fn_guard_pdp_libero_nel_periodo (E_PDP_OCCUPATO) quando il cliente nasce, cambia punto di prelievo o cambia periodo. Il campo è istanza_utility_id, da cui viene il punto; se cambia solo il periodo, la data che lo cambia. Gira dopo i trigger che scrivono pdp_id e periodo, e dopo il controllo del punto in servizio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
