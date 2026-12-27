-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- La fattura stampata spiega il totale a pagare: lo standard «Fattura di vendita»
--   in forma 8 (fattura.totali.fondi, via fattura.totali.sconto).
--   Brief: brief-db-be-residui-fattura-numerata §8.2 (D-RF-9). ChangeSet: 20261227-13.
--
-- Elenco test (plan 4):
--  1) la versione che si stampa oggi e' una, e dichiara almeno la forma 8
--  2) non legge fattura.totali.sconto (con StrictUndefined fermerebbe il render), e
--     tiene lo sconto di riga
--  3) stampa fondi, arrotondamento e totale a pagare, dopo il totale del documento
--  4) le tre voci stanno sotto la condizione sulle due cause, non sulla differenza
--     fra i totali (fondi e arrotondamento possono compensarsi)
--
-- ⚠️ Solo lo STANDARD: le copie degli emittenti sono dati dell'applicazione. La forma
--   esatta la asserisce test-template-standard-note-di-stampa-v1.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

CREATE TEMP TABLE tmp_tpl AS
SELECT t.id
  FROM documenti.template_documenti t
  JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id
  JOIN documenti.tipi_documento_output o ON o.id = t.tipo_documento_output_id
 WHERE t.standard
   AND s.codice_interno = 'FATTURA'
   AND o.codice_interno = 'FATTURA_VENDITA'
   AND t.codice_interno = 'fattura_vendita';

-- Le versioni che si stampano oggi (la scelta del backend: PUBBLICATA,
-- attiva, valida alla data operativa).
CREATE TEMP TABLE tmp_oggi AS
SELECT v.versione, v.html_template, v.versione_contesto
  FROM documenti.template_documenti_versioni v
 WHERE v.template_documento_id = (SELECT id FROM tmp_tpl)
   AND v.stato = 'PUBBLICATA'
   AND v.attivo
   AND v.validita @> script.fn_data_operativa();

SELECT is(
    (SELECT count(*) || '/' || bool_and(versione_contesto >= 8) FROM tmp_oggi),
    '1/true',
    '1) una sola versione si stampa oggi, almeno in forma 8');

SELECT is(
    (SELECT (strpos(html_template, 'totali.sconto') > 0) || '/' || (strpos(html_template, 'r.get("sconto_percentuale")') > 0)
       FROM tmp_oggi),
    'false/true',
    '2) non legge lo sconto di testata, e tiene lo sconto di riga');

SELECT is(
    (SELECT strpos(html_template, '{{ fattura.totali.documento }}') > 0
            AND strpos(html_template, '{{ fattura.totali.documento }}') < strpos(html_template, '{{ fattura.totali.fondi }}')
            AND strpos(html_template, '{{ fattura.totali.fondi }}') < strpos(html_template, '{{ fattura.totali.arrotondamento }}')
            AND strpos(html_template, '{{ fattura.totali.arrotondamento }}') < strpos(html_template, '{{ fattura.totali.a_pagare }}')
       FROM tmp_oggi),
    true,
    '3) dopo il totale del documento: fondi, arrotondamento, totale a pagare');

SELECT is(
    (SELECT strpos(html_template, '{% if fattura.totali.fondi not in zero or fattura.totali.arrotondamento not in zero %}') > 0
       FROM tmp_oggi),
    true,
    '4) il totale a pagare si mostra quando fondi o arrotondamento non sono zero');

SELECT * FROM finish();
ROLLBACK;
