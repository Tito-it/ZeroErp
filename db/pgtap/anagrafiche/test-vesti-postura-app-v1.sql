-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la postura dell'applicazione sulle vesti — legge soltanto: una veste
--       nasce, cambia stato e si cancella dai verbi
-- ChangeSet: 90_end/20261127-09 e 90_end/20261210-16 (i forward), la lista
--            v_tabelle_sola_lettura_app del loop 90_end/ci_apply/20260205-41, il
--            blocco «LE VESTI SI CAMBIANO DAI VERBI» di scripts/sql/provision_zeroerp.sql
-- Brief: brief-db-accessi-area-clienti, passo 3c e §5.15.16, F
--
-- ⭐ È il presidio delle TRE sedi (linee-guida-sql §11.8): sul database ricostruito
--   da zero il provisioning gira per ultimo, e senza la sua riga riaprirebbe
--   INSERT, UPDATE e DELETE in silenzio.
-- Gira come l'applicazione (runner di default): 3, 4 e 5 provano il rifiuto vero.
--   Da proprietario i privilegi dell'app si leggono lo stesso (1, 2), ma 3, 4 e 5
--   passerebbero la scrittura: sono rossi per costruzione con PGTAP_RUNNER=owner.
--
-- Elenco test (plan 5):
--    1) l'app ha SELECT sulla tabella
--    2) l'app non ha INSERT, UPDATE ne' DELETE, nemmeno su una colonna
--    3) un UPDATE diretto dell'app si ferma col permesso negato (42501)
--    4) un DELETE diretto dell'app si ferma col permesso negato (42501)
--    5) un INSERT diretto dell'app si ferma col permesso negato (42501)
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- Esegue un'istruzione e ne restituisce lo SQLSTATE, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

SELECT is(
    has_table_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'SELECT'),
    true,
    '1) l''app legge le vesti');

SELECT is(
    format('%s|%s|%s|%s|%s',
           has_table_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'INSERT'),
           has_table_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'UPDATE'),
           has_table_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'DELETE'),
           has_any_column_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'INSERT'),
           has_any_column_privilege('zeroerp_app', 'anagrafiche.identita_digitali', 'UPDATE')),
    'f|f|f|f|f',
    '2) l''app non inserisce, non aggiorna e non cancella le vesti, nemmeno una colonna');

SELECT is(
    pg_temp.sqlstate('UPDATE anagrafiche.identita_digitali SET invito_inviato_at = invito_inviato_at WHERE false'),
    '42501',
    '3) un UPDATE diretto dell''app: permesso negato');

SELECT is(
    pg_temp.sqlstate('DELETE FROM anagrafiche.identita_digitali WHERE false'),
    '42501',
    '4) un DELETE diretto dell''app: permesso negato');

SELECT is(
    pg_temp.sqlstate('INSERT INTO anagrafiche.identita_digitali (auth_user_id) SELECT 1 WHERE false'),
    '42501',
    '5) un INSERT diretto dell''app: permesso negato');

SELECT * FROM finish();
ROLLBACK;
