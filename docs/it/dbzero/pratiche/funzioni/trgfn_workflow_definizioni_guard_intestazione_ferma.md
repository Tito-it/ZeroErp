{% include-markdown "it/dbzero/pratiche/manual/trgfn_workflow_definizioni_guard_intestazione_ferma.md" %}
# ⚙️ Funzione `trgfn_workflow_definizioni_guard_intestazione_ferma`

```sql
CREATE FUNCTION trgfn_workflow_definizioni_guard_intestazione_ferma()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: l'intestazione strutturale di un'edizione di workflow (tipo di
--   prestazione, azienda, versione, provenienza) non cambia fuori da BOZZA.
--   L'edizione va BOZZA -> PUBBLICATA -> RITIRATA, senza ritorno: nessuno
--   stato riapre l'intestazione, quindi fase a03, prima della chiave
--   inesistente (a09) e delle transizioni (a10,
--   pratiche.trgfn_workflow_definizioni_guard). Descrizione e meta restano
--   correggibili: sono fuori dal montaggio.
BEGIN
  IF OLD.stato <> 'BOZZA' AND (
         NEW.tipo_prestazione_id  IS DISTINCT FROM OLD.tipo_prestazione_id
      OR NEW.emittente_fiscale_id IS DISTINCT FROM OLD.emittente_fiscale_id
      OR NEW.versione             IS DISTINCT FROM OLD.versione
      OR NEW.preset_origine_id    IS DISTINCT FROM OLD.preset_origine_id
      OR NEW.versione_origine     IS DISTINCT FROM OLD.versione_origine
  ) THEN
    PERFORM script.fn_log_and_raise_error(
      'pratiche',
      'pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma',
      'E_DEFINIZIONE_PUBBLICATA_IMMUTABILE',
      jsonb_build_object(
        'definizione_id', NEW.id,
        'stato',          OLD.stato
      ),
      NULL::uuid,
      NEW.id::text,
      OLD.stato
    );
  END IF;

  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma()
IS 'Guard BEFORE UPDATE OF tipo_prestazione_id, emittente_fiscale_id, versione, preset_origine_id, versione_origine su pratiche.workflow_definizioni, fase a03: l''intestazione strutturale non cambia fuori da BOZZA -> E_DEFINIZIONE_PUBBLICATA_IMMUTABILE. L''edizione non torna in bozza, quindi la regola parla prima della chiave inesistente e delle transizioni (pratiche.trgfn_workflow_definizioni_guard). Descrizione e meta restano correggibili.';
```

</div>

---
{% include-markdown "signature-core.md" %}
