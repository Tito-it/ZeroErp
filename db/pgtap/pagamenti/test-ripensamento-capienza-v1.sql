-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: la capienza nel ripensamento — pagamenti.fn_get_ripensamento_fuori_capienza
--       e l'ordine degli storni in pagamenti.fn_ripensa_righe
-- Area: pagamenti
-- Brief: brief-db-revisione-pagamenti §14.20 (R-DB-3)
-- Oggetti: 20_code/pagamenti/20261214-56 (il nucleo con le ipotesi), -57 (la
--          regola della capienza), -58 (la lettura), -59 (gli storni prima)
--
-- Elenco test (plan 18):
--    1) la partenza: R1 e Q1 saldate, R2 libera
--    2) lo scambio di due incassi: la lettura non trova niente senza spazio
--    3) ⭐ ...e il verbo lo registra, senza forzature
--    4) ...e le due rate restano saldate, ciascuna dall'incasso dell'altra
--    5) ⭐ la lettura nomina TUTTE le destinazioni senza spazio: riga e posizione
--    6) ...coi numeri: residuo, importo e importo della rata
--    7) ⭐ una destinazione senza spazio occupa la rata: anche quella dopo ci sbatte
--    8) ⛔ il verbo, con lo stesso elenco, si ferma: E_RIGA_CONTABILE_CAPIENZA_SUPERATA
--    9) ⛔ forzandone una sola delle due il verbo si ferma ancora
--   10) ...e la lettura nomina quella che manca
--   11) ⭐ forzate tutte quelle nominate la lettura e' vuota, e il verbo passa
--   12) ⭐ la forzatura e' scritta solo sulle destinazioni nominate
--   13) una destinazione senza rata si misura sul documento, e occupa lo spazio che le si imputa
--   14) ⛔ una fattura di un'altra azienda non si racconta
--   15) ⛔ un elenco che non e' un elenco: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--   16) ⛔ B chiede della distinta di A: E_CONTABILE_NON_TROVATA
--   17) una rata di un'altra fattura si salta: non si nomina e non occupa spazio
--   18) ⛔ un importo mancante lo rifiuta il NOT NULL (23502), non la capienza forzabile
--
-- Scopo:
--  - ⭐ la lettura e il guard della rata rispondono UGUALE (2-3, 5-8, 9-11): chi
--    forza cio' che la lettura nomina passa al secondo tentativo;
--  - la forzatura e' una dichiarazione dell'operatore: non si scrive dove non e'
--    servita (12);
--  - lo scambio di due incassi fra due rate saldate si registra (3-4): con lo
--    storno scritto riga per riga la prima destinazione trovava la rata piena.
--
-- ⛔ IL MONDO SI COSTRUISCE: due aziende coi loro operatori, un cliente, due
--   fatture con le rate, una distinta MANUALE registrata dal verbo.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ LE AZIENDE SI COSTRUISCONO: A agisce, B prova il perimetro.
CREATE TEMP TABLE _mondi AS
SELECT 'A'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione, nel contesto di A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

-- Registrare, ripensare e chiudere una scartata chiedono registra_distinta.
DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'registra_distinta');
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'registra_distinta');
END $az$;

-- ⚠️ 3. VINCOLI DIFFERITI: senza, non verrebbero mai esercitati.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(18);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('ripensamento capienza') c;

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
         WHERE s.codice_interno = 'SOSPESA' ORDER BY s.id LIMIT 1)                  AS stato_sospesa_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                 AS stato_scartata_id
  FROM _mondi m
 WHERE m.lato = 'A';

-- Due fatture dello stesso cliente: F1 da 300, F2 da 200.
CREATE TEMP TABLE tmp_fatture AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, v.totale,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', v.et)
    FROM tmp_refs r, (VALUES ('F1', 300.00), ('F2', 200.00)) v(et, totale)
  RETURNING id, meta ->> 'et' AS et
)
SELECT * FROM ins;

-- F1 in due rate (R1 da 100, R2 da 200), F2 in una (Q1 da 200).
CREATE TEMP TABLE tmp_rate AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT (SELECT id FROM tmp_fatture WHERE et = v.fatt), v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', v.et)
    FROM (VALUES ('F1', 1, 100.00, 'R1'), ('F1', 2, 200.00, 'R2'), ('F2', 1, 200.00, 'Q1')) v(fatt, n, importo, et)
  RETURNING id, fattura_id, meta ->> 'et' AS et
)
SELECT * FROM ins;

-- La distinta di partenza: RA salda R1, RB salda Q1, RC e RD sono da attribuire.
CREATE TEMP TABLE tmp_d AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza'),
    p_origine               => 'MANUALE') AS id;

