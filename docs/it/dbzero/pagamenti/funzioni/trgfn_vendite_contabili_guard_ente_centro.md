{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_ente_centro.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_ente_centro`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_ente_centro()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_ente_centro()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_centro_ente pagamenti.enti_incasso.centro_riscossione_id%TYPE;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Coerenza fra il CANALE e il CENTRO della testata contabile.
  -- =========================================================

  -- 1) Coerenza ente_incasso -> centro_riscossione.
  IF NEW.ente_incasso_id IS NOT NULL THEN
    SELECT ei.centro_riscossione_id
      INTO v_centro_ente
      FROM pagamenti.enti_incasso ei
     WHERE ei.id = NEW.ente_incasso_id;

    IF NEW.centro_riscossione_id IS DISTINCT FROM v_centro_ente THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'pagamenti.trgfn_vendite_contabili_guard_ente_centro', 'E_CONTABILE_CENTRO_ENTE_INCOERENTE',
        jsonb_build_object(
          'detail', 'coerenza centro/ente non rispettata',
          'campo', 'centro_riscossione_id',
          'contabile_id', NEW.id,
          'centro_riscossione_id', NEW.centro_riscossione_id,
          'ente_incasso_id', NEW.ente_incasso_id,
          'centro_riscossione_ente', v_centro_ente
        ),
        NULL::uuid,
        NEW.centro_riscossione_id::text,
        NEW.ente_incasso_id::text,
        v_centro_ente::text
      );
    END IF;
  END IF;

  RETURN NEW;
END
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_ente_centro()
IS 'Guard della testata contabile: il centro di riscossione della distinta e'' quello del suo canale, altrimenti E_CONTABILE_CENTRO_ENTE_INCOERENTE. Una distinta senza canale passa.';
```

</div>

---
{% include-markdown "signature-core.md" %}
