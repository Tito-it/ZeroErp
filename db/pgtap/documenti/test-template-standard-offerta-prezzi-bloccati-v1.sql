-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- L'offerta stampata dice che cosa succede ai prezzi dopo la firma: lo
--   standard dell'offerta, nella versione che si stampa oggi, legge
--   offerta.listino.prezzi_bloccati e porta le due frasi, nella forma dei
--   dati che ha la chiave.
--   Brief: brief-db-listino-versione-chiusa-dalle-date §17.12 (P-4, D-11 (a),
--   D-12). ChangeSet 20261217-32.
--
-- Elenco test (plan 4):
--  1) ⭐ lo standard dell'offerta ha una sola versione che si stampa oggi
--       (PUBBLICATA, attiva, valida alla data operativa), almeno in forma 4
--  2) ...legge offerta.listino.prezzi_bloccati
--  3) ...porta le due frasi di D-12, prezzi bloccati e prezzi col listino
--  4) ...le scrive solo se l'offerta ha un listino, dentro le condizioni
--
-- ⭐ Legge lo standard, non una popolazione: lo porta il changeSet
--   20261217-32, presente anche sul database ricostruito da zero.
-- ⚠️ Il render (Jinja) non si prova qui: lo fa il backend. Qui si presidia
--   che il testo che il render legge ci sia.
-- ⚠️ Solo lo STANDARD: le copie degli emittenti sono dati dell'applicazione.
-- ⚠️ La forma esatta la tiene test-template-standard-note-di-stampa-v1: qui
--   si asserisce «almeno 4».
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

-- Le versioni dello standard che si stampano oggi (la scelta del backend).
CREATE TEMP TABLE tmp_oggi AS
SELECT v.versione_contesto, v.html_template
  FROM documenti.template_documenti t
  JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id
  JOIN documenti.tipi_documento_output o ON o.id = t.tipo_documento_output_id
  JOIN documenti.template_documenti_versioni v ON v.template_documento_id = t.id
 WHERE t.standard
   AND s.codice_interno = 'OFFERTA_COMMERCIALE'
   AND o.codice_interno = 'OFFERTA_COMMERCIALE'
   AND t.codice_interno = 'offerta_commerciale'
   AND v.stato = 'PUBBLICATA'
   AND v.attivo
   AND v.validita @> script.fn_data_operativa();

SELECT is(
    (SELECT count(*)::integer || '|' || (min(versione_contesto) >= 4)::text FROM tmp_oggi),
    '1|true',
    '1) lo standard dell''offerta: una sola versione che si stampa oggi, almeno in forma 4');

SELECT ok(
    (SELECT strpos(html_template, '{% if offerta.listino.prezzi_bloccati') > 0 FROM tmp_oggi),
    '2) legge offerta.listino.prezzi_bloccati');

SELECT ok(
    (SELECT strpos(regexp_replace(html_template, '\s+', ' ', 'g'),
                   'I prezzi restano quelli di questa versione del listino per tutta la durata del contratto.') > 0
        AND strpos(regexp_replace(html_template, '\s+', ' ', 'g'),
                   'I prezzi seguono il listino: una versione nuova li cambia dal suo primo giorno.') > 0
       FROM tmp_oggi),
    '3) porta le due frasi: prezzi bloccati e prezzi col listino');

-- La frase sta nella sezione delle condizioni, sotto la condizione del listino.
SELECT ok(
    (SELECT substring(html_template FROM '<section class="conditions">(.*?)</section>')
            ~ '\{%-? if offerta\.listino\.codice or offerta\.listino\.descrizione %\}.*prezzi_bloccati'
       FROM tmp_oggi),
    '4) le frasi stanno nelle condizioni, solo se l''offerta ha un listino');

SELECT * FROM finish();
ROLLBACK;
