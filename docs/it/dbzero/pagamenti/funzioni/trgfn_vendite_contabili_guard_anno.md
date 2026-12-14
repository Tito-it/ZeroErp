{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_anno.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_anno`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_anno()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_anno()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la data contabile resta nell'anno del numero di registro della
--   distinta. La sede dell'anno e' vendite.fn_get_anno_registro, la stessa
--   che il registro usa alla nascita.
-- Uso: BEFORE UPDATE OF data_contabile FOR EACH ROW, fase a10.
BEGIN
    IF NEW.anno IS NULL
       OR NEW.data_contabile IS NOT DISTINCT FROM OLD.data_contabile THEN
        RETURN NEW;
    END IF;

    IF vendite.fn_get_anno_registro(NEW.data_contabile) IS DISTINCT FROM NEW.anno THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_anno',
            'E_CONTABILE_ANNO_IMMUTABILE',
            jsonb_build_object(
                'campo',          'data_contabile',
                'contabile_id',   NEW.id,
                'codice',         NEW.codice,
                'anno',           NEW.anno,
                'data_contabile', NEW.data_contabile),
            NULL::uuid,
            NEW.codice,
            NEW.anno::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_anno()
IS 'Guard della data contabile della distinta (BEFORE UPDATE OF data_contabile, fase a10). Il codice della distinta e'' del registro dell''azienda e dell''anno della data contabile, assegnati alla nascita e fermi: la data si puo'' correggere solo dentro quell''anno (vendite.fn_get_anno_registro, la stessa sede del registro). Fuori solleva E_CONTABILE_ANNO_IMMUTABILE, col campo data_contabile. Una distinta senza anno non si giudica.';
```

</div>

---
{% include-markdown "signature-core.md" %}
