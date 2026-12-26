-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test scrive versioni direttamente in una tabella di storico,
--   che l'applicazione legge soltanto: la shadow la scrive solo il proprietario.
-- pgtap-contesto: escluso — discende dal marcatore qui sopra: le versioni si
--   scrivono direttamente nella tabella di storico, e si leggono per id.
--
-- Test: due madri omonime nella stessa shadow non si scambiano le versioni
--   script.fn_get_snapshot_as_of (20261221-14), script.fn_get_record_id_as_of
--   (20261221-15), script.fn_audit_summary (20261221-16).
--   Brief: brief-db-revisione-script §4.2 (G-1, G-2, Q-S-9).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - acquisti.ddt e vendite.ddt scrivono in storico.ddt, e due documenti
--     possono avere lo stesso id: la versione a una data e' quella dello schema
--     chiesto, qualunque delle due sia la piu' recente;
--   - la versione precedente, nel diff dell'audit, e' della stessa riga dello
--     stesso schema: quella dell'omonima non entra.
--
-- Elenco test (plan 8):
--   1) snapshot, schema vendite: la bolla di vendita
--   2) snapshot, schema acquisti: la bolla d'acquisto
--   3) id della versione, vendite e acquisti
--   4) uno schema senza versioni: nessun id
--   5) diff: la precedente e' quella di vendita, non quella d'acquisto in mezzo
--   6) diff della prima versione d'acquisto: nessuna precedente, non quella di vendita
--   7) una colonna che la shadow non ha: la frase nomina schema e tabella di storico
--   8) ... e lo stesso dallo snapshot
--
-- Fixture: versioni di un id negativo (nessuna madre viva) in storico.ddt, e una
--   sorgente d'audit di prova. La versione d'acquisto cade in mezzo alle due di
--   vendita, ed e' la piu' recente al momento letto dal test 1.
-- ------------------------------------------------------------

BEGIN;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

CREATE TEMP TABLE _v (k text PRIMARY KEY, id bigint);

WITH ins AS (
    INSERT INTO storico.ddt (ddt_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424250, 1, '{"numero": "V-1", "note": "prima"}'::jsonb,
            '2026-01-01 00:00:00+00', '2026-01-10 00:00:00+00', 'vendite')
    RETURNING id)
INSERT INTO _v SELECT 'V1', id FROM ins;
WITH ins AS (
    INSERT INTO storico.ddt (ddt_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424250, 1, '{"numero": "A-1", "note": "acquisto"}'::jsonb,
            '2026-01-05 00:00:00+00', NULL, 'acquisti')
    RETURNING id)
INSERT INTO _v SELECT 'A1', id FROM ins;
WITH ins AS (
    INSERT INTO storico.ddt (ddt_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424250, 2, '{"numero": "V-1", "note": "dopo"}'::jsonb,
            '2026-01-10 00:00:00+00', NULL, 'vendite')
    RETURNING id)
INSERT INTO _v SELECT 'V2', id FROM ins;

SELECT is(
    script.fn_get_snapshot_as_of('vendite', 'ddt', '-424250', 'ddt_id', '2026-01-07 00:00:00+00') ->> 'numero',
    'V-1',
    '1) schema vendite: la bolla di vendita, anche se quella d''acquisto e'' piu'' recente');
SELECT is(
    script.fn_get_snapshot_as_of('acquisti', 'ddt', '-424250', 'ddt_id', '2026-01-12 00:00:00+00') ->> 'numero',
    'A-1',
    '2) schema acquisti: la bolla d''acquisto, anche se quella di vendita e'' piu'' recente');

SELECT is(
    script.fn_get_record_id_as_of('vendite', 'ddt', '-424250', 'ddt_id', '2026-01-07 00:00:00+00')
    || '|' || script.fn_get_record_id_as_of('acquisti', 'ddt', '-424250', 'ddt_id', '2026-01-12 00:00:00+00'),
    (SELECT (SELECT id FROM _v WHERE k = 'V1') || '|' || (SELECT id FROM _v WHERE k = 'A1')),
    '3) l''id della versione e'' quello dello schema chiesto');
SELECT is(
    script.fn_get_record_id_as_of('magazzino', 'ddt', '-424250', 'ddt_id', '2026-01-12 00:00:00+00'),
    NULL::text,
    '4) uno schema che non ha versioni di quella riga: nessun id');

-- La sorgente d'audit di prova: storico.ddt non ne ha una a catalogo.
INSERT INTO dbops.audit_sources (code, storico_table, storico_pk_col, label_key, area_funzionale)
VALUES ('pgtap_ddt', 'storico.ddt', 'ddt_id', 'pgtap', 'vendite');

SELECT is(
    (SELECT string_agg(format('%s:%s>%s', e ->> 'field', e ->> 'old', e ->> 'new'), ',' ORDER BY e ->> 'field')
       FROM jsonb_array_elements(
                script.fn_audit_summary('pgtap_ddt', (SELECT id FROM _v WHERE k = 'V2')) -> 'diff') e),
    'note:prima>dopo',
    '5) la precedente e'' la versione di vendita: cambia la nota, non il numero');
SELECT is(
    (SELECT string_agg(format('%s:%s', e ->> 'field', COALESCE(e ->> 'old', 'vuoto')), ',' ORDER BY e ->> 'field')
       FROM jsonb_array_elements(
                script.fn_audit_summary('pgtap_ddt', (SELECT id FROM _v WHERE k = 'A1')) -> 'diff') e),
    'note:vuoto,numero:vuoto',
    '6) la prima versione d''acquisto non ha una precedente: quella di vendita non conta');

SELECT throws_like(
    $$ SELECT script.fn_get_record_id_as_of('vendite', 'ddt', '-424250', 'colonna_che_non_c_e', now()) $$,
    '%nella tabella storico.ddt%',
    '7) una colonna che la shadow non ha: la frase nomina la tabella di storico');
SELECT throws_like(
    $$ SELECT script.fn_get_snapshot_as_of('vendite', 'ddt', '-424250', 'colonna_che_non_c_e', now()) $$,
    '%nella tabella storico.ddt%',
    '8) ... e lo stesso dallo snapshot: non la tabella della madre, che c''e''');

SELECT * FROM finish();
ROLLBACK;
