{% include-markdown "it/dbzero/script/manual/fn_username_di_default.md" %}
# ⚙️ Funzione `fn_username_di_default`

```sql
CREATE FUNCTION fn_username_di_default(p_email text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_username_di_default(p_email text)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_max       CONSTANT integer := 150;  -- la lunghezza di django.auth_user.username
    c_tentativi CONSTANT integer := 100;  -- un tetto ai suffissi provati: nessuna colonna
    v_email     text := lower(btrim(p_email));  -- l'email normalizzata: nessuna colonna
    v_candidato text;  -- lo username provato: colonna di django.auth_user
    v_n         integer := 0;  -- il numero del tentativo: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Lo username di una credenziale che nessuno ha scelto.
    --
    -- Regole:
    --   - l'email minuscola e senza spazi, se entra nei 150
    --     caratteri e nessuna credenziale ha quello username;
    --   - altrimenti l'email tagliata a 141 caratteri, un '-' e
    --     otto caratteri calcolati dall'email intera e dal numero
    --     del tentativo, finche' non e' libero;
    --   - email vuota: E_ADMIN_VALIDAZIONE, come la madre.
    -- =========================================================
    IF v_email IS NULL OR v_email = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'script.fn_username_di_default',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('parametro', 'p_email', 'campo', 'email'),
            NULL::uuid, 'Email obbligatoria.');
    END IF;

    v_candidato := v_email;
    WHILE length(v_candidato) > c_max
       OR EXISTS (SELECT 1 FROM django.auth_user au WHERE au.username = v_candidato)
    LOOP
        v_n := v_n + 1;
        -- Oltre il tetto si rende l'ultimo candidato: se e' occupato,
        --   fn_crea_auth_user risponde E_ADMIN_USERNAME_DUPLICATO.
        EXIT WHEN v_n > c_tentativi;
        v_candidato := left(v_email, c_max - 9) || '-'
                    || left(md5(v_email || ':' || v_n::text), 8);
    END LOOP;

    RETURN v_candidato;
END;
$function$

COMMENT ON FUNCTION script.fn_username_di_default(p_email text)
IS 'Lo username di una credenziale che nessuno ha scelto (l''iscrizione da se'', l''invito di una veste): l''email minuscola e senza spazi, se entra nei 150 caratteri di django.auth_user.username e nessuna credenziale ha gia'' quello username; altrimenti l''email tagliata, un trattino e otto caratteri calcolati dall''email intera, il primo libero. Legge e non prenota: due nascite con la stessa email le serializza la madre (anagrafiche.fn_applica_credenziale_dell_email). Email vuota: E_ADMIN_VALIDAZIONE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
