-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la madre della credenziale e i suoi due guard — l'invito con l'email,
--   l'altra persona sul codice fiscale, username e password di default, il
--   lucchetto sull'email, la postura.
--   Brief: brief-db-accessi-area-clienti §5.15.12 (lotto L7), Q-CR-1 … Q-CR-7.
--   ChangeSet: 20261206-37 (password inutilizzabile), -38 (username di
--   default), -39/-40 (l'altra persona), -41 (il consenso), -42 (la madre),
--   -43 (l'operatore), -44 (l'invito con l'email), 90_end/-47 (la postura).
--
-- ⭐ Casi COSTRUITI. Il contesto e' un SUPER_ADMIN: l'invito di una veste
--   FORNITORE_PORTALE chiede il livello TUTTO sul fornitore, e la creazione
--   dell'operatore il SUPER_ADMIN. La veste del fornitore non vuole
--   un'azienda ne' una porta: e' la piu' corta per arrivare alla madre.
--
-- ⚠️ La finestra differita: la creazione dell'operatore scrive il soggetto
--   e solo dopo i suoi indirizzi (guard DEFERRABLE): la chiamata che deve
--   riuscire sta fra SET CONSTRAINTS ALL DEFERRED e IMMEDIATE, come nel
--   test del riuso (test-crea-operatore-riusa-credenziale-v1).
--
-- Elenco test (plan 17):
--   L'invito con un'email nuova
--    1) la credenziale nasce: riusata = false, la veste e' sua
--    2) lo username e' l'email minuscola e senza spazi
--    3) la password e' inutilizzabile ('!' in testa)
--    4) la veste nasce spenta
--   Il riuso nell'invito
--    5) la stessa email su una societa', senza consenso: E_CREDENZIALE_DA_CONFERMARE
--    6) ...col consenso: la stessa credenziale, riusata = true
--    7) la stessa email su un'altra persona fisica, col consenso:
--       E_CREDENZIALE_ALTRA_PERSONA
--   La ditta individuale e la persona (S-T5-a)
--    8) l'operatore col codice fiscale della ditta individuale su cui la
--       credenziale ha una veste: la stessa persona, la credenziale si riusa
--   La persona senza codice fiscale (Q-CR-6)
--    9) la credenziale ha una veste su uno straniero senza codice; l'invito
--       su un altro straniero senza codice, col consenso: E_CREDENZIALE_ALTRA_PERSONA
--   10) ...sullo stesso soggetto (un altro ruolo), senza consenso: non e'
--       un'altra persona, serve il consenso (E_CREDENZIALE_DA_CONFERMARE)
--   Lo username di default (Q-CR-7)
--   11) email di 160 caratteri: lo username entra nei 150
--   12) ...e finisce con il suffisso calcolato ('-' e otto caratteri)
--   13) email gia' usata come username da un'altra credenziale: un nome
--       derivato, diverso da quello
--   Il lucchetto sull'email
--   14) con il lucchetto dell'email tenuto da un'altra sessione, l'invito
--       aspetta (55P03 col lock_timeout): la madre serializza sull'email
--   La postura
--   15) la madre non e' eseguibile dall'app ne' da PUBLIC
--   16) l'invito con l'email e' eseguibile dall'app
--   17) ...e non da PUBLIC
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('credenziale email', true) o)); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

-- ============================================================
-- Fixture
-- ============================================================

-- Il codice dell'errore di dominio, o lo SQLSTATE degli altri.
CREATE OR REPLACE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_c text; v_s text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_c = CONSTRAINT_NAME, v_s = RETURNED_SQLSTATE;
    RETURN CASE WHEN v_s = 'P0001' THEN v_c ELSE v_s END;
END $$;

-- Un'email nuova, con le maiuscole.
CREATE OR REPLACE FUNCTION pg_temp.email(p_tag text) RETURNS text
LANGUAGE sql AS $$
    SELECT 'Credenziale.' || p_tag || '.' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 8)
           || '@Example.com'
$$;

-- L'invito di una veste FORNITORE_PORTALE sul ruolo fornitore del soggetto.
CREATE OR REPLACE FUNCTION pg_temp.invita(p_email text, p_soggetto uuid, p_riusa integer DEFAULT NULL)
RETURNS TABLE (identita_id bigint, auth_user_id integer, riusata boolean)
LANGUAGE sql AS $$
    SELECT i.identita_id, i.auth_user_id, i.riusata
      FROM anagrafiche.fn_invita_veste(
               p_email, dbops.fn_pgtap_crea_soggetto_ruolo(p_soggetto, 'FO'),
               'FORNITORE_PORTALE'::config.ruolo_applicativo, NULL::bigint, p_riusa,
               'Nome', 'Cognome') i
