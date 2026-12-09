-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file e' anonimo da cima a fondo: la domanda e
--   la conferma sono verbi senza utente in sessione.
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture apre l'utility all'iscrizione
--   (emittenti_fiscali_utilities), che non e' una strada dell'app. I verbi
--   sono SECURITY DEFINER e girano come girano per l'app.
-- pgTAP test per Zero ERP
--
-- L'iscrizione da se': due conferme dello stesso codice fiscale non fanno
--   due soggetti. La madre della conferma decide sotto un lucchetto sulla
--   chiave del soggetto (stato e identificativo), e la seconda trova il
--   soggetto della prima.
--   anagrafiche.fn_applica_conferma_iscrizione    20261206-71 (il passo 2, il lucchetto)
--   anagrafiche.fn_conferma_iscrizione            20261206-72
-- Brief: brief-db-accessi-area-clienti §5.6.5 punto 9, §5.15.15 (lotto L9),
--   P-6; Q-L9-1 (un file suo, perche' il 5 si salta senza dblink).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due domande dello stesso codice
--   fiscale da due email (la domanda non guarda se il soggetto c'e', quindi
--   nascono tutte e due), confermate una dopo l'altra; poi una terza persona,
--   col lucchetto della sua chiave tenuto da un'altra sessione.
-- ⚠️ Il lucchetto lo deve tenere un'ALTRA sessione: dalla stessa, il lock
--   advisory si riprende sempre. Lo tiene una sessione dblink, se il canale
--   c'e' (myapp.dblink_log_connection); altrimenti il 5 e il 6 non si
--   costruiscono e lo si dichiara con skip, come il 14 di
--   test-credenziale-dell-email-v1.
--
-- Elenco test (plan 6):
--   In sequenza
--    1) due domande dello stesso codice da due email: nascono tutte e due
--    2) la prima conferma: CONFERMATA, il soggetto nasce
--    3) la seconda: RICHIESTA con DA_VERIFICARE, sul soggetto della prima (la
--       decisione e' presa sotto il lucchetto, col soggetto che c'e')
--    4) un soggetto solo per quel codice
--   Insieme
--    5) col lucchetto della chiave tenuto da un'altra sessione la conferma
--       aspetta (55P03 col lock_timeout), e il token resta da usare
--    6) lasciato il lucchetto, la stessa conferma passa: CONFERMATA
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- Esegue un'istruzione fra DEFERRED e IMMEDIATE e ne restituisce il nome del
-- vincolo (il codice d'errore del dominio), lo SQLSTATE per un altro errore,
-- 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome di vincolo, nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- Esegue un'istruzione che rende una riga, fra DEFERRED e IMMEDIATE.
CREATE OR REPLACE FUNCTION pg_temp.esegui(p_sql text) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v_riga jsonb;  -- la riga resa: nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE format('SELECT to_jsonb(x) FROM (%s) x', p_sql) INTO v_riga;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN v_riga;
END $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) AS k;

CREATE OR REPLACE FUNCTION pg_temp.email(p_chi text) RETURNS text
LANGUAGE sql AS $$ SELECT p_chi || '-' || (SELECT k FROM _k) || '@pgtap.test' $$;

CREATE OR REPLACE FUNCTION pg_temp.token(p_chi text) RETURNS text
LANGUAGE sql AS $$ SELECT md5('insieme-' || p_chi || (SELECT k FROM _k)) $$;

-- L'azienda A, la sua utility aperta, la sua porta (prima la porta, poi il
-- suo indirizzo: in una sola istruzione la lettura non la vede).
CREATE TEMP TABLE _a AS
SELECT m.soggetto_ruolo_id AS azienda,
       (SELECT u.id FROM config.utilities u WHERE NOT u.richiede_pdp ORDER BY u.id LIMIT 1) AS utility
  FROM dbops.fn_pgtap_crea_emittente_operatore() m;
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id, aperta_iscrizione)
SELECT a.azienda, a.utility, true FROM _a a
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE SET aperta_iscrizione = true;
CREATE TEMP TABLE _pid AS SELECT dbops.fn_pgtap_crea_porta((SELECT azienda FROM _a)) AS id;
CREATE TEMP TABLE _porta AS
SELECT p.indirizzo FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _pid);

