{% include-markdown "it/dbzero/script/manual/fn_giorno_operativo.md" %}
# ⚙️ Funzione `fn_giorno_operativo`

```sql
CREATE FUNCTION fn_giorno_operativo(p_istante timestamp with time zone)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_giorno_operativo(p_istante timestamp with time zone)
 RETURNS date
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il GIORNO, nel fuso dell'azienda, in cui cade p_istante.
    --   Sostituisce `istante::date` e `date_trunc(.., istante)`,
    --   che calcolano nel fuso della sessione.
    --
    -- Regole:
    --   - il fuso lo legge e lo valida fn_fuso_operativo (sede
    --     unica, fail-loud): qui non si rilegge il parametro;
    --   - NULL -> NULL. Il fuso non si legge nemmeno.
    --   - ⚠️ per FILTRARE per giorno non si applica alla colonna
    --     (niente indice): si usano i confini di
    --     fn_inizio_giorno_operativo. Questa serve a PROIETTARE.
    -- =========================================================
    IF p_istante IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN (p_istante AT TIME ZONE script.fn_fuso_operativo())::date;
END;
$function$

COMMENT ON FUNCTION script.fn_giorno_operativo(p_istante timestamp with time zone)
IS 'Il giorno, nel fuso dell''azienda (script.fn_fuso_operativo), in cui cade p_istante. ⛔ Si usa al posto di istante::date e di date_trunc(''month'', istante), che calcolano nel fuso della sessione: lo stesso istante cadrebbe in due giorni secondo chi lo legge. Il mese si ricava dal giorno restituito. ⚠️ Serve a mostrare il giorno: per filtrare per giorno una colonna timestamptz si usano i confini di script.fn_inizio_giorno_operativo, che lasciano lavorare l''indice. NULL -> NULL. Fuso non configurato: E_CONFIG_MANCANTE. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
