-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_get_stato_testata_documento legge testata, stato ed etichetta dal
--   catalogo (20261223-53), e script.fn_doc_etichetta ne rende il testo col suo
--   ripiego (20261223-54).
--
-- ⭐ I casi si costruiscono: un ordine e un preventivo fabbricati dai builder, e
--   degli id che nessuna testata ha. Dal database si legge solo il catalogo di seed
--   (config.sorgenti e la mappa script.fn_doc_stato_modello), che e' il contratto:
--   il test 3 chiede che OGNI sorgente la cui testata sta nella mappa si legga, cosi'
--   una testata nuova o un label_selector sbagliato si vedono qui.
--
-- Elenco test (plan 14):
--   La forma
--    1) il lettore: una firma, SECURITY DEFINER col suo search_path, STABLE, l'app lo esegue
--    2) fn_doc_etichetta: una firma, INVOKER, STABLE, l'app la esegue
--   Il catalogo
--    3) ⭐ ogni sorgente con la testata nella mappa si legge senza errore (zero righe
--       su un id che non c'e'), e fra loro ci sono le otto testate di vendita
--    4) la fattura, che sta nella mappa e nelle sorgenti, non e' piu' rifiutata
--    5) un codice che non e' una sorgente: E_DOC_TIPO_NON_GESTITO
--    6) il seed ha sorgenti con una testata fuori dalla mappa: il caso esiste
--    7) ...e per ognuna il lettore risponde E_DOC_TIPO_NON_GESTITO
--    8) id NULL o <= 0: zero righe, anche per un codice non gestito
--   Il documento costruito
--    9) ordine in bozza: stato, etichetta = parola della sorgente (config.sorgenti.etichetta)
--       + numero o #id, nata in questa transazione
--   10) preventivo: l'etichetta porta la revisione
--   11) la mail: zero righe su un id che non c'e', senza passare dal catalogo
--   fn_doc_etichetta
--   12) testata presente: l'etichetta del lettore
--   13) testata assente: la parola della sorgente e l'id
--   14) id NULL: NULL
--
-- ROLLBACK in coda.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _t_doc (tipo text, id bigint);
INSERT INTO _t_doc SELECT 'ORDINE', o.ordine_id FROM dbops.fn_pgtap_crea_ordine_con_righe('stato testata dal catalogo', 'DRAFT') o;
INSERT INTO _t_doc SELECT 'PREVENTIVO', p.preventivo_id FROM dbops.fn_pgtap_crea_preventivo('stato testata dal catalogo', 'DRAFT') p;

-- Un id che nessuna testata ha.
CREATE FUNCTION pg_temp.id_assente() RETURNS bigint LANGUAGE sql IMMUTABLE
AS $$ SELECT 9000000000000000000::bigint $$;

-- Il codice di un rifiuto (fn_log_and_raise_error lo mette in CONSTRAINT_NAME).
CREATE FUNCTION pg_temp.codice_di(p_sql text) RETURNS text AS $$
DECLARE v_cod text;
BEGIN
  EXECUTE p_sql;
  RETURN 'PASSA';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
  RETURN COALESCE(NULLIF(v_cod, ''), 'SQLSTATE:' || SQLSTATE);
END $$ LANGUAGE plpgsql;

-- ============================================================
-- 1-2 La forma
-- ============================================================
SELECT is(
    (SELECT count(*)::text || '/' || bool_and(p.prosecdef)::text || '/' || min(p.provolatile::text) || '/'
            || bool_and(p.proconfig @> ARRAY['search_path=pg_catalog, public, pg_temp'])::text || '/'
            || bool_and(has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))::text
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname = 'fn_get_stato_testata_documento'),
    '1/true/s/true/true',
    '1) fn_get_stato_testata_documento: una firma, SECURITY DEFINER col search_path stretto, STABLE, l''app la esegue');

SELECT is(
    (SELECT count(*)::text || '/' || bool_and(NOT p.prosecdef)::text || '/' || min(p.provolatile::text) || '/'
            || bool_and(has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))::text
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname = 'fn_doc_etichetta'),
    '1/true/s/true',
    '2) fn_doc_etichetta: una firma, INVOKER, STABLE, l''app la esegue');

-- ============================================================
-- 3-7 Il catalogo
-- ============================================================
-- Le sorgenti la cui testata sta nella mappa degli stati: il seed, che e' il contratto.
CREATE TEMP TABLE _t_sorgenti AS
SELECT so.codice_interno, so.target_table
  FROM config.sorgenti so
 WHERE so.target_table IS NOT NULL
   AND EXISTS (SELECT 1 FROM script.fn_doc_stato_modello(so.target_table));

SELECT is(
    (SELECT string_agg(s.codice_interno || '=' || pg_temp.codice_di(format(
                'SELECT count(*) FROM script.fn_get_stato_testata_documento(%L, %s)',
                s.codice_interno, pg_temp.id_assente())), ' ' ORDER BY s.codice_interno)
              FILTER (WHERE pg_temp.codice_di(format(
                'SELECT count(*) FROM script.fn_get_stato_testata_documento(%L, %s)',
                s.codice_interno, pg_temp.id_assente())) <> 'PASSA')
       FROM _t_sorgenti s) IS NULL
    AND (SELECT count(*) FROM _t_sorgenti s
          WHERE s.target_table IN ('vendite.preventivi'::regclass, 'vendite.offerte_commerciali'::regclass,
                                   'vendite.contratti'::regclass, 'vendite.ordini'::regclass,
                                   'vendite.ddt'::regclass, 'vendite.resi'::regclass,
                                   'vendite.commesse'::regclass, 'vendite.fatture'::regclass)) = 8,
    true,
    '3) ogni sorgente con la testata nella mappa si legge senza errore, e le otto testate di vendita ci sono');

