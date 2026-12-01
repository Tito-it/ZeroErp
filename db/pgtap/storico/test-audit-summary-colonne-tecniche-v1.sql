-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test scrive versioni direttamente in una tabella di storico,
--   che l'applicazione legge soltanto: la shadow la scrive solo il proprietario.
-- pgtap-contesto: escluso — discende dal marcatore qui sopra: le versioni si
--   scrivono direttamente nella tabella di storico, che solo il proprietario
--   scrive, e il diff le legge per id.
--
-- Test: il diff dell'audit esclude le colonne tecniche, e solo quelle
--   script.fn_audit_summary (20261129-53), script.fn_colonne_tecniche (20261129-49).
--   Brief: brief-db-storico-continuo-versioni-e-tabelle (blocco A1, D-C-3).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - fra due versioni della stessa riga, il diff non mostra le colonne che il
--     database riscrive a ogni salvataggio (data_update, user_update, tx_id);
--   - mostra data_insert e user_insert: sull'UPDATE nessun trigger le riscrive,
--     e un loro cambio e' un cambio vero.
--
-- Elenco test (plan 3):
--   1) due versioni diverse solo nelle colonne tecniche: «0 modifiche», diff vuoto
--   2) una versione che cambia anche user_insert: il diff e' user_insert, e solo lui
--   3) ... e porta il valore di prima e quello di dopo
--
-- Fixture: tre versioni di una riga inventata (id negativo, nessuna madre) in
--   storico.profili_accesso_aree, la tabella della sorgente d'audit
--   profili_accesso_aree. Il diff legge solo la tabella di storico: la madre
--   non serve, e una versione costruita a mano e' l'unico modo di avere due
--   versioni che differiscono in una colonna sola.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(3);

CREATE TEMP TABLE _v (k text PRIMARY KEY, id bigint);

WITH ins AS (
    INSERT INTO storico.profili_accesso_aree
           (profili_accesso_aree_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424242, 1,
            '{"id": -424242, "codice": "X", "user_insert": "anna", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-01T00:00:00+00:00", "user_update": "anna", "tx_id": "00000000-0000-0000-0000-000000000001"}'::jsonb,
            '2026-01-01 00:00:00+00', '2026-01-02 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'PRIMA', id FROM ins;

WITH ins AS (
    INSERT INTO storico.profili_accesso_aree
           (profili_accesso_aree_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424242, 2,
            '{"id": -424242, "codice": "X", "user_insert": "anna", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-02T00:00:00+00:00", "user_update": "bruno", "tx_id": "00000000-0000-0000-0000-000000000002"}'::jsonb,
            '2026-01-02 00:00:00+00', '2026-01-03 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'SOLO_TECNICHE', id FROM ins;

WITH ins AS (
    INSERT INTO storico.profili_accesso_aree
           (profili_accesso_aree_id, tipo_operazione, snapshot, valid_from, origine_schema)
    VALUES (-424242, 2,
            '{"id": -424242, "codice": "X", "user_insert": "carla", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-03T00:00:00+00:00", "user_update": "carla", "tx_id": "00000000-0000-0000-0000-000000000003"}'::jsonb,
            '2026-01-03 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'AUTORE', id FROM ins;

SELECT is(
    script.fn_audit_summary('profili_accesso_aree', (SELECT id FROM _v WHERE k = 'SOLO_TECNICHE')),
    '{"summary": "0 modifiche", "diff": []}'::jsonb,
    '1) due versioni diverse solo nelle colonne tecniche: «0 modifiche», diff vuoto'
);

SELECT is(
    (SELECT string_agg(e ->> 'field', ',' ORDER BY e ->> 'field')
       FROM jsonb_array_elements(
                script.fn_audit_summary('profili_accesso_aree', (SELECT id FROM _v WHERE k = 'AUTORE')) -> 'diff') e),
    'user_insert',
    '2) una versione che cambia anche user_insert: il diff e'' user_insert, e solo lui (le tecniche restano fuori)'
);

SELECT is(
    (SELECT e - 'field'
       FROM jsonb_array_elements(
                script.fn_audit_summary('profili_accesso_aree', (SELECT id FROM _v WHERE k = 'AUTORE')) -> 'diff') e),
    '{"old": "anna", "new": "carla"}'::jsonb,
    '3) ... e porta il valore di prima e quello di dopo'
);

SELECT * FROM finish();
ROLLBACK;
