-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Il codice di uno step (pratiche.template_flussi.codice) e la chiave di un
-- handler (pratiche.handler_flussi.handler_key) non si cambiano: il programma
-- cerca quelle righe per un valore fisso. Lo dicono due lock di colonna del
-- registro dbops.automation_lock_columns, montati dal runner.
--   Brief: brief-db-seed-per-id-e-righe-nate-dal-pannello §5-quinquies (Q-3, R-2).
--   ChangeSet 90_end/20261228-20; righe nel CSV di 80_data.
--
-- Elenco test (plan 10):
--   1) i due lock sono vivi, col loro codice (dbops.vw_non_editable_fields)
--   2) preset: cambiare il codice di uno step si rifiuta
--   3) preset: un salvataggio che rimanda lo stesso codice passa
--   4) preset: lo stesso codice in minuscolo non e' un cambio
--   5) la bozza dell'azienda ha lo step (la fixture non e' a vuoto)
--   6) bozza: cambiare il codice si rifiuta
--   7) bozza: un salvataggio che rimanda lo stesso codice passa
--   8) edizione pubblicata: parla ancora il guard dell'edizione, non il lucchetto
--   9) handler: cambiare la chiave si rifiuta
--  10) handler: spegnerlo rimandando la stessa chiave passa (il ritiro resta possibile)
--
-- Scopo: tipo, step, bozza e handler si COSTRUISCONO; il test non legge le righe
-- di oggi. Si asserisce il CODICE del rifiuto, non un P0001 qualsiasi.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- Fixture: un tipo nuovo (il suo preset nasce con lui), uno step, un handler
-- ============================================================
INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
VALUES ('TEST_LOCK_STEP', 'TEST_LOCK_STEP', 'Codice dello step fermo', true);

CREATE TEMP TABLE _preset AS
SELECT w.id, w.tipo_prestazione_id
  FROM pratiche.workflow_definizioni w
  JOIN pratiche.tipi_prestazione t ON t.id = w.tipo_prestazione_id
 WHERE t.codice_interno = 'TEST_LOCK_STEP'
   AND w.emittente_fiscale_id IS NULL;

INSERT INTO pratiche.template_flussi
       (tipo_prestazione_id, codice, descrizione, sequenza, obbligatorio, attivo, definizione_id)
SELECT p.tipo_prestazione_id, 'LOCK_A', 'Step A', 10, true, true, p.id
  FROM _preset p;

INSERT INTO pratiche.handler_flussi (handler_key, codice, descrizione, attivo)
VALUES ('test.lock_handler', 'TEST_LOCK_HANDLER', 'Handler di prova', true);

-- ============================================================
-- 1) I lock sono vivi
-- ============================================================
SELECT is(
    (SELECT array_agg(v.target_table || '.' || v.column_name || '=' || v.error_code
                      ORDER BY v.target_table COLLATE "C")
       FROM dbops.vw_non_editable_fields v
      WHERE v.target_schema = 'pratiche'
        AND (v.target_table, v.column_name) IN (('template_flussi', 'codice'),
                                                ('handler_flussi', 'handler_key'))),
    ARRAY['handler_flussi.handler_key=E_CODICE_NON_MODIFICABILE',
          'template_flussi.codice=E_CODICE_NON_MODIFICABILE'],
    '1) i due lock sono vivi, col loro codice');

-- ============================================================
-- 2-4) Lo step del preset
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'LOCK_B'
           WHERE codice = 'LOCK_A' AND definizione_id = (SELECT id FROM _preset)$$),
    'E_CODICE_NON_MODIFICABILE',
    '2) preset: cambiare il codice di uno step si rifiuta');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'LOCK_A', descrizione = 'Step A, corretto', sequenza = 20
           WHERE codice = 'LOCK_A' AND definizione_id = (SELECT id FROM _preset)$$),
    NULL,
    '3) preset: un salvataggio che rimanda lo stesso codice passa');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'lock_a'
           WHERE codice = 'LOCK_A' AND definizione_id = (SELECT id FROM _preset)$$),
    NULL,
    '4) preset: lo stesso codice in minuscolo non e'' un cambio');

-- ============================================================
-- 5-7) Lo step della bozza di un'azienda
-- ============================================================
CREATE TEMP TABLE _bozza AS
SELECT pratiche.fn_fork_definizione(p.id, script.fn_pgtap_emittente_operatore()) AS id
  FROM _preset p;

SELECT is(
    (SELECT w.stato || '/' || t.codice
       FROM _bozza b
       JOIN pratiche.workflow_definizioni w ON w.id = b.id
       JOIN pratiche.template_flussi t ON t.definizione_id = b.id),
    'BOZZA/LOCK_A',
    '5) la bozza dell''azienda ha lo step copiato dal preset');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'LOCK_B'
           WHERE definizione_id = (SELECT id FROM _bozza)$$),
    'E_CODICE_NON_MODIFICABILE',
    '6) bozza: cambiare il codice di uno step si rifiuta');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'LOCK_A', sequenza = 30
           WHERE definizione_id = (SELECT id FROM _bozza)$$),
    NULL,
    '7) bozza: un salvataggio che rimanda lo stesso codice passa');

-- ============================================================
-- 8) L'edizione pubblicata: la frase resta quella dell'edizione
-- ============================================================
DO $pub$ BEGIN PERFORM pratiche.fn_pubblica_definizione((SELECT id FROM _bozza)); END $pub$;

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.template_flussi SET codice = 'LOCK_B'
           WHERE definizione_id = (SELECT id FROM _bozza)$$),
    'E_TEMPLATE_DEFINIZIONE_CONGELATA',
    '8) edizione pubblicata: parla il guard dell''edizione, prima del lucchetto');

-- ============================================================
-- 9-10) La chiave dell'handler
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.handler_flussi SET handler_key = 'test.altro_handler'
           WHERE codice = 'TEST_LOCK_HANDLER'$$),
    'E_CODICE_NON_MODIFICABILE',
    '9) handler: cambiare la chiave si rifiuta');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE pratiche.handler_flussi SET handler_key = 'test.lock_handler', attivo = false
           WHERE codice = 'TEST_LOCK_HANDLER'$$),
    NULL,
    '10) handler: spegnerlo rimandando la stessa chiave passa');

SELECT * FROM finish();
ROLLBACK;
