-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: i presidi della registrazione — la riga con movimento ha il suo
--       movimento, il movimento non cambia, le colonne del ripensamento e
--       dell'esito le scrivono i verbi, la distinta si chiude solo registrandola,
--       e il denaro da attribuire resta nel perimetro della sua azienda
-- ChangeSet: 20_code/pagamenti/20261214-04 (chiusura) · -08 (riga con movimento) ·
--            -09 (colonne del verbo) · -11 (il movimento dalla riga) · -12 (movimento
--            immutabile) · -13 (perimetro del movimento senza fattura) ·
--            00_schema/pagamenti/20261214-03 (i CHECK del movimento da attribuire)
-- Brief: brief-db-revisione-pagamenti §14.9 (giro 2b)
--
-- Elenco test (plan 14):
--    1) la distinta registrata: un movimento per la abbinata e uno per la sospesa
--    2) ⛔ una riga che entra in POSTATA senza movimento: E_RIGA_CONTABILE_SENZA_MOVIMENTO
--    3) ⛔ una riga che NASCE POSTATA: stesso codice (il movimento non puo' esserci)
--    4) ⛔ un movimento che cambia importo: E_MOVIMENTO_IMMUTABILE
--    5) ⛔ un movimento che si cancella: E_MOVIMENTO_IMMUTABILE, anche per il proprietario
--    6) un UPDATE che non cambia niente passa (la riscrittura identica non e' un cambio)
--    7) ⛔ un movimento senza fattura e senza riga: CHECK (23514)
--    8) ⛔ un movimento per una riga senza fattura che non si registra da attribuire
--       (una scartata): E_RIGA_CONTABILE_SENZA_ABBINAMENTO
--    9) ⛔ un movimento che non porta l'importo della riga: E_MOVIMENTO_RIFERIMENTO_INCOERENTE
--   10) ⛔ la colonna del ripensamento su una riga che c'e': E_RIGA_CONTABILE_COLONNA_DEL_VERBO
--   11) ⛔ l'esito dello scarto scritto alla nascita della riga: stesso codice
--   12) ⛔ l'esito dello scarto su una riga che non e' scartata: stesso codice
--   13) ⛔ la distinta portata a CHIUSA senza registrarla: E_CONTABILE_CHIUSURA_SENZA_CONFERMA
--   14) ⭐ il movimento da attribuire di A: B non lo vede (la policy passa dalla distinta)
--
-- Scopo:
--  - S-C1: «la riga POSTATA ha il suo movimento» e' una regola della tabella, non
--    una promessa del verbo (2-3); il movimento e' un fatto e non si cambia (4-6);
--  - il movimento da attribuire nasce solo da una riga, e solo da una riga il cui
--    stato d'arrivo non pretende la fattura (7-9);
--  - le colonne che solo i verbi scrivono (10-12) e la chiusura (13);
--  - la policy dei movimenti senza fattura (14).
--
-- ⚠️ Gira come l'applicazione (runner di default). 10-12 hanno lo stesso esito da
--   proprietario: il caso scelto e' rifiutato anche a lui (la colonna del
--   ripensamento non cambia mai; l'esito non nasce con la riga; l'esito non va
--   su una riga che non e' scartata). I movimenti si scrivono dalle fixture
--   dbops.fn_pgtap_scrivi_pagamenti e dbops.fn_pgtap_cancella_pagamenti: l'app li
--   legge soltanto.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ LE AZIENDE SI COSTRUISCONO: A registra, B prova il perimetro.
CREATE TEMP TABLE _mondi AS
SELECT 'A'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione, nel contesto di A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'registra_distinta');
END $az$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('presidi registrazione') c;

CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                       AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                      AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                              AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                           AS valuta_id,
       m.soggetto_ruolo_id                                                          AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
         ORDER BY c.id LIMIT 1)                                                     AS centro_banca_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                 AS stato_abbinata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'POSTATA' ORDER BY s.id LIMIT 1)                  AS stato_postata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SOSPESA' ORDER BY s.id LIMIT 1)                  AS stato_sospesa_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                 AS stato_scartata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'CHIUSA' ORDER BY s.id LIMIT 1)                   AS stato_chiusa_id
  FROM _mondi m
 WHERE m.lato = 'A';

CREATE TEMP TABLE tmp_fattura AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, 500.00,
         jsonb_build_object('test_scope', 'pgtap_registrazione_presidi')
    FROM tmp_refs r
  RETURNING id
)
SELECT * FROM ins;

