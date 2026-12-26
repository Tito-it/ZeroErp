{% include-markdown "it/dbzero/script/manual/fn_get_user_permissions_map.md" %}
# ⚙️ Funzione `fn_get_user_permissions_map`

```sql
CREATE FUNCTION fn_get_user_permissions_map(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_user_permissions_map(p_auth_user_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   La mappa dei livelli di accesso di un utente su tutte le
    --   aree accese, in una chiamata: jsonb { "schema": "LIV" }.
    --   La catena non sta qui: sono le righe di
    --   script.fn_get_permessi_effettivi_aree, sede unica.
    -- =========================================================

    -- Guard parametro obbligatorio.
    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_permissions_map',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('p_auth_user_id', p_auth_user_id),
            NULL::uuid,
            'p_auth_user_id obbligatorio e > 0.'
        );
    END IF;

    RETURN (
        SELECT COALESCE(
                   jsonb_object_agg(e.area_schema_db, e.livello::text),
                   '{}'::jsonb)
          FROM script.fn_get_permessi_effettivi_aree(p_auth_user_id) e
         WHERE e.accesa
    );
END;
$function$

COMMENT ON FUNCTION script.fn_get_user_permissions_map(p_auth_user_id integer)
IS 'La mappa dei livelli di accesso di un utente su tutte le aree accese, in una chiamata: jsonb {schema_db: livello}, {} se nessuna area e'' accesa. I livelli sono quelli di script.fn_get_permessi_effettivi_aree, sede unica della catena d''area: con una veste di sessione diversa da OPERATORE o senza veste OPERATORE utilizzabile tutte BLOCCATO, il super admin tutte TUTTO. Un''area spenta non compare. Utente NULL o <= 0 -> E_ADMIN_VALIDAZIONE. La leggono script.fn_get_user_profile, ui.fn_resolve_dashboard_config e il backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