-- Il privato italiano: la natura e il primo indirizzo obbligatorio.
CREATE TEMP TABLE _c AS
SELECT d.id AS natura, d.stato_id AS stato,
       jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
           'tipo_indirizzo_id', (SELECT m.tipo_indirizzo_id
                                   FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
                                  WHERE m.tipo_soggetto_dettaglio_id = d.id
                                    AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
                                            d.id, m.tipo_indirizzo_id, script.fn_data_operativa())
                                  ORDER BY m.tipo_indirizzo_id LIMIT 1),
           'indirizzo_libero',  'Via pgTAP 7',
           'stato_id',          d.stato_id,
           'comune_id',         f.comune_id,
           'codice_postale_id', f.codice_postale_id,
           'locality',          f.locality,
           'postal_code',       f.postal_code))) AS indirizzi
  FROM config.tipi_soggetto_dettaglio d
 CROSS JOIN LATERAL dbops.fn_pgtap_indirizzo_libero_forma(d.stato_id::integer) f
 WHERE d.codice_interno = 'PR' AND d.stato_id = script.fn_stato_id_da_iso2('IT');

-- Le due persone: una per la sequenza, una per il lucchetto.
CREATE TEMP TABLE _p AS
SELECT x.chi, x.cognome, dbops.fn_pgtap_cf_libero(x.cognome, 'Gemello', 'M', DATE '1981-07-21') AS cf
  FROM (VALUES ('sequenza', 'Doppioni'), ('lucchetto', 'Aspettanti')) x(chi, cognome);

-- La domanda di una persona da un'email.
CREATE OR REPLACE FUNCTION pg_temp.domanda(p_persona text, p_chi text) RETURNS text
LANGUAGE sql AS $$
    SELECT format(
        'SELECT * FROM anagrafiche.fn_registra_iscrizione(p_indirizzo := %L, p_email := %L, '
        'p_tipo_soggetto_dettaglio_id := %s, p_token_hash := %L, p_provenienza := %L, '
        'p_stato_iso2 := ''IT'', p_codice_fiscale := %L, p_cognome := %L, p_nome := ''Gemello'', '
        'p_sesso := ''M'', p_data_nascita := ''1981-07-21'', p_indirizzi := %L)',
        (SELECT indirizzo FROM _porta), pg_temp.email(p_chi), (SELECT natura FROM _c), pg_temp.token(p_chi),
        '203.0.113.' || (1 + abs(hashtext(p_chi)) % 250),
        p.cf, p.cognome, (SELECT indirizzi FROM _c))
      FROM _p p WHERE p.chi = p_persona
$$;

CREATE OR REPLACE FUNCTION pg_temp.conferma(p_chi text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''203.0.113.251'')',
                  pg_temp.token(p_chi), 'pbkdf2_sha256$pgtap$insieme')
$$;

CREATE OR REPLACE FUNCTION pg_temp.domanda_del(p_chi text) RETURNS bigint
LANGUAGE sql AS $$
    SELECT t.iscrizione_id FROM config.token_monouso t WHERE t.token_hash = pg_temp.token(p_chi)
$$;

SELECT set_config('app.current_user_id', '', true);

-- ============================================================
-- In sequenza
-- ============================================================
SELECT pg_temp.esegui(pg_temp.domanda('sequenza', 'prima'));
SELECT pg_temp.esegui(pg_temp.domanda('sequenza', 'seconda'));

SELECT is(
    (SELECT string_agg(i.stato, ',' ORDER BY i.id)
       FROM anagrafiche.iscrizioni i
      WHERE i.id IN (pg_temp.domanda_del('prima'), pg_temp.domanda_del('seconda'))),
    'IN_ATTESA,IN_ATTESA',
    '1. due domande dello stesso codice da due email: nascono tutte e due');

CREATE TEMP TABLE _c1 AS SELECT pg_temp.esegui(pg_temp.conferma('prima')) AS r;
SELECT is(
    (SELECT r ->> 'esito' FROM _c1),
    'CONFERMATA',
    '2. la prima conferma: CONFERMATA, il soggetto nasce');

