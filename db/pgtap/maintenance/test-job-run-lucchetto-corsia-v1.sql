-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture scrive su dbops.processi, che a runtime il
--   ruolo applicativo legge soltanto.
--
-- Test: il lucchetto di una corsia headless si prende, si rilascia, e non resta
--       preso se l'apertura della corsa fallisce
--   script.fn_job_run_start, script.fn_job_run_end,
--   script.fn_chiave_lucchetto_job_run
--
-- Elenco test (plan 12):
--   1) ⛔ la start con un processo che non c'e' e' respinta (23503)
--   2) ⭐ ... e il lucchetto della corsia non resta preso
--   3) ⛔ la start con un'origine non ammessa e' respinta (23514)
--   4) ⭐ ... e il lucchetto della corsia non resta preso
--   5) ✅ la start di una corsa vera tiene il lucchetto della corsia
--   6) ✅ la end lo rilascia
--   7) nessuno dei due corpi scrive una chiave a mano: sta in script.fn_chiave_lucchetto_job_run
--   8) la chiave distingue le corsie, e senza corsia e' NULL
--   9) ⛔ la start annullata mentre apre la corsa (57014) si propaga
--  10) ⭐ ... e il lucchetto della corsia non resta preso
--  11) ⛔ la end di una corsa che non esiste e' respinta (E_JOB_RUN_NON_TROVATA)
--  12) ⭐ ... e il lucchetto della corsia, preso dalla start, e' rilasciato
--
-- ⚠️ 11-12 (rev 2026-12-20, brief-db-revisione-script G-6, 20261220-12): prima
--   la end di un id inesistente non diceva niente e teneva il lucchetto fino
--   alla fine della connessione. Stanno prima di 9-10, che lasciano il
--   trigger della prova fino al ROLLBACK.
--
-- ⚠️ Si guarda pg_locks, non pg_try_advisory_lock: un lucchetto di sessione e'
--   rientrante, e provarlo da qui direbbe «libero» anche se fosse rimasto preso.
--   Il ROLLBACK (anche quello del blocco di throws_ok) non lo toglie: e' il punto.
--
-- ⚠️ 9-10: un annullamento (statement_timeout, pg_cancel_backend) non lo prende
--   WHEN OTHERS. Lo fa un trigger della prova, che vive fino al ROLLBACK; per
--   questo i due casi stanno in fondo. throws_ok non prende 57014: si usa un DO.
--
-- Brief: brief-db-revisione-anagrafiche-fix §7.9 K2, §7.10
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

INSERT INTO dbops.processi (id, codice, descrizione, classe, canale,
                            jobname_pgagent, tolleranza_minuti, segno_di_vita,
                            acceso_in_sviluppo, acceso_in_produzione, spegnibile, causa_fallimento, accendibile_in_produzione)
VALUES
    (9994, 'PGTAP-CORSIA', 'prova lucchetto di corsia', 'MANUTENZIONE', 'COMMAND', NULL, 30, 'GIORNALE', true, true, true, 'PROGRAMMA', true);

-- Quanti lucchetti consultivi tiene la sessione, qualunque sia la loro forma.
CREATE FUNCTION pg_temp.quanti() RETURNS integer
LANGUAGE sql AS $$
    SELECT count(*)::int FROM pg_catalog.pg_locks l
     WHERE l.locktype = 'advisory' AND l.pid = pg_catalog.pg_backend_pid()
$$;

-- La sessione tiene il lucchetto con questa chiave: classid e objid sono i 32
-- bit alti e bassi, senza segno (objsubid = 1).
CREATE FUNCTION pg_temp.tengo(p_chiave bigint) RETURNS boolean
LANGUAGE sql AS $$
    SELECT EXISTS (
        SELECT 1 FROM pg_catalog.pg_locks l
         WHERE l.locktype = 'advisory'
           AND l.pid = pg_catalog.pg_backend_pid()
           AND l.granted
           AND l.objsubid = 1
           AND l.classid::bigint = ((p_chiave >> 32) & 4294967295)
           AND l.objid::bigint   = (p_chiave & 4294967295))
$$;

CREATE TEMP TABLE _prima AS SELECT pg_temp.quanti() AS n;

-- ============================================================
-- 1-4. L'apertura respinta
-- ============================================================
SELECT throws_ok(
    $$ SELECT * FROM script.fn_job_run_start('PGTAP-CORSIA', 'COMMAND', p_lock_key => 'pgtap-corsia',
                                             p_processo_codice => 'PGTAP-CORSIA-CHE-NON-C-E') $$,
    '23503', NULL,
    '1) la start con un processo che non c''e'' e'' respinta');

