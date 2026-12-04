-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la veste della sessione e il nome della credenziale, letti PRIMA
--       delle GUC — script.fn_veste_della_sessione (20261204-17) e
--       script.fn_denominazione_della_credenziale (20261204-18)
-- Brief: brief-db-accessi-area-clienti §5.13, «La veste della sessione» (D1 del BE)
--
-- ⭐ IL PUNTO DI QUESTO FILE. Le vesti sono sotto la RLS dello scope
--   emittente: una sessione senza utente vede solo le vesti che non sono
--   CLIENTE. Il BE legge la veste della sessione prima di scrivere le GUC (a
--   ogni richiesta, nel refresh, nel secondo fattore, nel cambio password) e
--   il nome della credenziale anche dalle richieste anonime. Le due funzioni
--   rispondono da proprietario; la tabella letta direttamente, dalla stessa
--   sessione, no: il test 3 e' il gemello che dice che senza la funzione la
--   veste del cliente non si vedrebbe.
--
-- ⛔ GIRA COME APPLICAZIONE: da proprietario la RLS non scatta, e il 3 e' rosso
--   per costruzione.
--
-- Elenco test (plan 12):
--   La forma
--    1) fn_veste_della_sessione: SECURITY DEFINER, search_path fissato,
--       l'app la esegue, PUBLIC no
--    2) fn_denominazione_della_credenziale: idem
--   La veste della sessione, dalla sessione vuota
--    3) gemello: la tabella letta direttamente non mostra la veste del cliente
--    4) ⭐ la veste CLIENTE accesa: una riga, con tipo, ruolo anagrafico e azienda
--    5) la veste OPERATORE: una riga
--    6) ⛔ la veste di un'altra credenziale: nessuna riga
--    7) ⛔ argomenti NULL: nessuna riga
--    8) ⭐ dalla sessione dell'operatore di un'altra azienda (GUC di prima
--       rimaste sulla connessione): la veste del cliente risponde lo stesso
--   Il nome della credenziale, dalla sessione vuota
--    9) ⭐ una credenziale con la sola veste CLIENTE: il nome del cliente
--   10) una credenziale con la veste OPERATORE e una CLIENTE: il nome della persona
--   11) una credenziale senza vesti: NULL
--   In coda, perche' cambia lo stato della veste
--   12) ⛔ la veste spenta: nessuna riga
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- ============================================================
-- Fixture
-- ============================================================
-- Due aziende col loro operatore; un operatore persona (M) che avra' anche una
-- veste CLIENTE su A.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _m AS
SELECT o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste della sessione', false) o;

-- Il cliente su A, fatto nascere dall'operatore di A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _cliente AS
SELECT c.soggetto_ruolo_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Veste della sessione', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
SET CONSTRAINTS ALL IMMEDIATE;

-- Le credenziali: u1 (la sola veste CLIENTE), u0 (nessuna veste).
CREATE TEMP TABLE _cred (chi text, auth_user_id int);
DO $cred$
DECLARE
    v_chi text;
    v_au  int;
BEGIN
    FOREACH v_chi IN ARRAY ARRAY['u1', 'u0'] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_veste_sess_' || v_chi || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (v_chi, v_au);
    END LOOP;
END
$cred$;

-- Le vesti CLIENTE su A: di u1 e di M.
CREATE TEMP TABLE _vesti AS
SELECT 'U1' AS chi,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'u1'),
                                 (SELECT soggetto_ruolo_id FROM _cliente),
                                 'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true) AS id
UNION ALL
SELECT 'MC',
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _m),
                                 (SELECT soggetto_ruolo_id FROM _cliente),
                                 'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true);

-- I nomi attesi, letti dalla tabella dei soggetti (senza RLS).
CREATE TEMP TABLE _nomi AS
SELECT (SELECT s.ragione_sociale_completa
          FROM anagrafiche.soggetti_ruoli sr JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
         WHERE sr.id = (SELECT soggetto_ruolo_id FROM _cliente)) AS cliente,
       (SELECT s.ragione_sociale_completa
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = idg.soggetto_ruolo_id
          JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
         WHERE idg.id = (SELECT identita_id FROM _m)) AS persona;

-- La sessione vuota: come una richiesta prima delle GUC.
CREATE OR REPLACE FUNCTION pg_temp.sessione_vuota() RETURNS void
LANGUAGE sql AS $$
    SELECT set_config('app.ruolo_applicativo', '', true),
           set_config('app.current_identita_id', '', true),
           set_config('app.current_user_id', '', true),
           set_config('app.current_emittente_id', '', true)
$$;

-- La riga della funzione, in testo: '' se non risponde.
CREATE OR REPLACE FUNCTION pg_temp.veste(p_identita_id bigint, p_auth_user_id int) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s|%s|%s|%s', v.identita_id, v.ruolo_applicativo,
                                      v.soggetto_ruolo_id, coalesce(v.emittente_soggetto_ruolo_id::text, '-')),
                               ';'), '')
      FROM script.fn_veste_della_sessione(p_identita_id, p_auth_user_id) v
