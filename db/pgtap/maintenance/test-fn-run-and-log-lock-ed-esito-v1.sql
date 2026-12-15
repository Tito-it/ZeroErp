-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture scrive su dbops.processi e su
--   maintenance.job_run_log, che a runtime scrivono solo i job e le funzioni
--   del giornale. Il ruolo applicativo ha SELECT e basta.
--
-- Test: maintenance.fn_run_and_log — il lock non resta preso, l'esito si legge
-- ChangeSet: 20261103-56, 20261103-64, 90_end/20261122-25 · Brief: brief-db-revisione-maintenance D2, D5;
--   20261214-68, brief-db-revisione-anagrafiche-fix §7.9 K4 (12-13), §7.10 (14-18; il verbale e' di 20261214-69)
--
-- Elenco test (plan 18):
--  1) ⛔ D2: una corsa con lock e senza processo dichiarato e' respinta (23502)
--  2) ⭐ D2: ... e il lock NON resta preso (pg_locks della sessione)
--  3) ⭐ D5: un esito con _falliti > 0 rende la corsa rossa
--  4) ⭐ D5: ... con error_code E_JOB_ESITO_CON_SCARTI
--  5) ⭐ D5: ... il riepilogo intero e' in meta.esito
--  6) ⭐ D5: ... e il lavoro fatto NON e' annullato
--  7) ✅ D5: un esito con _falliti = 0 e' una corsa verde, «done», con l'esito
--  8) ✅ rows_affected di una SELECT resta il numero di righe
--  9) ✅ piu' istruzioni nella stessa stringa: EXECUTE semplice, nessun esito
-- 10) ⭐ una funzione void non scrive un esito vuoto in meta (le automazioni)
-- 11) ✅ una SELECT senza righe: rows_affected = 0
-- 12) ⭐ durante il lavoro il lock sta nello spazio di nomi della funzione (K4)
-- 13) ✅ ... e a lavoro finito la sessione non lo tiene piu'
-- 14) ⛔ un lavoro annullato (57014) si propaga
-- 15) ⭐ ... e il lock non resta preso: WHEN OTHERS non prende query_canceled
-- 16) ⭐ la corsa annullata si chiude rossa col 57014, a lucchetto gia' rilasciato
-- 17) ⭐ ... e il verbale fuori transazione lo scrive lo stesso gestore degli errori
--     (PRESIDIO SUL TESTO: la riga vera vuole il canale, che committa)
-- 18) ⭐ il lock non resta preso neanche quando e' annullata l'apertura della corsa
--
-- ⚠️ IL TEST 2 GUARDA pg_locks, NON pg_try_advisory_lock. Un advisory lock e'
--   RIENTRANTE nella stessa sessione: provarlo da qui direbbe «libero» anche se
--   fosse rimasto preso. Si conta invece quanti advisory lock tiene la sessione
--   prima e dopo.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(18);

-- ============================================================
-- Fixture
-- ============================================================
INSERT INTO dbops.processi (id, codice, descrizione, classe, canale,
                            jobname_pgagent, tolleranza_minuti, segno_di_vita,
                            acceso_in_sviluppo, acceso_in_produzione, spegnibile, causa_fallimento, accendibile_in_produzione)
VALUES
    (9991, 'PGTAP-ESITO-SCARTI', 'prova esito con scarti', 'MANUTENZIONE', 'COMMAND', NULL, 30, 'GIORNALE', true, true, true, 'PROGRAMMA', true),
    (9992, 'PGTAP-ESITO-PULITO', 'prova esito pulito',     'MANUTENZIONE', 'COMMAND', NULL, 30, 'GIORNALE', true, true, true, 'PROGRAMMA', true),
    (9993, 'PGTAP-ESITO-RIGHE',  'prova righe e piu'' istruzioni', 'MANUTENZIONE', 'COMMAND', NULL, 30, 'GIORNALE', true, true, true, 'PROGRAMMA', true);

-- Il «lavoro»: scrive una riga e restituisce un riepilogo. Serve a provare
-- che una corsa rossa per scarti non annulla quello che e' stato fatto.
CREATE TEMP TABLE tmp_lavoro (n integer);
CREATE FUNCTION pg_temp.fn_lavoro(p_falliti integer) RETURNS jsonb
LANGUAGE plpgsql AS $f$
BEGIN
  INSERT INTO tmp_lavoro VALUES (1);
  RETURN jsonb_build_object('_accodati', 3, '_falliti', p_falliti);
END
$f$;

CREATE TEMP TABLE tmp_lock_prima AS
SELECT count(*) AS n FROM pg_locks
 WHERE locktype = 'advisory' AND pid = pg_backend_pid();

