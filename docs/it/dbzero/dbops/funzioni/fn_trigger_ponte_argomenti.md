# ⚙️ Funzione `fn_trigger_ponte_argomenti`

```sql
CREATE FUNCTION fn_trigger_ponte_argomenti(p_argomenti text[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_trigger_ponte_argomenti(p_argomenti text[])
 RETURNS TABLE(valido boolean, dettaglio text, fk_col name, ponte_schema name, ponte_tabella name, ponte_chiave name, ponte_fk_col name, padre_schema name, padre_tabella name, ref_col name, stato_col name)
 LANGUAGE plpgsql
 IMMUTABLE PARALLEL SAFE
AS $function$
-- Scopo: gli argomenti del guard del ritiro a due passi
--   (dbops.trgfn_child_requires_non_obsolete_via_ponte) letti per nome.
--   Una riga sola; valido = false con il motivo in dettaglio e i campi
--   a NULL se il montaggio non rispetta la grammatica.
DECLARE
    -- la base dell'array non e' sempre 1 (TG_ARGV parte da 0): una fetta
    -- dell'array riparte da 1
    a       text[] := p_argomenti[array_lower(p_argomenti, 1):array_upper(p_argomenti, 1)];
    -- integer e text: un conteggio e un motivo, non il riflesso di una colonna
    attesi  CONSTANT integer := 9;
    errore  text;
BEGIN
    IF a IS NULL THEN
        a := ARRAY[]::text[];
    END IF;

    errore := CASE
                WHEN cardinality(a) <> attesi THEN
                  format('%s argomenti, attesi %s', cardinality(a), attesi)
                WHEN EXISTS (SELECT 1 FROM unnest(a) AS x
                              WHERE NULLIF(btrim(x), '') IS NULL) THEN
                  'un argomento e'' vuoto'
              END;

    valido        := errore IS NULL;
    dettaglio     := errore;
    fk_col        := CASE WHEN errore IS NULL THEN a[1] END;
    ponte_schema  := CASE WHEN errore IS NULL THEN a[2] END;
    ponte_tabella := CASE WHEN errore IS NULL THEN a[3] END;
    ponte_chiave  := CASE WHEN errore IS NULL THEN a[4] END;
    ponte_fk_col  := CASE WHEN errore IS NULL THEN a[5] END;
    padre_schema  := CASE WHEN errore IS NULL THEN a[6] END;
    padre_tabella := CASE WHEN errore IS NULL THEN a[7] END;
    ref_col       := CASE WHEN errore IS NULL THEN a[8] END;
    stato_col     := CASE WHEN errore IS NULL THEN a[9] END;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION dbops.fn_trigger_ponte_argomenti(p_argomenti text[])
IS 'Gli argomenti del guard del ritiro a due passi (dbops.trgfn_child_requires_non_obsolete_via_ponte) letti per nome, in una riga sola: fk_col (la colonna della figlia che nomina il ponte), ponte_schema, ponte_tabella, ponte_chiave (la colonna del ponte che la figlia nomina), ponte_fk_col (la colonna del ponte che nomina il padre), padre_schema, padre_tabella, ref_col (la colonna del padre che il ponte nomina), stato_col (la data di ritiro del padre). Nove argomenti, tutti obbligatori. valido = false, con il motivo in dettaglio e i campi a NULL, se il montaggio non rispetta la grammatica. Rinumera l''array (TG_ARGV parte da 0, dbops.fn_trigger_argomenti da 1). La usano il trigger e la sua lettura fuori dalla row security (dbops.fn_trigger_padre_stato_via_ponte): nessuno ricopia la grammatica.';
```

</div>

---
{% include-markdown "signature-core.md" %}
