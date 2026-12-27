-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Le note di stampa sulla carta: i sei standard dei documenti di vendita, nella
--   versione che si stampa oggi, leggono le note dal contesto (note_documento,
--   e note_prima / note_dopo su ogni riga) e dichiarano la forma dei dati che
--   le porta.
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2, lotto D
--   (Q-LD-2, Q-LD-3, Q-LD-5, Q-LD-7). ChangeSet 20261208-59.
--
-- Elenco test (plan 6):
--  1) ⭐ ogni standard ha una sola versione che si stampa oggi (PUBBLICATA,
--       attiva, valida alla data operativa), e dichiara la forma con le note:
--       preventivo 3, contratto 3, offerta 4, ordine 4, DDT 3, fattura 8
--       (l'offerta e' alla 4 dal 20261217-32, i prezzi bloccati: la frase la
--       presidia test-template-standard-offerta-prezzi-bloccati-v1; la fattura e'
--       alla 8 dal 20261227-13, il totale a pagare: test-template-standard-fattura-forma-8-v1)
--  2) ...stampa le tre note di testata: intestazione, sezione, piede
--  3) ...stampa le note di riga: note_prima e note_dopo, dentro il ciclo
--  4) ...non stampa piu' i testi di prova del software (Note demo, «document
--       context»)
--  5) nessuna BOZZA sui sei standard: li cambiano solo i changeSet
--  6) il preventivo numera la riga con riga_nr e non legge piu' `ordine`
--       ne' `note` della riga (F1, F2: chiavi che il contesto non porta)
--
-- ⭐ Legge lo standard, non una popolazione: lo porta il changeSet
--   20261208-59, presente anche sul database ricostruito da zero.
-- ⚠️ Solo lo STANDARD: le copie degli emittenti sono dati dell'applicazione
--   e i changeSet non le toccano; le porta alla forma nuova lo script una
--   tantum del lotto.
-- ⚠️ La forma esatta sta qui, una volta per tipo: il prossimo cambio di forma
--   la aggiorna qui. I test che presidiano una forma precedente (origini della
--   fattura, etichetta dell'ordine) asseriscono «almeno».
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- I sei standard, con la forma attesa.
CREATE TEMP TABLE tmp_attesi (sorgente text, output text, codice text, forma integer);
INSERT INTO tmp_attesi VALUES
    ('PREVENTIVO',          'PREVENTIVO',          'preventivo',          3),
    ('CONTRATTO',           'CONTRATTO',           'contratto',           3),
    ('OFFERTA_COMMERCIALE', 'OFFERTA_COMMERCIALE', 'offerta_commerciale', 4),
    ('ORDINE_VENDITA',      'ORDINE_VENDITA',      'ordine_vendita',      4),
    ('DDT_VENDITA',         'DDT_VENDITA',         'ddt_vendita',         3),
    ('FATTURA',             'FATTURA_VENDITA',     'fattura_vendita',     8);

CREATE TEMP TABLE tmp_tpl AS
SELECT a.codice, a.forma, t.id AS template_id
  FROM tmp_attesi a
  JOIN config.sorgenti s ON s.codice_interno = a.sorgente
  JOIN documenti.tipi_documento_output o ON o.codice_interno = a.output
  JOIN documenti.template_documenti t
    ON t.sorgente_tipo_id = s.id
   AND t.tipo_documento_output_id = o.id
   AND t.codice_interno = a.codice
   AND t.standard;

-- Le versioni che si stampano oggi (la scelta del backend).
CREATE TEMP TABLE tmp_oggi AS
SELECT p.codice, v.versione_contesto, v.html_template
  FROM tmp_tpl p
  JOIN documenti.template_documenti_versioni v ON v.template_documento_id = p.template_id
 WHERE v.stato = 'PUBBLICATA'
   AND v.attivo
   AND v.validita @> script.fn_data_operativa();

SELECT results_eq(
    $$SELECT p.codice::text, count(o.codice)::integer, max(o.versione_contesto)::integer
        FROM tmp_tpl p LEFT JOIN tmp_oggi o ON o.codice = p.codice
       GROUP BY p.codice ORDER BY 1$$,
    $$SELECT a.codice, 1, a.forma FROM tmp_attesi a ORDER BY 1$$,
    '1) ogni standard: una sola versione che si stampa oggi, nella forma con le note');

SELECT is(
    (SELECT string_agg(o.codice, ', ' ORDER BY o.codice) FROM tmp_oggi o
      WHERE strpos(o.html_template, 'note_documento.get("intestazione")') = 0
         OR strpos(o.html_template, 'note_documento.get("sezione")') = 0
         OR strpos(o.html_template, 'note_documento.get("piede")') = 0),
    NULL,
    '2) ogni standard stampa le note di testata: intestazione, sezione, piede');

SELECT is(
    (SELECT string_agg(o.codice, ', ' ORDER BY o.codice) FROM tmp_oggi o
      WHERE strpos(o.html_template, 'note_riga(r.get("note_prima")') = 0
         OR strpos(o.html_template, 'note_riga(r.get("note_dopo")') = 0),
    NULL,
    '3) ogni standard stampa le note di riga: note_prima e note_dopo');

SELECT is(
    (SELECT string_agg(o.codice, ', ' ORDER BY o.codice) FROM tmp_oggi o
      WHERE strpos(o.html_template, 'Note demo') > 0
         OR strpos(o.html_template, 'document context') > 0),
    NULL,
    '4) nessuno standard stampa i testi di prova del software');

SELECT is(
    (SELECT count(*)::integer
       FROM documenti.template_documenti_versioni v
      WHERE v.template_documento_id IN (SELECT template_id FROM tmp_tpl)
        AND v.stato = 'BOZZA'),
    0,
    '5) nessuna BOZZA sui sei standard');

SELECT is(
    (SELECT (strpos(o.html_template, 'r.get("riga_nr")') > 0)::text
            || '|' || (strpos(o.html_template, 'r.get("ordine")') > 0)::text
            || '|' || (strpos(o.html_template, 'r.get("note")') > 0)::text
       FROM tmp_oggi o WHERE o.codice = 'preventivo'),
    'true|false|false',
    '6) il preventivo stampa riga_nr, e non legge piu'' ordine ne'' note della riga');

SELECT * FROM finish();
ROLLBACK;
