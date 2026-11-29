{% include-markdown "it/dbzero/script/manual/fn_nome_utente_di_sessione.md" %}
# ⚙️ Funzione `fn_nome_utente_di_sessione`

```sql
CREATE FUNCTION fn_nome_utente_di_sessione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_nome_utente_di_sessione()
 RETURNS text
 LANGUAGE sql
 STABLE PARALLEL SAFE
AS $function$
    -- Scopo: il nome di chi sta lavorando. La GUC del backend; senza,
    --   l'utente di connessione. session_user, non current_user: dentro una
    --   SECURITY DEFINER current_user è il proprietario, e la colonna
    --   direbbe sempre lo stesso nome.
    SELECT COALESCE(NULLIF(pg_catalog.btrim(pg_catalog.current_setting('app.jwt_user', true)), ''),
                    session_user::text);
$function$

COMMENT ON FUNCTION script.fn_nome_utente_di_sessione()
IS 'BB: chi sta lavorando, per nome. È la GUC app.jwt_user che il backend scrive a ogni richiesta; se manca, è vuota o di soli spazi, l''utente di connessione (session_user), che non cambia dentro una SECURITY DEFINER né con SET ROLE: un verbo DEFINER senza GUC scrive chi si è collegato, non il proprietario delle funzioni. Il valore lo dichiara il backend: dice chi ha agito secondo l''applicazione, non lo prova. Ogni colonna e ogni variabile che registra l''autore di una scrittura (user_insert, user_update, le colonne «_da» timbrate da un trigger, la versione dello storico) passa da qui, invece di leggere la GUC da sé. L''id dell''utente, invece del nome, è script.fn_utente_di_sessione. STABLE, INVOKER, non legge tabelle, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
