{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_conti_legami_guard_ruolo_acceso.md" %}
# ⚙️ Funzione `trgfn_conti_legami_guard_ruolo_acceso`

```sql
CREATE FUNCTION trgfn_conti_legami_guard_ruolo_acceso()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_conti_legami_guard_ruolo_acceso()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_acceso      anagrafiche.vw_soggetti_ruoli_stato.acceso%TYPE;
    v_tipo        config.tipi_ruoli.descrizione%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: il legame di un ruolo con un conto nasce su un ruolo
    --   acceso (anagrafiche.vw_soggetti_ruoli_stato.acceso).
    --   Montata BEFORE INSERT: il ruolo del legame non si cambia.
    -- ⭐ Acceso, non utilizzabile: l'azienda ritirata incassa.
    -- ⚠️ Un ruolo spento dopo resta sui suoi legami: il verso
    --   opposto non c'e', per scelta.
    -- =========================================================
    SELECT s.acceso, tr.descrizione
      INTO v_acceso, v_tipo
      FROM anagrafiche.vw_soggetti_ruoli_stato s
      JOIN config.tipi_ruoli tr ON tr.id = s.tipo_ruolo_id
     WHERE s.soggetto_ruolo_id = NEW.soggetto_ruolo_id;
    -- ruolo assente: lo rifiuta la FK, col suo messaggio
    IF NOT FOUND OR v_acceso THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database',
        TG_NAME,
        'E_CONTO_LEGAME_RUOLO_SPENTO',
        jsonb_build_object(
            'soggetto_ruolo_id', NEW.soggetto_ruolo_id,
            'conto_bancario_id', NEW.conto_bancario_id,
            'campo',             'soggetto_ruolo_id'
        ),
        NULL::uuid,
        VARIADIC ARRAY[v_tipo::text]
    );
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_conti_legami_guard_ruolo_acceso()
IS 'Guard: il legame di un ruolo con un conto (anagrafiche.soggetti_ruoli_conti_bancari) nasce su un ruolo acceso, letto da anagrafiche.vw_soggetti_ruoli_stato.acceso -> E_CONTO_LEGAME_RUOLO_SPENTO, campo soggetto_ruolo_id, VARIADIC la descrizione del tipo di ruolo. Acceso e non utilizzabile: un''azienda ritirata incassa, e il suo conto e'' una conseguenza. Montata BEFORE INSERT: il ruolo del legame non si cambia. Un ruolo spento dopo resta sui suoi legami (nessun verso opposto). Un ruolo assente lo rifiuta la FK. Lettura da invocante.';
```

</div>

---
{% include-markdown "signature-core.md" %}
