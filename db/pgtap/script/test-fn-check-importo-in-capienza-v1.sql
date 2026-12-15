-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: la regola della capienza — script.fn_check_importo_in_capienza
-- Area: script
-- Brief: brief-db-revisione-pagamenti §14.23 (D-R3-3 (a))
-- Oggetti: 20_code/script/20261214-60 (la sede), 20_code/pagamenti/20261214-61
--          e 20_code/vendite/20261214-62 (i lettori)
--
-- Elenco test (plan 9):
--    1) sta nel residuo: meno, e fino a saldarlo
--    2) ⛔ lo scavalca
--    3) ⛔ va nel verso opposto
--    4) ⭐ documento a credito: gli stessi tre casi col segno meno
--    5) ⛔ residuo zero: non ci sta niente, in nessun verso
--    6) ⭐ un valore mancante da' NULL, non un verdetto: decide chi chiama
--    7) una sede sola: le due copie non ci sono piu'
--    8) ⭐ i due lettori dei fondi prendono il valore mancante come «non ci sta»
--    9) l'applicazione la puo' eseguire
--
-- Scopo: la regola si prova qui coi numeri; che i lettori la applichino lo provano
--   test-abbinamento-rata, test-nc-rata-unica-v1, test-ripensamento-capienza-v1 e
--   test-fondi-fattura-governo.
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(9);

-- Il verdetto come testo: il NULL deve potersi distinguere dal falso.
CREATE OR REPLACE FUNCTION pg_temp.v(p_importo numeric, p_residuo numeric) RETURNS text LANGUAGE sql AS $f$
  SELECT COALESCE(script.fn_check_importo_in_capienza(p_importo, p_residuo)::text, 'NULL');
$f$;

SELECT is(pg_temp.v(60, 100) || ',' || pg_temp.v(100, 100), 'true,true',
  '1) sta nel residuo: meno, e fino a saldarlo');

SELECT is(pg_temp.v(100.01, 100), 'false', '2) lo scavalca');

SELECT is(pg_temp.v(-20, 100), 'false', '3) va nel verso opposto');

SELECT is(pg_temp.v(-50, -50) || ',' || pg_temp.v(-80, -40) || ',' || pg_temp.v(20, -50),
  'true,false,false',
  '4) documento a credito: la salda, la scavalca, va nel verso opposto');

SELECT is(pg_temp.v(10, 0) || ',' || pg_temp.v(-10, 0), 'false,false',
  '5) residuo zero: non ci sta niente, in nessun verso');

SELECT is(pg_temp.v(NULL, 100) || ',' || pg_temp.v(100, NULL), 'NULL,NULL',
  '6) un valore mancante non e'' un verdetto');

SELECT is(
  (SELECT string_agg(n.nspname || '.' || p.proname, ',' ORDER BY n.nspname, p.proname)
     FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE p.proname IN ('fn_check_importo_in_capienza', 'fn_check_fondo_fattura_capiente')),
  'script.fn_check_importo_in_capienza',
  '7) una sede sola: le due copie non ci sono piu''');

-- Presidio sulla FORMA: nessuna riga produce oggi un residuo mancante, perche'
-- fn_saldo_sorgente_fondo risponde sempre un numero. Il ramo si perde in silenzio
-- se qualcuno toglie il COALESCE, e nella vista, che usa la check negata, il caso
-- sparirebbe dall'elenco.
SELECT is(
  (SELECT count(*)::integer
     FROM (VALUES (pg_get_functiondef('vendite.fn_applica_fondi_fattura'::regproc)),
                  (pg_get_viewdef('vendite.vw_fondi_fattura_da_decidere'::regclass))) d(testo)
    WHERE d.testo ~ 'COALESCE\([a-z_.]*fn_check_importo_in_capienza\([^()]*\), false\)'),
  2,
  '8) i due lettori dei fondi prendono il valore mancante come «non ci sta»');

SELECT ok(
  has_function_privilege('zeroerp_app', 'script.fn_check_importo_in_capienza(numeric, numeric)', 'EXECUTE'),
  '9) l''applicazione la puo'' eseguire');

SELECT * FROM finish();
ROLLBACK;