$$;

-- I soggetti: una ditta individuale, un'altra persona, una societa'.
CREATE TEMP TABLE _sog (chiave text PRIMARY KEY, id uuid);
INSERT INTO _sog VALUES
    ('ditta',  dbops.fn_pgtap_crea_soggetto_pf('Dittacredenziale', 'pgTAP',
                   (SELECT d.id FROM config.tipi_soggetto_dettaglio d
                     WHERE d.codice_interno = 'DI' AND d.stato_iso2 = 'IT'))),
    ('altra',  dbops.fn_pgtap_crea_soggetto_pf('Altracredenziale')),
    ('societa', dbops.fn_pgtap_crea_soggetto_pg('Societa credenziale'));
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 1-4) L'invito con un'email nuova
-- ============================================================
CREATE TEMP TABLE _e1 AS SELECT pg_temp.email('nuova') AS email;
CREATE TEMP TABLE _i1 AS
SELECT * FROM pg_temp.invita((SELECT email FROM _e1), (SELECT id FROM _sog WHERE chiave = 'ditta'));

SELECT is(
    (SELECT riusata::text || '|' || (idg.auth_user_id = i.auth_user_id)::text
       FROM _i1 i JOIN anagrafiche.identita_digitali idg ON idg.id = i.identita_id),
    'false|true',
    '1) email nuova: la credenziale nasce (riusata = false) e la veste e'' sua');

SELECT is(
    (SELECT au.username::text FROM django.auth_user au WHERE au.id = (SELECT auth_user_id FROM _i1)),
    lower((SELECT email FROM _e1)),
    '2) lo username di default e'' l''email minuscola');

SELECT ok(
    (SELECT au.password LIKE '!%' FROM django.auth_user au WHERE au.id = (SELECT auth_user_id FROM _i1)),
    '3) la password e'' inutilizzabile: la sceglie la persona dal link');

SELECT is(
    (SELECT idg.attivo FROM anagrafiche.identita_digitali idg WHERE idg.id = (SELECT identita_id FROM _i1)),
    false,
    '4) la veste dell''invito nasce spenta');

-- ============================================================
-- 5-7) Il riuso nell'invito
-- ============================================================
SELECT is(
    pg_temp.esito(format($$SELECT * FROM pg_temp.invita(%L, %L)$$,
                         (SELECT email FROM _e1), (SELECT id FROM _sog WHERE chiave = 'societa'))),
    'E_CREDENZIALE_DA_CONFERMARE',
    '5) la stessa email su una societa'', senza consenso: E_CREDENZIALE_DA_CONFERMARE');

CREATE TEMP TABLE _i6 AS
SELECT * FROM pg_temp.invita(upper((SELECT email FROM _e1)), (SELECT id FROM _sog WHERE chiave = 'societa'),
                             (SELECT auth_user_id FROM _i1));
SELECT is(
    (SELECT (auth_user_id = (SELECT auth_user_id FROM _i1))::text || '|' || riusata::text FROM _i6),
    'true|true',
    '6) ...col consenso: la stessa credenziale, riusata');

SELECT is(
    pg_temp.esito(format($$SELECT * FROM pg_temp.invita(%L, %L, %s)$$,
                         (SELECT email FROM _e1), (SELECT id FROM _sog WHERE chiave = 'altra'),
                         (SELECT auth_user_id FROM _i1))),
    'E_CREDENZIALE_ALTRA_PERSONA',
    '7) la stessa email su un''altra persona fisica, col consenso: E_CREDENZIALE_ALTRA_PERSONA');

-- ============================================================
-- 8) La ditta individuale e la persona (S-T5-a)
-- ============================================================
-- La persona della ditta diventa operatore, nel flusso A, col codice fiscale
-- della ditta: il soggetto nuovo e' il privato (identificativo «CF»), la
-- ditta ha «CF P.IVA». Prima del lotto L7 la veste sulla ditta faceva della
-- credenziale «un'altra persona».
SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE _r8 AS
SELECT pg_temp.esito(format(
    $$SELECT * FROM anagrafiche.fn_crea_operatore(
          p_cognome := 'Dittacredenziale', p_nome := 'pgTAP', p_sesso := 'M',
          p_codice_fiscale := %L, p_username := 'ignorato', p_email := %L,
          p_password_hash := 'hash-ignorato',
          p_qualifica_id := (SELECT q.id FROM config.qualifiche q WHERE q.codice_interno = 'DIPENDENTE'),
          p_indirizzo_resid_dettaglio_id := dbops.fn_pgtap_crea_indirizzo_dettaglio('credenziale ditta'),
          p_riusa_auth_user_id := %s)$$,
    (SELECT s.codice_fiscale FROM anagrafiche.soggetti s JOIN _sog g ON g.id = s.id WHERE g.chiave = 'ditta'),
    (SELECT email FROM _e1), (SELECT auth_user_id FROM _i1))) AS e;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
    (SELECT e FROM _r8),
    'ok',
    '8) l''operatore col codice fiscale della sua ditta individuale: la stessa persona, la credenziale si riusa');

