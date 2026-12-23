{% include-markdown "it/dbzero/script/manual/fn_get_permessi_effettivi_aree.md" %}
# ⚙️ Funzione `fn_get_permessi_effettivi_aree`

```sql
CREATE FUNCTION fn_get_permessi_effettivi_aree(p_auth_user_id integer, p_area_schema_db character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_permessi_effettivi_aree(p_auth_user_id integer, p_area_schema_db character varying DEFAULT NULL::character varying)
 RETURNS TABLE(area_id integer, area_schema_db character varying, accesa boolean, livello_override config.livello_accesso, livello_ereditato config.livello_accesso, profilo_accesso_id integer, profilo_tipo config.tipo_profilo_accesso, profilo_descrizione text, livello config.livello_accesso, scelto boolean)
 LANGUAGE plpgsql
 STABLE ROWS 20
AS $function$
-- Scopo: la catena d'area di un operatore. Sede unica: la leggono
--   fn_resolve_livello_area, fn_get_user_permissions_map e
--   fn_get_permessi_riepilogo_aree.
DECLARE
    v_ctx_ruolo    anagrafiche.identita_digitali.ruolo_applicativo%TYPE;
    v_has_identita boolean;   -- flag calcolato (fn_has_identita_attiva)
    v_is_super     boolean;   -- flag calcolato (fn_is_super_admin)
BEGIN
    -- 0. Gate contesto GUC (fail-closed su non-OPERATORE).
    v_ctx_ruolo := NULLIF(
        current_setting('app.ruolo_applicativo', true), ''
    )::config.ruolo_applicativo;

    IF v_ctx_ruolo IS NOT NULL
       AND v_ctx_ruolo <> 'OPERATORE'::config.ruolo_applicativo THEN
        v_has_identita := false;
        v_is_super     := false;
    ELSE
        -- 1. Identita' OPERATORE attiva; 3. super admin.
        v_has_identita := script.fn_has_identita_attiva(
                              p_auth_user_id,
                              'OPERATORE'::config.ruolo_applicativo);
        v_is_super     := v_has_identita
                          AND script.fn_is_super_admin(p_auth_user_id);
    END IF;

    RETURN QUERY
    WITH voci AS (
        -- Tutto il catalogo delle aree, accese e spente (mappa, riepilogo).
        SELECT af.id AS v_area_id, af.schema_db AS v_schema, af.attivo AS v_accesa
          FROM config.aree_funzionali af
         WHERE p_area_schema_db IS NULL
        UNION ALL
        -- Una sola area (resolver puntuale): la riga c'e' anche per
        -- un'area fuori catalogo, e li' e' chiusa a tutti.
        SELECT af.id, r.schema_db, af.attivo
          FROM (VALUES (p_area_schema_db)) r(schema_db)
          LEFT JOIN config.aree_funzionali af
            ON af.schema_db = r.schema_db
         WHERE p_area_schema_db IS NOT NULL
    )
    SELECT v.v_area_id,
           v.v_schema,
           v.v_accesa IS TRUE,
           uoa.livello,
           e.livello,
           e.profilo_accesso_id,
           e.profilo_tipo,
           e.profilo_descrizione,
           -- 2. Il catalogo viene prima del super admin: un'area che non
           --    c'e' la chiede un chiamante rotto, e deve vedersi da ogni
           --    operatore; un'area spenta e' spenta per tutti.
           -- 4. Override valido; 5. ereditato dal profilo (lo spareggio
           --    e' del building block); 6. BLOCCATO.
           CASE
               WHEN NOT v_has_identita     THEN 'BLOCCATO'::config.livello_accesso
               WHEN v.v_accesa IS NOT TRUE THEN 'BLOCCATO'::config.livello_accesso
               WHEN v_is_super             THEN 'TUTTO'::config.livello_accesso
               ELSE COALESCE(uoa.livello, e.livello,
                             'BLOCCATO'::config.livello_accesso)
           END,
           (uoa.id IS NOT NULL OR e.area_id IS NOT NULL)
      FROM voci v
      LEFT JOIN config.user_override_aree uoa
        ON uoa.auth_user_id = p_auth_user_id
       AND uoa.area_id      = v.v_area_id
       AND uoa.validita @> (SELECT script.fn_data_operativa())
      LEFT JOIN script.fn_get_permessi_ereditati_aree(p_auth_user_id) e
        ON e.area_id = v.v_area_id;
END;
$function$

COMMENT ON FUNCTION script.fn_get_permessi_effettivi_aree(p_auth_user_id integer, p_area_schema_db character varying)
IS 'Le aree effettive di un operatore: la catena d''area in una sede. Per ogni area: area_id e area_schema_db, accesa (a catalogo in config.aree_funzionali e con attivo = true), livello_override (l''override utente valido alla data operativa, grezzo), livello_ereditato e il profilo che lo da'' (script.fn_get_permessi_ereditati_aree: sola veste OPERATORE), livello (il risultato della catena) e scelto (c''e'' un override valido o un profilo che copre l''area, a qualunque livello, anche BLOCCATO: falso vuol dire che il BLOCCATO e'' il default di una configurazione incompleta). La catena: gate di contesto (app.ruolo_applicativo valorizzata e diversa da OPERATORE) e veste OPERATORE non utilizzabile -> BLOCCATO; area fuori catalogo o spenta -> BLOCCATO per tutti, super admin compreso; super admin -> TUTTO; override valido; ereditato; BLOCCATO. Override, ereditato e scelto sono i dati scritti, e non cambiano col gate ne'' col super admin. p_area_schema_db NULL -> tutto il catalogo delle aree, accese e spente, con accesa che lo dice; valorizzato -> una riga, anche per un''area fuori catalogo (area_id NULL, BLOCCATO). Sede UNICA della catena d''area: la leggono script.fn_resolve_livello_area, script.fn_get_user_permissions_map e script.fn_get_permessi_riepilogo_aree. Gemella di script.fn_get_permessi_effettivi_azioni e script.fn_get_permessi_effettivi_oggetti. plpgsql, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
