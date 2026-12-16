{% include-markdown "it/dbzero/pagamenti/manual/trgfn_centri_riscossione_guard_interno.md" %}
# ⚙️ Funzione `trgfn_centri_riscossione_guard_interno`

```sql
CREATE FUNCTION trgfn_centri_riscossione_guard_interno()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_centri_riscossione_guard_interno()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_n bigint;  -- un conteggio
BEGIN
    -- Scopo: un centro con canali d'incasso, anche ritirati, non diventa interno.
    -- DEFINER: i canali hanno la row security, e contano quelli di ogni azienda.
    SELECT count(*) INTO v_n
      FROM pagamenti.enti_incasso e
     WHERE e.centro_riscossione_id = NEW.id;

    IF v_n > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.trgfn_centri_riscossione_guard_interno',
            'E_CENTRO_RISCOSSIONE_CON_CANALI',
            jsonb_build_object(
                'campo', CASE WHEN NEW.is_fondo_fattura THEN 'is_fondo_fattura' ELSE 'is_compensazione' END,
                'centro_riscossione_id', NEW.id,
                'canali', v_n),
            NULL::uuid,
            NEW.codice::text, v_n::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_centri_riscossione_guard_interno()
IS 'Guard di un centro di riscossione che diventa interno (is_fondo_fattura, is_compensazione): se ha canali d''incasso, anche ritirati, E_CENTRO_RISCOSSIONE_CON_CANALI. SECURITY DEFINER: conta i canali di ogni azienda. Il verso opposto lo tiene pagamenti.trgfn_enti_incasso_guard_centro_interno.';
```

</div>

---
{% include-markdown "signature-core.md" %}