-- ============================================================
-- 9-10) La persona senza codice fiscale (Q-CR-6)
-- ============================================================
-- Due stranieri senza codice fiscale. Il catalogo di oggi non ha una natura di
-- persona fisica senza codice; il modello la ammette (cf_obbligatorio e
-- formato_cf della natura, soggetti.codice_fiscale facoltativo), e il test se
-- la costruisce: un privato francese senza codice ne' partita IVA.
CREATE TEMP TABLE _nat AS SELECT NULL::bigint AS id;
WITH n AS (
    INSERT INTO config.tipi_soggetto_dettaglio
        (tipo_soggetto_id, stato_iso2, stato_id, codice_interno, descrizione,
         formato_cf, formato_piva, sesso_policy)
    SELECT 'PF', 'FR', s.id, 'PGTAPPFX', 'pgTAP: persona fisica senza codice fiscale',
           'NON_APPLICABILE', 'NON_APPLICABILE', 'OPTIONAL'
      FROM config.stati s WHERE s.codice_iso2 = 'FR'
    RETURNING id)
UPDATE _nat SET id = (SELECT id FROM n);

-- La porta di creazione della persona fisica vuole sempre il codice fiscale:
-- i due soggetti nascono privati italiani dal builder e passano alla natura
-- senza codice, che il codice lo toglie.
INSERT INTO _sog VALUES
    ('estero1', dbops.fn_pgtap_crea_soggetto_pf('Esterouno')),
    ('estero2', dbops.fn_pgtap_crea_soggetto_pf('Esterodue'));
SET CONSTRAINTS ALL IMMEDIATE;
UPDATE anagrafiche.soggetti s
   SET tipo_soggetto_dettaglio_id = (SELECT id FROM _nat),
       codice_fiscale             = NULL
  FROM _sog g WHERE g.id = s.id AND g.chiave IN ('estero1', 'estero2');

CREATE TEMP TABLE _e9 AS SELECT pg_temp.email('estero') AS email;
CREATE TEMP TABLE _i9 AS
SELECT * FROM pg_temp.invita((SELECT email FROM _e9), (SELECT id FROM _sog WHERE chiave = 'estero1'));

SELECT is(
    pg_temp.esito(format($$SELECT * FROM pg_temp.invita(%L, %L, %s)$$,
                         (SELECT email FROM _e9), (SELECT id FROM _sog WHERE chiave = 'estero2'),
                         (SELECT auth_user_id FROM _i9))),
    'E_CREDENZIALE_ALTRA_PERSONA',
    '9) un altro straniero senza codice fiscale, col consenso: E_CREDENZIALE_ALTRA_PERSONA (decide il soggetto)');

SELECT is(
    pg_temp.esito(format($$SELECT * FROM pg_temp.invita(%L, %L)$$,
                         (SELECT email FROM _e9), (SELECT id FROM _sog WHERE chiave = 'estero1'))),
    'E_CREDENZIALE_DA_CONFERMARE',
    '10) ...lo stesso straniero, senza consenso: non e'' un''altra persona, serve il consenso');

-- ============================================================
-- 11-13) Lo username di default (Q-CR-7)
-- ============================================================
CREATE TEMP TABLE _e11 AS
SELECT repeat('l', 140) || '.' || substring(md5(clock_timestamp()::text) from 1 for 6) || '@example.com' AS email;
CREATE TEMP TABLE _i11 AS
SELECT * FROM pg_temp.invita((SELECT email FROM _e11), (SELECT id FROM _sog WHERE chiave = 'altra'));
CREATE TEMP TABLE _u11 AS
SELECT au.username FROM django.auth_user au WHERE au.id = (SELECT auth_user_id FROM _i11);

SELECT ok(
    length((SELECT email FROM _e11)) > 150 AND length((SELECT username FROM _u11)) <= 150,
    '11) email di piu'' di 150 caratteri: lo username entra nei 150');

SELECT ok(
    (SELECT username FROM _u11) ~ '-[0-9a-f]{8}$'
    AND left((SELECT username FROM _u11), 141) = left((SELECT email FROM _e11), 141),
    '12) ...ed e'' l''email tagliata col suffisso calcolato');

