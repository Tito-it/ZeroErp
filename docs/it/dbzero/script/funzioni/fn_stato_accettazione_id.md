{% include-markdown "it/dbzero/script/manual/fn_stato_accettazione_id.md" %}
# ⚙️ Funzione `fn_stato_accettazione_id`

```sql
CREATE FUNCTION fn_stato_accettazione_id(p_testata regclass)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_stato_accettazione_id(p_testata regclass)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo: l'id dello stato di accettazione della testata, dal suo
    --   vocabolario (colonna accettazione = true). La logica e' del
    --   lettore comune:
    --   - testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - vocabolario senza la colonna accettazione: il documento
    --     non ha quello stato, NULL;
    --   - nessuno stato dichiarato: NULL.
    -- =========================================================
    RETURN script.fn_stato_per_colonna_id(p_testata, 'accettazione', 'script.fn_stato_accettazione_id');
END;
$function$

COMMENT ON FUNCTION script.fn_stato_accettazione_id(p_testata regclass)
IS 'Building block del modello del documento: l''id dello stato di accettazione di una testata, letto dal suo vocabolario degli stati (accettazione = true; mappa script.fn_doc_stato_modello). Unica sede da cui leggerlo: nessuno scrive ''ACCETTATO'' o ''ACCETTATA'' per dire «lo stato di accettazione». Al massimo uno per vocabolario, ed e'' attivo. NULL se il vocabolario non ha la colonna (ce l''hanno preventivo e offerta) o non ne dichiara; testata fuori mappa: E_SCRIPT_CHIAMATA_NON_VALIDA. La logica e'' di script.fn_stato_per_colonna_id, comune ai lettori gemelli; il codice si legge con script.fn_doc_stato_codice. La leggono vendite.fn_list_preventivi_da_pushare, vendite.fn_push_preventivo_a_ordine, vendite.fn_preventivo_proietta_stato_smistamento, vendite.trgfn_preventivi_guard_transizione e il backend; chi ha gia'' in mano la riga del vocabolario legge la colonna. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
