# ⚙️ Funzione `trgfn_magazzini_guard_ritiro`

```sql
CREATE FUNCTION trgfn_magazzini_guard_ritiro()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_magazzini_guard_ritiro()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Scopo: il magazzino predefinito e' in uso (attivo e senza data di
    --   ritiro), e un magazzino si ritira solo se
    --   script.fn_check_magazzino_ritirabile non trova motivi.
    -- 1. Il predefinito.
    IF NEW.predefinito AND (NOT NEW.attivo OR NEW.obsoleto_dal IS NOT NULL) THEN
        PERFORM script.fn_log_and_raise_error(
            'magazzino', 'magazzino.trgfn_magazzini_guard_ritiro',
            'E_MAG_PREDEFINITO_NON_IN_USO',
            jsonb_build_object('campo', CASE WHEN NEW.obsoleto_dal IS NOT NULL THEN 'obsoleto_dal' ELSE 'attivo' END,
                               'magazzino_id', NEW.id,
                               'attivo', NEW.attivo,
                               'obsoleto_dal', NEW.obsoleto_dal),
            NULL::uuid,
            NEW.codice::text);
    END IF;

    -- 2. Il ritiro: solo quando la data si scrive o cambia.
    IF NEW.obsoleto_dal IS NULL
       OR (TG_OP = 'UPDATE' AND NEW.obsoleto_dal IS NOT DISTINCT FROM OLD.obsoleto_dal) THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'magazzino', 'magazzino.trgfn_magazzini_guard_ritiro',
        script.fn_check_magazzino_ritirabile(NEW.id, NULL, NEW.obsoleto_dal),
        'obsoleto_dal');

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_magazzini_guard_ritiro()
IS 'Guard del ritiro di un magazzino. Il predefinito e'' in uso: spegnerlo, ritirarlo o nominare predefinito un magazzino spento o ritirato e'' E_MAG_PREDEFINITO_NON_IN_USO. Scrivere o cambiare obsoleto_dal chiede che script.fn_check_magazzino_ritirabile non trovi motivi, e solleva il primo. Riscrivere la stessa data, o toglierla, passa. Montata BEFORE INSERT OR UPDATE OF predefinito, attivo, obsoleto_dal.';
```

</div>

---
{% include-markdown "signature-core.md" %}
