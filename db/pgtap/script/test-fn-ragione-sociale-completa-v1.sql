-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il nominativo di un soggetto in una sede sola: script.fn_ragione_sociale_completa.
--   script.fn_ragione_sociale_completa              il building block (20261208-03)
--   anagrafiche.soggetti.ragione_sociale_completa   la colonna generata lo usa (20261208-04)
--   anagrafiche.vw_iscrizioni_lista                 la lista delle domande lo usa (20261208-05)
-- Brief: brief-db-accessi-area-clienti §5.15.18, R-B6-1 (Tid, 2026-12-08).
--
-- Elenco test (plan 4):
--   1) IMMUTABLE (lo pretende la colonna generata) e BEGIN ATOMIC
--   2) la regola, sui valori: la ragione sociale vince; altrimenti cognome e
--      nome, senza spazi ai bordi; niente -> NULL
--   3) la colonna generata dei soggetti dipende dalla funzione (pg_depend, per
--      OID): la regola non ha una seconda copia nell'espressione
--   4) la vista delle domande dipende dalla funzione (pg_depend, per OID)
-- ------------------------------------------------------------
BEGIN;

-- pgtap-contesto: escluso — legge il catalogo e chiama una funzione pura: nessuna riga, nessuna policy.

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

SELECT is(
    (SELECT p.provolatile::text || '|' || (p.prosqlbody IS NOT NULL)
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.fn_ragione_sociale_completa(text, text, text)'::regprocedure),
    'i|true',
    '1. IMMUTABLE e BEGIN ATOMIC');

SELECT is(
    concat_ws('|',
        script.fn_ragione_sociale_completa('Acme S.r.l.', 'Rossi', 'Mario'),
        script.fn_ragione_sociale_completa(NULL, 'Rossi', 'Mario'),
        script.fn_ragione_sociale_completa(NULL, ' Rossi ', NULL),
        script.fn_ragione_sociale_completa(NULL, NULL, 'Mario'),
        coalesce(script.fn_ragione_sociale_completa(NULL, '', ' '), 'NULL'),
        coalesce(script.fn_ragione_sociale_completa(NULL, NULL, NULL), 'NULL')),
    'Acme S.r.l.|Rossi Mario|Rossi|Mario|NULL|NULL',
    '2. la ragione sociale vince; poi cognome e nome senza spazi ai bordi; niente e'' NULL');

SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_catalog.pg_attribute a
          JOIN pg_catalog.pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
          JOIN pg_catalog.pg_depend dep
            ON dep.classid = 'pg_catalog.pg_attrdef'::regclass
           AND dep.objid = d.oid
           AND dep.refclassid = 'pg_catalog.pg_proc'::regclass
           AND dep.refobjid = 'script.fn_ragione_sociale_completa(text, text, text)'::regprocedure
         WHERE a.attrelid = 'anagrafiche.soggetti'::regclass
           AND a.attname = 'ragione_sociale_completa'
           AND a.attgenerated = 's'),
    '3. la colonna generata anagrafiche.soggetti.ragione_sociale_completa e'' la funzione');

SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_catalog.pg_rewrite r
          JOIN pg_catalog.pg_depend dep
            ON dep.classid = 'pg_catalog.pg_rewrite'::regclass
           AND dep.objid = r.oid
           AND dep.refclassid = 'pg_catalog.pg_proc'::regclass
           AND dep.refobjid = 'script.fn_ragione_sociale_completa(text, text, text)'::regprocedure
         WHERE r.ev_class = 'anagrafiche.vw_iscrizioni_lista'::regclass),
    '4. la lista delle domande d''iscrizione legge il nominativo dalla funzione');

SELECT * FROM finish();
ROLLBACK;
