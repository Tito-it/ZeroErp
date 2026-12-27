{% include-markdown "it/dbzero/script/manual/fn_scope_pratica_riservata.md" %}
# ⚙️ Funzione `fn_scope_pratica_riservata`

```sql
CREATE FUNCTION fn_scope_pratica_riservata(p_riservata boolean, p_richiedente_id integer, p_auth_user_id integer, p_super_admin boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_pratica_riservata(p_riservata boolean, p_richiedente_id integer, p_auth_user_id integer, p_super_admin boolean)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Scopo: una pratica non riservata passa; una riservata passa per il
    --   SUPER_ADMIN e per chi l'ha aperta. Mai NULL.
    SELECT NOT coalesce(p_riservata, false)
        OR coalesce(p_super_admin, false)
        OR coalesce(p_richiedente_id = p_auth_user_id, false)
$function$

COMMENT ON FUNCTION script.fn_scope_pratica_riservata(p_riservata boolean, p_richiedente_id integer, p_auth_user_id integer, p_super_admin boolean)
IS 'Funzione di scope delle policy riservata di pratiche.pratiche: una pratica non riservata passa; una riservata passa per il SUPER_ADMIN (p_super_admin) e per chi l''ha aperta (p_richiedente_id = p_auth_user_id). Con p_auth_user_id NULL resta il solo SUPER_ADMIN: e'' la forma delle policy di modifica. Non risponde mai NULL. Pura: chi guarda lo passa la policy, in sottoquery calcolate una volta per istruzione. Per una riga figlia: script.fn_scope_pratica_riservata_via.';
```

</div>

---
{% include-markdown "signature-core.md" %}
