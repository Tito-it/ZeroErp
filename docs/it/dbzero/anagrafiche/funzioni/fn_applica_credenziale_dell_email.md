{% include-markdown "it/dbzero/anagrafiche/manual/fn_applica_credenziale_dell_email.md" %}
# ⚙️ Funzione `fn_applica_credenziale_dell_email`

```sql
CREATE FUNCTION fn_applica_credenziale_dell_email(p_email text, p_username text, p_password_hash text, p_nome text, p_cognome text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_applica_credenziale_dell_email(p_email text, p_username text, p_password_hash text, p_nome text, p_cognome text)
 RETURNS TABLE(auth_user_id integer, riusata boolean)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_auth_user_id anagrafiche.identita_digitali.auth_user_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La credenziale dell'email p_email: quella che c'e'
    --   (riusata = true) o una nuova (riusata = false).
    --
    -- Regole:
    --   - email vuota: E_ADMIN_VALIDAZIONE, prima del lucchetto;
    --   - lucchetto sull'email normalizzata, la stessa chiave
    --     dell'indice unico e di fn_get_auth_user_id_for_email;
    --   - credenziale trovata: FOR UPDATE sulla riga, niente
    --     scritto;
    --   - credenziale nuova: fn_crea_auth_user; username vuoto ->
    --     fn_username_di_default, password vuota ->
    --     fn_password_inutilizzabile.
    -- =========================================================
    IF p_email IS NULL OR btrim(p_email) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'anagrafiche.fn_applica_credenziale_dell_email',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('parametro', 'p_email', 'campo', 'email'),
            NULL::uuid, 'Email obbligatoria.');
    END IF;

    PERFORM pg_advisory_xact_lock(hashtext('anagrafiche.fn_applica_credenziale_dell_email'),
                                  hashtext(lower(btrim(p_email))));

    v_auth_user_id := script.fn_get_auth_user_id_for_email(p_email);

    IF v_auth_user_id IS NOT NULL THEN
        PERFORM 1
          FROM django.auth_user au
         WHERE au.id = v_auth_user_id
           FOR UPDATE;
        RETURN QUERY SELECT v_auth_user_id, true;
        RETURN;
    END IF;

    v_auth_user_id := anagrafiche.fn_crea_auth_user(
        p_username      := COALESCE(NULLIF(btrim(p_username), ''),
                                    script.fn_username_di_default(p_email)),
        p_email         := p_email,
        p_password_hash := COALESCE(NULLIF(p_password_hash, ''),
                                    script.fn_password_inutilizzabile()),
        p_first_name    := COALESCE(p_nome, ''),
        p_last_name     := COALESCE(p_cognome, ''));

    RETURN QUERY SELECT v_auth_user_id, false;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_applica_credenziale_dell_email(p_email text, p_username text, p_password_hash text, p_nome text, p_cognome text)
IS 'La madre della credenziale: trova o crea la credenziale di un''email. Prende un lucchetto sull''email normalizzata, cosi'' due nascite sulla stessa email non arrivano all''indice unico: la seconda aspetta e trova la credenziale della prima. Se la credenziale c''e'' blocca la sua riga e la rende con riusata = true, senza cambiarla. Altrimenti la crea con anagrafiche.fn_crea_auth_user: lo username, se non arriva, e'' quello di script.fn_username_di_default; la password, se non arriva, e'' inutilizzabile (script.fn_password_inutilizzabile) e la sceglie la persona dal link. Non chiede il consenso al riuso e non dice se la credenziale e'' di un''altra persona: lo fanno i guard di chi chiama. Email vuota: E_ADMIN_VALIDAZIONE. Interna: la chiamano la creazione dell''operatore, l''invito di una veste e la madre della conferma di una domanda d''iscrizione (anagrafiche.fn_applica_conferma_iscrizione); l''app non la esegue.';
```

</div>

---
{% include-markdown "signature-core.md" %}
