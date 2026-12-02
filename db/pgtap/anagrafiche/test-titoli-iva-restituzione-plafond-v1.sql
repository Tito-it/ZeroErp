-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i titoli IVA — la nota di credito restituisce il plafond, e il registro
--   resta coerente col documento.
--   Brief: brief-db-titoli-iva-restituzione-plafond §4, §4-bis.
--   changeSet: 20261201-35 (la madre della restituzione), -36/-37 (il guard del
--   registro), -38/-39 (il guard del plafond usato), -40 (la madre del consumo
--   e il titolo spento), -41 … -44 e -46 (l'ambito in una sede, il suo campo),
--   -48 … -50 (i due tetti in fn_plafond_restituibile), -51 (il lucchetto
--   dell'accumulatore).
--
-- ⭐ I CASI SI COSTRUISCONO: cliente, fatture, righe, note e titoli nascono qui.
--   Dal DB si leggono solo seed di catalogo (aliquota, unita' di misura, tipi di
--   titolo, nature del documento).
--
-- LA FATTURA F, sotto il titolo T (plafond 5000, anno 2050):
--     r1  merce   1 x 1000  -> consuma +1000
--     r2  sconto  1 x -100  -> FATTURA -100 (decisione C): netto 900
--     r3  merce   1 x  200  -> non attribuita a T
-- LA NOTA NC1: n1 rettifica r1 per 400, n2 rettifica lo sconto r2 (+100),
--   n3 rettifica r3, n4 senza riga rettificata (la NC «dal segno»).
-- LA NOTA NC2: n5 rettifica r1 per 800, n6 rettifica r1 per 100.
--
-- Indice test (1..30):
--    1) NC1: due righe di ritorno, n1 e n2 (n3 non ha consumato, n4 e' dal segno)
--    2) n1 restituisce 400 sullo stesso titolo, con la NC, la riga e la data
--    3) n2, la rettifica dello sconto, non muove niente (D-T10-12)
--    4) il plafond usato scende a 500
--    5) idempotenza: la seconda chiamata rilegge, nessun movimento in piu'
--    6) ⭐ NC2 su r1 per 800: restituisce 500, il residuo della FATTURA (D-T10-13),
--       non 600 (il residuo della riga)
--    7) e lo fa a titolo scaduto (D-T10-3): il plafond usato va a zero
--    8) guard: una NOTA_CREDITO scritta a mano oltre il consumo (lega il tetto
--       della fattura, D-T10-13; quello della riga e' il caso 27)
--    9) guard: un movimento di documento senza riga (D-T10-9)
--   10) guard: una riga di un altro documento
--   11) guard: FATTURA su una nota di credito
--   12) guard: FATTURA su una riga di rettifica di una fattura
--   13) guard: NOTA_CREDITO su una fattura
--   14) guard: una riga che ha gia' consumato un altro titolo (D-T10-10)
--   15) guard: il titolo di un altro cliente (D-T10-4)
--   16) madre: un documento che non e' una nota di credito
--   17) madre: la data assente
--   18) ⭐ la madre del consumo su un titolo spento: subito, col codice suo (D-T10-5)
--   19) ⭐ imponibile_utilizzato scritto a mano: rifiutato (D-T10-6)
--   20) e il campo acceso e' imponibile_utilizzato
--   21) lo stesso valore riscritto passa (UPDATE OF scatta anche a valore uguale)
--   22) un titolo che nasce con un plafond usato diverso da zero: rifiutato
--   23) un titolo riportato a TUTTO con un ambito: stesso codice, ora dal guard
--       d'ambito (la regola esce da guard_coerenza)
--   24) ⭐ la sovrapposizione nata da una data accende ambito, non valido_al (D-T10-7)
--   25) guard: FATTURA su una parte di riga spezzata (il consumo sta sulla capofila)
--   26) ⭐ il tetto per RIGA nella madre, con la fattura ancora capiente (D-T10-2)
--   27) ⭐ lo stesso tetto nel guard, da una scrittura a mano
--   28) fn_plafond_restituibile sui casi costruiti: riga, fattura, sconto
--   29) ⭐ madre e guard chiamano il building block, senza una somma loro (V-1)
--   30) l'accumulatore prende il titolo prima di sommare (V-2; presidio di forma)
--   I casi 9-15 e 25 asseriscono anche il motivo: hanno tutti lo stesso codice.
--
-- ⚠️ Il titolo di un altro EMITTENTE non si costruisce da qui: un operatore vede
--   un emittente solo. Lo prova anagrafiche/test-soggetti-titoli-iva-due-emittenti.
-- ⚠️ Il codice di dominio si legge dal canale CONSTRAINT dell'eccezione, non dal
--   testo: e' il contratto di script.fn_log_and_raise_error.
-- ------------------------------------------------------------

