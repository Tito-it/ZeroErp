{% include-markdown "it/dbzero/script/manual/fn_resolve_livello_area.md" %}
# ⚙️ Funzione `fn_resolve_livello_area`

```sql
CREATE FUNCTION fn_resolve_livello_area(p_auth_user_id integer, p_area_schema_db character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_resolve_livello_area(p_auth_user_id integer, p_area_schema_db character varying)
 RETURNS config.livello_accesso
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_livello config.user_override_aree.livello%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il livello di accesso di un utente su UN'area, per
    --   schema_db. La catena non sta qui: e' la colonna livello
    --   di script.fn_get_permessi_effettivi_aree, sede unica.
    -- =========================================================

    -- Un'area NULL non e' un'area: BLOCCATO. Senza questa riga la
    -- sede comune la leggerebbe come «tutto il catalogo».
    IF p_area_schema_db IS NULL THEN
        RETURN 'BLOCCATO'::config.livello_accesso;
    END IF;

    -- Una riga sempre, anche per un'area fuori catalogo (BLOCCATO).
    SELECT e.livello
      INTO v_livello
      FROM script.fn_get_permessi_effettivi_aree(
               p_auth_user_id, p_area_schema_db) e;

    RETURN COALESCE(v_livello, 'BLOCCATO'::config.livello_accesso);
END
$function$

COMMENT ON FUNCTION script.fn_resolve_livello_area(p_auth_user_id integer, p_area_schema_db character varying)
IS 'Il livello di accesso di un utente su un''area, per schema_db: la colonna livello di script.fn_get_permessi_effettivi_aree, sede unica della catena d''area (gate di contesto, veste OPERATORE utilizzabile, area a catalogo e accesa, super admin -> TUTTO, override utente valido, ereditato dal profilo, default BLOCCATO). Un''area NULL, che il catalogo non ha o spenta e'' BLOCCATO per tutti, super admin compreso. La leggono script.fn_guard_livello_area, script.fn_get_permessi_effettivi_azioni e script.fn_get_permessi_effettivi_oggetti per il tetto d''area, la fixture dbops.fn_pgtap_concedi_azione e il backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
