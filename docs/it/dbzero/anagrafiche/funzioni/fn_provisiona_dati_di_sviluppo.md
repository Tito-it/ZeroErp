{% include-markdown "it/dbzero/anagrafiche/manual/fn_provisiona_dati_di_sviluppo.md" %}
# ⚙️ Funzione `fn_provisiona_dati_di_sviluppo`

```sql
CREATE FUNCTION fn_provisiona_dati_di_sviluppo(p_password_hash jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_provisiona_dati_di_sviluppo(p_password_hash jsonb DEFAULT '{}'::jsonb)
 RETURNS TABLE(tipo text, chiave text, radice_id text, esito text, secondo_fattore boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_hash       jsonb := COALESCE(p_password_hash, '{}'::jsonb);  -- username -> hash, dal parametro: nessuna colonna
    v_ambiente   dbops.installazione.ambiente%TYPE;
    v_guc_user   text := current_setting('app.current_user_id', true);  -- la GUC com'e' scritta: nessuna colonna
    v_guc_ef     text := current_setting('app.current_emittente_id', true);  -- la GUC com'e' scritta: nessuna colonna
    v_el         jsonb;  -- un elemento degli elenchi qui sotto: nessuna colonna
    v_sog        anagrafiche.soggetti.id%TYPE;
    v_sr         anagrafiche.soggetti_ruoli.id%TYPE;
    v_ef         anagrafiche.emittenti_fiscali.id%TYPE;
    v_au         anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_idg        anagrafiche.identita_digitali.id%TYPE;
    v_azienda    anagrafiche.identita_digitali.emittente_soggetto_ruolo_id%TYPE;
    v_esito      text;   -- l'esito della riga resa (RETURNS TABLE): nessuna colonna
    v_sigla      anagrafiche.emittenti_fiscali.codice%TYPE;
    v_piva       anagrafiche.soggetti.partita_iva%TYPE;
    v_det        anagrafiche.indirizzi_soggetti.indirizzo_dettaglio_id%TYPE;
    v_smoke      anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_ef_a       anagrafiche.emittenti_fiscali.id%TYPE;
    v_emittenti  jsonb := '{}'::jsonb;   -- codice -> {ef, sr}
    v_radici     jsonb := '{}'::jsonb;   -- chiave soggetto -> soggetto_id
    v_vesti      anagrafiche.identita_digitali.id%TYPE[] := '{}';  -- le vesti dell'elenco, in questa corsa
    v_fatte      text[] := ARRAY[]::text[];  -- credenziali gia' restituite
    v_profili    jsonb := '{}'::jsonb;   -- codice profilo -> id
    v_aree       jsonb;  -- le aree del profilo, composte qui: nessuna colonna
    -- I cataloghi che i dati di prova usano: seed di 80_data.
    v_tsd_sc     config.tipi_soggetto_dettaglio.id%TYPE;
    v_tsd_pr     config.tipi_soggetto_dettaglio.id%TYPE;
    v_forma_srl  config.forme_giuridiche.id%TYPE;
    v_prov       config.province.id%TYPE;
    v_valuta     config.valute.id%TYPE;
    v_utility    config.utilities.id%TYPE;
    v_categoria  anagrafiche.categorie_clienti.id%TYPE;
    v_qualifica  config.qualifiche.id%TYPE;
    -- ⭐ L'ELENCO: il contratto del software.
    c_emittenti  CONSTANT jsonb := '[
        {"chiave": "DEV-EMITTENTE-A", "codice": "DEVA", "ragione_sociale": "Emittente di prova A", "magazzino": "DEVA-MAG"},
        {"chiave": "DEV-EMITTENTE-B", "codice": "DEVB", "ragione_sociale": "Emittente di prova B", "magazzino": "DEVB-MAG"}]';
    c_clienti    CONSTANT jsonb := '[
        {"chiave": "DEV-CLIENTE-1", "ragione_sociale": "Cliente di prova 1", "emittente": "DEVA"},
        {"chiave": "DEV-CLIENTE-2", "ragione_sociale": "Cliente di prova 2", "emittente": "DEVA"},
        {"chiave": "DEV-CLIENTE-3", "ragione_sociale": "Cliente di prova 3", "emittente": "DEVA"},
        {"chiave": "DEV-CLIENTE-B", "ragione_sociale": "Cliente di prova B", "emittente": "DEVB"}]';
    c_privati    CONSTANT jsonb := '[
        {"chiave": "DEV-PRIVATO-1", "cognome": "Privato", "nome": "Prova", "emittente": "DEVA"}]';
    -- Le persone degli operatori che sono anche clienti: lo stesso soggetto.
    c_persone_clienti CONSTANT jsonb := '[
        {"chiave": "DEV-PERSONA-MULTIVESTE", "emittente": "DEVA"}]';
    c_fornitori  CONSTANT jsonb := '[
        {"chiave": "DEV-FORNITORE-1", "ragione_sociale": "Fornitore di prova 1", "emittente": "DEVA"}]';
    c_profili    CONSTANT jsonb := '[
        {"codice": "DEV_LETTURA",   "descrizione": "Profilo di prova: lettura su tutte le aree",   "livello": "LETTURA"},
        {"codice": "DEV_OPERATIVO", "descrizione": "Profilo di prova: tutto su tutte le aree",     "livello": "TUTTO"}]';
    c_operatori  CONSTANT jsonb := '[
        {"username": "dev.smoke",      "super_admin": true,  "profilo": null,            "whitelist": false, "secondo_fattore": true,  "override": []},
        {"username": "dev.lettura",    "super_admin": false, "profilo": "DEV_LETTURA",   "whitelist": true,  "secondo_fattore": false, "override": []},
        {"username": "dev.bloccato",   "super_admin": false, "profilo": "DEV_LETTURA",   "whitelist": true,  "secondo_fattore": false,
         "override": [{"app_label": "vendite", "model_name": "contratto", "livello": "BLOCCATO", "motivo": "Utente di prova: contratti bloccati"}]},
        {"username": "dev.emittente",  "super_admin": false, "profilo": "DEV_OPERATIVO", "whitelist": true,  "secondo_fattore": false, "override": []},
        {"username": "dev.multiveste", "super_admin": false, "profilo": "DEV_LETTURA",   "whitelist": true,  "secondo_fattore": false, "override": []}]';
    c_vesti      CONSTANT jsonb := '[
        {"username": "dev.portale1",   "veste": "CLIENTE",           "radice": "DEV-PRIVATO-1",   "ruolo": "CL", "emittente": "DEVA"},
        {"username": "dev.portale2",   "veste": "CLIENTE",           "radice": "DEV-CLIENTE-2",   "ruolo": "CL", "emittente": "DEVA"},
        {"username": "dev.fornitore",  "veste": "FORNITORE_PORTALE", "radice": "DEV-FORNITORE-1", "ruolo": "FO", "emittente": null},
        {"username": "dev.multiveste", "veste": "CLIENTE",           "radice": "DEV-PERSONA-MULTIVESTE", "ruolo": "CL", "emittente": "DEVA"}]';
BEGIN
    -- =========================================================
    -- Scopo:
    --   Creare o riallineare i dati di sviluppo dell'elenco
    --   (emittenti A e B coi magazzini, societa' clienti 1, 2,
    --   3 e B, privato 1, fornitore 1, gli utenti dev.* con persone, vesti,
    --   profili, whitelist, override ed emittente attivo), e
    --   etichettarne le radici. Una riga per radice.
    --
    -- Regole:
    --   - fuori da SVILUPPO non parte (la regola pura sul
    --     valore vero dell'ambiente);
    --   - una radice si ritrova dalla sua etichetta; un omonimo
    --     senza etichetta e' E_RADICE_DI_PROVA_SENZA_ETICHETTA;
    --   - una veste esterna accesa su un soggetto di prova e non
    --     piu' nell'elenco si spegne (non si revoca);
    --   - le GUC di sessione si rimettono com'erano.
    -- =========================================================

    -- 0. LA PORTA.
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_provisiona_dati_di_sviluppo',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF jsonb_typeof(v_hash) <> 'object' THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_provisiona_dati_di_sviluppo',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tipo_password_hash', jsonb_typeof(v_hash)),
            NULL::uuid,
            'anagrafiche.fn_provisiona_dati_di_sviluppo',
            'le password non sono un oggetto username -> hash');
    END IF;

    -- I cataloghi.
    SELECT t.id INTO v_tsd_sc FROM config.tipi_soggetto_dettaglio t
     WHERE t.codice_interno = 'SC' AND t.stato_iso2 = 'IT';
    SELECT t.id INTO v_tsd_pr FROM config.tipi_soggetto_dettaglio t
     WHERE t.codice_interno = 'PR' AND t.stato_iso2 = 'IT';
    SELECT fg.id INTO v_forma_srl FROM config.forme_giuridiche fg
     WHERE fg.codice = 'SRL' AND fg.attivo;
    SELECT min(p.id) INTO v_prov FROM config.province p;
    SELECT v.id INTO v_valuta FROM config.valute v WHERE v.codice = 'EUR';
    SELECT u.id INTO v_utility FROM config.utilities u WHERE u.codice_interno = 'BASE';
    SELECT min(cc.id) INTO v_categoria FROM anagrafiche.categorie_clienti cc;
    SELECT q.id INTO v_qualifica FROM config.qualifiche q WHERE q.codice_interno = 'DIPENDENTE';

    -- Un indirizzo di prova: il primo stradario, civico 1
    -- (fn_create_indirizzo e' idempotente).
    v_det := anagrafiche.fn_create_indirizzo(
                 p_stradario_id := (SELECT min(s.id) FROM config.stradario s
                                     WHERE s.obsoleto_dal IS NULL),   -- una via viva
                 p_civico       := 1);

    -- Le GUC vuote: i BA li lega il BB all'emittente chiesto.
    PERFORM set_config('app.current_user_id', '', true);
    PERFORM set_config('app.current_emittente_id', '', true);

    -- 1. I PROFILI (configurazione, non radici): su tutte le
    --    aree presenti adesso.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_profili) AS e LOOP
        SELECT jsonb_agg(jsonb_build_object('area_id', af.id, 'livello', v_el ->> 'livello') ORDER BY af.id)
          INTO v_aree
          FROM config.aree_funzionali af;
        v_profili := v_profili || jsonb_build_object(
            v_el ->> 'codice',
            config.fn_applica_scrivi_profilo_accesso('AD_HOC', v_el ->> 'codice', v_el ->> 'descrizione',
                                             COALESCE(v_aree, '[]'::jsonb)));
    END LOOP;

    -- 2. GLI EMITTENTI.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_emittenti) AS e LOOP
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = v_el ->> 'chiave';

        IF v_sog IS NULL THEN
            -- La sigla in una variabile: un «->> 'codice'» dentro la
            -- chiamata che solleva e' il marcatore del rubinetto del
            -- primo motivo (script/test-rubinetto-primo-motivo-v1).
            v_sigla := v_el ->> 'codice';
            IF EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali ef
                        WHERE ef.codice = v_sigla) THEN
                PERFORM script.fn_log_and_raise_error(
                    'anagrafiche', 'anagrafiche.fn_provisiona_dati_di_sviluppo',
                    'E_RADICE_DI_PROVA_SENZA_ETICHETTA',
                    jsonb_build_object('tipo', 'emittente', 'chiave', v_sigla),
                    NULL::uuid,
                    'l''emittente', v_sigla);
            END IF;

            v_piva := dbops.fn_pgtap_piva_libera();
            v_sog := anagrafiche.fn_crea_soggetto_pg(
                         p_ragione_sociale            := v_el ->> 'ragione_sociale',
                         p_tipo_soggetto_dettaglio_id := v_tsd_sc,
                         p_email                      := lower(v_el ->> 'codice') || '@sviluppo.invalid',
                         p_codice_fiscale             := v_piva,
                         p_partita_iva                := v_piva,
                         p_stato_iso2                 := 'IT',
                         p_forma_giuridica_id         := v_forma_srl,
                         p_id_prov_iscri_rea          := v_prov,
                         p_iscrizione_rea             := 'REA-' || v_piva,
                         p_capitale_sociale           := 10000.00,
                         p_socio_unico                := 'SM',
                         p_liquidazione               := 'LN');
            PERFORM anagrafiche.fn_crea_indirizzo_soggetto(v_sog, jsonb_build_object('tipo_indirizzo_codice_interno', ti.codice_interno, 'indirizzo_dettaglio_id', v_det))
               FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
               JOIN config.tipi_indirizzi ti ON ti.id = m.tipo_indirizzo_id
              WHERE m.tipo_soggetto_dettaglio_id = v_tsd_sc AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
               v_tsd_sc, m.tipo_indirizzo_id, script.fn_data_operativa());
            INSERT INTO dbops.soggetti_di_prova (soggetto_id, chiave) VALUES (v_sog, v_el ->> 'chiave');

            -- Il ruolo EF non ha indirizzi obbligatori: lo crea il BB.
            SELECT e.emittente_fiscale_id, e.soggetto_ruolo_id INTO v_ef, v_sr
              FROM anagrafiche.fn_crea_emittente_fiscale(v_sog, v_el ->> 'codice',
                                                          jsonb_build_object('valuta_id', v_valuta)) e;
            v_esito := 'creata';
        ELSE
            SELECT ef.id, ef.soggetto_ruolo_id INTO v_ef, v_sr
              FROM anagrafiche.emittenti_fiscali ef
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
             WHERE sr.soggetto_id = v_sog;
            v_esito := 'riallineata';
        END IF;

        -- L'azienda gestisce l'utility dei suoi clienti di sviluppo
        -- (brief-db-utility-gestite-dall-emittente D-U-2, 20261127-36):
        -- senza la riga il billing account non nasce.
        INSERT INTO anagrafiche.emittenti_fiscali_utilities
               (emittente_soggetto_ruolo_id, utility_id)
        VALUES (v_sr, v_utility)
        ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO NOTHING;

        v_emittenti := v_emittenti || jsonb_build_object(v_el ->> 'codice',
                           jsonb_build_object('ef', v_ef, 'sr', v_sr));
        tipo := 'SOGGETTO'; chiave := v_el ->> 'chiave'; radice_id := v_sog::text;
        esito := v_esito; secondo_fattore := NULL;
        RETURN NEXT;
    END LOOP;
    v_ef_a := (v_emittenti -> 'DEVA' ->> 'ef')::bigint;

    -- 3. I CLIENTI, col BA legato al loro emittente.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_clienti) AS e LOOP
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = v_el ->> 'chiave';

        IF v_sog IS NULL THEN
            v_piva := dbops.fn_pgtap_piva_libera();
            v_sog := anagrafiche.fn_crea_soggetto_pg(
                         p_ragione_sociale            := v_el ->> 'ragione_sociale',
                         p_tipo_soggetto_dettaglio_id := v_tsd_sc,
                         p_email                      := lower(v_el ->> 'chiave') || '@sviluppo.invalid',
                         p_codice_fiscale             := v_piva,
                         p_partita_iva                := v_piva,
                         p_stato_iso2                 := 'IT',
                         p_forma_giuridica_id         := v_forma_srl,
                         p_id_prov_iscri_rea          := v_prov,
                         p_iscrizione_rea             := 'REA-' || v_piva,
                         p_capitale_sociale           := 10000.00,
                         p_socio_unico                := 'SM',
                         p_liquidazione               := 'LN');
            PERFORM anagrafiche.fn_crea_indirizzo_soggetto(v_sog, jsonb_build_object('tipo_indirizzo_codice_interno', ti.codice_interno, 'indirizzo_dettaglio_id', v_det))
               FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
               JOIN config.tipi_indirizzi ti ON ti.id = m.tipo_indirizzo_id
              WHERE m.tipo_soggetto_dettaglio_id = v_tsd_sc AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
               v_tsd_sc, m.tipo_indirizzo_id, script.fn_data_operativa());
            INSERT INTO dbops.soggetti_di_prova (soggetto_id, chiave) VALUES (v_sog, v_el ->> 'chiave');

            PERFORM anagrafiche.fn_crea_cliente(
                p_soggetto_id                 := v_sog,
                p_utility_id                  := v_utility,
                p_billing_account             := jsonb_build_object('categoria_cliente_id', v_categoria,
                                                                    'valuta_id', v_valuta),
                p_indirizzi                   := jsonb_build_array(jsonb_build_object(
                                                     'indirizzo_dettaglio_id', v_det,
                                                     'tipo_indirizzo_codice_interno', 'FATT')),
                p_emittente_soggetto_ruolo_id := (v_emittenti -> (v_el ->> 'emittente') ->> 'sr')::bigint);
            v_esito := 'creata';
        ELSE
            v_esito := 'riallineata';
        END IF;

        v_radici := v_radici || jsonb_build_object(v_el ->> 'chiave', v_sog);
        tipo := 'SOGGETTO'; chiave := v_el ->> 'chiave'; radice_id := v_sog::text;
        esito := v_esito; secondo_fattore := NULL;
        RETURN NEXT;
    END LOOP;

    -- 3-bis. I CLIENTI PRIVATI: persone fisiche senza partita IVA.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_privati) AS e LOOP
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = v_el ->> 'chiave';

        IF v_sog IS NULL THEN
            v_sog := anagrafiche.fn_crea_soggetto_pf(
                         p_cognome                    := v_el ->> 'cognome',
                         p_nome                       := v_el ->> 'nome',
                         p_codice_fiscale             := dbops.fn_pgtap_cf_libero(
                                                             v_el ->> 'cognome', v_el ->> 'nome', 'M'),
                         p_email                      := lower(v_el ->> 'chiave') || '@sviluppo.invalid',
                         p_sesso                      := 'M',
                         p_stato_iso2                 := 'IT',
                         p_tipo_soggetto_dettaglio_id := v_tsd_pr);
            PERFORM anagrafiche.fn_crea_indirizzo_soggetto(v_sog, jsonb_build_object('tipo_indirizzo_codice_interno', ti.codice_interno, 'indirizzo_dettaglio_id', v_det))
               FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
               JOIN config.tipi_indirizzi ti ON ti.id = m.tipo_indirizzo_id
              WHERE m.tipo_soggetto_dettaglio_id = v_tsd_pr AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
               v_tsd_pr, m.tipo_indirizzo_id, script.fn_data_operativa());
            INSERT INTO dbops.soggetti_di_prova (soggetto_id, chiave) VALUES (v_sog, v_el ->> 'chiave');

            PERFORM anagrafiche.fn_crea_cliente(
                p_soggetto_id                 := v_sog,
                p_utility_id                  := v_utility,
                p_billing_account             := jsonb_build_object('categoria_cliente_id', v_categoria,
                                                                    'valuta_id', v_valuta),
                p_indirizzi                   := jsonb_build_array(jsonb_build_object(
                                                     'indirizzo_dettaglio_id', v_det,
                                                     'tipo_indirizzo_codice_interno', 'FATT')),
                p_emittente_soggetto_ruolo_id := (v_emittenti -> (v_el ->> 'emittente') ->> 'sr')::bigint);
            v_esito := 'creata';
        ELSE
            v_esito := 'riallineata';
        END IF;

        v_radici := v_radici || jsonb_build_object(v_el ->> 'chiave', v_sog);
        tipo := 'SOGGETTO'; chiave := v_el ->> 'chiave'; radice_id := v_sog::text;
        esito := v_esito; secondo_fattore := NULL;
        RETURN NEXT;
    END LOOP;

    -- 4. IL SOGGETTO DEL FORNITORE. La riga di fornitore e' di un'azienda
    --    e vuole un operatore: nasce al passo 6-bis.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_fornitori) AS e LOOP
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = v_el ->> 'chiave';

        IF v_sog IS NULL THEN
            v_piva := dbops.fn_pgtap_piva_libera();
            v_sog := anagrafiche.fn_crea_soggetto_pg(
                         p_ragione_sociale            := v_el ->> 'ragione_sociale',
                         p_tipo_soggetto_dettaglio_id := v_tsd_sc,
                         p_email                      := lower(v_el ->> 'chiave') || '@sviluppo.invalid',
                         p_codice_fiscale             := v_piva,
                         p_partita_iva                := v_piva,
                         p_stato_iso2                 := 'IT',
                         p_forma_giuridica_id         := v_forma_srl,
                         p_id_prov_iscri_rea          := v_prov,
                         p_iscrizione_rea             := 'REA-' || v_piva,
                         p_capitale_sociale           := 10000.00,
                         p_socio_unico                := 'SM',
                         p_liquidazione               := 'LN');
            PERFORM anagrafiche.fn_crea_indirizzo_soggetto(v_sog, jsonb_build_object('tipo_indirizzo_codice_interno', ti.codice_interno, 'indirizzo_dettaglio_id', v_det))
               FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
               JOIN config.tipi_indirizzi ti ON ti.id = m.tipo_indirizzo_id
              WHERE m.tipo_soggetto_dettaglio_id = v_tsd_sc AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
               v_tsd_sc, m.tipo_indirizzo_id, script.fn_data_operativa());
            INSERT INTO dbops.soggetti_di_prova (soggetto_id, chiave) VALUES (v_sog, v_el ->> 'chiave');
            v_esito := 'creata';
        ELSE
            v_esito := 'riallineata';
        END IF;

        v_radici := v_radici || jsonb_build_object(v_el ->> 'chiave', v_sog);
        tipo := 'SOGGETTO'; chiave := v_el ->> 'chiave'; radice_id := v_sog::text;
        esito := v_esito; secondo_fattore := NULL;
        RETURN NEXT;
    END LOOP;

    -- 5. GLI OPERATORI, con la loro persona.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_operatori) AS e LOOP
        SELECT cp.auth_user_id INTO v_au FROM dbops.credenziali_di_prova cp
         WHERE cp.chiave = v_el ->> 'username';

        IF v_au IS NULL THEN
            IF EXISTS (SELECT 1 FROM django.auth_user u WHERE u.username = v_el ->> 'username') THEN
                PERFORM script.fn_log_and_raise_error(
                    'anagrafiche', 'anagrafiche.fn_provisiona_dati_di_sviluppo',
                    'E_RADICE_DI_PROVA_SENZA_ETICHETTA',
                    jsonb_build_object('tipo', 'utente', 'chiave', v_el ->> 'username'),
                    NULL::uuid,
                    'l''utente', v_el ->> 'username');
            END IF;

            SELECT m.auth_user_id INTO v_au
              FROM anagrafiche.fn_applica_crea_operatore(
                       p_cognome                      := initcap(substr(v_el ->> 'username', 5)),
                       p_nome                         := 'Dev',
                       -- Coerente col cognome, il nome e il sesso qui accanto
                       --   (lotto L1 dell'iscrizione).
                       p_codice_fiscale               := dbops.fn_pgtap_cf_libero(
                                                             initcap(substr(v_el ->> 'username', 5)), 'Dev', 'M'),
                       p_sesso                        := 'M',
                       p_username                     := v_el ->> 'username',
                       p_email                        := (v_el ->> 'username') || '@sviluppo.invalid',
                       p_password_hash                := COALESCE(v_hash ->> (v_el ->> 'username'),
                                                                  script.fn_password_inutilizzabile()),
                       p_qualifica_id                 := v_qualifica,
                       p_is_super_admin               := (v_el ->> 'super_admin')::boolean,
                       p_indirizzo_resid_dettaglio_id := v_det) m;
            INSERT INTO dbops.credenziali_di_prova (auth_user_id, chiave) VALUES (v_au, v_el ->> 'username');

            -- La persona dietro la credenziale: radice anche lei.
            INSERT INTO dbops.soggetti_di_prova (soggetto_id, chiave)
            SELECT sr.soggetto_id, 'DEV-PERSONA-' || upper(substr(v_el ->> 'username', 5))
              FROM anagrafiche.identita_digitali idg
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = idg.soggetto_ruolo_id
             WHERE idg.auth_user_id = v_au
               AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo;
            v_esito := 'creata';
        ELSE
            IF v_hash ->> (v_el ->> 'username') IS NOT NULL THEN
                UPDATE django.auth_user u
                   SET password = v_hash ->> (v_el ->> 'username')
                 WHERE u.id = v_au;
            END IF;
            v_esito := 'riallineata';
        END IF;

        -- Il riallineamento (anche alla nascita): persona, rapporto e
        -- veste validi oggi, veste accesa, SUPER_ADMIN, profilo,
        -- whitelist, override, emittente attivo.
        SELECT idg.id INTO v_idg
          FROM anagrafiche.identita_digitali idg
         WHERE idg.auth_user_id = v_au
           AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo;

        -- ⭐ Al rilancio rimette anche cio' che il tempo o una prova hanno
        --   tolto (S66): il soggetto spento, il rapporto spento o con una
        --   fine, la veste con una fine, un inizio nel futuro o revocata.
        --   Senza, un utente di prova scaduto restava senza accesso. Prima
        --   il soggetto, poi il rapporto, poi la veste: l'ordine dei padri.
        --   Il segno della revoca lo toglie il proprietario (questa e'
        --   una DEFINER): e' il gesto del rilancio, non un invito.
        UPDATE anagrafiche.soggetti s
           SET attivo = true
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.soggetti_ruoli    sr ON sr.id = idg.soggetto_ruolo_id
         WHERE idg.id = v_idg
           AND s.id = sr.soggetto_id
           AND NOT s.attivo;
        UPDATE anagrafiche.risorse_umane ru
           SET attivo     = true,
               valido_dal = LEAST(ru.valido_dal, (SELECT script.fn_data_operativa())),
               valido_al  = NULL
          FROM anagrafiche.identita_digitali idg
         WHERE idg.id = v_idg
           AND ru.soggetto_ruolo_id = idg.soggetto_ruolo_id
           AND (NOT ru.attivo
                OR ru.valido_al IS NOT NULL
                OR ru.valido_dal > (SELECT script.fn_data_operativa()));
        UPDATE anagrafiche.identita_digitali idg
           SET valido_dal          = LEAST(idg.valido_dal, (SELECT script.fn_data_operativa())),
               valido_al           = NULL,
               revocata_at         = NULL,
               revocata_da_user_id = NULL
         WHERE idg.id = v_idg
           AND (idg.valido_al IS NOT NULL
                OR idg.valido_dal > (SELECT script.fn_data_operativa())
                OR idg.revocata_at IS NOT NULL);

        PERFORM anagrafiche.fn_accendi_veste(v_idg, v_au, ARRAY['OPERATORE']::config.ruolo_applicativo[]);

        -- Il SUPER_ADMIN di chi lo ha nell'elenco, e il binding riacceso se
        -- una prova lo aveva spento (la primitiva del legame trova quello
        -- che c'e' e non lo riaccende).
        IF (v_el ->> 'super_admin')::boolean THEN
            PERFORM config.fn_applica_lega_profilo_identita(config.fn_profilo_super_admin_id(), v_idg);
        END IF;
        IF v_el ->> 'profilo' IS NOT NULL THEN
            PERFORM config.fn_applica_lega_profilo_identita((v_profili ->> (v_el ->> 'profilo'))::integer, v_idg);
        END IF;
        UPDATE config.profili_accesso_bindings pab
           SET attivo = true
         WHERE pab.identita_digitale_id = v_idg
           AND NOT pab.attivo
           AND pab.profilo_accesso_id IN (
                   CASE WHEN (v_el ->> 'super_admin')::boolean
                        THEN config.fn_profilo_super_admin_id() END,
                   (v_profili ->> (v_el ->> 'profilo'))::integer);
        IF (v_el ->> 'whitelist')::boolean THEN
            -- L'azienda dell'utente di sviluppo dalla primitiva: qui non c'e' un
            -- utente in sessione, e il verbo chiederebbe il SUPER_ADMIN.
            PERFORM script.fn_applica_user_emittenti_scope(v_au, ARRAY[v_ef_a]);
        END IF;
        -- Gli override dalla primitiva: il verbo chiede un SUPER_ADMIN in sessione.
        PERFORM config.fn_applica_imposta_override(
            'config.user_override_oggetti'::regclass, v_au, v_el -> 'override');
        PERFORM config.fn_imposta_emittente_attivo(v_au, v_ef_a);

        IF v_el ->> 'username' = 'dev.smoke' THEN
            v_smoke := v_au;
        END IF;

        -- La persona, una riga anche lei (creata o riallineata
        -- insieme alla sua credenziale).
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = 'DEV-PERSONA-' || upper(substr(v_el ->> 'username', 5));
        tipo := 'SOGGETTO'; chiave := 'DEV-PERSONA-' || upper(substr(v_el ->> 'username', 5));
        radice_id := v_sog::text; esito := v_esito; secondo_fattore := NULL;
        RETURN NEXT;

        v_fatte := v_fatte || (v_el ->> 'username');
        tipo := 'CREDENZIALE'; chiave := v_el ->> 'username'; radice_id := v_au::text;
        esito := v_esito; secondo_fattore := (v_el ->> 'secondo_fattore')::boolean;
        RETURN NEXT;
    END LOOP;

    -- 5-bis. LE PERSONE DEGLI OPERATORI CHE SONO ANCHE CLIENTI: lo stesso
    --    soggetto, perche' una credenziale e' di una persona fisica sola.
    --    La riga della radice l'ha gia' resa il passo 5.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_persone_clienti) AS e LOOP
        SELECT sp.soggetto_id INTO v_sog FROM dbops.soggetti_di_prova sp
         WHERE sp.chiave = v_el ->> 'chiave';
        v_azienda := (v_emittenti -> (v_el ->> 'emittente') ->> 'sr')::bigint;

        IF NOT EXISTS (
               SELECT 1
                 FROM anagrafiche.soggetti_ruoli sr
                 JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id AND tr.codice_interno = 'CL'
                 JOIN anagrafiche.billing_account ba ON ba.soggetto_ruolo_id = sr.id
                 JOIN anagrafiche.emittenti_fiscali_billing_account efba ON efba.billing_account_id = ba.id
                WHERE sr.soggetto_id = v_sog
                  AND efba.emittente_soggetto_ruolo_id = v_azienda) THEN
            PERFORM anagrafiche.fn_crea_cliente(
                p_soggetto_id                 := v_sog,
                p_utility_id                  := v_utility,
                p_billing_account             := jsonb_build_object('categoria_cliente_id', v_categoria,
                                                                    'valuta_id', v_valuta),
                p_indirizzi                   := jsonb_build_array(jsonb_build_object(
                                                     'indirizzo_dettaglio_id', v_det,
                                                     'tipo_indirizzo_codice_interno', 'FATT')),
                p_emittente_soggetto_ruolo_id := v_azienda);
        END IF;

        v_radici := v_radici || jsonb_build_object(v_el ->> 'chiave', v_sog);
    END LOOP;

    -- 6. I MAGAZZINI PREDEFINITI degli emittenti, per conto di
    --    dev.smoke dentro l'emittente: il guard di scope della
    --    tabella vuole un operatore (dentro una DEFINER senza
    --    operatore ferma una riga che ha un padrone).
    PERFORM set_config('app.current_user_id', v_smoke::text, true);
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_emittenti) AS e LOOP
        -- Il codice e' unico dentro l'azienda: si cerca nella sua.
        IF NOT EXISTS (SELECT 1 FROM magazzino.magazzini mg
                        WHERE mg.codice = v_el ->> 'magazzino'
                          AND mg.emittente_fiscale_id = (v_emittenti -> (v_el ->> 'codice') ->> 'ef')::bigint) THEN
            PERFORM set_config('app.current_emittente_id',
                               v_emittenti -> (v_el ->> 'codice') ->> 'ef', true);
            PERFORM magazzino.fn_crea_magazzino(
                v_el ->> 'magazzino',
                'Magazzino di prova ' || (v_el ->> 'codice'),
                v_det,
                '{"predefinito": true}'::jsonb,
                (v_emittenti -> (v_el ->> 'codice') ->> 'ef')::bigint);
        END IF;
    END LOOP;

    -- 6-bis. IL FORNITORE, per conto di dev.smoke dentro l'azienda
    --    dell'elenco: il fornitore e' di un'azienda, quella di chi lo
    --    crea. Anche al rilancio, se per quell'azienda manca.
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_fornitori) AS e LOOP
        v_sog := (v_radici ->> (v_el ->> 'chiave'))::uuid;
        IF NOT EXISTS (
               SELECT 1
                 FROM anagrafiche.fornitori f
                 JOIN anagrafiche.soggetti_ruoli sr ON sr.id = f.soggetto_ruolo_id
                WHERE sr.soggetto_id = v_sog
                  AND f.emittente_soggetto_ruolo_id
                      = (v_emittenti -> (v_el ->> 'emittente') ->> 'sr')::bigint) THEN
            PERFORM set_config('app.current_emittente_id',
                               v_emittenti -> (v_el ->> 'emittente') ->> 'ef', true);
            PERFORM anagrafiche.fn_crea_fornitore(
                v_sog, '{}'::jsonb, NULL::jsonb,
                jsonb_build_array(jsonb_build_object('indirizzo_dettaglio_id', v_det,
                                                     'tipo_indirizzo_codice_interno', 'FATT')));
        END IF;
    END LOOP;
    PERFORM set_config('app.current_user_id', '', true);
    PERFORM set_config('app.current_emittente_id', '', true);

    -- 7. LE VESTI DEI PORTALI (e le loro credenziali).
    FOR v_el IN SELECT e FROM jsonb_array_elements(c_vesti) AS e LOOP
        SELECT cp.auth_user_id INTO v_au FROM dbops.credenziali_di_prova cp
         WHERE cp.chiave = v_el ->> 'username';

        IF v_au IS NULL THEN
            IF EXISTS (SELECT 1 FROM django.auth_user u WHERE u.username = v_el ->> 'username') THEN
                PERFORM script.fn_log_and_raise_error(
                    'anagrafiche', 'anagrafiche.fn_provisiona_dati_di_sviluppo',
                    'E_RADICE_DI_PROVA_SENZA_ETICHETTA',
                    jsonb_build_object('tipo', 'utente', 'chiave', v_el ->> 'username'),
                    NULL::uuid,
                    'l''utente', v_el ->> 'username');
            END IF;
            v_au := anagrafiche.fn_crea_auth_user(
                        p_username      := v_el ->> 'username',
                        p_email         := (v_el ->> 'username') || '@sviluppo.invalid',
                        p_password_hash := COALESCE(v_hash ->> (v_el ->> 'username'),
                                                    script.fn_password_inutilizzabile()),
                        p_first_name    := 'Dev',
                        p_last_name     := initcap(substr(v_el ->> 'username', 5)));
            INSERT INTO dbops.credenziali_di_prova (auth_user_id, chiave) VALUES (v_au, v_el ->> 'username');
            v_esito := 'creata';
        ELSE
            IF v_hash ->> (v_el ->> 'username') IS NOT NULL
               AND NOT (v_el ->> 'username') = ANY (v_fatte) THEN
                UPDATE django.auth_user u
                   SET password = v_hash ->> (v_el ->> 'username')
                 WHERE u.id = v_au;
            END IF;
            v_esito := 'riallineata';
        END IF;

        SELECT sr.id INTO v_sr
          FROM anagrafiche.soggetti_ruoli sr
          JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
         WHERE sr.soggetto_id = (v_radici ->> (v_el ->> 'radice'))::uuid
           AND tr.codice_interno = v_el ->> 'ruolo';

        -- La veste del cliente e' sull'azienda del suo conto (D-VC-8);
        --   la veste del fornitore non ha un'azienda.
        v_azienda := (v_emittenti -> (v_el ->> 'emittente') ->> 'sr')::bigint;

        SELECT idg.id INTO v_idg
          FROM anagrafiche.identita_digitali idg
         WHERE idg.auth_user_id = v_au
           AND idg.soggetto_ruolo_id = v_sr
           AND idg.ruolo_applicativo = (v_el ->> 'veste')::config.ruolo_applicativo
           AND idg.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM v_azienda;
        IF v_idg IS NULL THEN
            v_idg := anagrafiche.fn_crea_veste(v_au, v_sr,
                                               (v_el ->> 'veste')::config.ruolo_applicativo, v_azienda, true);
        ELSE
            PERFORM anagrafiche.fn_accendi_veste(v_idg, v_au,
                                                 ARRAY[(v_el ->> 'veste')]::config.ruolo_applicativo[]);
        END IF;

        v_vesti := v_vesti || v_idg;

        -- Una credenziale con piu' vesti (dev.multiveste) si dice una volta.
        IF NOT (v_el ->> 'username') = ANY (v_fatte) THEN
            v_fatte := v_fatte || (v_el ->> 'username');
            tipo := 'CREDENZIALE'; chiave := v_el ->> 'username'; radice_id := v_au::text;
            esito := v_esito; secondo_fattore := false;
            RETURN NEXT;
        END IF;
    END LOOP;

    -- 8. LE VESTI CHE L'ELENCO NON HA: si spengono, se stanno su un
    --    soggetto di prova. Senza, una credenziale spostata su un privato
    --    terrebbe l'obbligo del secondo fattore della societa' di prima.
    --    ⛔ Non si revocano: la revoca e' una decisione, e tiene.
    UPDATE anagrafiche.identita_digitali idg
       SET attivo = false
     WHERE idg.attivo
       AND idg.ruolo_applicativo IN ('CLIENTE', 'FORNITORE_PORTALE')
       AND NOT idg.id = ANY (v_vesti)
       AND idg.auth_user_id IN (
               SELECT cp.auth_user_id
                 FROM dbops.credenziali_di_prova cp
                 JOIN jsonb_array_elements(c_vesti) AS e ON e ->> 'username' = cp.chiave)
       AND EXISTS (
               SELECT 1
                 FROM anagrafiche.soggetti_ruoli sr
                 JOIN dbops.soggetti_di_prova sp ON sp.soggetto_id = sr.soggetto_id
                WHERE sr.id = idg.soggetto_ruolo_id);

    -- Le GUC com'erano.
    PERFORM set_config('app.current_user_id', COALESCE(v_guc_user, ''), true);
    PERFORM set_config('app.current_emittente_id', COALESCE(v_guc_ef, ''), true);
    RETURN;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_provisiona_dati_di_sviluppo(p_password_hash jsonb)
IS 'Verbo dei dati di sviluppo: crea o riallinea gli utenti e i soggetti di prova (le aziende DEVA e DEVB coi magazzini predefiniti; le societa'' clienti 1, 2 e 3 su A, B su B, e il privato 1 su A, con il billing account legato alla loro azienda; il fornitore 1 dell''azienda A; gli operatori dev.smoke SUPER_ADMIN, dev.lettura e dev.bloccato col profilo DEV_LETTURA, dev.bloccato con vendite.contratto BLOCCATO, dev.emittente con DEV_OPERATIVO, dev.multiveste; le vesti CLIENTE sull''azienda A di dev.portale1, sul privato 1, di dev.portale2, sulla societa'' 2, e di dev.multiveste, sulla sua stessa persona, e la veste FORNITORE_PORTALE di dev.fornitore) e ne etichetta le radici in dbops.credenziali_di_prova e dbops.soggetti_di_prova (anche le persone degli operatori, DEV-PERSONA-<NOME>). Per prima cosa l''ambiente: fuori da SVILUPPO E_DATI_DI_SVILUPPO_IN_PRODUZIONE (dbops.fn_dati_di_sviluppo_ammessi_su_valori), non dichiarato E_CONFIG_MANCANTE. Idempotente per chiave: una radice etichettata si riallinea (vesti accese, ritrovate per credenziale, ruolo, tipo e azienda; persona, rapporto e veste degli operatori resi validi oggi; profili riscritti su tutte le aree, whitelist su A, override, azienda attiva A, password se data); le vesti esterne di queste credenziali su un soggetto di prova che l''elenco non ha si spengono, senza revocarle; un omonimo senza etichetta (username, sigla di un''azienda) e'' E_RADICE_DI_PROVA_SENZA_ETICHETTA. p_password_hash: username -> hash Django; assente alla nascita = password inutilizzabile, assente dopo = invariata. Scrive dai building block e dalle madri (le vesti con anagrafiche.fn_crea_veste, gli indirizzi dei soggetti con anagrafiche.fn_crea_indirizzo_soggetto); sue sono le etichette, la password di una credenziale riallineata e il riallineamento di vesti, persone e rapporti. SECURITY DEFINER: e'' l''unico scrittore delle etichette. Le GUC app.current_user_id e app.current_emittente_id le governa lui (vuote per i billing account, dev.smoke per i magazzini e il fornitore) e le rimette com''erano. La colonna secondo_fattore dice a chi il backend lo configura dopo (dev.smoke), non chi ne ha l''obbligo: quello lo dice script.fn_totp_obbligatorio, e dev.portale2 e dev.fornitore, che entrano per una societa'', se lo configurano al primo ingresso. Ritorna una riga per radice (tipo, chiave, radice_id, esito creata o riallineata, secondo_fattore).';
```

</div>

---
{% include-markdown "signature-core.md" %}