BEGIN;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come l'applicazione (RLS attiva).
CREATE TEMP TABLE tmp_rpn_ctx AS
SELECT script.fn_pgtap_set_contesto_operatore() AS auth_user_id;

SELECT plan(30);

-- ============================================================
-- GLI ESITI: codice (canale CONSTRAINT), campo (canale COLUMN)
-- ============================================================
-- Scopo: eseguire un'istruzione e ritornare il codice di dominio sollevato,
-- 'OK' se passa, 'SQLSTATE:<x>' per un errore senza codice.
CREATE OR REPLACE FUNCTION pg_temp.rpn_esito(p_sql text)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v_cod text;
BEGIN
  EXECUTE p_sql;
  RETURN 'OK';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
  RETURN COALESCE(NULLIF(v_cod, ''), 'SQLSTATE:' || SQLSTATE);
END $fx$;

-- Scopo: lo stesso, ma ritorna il campo che l'errore accende.
CREATE OR REPLACE FUNCTION pg_temp.rpn_campo(p_sql text)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v_col text;
BEGIN
  EXECUTE p_sql;
  RETURN 'NESSUN ERRORE';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_col = COLUMN_NAME;
  RETURN COALESCE(NULLIF(v_col, ''), '(nessun campo)');
END $fx$;

-- Scopo: il codice e la frase, per i rifiuti che portano il MOTIVO nel
-- VARIADIC (E_TITOLO_IVA_MOVIMENTO_INCOERENTE): sette casi con lo stesso codice
-- passerebbero anche se a parlare fosse un motivo diverso da quello costruito.
CREATE OR REPLACE FUNCTION pg_temp.rpn_esito_motivo(p_sql text)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v_cod text; v_msg text;
BEGIN
  EXECUTE p_sql;
  RETURN 'OK';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME, v_msg = MESSAGE_TEXT;
  RETURN COALESCE(NULLIF(v_cod, ''), 'SQLSTATE:' || SQLSTATE) || ' | ' || v_msg;
END $fx$;

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE TEMP TABLE tmp_rpn_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('restituzione plafond');

CREATE TEMP TABLE tmp_rpn_fatt AS
SELECT f.fattura_id AS id, f.emittente_fiscale_id
  FROM dbops.fn_pgtap_crea_fattura('rpn fattura', 'DRAFT',
           (SELECT m.billing_account_id FROM tmp_rpn_mondo m)) f;

-- Le due note di credito: la testata di F, con la natura scritta alla nascita
-- (natura_doc_id e' lucchettata: non si cambia dopo).
-- Scopo: una nota di credito dello stesso cliente, registro ed emittente di F.
CREATE OR REPLACE FUNCTION pg_temp.rpn_nota()
RETURNS bigint LANGUAGE sql AS $fx$
  INSERT INTO vendite.fatture (registro_id, data, tipo_doc_fiscale_id, stato_doc_fiscale_id,
      emittente_soggetto_ruolo_id, billing_account_id, utility_id, valuta_id, tasso_cambio,
      natura_doc_id)
  SELECT f.registro_id, f.data, f.tipo_doc_fiscale_id, f.stato_doc_fiscale_id,
         f.emittente_soggetto_ruolo_id, f.billing_account_id, f.utility_id, f.valuta_id,
         f.tasso_cambio, config.fn_get_natura_doc_fiscale_id('NOTA_CREDITO')
    FROM vendite.fatture f
   WHERE f.id = (SELECT id FROM tmp_rpn_fatt)
  RETURNING id;
$fx$;

CREATE TEMP TABLE tmp_rpn_nc AS
SELECT pg_temp.rpn_nota() AS nc1;
ALTER TABLE tmp_rpn_nc ADD COLUMN nc2 bigint;
UPDATE tmp_rpn_nc SET nc2 = pg_temp.rpn_nota();

CREATE TEMP TABLE tmp_rpn_refs AS
SELECT
    (SELECT f.emittente_fiscale_id FROM tmp_rpn_fatt f)    AS emittente_fiscale_id,
    (SELECT m.cliente_soggetto_id FROM tmp_rpn_mondo m)    AS soggetto_id,
    (SELECT i.id FROM config.iva i
      WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1)         AS iva_id,
    (SELECT u.id FROM catalogo.unita_misura u
      WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1)         AS uom_id,
    (SELECT t.id FROM config.tipi_titolo_iva t
      WHERE t.codice_interno = 'INTENTO')                   AS tipo_intento_id,
    dbops.fn_pgtap_crea_articolo('PGTAP-RPN-A1')            AS a1,
    dbops.fn_pgtap_crea_articolo('PGTAP-RPN-A2')            AS a2,
    dbops.fn_pgtap_crea_articolo('PGTAP-RPN-A3')            AS a3;

-- Scopo: una riga di documento; p_rett = la riga che rettifica (NULL = nessuna).
CREATE OR REPLACE FUNCTION pg_temp.rpn_riga(
    p_fattura bigint, p_nr integer, p_art uuid, p_qta numeric, p_prezzo numeric,
    p_rett bigint DEFAULT NULL)
RETURNS bigint LANGUAGE sql AS $fx$
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
         qta, prezzo_unitario, iva_id, competenza_dal, competenza_al, riga_rettificata_id)
  SELECT p_fattura, p_nr, p_art, 'Riga ' || p_nr, r.uom_id,
         p_qta, p_prezzo, r.iva_id, script.fn_data_operativa(), script.fn_data_operativa(),
         p_rett
    FROM tmp_rpn_refs r
  RETURNING id;