SELECT is(pg_temp.quanti(), (SELECT n FROM _prima),
    '2) ... e il lucchetto della corsia non resta preso');

SELECT throws_ok(
    $$ SELECT * FROM script.fn_job_run_start('PGTAP-CORSIA', 'NON-AMMESSA', p_lock_key => 'pgtap-corsia',
                                             p_processo_codice => 'PGTAP-CORSIA') $$,
    '23514', NULL,
    '3) la start con un''origine non ammessa e'' respinta');

SELECT is(pg_temp.quanti(), (SELECT n FROM _prima),
    '4) ... e il lucchetto della corsia non resta preso');

-- ============================================================
-- 5-6. La corsa vera
-- ============================================================
CREATE TEMP TABLE _corsa AS
SELECT * FROM script.fn_job_run_start('PGTAP-CORSIA', 'COMMAND', p_lock_key => 'pgtap-corsia',
                                      p_processo_codice => 'PGTAP-CORSIA');

SELECT ok(
    (SELECT acquired FROM _corsa) AND pg_temp.tengo(script.fn_chiave_lucchetto_job_run('pgtap-corsia')),
    '5) la start di una corsa vera tiene il lucchetto della corsia');

SELECT script.fn_job_run_end(id, true, p_lock_key => 'pgtap-corsia') FROM _corsa;

SELECT is(pg_temp.quanti(), (SELECT n FROM _prima),
    '6) la end lo rilascia');

-- ============================================================
-- 7-8. La chiave
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname IN ('fn_job_run_start', 'fn_job_run_end')
        AND (p.prosrc ~ 'hashtext' OR p.prosrc !~ 'script\.fn_chiave_lucchetto_job_run\(p_lock_key\)')),
    0,
    '7) nessuno dei due corpi scrive una chiave a mano');

SELECT ok(
    script.fn_chiave_lucchetto_job_run('a') <> script.fn_chiave_lucchetto_job_run('b')
    AND script.fn_chiave_lucchetto_job_run(NULL) IS NULL,
    '8) la chiave distingue le corsie, e senza corsia e'' NULL');

-- ============================================================
-- 11-12. La chiusura di una corsa che non esiste
-- ============================================================
CREATE TEMP TABLE _corsa_persa AS
SELECT * FROM script.fn_job_run_start('PGTAP-CORSIA', 'COMMAND', p_lock_key => 'pgtap-corsia',
                                      p_processo_codice => 'PGTAP-CORSIA');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT script.fn_job_run_end(%s, true, p_lock_key => %L)',
        (SELECT max(l.id) + 1000000 FROM maintenance.job_run_log l), 'pgtap-corsia')),
    'E_JOB_RUN_NON_TROVATA',
    '11) la end di una corsa che non esiste e'' respinta: E_JOB_RUN_NON_TROVATA');

SELECT ok(
    (SELECT acquired FROM _corsa_persa)
    AND NOT pg_temp.tengo(script.fn_chiave_lucchetto_job_run('pgtap-corsia'))
    AND pg_temp.quanti() = (SELECT n FROM _prima),
    '12) ... e il lucchetto della corsia, preso dalla start, e'' rilasciato: il ROLLBACK non lo avrebbe tolto');

-- ============================================================
-- 9-10. L'apertura annullata
-- ============================================================
CREATE FUNCTION pg_temp.annulla() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'annullata dalla prova' USING ERRCODE = 'query_canceled';
END $$;
CREATE TRIGGER trg_pgtap_annulla BEFORE INSERT ON maintenance.job_run_log
    FOR EACH ROW EXECUTE FUNCTION pg_temp.annulla();

CREATE TEMP TABLE _annullata (sqlstate text);
DO $annullata$
BEGIN
    PERFORM * FROM script.fn_job_run_start('PGTAP-CORSIA', 'COMMAND', p_lock_key => 'pgtap-corsia',
                                           p_processo_codice => 'PGTAP-CORSIA');
EXCEPTION WHEN query_canceled THEN
    INSERT INTO _annullata VALUES (SQLSTATE);
END $annullata$;

SELECT is((SELECT a.sqlstate FROM _annullata a), '57014',
    '9) la start annullata mentre apre la corsa si propaga');

SELECT is(pg_temp.quanti(), (SELECT n FROM _prima),
    '10) ... e il lucchetto della corsia non resta preso');

SELECT * FROM finish();
ROLLBACK;
