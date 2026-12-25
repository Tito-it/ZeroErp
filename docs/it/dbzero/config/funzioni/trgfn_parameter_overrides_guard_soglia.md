{% include-markdown "it/dbzero/config/manual/trgfn_parameter_overrides_guard_soglia.md" %}
# ⚙️ Funzione `trgfn_parameter_overrides_guard_soglia`

```sql
CREATE FUNCTION trgfn_parameter_overrides_guard_soglia()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_parameter_overrides_guard_soglia()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- =========================================================
-- Scopo: gli override di una soglia di autorizzazione
--   (config.parameters.soglia_autorizzazione) li scrive solo
--   chi amministra: inserimento, modifica, cancellazione,
--   qualunque ambito, anche a riga spenta.
-- UPDATE: conta il parametro di prima e quello di dopo.
-- Parametro assente: lo giudica la FK, qui passa.
-- =========================================================
DECLARE
    v_prima         config.parameter_overrides.parameter_id%TYPE;
    v_dopo          config.parameter_overrides.parameter_id%TYPE;
    v_auth_user_id  config.parameter_overrides.django_user_id%TYPE;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        v_prima := OLD.parameter_id;
    END IF;
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        v_dopo := NEW.parameter_id;
    END IF;

    IF EXISTS (
        SELECT 1
          FROM config.parameters p
         WHERE p.id IN (v_prima, v_dopo)
           AND p.soglia_autorizzazione
    ) THEN
        v_auth_user_id := script.fn_utente_di_sessione(
            'config.trgfn_parameter_overrides_guard_soglia');

        -- Senza utente passa solo il proprietario (migrate, manutenzione).
        IF v_auth_user_id IS NOT NULL
           OR NOT script.fn_is_proprietario_tabella(TG_RELID) THEN
            PERFORM script.fn_guard_super_admin(v_auth_user_id);
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_parameter_overrides_guard_soglia()
IS 'Guard di config.parameter_overrides (a10, BEFORE INSERT OR UPDATE OR DELETE): gli override di un parametro che è una soglia di autorizzazione (config.parameters.soglia_autorizzazione = true) li inserisce, modifica e cancella solo un super admin, secondo script.fn_guard_super_admin; altrimenti E_PERMESSO_NEGATO. Vale per ogni ambito (utente, gruppo, categoria cliente, emittente, funzione) e anche per una riga spenta. In UPDATE conta il parametro di prima e quello di dopo: un override non si sposta né verso una soglia né via da una soglia. La cancellazione è compresa perché togliere un override restrittivo alza la soglia. Senza utente in sessione passa solo il proprietario della tabella (script.fn_is_proprietario_tabella). Parametro assente: lo giudica la chiave esterna. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
