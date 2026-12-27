{% include-markdown "it/dbzero/script/manual/fn_data_operativa.md" %}
# ⚙️ Funzione `fn_data_operativa`

```sql
CREATE FUNCTION fn_data_operativa()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_data_operativa()
 RETURNS date
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   La data di oggi NEL FUSO DELL'AZIENDA, non in quello
    --   della sessione. Sostituisce current_date.
    --
    -- ⭐ Il fuso lo legge e lo valida script.fn_fuso_operativo
    --   (20261009-40), sede unica: assente, vuoto, non
    --   riconosciuto -> E_CONFIG_MANCANTE, mai un ripiego a UTC.
    --   Qui resta solo la domanda «che giorno e' oggi».
    --
    -- ℹ️ now() e' l'istante di inizio transazione: dentro la
    --    stessa transazione la risposta e' per costruzione
    --    identica, ed e' il motivo per cui la funzione e' STABLE.
    -- =========================================================
    RETURN (now() AT TIME ZONE script.fn_fuso_operativo())::date;
END;
$function$

COMMENT ON FUNCTION script.fn_data_operativa()
IS 'La data di oggi nel fuso dell''azienda (script.fn_fuso_operativo), non in quello della sessione. ⛔ Si usa al posto di current_date, che segue il fuso della sessione: le sessioni del backend, di psql e di pgAgent non hanno lo stesso, e un documento nato poco dopo la mezzanotte porterebbe la data del giorno prima. Fuso assente o non riconosciuto: E_CONFIG_MANCANTE, mai un ripiego a UTC o a current_date. STABLE: now() e'' l''istante di inizio transazione. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
