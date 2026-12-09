{% include-markdown "it/dbzero/vendite/manual/trgfn_promo_articoli_guard_campi_fermi.md" %}
# ⚙️ Funzione `trgfn_promo_articoli_guard_campi_fermi`

```sql
CREATE FUNCTION trgfn_promo_articoli_guard_campi_fermi()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_promo_articoli_guard_campi_fermi()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: cio' che di una promo non si cambia piu', secondo lo stato che
--   le date di partenza (OLD) dicono contro il giorno operativo:
--   - SCADUTA: nessuna colonna di dominio cambia (E_PROMO_SCADUTA_IMMUTABILE);
--   - INIZIATA: cambiano solo descrizione, fine e meta
--     (E_PROMO_INIZIATA_CAMPI_RISTRETTI).
--   Lo stato e le colonne ferme non stanno qui: li dice
--   vendite.fn_promo_vincoli_temporali, la stessa sede da cui la capability
--   del form (script.fn_capability_promo_articolo) disegna i campi fermi.
--   Il tempo non torna indietro: una promo iniziata non torna futura, una
--   scaduta non torna in corso. Fase a03, prima della chiave inesistente
--   (a09) e dei guard di valore (a10): l'articolo ammesso, le date
--   (vendite.trgfn_promo_articoli_guard_data_driven), lo spegnimento.
DECLARE
    v_today   CONSTANT date := script.fn_data_operativa();
    v_stato   text;    -- esito di vendite.fn_promo_vincoli_temporali, nessuna colonna
    v_ferme   text[];  -- nomi di colonna, dalla stessa funzione
    v_nuova   jsonb := to_jsonb(NEW);
    v_vecchia jsonb := to_jsonb(OLD);
BEGIN
    SELECT v.stato_temporale, v.colonne_ferme
      INTO v_stato, v_ferme
      FROM vendite.fn_promo_vincoli_temporali(OLD.valido_dal, OLD.valido_al, v_today) v;

    -- Nessuna colonna ferma cambia (una promo futura non ne ha): passa.
    IF NOT EXISTS (SELECT 1
                     FROM unnest(v_ferme) AS c(colonna)
                    WHERE v_nuova -> c.colonna IS DISTINCT FROM v_vecchia -> c.colonna) THEN
        RETURN NEW;
    END IF;

    IF v_stato = 'SCADUTA' THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME::text,
            'E_PROMO_SCADUTA_IMMUTABILE',
            jsonb_build_object(
                'promo_id',  OLD.id,
                'codice',    OLD.codice,
                'valido_al', OLD.valido_al,
                'oggi',      v_today
            ),
            NULL::uuid,
            OLD.id::text,
            OLD.valido_al::text,
            v_today::text
        );
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database',
        TG_NAME::text,
        'E_PROMO_INIZIATA_CAMPI_RISTRETTI',
        jsonb_build_object(
            'promo_id',   OLD.id,
            'codice',     OLD.codice,
            'valido_dal', OLD.valido_dal,
            'oggi',       v_today
        ),
        NULL::uuid,
        OLD.id::text,
        OLD.valido_dal::text,
        v_today::text
    );

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_promo_articoli_guard_campi_fermi()
IS 'Guard BEFORE UPDATE di vendite.promo_articoli, fase a03: su una promo SCADUTA nessuna colonna di dominio cambia -> E_PROMO_SCADUTA_IMMUTABILE; su una promo INIZIATA cambiano solo descrizione, fine e meta -> E_PROMO_INIZIATA_CAMPI_RISTRETTI. Lo stato e le colonne ferme li legge da vendite.fn_promo_vincoli_temporali, sulle date di partenza (OLD) contro script.fn_data_operativa: la stessa sede della capability del form (script.fn_capability_promo_articolo). Il tempo non torna indietro: parla prima della chiave inesistente e dei guard di valore, fra cui vendite.trgfn_promo_articoli_guard_data_driven (niente date nel passato).';
```

</div>

---
{% include-markdown "signature-core.md" %}
