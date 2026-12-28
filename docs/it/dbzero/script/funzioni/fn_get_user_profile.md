{% include-markdown "it/dbzero/script/manual/fn_get_user_profile.md" %}
# ⚙️ Funzione `fn_get_user_profile`

```sql
CREATE FUNCTION fn_get_user_profile(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_user_profile(p_auth_user_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    -- jsonb: oggetti composti qui, nessuna colonna dietro.
    v_result                  jsonb;
    v_utente                  jsonb;
    -- Blocco identita
    v_identita_id             anagrafiche.identita_digitali.id%TYPE;
    v_ruolo_applicativo       anagrafiche.identita_digitali.ruolo_applicativo%TYPE;
    v_contesto                record;   -- la tripla d'identita' della sessione (fn_current_identita_context)
    v_e_operatore             boolean;  -- la veste del profilo e' di un operatore: nessuna colonna dietro
    v_is_super_admin          boolean;  -- esito di fn_is_super_admin: nessuna colonna dietro
    -- Blocco risorse_umane
    v_risorsa_umana_id        anagrafiche.risorse_umane.id%TYPE;
    v_soggetto_ruolo_id       anagrafiche.risorse_umane.soggetto_ruolo_id%TYPE;
    v_qualifica_id            anagrafiche.risorse_umane.qualifica_id%TYPE;
    v_uo_id                   anagrafiche.risorse_umane.unita_organizzativa_id%TYPE;
    v_valido_dal              anagrafiche.risorse_umane.valido_dal%TYPE;
    v_valido_al               anagrafiche.risorse_umane.valido_al%TYPE;
    v_ru_attivo               anagrafiche.risorse_umane.attivo%TYPE;
    v_risorse_umane           jsonb;
    -- Blocco soggetto
    v_soggetto                jsonb;
    -- Blocco emittente
    v_emittente               jsonb;
    -- Variabili emittente lookup
    v_uef_id                  config.user_emittenti_fiscali.id%TYPE;
    v_ef_id                   anagrafiche.emittenti_fiscali.id%TYPE;
    v_ef_uid                  anagrafiche.emittenti_fiscali.uid%TYPE;
    v_ef_codice               anagrafiche.emittenti_fiscali.codice%TYPE;
    -- ⚠️ Fase 1 cantiere emittente (2026-08-02): era
    --   `anagrafiche.emittenti_fiscali.descrizione%TYPE`, cioe' un
    --   riferimento alla colonna che la Fase 4 elimina. Un %TYPE
    --   non somiglia a una lettura della colonna ma lo e' a tutti
    --   gli effetti: lasciato li', la DROP fallirebbe lontano da
    --   qui. Ora `text`, che e' anche il tipo della nuova sorgente
    --   (anagrafiche.soggetti.ragione_sociale_completa).
    v_ef_descrizione          text;
    v_ef_sr_id                anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
    v_ef_regime               anagrafiche.emittenti_fiscali.regime_fiscale_rf%TYPE;
    v_ef_valuta_id            anagrafiche.emittenti_fiscali.valuta_id%TYPE;
    -- Qualifica e UO risolti
    v_qualifica_codice          config.qualifiche.codice%TYPE;
    v_qualifica_codice_interno  config.qualifiche.codice_interno%TYPE;
    v_qualifica_descrizione     config.qualifiche.descrizione%TYPE;
    v_uo_codice                 config.unita_organizzative.codice%TYPE;
    v_uo_codice_interno         config.unita_organizzative.codice_interno%TYPE;
    v_uo_descrizione            config.unita_organizzative.descrizione%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: il profilo (JSONB) della credenziale, nella veste della
    --   sessione.
    -- Quale veste, nell'ordine:
    --   1. quella della sessione (app.current_identita_id), se la
    --      sessione e' di questa credenziale: una credenziale porta piu'
    --      vesti, e il profilo e' di quella con cui si e' entrati;
    --   2. senza identita' di sessione (psql, processi, test), o per la
    --      credenziale di un altro, da una sessione di operatore: la
    --      veste OPERATORE di riferimento (script.fn_veste_di_riferimento:
    --      l'accesa, o la spenta piu' recente);
    --   3. ⛔ ogni altro caso (una sessione di portale, o una che porta
    --      una veste senza dirne il tipo): nessuna. Ripiegare
    --      sull'operatore mostrerebbe i dati di un'altra veste.
    -- La risorsa umana e l'emittente configurato sono dell'operatore: per
    --   le altre vesti i due blocchi sono NULL.
    -- =========================================================

    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('p_auth_user_id', p_auth_user_id),
            NULL::uuid,
            'p_auth_user_id obbligatorio e > 0.'
        );
    END IF;

    -- 1. La veste del profilo, poi la query accorpata: auth_user +
    --    identita_digitali + risorse_umane + qualifica + UO.
    SELECT c.current_identita_id, c.ruolo_applicativo
      INTO v_contesto
      FROM script.fn_current_identita_context() c;

    v_identita_id := CASE
        WHEN v_contesto.current_identita_id IS NOT NULL
             AND script.fn_utente_di_sessione('script.fn_get_user_profile') = p_auth_user_id
            THEN v_contesto.current_identita_id
        WHEN v_contesto.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
             OR (v_contesto.ruolo_applicativo IS NULL
                 AND v_contesto.current_identita_id IS NULL)
            THEN script.fn_veste_di_riferimento(
                     p_auth_user_id, 'OPERATORE'::config.ruolo_applicativo)
    END;

    SELECT jsonb_build_object(
               'auth_user_id', au.id,
               'username',     au.username,
               'first_name',   au.first_name,
               'last_name',    au.last_name,
               'email',        au.email
           ),
           id.id,
           id.ruolo_applicativo,
           ru.id,
           id.soggetto_ruolo_id,
           ru.qualifica_id,
           ru.unita_organizzativa_id,
           ru.valido_dal,
           ru.valido_al,
           ru.attivo,
           q.codice,
           q.codice_interno,
           q.descrizione,
           uo.codice,
           uo.codice_interno,
           uo.descrizione
      INTO v_utente,
           v_identita_id,
           v_ruolo_applicativo,
           v_risorsa_umana_id,
           v_soggetto_ruolo_id,
           v_qualifica_id,
           v_uo_id,
           v_valido_dal,
           v_valido_al,
           v_ru_attivo,
           v_qualifica_codice,
           v_qualifica_codice_interno,
           v_qualifica_descrizione,
           v_uo_codice,
           v_uo_codice_interno,
           v_uo_descrizione
      FROM django.auth_user au
      LEFT JOIN anagrafiche.identita_digitali id
        ON id.id = v_identita_id
       AND id.auth_user_id = au.id
      LEFT JOIN anagrafiche.risorse_umane ru
        ON ru.soggetto_ruolo_id = id.soggetto_ruolo_id
       AND id.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
      LEFT JOIN config.qualifiche q
        ON q.id = ru.qualifica_id
      LEFT JOIN config.unita_organizzative uo
        ON uo.id = ru.unita_organizzativa_id
     WHERE au.id = p_auth_user_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('p_auth_user_id', p_auth_user_id),
            NULL::uuid,
            'auth_user con id=' || p_auth_user_id || ' non trovato.'
        );
    END IF;

    IF v_identita_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('p_auth_user_id', p_auth_user_id),
            NULL::uuid,
            'Nessuna veste per il profilo di auth_user_id=' || p_auth_user_id || '.'
        );
    END IF;

    -- ⛔ La veste della sessione e il suo tipo (app.ruolo_applicativo)
    --   devono concordare: super admin e le tre mappe dei permessi
    --   leggono il tipo, non la veste. Con una veste CLIENTE e il tipo
    --   assente, o OPERATORE, renderebbero i poteri dell'operatore.
    IF v_identita_id = v_contesto.current_identita_id
       AND v_contesto.ruolo_applicativo IS DISTINCT FROM v_ruolo_applicativo THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object(
                'identita_id', v_identita_id,
                'ruolo_veste', v_ruolo_applicativo,
                'ruolo_sessione', v_contesto.ruolo_applicativo
            ),
            NULL::uuid,
            'La sessione non dichiara il tipo della sua veste, identita id=' || v_identita_id || '.'
        );
    END IF;

    v_e_operatore := v_ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo;

    IF v_e_operatore AND v_risorsa_umana_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_ADMIN_VALIDAZIONE',
            jsonb_build_object('identita_id', v_identita_id),
            NULL::uuid,
            'Nessun record risorse_umane per identita id=' || v_identita_id || '.'
        );
    END IF;

    -- Guard: la veste non e' utilizzabile oggi (script.fn_veste_utilizzabile:
    --   accesa e nelle sue date, soggetto attivo e, per l'operatore,
    --   rapporto attivo e nelle sue date). Spenta o fuori date e' lo stesso
    --   esito: chi non entra chiede all'amministratore.
    -- ⚠️ Dopo il controllo della risorsa umana mancante: un operatore senza
    --   rapporto e' un difetto di dati (E_ADMIN_VALIDAZIONE), non un accesso
    --   chiuso, e il building block lo darebbe solo come «non utilizzabile».
    -- Il segnaposto e' lo username: e' la cosa che chi prova ad accedere
    --   riconosce.
    IF NOT script.fn_veste_utilizzabile(v_identita_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_get_user_profile',
            'E_UTENTE_DISABILITATO',
            jsonb_build_object(
                'auth_user_id', p_auth_user_id,
                'identita_id', v_identita_id,
                'risorsa_umana_id', v_risorsa_umana_id
            ),
            NULL::uuid,
            v_utente ->> 'username'
        );
    END IF;

    -- is_super_admin top-level (GUC-aware via fn_is_super_admin).
    v_is_super_admin := script.fn_is_super_admin(p_auth_user_id);

    IF v_e_operatore THEN
        v_risorse_umane := jsonb_build_object(
            'risorsa_umana_id',                v_risorsa_umana_id,
            'soggetto_ruolo_id',               v_soggetto_ruolo_id,
            'qualifica_id',                    v_qualifica_id,
            'qualifica_codice',                v_qualifica_codice,
            'qualifica_codice_interno',        v_qualifica_codice_interno,
            'qualifica_descrizione',           v_qualifica_descrizione,
            'unita_organizzativa_id',          v_uo_id,
            'unita_organizzativa_codice',      v_uo_codice,
            'unita_organizzativa_codice_interno', v_uo_codice_interno,
            'unita_organizzativa_descrizione', v_uo_descrizione,
            'valido_dal',                      v_valido_dal,
            'valido_al',                       v_valido_al,
            'attivo',                          v_ru_attivo
        );
    END IF;

    -- 2. Blocco soggetto via fn_get_soggetto_dati_by_ruolo
    SELECT row_to_json(t.*)::jsonb
      INTO v_soggetto
      FROM script.fn_get_soggetto_dati_by_ruolo(v_soggetto_ruolo_id) t;

    -- L'impronta dell'immagine del soggetto, NULL se non ne ha: chi mostra il
    --   profilo sa se chiederla, e quando e' cambiata. Sotto la row level
    --   security della sessione, come la legge chi la mostra.
    v_soggetto := v_soggetto || jsonb_build_object(
        'immagine_sha256',
        (SELECT si.sha256
           FROM anagrafiche.soggetti_immagini si
          WHERE si.soggetto_id = (v_soggetto ->> 'soggetto_id')::uuid));

    -- 3. L'emittente CONFIGURATO dell'operatore: la sua riga di
    --    config.user_emittenti_fiscali, al piu' una
    --    (uq_user_emittenti_fiscali_auth_user). Senza riga: NULL.
    --    ⚠️ Fase 1 cantiere emittente (2026-08-02):
    --    emittente_descrizione viene dalla ragione sociale del
    --    SOGGETTO dell'emittente, non da ef.descrizione.
    --    ⛔ Rev 2026-11-25 (brief-db-emittente-del-super-admin,
    --    R-DB-2): esce il ripiego sul gestore globale (la riga di
    --    anagrafiche.emittenti_fiscali_billing_account con BA NULL e
    --    is_default). Chi non aveva una riga di permesso riceveva
    --    il gestore globale COME SE FOSSE il suo emittente: il super
    --    admin, e l'operatore non ancora configurato, a cui i form
    --    proponevano di scrivere su un'azienda non sua. Il gestore
    --    globale non e' un ripiego per chi agisce (decisione di Tid,
    --    2026-11-25). Il blocco descrive l'utente, non la sessione:
    --    non segue l'emittente attivo (app.current_emittente_id), e
    --    l'emittente di chi agisce resta
    --    script.fn_resolve_emittente_for_user.
    v_emittente := NULL;

    SELECT uef.id,
           ef.id,
           ef.uid,
           ef.codice,
           s_ef.ragione_sociale_completa,
           ef.soggetto_ruolo_id,
           ef.regime_fiscale_rf,
           ef.valuta_id
      INTO v_uef_id,
           v_ef_id,
           v_ef_uid,
           v_ef_codice,
           v_ef_descrizione,
           v_ef_sr_id,
           v_ef_regime,
           v_ef_valuta_id
      FROM config.user_emittenti_fiscali uef
      JOIN anagrafiche.emittenti_fiscali ef
        ON ef.id = uef.emittente_fiscale_id
      LEFT JOIN anagrafiche.soggetti_ruoli sr_ef
        ON sr_ef.id = ef.soggetto_ruolo_id
      LEFT JOIN anagrafiche.soggetti s_ef
        ON s_ef.id = sr_ef.soggetto_id
     WHERE uef.auth_user_id = p_auth_user_id
       AND ef.attivo = true
       AND v_e_operatore;

    IF v_ef_id IS NOT NULL THEN
        DECLARE
            v_ef_soggetto jsonb;  -- riga di una funzione resa jsonb: nessuna colonna dietro
        BEGIN
            SELECT row_to_json(t.*)::jsonb
              INTO v_ef_soggetto
              FROM script.fn_get_soggetto_dati_by_ruolo(v_ef_sr_id) t;

            v_emittente := jsonb_build_object(
                'emittente_fiscale_id',      v_ef_id,
                'emittente_fiscale_uid',     v_ef_uid,
                'emittente_codice',          v_ef_codice,
                'emittente_descrizione',     v_ef_descrizione,
                'user_emittente_fiscale_id', v_uef_id,
                'regime_fiscale_rf',         v_ef_regime,
                'valuta_id',                 v_ef_valuta_id
            ) || COALESCE(v_ef_soggetto, '{}'::jsonb)
              || jsonb_build_object(
                     'immagine_sha256',
                     (SELECT si.sha256
                        FROM anagrafiche.soggetti_immagini si
                       WHERE si.soggetto_id = (v_ef_soggetto ->> 'soggetto_id')::uuid));
        END;
    END IF;

    -- 4. Risultato finale.
    v_result := jsonb_build_object(
        'utente',                   v_utente,
        'is_super_admin',           v_is_super_admin,
        'ruolo_applicativo',        v_ruolo_applicativo,
        'risorse_umane',            v_risorse_umane,
        'soggetto',                 v_soggetto,
        'emittente',                v_emittente,
        'permessi_area',            script.fn_get_user_permissions_map(p_auth_user_id),
        'azioni_abilitate',         script.fn_get_user_actions_map(p_auth_user_id),
        'permessi_oggetto',         script.fn_get_user_object_permissions_map(p_auth_user_id),
        -- rev 2026-09-25 (D-7): il flag e' della CREDENZIALE, e il default
        -- dell'assenza vive solo in fn_get_deve_cambiare_password.
        'deve_cambiare_password',   script.fn_get_deve_cambiare_password(p_auth_user_id)
    );

    RETURN v_result;
END;
$function$

COMMENT ON FUNCTION script.fn_get_user_profile(p_auth_user_id integer)
IS 'Il profilo (JSONB) della credenziale, nella veste della sessione. La veste e'' quella di app.current_identita_id quando la sessione e'' della credenziale chiesta; senza identita'' di sessione, o per la credenziale di un altro, la veste OPERATORE di riferimento (script.fn_veste_di_riferimento: l''accesa, o la spenta piu'' recente). Da una sessione di portale, o che porta una veste senza il suo tipo, il ripiego sull''operatore non c''e''. La veste della sessione e app.ruolo_applicativo devono concordare. Nessuna veste, i due che non concordano, o un operatore senza risorsa umana: E_ADMIN_VALIDAZIONE. La veste deve essere utilizzabile oggi (script.fn_veste_utilizzabile), altrimenti E_UTENTE_DISABILITATO, col segnaposto lo username. ruolo_applicativo e'' il tipo della veste e soggetto il soggetto del suo ruolo anagrafico. risorse_umane ed emittente sono dell''operatore, NULL per le altre vesti. Il blocco emittente e'' l''emittente configurato dell''operatore, la sua riga di config.user_emittenti_fiscali (al piu'' una), con emittente_descrizione = la ragione_sociale_completa del soggetto emittente; senza riga e'' NULL, anche per il super admin. I blocchi soggetto ed emittente portano immagine_sha256, l''impronta dell''immagine del loro soggetto (anagrafiche.soggetti_immagini), NULL se non ne ha o se la sessione non la vede: una sessione senza veste non ne vede nessuna. Non segue l''emittente attivo della sessione: l''emittente di chi agisce e'' script.fn_resolve_emittente_for_user. is_super_admin, permessi_area, azioni_abilitate e permessi_oggetto leggono il contesto della sessione: fuori dalla veste OPERATORE sono false e BLOCCATO. deve_cambiare_password e'' della credenziale (script.fn_get_deve_cambiare_password).';
```

</div>

---
{% include-markdown "signature-core.md" %}
