-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la postura dell'applicazione su pagamenti — fatti e vocabolario in sola
--       lettura, la distinta senza DELETE, i verbi senza PUBLIC
-- ChangeSet: 90_end/20261212-16 (il forward), le liste v_tabelle_sola_lettura_app e
--            v_tabelle_senza_delete del loop 90_end/ci_apply/20260205-41, il blocco
--            «PAGAMENTI, FATTI E VOCABOLARIO DAI VERBI» di scripts/sql/provision_zeroerp.sql;
--            20_code/script/20261212-15 (il ritiro del building block senza chiamanti)
-- Brief: brief-db-revisione-pagamenti §13 (giro 1)
--
-- ⭐ È il presidio delle TRE sedi (linee-guida-sql §11.8): sul database ricostruito
--   da zero il provisioning gira per ultimo, e senza la sua riga riaprirebbe
--   INSERT, UPDATE e DELETE in silenzio.
-- Gira come l'applicazione (runner di default): 5 … 9 provano il rifiuto vero.
--   Da proprietario passerebbero la scrittura: sono rossi per costruzione con
--   PGTAP_RUNNER=owner.
--
-- Elenco test (plan 10):
--    1) l'app legge le otto tabelle chiuse
--    2) l'app non inserisce, non aggiorna e non cancella nessuna delle otto, nemmeno una colonna
--    3) sulla distinta l'app legge, inserisce e aggiorna, ma non cancella
--    4) i tre verbi: eseguibili dall'app, non da PUBLIC
--    5) un INSERT diretto di un movimento: permesso negato (42501)
--    6) un UPDATE diretto di un atto di sistemazione: permesso negato (42501)
--    7) un DELETE diretto di una riga della matrice: permesso negato (42501)
--    8) un DELETE diretto di una distinta: permesso negato (42501)
--    9) un UPDATE diretto di un centro: permesso negato (42501)
--   10) il building block senza chiamanti non c'e' piu'
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- Esegue un'istruzione e ne restituisce lo SQLSTATE, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

CREATE TEMP TABLE tmp_chiuse (nome text);
INSERT INTO tmp_chiuse VALUES
    ('pagamenti.vendite_movimenti'), ('pagamenti.sistemazioni'),
    ('pagamenti.transizioni_stati_contabile'), ('pagamenti.transizioni_stati_contabile_riga'),
    ('pagamenti.vendite_contabili_stati'), ('pagamenti.vendite_contabili_righe_stati'),
    ('pagamenti.centri_riscossione'), ('pagamenti.sepa_mandati');

SELECT is(
    (SELECT array_agg(nome ORDER BY nome) FROM tmp_chiuse
      WHERE NOT has_table_privilege('zeroerp_app', nome, 'SELECT')),
    NULL,
    '1) l''app legge le otto tabelle chiuse');

SELECT is(
    (SELECT array_agg(nome ORDER BY nome) FROM tmp_chiuse
      WHERE has_table_privilege('zeroerp_app', nome, 'INSERT')
         OR has_table_privilege('zeroerp_app', nome, 'UPDATE')
         OR has_table_privilege('zeroerp_app', nome, 'DELETE')
         OR has_any_column_privilege('zeroerp_app', nome, 'INSERT')
         OR has_any_column_privilege('zeroerp_app', nome, 'UPDATE')),
    NULL,
    '2) l''app non inserisce, non aggiorna e non cancella nessuna delle otto, nemmeno una colonna');

SELECT is(
    format('%s|%s|%s|%s',
           has_table_privilege('zeroerp_app', 'pagamenti.vendite_contabili', 'SELECT'),
           has_table_privilege('zeroerp_app', 'pagamenti.vendite_contabili', 'INSERT'),
           has_table_privilege('zeroerp_app', 'pagamenti.vendite_contabili', 'UPDATE'),
           has_table_privilege('zeroerp_app', 'pagamenti.vendite_contabili', 'DELETE')),
    't|t|t|f',
    '3) sulla distinta l''app legge, inserisce e aggiorna, ma non cancella');

-- PUBLIC non ha un has_function_privilege: si legge l'ACL (voce con grantee 0).
SELECT is(
    (SELECT array_agg(p.proname ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('pagamenti.fn_posta_contabile'::regproc,
                      'pagamenti.fn_conferma_sistemazione'::regproc,
                      'pagamenti.fn_crea_sistemazione'::regproc)
        AND (NOT has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
             OR p.proacl IS NULL
             OR EXISTS (SELECT 1 FROM aclexplode(p.proacl) a
                         WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE'))),
    NULL,
    '4) i tre verbi: eseguibili dall''app, non da PUBLIC');

SELECT is(
    pg_temp.sqlstate('INSERT INTO pagamenti.vendite_movimenti (contabile_riga_id) SELECT 1 WHERE false'),
    '42501',
    '5) un INSERT diretto di un movimento: permesso negato');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.sistemazioni SET motivo = motivo WHERE false'),
    '42501',
    '6) un UPDATE diretto di un atto di sistemazione: permesso negato');

SELECT is(
    pg_temp.sqlstate('DELETE FROM pagamenti.transizioni_stati_contabile_riga WHERE false'),
    '42501',
    '7) un DELETE diretto di una riga della matrice: permesso negato');

SELECT is(
    pg_temp.sqlstate('DELETE FROM pagamenti.vendite_contabili WHERE false'),
    '42501',
    '8) un DELETE diretto di una distinta: permesso negato');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.centri_riscossione SET descrizione = descrizione WHERE false'),
    '42501',
    '9) un UPDATE diretto di un centro: permesso negato');

SELECT is(
    to_regprocedure('script.fn_scope_ef_whitelist_via_contabile(integer, bigint)')::text,
    NULL,
    '10) il building block senza chiamanti non c''e'' piu''');

SELECT * FROM finish();
ROLLBACK;
