-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: script.fn_togli_chiavi_null — una chiave a null vale come assente, al solo
--       primo livello — e le nascite che la usano
-- ChangeSet: 20_code/20261216-64 … -67
-- Brief: brief-db-revisione-pagamenti §21.2 (R-DB-G5-1)
--
-- Elenco test (plan 10):
--   La forma
--    1) INVOKER, IMMUTABLE
--   La regola
--    2) una chiave a null esce, le altre restano
--    3) un null dentro un oggetto annidato resta
--    4) un null dentro un array resta
--    5) la stringa "null", lo zero, false, la stringa vuota e l'oggetto vuoto restano
--    6) tutte le chiavi a null: l'oggetto vuoto, non NULL
--    7) cio' che non e' un oggetto torna com'e'
--    8) NULL resta NULL
--   Chi la usa
--    9) nessuna funzione che scrive una riga da jsonb toglie i null a ogni livello
--   10) le quindici nascite chiamano il building block
--
-- ⚠️ Il caso 9 e' negativo: lo tiene onesto il 10, che nomina le funzioni una per una.
-- Il comportamento sulle tabelle lo provano
--   pagamenti/test-enti-incasso-verbi-e-ritiro-v1 (caso 48) e
--   magazzino/test-colonne-ammesse-e-nascita-anagrafiche-v1 (casi 23 e 24).
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(10);

-- Le funzioni che scrivono una riga da jsonb, col corpo senza i commenti.
CREATE TEMP TABLE _f AS
SELECT format('%s.%s', n.nspname, p.proname) AS nome,
       regexp_replace(p.prosrc, '--[^\n]*', '', 'g') AS corpo
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE p.prosrc ~ 'script\.fn_scrivi_riga_da_jsonb';

SELECT is(
  (SELECT format('%s|%s', p.prosecdef, p.provolatile)
     FROM pg_proc p WHERE p.oid = 'script.fn_togli_chiavi_null(jsonb)'::regprocedure),
  'f|i',
  '1) INVOKER e IMMUTABLE');

SELECT is(script.fn_togli_chiavi_null('{"a": null, "b": 1, "c": null}'::jsonb), '{"b": 1}'::jsonb,
  '2) una chiave a null esce, le altre restano');

SELECT is(script.fn_togli_chiavi_null('{"a": null, "meta": {"x": null, "y": {"z": null}}}'::jsonb),
  '{"meta": {"x": null, "y": {"z": null}}}'::jsonb,
  '3) un null dentro un oggetto annidato resta');

SELECT is(script.fn_togli_chiavi_null('{"v": [null, {"x": null}]}'::jsonb),
  '{"v": [null, {"x": null}]}'::jsonb,
  '4) un null dentro un array resta');

SELECT is(script.fn_togli_chiavi_null('{"a": "null", "b": 0, "c": false, "d": "", "e": {}}'::jsonb),
  '{"a": "null", "b": 0, "c": false, "d": "", "e": {}}'::jsonb,
  '5) cio'' che somiglia a un null ma e'' un valore resta');

SELECT is(script.fn_togli_chiavi_null('{"a": null}'::jsonb), '{}'::jsonb,
  '6) tutte le chiavi a null: l''oggetto vuoto');

SELECT is(
  ARRAY[script.fn_togli_chiavi_null('[null]'::jsonb), script.fn_togli_chiavi_null('null'::jsonb),
        script.fn_togli_chiavi_null('"x"'::jsonb)],
  ARRAY['[null]'::jsonb, 'null'::jsonb, '"x"'::jsonb],
  '7) cio'' che non e'' un oggetto torna com''e''');

SELECT is(script.fn_togli_chiavi_null(NULL::jsonb), NULL::jsonb, '8) NULL resta NULL');

SELECT is(
  (SELECT COALESCE(array_agg(nome ORDER BY nome), ARRAY[]::text[])
     FROM _f WHERE corpo ~ 'jsonb_strip_nulls'),
  ARRAY[]::text[],
  '9) nessuna funzione che scrive una riga da jsonb toglie i null a ogni livello');

SELECT is(
  (SELECT COALESCE(array_agg(a.nome ORDER BY a.nome), ARRAY[]::text[])
     FROM unnest(ARRAY[
            'anagrafiche.fn_crea_billing_account', 'anagrafiche.fn_crea_cliente',
            'anagrafiche.fn_crea_specializzazione_ruolo',
            'magazzino.fn_aggiungi_inventario', 'magazzino.fn_aggiungi_rettifica',
            'magazzino.fn_aggiungi_riga_inventario', 'magazzino.fn_aggiungi_riga_rettifica',
            'magazzino.fn_aggiungi_riga_trasferimento', 'magazzino.fn_aggiungi_trasferimento',
            'magazzino.fn_crea_asset', 'magazzino.fn_crea_lotto',
            'magazzino.fn_crea_magazzino', 'magazzino.fn_crea_ubicazione',
            'pagamenti.fn_crea_ente_incasso', 'pagamenti.fn_crea_riga_contabile']) AS a(nome)
    WHERE NOT EXISTS (SELECT 1 FROM _f
                       WHERE _f.nome = a.nome AND _f.corpo ~ 'script\.fn_togli_chiavi_null\(')),
  ARRAY[]::text[],
  '10) le quindici nascite chiamano il building block');

SELECT * FROM finish();

ROLLBACK;
