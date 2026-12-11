# ⚙️ Funzione `trgfn_ubicazioni_guard_ritiro`

```sql
CREATE FUNCTION trgfn_ubicazioni_guard_ritiro()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_ubicazioni_guard_ritiro()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_padre_codice magazzino.ubicazioni.codice%TYPE;
    v_padre_dal    magazzino.ubicazioni.obsoleto_dal%TYPE;
BEGIN
    -- Scopo: un'ubicazione si ritira solo se
    --   script.fn_check_magazzino_ritirabile non trova motivi, e torna in
    --   uso solo se quella che la contiene e' in uso.
    IF TG_OP = 'UPDATE' AND NEW.obsoleto_dal IS NOT DISTINCT FROM OLD.obsoleto_dal THEN
        RETURN NEW;
    END IF;

    IF NEW.obsoleto_dal IS NOT NULL THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'magazzino', 'magazzino.trgfn_ubicazioni_guard_ritiro',
            script.fn_check_magazzino_ritirabile(NEW.magazzino_id, NEW.id, NEW.obsoleto_dal),
            'obsoleto_dal');
        RETURN NEW;
    END IF;

    -- La data si toglie. FOR SHARE: il padre non si ritira mentre la figlia
    -- torna in uso. All'INSERT il padre lo giudica il guard generico.
    IF TG_OP = 'UPDATE' AND NEW.parent_id IS NOT NULL THEN
        SELECT u.codice, u.obsoleto_dal
          INTO v_padre_codice, v_padre_dal
          FROM magazzino.ubicazioni u
         WHERE u.id = NEW.parent_id
           FOR SHARE;
        IF script.fn_e_obsoleto(v_padre_dal) THEN
            PERFORM script.fn_log_and_raise_error(
                'magazzino', 'magazzino.trgfn_ubicazioni_guard_ritiro',
                'E_MAG_UBICAZIONE_PADRE_RITIRATO',
                jsonb_build_object('campo', 'obsoleto_dal',
                                   'ubicazione_id', NEW.id,
                                   'parent_id', NEW.parent_id,
                                   'parent_obsoleto_dal', v_padre_dal),
                NULL::uuid,
                NEW.codice::text, v_padre_codice::text);
        END IF;
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_ubicazioni_guard_ritiro()
IS 'Guard del ritiro di un''ubicazione. Scrivere o cambiare obsoleto_dal chiede che script.fn_check_magazzino_ritirabile non trovi motivi, e solleva il primo. Toglierla chiede che l''ubicazione che la contiene sia in uso (E_MAG_UBICAZIONE_PADRE_RITIRATO): una ritirata non ne contiene una in uso. Riscrivere la stessa data passa. Montata BEFORE INSERT OR UPDATE OF obsoleto_dal.';
```

</div>

---
{% include-markdown "signature-core.md" %}
