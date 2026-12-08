{% include-markdown "it/dbzero/catalogo/manual/trgfn_articoli_uom_operativa_guard_base.md" %}
# ⚙️ Funzione `trgfn_articoli_uom_operativa_guard_base`

```sql
CREATE FUNCTION trgfn_articoli_uom_operativa_guard_base()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_uom_operativa_guard_base()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_uom_articolo  catalogo.articoli.uom_id%TYPE;
    v_codice        catalogo.articoli.codice%TYPE;
    v_uom_codice    catalogo.unita_misura.codice%TYPE;
    -- tipo esplicito: il NOME della colonna da evidenziare nel form.
    v_campo         text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La riga dell'unita' base nasce sull'unita' dell'articolo, e accesa.
    --   Guard di valore, fase a10, solo all'INSERT. Fattore 1 e nessuna data
    --   li tiene il CHECK chk_articoli_uom_operativa_base_fissa; dopo la
    --   nascita la riga base e' ferma: il lucchetto di colonna (unita',
    --   articolo, is_base) e catalogo.trgfn_articoli_uom_operativa_guard_base_ferma
    --   (non si spegne, non si toglie), in a03.
    -- Montaggio: BEFORE INSERT, WHEN NEW.is_base.
    -- =========================================================
    SELECT a.uom_id, a.codice INTO v_uom_articolo, v_codice
      FROM catalogo.articoli a
     WHERE a.id = NEW.articolo_id;
    -- Articolo inesistente: lo dice la chiave inesistente (a09).
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    IF NEW.uom_id IS DISTINCT FROM v_uom_articolo THEN
        v_campo := 'uom_id';
    ELSIF NEW.attivo IS NOT TRUE THEN
        v_campo := 'attivo';
    ELSE
        RETURN NEW;
    END IF;

    SELECT u.codice INTO v_uom_codice
      FROM catalogo.unita_misura u
     WHERE u.id = v_uom_articolo;

    PERFORM script.fn_log_and_raise_error(
        'catalogo', 'catalogo.trgfn_articoli_uom_operativa_guard_base',
        'E_UOM_RIGA_BASE_NASCITA_ERRATA',
        jsonb_build_object(
            'campo',       v_campo,
            'operazione',  TG_OP,
            'articolo_id', NEW.articolo_id,
            'bersaglio',   jsonb_build_array(
                               jsonb_build_object('tipo', 'ARTICOLO', 'id', NEW.articolo_id::text))),
        NULL::uuid,
        COALESCE(v_codice, '—'), COALESCE(v_uom_codice, '—'));
    RETURN NULL;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_uom_operativa_guard_base()
IS 'Guard BEFORE INSERT di catalogo.articoli_uom_operativa, fase a10, montato WHEN NEW.is_base: la riga dell''unita'' base nasce sull''unita'' dell''articolo (catalogo.articoli.uom_id) e accesa -> E_UOM_RIGA_BASE_NASCITA_ERRATA, campo uom_id o attivo, coi codici dell''articolo e della sua unita''; bersaglio l''articolo. Fattore 1 e nessuna data li tiene il CHECK chk_articoli_uom_operativa_base_fissa; la riga la crea catalogo.trgfn_articoli_seed_uom_base. Dopo la nascita la riga base e'' ferma: unita'', articolo e is_base per il lucchetto di colonna, «non si spegne e non si toglie» per catalogo.trgfn_articoli_uom_operativa_guard_base_ferma (a03).';
```

</div>

---
{% include-markdown "signature-core.md" %}
