{% include-markdown "it/dbzero/catalogo/manual/trgfn_articoli_uom_operativa_guard_base_ferma.md" %}
# ⚙️ Funzione `trgfn_articoli_uom_operativa_guard_base_ferma`

```sql
CREATE FUNCTION trgfn_articoli_uom_operativa_guard_base_ferma()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_uom_operativa_guard_base_ferma()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la riga dell'unita' base di un articolo non si spegne e non si toglie:
--   e' l'unita' in cui l'articolo si conta. Nessuno stato la riapre, quindi
--   fase a03, prima della chiave inesistente (a09) e dei guard di valore (a10).
--   La riaccensione di una base spenta passa. Passa la sua cancellazione quando
--   l'articolo non c'e' piu' (ON DELETE CASCADE).
--   Che la riga base non cambi unita', articolo ne' is_base lo dice il
--   lucchetto di colonna (dbops.automation_lock_columns); fattore 1 e nessuna
--   data il CHECK chk_articoli_uom_operativa_base_fissa; la nascita
--   catalogo.trgfn_articoli_uom_operativa_guard_base (a10).
-- Montaggio: BEFORE UPDATE OF attivo OR DELETE, WHEN OLD.is_base.
DECLARE
    v_codice     catalogo.articoli.codice%TYPE;
    v_uom_codice catalogo.unita_misura.codice%TYPE;
    -- tipo esplicito: il NOME della colonna da evidenziare nel form.
    v_campo      text;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_campo := 'uom_id';
    ELSIF OLD.attivo IS TRUE AND NEW.attivo IS NOT TRUE THEN
        v_campo := 'attivo';
    ELSE
        RETURN NEW;
    END IF;

    SELECT a.codice, u.codice INTO v_codice, v_uom_codice
      FROM catalogo.articoli a
      LEFT JOIN catalogo.unita_misura u ON u.id = a.uom_id
     WHERE a.id = OLD.articolo_id;

    -- Articolo che non c'e' piu': e' la sua cancellazione, e la riga base va
    -- con lui.
    IF NOT FOUND THEN
        RETURN OLD;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'catalogo', 'catalogo.trgfn_articoli_uom_operativa_guard_base_ferma',
        'E_UOM_RIGA_BASE_IMMUTABILE',
        jsonb_build_object(
            'campo',       v_campo,
            'operazione',  TG_OP,
            'articolo_id', OLD.articolo_id,
            'riga_id',     OLD.id,
            'bersaglio',   jsonb_build_array(
                               jsonb_build_object('tipo', 'ARTICOLO', 'id', OLD.articolo_id::text))),
        NULL::uuid,
        COALESCE(v_uom_codice, '—'), COALESCE(v_codice, '—'));
    RETURN NULL;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_uom_operativa_guard_base_ferma()
IS 'Guard BEFORE UPDATE OF attivo OR DELETE di catalogo.articoli_uom_operativa, fase a03, montato WHEN OLD.is_base: la riga dell''unita'' base di un articolo non si spegne e non si toglie (E_UOM_RIGA_BASE_IMMUTABILE, campo attivo o uom_id, coi codici dell''unita'' base e dell''articolo; bersaglio l''articolo). La riaccensione di una base spenta passa; passa la cancellazione quando l''articolo non c''e'' piu'' (ON DELETE CASCADE). Che la riga base non cambi unita'', articolo ne'' is_base lo dice il lucchetto di colonna (dbops.automation_lock_columns, con la porta di manutenzione); fattore 1 e nessuna data il CHECK chk_articoli_uom_operativa_base_fissa; la nascita catalogo.trgfn_articoli_uom_operativa_guard_base (a10).';
```

</div>

---
{% include-markdown "signature-core.md" %}
