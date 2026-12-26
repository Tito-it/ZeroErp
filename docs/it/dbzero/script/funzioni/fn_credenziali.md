{% include-markdown "it/dbzero/script/manual/fn_credenziali.md" %}
# ⚙️ Funzione `fn_credenziali`

```sql
CREATE FUNCTION fn_credenziali()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_credenziali()
 RETURNS TABLE(auth_user_id integer, username text, email text, nome text, cognome text, is_active boolean, last_login timestamp with time zone)
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Tutte, senza filtro: anche le spente e quelle senza veste. Chi
    -- legge decide cosa mostrare (le viste dell'area Accessi le
    -- ripartiscono con script.fn_categoria_accesso).
    RETURN QUERY
    SELECT au.id,
           au.username::text,
           NULLIF(btrim(au.email), '')::text,
           NULLIF(btrim(au.first_name), '')::text,
           NULLIF(btrim(au.last_name), '')::text,
           au.is_active,
           au.last_login
      FROM django.auth_user au;
END;
$function$

COMMENT ON FUNCTION script.fn_credenziali()
IS 'L''elenco di tutte le credenziali (django.auth_user), anche spente e senza vesti: auth_user_id, username, email, nome, cognome (le stringhe vuote di Django rese NULL), is_active, last_login. Esiste perche'' una vista non puo'' nominare django.*: si risolve alla CREATE, e quelle tabelle le crea manage.py migrate dopo le migrazioni del DB. Una funzione plpgsql si risolve all''esecuzione, e le viste passano da qui: anagrafiche.vw_accessi_altri, anagrafiche.vw_accessi_sistema, vendite.vw_recuperi_numeri. Gemella per elenco di script.fn_get_auth_user_stato. Niente password ne'' flag di Django che il DB non governa. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
