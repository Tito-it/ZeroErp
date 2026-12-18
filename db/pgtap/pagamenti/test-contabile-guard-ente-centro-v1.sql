-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il canale di una distinta e il suo centro di riscossione dicono la
--       stessa cosa — pagamenti.trgfn_vendite_contabili_guard_ente_centro
--
-- Elenco test (plan 8):
--  1) fixture: un canale col centro BANCA
--  2) una distinta col canale e il SUO centro nasce
--  3) 🔴 col canale e un ALTRO centro: E_CONTABILE_CENTRO_ENTE_INCOERENTE
--  4) 🔴 un canale senza centro non nasce (NOT NULL)
--  5) 🔴 il centro di una distinta non cambia: E_CONTABILE_IDENTITA_IMMUTABILE (il lucchetto parla
--     prima del guard)
--  6) senza canale il guard tace: qualunque centro di cassa (gli interni li ferma
--     trgfn_vendite_contabili_guard_centro_interno, provato in test-distinta-giro-2a-v1)
--  7) 🔴 dare dopo a quella distinta un canale di un altro centro: E_CONTABILE_CENTRO_ENTE_INCOERENTE
--  8) Cleanup
--
-- La testata e' di sola lettura per l'app: le distinte nascono e cambiano dalla fixture
-- dbops.fn_pgtap_scrivi_pagamenti, e i trigger giudicano come sempre.
--
-- Scopo:
--  - il centro di riscossione di una distinta che arriva da un canale lo
--    decide il CANALE: due valori che possono divergere sono due verita', e
--    la distinta direbbe di essere arrivata da una parte quando il canale
--    dice un'altra (3, 5). Il guard scatta anche sull'UPDATE (5);
--  - un canale senza centro non esiste: lo rifiuta la colonna (4);
--  - la distinta senza canale — manuale, interna — non e' affare di questo
--    guard (6);
--  - ⚠️ il canale si crea come nell'applicazione, sul conto di incasso
--    dell'azienda (banca con ruolo BANK_B, filiale, conto, legame INCASSO),
--    come in rls/test-rls-pagamenti-perimetro.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- Il codice del rifiuto (campo CONSTRAINT dell'eccezione)
-- ============================================================
CREATE FUNCTION pg_temp.codice_rifiuto(p_sql text)
RETURNS text
LANGUAGE plpgsql
AS $fn$
DECLARE
    v_codice text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN 'NESSUN_RIFIUTO';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
        RETURN COALESCE(NULLIF(v_codice, ''), 'SQLSTATE ' || SQLSTATE);
    END;
END;
$fn$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_costanti AS
SELECT 'pgtap_contabile_guard_ente_centro'::text AS test_scope;

-- La banca e la sua filiale: il soggetto-ruolo di una filiale DEVE essere una
-- banca (trgfn_bank_guard_ruolo_bank_branches pretende BANK_B).
CREATE TEMP TABLE tmp_banca AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Banca pgTAP guard ente centro'),
           'BANK_B'::character varying) AS banca_sr_id;

CREATE TEMP TABLE tmp_filiale AS
WITH b AS (
    INSERT INTO anagrafiche.bank_branches
        (soggetto_ruolo_id, bank_code, branch_code, name)
    SELECT banca_sr_id, '09999', lpad((banca_sr_id % 100000)::text, 5, '0'), 'Filiale pgTAP guard ente centro'
      FROM tmp_banca
    RETURNING id
)
SELECT id AS bank_branch FROM b;

-- Il conto di incasso dell'azienda.
CREATE TEMP TABLE tmp_legame AS
WITH conto AS (
  INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo, meta)
  SELECT dbops.fn_pgtap_iban(f.bank_branch, 'GUARDENTE1'), f.bank_branch, true,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))
    FROM tmp_filiale f
  RETURNING id
), legame AS (
  INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
      (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, meta)
  SELECT m.soggetto_ruolo_id, c.id, 'INCASSO', false,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))
    FROM conto c CROSS JOIN _mondo m
  RETURNING id
)
SELECT id AS legame_id FROM legame;

CREATE TEMP TABLE tmp_refs AS
SELECT (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1)          AS centro_banca_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'CASSA' ORDER BY c.id LIMIT 1)  AS centro_altro_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'BOZZA' ORDER BY s.id LIMIT 1)                               AS d_bozza;

-- Il canale col centro BANCA. Lo scrive la fixture: l'app legge soltanto enti_incasso.
CREATE FUNCTION pg_temp.canale(p_codice text, p_centro bigint) RETURNS jsonb LANGUAGE sql AS $fn$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.enti_incasso',
             jsonb_build_object('codice', p_codice, 'descrizione', 'canale pgtap guard ente centro',
                                'tipo', 'ALTRO', 'attivo', true,
                                'soggetto_ruolo_conto_bancario_id', (SELECT legame_id FROM tmp_legame),
                                'centro_riscossione_id', p_centro,
                                'meta', jsonb_build_object('test_scope',
                                            (SELECT test_scope FROM tmp_costanti))))
