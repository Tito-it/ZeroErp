# ⚙️ Funzione `fn_leggi_token`

```sql
CREATE FUNCTION fn_leggi_token(p_token_hash character varying, p_tipi text[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_leggi_token(p_token_hash character varying, p_tipi text[])
 RETURNS TABLE(tipo character varying, auth_user_id integer, iscrizione_id bigint, identita_id bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dire se il token p_token_hash vale, per uno dei tipi
    --   p_tipi, e di chi e', senza consumarlo.
    --
    -- Regole:
    --   - tipi NULL o vuoti: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - token che non vale: zero righe.
    -- =========================================================
    IF COALESCE(cardinality(p_tipi), 0) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'config', 'config.fn_leggi_token', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tipi', p_tipi),
            NULL::uuid,
            'config.fn_leggi_token',
            'tipi di token mancanti');
    END IF;

    RETURN QUERY
    SELECT t.tipo, t.auth_user_id, t.iscrizione_id, t.identita_id
      FROM config.token_monouso t
     WHERE t.token_hash = p_token_hash
       AND t.tipo = ANY (p_tipi)
       AND NOT t.utilizzato
       AND t.scadenza > now();
END;
$function$

COMMENT ON FUNCTION config.fn_leggi_token(p_token_hash character varying, p_tipi text[])
IS 'La lettura del token monouso senza consumarlo, in un punto solo: per hash e tipi ammessi, il token non usato e non scaduto, e di chi e'' (la credenziale e la veste, o la domanda d''iscrizione). E'' la stessa condizione di config.fn_consuma_token. Il token che non vale (scaduto, usato, inesistente, di un altro tipo) rende zero righe. Tipi mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA. Chi poi consuma la usa per prendere il lucchetto su chi possiede il token prima del token stesso. Riceve l''hash, mai il token in chiaro. Senza EXECUTE per l''app: la chiamano i verbi SECURITY DEFINER del link (reset della password, invito di una veste, domanda d''iscrizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
