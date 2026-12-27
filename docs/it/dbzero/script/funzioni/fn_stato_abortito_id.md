{% include-markdown "it/dbzero/script/manual/fn_stato_abortito_id.md" %}
# ⚙️ Funzione `fn_stato_abortito_id`

```sql
CREATE FUNCTION fn_stato_abortito_id(p_testata regclass)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_stato_abortito_id(p_testata regclass)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo: l'id dello stato d'annullo della testata, dal suo
    --   vocabolario (is_abortito = true). La logica e' del
    --   lettore comune (rev 2026-10-31, 20261031-08):
    --   - testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - nessuno stato dichiarato: NULL.
    -- =========================================================
    RETURN script.fn_stato_per_colonna_id(p_testata, 'is_abortito', 'script.fn_stato_abortito_id');
END;
$function$

COMMENT ON FUNCTION script.fn_stato_abortito_id(p_testata regclass)
IS 'Building block del modello del documento: l''id dello stato d''annullo di una testata, letto dal suo vocabolario degli stati (is_abortito = true; mappa script.fn_doc_stato_modello). Unica sede da cui leggerlo: nessuno scrive ''ANNULLATO'' per dire «lo stato d''annullo». Al massimo uno per vocabolario, ed e'' attivo. NULL se il vocabolario non ne dichiara; testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA. La logica e'' di script.fn_stato_per_colonna_id, comune ai lettori gemelli; il codice si legge con script.fn_doc_stato_codice. La leggono i verbi d''annullo dei documenti di vendita, vendite.fn_cambia_stato_ddt e il backend. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
