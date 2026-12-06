{% include-markdown "it/dbzero/pratiche/manual/fn_risolvi_definizione.md" %}
# ⚙️ Funzione `fn_risolvi_definizione`

```sql
CREATE FUNCTION fn_risolvi_definizione(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_risolvi_definizione(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint DEFAULT NULL::bigint)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_definizione_id pratiche.workflow_definizioni.id%TYPE;
BEGIN
  -- =========================================================
  -- Scopo:
  --   L'edizione di workflow da usare per un tipo prestazione
  --   e un emittente, o l'errore che lo dice. La ricerca e'
  --   pratiche.fn_definizione_pubblicata (l'edizione
  --   dell'emittente, poi il preset); qui si decide solo che
  --   il NULL e' un errore.
  -- =========================================================

  -- Guard esplicito sul parametro id (no normalizzazione silenziosa).
  IF p_tipo_prestazione_id IS NULL OR p_tipo_prestazione_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'pratiche',
      'pratiche.fn_risolvi_definizione',
      'E_DEFINIZIONE_NON_TROVATA',
      jsonb_build_object(
        'motivo',               'parametro_tipo_invalido',
        'tipo_prestazione_id',  p_tipo_prestazione_id,
        'emittente_fiscale_id', p_emittente_fiscale_id
      ),
      NULL::uuid,
      COALESCE(p_tipo_prestazione_id::text, 'NULL'),
      COALESCE(p_emittente_fiscale_id::text, 'preset')
    );
  END IF;

  v_definizione_id := pratiche.fn_definizione_pubblicata(
    p_tipo_prestazione_id, p_emittente_fiscale_id);

  IF v_definizione_id IS NOT NULL THEN
    RETURN v_definizione_id;
  END IF;

  -- Nessuna edizione risolvibile: errore parlante.
  PERFORM script.fn_log_and_raise_error(
    'pratiche',
    'pratiche.fn_risolvi_definizione',
    'E_DEFINIZIONE_NON_TROVATA',
    jsonb_build_object(
      'motivo',               'nessuna_pubblicata',
      'tipo_prestazione_id',  p_tipo_prestazione_id,
      'emittente_fiscale_id', p_emittente_fiscale_id
    ),
    NULL::uuid,
    p_tipo_prestazione_id::text,
    COALESCE(p_emittente_fiscale_id::text, 'preset')
  );
  RETURN NULL; -- irraggiungibile (la fn sopra solleva)
END;
$function$

COMMENT ON FUNCTION pratiche.fn_risolvi_definizione(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint)
IS 'Risolve l''edizione di workflow per (tipo prestazione, emittente): la cerca pratiche.fn_definizione_pubblicata (PUBBLICATA dell''emittente, altrimenti preset PUBBLICATA) e, se non c''e'', solleva E_DEFINIZIONE_NON_TROVATA (507), motivo nessuna_pubblicata; un tipo NULL o non positivo solleva lo stesso codice con motivo parametro_tipo_invalido. Punto unico di risoluzione con errore: lo usano l''auto-pin delle pratiche e il passaggio di giudizio del default della definizione dei template (pratiche.trgfn_template_flussi_default_definizione). VOLATILE perche'' il ramo di errore logga.';
```

</div>

---
{% include-markdown "signature-core.md" %}