$fx$;

-- ⚠️ Le righe della fattura in un'istruzione, quelle delle note in un'altra:
--    una rettifica nomina la sua riga, che deve gia' esistere.
CREATE TEMP TABLE tmp_rpn_rf AS
SELECT pg_temp.rpn_riga((SELECT id FROM tmp_rpn_fatt), 1, (SELECT a1 FROM tmp_rpn_refs), 1, 1000) AS r1,
       pg_temp.rpn_riga((SELECT id FROM tmp_rpn_fatt), 2, (SELECT a2 FROM tmp_rpn_refs), 1, -100) AS r2,
       pg_temp.rpn_riga((SELECT id FROM tmp_rpn_fatt), 3, (SELECT a3 FROM tmp_rpn_refs), 1, 200)  AS r3;

CREATE TEMP TABLE tmp_rpn_rn AS
SELECT pg_temp.rpn_riga((SELECT nc1 FROM tmp_rpn_nc), 1, (SELECT a1 FROM tmp_rpn_refs), -0.4, 1000, (SELECT r1 FROM tmp_rpn_rf)) AS n1,
       pg_temp.rpn_riga((SELECT nc1 FROM tmp_rpn_nc), 2, (SELECT a2 FROM tmp_rpn_refs), -1,   -100, (SELECT r2 FROM tmp_rpn_rf)) AS n2,
       pg_temp.rpn_riga((SELECT nc1 FROM tmp_rpn_nc), 3, (SELECT a3 FROM tmp_rpn_refs), -1,    200, (SELECT r3 FROM tmp_rpn_rf)) AS n3,
       pg_temp.rpn_riga((SELECT nc1 FROM tmp_rpn_nc), 4, (SELECT a3 FROM tmp_rpn_refs), -1,     50)                            AS n4,
       pg_temp.rpn_riga((SELECT nc2 FROM tmp_rpn_nc), 1, (SELECT a1 FROM tmp_rpn_refs), -0.8, 1000, (SELECT r1 FROM tmp_rpn_rf)) AS n5,
       pg_temp.rpn_riga((SELECT nc2 FROM tmp_rpn_nc), 2, (SELECT a1 FROM tmp_rpn_refs), -0.1, 1000, (SELECT r1 FROM tmp_rpn_rf)) AS n6;

-- Scopo: un titolo d'intento del cliente (o di p_soggetto) su un anno suo:
-- titoli dello stesso tipo e periodo sovrapposto si escludono (EXCLUDE).
CREATE OR REPLACE FUNCTION pg_temp.rpn_titolo(p_anno integer, p_plafond numeric,
    p_soggetto uuid DEFAULT NULL, p_ambito text DEFAULT 'TUTTO')