-- Un'email il cui username di default e' gia' preso da un'altra credenziale.
CREATE TEMP TABLE _e13 AS SELECT pg_temp.email('occupata') AS email;
INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                              first_name, last_name, email, date_joined)
VALUES (lower((SELECT email FROM _e13)), '!', true, false, false, '', '',
        'altra.' || substring(md5(clock_timestamp()::text) from 1 for 8) || '@example.com', now());
CREATE TEMP TABLE _i13 AS
SELECT * FROM pg_temp.invita((SELECT email FROM _e13), (SELECT id FROM _sog WHERE chiave = 'altra'));

SELECT ok(
    (SELECT au.username FROM django.auth_user au WHERE au.id = (SELECT auth_user_id FROM _i13))
        IS DISTINCT FROM lower((SELECT email FROM _e13))
    AND (SELECT au.username FROM django.auth_user au WHERE au.id = (SELECT auth_user_id FROM _i13)) ~ '-[0-9a-f]{8}$',
    '13) email gia'' usata come username da un''altra credenziale: un nome derivato');

-- ============================================================
-- 14) Il lucchetto sull'email
-- ============================================================
-- ⚠️ Il lucchetto lo deve tenere un'ALTRA sessione: dalla stessa, il lock
--   advisory si riprende sempre. Lo tiene una sessione dblink, se il canale
--   c'e'; altrimenti il caso non si costruisce e lo si dichiara con skip.
CREATE TEMP TABLE _t14 AS SELECT NULL::text AS esito, ''::text AS motivo;
DO $lucchetto$
DECLARE
    v_dsn   text := nullif(current_setting('myapp.dblink_log_connection', true), '');
    v_email text := pg_temp.email('lucchetto');
BEGIN
    IF to_regprocedure('public.dblink_connect(text,text)') IS NULL OR v_dsn IS NULL THEN
        UPDATE _t14 SET motivo = 'nessun canale dblink su questo database per tenere il lucchetto da un''altra sessione';
        RETURN;
    END IF;
    BEGIN
        PERFORM public.dblink_connect('pgtap_lucchetto_email', v_dsn);
        PERFORM public.dblink_exec('pgtap_lucchetto_email', format(
            'SELECT pg_advisory_lock(hashtext(%L), hashtext(%L))',
            'anagrafiche.fn_applica_credenziale_dell_email', lower(btrim(v_email))));
    EXCEPTION WHEN OTHERS THEN
        BEGIN PERFORM public.dblink_disconnect('pgtap_lucchetto_email'); EXCEPTION WHEN OTHERS THEN NULL; END;
        UPDATE _t14 SET motivo = 'la sessione dblink per tenere il lucchetto non si apre: ' || SQLERRM;
        RETURN;
    END;
    PERFORM set_config('lock_timeout', '300ms', true);
    UPDATE _t14 SET esito = pg_temp.esito(format($$SELECT * FROM pg_temp.invita(%L, %L)$$,
                                                 v_email, (SELECT id FROM _sog WHERE chiave = 'altra')));
    PERFORM set_config('lock_timeout', '0', true);
    PERFORM public.dblink_exec('pgtap_lucchetto_email', 'SELECT pg_advisory_unlock_all()');
    PERFORM public.dblink_disconnect('pgtap_lucchetto_email');
END
$lucchetto$;

SELECT CASE
    WHEN (SELECT esito FROM _t14) IS NULL
        THEN skip('14) ' || (SELECT motivo FROM _t14), 1)
    ELSE is((SELECT esito FROM _t14), '55P03',
            '14) col lucchetto dell''email tenuto da un''altra sessione l''invito aspetta: la madre serializza sull''email')
END;

-- ============================================================
-- 15-17) La postura
-- ============================================================
SELECT ok(
    NOT has_function_privilege('zeroerp_app',
            'anagrafiche.fn_applica_credenziale_dell_email(text, text, text, text, text)', 'EXECUTE')
    AND NOT has_function_privilege('public',
            'anagrafiche.fn_applica_credenziale_dell_email(text, text, text, text, text)', 'EXECUTE'),
    '15) la madre della credenziale non la esegue ne'' l''app ne'' PUBLIC');

SELECT ok(
    has_function_privilege('zeroerp_app',
        'anagrafiche.fn_invita_veste(text, bigint, config.ruolo_applicativo, bigint, integer, text, text)', 'EXECUTE'),
    '16) l''invito con l''email lo esegue l''app');

SELECT ok(
    NOT has_function_privilege('public',
        'anagrafiche.fn_invita_veste(text, bigint, config.ruolo_applicativo, bigint, integer, text, text)', 'EXECUTE'),
    '17) ...e non PUBLIC (SECURITY DEFINER)');

SELECT * FROM finish();
ROLLBACK;
