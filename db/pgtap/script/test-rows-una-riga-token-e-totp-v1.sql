-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le funzioni set-returning della lista degli accessi che rendono UNA riga
--       lo dichiarano (ROWS 1)
-- ChangeSet: 20261210-57
-- Brief: brief-db-accessi-area-clienti §5.15.16 (R-P26-1)
--
-- ⛔ ROWS non sta nel corpo: un CREATE OR REPLACE che non la ripete la riporta a
--   1000, con risultati identici (linee-guida-sql §13.7). Dove una lista le
--   chiama in LATERAL (fn_get_totp_device in anagrafiche.vw_accessi_altri) le
--   stime si moltiplicano.
--
-- Elenco test (plan 2):
--    1) le tre funzioni dichiarano ROWS 1
--    2) e rendono davvero una riga, anche su un id che non esiste: 1 su una
--       funzione che ne rendesse di piu' sarebbe una stima falsa nell'altro verso
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(2);

SELECT is(
    (SELECT string_agg(p.proname || '=' || p.prorows::int, ', ' ORDER BY p.proname)
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE (n.nspname, p.proname) IN (('config', 'fn_invito_pendente_della_veste'),
                                       ('script', 'fn_get_totp_device'),
                                       ('script', 'fn_totp_obbligatorio'))),
    'fn_get_totp_device=1, fn_invito_pendente_della_veste=1, fn_totp_obbligatorio=1',
    '1) le tre funzioni dichiarano ROWS 1');

SELECT is(
    (SELECT count(*) FROM config.fn_invito_pendente_della_veste(999999999999)) || '|' ||
    (SELECT count(*) FROM script.fn_get_totp_device(2147483647)) || '|' ||
    (SELECT count(*) FROM script.fn_totp_obbligatorio(2147483647)),
    '1|1|1',
    '2) rendono una riga anche su un id che non esiste');

SELECT * FROM finish();
ROLLBACK;
