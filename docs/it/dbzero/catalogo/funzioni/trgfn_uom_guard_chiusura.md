{% include-markdown "it/dbzero/catalogo/manual/trgfn_uom_guard_chiusura.md" %}
# ⚙️ Funzione `trgfn_uom_guard_chiusura`

```sql
CREATE FUNCTION trgfn_uom_guard_chiusura()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_uom_guard_chiusura()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- tipo esplicito: le date di una riga di due tabelle diverse.
    v_dal      date := COALESCE((to_jsonb(OLD) ->> 'valido_dal')::date, '-infinity'::date);
    v_al_old   date := (to_jsonb(OLD) ->> 'valido_al')::date;
    v_al_new   date := (to_jsonb(NEW) ->> 'valido_al')::date;
    v_min_al   date;
    -- tipo esplicito: la conversione nei valori del messaggio, e il contesto.
    v_oggetto  text;
    v_contesto jsonb;
    v_articolo catalogo.articoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: la fine nuova di una conversione aperta non toglie giorni gia'
    --   passati: e' vuota oppure da ieri in avanti, la data minima di
    --   script.fn_storia_datata_chiusura (la regola comune con la distinta).
    --   Guard di valore, fase a10: che la conversione non sia gia' finita lo ha
    --   detto la a03 (catalogo.trgfn_uom_guard_storia).
    --   Una fine prima dell'inizio la giudica script.trgfn_guard_date_validita.
    -- Montaggio: BEFORE UPDATE OF valido_al; sulla mappatura fuori la riga base
    --   (WHEN NOT OLD.is_base).
    -- =========================================================
    IF v_al_new IS NOT DISTINCT FROM v_al_old OR v_al_new < v_dal THEN
        RETURN NEW;
    END IF;

    SELECT c.data_min_chiusura
      INTO v_min_al
      FROM script.fn_storia_datata_chiusura((to_jsonb(OLD) ->> 'valido_dal')::date, v_al_old,
                                            script.fn_data_operativa()) c;

    IF v_al_new < v_min_al THEN
        IF TG_TABLE_NAME = 'articoli_uom_operativa' THEN
            v_articolo := (to_jsonb(OLD) ->> 'articolo_id')::uuid;
            v_oggetto  := catalogo.fn_uom_conversione_nome(v_articolo, (to_jsonb(OLD) ->> 'uom_id')::bigint, NULL);
        ELSE
            v_oggetto  := catalogo.fn_uom_conversione_nome(NULL, (to_jsonb(OLD) ->> 'uom_from_id')::bigint,
                                                           (to_jsonb(OLD) ->> 'uom_to_id')::bigint);
        END IF;

        v_contesto := jsonb_build_object(
            'tabella',       TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
            'riga_id',       to_jsonb(OLD) -> 'id',
            'operazione',    TG_OP,
            'campo',         'valido_al',
            'valido_al',     v_al_new,
            'valido_al_min', v_min_al);
        IF v_articolo IS NOT NULL THEN
            v_contesto := v_contesto
                || jsonb_build_object('articolo_id', v_articolo,
                                      'bersaglio', jsonb_build_array(
                                          jsonb_build_object('tipo', 'ARTICOLO', 'id', v_articolo::text)));
        END IF;

        PERFORM script.fn_log_and_raise_error(
            'catalogo', 'catalogo.trgfn_uom_guard_chiusura', 'E_UOM_STORIA_CHIUSURA_RETROATTIVA',
            v_contesto,
            NULL::uuid,
            v_oggetto, to_char(v_min_al, 'DD/MM/YYYY'));
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_uom_guard_chiusura()
IS 'Guard BEFORE UPDATE OF valido_al, fase a10, su catalogo.articoli_uom_operativa (fuori la riga base: WHEN NOT OLD.is_base) e catalogo.unita_misura_conversioni: la fine nuova di una conversione aperta e'' vuota oppure dalla data minima di script.fn_storia_datata_chiusura in avanti, cioe'' da ieri, o dall''inizio se viene dopo; prima toglierebbe giorni gia'' passati -> E_UOM_STORIA_CHIUSURA_RETROATTIVA, campo valido_al, con la conversione (nome di catalogo.fn_uom_conversione_nome) e la prima data ammessa; bersaglio ARTICOLO per la mappatura. Che la conversione non sia gia'' finita lo dice prima catalogo.trgfn_uom_guard_storia (a03); una fine prima dell''inizio la giudica script.trgfn_guard_date_validita. Nessun argomento.';
```

</div>

---
{% include-markdown "signature-core.md" %}
