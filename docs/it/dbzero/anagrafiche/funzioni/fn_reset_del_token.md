{% include-markdown "it/dbzero/anagrafiche/manual/fn_reset_del_token.md" %}
# ⚙️ Funzione `fn_reset_del_token`

```sql
CREATE FUNCTION fn_reset_del_token(p_token_hash character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_reset_del_token(p_token_hash character varying)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi          text := 'anagrafiche.fn_reset_del_token';  -- un nome: nessuna colonna
    v_auth_user_id config.token_monouso.auth_user_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Rendere la credenziale del link di reset p_token_hash,
    --   senza consumarlo.
    --
    -- Regole:
    --   - token che non vale, o credenziale spenta: E_TOKEN, la
    --     stessa risposta.
    -- =========================================================
    SELECT t.auth_user_id
      INTO v_auth_user_id
      FROM config.fn_leggi_token(p_token_hash, ARRAY['RESET_PASSWORD']) t
      JOIN django.auth_user au ON au.id = t.auth_user_id
     WHERE au.is_active;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_TOKEN',
            jsonb_build_object('tipi', ARRAY['RESET_PASSWORD']),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN v_auth_user_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_reset_del_token(p_token_hash character varying)
IS 'Lettura del link di reset della password, senza consumarlo: rende la credenziale del token, cosi'' chi chiama giudica la password nuova prima di confermare, e una password rifiutata non brucia il link. Il token che non vale (scaduto, usato, inesistente, di un altro tipo) e quello di una credenziale spenta dopo l''emissione rispondono E_TOKEN, la stessa risposta. SECURITY DEFINER, search_path fissato, senza guard di permesso: la richiesta e'' anonima e il permesso e'' il token. Riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