$fn$;

CREATE TEMP TABLE tmp_enti AS
SELECT (pg_temp.canale('PGTAP_ENTE_CENTRO_CB', r.centro_banca_id) ->> 'id')::bigint AS id,
       'CB'::text AS et
  FROM tmp_refs r;

SELECT ok(
    (SELECT centro_banca_id IS NOT NULL AND centro_altro_id IS NOT NULL
            AND centro_banca_id <> centro_altro_id FROM tmp_refs)
    AND (SELECT count(*) = 1 FROM tmp_enti),
    '1) fixture: un canale col centro BANCA, e due centri diversi');

-- ============================================================
-- 2-4. Alla nascita
-- ============================================================
CREATE FUNCTION pg_temp.sql_distinta(p_ente_id bigint, p_centro_id bigint)
RETURNS text
LANGUAGE sql
AS $fn$
    SELECT format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
              jsonb_build_object('centro_riscossione_id', %s, 'ente_incasso_id', %s,
                                 'data_contabile', script.fn_data_operativa(),
                                 'data_registrazione', script.fn_data_operativa(),
                                 'stato_id', %s, 'origine', 'MANUALE',
                                 'meta', jsonb_build_object('test_scope', 'pgtap_contabile_guard_ente_centro')))$q$,
        p_centro_id, COALESCE(p_ente_id::text, 'NULL'), (SELECT d_bozza FROM tmp_refs));
$fn$;

SELECT is(
    pg_temp.codice_rifiuto(pg_temp.sql_distinta(
        (SELECT id FROM tmp_enti WHERE et = 'CB'), (SELECT centro_banca_id FROM tmp_refs))),
    'NESSUN_RIFIUTO',
    '2) una distinta col canale e il SUO centro nasce');

SELECT is(
    pg_temp.codice_rifiuto(pg_temp.sql_distinta(
        (SELECT id FROM tmp_enti WHERE et = 'CB'), (SELECT centro_altro_id FROM tmp_refs))),
    'E_CONTABILE_CENTRO_ENTE_INCOERENTE',
    '3) col canale e un ALTRO centro: rifiutata, il centro lo decide il canale');

SELECT throws_ok(
    $q$SELECT pg_temp.canale('PGTAP_ENTE_CENTRO_CN', NULL)$q$,
    '23502', NULL,
    '4) un canale senza centro non nasce: la distinta trova sempre il centro da confrontare');

-- ============================================================
-- 5. Dopo la nascita
-- ============================================================
-- ⚠️ Il centro e' dell'identita' della distinta (lucchetto in a03): non cambia, e il
--   lucchetto parla prima del guard. Il guard sull'UPDATE si raggiunge dal canale (7).
SELECT is(
    pg_temp.codice_rifiuto(format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
              jsonb_build_object('centro_riscossione_id', %s),
              jsonb_build_object('id', (SELECT c.id FROM pagamenti.vendite_contabili c
                                         WHERE c.ente_incasso_id = %s
                                           AND c.meta ->> 'test_scope' = 'pgtap_contabile_guard_ente_centro')))$q$,
        (SELECT centro_altro_id FROM tmp_refs), (SELECT id FROM tmp_enti WHERE et = 'CB'))),
    'E_CONTABILE_IDENTITA_IMMUTABILE',
    '5) il centro di una distinta col canale non cambia: lo ferma il lucchetto dell''identita''');

-- ============================================================
-- 6. Senza canale
-- ============================================================
SELECT is(
    pg_temp.codice_rifiuto(pg_temp.sql_distinta(NULL, (SELECT centro_altro_id FROM tmp_refs))),
    'NESSUN_RIFIUTO',
    '6) senza canale il guard tace: il centro della distinta lo sceglie chi la apre');

-- La distinta del 6 (centro CASSA, senza canale) riceve il canale del centro BANCA.
SELECT is(
    pg_temp.codice_rifiuto(format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
              jsonb_build_object('ente_incasso_id', %s),
              jsonb_build_object('id', (SELECT c.id FROM pagamenti.vendite_contabili c
                                         WHERE c.ente_incasso_id IS NULL
                                           AND c.centro_riscossione_id = %s
                                           AND c.meta ->> 'test_scope' = 'pgtap_contabile_guard_ente_centro')))$q$,
        (SELECT id FROM tmp_enti WHERE et = 'CB'), (SELECT centro_altro_id FROM tmp_refs))),
    'E_CONTABILE_CENTRO_ENTE_INCOERENTE',
    '7) dare dopo a una distinta un canale di un altro centro: rifiutato anche sull''UPDATE');

-- ============================================================
-- Cleanup
-- ============================================================
SELECT ok(true, '8) Cleanup: la transazione viene annullata, nessun residuo');

SELECT * FROM finish();
ROLLBACK;
