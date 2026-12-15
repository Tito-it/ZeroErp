-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: E_SOGGETTO_NO_CONTATTI porta il bersaglio SOGGETTO, dai due guard
--       che lo sollevano: l'operatore, dal rifiuto, apre il soggetto e ne
--       corregge i contatti
-- ChangeSet: 20261212-10 (anagrafiche.trgfn_soggetti_guard_soggetto_contatti),
--            20261212-11 (anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti)
-- Brief: brief-db-accessi-area-clienti-residui, R-RS-4 (D-RS-3)
--
-- ⭐ Ogni guard si prova da solo. Alla nascita del soggetto i guard differiti
--   sono tre (dati societari, indirizzi, contatti) e scattano insieme: si
--   rende IMMEDIATE il solo vincolo dei contatti, e la madre del soggetto,
--   che scrive il contatto nell'istruzione dopo la testata, lo fa parlare.
--   Il contatto che se ne va si prova su un soggetto costruito dal builder,
--   che ha un contatto solo.
--
-- Elenco test (plan 6):
--   La nascita
--    1) il soggetto senza contatto: E_SOGGETTO_NO_CONTATTI
--    2) ... col bersaglio SOGGETTO del soggetto che nasce, uno solo
--   Il contatto che se ne va
--    3) l'ultimo contatto cancellato: E_SOGGETTO_NO_CONTATTI
--    4) ... col bersaglio SOGGETTO del soggetto che il contatto lascia
--   Il vocabolario
--    5) i due guard chiedono il bersaglio a script.fn_bersaglio_di_riga
--    6) SOGGETTO e' un tipo dichiarato e non obsoleto di config.tipi_entita
-- ------------------------------------------------------------
BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- Il rifiuto, nei canali che il backend legge: il codice e il bersaglio.
CREATE FUNCTION pg_temp.rifiuto(p_sql text) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v_c text; v_d text;
BEGIN
    EXECUTE p_sql;
    RETURN NULL;
EXCEPTION WHEN SQLSTATE 'P0001' THEN
    GET STACKED DIAGNOSTICS v_c = CONSTRAINT_NAME, v_d = PG_DATATYPE_NAME;
    RETURN jsonb_build_object('codice', v_c, 'bersaglio', NULLIF(v_d, ''));
END $$;

-- ============================================================
-- 1-2) La nascita: il solo vincolo dei contatti e' IMMEDIATE
-- ============================================================
SET CONSTRAINTS ALL DEFERRED;
SET CONSTRAINTS anagrafiche.trg_soggetti_def_guard_soggetto_contatti_ins IMMEDIATE;

CREATE TEMP TABLE _nascita AS
SELECT pg_temp.rifiuto(format(
    'SELECT anagrafiche.fn_crea_soggetto_pg(p_ragione_sociale => %L, p_tipo_soggetto_dettaglio_id => 5, '
    'p_email => %L, p_codice_fiscale => %L, p_partita_iva => %L, p_stato_iso2 => %L)',
    'Nascita senza contatti pgTAP', 'pgtap@example.com', v.piva, v.piva, 'IT')) AS r
  FROM (SELECT dbops.fn_pgtap_piva_libera() AS piva) v;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT is((SELECT r ->> 'codice' FROM _nascita), 'E_SOGGETTO_NO_CONTATTI',
    '1) il soggetto senza contatto: E_SOGGETTO_NO_CONTATTI');

SELECT matches((SELECT r ->> 'bersaglio' FROM _nascita),
    '^SOGGETTO:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    '2) ... col bersaglio SOGGETTO del soggetto che nasce, uno solo');

-- ============================================================
-- 3-4) Il contatto che se ne va
-- ============================================================
CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Senzacontatti') AS id;

CREATE TEMP TABLE _via AS
SELECT pg_temp.rifiuto(format('DELETE FROM anagrafiche.contatti WHERE soggetto_id = %L',
                              (SELECT id FROM _s))) AS r;

SELECT is((SELECT r ->> 'codice' FROM _via), 'E_SOGGETTO_NO_CONTATTI',
    '3) l''ultimo contatto cancellato: E_SOGGETTO_NO_CONTATTI');

SELECT is((SELECT r ->> 'bersaglio' FROM _via), 'SOGGETTO:' || (SELECT id FROM _s)::text,
    '4) ... col bersaglio SOGGETTO del soggetto che il contatto lascia');

-- ============================================================
-- 5-6) Il vocabolario
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname, ', ' ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('anagrafiche.trgfn_soggetti_guard_soggetto_contatti'::regproc,
                      'anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti'::regproc)
        AND p.prosrc ~ 'script\.fn_bersaglio_di_riga\(''anagrafiche'', ''soggetti'',\s*''id'''),
    'trgfn_contatti_guard_soggetto_senza_contatti, trgfn_soggetti_guard_soggetto_contatti',
    '5) i due guard chiedono il bersaglio a script.fn_bersaglio_di_riga');

SELECT is(
    (SELECT count(*)::int
       FROM config.tipi_entita te
      WHERE te.codice = 'SOGGETTO'
        AND te.tabella = 'anagrafiche.soggetti'
        AND te.key_selector = 'id'
        AND NOT script.fn_e_obsoleto(te.obsoleto_dal)),
    1,
    '6) SOGGETTO e'' un tipo dichiarato e non obsoleto di config.tipi_entita');

SELECT * FROM finish();
ROLLBACK;
