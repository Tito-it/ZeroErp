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
    v_livello    config.user_override_aree.livello%TYPE;
    v_ctx_ruolo  anagrafiche.identita_digitali.ruolo_applicativo%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Risolve livello accesso area per un'area funzionale.
    --
    -- Catena:
    --   0. Gate GUC: se app.ruolo_applicativo popolata e
    --      != OPERATORE -> BLOCCATO (fail-closed).
    --   1. Assenza identita OPERATORE attiva -> BLOCCATO
    --   2. Area fuori catalogo o spenta -> BLOCCATO, a tutti
    --   3. fn_is_super_admin -> TUTTO
    --   4. Override utente area (se valido temporalmente)
    --   5. Ereditato dal profilo: fn_get_permessi_ereditati_aree
    --      (sola veste OPERATORE; AD_HOC 1 > REPARTO 2 > PORTALE 3)
    --   6. Default -> BLOCCATO
    -- Il passo 5 non riscrive lo spareggio: lo legge dal building
    -- block, sede unica, e con esso la sola veste OPERATORE.
    -- =========================================================

    -- 0. Gate contesto GUC (fail-closed su non-OPERATORE).
    v_ctx_ruolo := NULLIF(
        current_setting('app.ruolo_applicativo', true), ''
    )::config.ruolo_applicativo;

    IF v_ctx_ruolo IS NOT NULL
       AND v_ctx_ruolo <> 'OPERATORE'::config.ruolo_applicativo THEN
        RETURN 'BLOCCATO'::config.livello_accesso;
    END IF;

    -- 1. Identita OPERATORE attiva (helper DRY).
    IF NOT script.fn_has_identita_attiva(
               p_auth_user_id,
               'OPERATORE'::config.ruolo_applicativo) THEN
        RETURN 'BLOCCATO'::config.livello_accesso;
    END IF;

    -- 2. Il catalogo, prima del super admin. Un'area che non c'e'
    --    la chiede un chiamante rotto, e deve vedersi da ogni
    --    operatore; un'area spenta e' spenta per tutti.
    IF NOT EXISTS (SELECT 1
                     FROM config.aree_funzionali af
                    WHERE af.schema_db = p_area_schema_db
                      AND af.attivo) THEN
        RETURN 'BLOCCATO'::config.livello_accesso;
    END IF;

    -- 3. Super admin: tutto.
    IF script.fn_is_super_admin(p_auth_user_id) THEN
        RETURN 'TUTTO'::config.livello_accesso;
    END IF;

    -- 4. Override utente area.
    SELECT uoa.livello
      INTO v_livello
      FROM config.user_override_aree uoa
      JOIN config.aree_funzionali af ON af.id = uoa.area_id
     WHERE uoa.auth_user_id = p_auth_user_id
       AND af.schema_db = p_area_schema_db
       AND uoa.validita @> (SELECT script.fn_data_operativa());

    IF FOUND THEN
        RETURN v_livello;
    END IF;

    -- 5. Ereditato dal profilo: una riga al massimo per area
    --    (DISTINCT ON nel building block, schema_db unico).
    SELECT e.livello
      INTO v_livello
      FROM script.fn_get_permessi_ereditati_aree(p_auth_user_id) e
      JOIN config.aree_funzionali af
        ON af.id = e.area_id
     WHERE af.schema_db = p_area_schema_db;

    IF FOUND THEN
        RETURN v_livello;
    END IF;

    -- 6. Default sicuro.
    RETURN 'BLOCCATO'::config.livello_accesso;
END
$function$

COMMENT ON FUNCTION script.fn_resolve_livello_area(p_auth_user_id integer, p_area_schema_db character varying)
IS 'Risolve il livello di accesso di un utente su un''area, per schema_db. Catena: gate di contesto (app.ruolo_applicativo valorizzata e diversa da OPERATORE -> BLOCCATO), identita'' OPERATORE attiva, area a catalogo e accesa (config.aree_funzionali.attivo), super admin -> TUTTO, override utente valido, ereditato dal profilo (script.fn_get_permessi_ereditati_aree: sola veste OPERATORE, AD_HOC > REPARTO > PORTALE), default BLOCCATO. Un''area che il catalogo non ha, o spenta, e'' BLOCCATO per tutti, super admin compreso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