-- R: registrata (RA abbinata 100, RS sospesa 30). V: validata, non registrata
-- (VA abbinata 40, VX scartata 5). Z: in bozza, vuota (le righe nuove).
CREATE TEMP TABLE tmp_distinte AS
SELECT v.et, dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - v.giorni,
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_registrazione_presidi'),
    p_origine               => 'MANUALE') AS id
  FROM (VALUES ('R', 0), ('V', 1), ('Z', 2)) v(et, giorni);

CREATE TEMP TABLE tmp_righe AS
WITH ins AS (
  SELECT nata.id, nata.meta ->> 'et' AS et
    FROM tmp_refs r,
         (VALUES ('RA', 'R', 'ABB', 100.00),
                 ('RS', 'R', 'SOS',  30.00),
                 ('VA', 'V', 'ABB',  40.00),
                 ('VX', 'V', 'SCA',   5.00)) v(et, dist, stato, importo)
   CROSS JOIN LATERAL jsonb_populate_record(
          NULL::pagamenti.vendite_contabili_righe,
          dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
      'contabile_id', (SELECT id FROM tmp_distinte WHERE et = v.dist),
      'riferimento_ente', 'PGTAP_PRE_' || v.et,
      'data_pagamento', script.fn_data_operativa(),
      'data_valuta', script.fn_data_operativa(),
      'importo', v.importo,
      'fattura_id', CASE WHEN v.stato = 'ABB' THEN (SELECT id FROM tmp_fattura) END,
      'billing_account_id', CASE WHEN v.stato = 'ABB' THEN r.billing_account_id END,
      'stato_id', CASE v.stato WHEN 'ABB' THEN r.stato_abbinata_id
      WHEN 'SOS' THEN r.stato_sospesa_id
      ELSE r.stato_scartata_id END,
      'motivo_sospeso', CASE WHEN v.stato <> 'ABB' THEN 'da capire' END,
      'meta', jsonb_build_object('test_scope', 'pgtap_registrazione_presidi', 'et', v.et)))) nata
)
SELECT * FROM ins;

DO $vd$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM tmp_distinte WHERE et = 'R'), 'VALIDATA');
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM tmp_distinte WHERE et = 'V'), 'VALIDATA');
END $vd$;

CREATE TEMP TABLE tmp_registrazione AS
SELECT * FROM dbops.fn_pgtap_registra_distinta((SELECT id FROM tmp_distinte WHERE et = 'R'));

CREATE TEMP TABLE tmp_movimenti AS
SELECT t.et, m.id
  FROM tmp_righe t
  JOIN pagamenti.vendite_movimenti m ON m.contabile_riga_id = t.id;

-- ============================================================
-- 1-3 La riga con movimento ha il suo movimento
-- ============================================================
SELECT is((SELECT string_agg(et, ',' ORDER BY et) FROM tmp_movimenti), 'RA,RS',
  '1) la distinta registrata: un movimento per la abbinata e uno per la sospesa');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('stato_id', %s), jsonb_build_object('id', %s))$q$,
          (SELECT stato_postata_id FROM tmp_refs), (SELECT id FROM tmp_righe WHERE et = 'VA'))),
  'E_RIGA_CONTABILE_SENZA_MOVIMENTO',
  '2) una riga che entra in POSTATA senza il suo movimento');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
              'contabile_id', %s,
              'riferimento_ente', 'PGTAP_PRE_NUOVA',
              'data_pagamento', script.fn_data_operativa(),
              'importo', 1.00,
              'fattura_id', %s,
              'billing_account_id', %s,
              'stato_id', %s,
              'meta', jsonb_build_object('test_scope', 'pgtap_registrazione_presidi')))$q$,
          (SELECT id FROM tmp_distinte WHERE et = 'Z'), (SELECT id FROM tmp_fattura),
          (SELECT billing_account_id FROM tmp_refs), (SELECT stato_postata_id FROM tmp_refs))),
  'E_RIGA_CONTABILE_SENZA_MOVIMENTO',
  '3) una riga che nasce POSTATA: il movimento non puo'' esserci ancora');

-- ============================================================
-- 4-6 Il movimento non cambia
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('importo', 99.00), jsonb_build_object('id', %s))$q$,
          (SELECT id FROM tmp_movimenti WHERE et = 'RA'))),
  'E_MOVIMENTO_IMMUTABILE',
  '4) un movimento che cambia importo');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_cancella_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('id', %s))$q$,
          (SELECT id FROM tmp_movimenti WHERE et = 'RA'))),
  'E_MOVIMENTO_IMMUTABILE',
  '5) un movimento che si cancella, anche dalla fixture del proprietario');