$$;

-- ============================================================
-- 1-2 La forma
-- ============================================================
-- ⚠️ Per OID, coi nomi dal catalogo: il testo di un regprocedure dipende dal
--   search_path.
SELECT is(
    (SELECT format('%s|%s|%s|%s', p.prosecdef,
                   EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%'),
                   has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                   has_function_privilege('public', p.oid, 'EXECUTE'))
       FROM pg_proc p WHERE p.oid = 'script.fn_veste_della_sessione(bigint, integer)'::regprocedure),
    't|t|t|f',
    '1. fn_veste_della_sessione: SECURITY DEFINER, search_path fissato, l''app la esegue, PUBLIC no');

SELECT is(
    (SELECT format('%s|%s|%s|%s', p.prosecdef,
                   EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%'),
                   has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                   has_function_privilege('public', p.oid, 'EXECUTE'))
       FROM pg_proc p WHERE p.oid = 'script.fn_denominazione_della_credenziale(integer)'::regprocedure),
    't|t|t|f',
    '2. fn_denominazione_della_credenziale: SECURITY DEFINER, search_path fissato, l''app la esegue, PUBLIC no');

-- ============================================================
-- 3-8 La veste della sessione
-- ============================================================
SELECT pg_temp.sessione_vuota();

SELECT is(
    (SELECT count(*)::int FROM anagrafiche.identita_digitali idg
      WHERE idg.id = (SELECT id FROM _vesti WHERE chi = 'U1')),
    0,
    '3. gemello: dalla sessione vuota la tabella non mostra la veste del cliente');

SELECT is(
    pg_temp.veste((SELECT id FROM _vesti WHERE chi = 'U1'), (SELECT auth_user_id FROM _cred WHERE chi = 'u1')),
    format('%s|CLIENTE|%s|%s', (SELECT id FROM _vesti WHERE chi = 'U1'),
           (SELECT soggetto_ruolo_id FROM _cliente), (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')),
    '4. la veste CLIENTE accesa, dalla sessione vuota: una riga, con tipo, ruolo anagrafico e azienda');

SELECT is(
    pg_temp.veste((SELECT identita_id FROM _m), (SELECT auth_user_id FROM _m)),
    format('%s|OPERATORE|%s|-', (SELECT identita_id FROM _m),
           (SELECT idg.soggetto_ruolo_id FROM anagrafiche.identita_digitali idg
             WHERE idg.id = (SELECT identita_id FROM _m))),
    '5. la veste OPERATORE: una riga');

SELECT is(
    pg_temp.veste((SELECT id FROM _vesti WHERE chi = 'U1'), (SELECT auth_user_id FROM _m)),
    '',
    '6. la veste di un''altra credenziale: nessuna riga');

SELECT is(
    pg_temp.veste(NULL, (SELECT auth_user_id FROM _cred WHERE chi = 'u1'))
    || '/' || pg_temp.veste((SELECT id FROM _vesti WHERE chi = 'U1'), NULL),
    '/',
    '7. argomenti NULL: nessuna riga');

-- Le GUC di un'altra sessione rimaste sulla connessione: l'operatore di B.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
SELECT is(
    pg_temp.veste((SELECT id FROM _vesti WHERE chi = 'U1'), (SELECT auth_user_id FROM _cred WHERE chi = 'u1')),
    format('%s|CLIENTE|%s|%s', (SELECT id FROM _vesti WHERE chi = 'U1'),
           (SELECT soggetto_ruolo_id FROM _cliente), (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')),
    '8. dalla sessione dell''operatore di un''altra azienda la veste del cliente risponde lo stesso');

-- ============================================================
-- 9-11 Il nome della credenziale (prima del 12, che spegne la veste di u1)
-- ============================================================
SELECT pg_temp.sessione_vuota();

SELECT is(
    script.fn_denominazione_della_credenziale((SELECT auth_user_id FROM _cred WHERE chi = 'u1')),
    (SELECT cliente FROM _nomi),
    '9. una credenziale con la sola veste CLIENTE, dalla sessione vuota: il nome del cliente');

SELECT is(
    script.fn_denominazione_della_credenziale((SELECT auth_user_id FROM _m)),
    (SELECT persona FROM _nomi),
    '10. una credenziale con la veste OPERATORE e una CLIENTE: il nome della persona');

SELECT is(
    script.fn_denominazione_della_credenziale((SELECT auth_user_id FROM _cred WHERE chi = 'u0')),
    NULL,
    '11. una credenziale senza vesti: NULL');

-- ============================================================
-- 12 La veste spenta (in coda: cambia lo stato della veste)
-- ============================================================
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _vesti WHERE chi = 'U1'),
                                    jsonb_build_object('attivo', false));
SELECT pg_temp.sessione_vuota();
SELECT is(
    pg_temp.veste((SELECT id FROM _vesti WHERE chi = 'U1'), (SELECT auth_user_id FROM _cred WHERE chi = 'u1')),
    '',
    '12. la veste spenta: nessuna riga');

SELECT * FROM finish();
ROLLBACK;