RETURNS bigint LANGUAGE sql AS $fx$
  INSERT INTO anagrafiche.soggetti_titoli_iva
      (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
       ambito, valido_dal, valido_al, protocollo, plafond)
  SELECT COALESCE(p_soggetto, r.soggetto_id), r.emittente_fiscale_id, r.tipo_intento_id,
         r.iva_id, p_ambito, make_date(p_anno, 1, 1), make_date(p_anno, 12, 31),
         'PGTAP-RPN-' || p_anno || '-' || p_ambito, p_plafond
    FROM tmp_rpn_refs r
  RETURNING id;
$fx$;

-- Un secondo cliente, con un titolo suo (test 15).
CREATE TEMP TABLE tmp_rpn_altro AS
SELECT c.soggetto_id FROM dbops.fn_pgtap_crea_cliente_ba('rpn altro cliente') c;

CREATE TEMP TABLE tmp_rpn_tit AS
SELECT pg_temp.rpn_titolo(2050, 5000.00) AS t,
       pg_temp.rpn_titolo(2052, 1000.00) AS t2,
       pg_temp.rpn_titolo(2053, 1000.00) AS t_spento,
       pg_temp.rpn_titolo(2054, 1000.00) AS t_ristretto_base,
       pg_temp.rpn_titolo(2050, 1000.00, (SELECT soggetto_id FROM tmp_rpn_altro)) AS t_altro;

-- Il consumo di F sotto T, dalla madre: +1000 su r1, -100 su r2.
SELECT * INTO TEMP tmp_rpn_consumo
  FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(
           (SELECT t FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt),
           ARRAY[(SELECT r1 FROM tmp_rpn_rf), (SELECT r2 FROM tmp_rpn_rf)],
           ARRAY[1000.00, -100.00], DATE '2050-06-15');

-- ============================================================
-- 1-5) LA NOTA DI CREDITO RESTITUISCE (D-T10-1, -2, -12)
-- ============================================================
CREATE TEMP TABLE tmp_rpn_ret1 AS
SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(
                  (SELECT nc1 FROM tmp_rpn_nc), DATE '2050-09-01');

SELECT is(
    (SELECT string_agg(x.fattura_riga_id::text, ',' ORDER BY x.fattura_riga_id) FROM tmp_rpn_ret1 x),
    (SELECT n1 || ',' || n2 FROM tmp_rpn_rn),
    '1) NC1: tornano n1 e n2; n3 rettifica una riga che non ha consumato, n4 e'' dal segno');

SELECT ok(
    (SELECT m.titolo_iva_id = (SELECT t FROM tmp_rpn_tit)
        AND m.tipo_movimento = 'NOTA_CREDITO'
        AND m.imponibile = -400.00
        AND m.fattura_id = (SELECT nc1 FROM tmp_rpn_nc)
        AND m.data_movimento = DATE '2050-09-01'
       FROM anagrafiche.soggetti_titoli_iva_movimenti m
      WHERE m.fattura_riga_id = (SELECT n1 FROM tmp_rpn_rn)),
    '2) n1 restituisce 400 sullo stesso titolo, con la nota, la sua riga e la data');

SELECT is(
    (SELECT x.restituito::text || '|' || COALESCE(x.movimento_id::text, 'nessuno')
       FROM tmp_rpn_ret1 x WHERE x.fattura_riga_id = (SELECT n2 FROM tmp_rpn_rn)),
    '0.00|nessuno',
    '3) la rettifica dello sconto non muove il plafond (D-T10-12)');

SELECT is(
    (SELECT t.imponibile_utilizzato FROM anagrafiche.soggetti_titoli_iva t
      WHERE t.id = (SELECT t FROM tmp_rpn_tit)),
    500.00::numeric,
    '4) il plafond usato scende da 900 a 500');

CREATE TEMP TABLE tmp_rpn_ret1b AS
SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(
                  (SELECT nc1 FROM tmp_rpn_nc), DATE '2050-09-01');

SELECT ok(
    (SELECT count(*) FROM anagrafiche.soggetti_titoli_iva_movimenti m
      WHERE m.tipo_movimento = 'NOTA_CREDITO'
        AND m.fattura_id = (SELECT nc1 FROM tmp_rpn_nc)) = 1
    AND (SELECT x.movimento_id FROM tmp_rpn_ret1b x WHERE x.fattura_riga_id = (SELECT n1 FROM tmp_rpn_rn))
      = (SELECT x.movimento_id FROM tmp_rpn_ret1 x WHERE x.fattura_riga_id = (SELECT n1 FROM tmp_rpn_rn)),
    '5) idempotenza: la seconda chiamata rilegge il movimento e non ne scrive un altro');

