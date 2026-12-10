# ⚙️ Funzione `fn_consuma_token`

```sql
CREATE FUNCTION fn_consuma_token(p_token_hash character varying, p_tipi text[], p_ip inet)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_consuma_token(p_token_hash character varying, p_tipi text[], p_ip inet)
 RETURNS TABLE(token_id bigint, tipo character varying, auth_user_id integer, iscrizione_id bigint, identita_id bigint)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Consumare il token p_token_hash, se e' di uno dei tipi
    --   p_tipi, non usato e non scaduto: lo segna usato (con
    --   l'ora e p_ip) e rende chi lo possiede.
    --
    -- Regole:
    --   - tipi NULL o vuoti: E_SCRIPT_CHIAMATA_NON_VALIDA (un
    --     errore di chi chiama, non del token);
    --   - token che non vale (hash NULL compreso): zero righe,
    --     e il verbo risponde E_TOKEN;
    --   - un'istruzione sola: due consumi insieme, uno vince.
    -- =========================================================
    IF COALESCE(cardinality(p_tipi), 0) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'config', 'config.fn_consuma_token', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tipi', p_tipi),
            NULL::uuid,
            'config.fn_consuma_token',
            'tipi di token mancanti');
    END IF;

    RETURN QUERY
    UPDATE config.token_monouso t
       SET utilizzato    = true,
           utilizzato_at = now(),
           ip_utilizzo   = p_ip
     WHERE t.token_hash = p_token_hash
       AND t.tipo = ANY (p_tipi)
       AND NOT t.utilizzato
       AND t.scadenza > now()
    RETURNING t.id, t.tipo, t.auth_user_id, t.iscrizione_id, t.identita_id;
END;
$function$

COMMENT ON FUNCTION config.fn_consuma_token(p_token_hash character varying, p_tipi text[], p_ip inet)
IS 'Il consumo del token monouso, in un punto solo: per hash e tipi ammessi, il token non usato e non scaduto si segna usato (utilizzato_at, ip_utilizzo) in un UPDATE ... RETURNING, e la funzione rende chi lo possiede: la credenziale e la veste, o la domanda d''iscrizione. Due consumi insieme: uno vince, l''altro non trova niente. Il token che non vale (scaduto, usato, inesistente, di un altro tipo) rende zero righe, e il verbo che chiama risponde E_TOKEN, senza dire quale dei casi. Tipi mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA. Riceve l''hash, mai il token in chiaro. Senza EXECUTE per l''app: la chiamano i verbi SECURITY DEFINER (anagrafiche.fn_accetta_invito_veste, anagrafiche.fn_conferma_reset_password, anagrafiche.fn_conferma_iscrizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
