{% include-markdown "it/dbzero/script/manual/fn_get_uo_superiori_ids_for_user.md" %}
# ⚙️ Funzione `fn_get_uo_superiori_ids_for_user`

```sql
CREATE FUNCTION fn_get_uo_superiori_ids_for_user(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_uo_superiori_ids_for_user(p_auth_user_id integer)
 RETURNS integer[]
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: il reparto di chi guarda e tutti quelli sopra, fino alla radice.
    -- UNION e non UNION ALL: un reparto gia' visto non torna, e un ciclo
    --   nell'albero si ferma.
    WITH RECURSIVE su AS (
        SELECT uo.id, uo.parent_id
          FROM config.unita_organizzative uo
         WHERE uo.id = script.fn_get_uo_id_for_user(p_auth_user_id)
        UNION
        SELECT uo.id, uo.parent_id
          FROM su
          JOIN config.unita_organizzative uo ON uo.id = su.parent_id
    )
    SELECT coalesce(array_agg(su.id), '{}'::integer[]) FROM su
$function$

COMMENT ON FUNCTION script.fn_get_uo_superiori_ids_for_user(p_auth_user_id integer)
IS 'Il reparto dell''operatore (script.fn_get_uo_id_for_user) e tutti quelli sopra di lui, fino alla radice dell''albero. Elenco vuoto, mai NULL, per chi non ha un reparto. Un ciclo nell''albero non la blocca. La legge la policy di pratiche.eventi_agenda, una volta per istruzione: un evento condiviso con un reparto lo leggono quel reparto e quelli sotto. STABLE, INVOKER, COST 5000.';
```

</div>

---
{% include-markdown "signature-core.md" %}