-- ============================================================
-- 6-7) IL TETTO DELLA FATTURA (D-T10-13), A TITOLO SCADUTO (D-T10-3)
-- ============================================================
-- n5 chiede 800: alla riga restano 600 (1000 - 400), alla fattura 500 (900 - 400).
-- n6 chiede 100, e non resta niente.
CREATE TEMP TABLE tmp_rpn_ret2 AS
SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(
                  (SELECT nc2 FROM tmp_rpn_nc), DATE '2051-02-01');

SELECT is(
    (SELECT string_agg(x.restituito::text, ',' ORDER BY x.fattura_riga_id) FROM tmp_rpn_ret2 x),
    '-500.00,0.00',
    '6) NC2: n5 restituisce 500, il residuo della fattura e non quello della riga; n6 niente');

SELECT is(
    (SELECT t.imponibile_utilizzato FROM anagrafiche.soggetti_titoli_iva t
      WHERE t.id = (SELECT t FROM tmp_rpn_tit)),
    0.00::numeric,
    '7) a titolo scaduto (2051): la restituzione va sul titolo della fattura, l''usato a zero');

-- ============================================================
-- 8-15) IL GUARD DEL REGISTRO
-- ============================================================
SELECT is(
    pg_temp.rpn_esito(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'NOTA_CREDITO', -100.00, DATE '2051-02-01', %s, %s)$q$,
      (SELECT t FROM tmp_rpn_tit), (SELECT nc2 FROM tmp_rpn_nc), (SELECT n6 FROM tmp_rpn_rn))),
    'E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO',
    '8) una NOTA_CREDITO scritta a mano oltre il consumo: rifiutata (D-T10-2, -13)');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2052-03-01', %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %il movimento di un documento nomina la sua riga%',
    '9) un movimento di documento senza riga: rifiutato (D-T10-9)');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT n4 FROM tmp_rpn_rn))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %la riga non e'' del documento nominato%',
    '10) una riga di un altro documento: rifiutata');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT nc1 FROM tmp_rpn_nc), (SELECT n4 FROM tmp_rpn_rn))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %una nota di credito non consuma plafond%',
    '11) FATTURA su una nota di credito: rifiutata');

-- Una riga di rettifica dentro la fattura F stessa (la rettifica di r3).
CREATE TEMP TABLE tmp_rpn_rett_in_f AS
SELECT pg_temp.rpn_riga((SELECT id FROM tmp_rpn_fatt), 4, (SELECT a3 FROM tmp_rpn_refs), -1, 200,
                        (SELECT r3 FROM tmp_rpn_rf)) AS id;

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', -10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT id FROM tmp_rpn_rett_in_f))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %una riga di rettifica non consuma plafond%',
    '12) FATTURA su una riga di rettifica: rifiutata');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'NOTA_CREDITO', -10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT r3 FROM tmp_rpn_rf))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %una restituzione nomina una nota di credito%',
    '13) NOTA_CREDITO su una fattura: rifiutata');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT r1 FROM tmp_rpn_rf))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %la riga ha gia'' consumato un altro titolo%',
    '14) una riga che ha gia'' consumato un altro titolo: rifiutata (D-T10-10)');

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2050-03-01', %s, %s)$q$,
      (SELECT t_altro FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT r3 FROM tmp_rpn_rf))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %il titolo non e'' del cliente del documento%',
    '15) il titolo di un altro cliente: rifiutato (D-T10-4)');

-- ============================================================
-- 16-17) LA MADRE DELLA RESTITUZIONE: I GUARD DI INVOCAZIONE
-- ============================================================
SELECT is(
    pg_temp.rpn_esito(format(
      'SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(%s, DATE ''2050-09-01'')',
      (SELECT id FROM tmp_rpn_fatt))),
    'E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE',
    '16) la madre su un documento che non e'' una nota di credito');

SELECT is(
    pg_temp.rpn_esito(format(
      'SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(%s, NULL)',
      (SELECT nc1 FROM tmp_rpn_nc))),
    'E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE',
    '17) la madre senza la data');

-- ============================================================
-- 18) LA MADRE DEL CONSUMO SU UN TITOLO SPENTO (D-T10-5)
-- ============================================================
UPDATE anagrafiche.soggetti_titoli_iva SET attivo = false
 WHERE id = (SELECT t_spento FROM tmp_rpn_tit);

