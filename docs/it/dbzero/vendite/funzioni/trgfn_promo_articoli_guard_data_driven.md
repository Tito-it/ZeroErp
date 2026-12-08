{% include-markdown "it/dbzero/vendite/manual/trgfn_promo_articoli_guard_data_driven.md" %}
# ⚙️ Funzione `trgfn_promo_articoli_guard_data_driven`

```sql
CREATE FUNCTION trgfn_promo_articoli_guard_data_driven()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_promo_articoli_guard_data_driven()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: le date di una promo non vanno nel passato. Una data che si scrive
--   ha i minimi di una promo che nasce, letti da
--   vendite.fn_promo_vincoli_temporali (la stessa sede della capability del
--   form): l'inizio dal giorno dopo, la fine dal giorno stesso
--   (E_PROMO_RETROATTIVA). All'INSERT l'inizio; in modifica, un inizio
--   CAMBIATO e una fine CAMBIATA. Fase a10: e' il valore. Non serve sapere lo
--   stato della promo: cio' che una promo scaduta o iniziata non cambia lo
--   rifiuta prima, in a03, vendite.trgfn_promo_articoli_guard_campi_fermi.
--   L'inizio arriva qui cambiato solo su una promo futura, la fine solo su una
--   non scaduta.
DECLARE
    v_today   CONSTANT date := script.fn_data_operativa();
    v_min_dal vendite.promo_articoli.valido_dal%TYPE;
    v_min_al  vendite.promo_articoli.valido_al%TYPE;
BEGIN
    SELECT v.min_valido_dal, v.min_valido_al
      INTO v_min_dal, v_min_al
      FROM vendite.fn_promo_vincoli_temporali(NULL, NULL, v_today) v;

    IF TG_OP = 'INSERT' THEN
        IF NEW.valido_dal < v_min_dal THEN
            PERFORM script.fn_log_and_raise_error(
                'database',
                TG_NAME::text,
                'E_PROMO_RETROATTIVA',
                jsonb_build_object(
                    'op',     'INSERT',
                    'campo',  'valido_dal',
                    'valore', NEW.valido_dal,
                    'oggi',   v_today
                ),
                NULL::uuid,
                'valido_dal',
                NEW.valido_dal::text,
                v_today::text
            );
        END IF;
        RETURN NEW;
    END IF;

    IF NEW.valido_dal IS DISTINCT FROM OLD.valido_dal
       AND NEW.valido_dal < v_min_dal THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME::text,
            'E_PROMO_RETROATTIVA',
            jsonb_build_object(
                'op',     'UPDATE',
                'campo',  'valido_dal',
                'valore', NEW.valido_dal,
                'oggi',   v_today
            ),
            NULL::uuid,
            'valido_dal',
            NEW.valido_dal::text,
            v_today::text
        );
    END IF;
    IF NEW.valido_al IS DISTINCT FROM OLD.valido_al
       AND NEW.valido_al < v_min_al THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME::text,
            'E_PROMO_RETROATTIVA',
            jsonb_build_object(
                'op',     'UPDATE',
                'campo',  'valido_al',
                'valore', NEW.valido_al,
                'oggi',   v_today
            ),
            NULL::uuid,
            'valido_al',
            NEW.valido_al::text,
            v_today::text
        );
    END IF;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_promo_articoli_guard_data_driven()
IS 'Guard BEFORE INSERT OR UPDATE di vendite.promo_articoli, fase a10: le date non vanno nel passato. Una data che si scrive ha i minimi di una promo che nasce, letti da vendite.fn_promo_vincoli_temporali (la sede della capability del form): l''inizio dal giorno dopo il giorno operativo, la fine dal giorno stesso -> E_PROMO_RETROATTIVA. All''INSERT l''inizio; in modifica un inizio cambiato e una fine cambiata. Cio'' che una promo scaduta o iniziata non cambia lo dice prima, in a03, vendite.trgfn_promo_articoli_guard_campi_fermi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
