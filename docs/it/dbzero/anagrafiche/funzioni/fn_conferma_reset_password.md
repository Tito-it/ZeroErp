{% include-markdown "it/dbzero/anagrafiche/manual/fn_conferma_reset_password.md" %}
# ⚙️ Funzione `fn_conferma_reset_password`

```sql
CREATE FUNCTION fn_conferma_reset_password(p_token_hash character varying, p_password_hash text, p_ip inet)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_conferma_reset_password(p_token_hash character varying, p_password_hash text, p_ip inet)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi          text := 'anagrafiche.fn_conferma_reset_password';  -- un nome: nessuna colonna
    v_auth_user_id config.token_monouso.auth_user_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il link di reset: consumare il token p_token_hash e
    --   scrivere la password p_password_hash, gia' cifrata,
    --   della sua credenziale. Rende la credenziale.
    --
    -- Regole:
    --   - password vuota: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - token che non vale, o credenziale spenta: E_TOKEN, e
    --     il consumo si annulla col rifiuto;
    --   - il blocco dell'amministratore resta;
    --   - prima il lucchetto sulla credenziale, poi il token.
    -- =========================================================
    IF NULLIF(btrim(p_password_hash), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('password_presente', false),
            NULL::uuid,
            v_chi, 'password cifrata mancante');
    END IF;

    SELECT au.id
      INTO v_auth_user_id
      FROM config.fn_leggi_token(p_token_hash, ARRAY['RESET_PASSWORD']) t
      JOIN django.auth_user au ON au.id = t.auth_user_id
     WHERE au.is_active
       FOR NO KEY UPDATE OF au;

    IF FOUND THEN
        -- Sotto il lucchetto: il token puo' essere stato spento nel frattempo.
        SELECT c.auth_user_id
          INTO v_auth_user_id
          FROM config.fn_consuma_token(p_token_hash, ARRAY['RESET_PASSWORD'], p_ip) c;
    END IF;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_TOKEN',
            jsonb_build_object('tipi', ARRAY['RESET_PASSWORD']),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    UPDATE django.auth_user au
       SET password = p_password_hash
     WHERE au.id = v_auth_user_id;

    PERFORM script.fn_imposta_deve_cambiare_password(v_auth_user_id, false);
    PERFORM script.fn_azzera_tentativi_credenziale(v_auth_user_id, NULL);

    RETURN v_auth_user_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_conferma_reset_password(p_token_hash character varying, p_password_hash text, p_ip inet)
IS 'Verbo del link di reset della password: consuma il token (config.fn_consuma_token, tipo RESET_PASSWORD), scrive la password nuova, spegne il cambio password obbligatorio (script.fn_imposta_deve_cambiare_password) e azzera tentativi e freni di tutte le provenienze (script.fn_azzera_tentativi_credenziale), in una transazione sola. Rende la credenziale: le sessioni da chiudere e l''email di conferma restano al backend. Il blocco dell''amministratore resta. La password arriva gia'' cifrata; vuota: E_SCRIPT_CHIAMATA_NON_VALIDA. Il token che non vale, o di una credenziale spenta dopo l''emissione: E_TOKEN, la stessa risposta, e un rifiuto annulla anche il consumo. Prende il lucchetto sulla credenziale prima del token. SECURITY DEFINER, search_path fissato, senza guard di permesso: la richiesta e'' anonima e il permesso e'' il token. Riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
