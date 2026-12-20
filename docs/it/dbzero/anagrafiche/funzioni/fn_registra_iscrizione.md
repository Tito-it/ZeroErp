{% include-markdown "it/dbzero/anagrafiche/manual/fn_registra_iscrizione.md" %}
# ⚙️ Funzione `fn_registra_iscrizione`

```sql
CREATE FUNCTION fn_registra_iscrizione(p_indirizzo text, p_email character varying, p_tipo_soggetto_dettaglio_id bigint, p_token_hash character varying, p_provenienza inet, p_utility_id integer, p_stato_iso2 character, p_codice_fiscale text, p_partita_iva text, p_cognome text, p_nome text, p_sesso character varying, p_data_nascita date, p_comune_nascita_id integer, p_ragione_sociale text, p_referente text, p_forma_giuridica_id bigint, p_provincia_rea_id integer, p_iscrizione_rea character varying, p_capitale_sociale numeric, p_socio_unico anagrafiche.socio_unico_enum, p_liquidazione anagrafiche.liquidazione_enum, p_destinatario_fe character varying, p_pec_fatturazione character varying, p_codice_sdi character varying, p_data_costituzione date, p_indirizzi jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_registra_iscrizione(p_indirizzo text, p_email character varying, p_tipo_soggetto_dettaglio_id bigint, p_token_hash character varying, p_provenienza inet, p_utility_id integer DEFAULT NULL::integer, p_stato_iso2 character DEFAULT NULL::bpchar, p_codice_fiscale text DEFAULT NULL::text, p_partita_iva text DEFAULT NULL::text, p_cognome text DEFAULT NULL::text, p_nome text DEFAULT NULL::text, p_sesso character varying DEFAULT NULL::character varying, p_data_nascita date DEFAULT NULL::date, p_comune_nascita_id integer DEFAULT NULL::integer, p_ragione_sociale text DEFAULT NULL::text, p_referente text DEFAULT NULL::text, p_forma_giuridica_id bigint DEFAULT NULL::bigint, p_provincia_rea_id integer DEFAULT NULL::integer, p_iscrizione_rea character varying DEFAULT NULL::character varying, p_capitale_sociale numeric DEFAULT NULL::numeric, p_socio_unico anagrafiche.socio_unico_enum DEFAULT NULL::anagrafiche.socio_unico_enum, p_liquidazione anagrafiche.liquidazione_enum DEFAULT NULL::anagrafiche.liquidazione_enum, p_destinatario_fe character varying DEFAULT NULL::character varying, p_pec_fatturazione character varying DEFAULT NULL::character varying, p_codice_sdi character varying DEFAULT NULL::character varying, p_data_costituzione date DEFAULT NULL::date, p_indirizzi jsonb DEFAULT '[]'::jsonb)
 RETURNS TABLE(iscrizione_id bigint, scadenza timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi          text := 'anagrafiche.fn_registra_iscrizione';  -- un nome: nessuna colonna
    -- i parametri dell'iscrizione, validati: nessuna colonna
    v_par          record;
    v_bloccato     config.iscrizioni_provenienze.bloccato_fino_a%TYPE;
    v_porta_id     anagrafiche.iscrizioni.porta_id%TYPE;
    v_azienda      anagrafiche.iscrizioni.emittente_soggetto_ruolo_id%TYPE;
    v_utility_id   anagrafiche.iscrizioni.utility_id%TYPE;
    v_aperte       integer;  -- un conteggio: nessuna colonna
    v_stato_id     anagrafiche.iscrizioni.stato_id%TYPE;
    v_email        anagrafiche.iscrizioni.email%TYPE;
    v_cf           anagrafiche.iscrizioni.codice_fiscale%TYPE;
    v_piva         anagrafiche.iscrizioni.partita_iva%TYPE;
    v_id           anagrafiche.iscrizioni.id%TYPE;
    v_scadenza     config.token_monouso.scadenza%TYPE;
    v_codice       config.codici_errore.codice%TYPE;  -- dal CONSTRAINT_NAME dell'errore
    v_ttl          integer;  -- ttl della regola CLEANUP_AT: nessuna colonna
    v_scritte      jsonb;    -- le righe scritte per tabella prima della nascita: nessuna colonna
    v_vincoli      text;     -- i vincoli differiti da far scattare, per nome: nessuna colonna
    v_ammessa      boolean;  -- la natura dichiarata e' ammessa per il cliente: nessuna colonna
    v_ruolo        config.tipi_ruoli.descrizione%TYPE;
    v_natura       config.tipi_soggetto_dettaglio.descrizione%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Registrare la domanda d'iscrizione arrivata dalla porta
    --   p_indirizzo, da una richiesta anonima, col token della
    --   conferma. Rende la domanda e la scadenza del token.
    --
    -- Regole:
    --   - utente in sessione, o email, natura, hash o provenienza
    --     mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA (il backend e'
    --     rotto, non chi compila);
    --   - provenienza frenata: E_ISCRIZIONE_FRENATA;
    --   - nessuna porta accesa: E_PORTA_NON_TROVATA;
    --   - nessuna utility aperta: E_ISCRIZIONE_CHIUSA; utility
    --     non aperta: E_ISCRIZIONE_UTILITY_NON_APERTA; piu'
    --     d'una e nessuna scelta: E_ISCRIZIONE_UTILITY_DA_SCEGLIERE;
    --   - natura dichiarata che il ruolo cliente non ammette
    --     oggi: E_RUOLO_NATURA_NON_AMMESSA;
    --   - i dati: le regole della creazione del soggetto, coi
    --     loro codici (la prova della nascita);
    --   - mai «esiste gia'».
    -- =========================================================

    -- 1. Anonima davvero (Q-L8-1).
    IF script.fn_utente_di_sessione(v_chi) IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('utente_in_sessione', true),
            NULL::uuid,
            v_chi, 'verbo anonimo chiamato con un utente in sessione');
    END IF;

    v_email := lower(btrim(p_email));
    IF NULLIF(v_email, '') IS NULL
       OR p_tipo_soggetto_dettaglio_id IS NULL
       OR NULLIF(btrim(p_token_hash), '') IS NULL
       OR p_provenienza IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('email_presente',       NULLIF(v_email, '') IS NOT NULL,
                               'natura_presente',      p_tipo_soggetto_dettaglio_id IS NOT NULL,
                               'token_presente',       NULLIF(btrim(p_token_hash), '') IS NOT NULL,
                               'provenienza_presente', p_provenienza IS NOT NULL),
            NULL::uuid,
            v_chi, 'email, natura, hash del token e provenienza obbligatori');
    END IF;

    SELECT ip.* INTO v_par FROM script.fn_iscrizione_parametri() ip;

    -- 2. Il freno.
    SELECT pr.bloccato_fino_a
      INTO v_bloccato
      FROM config.iscrizioni_provenienze pr
     WHERE pr.provenienza = p_provenienza;

    IF v_bloccato > now() THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_FRENATA',
            jsonb_build_object('provenienza', p_provenienza::text,
                               'bloccato_fino_a', v_bloccato),
            NULL::uuid,
            ceil(extract(epoch FROM v_bloccato - now()) / 60)::integer::text);
    END IF;

    -- 3. L'azienda dalla porta.
    SELECT po.porta_id, po.emittente_soggetto_ruolo_id
      INTO v_porta_id, v_azienda
      FROM script.fn_porta_dell_indirizzo(p_indirizzo) po;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_PORTA_NON_TROVATA',
            jsonb_build_object('indirizzo', p_indirizzo),
            NULL::uuid,
            COALESCE(p_indirizzo, ''));
    END IF;

    -- 4. L'utility fra le aperte.
    SELECT count(*), min(ua.utility_id)
      INTO v_aperte, v_utility_id
      FROM anagrafiche.fn_utility_aperte_iscrizione(v_azienda) ua;

    IF v_aperte = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_CHIUSA',
            jsonb_build_object('porta_id', v_porta_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_utility_id IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1
                         FROM anagrafiche.fn_utility_aperte_iscrizione(v_azienda) ua
                        WHERE ua.utility_id = p_utility_id) THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', v_chi, 'E_ISCRIZIONE_UTILITY_NON_APERTA',
                jsonb_build_object('campo', 'utility_id',
                                   'utility_id', p_utility_id,
                                   'porta_id', v_porta_id),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
        v_utility_id := p_utility_id;
    ELSIF v_aperte > 1 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_UTILITY_DA_SCEGLIERE',
            jsonb_build_object('campo', 'utility_id',
                               'porta_id', v_porta_id,
                               'aperte', v_aperte),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 5. Stato e identificativo.
    v_stato_id := script.fn_stato_id_dichiarato(p_stato_iso2, v_chi);
    v_cf       := script.fn_identificativo_fiscale_forma(p_codice_fiscale);
    v_piva     := script.fn_identificativo_fiscale_forma(p_partita_iva);

    -- 5-bis. La natura dichiarata, per il ruolo cliente: la stessa
    --    regola del guard che la giudica quando il ruolo nasce. Si
    --    giudica sempre, anche se il soggetto c'e' gia': il rifiuto
    --    dipende solo da cio' che chi compila ha scritto. Una natura
    --    che non c'e' la dice la FK della domanda. La regola sta in
    --    anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo: la
    --    macro-tipologia dalla matrice e il privato dal flag del ruolo.
    SELECT n.ammessa,
           COALESCE(tr.descrizione, tr.codice_interno),
           COALESCE(tsd.descrizione, tsd.codice_interno)
      INTO v_ammessa, v_ruolo, v_natura
      FROM config.tipi_ruoli tr
      JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = p_tipo_soggetto_dettaglio_id
      JOIN anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(tr.id, script.fn_data_operativa()) n
        ON n.tipo_soggetto_dettaglio_id = tsd.id
     WHERE tr.codice_interno = 'CL';

    IF v_ammessa IS FALSE THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_RUOLO_NATURA_NON_AMMESSA',
            jsonb_build_object('campo', 'tipo_soggetto_dettaglio_id',
                               'tipo_soggetto_dettaglio_id', p_tipo_soggetto_dettaglio_id,
                               'porta_id', v_porta_id),
            NULL::uuid,
            v_ruolo, v_natura);
    END IF;

    -- 6. La domanda: la nuova sostituisce quella in attesa (D-P7).
    v_scadenza := now() + make_interval(hours => v_par.token_ore);

    INSERT INTO anagrafiche.iscrizioni AS i (
        porta_id, emittente_soggetto_ruolo_id, utility_id, email,
        tipo_soggetto_dettaglio_id, stato_id, codice_fiscale, partita_iva,
        cognome, nome, sesso, data_nascita, comune_nascita_id,
        ragione_sociale, referente, forma_giuridica_id, provincia_rea_id,
        iscrizione_rea, capitale_sociale, socio_unico, liquidazione,
        destinatario_fe, pec_fatturazione, codice_sdi, data_costituzione,
        indirizzi, cleanup_at)
    VALUES (
        v_porta_id, v_azienda, v_utility_id, v_email,
        p_tipo_soggetto_dettaglio_id, v_stato_id, v_cf, v_piva,
        p_cognome, p_nome, p_sesso, p_data_nascita, p_comune_nascita_id,
        p_ragione_sociale, p_referente, p_forma_giuridica_id, p_provincia_rea_id,
        p_iscrizione_rea, p_capitale_sociale, p_socio_unico, p_liquidazione,
        p_destinatario_fe, p_pec_fatturazione, p_codice_sdi, p_data_costituzione,
        COALESCE(p_indirizzi, '[]'), v_scadenza)
    ON CONFLICT (porta_id, email, stato_id, codice_fiscale, partita_iva)
       WHERE stato = 'IN_ATTESA'
    DO UPDATE SET
        emittente_soggetto_ruolo_id = EXCLUDED.emittente_soggetto_ruolo_id,
        utility_id                  = EXCLUDED.utility_id,
        tipo_soggetto_dettaglio_id  = EXCLUDED.tipo_soggetto_dettaglio_id,
        cognome                     = EXCLUDED.cognome,
        nome                        = EXCLUDED.nome,
        sesso                       = EXCLUDED.sesso,
        data_nascita                = EXCLUDED.data_nascita,
        comune_nascita_id           = EXCLUDED.comune_nascita_id,
        ragione_sociale             = EXCLUDED.ragione_sociale,
        referente                   = EXCLUDED.referente,
        forma_giuridica_id          = EXCLUDED.forma_giuridica_id,
        provincia_rea_id            = EXCLUDED.provincia_rea_id,
        iscrizione_rea              = EXCLUDED.iscrizione_rea,
        capitale_sociale            = EXCLUDED.capitale_sociale,
        socio_unico                 = EXCLUDED.socio_unico,
        liquidazione                = EXCLUDED.liquidazione,
        destinatario_fe             = EXCLUDED.destinatario_fe,
        pec_fatturazione            = EXCLUDED.pec_fatturazione,
        codice_sdi                  = EXCLUDED.codice_sdi,
        data_costituzione           = EXCLUDED.data_costituzione,
        indirizzi                   = EXCLUDED.indirizzi,
        cleanup_at                  = EXCLUDED.cleanup_at
    RETURNING i.id INTO v_id;

    -- 7. La prova della nascita, solo se il soggetto non c'e'.
    IF NOT EXISTS (
           SELECT 1
             FROM anagrafiche.soggetti s
            WHERE s.stato_id = v_stato_id
              AND s.id_fiscale_univoco_cf_piva =
                  script.fn_id_fiscale_univoco_cf_piva(v_cf, v_piva)) THEN
        BEGIN
            -- I guard differiti dei soggetti (indirizzi, contatti, dati
            -- societari) aspettano la creazione intera, come al COMMIT, e
            -- parlano all'IMMEDIATE; l'annullamento della sottotransazione
            -- rimette il modo di prima.
            -- Scattano solo i vincoli differiti delle tabelle che la nascita
            -- scrive: quelle le cui righe scritte nella transazione
            -- (pg_stat_xact_all_tables) crescono durante la nascita. I
            -- controlli che chi chiama ha in coda su altre tabelle restano in
            -- coda fino al suo COMMIT. Senza conteggi (track_counts spento)
            -- scattano tutti.
            SET CONSTRAINTS ALL DEFERRED;
            SELECT jsonb_object_agg(t.relid::text, t.n_tup_ins + t.n_tup_upd + t.n_tup_del)
              INTO v_scritte
              FROM pg_catalog.pg_stat_xact_all_tables t;
            PERFORM anagrafiche.fn_crea_soggetto_da_iscrizione(v_id);
            IF current_setting('track_counts')::boolean THEN
                SELECT string_agg(DISTINCT format('%I.%I', n.nspname, c.conname), ', ')
                  INTO v_vincoli
                  FROM pg_catalog.pg_stat_xact_all_tables t
                  JOIN pg_catalog.pg_constraint c
                    ON c.condeferrable
                   AND t.relid IN (c.conrelid, c.confrelid)
                  JOIN pg_catalog.pg_namespace n ON n.oid = c.connamespace
                 WHERE t.n_tup_ins + t.n_tup_upd + t.n_tup_del
                       > COALESCE((v_scritte ->> t.relid::text)::bigint, 0);
                IF v_vincoli IS NOT NULL THEN
                    EXECUTE 'SET CONSTRAINTS ' || v_vincoli || ' IMMEDIATE';
                END IF;
            ELSE
                SET CONSTRAINTS ALL IMMEDIATE;
            END IF;
            RAISE EXCEPTION 'prova della nascita: si annulla' USING ERRCODE = 'ZL801';
        EXCEPTION
            WHEN SQLSTATE 'ZL801' THEN
                NULL;
            WHEN raise_exception THEN
                GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
                -- Il doppione nato nel frattempo: la risposta non dice
                -- che il soggetto esiste.
                IF v_codice IS DISTINCT FROM 'E_ADMIN_CF_DUPLICATO' THEN
                    RAISE;
                END IF;
        END;
    END IF;

    -- 8. Il token: quello della domanda sostituita non vale piu'.
    DELETE FROM config.token_monouso t
     WHERE t.iscrizione_id = v_id;

    INSERT INTO config.token_monouso (token_hash, tipo, scadenza, iscrizione_id)
    VALUES (btrim(p_token_hash), 'ISCRIZIONE', v_scadenza, v_id);

    -- 9. Il passo del freno, con la finestra dell'iscrizione (Q-L8-2).
    SELECT r.ttl_days INTO v_ttl
      FROM dbops.fn_cleanup_at_regola('config', 'iscrizioni_provenienze') r
     WHERE r.motivo_salto IS NULL;

    INSERT INTO config.iscrizioni_provenienze AS pr
           (provenienza, domande, bloccato_fino_a, ultima_domanda_at)
    SELECT p_provenienza, f.tentativi, f.bloccato_fino_a, now()
      FROM script.fn_login_freno_passo(0, NULL, now(),
                                       v_par.freno_max_domande,
                                       v_par.freno_blocco_minuti) f
    ON CONFLICT (provenienza) DO UPDATE
       SET (domande, bloccato_fino_a) =
               (SELECT f.tentativi, f.bloccato_fino_a
                  FROM script.fn_login_freno_passo(
                           CASE WHEN pr.ultima_domanda_at
                                     < now() - make_interval(mins => v_par.freno_finestra_minuti)
                                THEN 0 ELSE pr.domande END,
                           CASE WHEN pr.ultima_domanda_at
                                     < now() - make_interval(mins => v_par.freno_finestra_minuti)
                                THEN NULL ELSE pr.bloccato_fino_a END,
                           now(), v_par.freno_max_domande,
                           v_par.freno_blocco_minuti) f),
           ultima_domanda_at = now();

    -- La scadenza della riga (Q-L8-15): la piu' lontana fra l'ultima
    -- domanda piu' il ttl, la fine della finestra e la fine del freno.
    -- La riga serve finche' conta per la finestra o frena: una
    -- scadenza piu' corta la toglierebbe e la provenienza ripartirebbe
    -- da zero. Vale anche per la riga appena nata, a cui il trigger
    -- alla nascita ha dato solo l'ultima domanda piu' il ttl.
    UPDATE config.iscrizioni_provenienze pr
       SET cleanup_at = CASE WHEN v_ttl IS NOT NULL
                             THEN GREATEST(pr.ultima_domanda_at + make_interval(days => v_ttl),
                                           pr.ultima_domanda_at
                                               + make_interval(mins => v_par.freno_finestra_minuti),
                                           pr.bloccato_fino_a) END
     WHERE pr.provenienza = p_provenienza;

    iscrizione_id := v_id;
    scadenza      := v_scadenza;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_registra_iscrizione(p_indirizzo text, p_email character varying, p_tipo_soggetto_dettaglio_id bigint, p_token_hash character varying, p_provenienza inet, p_utility_id integer, p_stato_iso2 character, p_codice_fiscale text, p_partita_iva text, p_cognome text, p_nome text, p_sesso character varying, p_data_nascita date, p_comune_nascita_id integer, p_ragione_sociale text, p_referente text, p_forma_giuridica_id bigint, p_provincia_rea_id integer, p_iscrizione_rea character varying, p_capitale_sociale numeric, p_socio_unico anagrafiche.socio_unico_enum, p_liquidazione anagrafiche.liquidazione_enum, p_destinatario_fe character varying, p_pec_fatturazione character varying, p_codice_sdi character varying, p_data_costituzione date, p_indirizzi jsonb)
IS 'Verbo anonimo della domanda d''iscrizione da se''. In ordine: nessun utente in sessione (E_SCRIPT_CHIAMATA_NON_VALIDA); il freno per provenienza (E_ISCRIZIONE_FRENATA); l''azienda dalla porta accesa dell''indirizzo (E_PORTA_NON_TROVATA); l''utility fra le aperte dell''azienda (nessuna: E_ISCRIZIONE_CHIUSA; una non aperta: E_ISCRIZIONE_UTILITY_NON_APERTA; piu'' d''una e nessuna scelta: E_ISCRIZIONE_UTILITY_DA_SCEGLIERE); lo stato (script.fn_stato_id_dichiarato); la natura dichiarata, che il ruolo cliente deve ammettere oggi secondo anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo, la regola del guard che la giudica quando il ruolo nasce, matrice e privato (E_RUOLO_NATURA_NON_AMMESSA, campo tipo_soggetto_dettaglio_id, nella frase il ruolo e la natura di dettaglio), giudicata anche se il soggetto c''e'' gia'', perche'' il rifiuto dipende solo da cio'' che si dichiara; la domanda, indirizzi compresi, che sostituisce quella in attesa con la stessa porta, email e identificativo; se il soggetto non c''e'', la prova della nascita (anagrafiche.fn_crea_soggetto_da_iscrizione in una sottotransazione annullata), che controlla i dati con le regole e i codici della creazione vera e fa scattare solo i vincoli differiti delle tabelle che la nascita scrive: i controlli che chi chiama ha gia'' in coda su altre tabelle aspettano il suo COMMIT; il token di tipo ISCRIZIONE con l''hash del backend e la scadenza da iscrizione_token_ore, uguale al cleanup_at della domanda; il passo del freno, con la finestra iscrizione_freno_finestra_minuti, e la scadenza della riga del freno: la piu'' lontana fra l''ultima domanda piu'' il ttl della regola CLEANUP_AT, la fine della finestra e la fine del freno, perche'' la riga non scada mentre conta. Rende la domanda e la scadenza. Non dice mai se il soggetto esiste: lo decide la conferma. Il freno conta solo le domande che restano scritte. SECURITY DEFINER, search_path fissato; riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
