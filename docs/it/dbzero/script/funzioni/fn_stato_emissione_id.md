{% include-markdown "it/dbzero/script/manual/fn_stato_emissione_id.md" %}
# ⚙️ Funzione `fn_stato_emissione_id`

```sql
CREATE FUNCTION fn_stato_emissione_id(p_testata regclass)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_stato_emissione_id(p_testata regclass)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo: l'id dello stato di emissione della testata, dal
    --   suo vocabolario (colonna emissione = true). La logica
    --   e' del lettore comune (rev 2026-10-31, 20261031-07):
    --   - testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - vocabolario senza la colonna emissione: il documento
    --     non si emette, NULL;
    --   - nessuno stato dichiarato: NULL.
    -- =========================================================
    RETURN script.fn_stato_per_colonna_id(p_testata, 'emissione', 'script.fn_stato_emissione_id');
END;
$function$

COMMENT ON FUNCTION script.fn_stato_emissione_id(p_testata regclass)
IS 'Building block del modello del documento: l''id dello stato di emissione di una testata, letto dal suo vocabolario degli stati (emissione = true; mappa script.fn_doc_stato_modello). Unica sede da cui leggerlo: nessuno scrive ''EMESSO'' per dire «lo stato a cui si arriva solo emettendo». Al massimo uno per vocabolario, ed e'' attivo. NULL se il vocabolario non ha la colonna (commessa, fattura, lotto, versione di listino) o non ne dichiara; testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA. La logica e'' di script.fn_stato_per_colonna_id, comune ai lettori gemelli; il codice si legge con script.fn_doc_stato_codice. La leggono script.fn_doc_azione_passaggio, i verbi e i guard di stato di preventivo, offerta, contratto, ordine, bolla e reso, e il backend. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
