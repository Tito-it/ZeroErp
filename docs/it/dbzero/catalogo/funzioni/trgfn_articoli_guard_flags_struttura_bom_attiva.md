{% include-markdown "it/dbzero/catalogo/manual/trgfn_articoli_guard_flags_struttura_bom_attiva.md" %}
# ⚙️ Funzione `trgfn_articoli_guard_flags_struttura_bom_attiva`

```sql
CREATE FUNCTION trgfn_articoli_guard_flags_struttura_bom_attiva()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: i flag di struttura di un articolo (is_composito, is_solo_componente,
--   requires_serial) non si cambiano finche' una distinta li legge. Fase a05:
--   la distinta si chiude, e il flag torna libero; parla prima della chiave
--   inesistente (a09) e dei guard di valore (a10). Tre check, ognuno col SUO
--   predicato catalogo.fn_*, lo stesso che chiama la regola gemella del form
--   in dbops.lock_columns_conditional:
--   1. is_composito / requires_serial: padre di una distinta in vigore o
--      futura (fn_articolo_padre_di_distinta_da_oggi)
--      -> E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA;
--   2. is_solo_componente: componente di una distinta in vigore
--      (fn_articolo_componente_di_distinta_in_vigore)
--      -> E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA;
--   3. is_composito false -> true: componente di una distinta in vigore o
--      futura (fn_articolo_primo_padre_da_oggi): la distinta ha un livello
--      solo -> E_BOM_COMPONENTE_DIVENTA_COMPOSITO.
-- Se il valore non cambia il predicato non si chiama.
DECLARE
    v_codice_padre catalogo.articoli.codice%TYPE;
    -- tipo esplicito: il NOME di una colonna di questa tabella, per il form e
    -- per la frase; nessuna colonna ne porta il tipo.
    v_campo        text;
BEGIN
    -- Check 1: is_composito e/o requires_serial cambiano, e l'articolo e'
    -- padre di una distinta in vigore o futura.
    IF OLD.is_composito IS DISTINCT FROM NEW.is_composito
       OR OLD.requires_serial IS DISTINCT FROM NEW.requires_serial THEN

        IF catalogo.fn_articolo_padre_di_distinta_da_oggi(NEW.id) THEN
            v_campo := CASE WHEN OLD.is_composito IS DISTINCT FROM NEW.is_composito
                            THEN 'is_composito' ELSE 'requires_serial' END;
            PERFORM script.fn_log_and_raise_error(
                'catalogo',
                'catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva',
                'E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA',
                jsonb_build_object(
                    'campo',       v_campo,
                    'articolo_id', NEW.id,
                    'ruolo',       'PADRE'),
                NULL::uuid,
                v_campo,
                NEW.codice
            );
        END IF;
    END IF;

    -- Check 2: is_solo_componente cambia, e l'articolo e' componente di una
    -- distinta in vigore.
    IF OLD.is_solo_componente IS DISTINCT FROM NEW.is_solo_componente THEN

        IF catalogo.fn_articolo_componente_di_distinta_in_vigore(NEW.id) THEN
            PERFORM script.fn_log_and_raise_error(
                'catalogo',
                'catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva',
                'E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA',
                jsonb_build_object(
                    'campo',       'is_solo_componente',
                    'articolo_id', NEW.id,
                    'ruolo',       'COMPONENTE'),
                NULL::uuid,
                'is_solo_componente',
                NEW.codice
            );
        END IF;
    END IF;

    -- Check 3: l'articolo diventa composito (false -> true) ed e' componente
    -- di una distinta in vigore o futura. Il padre nel messaggio e' il primo
    -- per codice: uno basta a dire dove guardare.
    IF NEW.is_composito AND NOT OLD.is_composito THEN

        v_codice_padre := catalogo.fn_articolo_primo_padre_da_oggi(NEW.id);

        IF v_codice_padre IS NOT NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'catalogo',
                'catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva',
                'E_BOM_COMPONENTE_DIVENTA_COMPOSITO',
                jsonb_build_object(
                    'campo',        'is_composito',
                    'articolo_id',  NEW.id,
                    'codice_padre', v_codice_padre),
                NULL::uuid,
                NEW.codice,
                v_codice_padre
            );
        END IF;
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva()
IS 'Guard BEFORE UPDATE OF is_composito, is_solo_componente, requires_serial di catalogo.articoli, fase a05: i flag di struttura non si cambiano finche'' una distinta li legge (la distinta si chiude, e il flag torna libero). Check 1: is_composito e requires_serial non si cambiano se l''articolo e'' padre di una distinta in vigore o futura (catalogo.fn_articolo_padre_di_distinta_da_oggi). Check 2: is_solo_componente non si cambia se l''articolo e'' componente di una distinta in vigore (catalogo.fn_articolo_componente_di_distinta_in_vigore). Codice dei due: E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA, col campo e il codice dell''articolo. Check 3: un articolo che e'' componente di una distinta in vigore o futura non diventa composito (is_composito da false a true), perche'' la distinta ha un livello solo: E_BOM_COMPONENTE_DIVENTA_COMPOSITO, campo is_composito, col primo padre per codice nel messaggio (catalogo.fn_articolo_primo_padre_da_oggi). E'' il lato articolo di catalogo.trgfn_articoli_componenti_guard_componente. I tre predicati sono gli stessi delle regole gemelle per il form in dbops.lock_columns_conditional: guard e form rispondono uguale. Parla prima di catalogo.trgfn_articoli_guard_struttura_se_usato, che ferma gli stessi flag per un altro uso (i documenti) e ha una porta di correzione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
