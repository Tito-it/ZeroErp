{% include-markdown "it/dbzero/script/manual/fn_get_operatore_detail.md" %}
# ⚙️ Funzione `fn_get_operatore_detail`

```sql
CREATE FUNCTION fn_get_operatore_detail(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_operatore_detail(p_auth_user_id integer)
 RETURNS TABLE(auth_user_id integer, username character varying, email character varying, first_name character varying, last_name character varying, soggetto_cognome text, soggetto_nome text, soggetto_id uuid, ragione_sociale_completa text, codice_fiscale text, is_super_admin boolean, ruolo_applicativo text, is_active boolean, unita_organizzativa_id integer, unita_organizzativa_nome text, risorsa_umana_id bigint, attivo boolean, valido_dal text, valido_al text, override_aree_count bigint, override_azioni_count bigint, emittenti_count bigint, emittenti_descrizione text, last_login timestamp with time zone, invito_inviato_at timestamp with time zone, deve_cambiare_password boolean, can_invite boolean, invite_reason text, can_disable boolean, disable_reason text, can_demote_super_admin boolean, demote_reason text, veste_attiva boolean, invite_reason_key text, disable_reason_key text, demote_reason_key text, can_set_valido_al boolean, valido_al_reason text, valido_al_reason_key text)
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Update Chunk A Fase 7 (2026-04-29):
    --   Rimossa chiamata interna a script.fn_get_ruolo_sistema.
    --   Il campo ruolo_sistema (output text, contratto BE
    --   invariato) viene calcolato inline con CASE WHEN su
    --   fn_has_identita_attiva + fn_is_super_admin - stessa
    --   logica del wrapper legacy ma senza dispatch
    --   intermedio (un livello di chiamata in meno).
    --
    --   Drop output column rinviato a Chunk B post BE migrato.
    --
    -- Fase 1 cantiere emittente (2026-08-02):
    --   emittenti_descrizione aggrega la SOLA
    --   ragione_sociale_completa del soggetto. Il COALESCE su
    --   ef.descrizione e' caduto sia nel valore sia nell'ORDER BY
    --   dell'aggregazione: lasciarlo nell'ORDER BY avrebbe
    --   ordinato l'elenco per un campo non piu' mostrato.
    --
    -- Rev 20260925-54 (R-9 del piano BE/FE):
    --   UNA veste OPERATORE, non un JOIN: il modello ne ammette piu'
    --   d'una spenta (l'unique vale solo WHERE attivo), e il JOIN
    --   nudo restituiva una riga per veste. Si mostra quella attiva
    --   (al piu' una, per l'unique), altrimenti la spenta piu'
    --   recente. Con piu' vesti spente l'invito non e' offerto
    --   (fn_check_operatore_invitabile, rev -53).
    --   veste_attiva: lo stato di QUELLA veste (NULL se non ce n'e'
    --   nessuna). Ne' attivo (risorsa umana) ne' is_active
    --   (credenziale, derivato da tutte le vesti) lo dicevano.
    --   ⭐ Rev 2026-10-02 (brief-db-be-fe-area-accessi R-DB-1): la
    --   regola «l'accesa, altrimenti la spenta piu' recente» non si
    --   scrive piu' qui: e' script.fn_veste_di_riferimento, che legge
    --   anche fn_get_user_profile (regola del 2). Dopo R-DB-1 un
    --   operatore spento dall'amministratore resta OPERATORE e compare
    --   qui per intero (prima, DISABILITATO, usciva con i campi vuoti).
    --
    -- Rev 20260927-01/-02 (brief §16):
    --   I motivi sono CODICI con la loro chiave i18n, non frasi.
    --   invite_reason/_key li inoltra dalla check (sede unica);
    --   disable e demote: ULTIMO_SUPER_ADMIN, una chiave per verbo.
    --
    -- Rev 20261007-27 (brief-db-veste-utilizzabile §10):
    --   la data di fine del RAPPORTO (risorse_umane.valido_al, il campo
    --   «Valido al» del drawer) ha la sua terna. Stessa condizione di
    --   can_disable: dal -17 fn_check_ultimo_super_admin_attivo chiede
    --   l'ultimo SUPER_ADMIN SENZA SCADENZA, e il guard -20 ferma la data
    --   di fine sul rapporto con la stessa regola. Chiave propria: la
    --   frase dice QUALE gesto e' spento. Chi ha gia' una data di fine
    --   non e' «senza scadenza»: risponde true, anche per toglierla.
    -- =========================================================
    RETURN QUERY
    WITH ctx AS (
        SELECT
            script.fn_check_operatore_invitabile(p_auth_user_id) AS inv_jsonb,
            script.fn_is_super_admin(p_auth_user_id) AS is_sa,
            script.fn_check_ultimo_super_admin_attivo(p_auth_user_id) AS is_last_sa
    )
    SELECT
        au.id                                                  AS auth_user_id,
        au.username,
        au.email,
        au.first_name,
        au.last_name,
        COALESCE(s.cognome, au.last_name)                      AS soggetto_cognome,
        COALESCE(s.nome,    au.first_name)                     AS soggetto_nome,
        s.id                                                   AS soggetto_id,
        s.ragione_sociale_completa,
        s.codice_fiscale,
        ctx.is_sa                                              AS is_super_admin,
        id.ruolo_applicativo::text                             AS ruolo_applicativo,
        au.is_active,
        ru.unita_organizzativa_id,
        uo.descrizione                                         AS unita_organizzativa_nome,
        ru.id                                                  AS risorsa_umana_id,
        ru.attivo,
        ru.valido_dal::text                                    AS valido_dal,
        ru.valido_al::text                                     AS valido_al,
        COALESCE((SELECT COUNT(*) FROM config.user_override_aree uoa
                   WHERE uoa.auth_user_id = au.id), 0)         AS override_aree_count,
        COALESCE((SELECT COUNT(*) FROM config.user_override_azioni uoz
                   WHERE uoz.auth_user_id = au.id), 0)         AS override_azioni_count,
        COALESCE(ef_agg.cnt, 0)                                AS emittenti_count,
        ef_agg.descrizione                                     AS emittenti_descrizione,
        au.last_login,
        id.invito_inviato_at,
        -- rev 2026-09-25 (D-7): il flag e' della CREDENZIALE.
        script.fn_get_deve_cambiare_password(au.id),
        (ctx.inv_jsonb ->> 'invitabile')::boolean              AS can_invite,
        ctx.inv_jsonb ->> 'reason'                             AS invite_reason,
        NOT ctx.is_last_sa                                     AS can_disable,
        CASE WHEN ctx.is_last_sa
             THEN 'ULTIMO_SUPER_ADMIN'
             ELSE NULL
        END                                                    AS disable_reason,
        CASE WHEN ctx.is_sa
             THEN NOT ctx.is_last_sa
             ELSE NULL
        END                                                    AS can_demote_super_admin,
        CASE
             WHEN NOT ctx.is_sa  THEN NULL
             WHEN ctx.is_last_sa THEN 'ULTIMO_SUPER_ADMIN'
             ELSE NULL
        END                                                    AS demote_reason,
        id.attivo                                              AS veste_attiva,
        ctx.inv_jsonb ->> 'reason_key'                         AS invite_reason_key,
        CASE WHEN ctx.is_last_sa
             THEN 'amministrazione.operatori.disabilita_reason.ultimo_super_admin'
             ELSE NULL
        END                                                    AS disable_reason_key,
        CASE
             WHEN NOT ctx.is_sa  THEN NULL
             WHEN ctx.is_last_sa THEN 'amministrazione.operatori.rimuovi_super_admin_reason.ultimo_super_admin'
             ELSE NULL
        END                                                    AS demote_reason_key,
        NOT ctx.is_last_sa                                     AS can_set_valido_al,
        CASE WHEN ctx.is_last_sa
             THEN 'ULTIMO_SUPER_ADMIN'
             ELSE NULL
        END                                                    AS valido_al_reason,
        CASE WHEN ctx.is_last_sa
             THEN 'amministrazione.operatori.valido_al_reason.ultimo_super_admin'
             ELSE NULL
        END                                                    AS valido_al_reason_key
      FROM django.auth_user au
      LEFT JOIN anagrafiche.identita_digitali id
        ON id.id = script.fn_veste_di_riferimento(
                       au.id, 'OPERATORE'::config.ruolo_applicativo)
      LEFT JOIN anagrafiche.soggetti_ruoli sr
        ON sr.id = id.soggetto_ruolo_id
      LEFT JOIN anagrafiche.risorse_umane ru
        ON ru.soggetto_ruolo_id = sr.id
      LEFT JOIN anagrafiche.soggetti s
        ON s.id = sr.soggetto_id
      LEFT JOIN config.unita_organizzative uo
        ON uo.id = ru.unita_organizzativa_id
      LEFT JOIN LATERAL (
          SELECT
              COUNT(*) AS cnt,
              string_agg(
                  s_ef.ragione_sociale_completa,
                  ', '
                  ORDER BY s_ef.ragione_sociale_completa
              ) AS descrizione
            FROM config.user_emittenti_fiscali uef
            JOIN anagrafiche.emittenti_fiscali ef
              ON ef.id = uef.emittente_fiscale_id
            LEFT JOIN anagrafiche.soggetti_ruoli sr_ef
              ON sr_ef.id = ef.soggetto_ruolo_id
            LEFT JOIN anagrafiche.soggetti s_ef
              ON s_ef.id = sr_ef.soggetto_id
           WHERE uef.auth_user_id = au.id
      ) ef_agg ON true
      CROSS JOIN ctx
     WHERE au.id = p_auth_user_id;
END;
$function$

COMMENT ON FUNCTION script.fn_get_operatore_detail(p_auth_user_id integer)
IS 'La riga di dettaglio di un operatore per il drawer di amministrazione, con le sue capability. Una riga anche con piu'' vesti OPERATORE: quella di script.fn_veste_di_riferimento, l''accesa o la spenta piu'' recente; veste_attiva ne dice lo stato, NULL senza veste OPERATORE. Un operatore spento compare per intero. emittenti_descrizione aggrega le ragioni sociali degli emittenti assegnati; deve_cambiare_password e'' della credenziale (script.fn_get_deve_cambiare_password). Ogni capability porta il motivo come codice con la sua chiave i18n, NULL quando l''azione e'' ammessa. can_invite: script.fn_check_operatore_invitabile, coi suoi codici in invite_reason e invite_reason_key. can_disable, can_demote_super_admin e can_set_valido_al: false per l''ultimo SUPER_ADMIN senza scadenza (script.fn_check_ultimo_super_admin_attivo), con motivo ULTIMO_SUPER_ADMIN e chiavi amministrazione.operatori.disabilita_reason.ultimo_super_admin, amministrazione.operatori.rimuovi_super_admin_reason.ultimo_super_admin e amministrazione.operatori.valido_al_reason.ultimo_super_admin. can_demote_super_admin e'' NULL per chi non e'' super admin. can_set_valido_al riguarda la data di fine del rapporto (risorse_umane.valido_al): un amministratore che ne ha gia'' una risponde true, anche per toglierla. Zero righe per una credenziale inesistente. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
