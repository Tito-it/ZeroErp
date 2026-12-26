-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il file di una stampa porta il numero del documento.
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.15.
--   ChangeSet: 20261226-48.
--
-- Elenco test (plan 2):
--  1) i sei modelli standard hanno nel nome del file il segnaposto del loro documento:
--       il numero, e per l'offerta, che non ne ha uno, il codice
--  2) nessun altro standard nasce senza: un file senza il numero si confonde con gli altri
--
-- ⭐ Legge gli standard, non una popolazione: li portano i changeSet 20261020-13 ... -18,
--   presenti anche sul database ricostruito da zero.
-- ⚠️ Solo lo STANDARD: il nome nelle copie delle aziende lo scelgono loro. Che la chiave
--   del segnaposto ci sia nei dati della stampa lo sa il backend, non questo test.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(2);

SELECT results_eq(
    $$SELECT v.codice, count(t.id)::int
        FROM (VALUES ('contratto', '{contratto[numero]}'),
                     ('ddt_vendita', '{ddt[numero]}'),
                     ('fattura_vendita', '{fattura[numero]}'),
                     ('offerta_commerciale', '{offerta[codice]}'),
                     ('ordine_vendita', '{ordine[numero]}'),
                     ('preventivo', '{preventivo[numero]}')) v(codice, segnaposto)
        LEFT JOIN documenti.template_documenti t
               ON t.standard AND t.codice_interno = v.codice
              AND strpos(t.file_name_pattern, v.segnaposto) > 0
       GROUP BY v.codice
       ORDER BY v.codice COLLATE "C"$$,
    $$VALUES ('contratto', 1), ('ddt_vendita', 1), ('fattura_vendita', 1),
             ('offerta_commerciale', 1), ('ordine_vendita', 1), ('preventivo', 1)$$,
    '1) i sei standard portano il numero del documento, o il codice dell''offerta, nel nome del file');

SELECT is(
    (SELECT string_agg(t.codice_interno, ' ' ORDER BY t.codice_interno)
       FROM documenti.template_documenti t
      WHERE t.standard
        AND coalesce(t.file_name_pattern, '') !~ '\{\w+\[(numero|codice)\]\}'),
    NULL,
    '2) nessuno standard ha un nome di file senza il segnaposto del documento');

SELECT * FROM finish();
ROLLBACK;