CREATE TEMP TABLE tmp_righe AS
WITH ins AS (
  SELECT nata.id, nata.meta ->> 'et' AS et
    FROM tmp_refs r
   CROSS JOIN (VALUES ('RA', 'R1', 100.00), ('RB', 'Q1', 200.00),
                      ('RC', NULL, 150.00), ('RD', NULL, 120.00)) v(et, rata, importo)
    LEFT JOIN tmp_rate s ON s.et = v.rata
   CROSS JOIN LATERAL jsonb_populate_record(
          NULL::pagamenti.vendite_contabili_righe,
          dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
      'contabile_id', (SELECT id FROM tmp_d),
      'riferimento_ente', 'PGTAP_CAP_' || v.et,
      'data_pagamento', script.fn_data_operativa(),
      'data_valuta', script.fn_data_operativa(),
      'importo', v.importo,
      'fattura_id', s.fattura_id,
      'billing_account_id', CASE WHEN s.id IS NOT NULL THEN r.billing_account_id END,
      'scadenza_id', s.id,
      'stato_id', CASE WHEN s.id IS NOT NULL THEN r.stato_abbinata_id ELSE r.stato_sospesa_id END,
      'motivo_sospeso', CASE WHEN s.id IS NULL THEN 'da capire' END,
      'meta', jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', v.et)))) nata
)
SELECT * FROM ins;

DO $vd$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM tmp_d), 'VALIDATA');
END $vd$;

CREATE TEMP TABLE tmp_registrazione AS
SELECT * FROM pagamenti.fn_posta_contabile((SELECT id FROM tmp_d), 2, 300.00, 2, 270.00);

-- Una destinazione sulla rata p_rata, e il ripensamento di una riga.
CREATE OR REPLACE FUNCTION pg_temp.dest(p_rata text, p_importo numeric, p_forzata boolean DEFAULT false)
RETURNS jsonb LANGUAGE sql AS $f$
  SELECT jsonb_build_object('tipo', 'FATTURA', 'importo', p_importo, 'fattura_id', s.fattura_id,
                            'scadenza_id', s.id, 'forzata', p_forzata)
    FROM tmp_rate s WHERE s.et = p_rata;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.riga(p_et text, VARIADIC p_dest jsonb[]) RETURNS jsonb LANGUAGE sql AS $f$
  SELECT jsonb_build_object('contabile_riga_id', t.id, 'destinazioni', to_jsonb(p_dest))
    FROM tmp_righe t WHERE t.et = p_et;
$f$;

-- Il verdetto della lettura: riga/posizione, nell'ordine in cui esce.
CREATE OR REPLACE FUNCTION pg_temp.fuori(p_ripensamenti jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(t.et || '/' || c.posizione, ',' ORDER BY c.ordine)
    FROM pagamenti.fn_get_ripensamento_fuori_capienza((SELECT id FROM tmp_d), p_ripensamenti)
         WITH ORDINALITY AS c(contabile_riga_id, posizione, fattura_id, scadenza_id, numero_rata,
                              data_scadenza, residuo, importo, importo_rata, ordine)
    JOIN tmp_righe t ON t.id = c.contabile_riga_id;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.ripensa(p_ripensamenti jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT * FROM pagamenti.fn_ripensa_righe(%s, %L::jsonb, %L)',
                (SELECT id FROM tmp_d), p_ripensamenti, 'pgtap capienza');
$f$;

-- L'errore del verbo come codice (il canale CONSTRAINT).
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text LANGUAGE plpgsql AS $f$
DECLARE v_codice text;
BEGIN
  EXECUTE p_sql;
  RETURN 'PASSA';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
  RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE || ' ' || SQLERRM);
END;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.saldi() RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(s.et || '=' || r.saldo::numeric(18,2), ',' ORDER BY s.et)
    FROM tmp_rate s
    JOIN pagamenti.fn_get_saldi_rate(ARRAY(SELECT id FROM tmp_rate)) r ON r.scadenza_id = s.id;
$f$;

-- ============================================================
-- 1-4 Lo scambio di due incassi
-- ============================================================
SELECT is(pg_temp.saldi(), 'Q1=0.00,R1=0.00,R2=200.00',
  '1) la partenza: R1 e Q1 saldate, R2 libera');

-- RA (100) va su Q1; RB (200) va per 100 su R1 e per 100 resta su Q1.
CREATE TEMP TABLE tmp_scambio AS
SELECT jsonb_build_array(
         pg_temp.riga('RA', pg_temp.dest('Q1', 100.00)),
         pg_temp.riga('RB', pg_temp.dest('R1', 100.00), pg_temp.dest('Q1', 100.00))) AS r;

