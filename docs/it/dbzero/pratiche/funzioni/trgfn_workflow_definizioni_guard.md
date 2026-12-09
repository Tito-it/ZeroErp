{% include-markdown "it/dbzero/pratiche/manual/trgfn_workflow_definizioni_guard.md" %}
# ⚙️ Funzione `trgfn_workflow_definizioni_guard`

```sql
CREATE FUNCTION trgfn_workflow_definizioni_guard()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_workflow_definizioni_guard()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: le transizioni di stato dell'edizione di workflow
--   (BOZZA -> PUBBLICATA, PUBBLICATA -> RITIRATA). Fase a10. Che
--   l'intestazione non cambi fuori da BOZZA lo dice prima, in a03,
--   pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma.
BEGIN
  IF NEW.stato IS DISTINCT FROM OLD.stato THEN
    IF NOT (
         (OLD.stato = 'BOZZA'      AND NEW.stato = 'PUBBLICATA')
      OR (OLD.stato = 'PUBBLICATA' AND NEW.stato = 'RITIRATA')
    ) THEN
      PERFORM script.fn_log_and_raise_error(
        'pratiche',
        'pratiche.trgfn_workflow_definizioni_guard',
        'E_DEFINIZIONE_TRANSIZIONE_NON_AMMESSA',
        jsonb_build_object(
          'definizione_id', NEW.id,
          'stato_da',       OLD.stato,
          'stato_a',        NEW.stato
        ),
        NULL::uuid,
        OLD.stato,
        NEW.stato
      );
    END IF;
  END IF;

  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_workflow_definizioni_guard()
IS 'BEFORE UPDATE OF stato su pratiche.workflow_definizioni, fase a10: transizioni ammesse BOZZA->PUBBLICATA e PUBBLICATA->RITIRATA -> E_DEFINIZIONE_TRANSIZIONE_NON_AMMESSA. Che l''intestazione strutturale (tipo, azienda, versione, provenienza) non cambi fuori da BOZZA lo dice prima, in a03, pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma.';
```

</div>

---
{% include-markdown "signature-core.md" %}