SELECT lives_ok(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('importo', 100.00), jsonb_build_object('id', %s))$q$,
          (SELECT id FROM tmp_movimenti WHERE et = 'RA')),
  '6) un UPDATE che non cambia niente passa');

-- ============================================================
-- 7-9 Il movimento da attribuire nasce da una riga
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('importo', 3.00,
                                  'data_effettiva', script.fn_data_operativa(),
                                  'data_registrazione', script.fn_data_operativa()))$q$),
  'chk_vendite_movimenti_da_attribuire_da_riga',
  '7) un movimento senza fattura e senza riga: il CHECK lo rifiuta');

-- VX e' SCARTATA: senza fattura, e alla registrazione non diventa denaro da
-- attribuire. ⚠️ Non una abbinata: la sua fattura il trigger la copia dalla riga.
SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('importo', 5.00, 'contabile_riga_id', %s,
                                  'data_effettiva', script.fn_data_operativa(),
                                  'data_registrazione', script.fn_data_operativa()))$q$,
          (SELECT id FROM tmp_righe WHERE et = 'VX'))),
  'E_RIGA_CONTABILE_SENZA_ABBINAMENTO',
  '8) un movimento per una riga senza fattura che non si registra da attribuire');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
               jsonb_build_object('importo', 41.00, 'contabile_riga_id', %s,
                                  'fattura_id', %s, 'billing_account_id', %s,
                                  'data_effettiva', script.fn_data_operativa(),
                                  'data_registrazione', script.fn_data_operativa()))$q$,
          (SELECT id FROM tmp_righe WHERE et = 'VA'), (SELECT id FROM tmp_fattura),
          (SELECT billing_account_id FROM tmp_refs))),
  'E_MOVIMENTO_RIFERIMENTO_INCOERENTE',
  '9) un movimento che non porta l''importo della riga');

-- ============================================================
-- 10-12 Le colonne del verbo
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('ripensa_riga_id', %s), jsonb_build_object('id', %s))$q$,
          (SELECT id FROM tmp_righe WHERE et = 'VX'), (SELECT id FROM tmp_righe WHERE et = 'VA'))),
  'E_RIGA_CONTABILE_COLONNA_DEL_VERBO',
  '10) la colonna del ripensamento su una riga che c''e'': la scrive solo il ripensamento, alla nascita');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
              'contabile_id', %s,
              'riferimento_ente', 'PGTAP_PRE_ESITO',
              'data_pagamento', script.fn_data_operativa(),
              'importo', 2.00,
              'stato_id', %s,
              'motivo_sospeso', 'non nostro',
              'esito_scarto', 'RESTITUITA',
              'meta', jsonb_build_object('test_scope', 'pgtap_registrazione_presidi')))$q$,
          (SELECT id FROM tmp_distinte WHERE et = 'V'), (SELECT stato_scartata_id FROM tmp_refs))),
  'E_RIGA_CONTABILE_COLONNA_DEL_VERBO',
  '11) l''esito dello scarto non nasce con la riga');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('esito_scarto', 'SPIEGATA'), jsonb_build_object('id', %s))$q$,
          (SELECT id FROM tmp_righe WHERE et = 'VA'))),
  'E_RIGA_CONTABILE_COLONNA_DEL_VERBO',
  '12) l''esito dello scarto su una riga che non e'' scartata');

-- ============================================================
-- 13 La chiusura passa dalla registrazione
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
               jsonb_build_object('stato_id', %s), jsonb_build_object('id', %s))$q$,
          (SELECT stato_chiusa_id FROM tmp_refs), (SELECT id FROM tmp_distinte WHERE et = 'V'))),
  'E_CONTABILE_CHIUSURA_SENZA_CONFERMA',
  '13) la distinta portata a CHIUSA senza registrarla');

-- ============================================================
-- 14 Il perimetro del denaro da attribuire
-- ============================================================
DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctxb$;

SELECT is(
  (SELECT count(*)::integer FROM pagamenti.vendite_movimenti m
    WHERE m.id = (SELECT id FROM tmp_movimenti WHERE et = 'RS')),
  0,
  '14) il movimento da attribuire di A: B non lo vede');

SELECT * FROM finish();
ROLLBACK;
