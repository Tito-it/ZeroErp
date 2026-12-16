{% include-markdown "it/dbzero/pagamenti/manual/trgfn_enti_incasso_guard_ritiro.md" %}
# ⚙️ Funzione `trgfn_enti_incasso_guard_ritiro`

```sql
CREATE FUNCTION trgfn_enti_incasso_guard_ritiro()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_enti_incasso_guard_ritiro()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: un canale si ritira solo se script.fn_check_ente_incasso_ritirabile
    --   non trova motivi. Solo quando la data si scrive o cambia.
    -- DEFINER: la check legge le distinte, che hanno la row security.
    IF NEW.obsoleto_dal IS NULL
       OR (TG_OP = 'UPDATE' AND NEW.obsoleto_dal IS NOT DISTINCT FROM OLD.obsoleto_dal) THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', 'pagamenti.trgfn_enti_incasso_guard_ritiro',
        script.fn_check_ente_incasso_ritirabile(NEW.id, NEW.obsoleto_dal),
        'obsoleto_dal');

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_enti_incasso_guard_ritiro()
IS 'Guard del ritiro di un canale d''incasso: scrivere o cambiare obsoleto_dal chiede che script.fn_check_ente_incasso_ritirabile non trovi motivi, e solleva il primo. Riscrivere la stessa data, o toglierla, passa. SECURITY DEFINER: conta anche le distinte che chi scrive non vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
