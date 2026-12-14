# ⚙️ Funzione `fn_spegni_token_pendenti`

```sql
CREATE FUNCTION fn_spegni_token_pendenti(p_auth_user_id integer, p_identita_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_spegni_token_pendenti(p_auth_user_id integer, p_identita_id bigint)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_spenti integer;  -- un conteggio: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Spegnere i token pendenti della credenziale
    --   p_auth_user_id per la veste p_identita_id; con NULL,
    --   quelli dei tipi che il reset spegne. Rende quanti ne
    --   ha spenti.
    --
    -- Regole:
    --   - credenziale NULL o non positiva:
    --     E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - i token di un'altra veste restano;
    --   - con NULL decide config.tipi_token_monouso
    --     .spento_dal_reset, non la veste del token.
    -- =========================================================
    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'config', 'config.fn_spegni_token_pendenti', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('auth_user_id', p_auth_user_id, 'identita_id', p_identita_id),
            NULL::uuid,
            'config.fn_spegni_token_pendenti',
            'credenziale mancante');
    END IF;

    UPDATE config.token_monouso t
       SET utilizzato    = true,
           utilizzato_at = now()
     WHERE t.auth_user_id = p_auth_user_id
       AND NOT t.utilizzato
       AND (t.identita_id = p_identita_id
            OR (p_identita_id IS NULL
                AND EXISTS (SELECT 1
                              FROM config.tipi_token_monouso tt
                             WHERE tt.codice_interno = t.tipo
                               AND tt.spento_dal_reset)));
    GET DIAGNOSTICS v_spenti = ROW_COUNT;

    RETURN v_spenti;
END;
$function$

COMMENT ON FUNCTION config.fn_spegni_token_pendenti(p_auth_user_id integer, p_identita_id bigint)
IS 'Spegne i token pendenti di una credenziale per una veste: li segna usati (utilizzato, utilizzato_at) senza consumarli, e rende quanti. Con p_identita_id NULL sono quelli dei tipi che il reset della password spegne (config.tipi_token_monouso.spento_dal_reset), con la veste o senza; un tipo che il reset non spegne resta valido. L''invito di una veste non spegne quello di un''altra, nemmeno dello stesso tipo. Credenziale mancante: E_SCRIPT_CHIAMATA_NON_VALIDA. Chi chiama ha gia'' il lucchetto su chi possiede il token (la veste o la credenziale). Senza EXECUTE per l''app: la chiamano i verbi SECURITY DEFINER che emettono un token nuovo o revocano una veste; con NULL, solo anagrafiche.fn_emetti_reset_password.';
```

</div>

---
{% include-markdown "signature-core.md" %}
