{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_riuso_credenziale_confermato.md" %}
# ⚙️ Funzione `fn_guard_riuso_credenziale_confermato`

```sql
CREATE FUNCTION fn_guard_riuso_credenziale_confermato(p_email text, p_trovata integer, p_riusa_auth_user_id integer, p_porta text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_riuso_credenziale_confermato(p_email text, p_trovata integer, p_riusa_auth_user_id integer, p_porta text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_username text;   -- colonna di django.auth_user: niente %TYPE
    v_vesti    jsonb;  -- l'elenco reso da fn_get_credenziale_per_email: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il consenso al riuso: la dichiarazione p_riusa_auth_user_id
    --   deve essere la credenziale trovata per l'email,
    --   p_trovata (NULL se l'email e' nuova). Qualunque
    --   differenza ferma PRIMA che il riuso diventi definitivo.
    --
    -- Regole:
    --   - username e vesti dal building block che legge anche il
    --     dialogo di conferma del backend: rifiuto e dialogo
    --     mostrano la stessa cosa;
    --   - zero righe se l'email non ha credenziale: SELECT INTO
    --     azzera le variabili, e le vesti tornano all'array vuoto.
    -- =========================================================
    IF p_riusa_auth_user_id IS DISTINCT FROM p_trovata THEN
        SELECT c.username, c.vesti
          INTO v_username, v_vesti
          FROM script.fn_get_credenziale_per_email(p_email) c;
        v_vesti := COALESCE(v_vesti, '[]'::jsonb);

        PERFORM script.fn_log_and_raise_error(
            'database', COALESCE(p_porta, 'anagrafiche.fn_guard_riuso_credenziale_confermato'),
            'E_CREDENZIALE_DA_CONFERMARE',
            jsonb_build_object('campo',              'email',
                               'auth_user_id',       p_trovata,
                               'username',           v_username,
                               'vesti',              v_vesti,
                               'riusa_auth_user_id', p_riusa_auth_user_id),
            NULL::uuid,
            btrim(p_email),
            COALESCE(v_username, '-'));
    END IF;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_riuso_credenziale_confermato(p_email text, p_trovata integer, p_riusa_auth_user_id integer, p_porta text)
IS 'Il consenso al riuso di una credenziale: creare una veste su un''email che ha gia'' una credenziale la riusa, ma non in silenzio. La dichiarazione (p_riusa_auth_user_id) deve essere la credenziale trovata (p_trovata, NULL se l''email e'' nuova); altrimenti E_CREDENZIALE_DA_CONFERMARE, campo email, con lo username e le vesti trovati letti da script.fn_get_credenziale_per_email, la stessa lettura del dialogo di conferma. Lo chiamano la creazione dell''operatore e l''invito di una veste; p_porta e'' il nome che il log registra.';
```

</div>

---
{% include-markdown "signature-core.md" %}
