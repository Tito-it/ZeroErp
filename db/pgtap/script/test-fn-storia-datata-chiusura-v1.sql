-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-contesto: escluso — la funzione e' pura (IMMUTABLE, nessuna tabella), e il
--   resto legge solo il catalogo (pg_depend, pg_proc): nessuna policy da attraversare.
--
-- Test: script.fn_storia_datata_chiusura, la chiusura di una storia datata in
--   una sede sola, e i suoi lettori che non la ricopiano.
-- Brief: brief-db-immutabilita-parla-per-prima §11 (giro 4b, Q-G4-2 a)
-- ChangeSet: 20261207-32 (la funzione) · -33 (capability delle conversioni)
--            · -34 (vista della distinta) · -35, -37 (guard della distinta)
--            · -40 (guard della chiusura delle unita')
--
-- Elenco test (plan 9):
--  1) riga senza fine, iniziata da tempo: chiudibile, da ieri, di default oggi
--  2) riga che comincia domani: chiudibile, dal suo inizio (mai prima)
--  3) riga con fine futura: chiudibile, da ieri
--  4) riga che finisce oggi: chiudibile (la fine non e' ancora passata)
--  5) riga finita ieri: non chiudibile, nessuna data
--  6) riga senza inizio (NULL): chiudibile, da ieri
--  7) e' IMMUTABLE: il giorno lo passa chi chiama
--  8) ⭐ i lettori la chiamano (pg_depend: la capability BEGIN ATOMIC e la vista)
--  9) ⭐ i lettori la chiamano (corpo: i tre guard PL/pgSQL della chiusura)
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

-- La funzione su un giorno fisso: la regola non dipende dalla data operativa.
CREATE FUNCTION pg_temp.ch(p_dal date, p_al date) RETURNS text
LANGUAGE sql AS $f$
    SELECT format('%s|%s|%s', c.chiudibile, to_char(c.data_min_chiusura, 'YYYY-MM-DD'),
                  to_char(c.data_default_chiusura, 'YYYY-MM-DD'))
      FROM script.fn_storia_datata_chiusura(p_dal, p_al, DATE '2026-06-15') c
$f$;

SELECT is(pg_temp.ch(DATE '2026-01-01', NULL),
          't|2026-06-14|2026-06-15',
          '1) senza fine, iniziata da tempo: chiudibile da ieri, di default oggi');

SELECT is(pg_temp.ch(DATE '2026-06-16', NULL),
          't|2026-06-16|2026-06-16',
          '2) comincia domani: chiudibile dal suo inizio, mai prima');

SELECT is(pg_temp.ch(DATE '2026-01-01', DATE '2026-07-01'),
          't|2026-06-14|2026-06-15',
          '3) fine futura: chiudibile, la fine si anticipa fino a ieri');

SELECT is(pg_temp.ch(DATE '2026-01-01', DATE '2026-06-15'),
          't|2026-06-14|2026-06-15',
          '4) finisce oggi: ancora chiudibile');

SELECT is(pg_temp.ch(DATE '2026-01-01', DATE '2026-06-14'),
          'f||',
          '5) finita ieri: la storia e'' chiusa, nessuna data');

SELECT is(pg_temp.ch(NULL, NULL),
          't|2026-06-14|2026-06-15',
          '6) senza inizio: chiudibile da ieri');

SELECT is(
    (SELECT p.provolatile::text FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.fn_storia_datata_chiusura(date,date,date)'::regprocedure),
    'i',
    '7) e'' IMMUTABLE: il giorno lo passa chi chiama');

-- La capability BEGIN ATOMIC e la vista dipendono dalla funzione in pg_depend:
-- un corpo SQL-standard e una vista registrano chi chiamano (il testo no).
-- Si confrontano gli OID: il testo di regprocedure/regclass dipende dal search_path.
SELECT set_eq(
    $$SELECT COALESCE(p.oid, v.ev_class)
        FROM pg_catalog.pg_depend d
        LEFT JOIN pg_catalog.pg_proc p
               ON d.classid = 'pg_catalog.pg_proc'::regclass AND p.oid = d.objid
        LEFT JOIN pg_catalog.pg_rewrite v
               ON d.classid = 'pg_catalog.pg_rewrite'::regclass AND v.oid = d.objid
       WHERE d.refclassid = 'pg_catalog.pg_proc'::regclass
         AND d.refobjid = 'script.fn_storia_datata_chiusura(date,date,date)'::regprocedure
         AND d.deptype = 'n'$$,
    $$VALUES ('catalogo.fn_uom_conversione_capability(date,date)'::regprocedure::oid),
             ('catalogo.vw_articoli_componenti_dettaglio'::regclass::oid)$$,
    '8) la capability delle conversioni e la vista della distinta la chiamano (pg_depend)');

-- I guard PL/pgSQL non registrano dipendenze: si legge il corpo, per funzione.
-- Si contano quelli che NON la chiamano: deve essere nessuno.
SELECT is(
    (SELECT COALESCE(array_agg(p.proname::text ORDER BY p.proname), ARRAY[]::text[])
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('catalogo.trgfn_articoli_componenti_guard_legame_chiuso()'::regprocedure,
                      'catalogo.trgfn_articoli_componenti_guard_chiusura()'::regprocedure,
                      'catalogo.trgfn_uom_guard_chiusura()'::regprocedure)
        AND p.prosrc NOT LIKE '%script.fn_storia_datata_chiusura(%'),
    ARRAY[]::text[],
    '9) i tre guard della chiusura la chiamano (corpo)');

SELECT * FROM finish();
ROLLBACK;
