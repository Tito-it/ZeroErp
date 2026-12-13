{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_credenziale_stessa_persona.md" %}
# ⚙️ Funzione `fn_guard_credenziale_stessa_persona`

```sql
CREATE FUNCTION fn_guard_credenziale_stessa_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text, p_email text, p_porta text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_credenziale_stessa_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text, p_email text, p_porta text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fermare il riuso di una credenziale che ha una veste su
    --   un'altra persona fisica: l'email indicata e' sbagliata.
    --   La regola sta in anagrafiche.fn_credenziale_di_altra_persona.
    -- =========================================================
    IF anagrafiche.fn_credenziale_di_altra_persona(p_auth_user_id, p_soggetto_id, p_codice_fiscale) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', COALESCE(p_porta, 'anagrafiche.fn_guard_credenziale_stessa_persona'),
            'E_CREDENZIALE_ALTRA_PERSONA',
            jsonb_build_object('campo',        'email',
                               'auth_user_id', p_auth_user_id),
            NULL::uuid,
            btrim(p_email));
    END IF;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_credenziale_stessa_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text, p_email text, p_porta text)
IS 'Il guard del riuso di una credenziale: se ha una veste su una persona fisica diversa dalla persona indicata (il soggetto, o il codice fiscale quando il soggetto non c''e'' ancora) solleva E_CREDENZIALE_ALTRA_PERSONA, campo email. La regola sta in anagrafiche.fn_credenziale_di_altra_persona. Lo chiamano la creazione dell''operatore e l''invito di una veste; p_porta e'' il nome che il log registra.';
```

</div>

---
{% include-markdown "signature-core.md" %}
