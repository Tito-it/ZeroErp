{% include-markdown "it/dbzero/config/manual/trgfn_area_model_relations_guard_un_livello.md" %}
# ⚙️ Funzione `trgfn_area_model_relations_guard_un_livello`

```sql
CREATE FUNCTION trgfn_area_model_relations_guard_un_livello()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_area_model_relations_guard_un_livello()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: tenere a due i livelli delle relazioni fra oggetti: chi e' figlio non e' padre.
-- Solleva: E_OGGETTO_PADRE_E_FIGLIO, col nome dell'oggetto che farebbe le due parti.
DECLARE
    v_app_label  config.area_model_relations.padre_app_label%TYPE;
    v_model_name config.area_model_relations.padre_model_name%TYPE;
    v_campo      text;  -- il nome di una colonna: nessuna colonna di cui sia il riflesso
BEGIN
    IF EXISTS (SELECT 1
                 FROM config.area_model_relations r
                WHERE r.id <> NEW.id
                  AND r.figlio_app_label  = NEW.padre_app_label
                  AND r.figlio_model_name = NEW.padre_model_name) THEN
        v_app_label  := NEW.padre_app_label;
        v_model_name := NEW.padre_model_name;
        v_campo      := 'padre_model_name';
    ELSIF EXISTS (SELECT 1
                    FROM config.area_model_relations r
                   WHERE r.id <> NEW.id
                     AND r.padre_app_label  = NEW.figlio_app_label
                     AND r.padre_model_name = NEW.figlio_model_name) THEN
        v_app_label  := NEW.figlio_app_label;
        v_model_name := NEW.figlio_model_name;
        v_campo      := 'figlio_model_name';
    END IF;

    IF v_campo IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'config', 'config.trgfn_area_model_relations_guard_un_livello',
            'E_OGGETTO_PADRE_E_FIGLIO',
            jsonb_build_object('campo', v_campo,
                               'padre',  format('%s.%s', NEW.padre_app_label, NEW.padre_model_name),
                               'figlio', format('%s.%s', NEW.figlio_app_label, NEW.figlio_model_name)),
            NULL::uuid,
            format('%s.%s', v_app_label, v_model_name));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_area_model_relations_guard_un_livello()
IS 'Guard BEFORE INSERT OR UPDATE di config.area_model_relations: le relazioni fra oggetti hanno due livelli soli, quindi un oggetto che e'' figlio in una riga non e'' padre in un''altra, e viceversa. Solleva E_OGGETTO_PADRE_E_FIGLIO col nome dell''oggetto. In modifica la riga non si confronta con se stessa. La relazione di un oggetto con se stesso la ferma la CHECK della tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
