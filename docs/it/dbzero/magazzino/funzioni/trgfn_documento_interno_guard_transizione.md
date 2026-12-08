{% include-markdown "it/dbzero/magazzino/manual/trgfn_documento_interno_guard_transizione.md" %}
# ⚙️ Funzione `trgfn_documento_interno_guard_transizione`

```sql
CREATE FUNCTION trgfn_documento_interno_guard_transizione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_documento_interno_guard_transizione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la matrice degli stati dei documenti interni di magazzino
--   (inventari, rettifiche, trasferimenti), letta da
--   magazzino.fn_documento_interno_transizioni, la stessa sede da cui la
--   capability del drawer disegna i pulsanti. Fase a10: e' il valore. Il
--   DELETE solo in DRAFT e la porta POSTED li dice prima, in a05,
--   magazzino.trgfn_documento_interno_guard_stato_strada.
-- TG_ARGV = (colonna di stato).
DECLARE
    v_col_stato text := TG_ARGV[0];
    v_old       text;
    v_new       text;
BEGIN
    v_old := to_jsonb(OLD) ->> v_col_stato;
    v_new := to_jsonb(NEW) ->> v_col_stato;
    IF v_new IS NOT DISTINCT FROM v_old THEN
        RETURN NEW;
    END IF;

    IF NOT (v_new = ANY (magazzino.fn_documento_interno_transizioni(v_old))) THEN
        PERFORM script.fn_log_and_raise_error(
            'magazzino', 'magazzino.trgfn_documento_interno_guard_transizione',
            'E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA',
            jsonb_build_object('detail', 'transizione fuori dalla matrice',
                               'tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'documento_id', NEW.id, 'da', v_old, 'a', v_new),
            NULL::uuid,
            v_old, v_new);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_documento_interno_guard_transizione()
IS 'Guard di famiglia dei documenti interni di magazzino (inventari, rettifiche, trasferimenti), fase a10: fa rispettare la matrice degli stati, che LEGGE da magazzino.fn_documento_interno_transizioni invece di contenerla, la stessa sede da cui la capability del drawer disegna i pulsanti -> E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA. Monta su BEFORE UPDATE OF <colonna stato> con TG_ARGV = (colonna di stato). Il DELETE solo in DRAFT e POSTED solo dall''operazione li dice prima, in a05, magazzino.trgfn_documento_interno_guard_stato_strada.';
```

</div>

---
{% include-markdown "signature-core.md" %}
