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
-- Test: il diff dell'audit esclude anche le colonne generate della madre
--   script.fn_audit_summary (20261201-66), script.fn_colonne_fuori_confronto (20261201-53).
--   Brief: brief-db-guard-confronto-riga-colonne-generate (Q-1 a).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - fra due versioni della stessa riga il diff non mostra le colonne generate
--     della madre: una versione scritta da un trigger BEFORE le porta vuote,
--     una scritta AFTER calcolate, e non e' un cambio;
--   - mostra la colonna da cui la generata deriva, quando cambia;
--   - la madre si legge dalla versione (origine_schema): una madre che non
--     esiste da' le sole tecniche, e la generata torna nel diff.
--
-- Elenco test (plan 5):
--   0) precondizione di struttura: la madre ha la generata validita
--   1) due versioni diverse solo nella generata (vuota, poi calcolata): «0 modifiche»
--   2) una versione che cambia valido_dal (e quindi la generata): il diff e' valido_dal, e solo lui
--   3) ... e porta il valore di prima e quello di dopo
--   4) con una madre che non esiste (origine_schema di nessuno schema) la generata torna nel diff
--
-- Fixture: versioni di una riga inventata (id negativo, nessuna madre viva) in
--   storico.user_override_aree, la tabella della sorgente d'audit
--   user_override_aree. La madre config.user_override_aree ha la colonna generata
--   validita: e' una domanda sulla struttura, letta qui sotto dal catalogo, e il
--   test 0 la presidia (se la madre la perdesse, il test smetterebbe di provare).
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- 0) Precondizione di struttura: la madre ha la generata validita.
SELECT ok(
    EXISTS (SELECT 1 FROM pg_attribute a
             WHERE a.attrelid = 'config.user_override_aree'::regclass
               AND a.attname = 'validita' AND a.attgenerated <> '' AND NOT a.attisdropped),
    '0) precondizione: config.user_override_aree ha la colonna generata validita'
);

CREATE TEMP TABLE _v (k text PRIMARY KEY, id bigint);

-- Versione scritta da un trigger BEFORE: validita vuota.
WITH ins AS (
    INSERT INTO storico.user_override_aree
           (user_override_aree_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424243, 1,
            '{"id": -424243, "area_id": 1, "livello": "LETTURA", "valido_dal": "2026-01-01", "valido_al": null,
              "validita": null, "user_insert": "anna", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-01T00:00:00+00:00", "user_update": "anna", "tx_id": "00000000-0000-0000-0000-000000000001"}'::jsonb,
            '2026-01-01 00:00:00+00', '2026-01-02 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'BEFORE', id FROM ins;

-- La stessa riga scritta AFTER: validita calcolata, il resto uguale.
WITH ins AS (
    INSERT INTO storico.user_override_aree
           (user_override_aree_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424243, 2,
            '{"id": -424243, "area_id": 1, "livello": "LETTURA", "valido_dal": "2026-01-01", "valido_al": null,
              "validita": "[2026-01-01,)", "user_insert": "anna", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-02T00:00:00+00:00", "user_update": "bruno", "tx_id": "00000000-0000-0000-0000-000000000002"}'::jsonb,
            '2026-01-02 00:00:00+00', '2026-01-03 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'AFTER', id FROM ins;

-- Un cambio vero: valido_dal, e con lui la generata.
WITH ins AS (
    INSERT INTO storico.user_override_aree
           (user_override_aree_id, tipo_operazione, snapshot, valid_from, origine_schema)
    VALUES (-424243, 2,
            '{"id": -424243, "area_id": 1, "livello": "LETTURA", "valido_dal": "2026-02-01", "valido_al": null,
              "validita": "[2026-02-01,)", "user_insert": "anna", "data_insert": "2026-01-01T00:00:00+00:00",
              "data_update": "2026-01-03T00:00:00+00:00", "user_update": "carla", "tx_id": "00000000-0000-0000-0000-000000000003"}'::jsonb,
            '2026-01-03 00:00:00+00', 'config')
    RETURNING id)
INSERT INTO _v SELECT 'DAL', id FROM ins;

-- Due versioni di un'altra riga, attribuite a uno schema che non esiste: la
-- madre non si trova, e fuori dal confronto restano le sole tecniche.
WITH ins AS (
    INSERT INTO storico.user_override_aree
           (user_override_aree_id, tipo_operazione, snapshot, valid_from, valid_to, origine_schema)
    VALUES (-424244, 1,
            '{"id": -424244, "valido_dal": "2026-01-01", "validita": null}'::jsonb,
            '2026-01-01 00:00:00+00', '2026-01-02 00:00:00+00', 'pgtap_schema_che_non_esiste')
    RETURNING id)
INSERT INTO _v SELECT 'ORFANA_1', id FROM ins;

WITH ins AS (
    INSERT INTO storico.user_override_aree
           (user_override_aree_id, tipo_operazione, snapshot, valid_from, origine_schema)
    VALUES (-424244, 2,
            '{"id": -424244, "valido_dal": "2026-01-01", "validita": "[2026-01-01,)"}'::jsonb,
            '2026-01-02 00:00:00+00', 'pgtap_schema_che_non_esiste')
    RETURNING id)
INSERT INTO _v SELECT 'ORFANA_2', id FROM ins;

SELECT is(
    script.fn_audit_summary('user_override_aree', (SELECT id FROM _v WHERE k = 'AFTER')),
    '{"summary": "0 modifiche", "diff": []}'::jsonb,
    '1) due versioni diverse solo nella generata (vuota, poi calcolata): «0 modifiche», diff vuoto'
);

SELECT is(
    (SELECT string_agg(e ->> 'field', ',' ORDER BY e ->> 'field')
       FROM jsonb_array_elements(
                script.fn_audit_summary('user_override_aree', (SELECT id FROM _v WHERE k = 'DAL')) -> 'diff') e),
    'valido_dal',
    '2) una versione che cambia valido_dal: il diff e'' valido_dal, e solo lui (la generata resta fuori)'
);

SELECT is(
    (SELECT e - 'field'
       FROM jsonb_array_elements(
                script.fn_audit_summary('user_override_aree', (SELECT id FROM _v WHERE k = 'DAL')) -> 'diff') e),
    '{"old": "2026-01-01", "new": "2026-02-01"}'::jsonb,
    '3) ... e porta il valore di prima e quello di dopo'
);

SELECT is(
    (SELECT string_agg(e ->> 'field', ',' ORDER BY e ->> 'field')
       FROM jsonb_array_elements(
                script.fn_audit_summary('user_override_aree', (SELECT id FROM _v WHERE k = 'ORFANA_2')) -> 'diff') e),
    'validita',
    '4) con una madre che non esiste la generata torna nel diff: fuori restano le sole tecniche'
);

SELECT * FROM finish();
ROLLBACK;