SELECT is(pg_temp.fuori((SELECT r FROM tmp_scambio)), NULL,
  '2) lo scambio di due incassi: la lettura non trova niente senza spazio');

SELECT is(pg_temp.codice(pg_temp.ripensa((SELECT r FROM tmp_scambio))), 'PASSA',
  '3) ...e il verbo lo registra, senza forzature');

SELECT is(pg_temp.saldi(), 'Q1=0.00,R1=0.00,R2=200.00',
  '4) ...e le due rate restano saldate, ciascuna dall''incasso dell''altra');

-- ============================================================
-- 5-12 Le destinazioni senza spazio
-- ============================================================
-- R2 ha 200. RC: 100 su R2, 10 da attribuire, 40 su R1 (piena). RD: 100 su R2
-- (la riempie), 20 ancora su R2.
CREATE OR REPLACE FUNCTION pg_temp.elenco(p_forza_rc boolean, p_forza_rd boolean) RETURNS jsonb LANGUAGE sql AS $f$
  SELECT jsonb_build_array(
    pg_temp.riga('RC', pg_temp.dest('R2', 100.00),
                       jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', 10.00),
                       pg_temp.dest('R1', 40.00, p_forza_rc)),
    pg_temp.riga('RD', pg_temp.dest('R2', 100.00),
                       pg_temp.dest('R2', 20.00, p_forza_rd)));
$f$;

SELECT is(pg_temp.fuori(pg_temp.elenco(false, false)), 'RC/3,RD/2',
  '5) la lettura nomina TUTTE le destinazioni senza spazio: riga e posizione');

SELECT is(
  (SELECT string_agg(format('%s:%s:%s:%s', s.et, c.residuo::numeric(18,2), c.importo,
                            c.importo_rata::numeric(18,2)), ',' ORDER BY s.et)
     FROM pagamenti.fn_get_ripensamento_fuori_capienza((SELECT id FROM tmp_d), pg_temp.elenco(false, false)) c
     JOIN tmp_rate s ON s.id = c.scadenza_id AND s.fattura_id = c.fattura_id),
  'R1:0.00:40.00:100.00,R2:0.00:20.00:200.00',
  '6) ...coi numeri: residuo, importo e importo della rata');

-- RC 150 su R2 ci sta (restano 50); RD 100 no, e RD 20 ci starebbe solo se la
-- destinazione prima non occupasse niente.
SELECT is(pg_temp.fuori(jsonb_build_array(
    pg_temp.riga('RC', pg_temp.dest('R2', 150.00)),
    pg_temp.riga('RD', pg_temp.dest('R2', 100.00), pg_temp.dest('R2', 20.00)))),
  'RD/1,RD/2',
  '7) una destinazione senza spazio occupa la rata: anche quella dopo ci sbatte');

SELECT is(pg_temp.codice(pg_temp.ripensa(pg_temp.elenco(false, false))),
  'E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
  '8) il verbo, con lo stesso elenco, si ferma');

SELECT is(pg_temp.codice(pg_temp.ripensa(pg_temp.elenco(true, false))),
  'E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
  '9) forzandone una sola delle due il verbo si ferma ancora');

SELECT is(pg_temp.fuori(pg_temp.elenco(true, false)), 'RD/2',
  '10) ...e la lettura nomina quella che manca');

SELECT is(
  COALESCE(pg_temp.fuori(pg_temp.elenco(true, true)), 'vuota') || '|'
  || pg_temp.codice(pg_temp.ripensa(pg_temp.elenco(true, true))),
  'vuota|PASSA',
  '11) forzate tutte quelle nominate la lettura e'' vuota, e il verbo passa');

SELECT is(
  (SELECT string_agg(format('%s:%s', t.et, r.importo), ',' ORDER BY t.et)
     FROM pagamenti.vendite_contabili_righe r
     JOIN tmp_righe t ON t.id = r.ripensa_riga_id
    WHERE r.forzata IS TRUE),
  'RC:40.00,RD:20.00',
  '12) la forzatura e'' scritta solo sulle destinazioni nominate');

-- ============================================================
-- 13-16 I confini della lettura
-- ============================================================
-- Una fattura nuova F3 con una rata da 50. Le righe della distinta sono gia'
-- ripensate: la lettura non giudica se si ripensano, e qui guarda solo lo spazio.
CREATE TEMP TABLE tmp_f3 AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, 50.00,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', 'F3')
    FROM tmp_refs r
  RETURNING id
)
SELECT * FROM ins;

WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT f.id, 1, script.fn_data_operativa() + 1, 50.00,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', 'S1')
    FROM tmp_f3 f
  RETURNING id, fattura_id
)
INSERT INTO tmp_rate (id, fattura_id, et)
SELECT id, fattura_id, 'S1' FROM ins;

SELECT is(pg_temp.fuori(jsonb_build_array(pg_temp.riga('RC',
    pg_temp.dest('S1', 60.00) - 'scadenza_id', pg_temp.dest('S1', 10.00)))),
  'RC/1,RC/2',
  '13) una destinazione senza rata si misura sul documento, e occupa lo spazio che le si imputa');

-- B e' un'azienda diversa: la sua rata da 1, chiesta per 100, sarebbe senza spazio.
DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctxb$;

CREATE TEMP TABLE tmp_cli_b AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('ripensamento capienza B') c;

CREATE TEMP TABLE tmp_fb AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(), m.soggetto_ruolo_id,
         c.billing_account_id, r.tipo_doc_fiscale_id, r.valuta_id, c.utility_id, 1.00,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', 'FB')
    FROM tmp_refs r, tmp_cli_b c, _mondi m
   WHERE m.lato = 'B'
  RETURNING id
)
SELECT * FROM ins;

WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT f.id, 1, script.fn_data_operativa() + 1, 1.00,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza', 'et', 'SB')
    FROM tmp_fb f
  RETURNING id, fattura_id
)
INSERT INTO tmp_rate (id, fattura_id, et)
SELECT id, fattura_id, 'SB' FROM ins;

CREATE TEMP TABLE tmp_codice_b AS
SELECT pg_temp.codice(format('SELECT * FROM pagamenti.fn_get_ripensamento_fuori_capienza(%s, %L::jsonb)',
                             (SELECT id FROM tmp_d), '[]')) AS codice;

DO $ctxa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctxa$;

-- La rata di prova esiste: senza, il NULL del 14 sarebbe verde per sottrazione.
SELECT is(
  (SELECT count(*) FROM tmp_rate WHERE et = 'SB')::text || '|'
  || COALESCE(pg_temp.fuori(jsonb_build_array(pg_temp.riga('RC', pg_temp.dest('SB', 100.00)))), 'vuota'),
  '1|vuota',
  '14) una fattura di un''altra azienda non si racconta');

SELECT is(
  pg_temp.codice(format('SELECT * FROM pagamenti.fn_get_ripensamento_fuori_capienza(%s, %L::jsonb)',
                        (SELECT id FROM tmp_d), '{"contabile_riga_id": 1}')),
  'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '15) un elenco che non e'' un elenco');

SELECT is((SELECT codice FROM tmp_codice_b), 'E_CONTABILE_NON_TROVATA',
  '16) B chiede della distinta di A: per B non esiste');

-- La rata R1 e' di F1, la destinazione dice F3: i 50 non devono occupare S1, dove
-- poi i 10 ci stanno. Il verbo la rifiuta da se' (E_RIGA_CONTABILE_RATA_INCOERENTE).
SELECT is(
  COALESCE(pg_temp.fuori(jsonb_build_array(pg_temp.riga('RC',
    pg_temp.dest('S1', 50.00) || jsonb_build_object('scadenza_id', (SELECT id FROM tmp_rate WHERE et = 'R1')),
    pg_temp.dest('S1', 10.00)))), 'vuota'),
  'vuota',
  '17) una rata di un''altra fattura si salta: non si nomina e non occupa spazio');

-- Una riga ABBINATA su una rata con spazio, senza importo: se parlasse la capienza
-- il client offrirebbe di forzare un dato che manca.
CREATE TEMP TABLE tmp_d2 AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_ripensamento_capienza'),
    p_origine               => 'MANUALE') AS id;

SELECT is(
  left(pg_temp.codice(format(
    $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
        'contabile_id', %s,
        'riferimento_ente', %L,
        'data_pagamento', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', NULL,
        'fattura_id', s.fattura_id,
        'billing_account_id', r.billing_account_id,
        'scadenza_id', s.id,
        'stato_id', r.stato_abbinata_id))
      FROM tmp_refs r, tmp_rate s WHERE s.et = %L$q$,
    (SELECT id FROM tmp_d2), 'PGTAP_CAP_NULL', 'S1')), 5),
  '23502',
  '18) un importo mancante lo rifiuta il NOT NULL, non la capienza forzabile');

SELECT * FROM finish();
ROLLBACK;