SELECT is(
    pg_temp.rpn_esito(format(
      'SELECT * FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(%s, %s, ARRAY[%s]::bigint[], ARRAY[200.00], DATE ''2053-03-01'')',
      (SELECT t_spento FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT r3 FROM tmp_rpn_rf))),
    'E_TITOLO_IVA_CONSUMO_TITOLO_SPENTO',
    '18) il titolo spento si dice subito, col codice suo, e non al COMMIT');

-- ============================================================
-- 19-22) IL PLAFOND USATO NON SI SCRIVE A MANO (D-T10-6)
-- ============================================================
SELECT is(
    pg_temp.rpn_esito(format(
      'UPDATE anagrafiche.soggetti_titoli_iva SET imponibile_utilizzato = 12.00 WHERE id = %s',
      (SELECT t2 FROM tmp_rpn_tit))),
    'E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE',
    '19) imponibile_utilizzato scritto a mano: rifiutato');

SELECT is(
    pg_temp.rpn_campo(format(
      'UPDATE anagrafiche.soggetti_titoli_iva SET imponibile_utilizzato = 12.00 WHERE id = %s',
      (SELECT t2 FROM tmp_rpn_tit))),
    'imponibile_utilizzato',
    '20) e il campo acceso e'' imponibile_utilizzato');

SELECT is(
    pg_temp.rpn_esito(format(
      'UPDATE anagrafiche.soggetti_titoli_iva SET imponibile_utilizzato = imponibile_utilizzato, note = ''riscritto'' WHERE id = %s',
      (SELECT t FROM tmp_rpn_tit))),
    'OK',
    '21) lo stesso valore riscritto passa: un salvataggio dell''intera riga non si ferma');

SELECT is(
    pg_temp.rpn_esito($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva
          (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
           ambito, valido_dal, valido_al, protocollo, plafond, imponibile_utilizzato)
      SELECT r.soggetto_id, r.emittente_fiscale_id, r.tipo_intento_id, r.iva_id,
             'TUTTO', DATE '2056-01-01', DATE '2056-12-31', 'PGTAP-RPN-2056', 1000.00, 10.00
        FROM tmp_rpn_refs r$q$),
    'E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE',
    '22) un titolo che nasce con un plafond usato diverso da zero: rifiutato');

-- ============================================================
-- 23-24) L'AMBITO IN UNA SEDE, E IL SUO CAMPO (D-T10-7)
-- ============================================================
UPDATE anagrafiche.soggetti_titoli_iva SET ambito = 'RISTRETTO'
 WHERE id = (SELECT t_ristretto_base FROM tmp_rpn_tit);

INSERT INTO anagrafiche.soggetti_titoli_iva_ambiti (titolo_iva_id, livello, articolo_id)
SELECT (SELECT t_ristretto_base FROM tmp_rpn_tit), 'ARTICOLO', r.a1 FROM tmp_rpn_refs r;

SELECT is(
    pg_temp.rpn_esito(format(
      'UPDATE anagrafiche.soggetti_titoli_iva SET ambito = ''TUTTO'' WHERE id = %s',
      (SELECT t_ristretto_base FROM tmp_rpn_tit))),
    'E_TITOLO_IVA_AMBITO_NON_AMMESSO',
    '23) un titolo riportato a TUTTO con una riga di ambito: rifiutato, codice invariato');

-- ⭐ La sovrapposizione nata da una DATA: un secondo titolo ristretto sulla
--    stessa voce, l'anno dopo, allargato all'indietro. Prima del giro il guard
--    d'ambito del titolo accendeva valido_al per ogni motivo.
CREATE TEMP TABLE tmp_rpn_ristretto_2 AS
SELECT pg_temp.rpn_titolo(2055, 1000.00, NULL, 'RISTRETTO') AS id;

INSERT INTO anagrafiche.soggetti_titoli_iva_ambiti (titolo_iva_id, livello, articolo_id)
SELECT (SELECT id FROM tmp_rpn_ristretto_2), 'ARTICOLO', r.a1 FROM tmp_rpn_refs r;

SELECT is(
    pg_temp.rpn_campo(format(
      'UPDATE anagrafiche.soggetti_titoli_iva SET valido_dal = DATE ''2054-06-01'' WHERE id = %s',
      (SELECT id FROM tmp_rpn_ristretto_2))),
    'ambito',
    '24) la sovrapposizione nata da una data accende ambito, non valido_al (D-T10-7)');