CREATE TEMP TABLE _c2 AS SELECT pg_temp.esegui(pg_temp.conferma('seconda')) AS r;
SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c2) || '|' || i2.stato || '|' || i2.motivo || '|'
            || (d.soggetto_id = i1.soggetto_id)
       FROM anagrafiche.iscrizioni i1, anagrafiche.iscrizioni i2
      CROSS JOIN LATERAL anagrafiche.fn_esito_conferma_iscrizione(i2.id) d
      WHERE i1.id = pg_temp.domanda_del('prima') AND i2.id = pg_temp.domanda_del('seconda')),
    'RICHIESTA|RICHIESTA|DA_VERIFICARE|true',
    '3. la seconda conferma trova il soggetto della prima: all''operatore, DA_VERIFICARE');

SELECT is(
    (SELECT count(*) FROM anagrafiche.soggetti s WHERE s.codice_fiscale = (SELECT cf FROM _p WHERE chi = 'sequenza')),
    1::bigint,
    '4. un soggetto solo per quel codice');

-- ============================================================
-- Insieme: il lucchetto tenuto da un'altra sessione
-- ============================================================
SELECT pg_temp.esegui(pg_temp.domanda('lucchetto', 'terza'));

CREATE TEMP TABLE _t5 AS SELECT NULL::text AS esito, NULL::text AS dopo, ''::text AS motivo;
DO $lucchetto$
DECLARE
    v_dsn    text := nullif(current_setting('myapp.dblink_log_connection', true), '');
    v_chiave text;  -- la chiave del lucchetto della madre: nessuna colonna
BEGIN
    SELECT (SELECT stato FROM _c)::text || ' ' || script.fn_id_fiscale_univoco_cf_piva(p.cf, NULL)
      INTO v_chiave
      FROM _p p WHERE p.chi = 'lucchetto';
    IF to_regprocedure('public.dblink_connect(text,text)') IS NULL OR v_dsn IS NULL THEN
        UPDATE _t5 SET motivo = 'nessun canale dblink su questo database per tenere il lucchetto da un''altra sessione';
        RETURN;
    END IF;
    BEGIN
        PERFORM public.dblink_connect('pgtap_lucchetto_iscrizione', v_dsn);
        PERFORM public.dblink_exec('pgtap_lucchetto_iscrizione', format(
            'SELECT pg_advisory_lock(hashtext(%L), hashtext(%L))',
            'anagrafiche.fn_applica_conferma_iscrizione', v_chiave));
    EXCEPTION WHEN OTHERS THEN
        BEGIN PERFORM public.dblink_disconnect('pgtap_lucchetto_iscrizione'); EXCEPTION WHEN OTHERS THEN NULL; END;
        UPDATE _t5 SET motivo = 'la sessione dblink per tenere il lucchetto non si apre: ' || SQLERRM;
        RETURN;
    END;
    PERFORM set_config('lock_timeout', '300ms', true);
    UPDATE _t5 SET esito = pg_temp.codice(pg_temp.conferma('terza'))
                           || '|' || (SELECT t.utilizzato::text FROM config.token_monouso t
                                       WHERE t.token_hash = pg_temp.token('terza'));
    PERFORM set_config('lock_timeout', '0', true);
    PERFORM public.dblink_exec('pgtap_lucchetto_iscrizione', 'SELECT pg_advisory_unlock_all()');
    PERFORM public.dblink_disconnect('pgtap_lucchetto_iscrizione');
    UPDATE _t5 SET dopo = pg_temp.esegui(pg_temp.conferma('terza')) ->> 'esito';
END
$lucchetto$;

SELECT CASE
    WHEN (SELECT esito FROM _t5) IS NULL
        THEN skip('5. ' || (SELECT motivo FROM _t5), 1)
    ELSE is((SELECT esito FROM _t5), '55P03|false',
            '5. col lucchetto della chiave tenuto da un''altra sessione la conferma aspetta, e il token resta da usare')
END;

SELECT CASE
    WHEN (SELECT esito FROM _t5) IS NULL
        THEN skip('6. ' || (SELECT motivo FROM _t5), 1)
    ELSE is((SELECT dopo FROM _t5), 'CONFERMATA',
            '6. lasciato il lucchetto, la stessa conferma passa')
END;

SELECT * FROM finish();
ROLLBACK;
