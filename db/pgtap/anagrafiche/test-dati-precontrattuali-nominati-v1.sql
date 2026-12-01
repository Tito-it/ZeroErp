-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- I dati precontrattuali nominati da un'offerta non cambiano, come quelli
-- nominati da un contratto; le viste delle istanze dicono di quale utility
-- parlano.
-- Brief: brief-db-revisione-anagrafiche §33.4 D-T3-11, D-T3-10 (Tid, 2026-11-30);
--   §33.8, porta solo sull'UPDATE (Tid, 2026-12-01).
-- Il ramo del contratto sta in vendite/test-contratti-utilities-snapshot, che ha
-- gia' il contratto nato dalla madre.
--
-- Indice test (14):
--   1) la vista delle istanze espone la utility del PDP come pdp_utility_id  (D-T3-10)
--   2) ... e non piu' come utility_id
--   3) la vista dei precontrattuali: utility_id e' la utility della riga
--   4) ... e istanza_dati_utility_id non c'e' piu'
--   5) l'offerta che nomina la riga: fn_dati_precontrattuali_nominati_da = OFFERTA
--   6) l'UPDATE di una riga nominata da un'offerta -> E_DATI_PRECONTRATTUALI_NOMINATI
--   7) un UPDATE che riscrive gli stessi valori passa
--   7b) riscrivere l'autore (user_insert) e' un cambio: si ferma (blocco A1 di
--       brief-db-storico-continuo-versioni-e-tabelle: le colonne escluse sono le tecniche)
--   8) la DELETE -> E_DATI_PRECONTRATTUALI_NOMINATI_DELETE
--   9) una riga che nessuno nomina si modifica
--  10) chi nomina la riga lo legge una funzione SECURITY DEFINER col search_path fissato
--  11) porta aperta, UPDATE: dal migratore passa, dall'app si ferma
--  12) ... e il passaggio sta nel diario solo se la porta si e' aperta
--  13) porta aperta, DELETE: si ferma sempre (la porta vale solo per l'UPDATE)
--
-- Fixture: l'offerta dal builder (dbops.fn_pgtap_crea_offerta, bozza), la riga
-- di dati precontrattuali sulla sua istanza, la scheda dell'offerta che la nomina.
-- ------------------------------------------------------------
BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- 1-4. Le viste
-- ============================================================
SELECT has_column('anagrafiche', 'vw_istanze_utilities_dettaglio', 'pdp_utility_id',
    '1) vw_istanze_utilities_dettaglio: la utility del PDP e'' pdp_utility_id');

SELECT hasnt_column('anagrafiche', 'vw_istanze_utilities_dettaglio', 'utility_id',
    '2) vw_istanze_utilities_dettaglio: niente utility_id (l''istanza non ha una utility sua)');

SELECT has_column('anagrafiche', 'vw_istanze_dati_precontrattuali_dettaglio', 'pdp_utility_id',
    '3) vw_istanze_dati_precontrattuali_dettaglio: la utility del PDP e'' pdp_utility_id');

SELECT hasnt_column('anagrafiche', 'vw_istanze_dati_precontrattuali_dettaglio', 'istanza_dati_utility_id',
    '4) vw_istanze_dati_precontrattuali_dettaglio: istanza_dati_utility_id non c''e'' piu'' (e'' utility_id)');

-- ============================================================
-- Fixture
-- ============================================================
-- Due offerte, due istanze: una riga di dati precontrattuali per istanza e
-- utility (uq_istanze_dati_precontrattuali_id_utility_id). Solo la prima e'
-- nominata dalla scheda della sua offerta.
CREATE TEMP TABLE _o AS
SELECT v.k, o.*
  FROM (VALUES ('NOMINATA'), ('LIBERA')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_offerta('precontrattuali ' || v.k, 'BOZZA') o;

CREATE TEMP TABLE _idp AS
WITH i AS (
    INSERT INTO anagrafiche.istanze_dati_precontrattuali
           (istanza_utility_id, utility_id, param_1_num, param_2_txt, meta)
    SELECT o.istanza_utility_id, o.utility_id, 1, 'PGTAP-' || o.k, jsonb_build_object('pgtap', o.k)
      FROM _o o
    RETURNING id, param_2_txt)
SELECT replace(param_2_txt, 'PGTAP-', '') AS k, id FROM i;

INSERT INTO vendite.offerte_commerciali_utilities
       (offerta_id, istanza_utility_id, utility_id, istanza_dati_precontrattuali_id)
SELECT o.offerta_id, o.istanza_utility_id, o.utility_id, d.id
  FROM _o o JOIN _idp d ON d.k = o.k WHERE o.k = 'NOMINATA';

-- ============================================================
-- 5-9. Il blocco
-- ============================================================
SELECT is(
    anagrafiche.fn_dati_precontrattuali_nominati_da((SELECT id FROM _idp WHERE k = 'NOMINATA')),
    'OFFERTA',
    '5) la riga e'' nominata dall''offerta');

SELECT throws_like(
    $$UPDATE anagrafiche.istanze_dati_precontrattuali
         SET param_1_num = param_1_num + 1
       WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
    '%sono nominati da un''offerta: non si modificano%',
    '6) l''UPDATE di una riga nominata da un''offerta -> E_DATI_PRECONTRATTUALI_NOMINATI');

SELECT lives_ok(
    $$UPDATE anagrafiche.istanze_dati_precontrattuali
         SET param_1_num = param_1_num, param_2_txt = param_2_txt
       WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
    '7) un UPDATE che riscrive gli stessi valori passa: il blocco giudica i valori');

SELECT throws_like(
    $$UPDATE anagrafiche.istanze_dati_precontrattuali
         SET user_insert = user_insert || '_altro'
       WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
    '%sono nominati da un''offerta: non si modificano%',
    '7b) riscrivere l''autore di una riga nominata e'' un cambio: si ferma (fuori dal confronto solo le colonne tecniche)');

SELECT throws_like(
    $$DELETE FROM anagrafiche.istanze_dati_precontrattuali
       WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
    '%sono nominati da un''offerta: non si cancellano%',
    '8) la DELETE di una riga nominata -> E_DATI_PRECONTRATTUALI_NOMINATI_DELETE (prima della FK)');

SELECT lives_ok(
    $$UPDATE anagrafiche.istanze_dati_precontrattuali
         SET param_1_num = param_1_num + 1
       WHERE id = (SELECT id FROM _idp WHERE k = 'LIBERA')$$,
    '9) una riga che nessuno nomina si modifica');

-- ============================================================
-- 10. La lettura dei documenti
-- ============================================================
-- I documenti sono sotto RLS: da invocante, un documento che chi scrive non
-- vede risulterebbe assente e il blocco lascerebbe passare. Con dati coerenti
-- il caso non si costruisce (documento, riga e BA stanno sulla stessa coppia,
-- quindi nello stesso emittente): si presidia la forma.
SELECT ok(
    (SELECT p.prosecdef
            AND array_to_string(p.proconfig, ',') LIKE '%search_path=pg_catalog, pg_temp%'
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'anagrafiche.fn_dati_precontrattuali_nominati_da(bigint)'::regprocedure),
    '10) fn_dati_precontrattuali_nominati_da: SECURITY DEFINER, search_path pg_catalog, pg_temp');

-- ============================================================
-- 11-13. La porta di manutenzione
-- ============================================================
-- La porta si apre solo per la sessione del migratore: l'esito atteso dipende
-- da chi corre il file (runner owner o app), e il test lo chiede alla stessa
-- funzione che la porta interroga.
SET LOCAL zeroerp.allow_dati_precontrattuali_override = 'on';

SELECT CASE WHEN dbops.fn_sessione_del_migratore()
    THEN lives_ok(
        $$UPDATE anagrafiche.istanze_dati_precontrattuali
             SET param_1_num = param_1_num + 1
           WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
        '11) porta aperta, UPDATE di una riga nominata: dal migratore passa')
    ELSE throws_like(
        $$UPDATE anagrafiche.istanze_dati_precontrattuali
             SET param_1_num = param_1_num + 1
           WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
        '%sono nominati da un''offerta: non si modificano%',
        '11) porta aperta, UPDATE di una riga nominata: dall''app si ferma')
    END;

SELECT is(
    (SELECT count(*)::int FROM dbops.porte_manutenzione_passaggi p
      WHERE p.chiave = 'zeroerp.allow_dati_precontrattuali_override'
        AND p.schema_name = 'anagrafiche' AND p.table_name = 'istanze_dati_precontrattuali'
        AND p.riga_id = (SELECT id::text FROM _idp WHERE k = 'NOMINATA')
        AND p.operazione = 'UPDATE'),
    CASE WHEN dbops.fn_sessione_del_migratore() THEN 1 ELSE 0 END,
    '12) il passaggio sta nel diario delle porte solo se la porta si e'' aperta');

SELECT throws_like(
    $$DELETE FROM anagrafiche.istanze_dati_precontrattuali
       WHERE id = (SELECT id FROM _idp WHERE k = 'NOMINATA')$$,
    '%sono nominati da un''offerta: non si cancellano%',
    '13) porta aperta, DELETE di una riga nominata: si ferma comunque, la porta vale solo per l''UPDATE');

SET LOCAL zeroerp.allow_dati_precontrattuali_override = 'off';

SELECT * FROM finish();
ROLLBACK;