-- ============================================================
-- 25) IL GUARD: FATTURA SU UNA PARTE DI RIGA SPEZZATA
-- ============================================================
-- Una parte di r3 dentro F: il consumo di una riga spezzata sta sulla capofila.
CREATE TEMP TABLE tmp_rpn_parte AS
WITH p AS (
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
         qta, prezzo_unitario, iva_id, competenza_dal, competenza_al, riga_capofila_id)
  SELECT (SELECT id FROM tmp_rpn_fatt), 5, r.a3, 'Parte', r.uom_id, 1, 50, r.iva_id,
         script.fn_data_operativa(), script.fn_data_operativa(), (SELECT r3 FROM tmp_rpn_rf)
    FROM tmp_rpn_refs r
  RETURNING id)
SELECT id FROM p;

SELECT alike(
    pg_temp.rpn_esito_motivo(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'FATTURA', 10.00, DATE '2052-03-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_fatt), (SELECT id FROM tmp_rpn_parte))),
    'E_TITOLO_IVA_MOVIMENTO_INCOERENTE | %il consumo di una riga spezzata sta sulla sua capofila%',
    '25) FATTURA su una parte di riga spezzata: rifiutata, il consumo sta sulla capofila');

-- ============================================================
-- 26-27) IL TETTO PER RIGA (D-T10-2), QUANDO E' LUI A LEGARE
-- ============================================================
-- ⭐ Nei casi 6 e 8 lega il tetto della FATTURA. Qui la fattura F2 consuma 500
--    sotto T2 (r5 300, r6 200) e tre righe della NC3 rettificano tutte r5:
--    n7 per 240, n8 per 240 (alla riga ne restano 60, alla fattura 260), n9
--    per 30 scritta a mano (alla riga zero, alla fattura 200).
CREATE TEMP TABLE tmp_rpn_f2 AS
SELECT f.fattura_id AS id
  FROM dbops.fn_pgtap_crea_fattura('rpn fattura 2', 'DRAFT',
           (SELECT m.billing_account_id FROM tmp_rpn_mondo m)) f;

CREATE TEMP TABLE tmp_rpn_rf2 AS
SELECT pg_temp.rpn_riga((SELECT id FROM tmp_rpn_f2), 1, (SELECT a1 FROM tmp_rpn_refs), 1, 300) AS r5,
       pg_temp.rpn_riga((SELECT id FROM tmp_rpn_f2), 2, (SELECT a2 FROM tmp_rpn_refs), 1, 200) AS r6;

SELECT * INTO TEMP tmp_rpn_consumo2
  FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(
           (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_f2),
           ARRAY[(SELECT r5 FROM tmp_rpn_rf2), (SELECT r6 FROM tmp_rpn_rf2)],
           ARRAY[300.00, 200.00], DATE '2052-03-01');

CREATE TEMP TABLE tmp_rpn_nc3 AS
SELECT pg_temp.rpn_nota() AS id;

CREATE TEMP TABLE tmp_rpn_rn3 AS
SELECT pg_temp.rpn_riga((SELECT id FROM tmp_rpn_nc3), 1, (SELECT a1 FROM tmp_rpn_refs), -0.8, 300, (SELECT r5 FROM tmp_rpn_rf2)) AS n7,
       pg_temp.rpn_riga((SELECT id FROM tmp_rpn_nc3), 2, (SELECT a1 FROM tmp_rpn_refs), -0.8, 300, (SELECT r5 FROM tmp_rpn_rf2)) AS n8,
       pg_temp.rpn_riga((SELECT id FROM tmp_rpn_nc3), 3, (SELECT a1 FROM tmp_rpn_refs), -0.1, 300, (SELECT r5 FROM tmp_rpn_rf2)) AS n9;

-- La madre su tutta NC3: n9 non ha piu' niente da rendere alla riga e non
-- scrive (il caso 27 la prova scritta a mano); il confronto guarda n7 e n8.
CREATE TEMP TABLE tmp_rpn_ret3 AS
SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(
                  (SELECT id FROM tmp_rpn_nc3), DATE '2052-09-01')
 WHERE fattura_riga_id <> (SELECT n9 FROM tmp_rpn_rn3);

SELECT is(
    (SELECT string_agg(x.restituito::text, ',' ORDER BY x.fattura_riga_id) FROM tmp_rpn_ret3 x),
    '-240.00,-60.00',
    '26) la madre: n8 restituisce 60, il residuo della RIGA e non quello della fattura (D-T10-2)');

