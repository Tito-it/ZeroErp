{% include-markdown "it/dbzero/anagrafiche/manual/fn_emetti_reset_password.md" %}
# ⚙️ Funzione `fn_emetti_reset_password`

```sql
CREATE FUNCTION fn_emetti_reset_password(p_auth_user_id integer, p_token_hash character varying, p_scadenza timestamp with time zone, p_meta jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_emetti_reset_password(p_auth_user_id integer, p_token_hash character varying, p_scadenza timestamp with time zone, p_meta jsonb DEFAULT '{}'::jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi text := 'anagrafiche.fn_emetti_reset_password';  -- un nome: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrivere il token di reset p_token_hash della
    --   credenziale p_auth_user_id, valido fino a p_scadenza,
    --   e spegnere quelli di prima. Rende se lo ha scritto.
    --
    -- Regole:
    --   - argomenti mancanti o scadenza passata:
    --     E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - credenziale spenta o assente: false, e niente di
    --     scritto;
    --   - prima il lucchetto sulla credenziale, poi i token.
    -- =========================================================
    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0
       OR NULLIF(btrim(p_token_hash), '') IS NULL
       OR p_scadenza IS NULL OR p_scadenza <= now() THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('auth_user_id',   p_auth_user_id,
                               'token_presente', NULLIF(btrim(p_token_hash), '') IS NOT NULL,
                               'scadenza',       p_scadenza),
            NULL::uuid,
            v_chi, 'credenziale, hash del token e scadenza futura obbligatori');
    END IF;

    PERFORM 1
       FROM django.auth_user au
      WHERE au.id = p_auth_user_id
        AND au.is_active
        FOR NO KEY UPDATE;

    IF NOT FOUND THEN
        RETURN false;
    END IF;

    PERFORM config.fn_spegni_token_pendenti(p_auth_user_id, NULL);

    INSERT INTO config.token_monouso (token_hash, tipo, auth_user_id, scadenza, meta)
    VALUES (btrim(p_token_hash), 'RESET_PASSWORD', p_auth_user_id, p_scadenza,
            COALESCE(p_meta, '{}'::jsonb));

    RETURN true;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_emetti_reset_password(p_auth_user_id integer, p_token_hash character varying, p_scadenza timestamp with time zone, p_meta jsonb)
IS 'Verbo della richiesta di reset della password: per una credenziale accesa (auth_user.is_active) spegne i suoi token ancora pendenti dei tipi che il reset spegne (config.tipi_token_monouso.spento_dal_reset, con config.fn_spegni_token_pendenti), tra cui i link di reset di prima, e scrive il nuovo (tipo RESET_PASSWORD). Un token di un tipo che il reset non spegne resta valido. Rende true. Per una credenziale spenta o che non c''e'' non scrive niente e rende false: chi chiama da'' la stessa risposta di sempre, senza dire che la credenziale esiste. Credenziale NULL o non positiva, hash vuoto, scadenza assente o passata: E_SCRIPT_CHIAMATA_NON_VALIDA. Prende il lucchetto sulla credenziale prima dei token: due richieste insieme lasciano un link solo. SECURITY DEFINER, search_path fissato, senza guard di permesso: la richiesta e'' anonima. Riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