SELECT is(
    pg_temp.codice_di(format('SELECT count(*) FROM script.fn_get_stato_testata_documento(%L, %s)',
                             (SELECT s.codice_interno FROM _t_sorgenti s
                               WHERE s.target_table = 'vendite.fatture'::regclass),
                             pg_temp.id_assente())),
    'PASSA',
    '4) la fattura sta nella mappa e nelle sorgenti: il lettore la legge');

SELECT is(
    pg_temp.codice_di($q$ SELECT count(*) FROM script.fn_get_stato_testata_documento('PGTAP_NON_E_UNA_SORGENTE', 1) $q$),
    'E_DOC_TIPO_NON_GESTITO',
    '5) un codice che non e'' una sorgente: E_DOC_TIPO_NON_GESTITO');

-- Una sorgente con la testata fuori dalla mappa: dal seed (gli acquisti, le distinte,
--   le ricevute hanno una testata e non hanno una matrice di stati nella mappa).
SELECT isnt(
    (SELECT count(*)::integer FROM config.sorgenti so
      WHERE so.target_table IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM script.fn_doc_stato_modello(so.target_table))),
    0,
    '6) il seed ha sorgenti con una testata che la mappa degli stati non ha: il caso esiste');

SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.codice_di(format(
                'SELECT count(*) FROM script.fn_get_stato_testata_documento(%L, 1)', so.codice_interno)), ',')
       FROM config.sorgenti so
      WHERE so.target_table IS NOT NULL
        AND so.codice_interno <> 'EMAIL'
        AND NOT EXISTS (SELECT 1 FROM script.fn_doc_stato_modello(so.target_table))),
    'E_DOC_TIPO_NON_GESTITO',
    '7) una sorgente la cui testata non sta nella mappa degli stati: E_DOC_TIPO_NON_GESTITO');

SELECT is(
    (SELECT count(*) FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', NULL))::text || '/'
    || (SELECT count(*) FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', 0))::text || '/'
    || (SELECT count(*) FROM script.fn_get_stato_testata_documento('PGTAP_NON_E_UNA_SORGENTE', NULL))::text,
    '0/0/0',
    '8) id NULL o <= 0: zero righe, prima di guardare il codice');

-- ============================================================
-- 8-11 Il documento costruito
-- ============================================================
SELECT is(
    (SELECT t.stato || '|' || t.etichetta || '|' || t.nata_in_transazione::text
       FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', (SELECT id FROM _t_doc WHERE tipo = 'ORDINE')) t),
    (SELECT s.codice_interno || '|' || so.etichetta || ' ' || COALESCE(o.numero, '#' || o.id::text) || '|true'
       FROM vendite.ordini o
       JOIN config.stati_doc_ordini s ON s.id = o.stato_doc_ordine_id
      CROSS JOIN config.sorgenti so
      WHERE o.id = (SELECT id FROM _t_doc WHERE tipo = 'ORDINE')
        AND so.codice_interno = 'ORDINE_VENDITA'),
    '9) ordine in bozza: lo stato, «<parola> <numero o #id>», nata in questa transazione');

SELECT is(
    (SELECT t.stato || '|' || t.etichetta
       FROM script.fn_get_stato_testata_documento('PREVENTIVO', (SELECT id FROM _t_doc WHERE tipo = 'PREVENTIVO')) t),
    (SELECT s.codice_interno || '|' || so.etichetta || ' ' || p.numero || ' rev. ' || p.rev::text
       FROM vendite.preventivi p
       JOIN config.stati_doc_preventivi s ON s.id = p.stato_doc_preventivo_id
      CROSS JOIN config.sorgenti so
      WHERE p.id = (SELECT id FROM _t_doc WHERE tipo = 'PREVENTIVO')
        AND so.codice_interno = 'PREVENTIVO'),
    '10) preventivo: lo stato, e l''etichetta porta la revisione');

SELECT is(
    (SELECT count(*)::integer FROM script.fn_get_stato_testata_documento('EMAIL', pg_temp.id_assente())),
    0,
    '11) la mail: zero righe su un id che non c''e''');

-- ============================================================
-- 12-14 fn_doc_etichetta
-- ============================================================
SELECT is(
    script.fn_doc_etichetta('PREVENTIVO', (SELECT id FROM _t_doc WHERE tipo = 'PREVENTIVO')),
    (SELECT t.etichetta
       FROM script.fn_get_stato_testata_documento('PREVENTIVO', (SELECT id FROM _t_doc WHERE tipo = 'PREVENTIVO')) t),
    '12) testata presente: l''etichetta del lettore');

SELECT is(
    script.fn_doc_etichetta('ORDINE_VENDITA', pg_temp.id_assente()),
    (SELECT so.etichetta FROM config.sorgenti so WHERE so.codice_interno = 'ORDINE_VENDITA')
    || ' #' || pg_temp.id_assente()::text,
    '13) testata assente: la parola della sorgente e l''id');

SELECT is(
    script.fn_doc_etichetta('ORDINE_VENDITA', NULL),
    NULL,
    '14) id NULL: NULL');

SELECT * FROM finish();
ROLLBACK;