SELECT is(
    pg_temp.rpn_esito(format($q$
      INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
          (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
      VALUES (%s, 'NOTA_CREDITO', -10.00, DATE '2052-09-01', %s, %s)$q$,
      (SELECT t2 FROM tmp_rpn_tit), (SELECT id FROM tmp_rpn_nc3), (SELECT n9 FROM tmp_rpn_rn3))),
    'E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO',
    '27) il guard: oltre il consumo della riga, con la fattura ancora capiente (D-T10-2)');

-- ============================================================
-- 28-30) I TETTI IN UNA SEDE (V-1), IL LUCCHETTO DELL'ACCUMULATORE (V-2)
-- ============================================================
-- Sui casi costruiti sopra: r5 ha reso tutto (300 - 240 - 60); r6 non ha reso
-- niente, e alla sua fattura restano 200 (500 - 300); lo sconto r2 non ha
-- consumato. Le quattro parti, poi il restituibile. ⚠️ Si confrontano i NUMERI
-- (trim_scale): una funzione SQL non riporta il risultato alla scala dichiarata,
-- e uno zero esce `0` o `0.00` secondo il ramo; i due chiamanti lo leggono in
-- variabili ancorate al registro, che fissano la scala.
SELECT is(
    (SELECT string_agg(x.v, ' / ' ORDER BY x.k)
       FROM (SELECT 1 AS k, concat_ws('|', trim_scale(p.consumo_riga), trim_scale(p.restituito_riga),
                                      trim_scale(p.consumo_fattura), trim_scale(p.restituito_fattura),
                                      trim_scale(p.restituibile)) AS v
               FROM anagrafiche.fn_plafond_restituibile((SELECT t2 FROM tmp_rpn_tit),
                                                        (SELECT r5 FROM tmp_rpn_rf2)) p
             UNION ALL
             SELECT 2, concat_ws('|', trim_scale(p.consumo_riga), trim_scale(p.restituito_riga),
                                 trim_scale(p.consumo_fattura), trim_scale(p.restituito_fattura),
                                 trim_scale(p.restituibile))
               FROM anagrafiche.fn_plafond_restituibile((SELECT t2 FROM tmp_rpn_tit),
                                                        (SELECT r6 FROM tmp_rpn_rf2)) p
             UNION ALL
             SELECT 3, trim_scale(p.restituibile)::text
               FROM anagrafiche.fn_plafond_restituibile((SELECT t FROM tmp_rpn_tit),
                                                        (SELECT r2 FROM tmp_rpn_rf)) p) x),
    '300|-300|500|-300|0 / 200|0|500|-300|200 / 0',
    '28) fn_plafond_restituibile: il residuo della riga, quello della fattura, lo sconto a zero');

-- ⭐ La regola sta in una sede: madre e guard chiamano il building block e non
--   rileggono il registro per conto loro (il corpo senza commenti, verbatim).
SELECT ok(
    (SELECT bool_and(c.corpo LIKE '%anagrafiche.fn_plafond_restituibile(%'
                     AND c.corpo !~* 'sum\s*\(')
            AND count(*) = 2
       FROM (SELECT dbops.fn_corpo_funzione(p.oid) AS corpo
               FROM pg_catalog.pg_proc p
               JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'anagrafiche'
                AND p.proname IN ('fn_restituisci_plafond_nota_credito',
                                  'trgfn_soggetti_titoli_iva_movimenti_guard_documento')) c),
    '29) madre e guard leggono i tetti da fn_plafond_restituibile, senza una somma loro (V-1)');

-- ⚠️ La corsa vuole due sessioni e un pgTAP ne ha una: qui si prova la FORMA,
--   cioe' che il titolo si prende prima della somma. E' un presidio.
SELECT ok(
    (SELECT position('for update' IN lower(c.corpo)) > 0
            AND position('for update' IN lower(c.corpo)) < position('sum(' IN lower(c.corpo))
       FROM (SELECT dbops.fn_corpo_funzione(p.oid) AS corpo
               FROM pg_catalog.pg_proc p
               JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'anagrafiche'
                AND p.proname = 'trgfn_soggetti_titoli_iva_movimenti_accumulatore') c),
    '30) l''accumulatore prende il titolo FOR UPDATE prima di sommare il registro (V-2)');

SELECT * FROM finish();
ROLLBACK;
