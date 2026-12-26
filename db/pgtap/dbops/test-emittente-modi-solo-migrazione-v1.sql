-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il registro dei modi dell'emittente non si scrive dall'applicazione.
-- Riferimento: brief-db-revisione-dbops, blocco 4b (D21).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - dbops.emittente_modi lo scrive solo il proprietario della tabella (il
--     migrate, dal seed): dall'applicazione INSERT, UPDATE, DELETE e TRUNCATE
--     sono respinti.
--
-- rev 2026-12-25 (brief-be-fe-db-verifica-sicurezza-2026-12, D-VS-9): l'app non ha
--   piu' il privilegio (90_end/20261225-13), e PostgreSQL la ferma prima del guard:
--   42501. Il guard della tabella resta la seconda difesa, se un GRANT la riaprisse:
--   il test 5 prova che e' montato e acceso su tutti e quattro gli eventi.
--
-- Elenco test (plan 5):
--   1) INSERT: permesso negato
--   2) UPDATE: permesso negato
--   3) DELETE: permesso negato
--   4) TRUNCATE: permesso negato
--   5) il guard e' montato e acceso: riga (INSERT, UPDATE, DELETE) e TRUNCATE
--
-- ⚠️ Gira come applicazione: da owner 1-4 sono rossi per costruzione (il
--   proprietario scrive).
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il file scrive (o prova a scrivere) solo una tabella
--   di catalogo di dbops, che non e' sotto RLS: nessuna veste da aprire.

SELECT plan(5);

SELECT throws_ok(
    $$INSERT INTO dbops.emittente_modi (modo, schema_tabella, nome_tabella, forma, colonna)
      VALUES ('pgtap_app', 'vendite', 'ddt', 'PK', 'emittente_fiscale_id')$$,
    '42501', NULL,
    '1) l''applicazione non aggiunge un modo');

SELECT throws_ok(
    $$UPDATE dbops.emittente_modi SET colonna = colonna WHERE false$$,
    '42501', NULL,
    '2) l''applicazione non cambia la strada di un modo');

SELECT throws_ok(
    $$DELETE FROM dbops.emittente_modi WHERE false$$,
    '42501', NULL,
    '3) l''applicazione non toglie un modo');

SELECT throws_ok(
    $$TRUNCATE dbops.emittente_modi$$,
    '42501', NULL,
    '4) l''applicazione non svuota il registro');

-- tgtype: 1 riga, 2 before, 4 insert, 8 delete, 16 update, 32 truncate.
SELECT is(
    (SELECT string_agg(t.tgtype::text || ':' || t.tgenabled::text, ',' ORDER BY t.tgtype)
       FROM pg_trigger t
      WHERE t.tgrelid = 'dbops.emittente_modi'::regclass
        AND t.tgfoid  = 'dbops.trgfn_emittente_modi_solo_migrazione()'::regprocedure),
    '31:O,34:O',
    '5) il guard e'' montato e acceso: BEFORE per riga su INSERT, UPDATE e DELETE, e BEFORE TRUNCATE');

SELECT * FROM finish();
ROLLBACK;
