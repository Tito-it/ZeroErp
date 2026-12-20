{% include-markdown "it/dbzero/script/manual/trgfn_padri_esistenti.md" %}
# ⚙️ Funzione `trgfn_padri_esistenti`

```sql
CREATE FUNCTION trgfn_padri_esistenti()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_padri_esistenti()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_m record;  -- riga di dbops.fn_trigger_padri_mancanti
BEGIN
    -- =========================================================
    -- Scopo:
    --   Una chiave scritta in una colonna FK che il padre non
    --   ha si rifiuta con E_PADRE_INESISTENTE e il campo, prima
    --   della FK (che risponderebbe 23503, senza campo).
    --
    -- Regole:
    --   - BEFORE INSERT OR UPDATE FOR EACH ROW, fase a09;
    --   - le FK, e quando tacere, le decide
    --     dbops.fn_trigger_padri_mancanti, fuori dalla row
    --     security come la FK;
    --   - montato altrimenti: E_TRIGGER_ARGOMENTI_INVALIDI.
    -- =========================================================
    IF TG_WHEN <> 'BEFORE' OR TG_LEVEL <> 'ROW'
       OR TG_OP NOT IN ('INSERT', 'UPDATE') THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'trigger', TG_NAME,
                'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'evento',  TG_WHEN || ' ' || TG_LEVEL || ' ' || TG_OP),
            NULL::uuid,
            format('%s su %s.%s: va montato BEFORE INSERT OR UPDATE FOR EACH ROW',
                   TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME));
    END IF;

    SELECT * INTO v_m
      FROM dbops.fn_trigger_padri_mancanti(
               TG_RELID, TG_NAME, to_jsonb(NEW),
               CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END);

    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    IF v_m.dettaglio IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'trigger',      TG_NAME,
                'table',        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'parent_table', v_m.padre,
                'campo',        v_m.fk_col),
            NULL::uuid,
            format('%s su %s.%s: %s', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME, v_m.dettaglio));
    END IF;

    -- La frase non ha valori: padre, figlia, colonna e valore stanno
    -- nel contesto del diario, come nel require ATTIVO.
    PERFORM script.fn_log_and_raise_error(
        'database',
        TG_NAME,
        'E_PADRE_INESISTENTE',
        jsonb_build_object(
            'parent_table', v_m.padre,
            'child_table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
            'ref_col',      v_m.ref_col,
            'ref_val',      v_m.ref_val,
            'campo',        v_m.fk_col),
        NULL::uuid,
        VARIADIC ARRAY[]::text[]);

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_padri_esistenti()
IS 'Trigger function dell''automazione PADRI_ESISTENTI: una chiave scritta all''INSERT o cambiata all''UPDATE in una colonna FK monocolonna, che il padre non ha, si rifiuta con E_PADRE_INESISTENTE (DATO_ERRATO) e il campo, prima della FK, che risponderebbe 23503 senza campo. Il contesto e'' quello del require ATTIVO: parent_table, child_table, ref_col, ref_val, campo. Quali FK guardare, e quando tacere (chiave NULL o invariata, FK differibile, riga che nomina se stessa, padre che il proprietario non legge), lo decide dbops.fn_trigger_padri_mancanti, che legge il catalogo e il padre fuori dalla row security, come la FK. BEFORE INSERT OR UPDATE FOR EACH ROW, fase a09: dopo la forma del valore e l''immutabilita'', prima dei guard di valore; giudica la chiave scritta dal chiamante. Montato altrimenti: E_TRIGGER_ARGOMENTI_INVALIDI. Non si monta a mano: lo monta dbops.fn_run_automations_padri_esistenti su ogni tabella dell''ambito con una FK monocolonna, tranne le eccezioni di dbops.automazione_padri_eccezioni.';
```

</div>

---
{% include-markdown "signature-core.md" %}