-- ============================================================
-- 1-2. D2: l'apertura respinta non lascia il lock preso
-- ============================================================
-- ⚠️ Dal 90_end/20261122-25 processo_codice e' NOT NULL e il CHECK
--   chk_job_run_log_processo_dichiarato e' ritirato: la corsa senza processo la
--   respinge il NOT NULL (23502), non piu' il CHECK (23514). Il punto del D2 resta
--   lo stesso: l'apertura e' respinta, e il lock non resta preso (test 2).
SELECT throws_ok(
    $$ SELECT maintenance.fn_run_and_log(
           'PGTAP-ESITO-NESSUN-PROCESSO', 'step', 'SELECT 1',
           p_lock_key => hashtext('PGTAP-ESITO-NESSUN-PROCESSO')::bigint) $$,
    '23502',
    NULL,
    'D2: una corsa senza processo dichiarato e'' respinta all''apertura'
);

SELECT is(
    (SELECT count(*) FROM pg_locks
      WHERE locktype = 'advisory' AND pid = pg_backend_pid()),
    (SELECT n FROM tmp_lock_prima),
    'D2: dopo l''apertura respinta la sessione non tiene il lock'
);

-- ============================================================
-- 3-6. D5: riuscita con scarti
-- ============================================================
SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-SCARTI', 'step', 'SELECT pg_temp.fn_lavoro(2);',
    p_lock_key => hashtext('PGTAP-ESITO-SCARTI')::bigint);

