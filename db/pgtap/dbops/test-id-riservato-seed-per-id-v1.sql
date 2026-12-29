-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- L'ID DELLE TABELLE SEMINATE PER ID E' DIVISO FRA PROGRAMMA E INSTALLAZIONE
--   dbops.seed_tabelle_per_id, dbops.fn_tabelle_id_riservato() e il passo
--   90_end/20261228-16.
--
-- Elenco test (plan 9):
-- 1) la funzione del perimetro esiste
-- 2) il registro esiste
-- 3) il perimetro contiene una tabella del pannello col lucchetto sul codice
--    (config.utilities), una senza (catalogo.unita_misura) e una fuori dal
--    pannello (anagrafiche.categorie_clienti)
-- 4) ogni riga del registro e' una tabella viva con l'id intero
-- 5) nessuna tabella del perimetro in cui il pannello accetta righe nuove ha
--    l'id senza generatore
-- 6) dove l'id e' smallint la soglia e' 10000
-- 7) dove l'id e' integer o bigint la soglia e' 100000
-- 8) postura: nessuna sequenza del perimetro e' sotto la sua soglia
-- 9) comportamento: una riga inserita senza id nasce dalla soglia in su
--
-- Scopo:
--  - una riga nuova del seed (id scritto, sotto soglia: lo presidia
--    scripts/guardrail_forme_changeset.py, regola csv-id-sopra-soglia) non
--    arriva mai sull'id di una riga creata dall'installazione;
--  - il perimetro e' il registro, e che il registro dica tutte le tabelle
--    seminate per id lo presidia lo stesso guardrail (regola
--    seed-id-non-iscritto): una tabella iscritta dopo cade nelle asserzioni
--    4, 5 e 8 senza toccare il test.
--
-- Dal database il test legge il registro, il catalogo di seed
--   (config.tabelle_gestibili) e il catalogo di sistema; la riga di prova se la
--   costruisce.
-- ⚠️ Asserzione 8: `pg_sequences.last_value` e' NULL per una sequenza mai
--   chiamata e per una su cui chi legge non ha privilegi. Tutti e due i casi
--   contano come «sotto soglia»: il passo lascia ogni sequenza chiamata.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

-- ============================================================
-- Asserzioni sul perimetro
-- ============================================================
SELECT has_function('dbops', 'fn_tabelle_id_riservato', ARRAY[]::text[],
    '1) dbops.fn_tabelle_id_riservato() esiste');

SELECT has_table('dbops', 'seed_tabelle_per_id',
    '2) dbops.seed_tabelle_per_id esiste');

SELECT is(
    (SELECT count(*)::integer
       FROM dbops.fn_tabelle_id_riservato() t
      WHERE (t.schema_tabella, t.nome_tabella) IN (('config', 'utilities'),
                                                   ('catalogo', 'unita_misura'),
                                                   ('anagrafiche', 'categorie_clienti'))),
    3,
    '3) il perimetro contiene config.utilities, catalogo.unita_misura e anagrafiche.categorie_clienti');

SELECT is(
    (SELECT string_agg(r.schema_name || '.' || r.table_name, ', '
                       ORDER BY r.schema_name, r.table_name)
       FROM dbops.seed_tabelle_per_id r
      WHERE NOT EXISTS (SELECT 1
                          FROM dbops.fn_tabelle_id_riservato() t
                         WHERE t.schema_tabella = r.schema_name
                           AND t.nome_tabella = r.table_name)),
    NULL::text,
    '4) ogni riga del registro e'' una tabella viva con l''id intero');

SELECT is(
    (SELECT string_agg(t.schema_tabella || '.' || t.nome_tabella, ', '
                       ORDER BY t.schema_tabella, t.nome_tabella)
       FROM dbops.fn_tabelle_id_riservato() t
       JOIN config.tabelle_gestibili tg
         ON tg.schema_tabella = t.schema_tabella
        AND tg.nome_tabella = t.nome_tabella
      WHERE t.sequenza IS NULL
        AND tg.pannello
        AND tg.ammette_righe_nuove),
    NULL::text,
    '5) dove il pannello accetta righe nuove l''id ha un generatore');

SELECT is(
    (SELECT t.primo_id_installazione
       FROM dbops.fn_tabelle_id_riservato() t
      WHERE t.schema_tabella = 'pagamenti'
        AND t.nome_tabella = 'vendite_contabili_stati'),
    10000::bigint,
    '6) id smallint (pagamenti.vendite_contabili_stati): la soglia e'' 10000');

SELECT is(
    (SELECT t.primo_id_installazione
       FROM dbops.fn_tabelle_id_riservato() t
      WHERE t.schema_tabella = 'config'
        AND t.nome_tabella = 'aspetti_beni'),
    100000::bigint,
    '7) id bigint (config.aspetti_beni): la soglia e'' 100000');

-- ============================================================
-- Postura: le sequenze
-- ============================================================
SELECT is(
    (SELECT string_agg(t.schema_tabella || '.' || t.nome_tabella
                         || ' (' || COALESCE(ps.last_value::text, 'mai chiamata o non leggibile') || ')',
                       ', ' ORDER BY t.schema_tabella, t.nome_tabella)
       FROM dbops.fn_tabelle_id_riservato() t
       LEFT JOIN pg_catalog.pg_sequences ps
         ON format('%I.%I', ps.schemaname, ps.sequencename) = t.sequenza
      WHERE t.sequenza IS NOT NULL
        AND (ps.last_value IS NULL OR ps.last_value < t.primo_id_installazione - 1)),
    NULL::text,
    '8) nessuna sequenza del perimetro e'' sotto la soglia dell''installazione');

-- ============================================================
-- Comportamento: la riga senza id, come la scrive l'installazione
-- ============================================================
CREATE TEMP TABLE _riga_nuova ON COMMIT DROP AS
WITH nuova AS (
    INSERT INTO config.aspetti_beni (codice, descrizione)
    VALUES ('PGTAP_ID_RISERV', 'pgTAP: riga nata senza id')
    RETURNING id
)
SELECT id FROM nuova;

SELECT cmp_ok(
    (SELECT id FROM _riga_nuova),
    '>=',
    100000::bigint,
    '9) una riga inserita senza id in config.aspetti_beni nasce dalla soglia in su');

SELECT * FROM finish();
ROLLBACK;
