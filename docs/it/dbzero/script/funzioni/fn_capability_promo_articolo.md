{% include-markdown "it/dbzero/script/manual/fn_capability_promo_articolo.md" %}
# ⚙️ Funzione `fn_capability_promo_articolo`

```sql
CREATE FUNCTION fn_capability_promo_articolo(p_promo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_capability_promo_articolo(p_promo_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo:
--   Capability della promo articolo per il dettaglio: lo stato temporale,
--   se la promo si modifica e perche' no, le colonne ferme e le date minime
--   del form. La regola non sta qui: la dice vendite.fn_promo_vincoli_temporali,
--   la stessa sede che leggono i due guard della promo
--   (vendite.trgfn_promo_articoli_guard_campi_fermi,
--   vendite.trgfn_promo_articoli_guard_data_driven). Il form propone cio' che
--   il guard accetta (linee-guida-sql §12.2 punto 1).
--   Una promo SCADUTA non si modifica (tutte le colonne di dominio sono
--   ferme): can_update falso, col motivo.
--   NULL se la promo non esiste.
DECLARE
    v_dal     vendite.promo_articoli.valido_dal%TYPE;
    v_al      vendite.promo_articoli.valido_al%TYPE;
    v_today   CONSTANT date := script.fn_data_operativa();
    v_stato   text;    -- esito di vendite.fn_promo_vincoli_temporali, nessuna colonna
    v_ferme   text[];  -- nomi di colonna, dalla stessa funzione
    v_min_dal vendite.promo_articoli.valido_dal%TYPE;
    v_min_al  vendite.promo_articoli.valido_al%TYPE;
BEGIN
    SELECT pa.valido_dal, pa.valido_al
      INTO v_dal, v_al
      FROM vendite.promo_articoli pa
     WHERE pa.id = p_promo_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    SELECT v.stato_temporale, v.colonne_ferme, v.min_valido_dal, v.min_valido_al
      INTO v_stato, v_ferme, v_min_dal, v_min_al
      FROM vendite.fn_promo_vincoli_temporali(v_dal, v_al, v_today) v;

    RETURN jsonb_build_object(
        'stato_temporale',     v_stato,
        'can_update',          v_stato <> 'SCADUTA',
        'can_update_reason',   CASE WHEN v_stato = 'SCADUTA' THEN 'PROMO_SCADUTA_IMMUTABILE' END,
        'non_editable_fields', to_jsonb(v_ferme),
        'min_valido_dal',      v_min_dal::text,
        'min_valido_al',       v_min_al::text
    );
END;
$function$

COMMENT ON FUNCTION script.fn_capability_promo_articolo(p_promo_id bigint)
IS 'Capability della promo articolo per il dettaglio: stato_temporale (FUTURA, INIZIATA, SCADUTA), can_update e can_update_reason (PROMO_SCADUTA_IMMUTABILE su una scaduta), non_editable_fields (le colonne ferme), min_valido_dal e min_valido_al (le date minime del form, vuote sulla colonna ferma). Legge la regola da vendite.fn_promo_vincoli_temporali, la stessa sede dei due guard della promo (vendite.trgfn_promo_articoli_guard_campi_fermi, vendite.trgfn_promo_articoli_guard_data_driven): il form propone cio'' che il guard accetta. NULL se la promo non esiste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