SELECT is(
    (SELECT ok FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-SCARTI' ORDER BY id DESC LIMIT 1),
    false,
    'D5: un esito con _falliti > 0 rende la corsa rossa'
);

SELECT is(
    (SELECT error_code FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-SCARTI' ORDER BY id DESC LIMIT 1),
    'E_JOB_ESITO_CON_SCARTI',
    'D5: la corsa rossa per scarti porta E_JOB_ESITO_CON_SCARTI'
);

SELECT is(
    (SELECT meta -> 'esito' ->> '_accodati' FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-SCARTI' ORDER BY id DESC LIMIT 1),
    '3',
    'D5: il riepilogo intero sta in meta.esito'
);

SELECT is(
    (SELECT count(*)::integer FROM tmp_lavoro),
    1,
    'D5: il lavoro fatto non e'' annullato dalla corsa rossa'
);

-- ============================================================
-- 7. D5: un esito senza scarti e' verde
-- ============================================================
SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-PULITO', 'step', 'SELECT pg_temp.fn_lavoro(0)');

SELECT ok(
    (SELECT ok AND message = 'done' AND meta -> 'esito' ->> '_falliti' = '0'
       FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-PULITO' ORDER BY id DESC LIMIT 1),
    'D5: un esito con _falliti = 0 e'' una corsa verde, done, con l''esito in meta'
);

-- ============================================================
-- 8-9. Quello che c'era resta: righe contate, piu' istruzioni eseguite
-- ============================================================
SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-RIGHE', 'righe', 'SELECT generate_series(1, 3)');

SELECT is(
    (SELECT rows_affected::integer FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-RIGHE' AND stepname = 'righe'
      ORDER BY id DESC LIMIT 1),
    3,
    'rows_affected di una SELECT resta il numero di righe'
);

SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-RIGHE', 'due', 'SELECT 1; SELECT 2;');

SELECT ok(
    (SELECT ok AND NOT (meta ? 'esito')
       FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-RIGHE' AND stepname = 'due'
      ORDER BY id DESC LIMIT 1),
    'Piu'' istruzioni nella stessa stringa: corsa verde, nessun esito letto'
);

-- ============================================================
-- 10-11. Il giro 2: esito vuoto e risultato senza righe
-- ============================================================
SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-RIGHE', 'void', 'SELECT pg_sleep(0)');

SELECT ok(
    (SELECT ok AND NOT (meta ? 'esito')
       FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-RIGHE' AND stepname = 'void'
      ORDER BY id DESC LIMIT 1),
    'Una funzione void non scrive un esito vuoto in meta'
);

SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-RIGHE', 'vuota', 'SELECT 1 WHERE false');

SELECT is(
    (SELECT rows_affected::integer FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-RIGHE' AND stepname = 'vuota'
      ORDER BY id DESC LIMIT 1),
    0,
    'Una SELECT senza righe: rows_affected = 0'
);

-- ============================================================
-- 12-13. Lo spazio di nomi del lock
-- ============================================================
-- Il lavoro conta il lucchetto della corsa, mentre la corsa lo tiene: due
-- argomenti (objsubid = 2), lo spazio della funzione e la chiave del chiamante.
SELECT maintenance.fn_run_and_log(
    'PGTAP-ESITO-RIGHE', 'lock',
    $$ SELECT count(*) FROM pg_locks
        WHERE locktype = 'advisory' AND pid = pg_backend_pid() AND objsubid = 2
          AND classid::bigint = (hashtext('maintenance.fn_run_and_log')::bigint & 4294967295)
          AND objid::bigint   = (hashtext('987654322')::bigint & 4294967295) $$,
    p_lock_key => 987654322::bigint);

SELECT is(
    (SELECT meta ->> 'esito' FROM maintenance.job_run_log
      WHERE processo_codice = 'PGTAP-ESITO-RIGHE' AND stepname = 'lock'
      ORDER BY id DESC LIMIT 1),
    '1',
    'K4: durante il lavoro il lock sta nello spazio di nomi della funzione'
);

SELECT is(
    (SELECT count(*) FROM pg_locks
      WHERE locktype = 'advisory' AND pid = pg_backend_pid()),
    (SELECT n FROM tmp_lock_prima),
    'K4: a lavoro finito la sessione non tiene piu'' il lock'
);

-- ============================================================
-- 14-18. La corsa annullata (statement_timeout, pg_cancel_backend)
-- ============================================================
-- throws_ok non prende 57014: si usa un DO. I trigger della prova vivono fino al
-- ROLLBACK: per questo i casi stanno in fondo.
-- ⚠️ Il canale fuori transazione si spegne: scriverebbe sul giornale da un'altra
--   sessione, che aspetterebbe il lock di questi CREATE TRIGGER senza fine.
SET LOCAL myapp.log_with_dblink = 'off';

-- La riga chiusa rossa cade con l'annullamento; una sequenza no. Il trigger ci
-- scrive 100 piu' i lucchetti che la sessione tiene mentre la riga si chiude.
CREATE TEMP SEQUENCE _traccia;
CREATE FUNCTION pg_temp.traccia() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.ok IS FALSE AND NEW.sqlstate = '57014' AND NEW.error_code = '57014' THEN
        PERFORM setval('pg_temp._traccia',
                       100 + (SELECT count(*) FROM pg_locks
                               WHERE locktype = 'advisory' AND pid = pg_backend_pid()));
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_pgtap_traccia BEFORE UPDATE ON maintenance.job_run_log
    FOR EACH ROW EXECUTE FUNCTION pg_temp.traccia();

CREATE TEMP TABLE _annullata (caso text, sqlstate text);
DO $lavoro$
BEGIN
    PERFORM maintenance.fn_run_and_log('PGTAP-ESITO-RIGHE', 'annullata',
        $l$ DO $d$ BEGIN RAISE EXCEPTION 'annullata dalla prova' USING ERRCODE = 'query_canceled'; END $d$ $l$,
        p_lock_key => 987654323::bigint);
EXCEPTION WHEN query_canceled THEN
    INSERT INTO _annullata VALUES ('lavoro', SQLSTATE);
END $lavoro$;

SELECT is((SELECT a.sqlstate FROM _annullata a WHERE a.caso = 'lavoro'), '57014',
    'Un lavoro annullato si propaga');

SELECT is(
    (SELECT count(*) FROM pg_locks
      WHERE locktype = 'advisory' AND pid = pg_backend_pid()),
    (SELECT n FROM tmp_lock_prima),
    '... e il lock non resta preso'
);

SELECT is(
    (SELECT last_value FROM _traccia),
    100 + (SELECT n FROM tmp_lock_prima),
    'La corsa annullata si chiude rossa col 57014, a lucchetto gia'' rilasciato'
);

SELECT ok(
    (SELECT p.prosrc !~ 'WHEN query_canceled'
            AND p.prosrc ~ 'OR query_canceled OR assert_failure THEN\s+-- cattura dettagli'
            AND strpos(p.prosrc, '-- cattura dettagli') < strpos(p.prosrc, 'PERFORM maintenance.fn_job_run_log_failure(')
       FROM pg_proc p
      WHERE p.oid = 'maintenance.fn_run_and_log(text,text,text,bigint,text,integer)'::regprocedure),
    'Il verbale della corsa annullata lo scrive lo stesso gestore degli errori'
);

CREATE FUNCTION pg_temp.annulla() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'annullata dalla prova' USING ERRCODE = 'query_canceled';
END $$;
CREATE TRIGGER trg_pgtap_annulla BEFORE INSERT ON maintenance.job_run_log
    FOR EACH ROW EXECUTE FUNCTION pg_temp.annulla();
DO $apertura$
BEGIN
    PERFORM maintenance.fn_run_and_log('PGTAP-ESITO-RIGHE', 'annullata', 'SELECT 1',
                                       p_lock_key => 987654324::bigint);
EXCEPTION WHEN query_canceled THEN
    INSERT INTO _annullata VALUES ('apertura', SQLSTATE);
END $apertura$;

SELECT is(
    (SELECT a.sqlstate FROM _annullata a WHERE a.caso = 'apertura') || ' '
    || (SELECT count(*) FROM pg_locks
         WHERE locktype = 'advisory' AND pid = pg_backend_pid()),
    '57014 ' || (SELECT n FROM tmp_lock_prima),
    'L''apertura annullata si propaga, e il lock non resta preso'
);

SELECT * FROM finish();

ROLLBACK;
