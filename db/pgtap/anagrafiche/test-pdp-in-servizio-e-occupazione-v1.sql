-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il punto di prelievo: l'occupazione si legge dal periodo dei clienti, lo
-- stato dice solo cio' che i clienti non dicono, e il punto non cambia.
-- Brief: brief-db-revisione-anagrafiche §33.4 D-T3-1, D-T3-2, D-T3-3-bis,
-- D-T3-4, §33.7 D-T3-4-bis (Tid, 2026-11-30).
--
-- Indice test (16):
--   1) anagrafiche.pdp non ha piu' cliente_id                  (D-T3-1)
--   2) anagrafiche.vw_pdp non c'e' piu'                         (D-T3-1)
--   3) la sincronia dello stato dai clienti non c'e' piu'       (D-T3-4)
--   4) config.stati_pdp: ESE, DTEC, DISM e basta                (D-T3-4-bis)
--   5) un PDP nuovo senza stato nasce in ESE                    (D-T3-4-bis)
--   6) il codice del PDP non si cambia -> E_CODICE_NON_MODIFICABILE  (D-T3-2)
--   7) il civico del PDP non si cambia -> E_PDP_PUNTO_IMMUTABILE      (D-T3-2)
--   8) la utility del PDP non si cambia -> E_PDP_PUNTO_IMMUTABILE     (D-T3-2)
--   9) attivazione futura: il PDP e' libero oggi                (D-T3-4)
--  10) ... e occupato dal giorno dell'attivazione, senza scritture (D-T3-4)
--  11) fn_cliente_del_pdp risponde il cliente di quel giorno    (D-T3-1)
--  12) lo stato del PDP non segue il cliente: resta ESE         (D-T3-4)
--  13) un'istanza non nasce su un PDP dismesso -> E_PDP_FUORI_SERVIZIO (D-T3-3-bis)
--  14) un cliente attivo non nasce su un PDP dismesso -> E_PDP_FUORI_SERVIZIO
--  15) un cliente che nasce chiuso su un PDP dismesso passa (storia)
--  16) un sospeso non si riattiva su un PDP staccato -> E_PDP_FUORI_SERVIZIO
--
-- Fixture: soggetti, PDP, istanze, BA e clienti si COSTRUISCONO, come in
-- script/test-fn-disdetta-cliente.sql. Un soggetto per scenario: la chiave
-- «un cliente per soggetto, utility e azienda» non deve entrare nel test.
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(16);

-- ============================================================
-- 1-4. La forma
-- ============================================================
SELECT hasnt_column('anagrafiche', 'pdp', 'cliente_id',
    '1) anagrafiche.pdp non ha piu'' cliente_id: il cliente del PDP sta sul cliente');

SELECT hasnt_view('anagrafiche', 'vw_pdp',
    '2) anagrafiche.vw_pdp non c''e'' piu''');

SELECT is(
    (SELECT count(*)::int FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'anagrafiche' AND p.proname = 'trgfn_clienti_sync_stato_pdp'),
    0,
    '3) la sincronia dello stato del PDP dai clienti non c''e'' piu''');

SELECT results_eq(
    $$SELECT codice_interno::text FROM config.stati_pdp ORDER BY codice_interno$$,
    $$VALUES ('DISM'), ('DTEC'), ('ESE')$$,
    '4) config.stati_pdp: ESE, DTEC, DISM e basta (l''occupazione non e'' uno stato)');

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _cfg AS
SELECT script.fn_data_operativa()                                         AS oggi,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AT')  AS st_at,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'CH')  AS st_ch,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'SF')  AS st_sf,
       (SELECT id FROM config.stati_pdp WHERE codice_interno = 'ESE')     AS pdp_ese,
       (SELECT id FROM config.stati_pdp WHERE codice_interno = 'DTEC')    AS pdp_dtec,
       (SELECT id FROM config.stati_pdp WHERE codice_interno = 'DISM')    AS pdp_dism,
       (SELECT cc.id FROM anagrafiche.categorie_clienti cc
         WHERE cc.attivo IS TRUE ORDER BY cc.id LIMIT 1)                  AS categoria;

-- Tre PDP GAS: A per occupazione e stato, B dismesso, C staccato.
CREATE TEMP TABLE _pdp AS
SELECT 'A'::text AS k, p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'B', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'C', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p;

-- Un'istanza col PDP e il suo BA, per un soggetto nuovo.
-- ⚠️ I builder dei soggetti fanno SET CONSTRAINTS ALL IMMEDIATE in coda: si
--   chiamano PRIMA della fase differita, non dentro.
CREATE TEMP TABLE _sogg AS
SELECT k, s.soggetto_id, dbops.fn_pgtap_crea_soggetto_ruolo(s.soggetto_id, 'CL') AS soggetto_ruolo_id
  FROM (SELECT k, dbops.fn_pgtap_crea_soggetto_pg('PDP ' || k || ' cliente') AS soggetto_id
          FROM (VALUES ('A'), ('B'), ('C')) v(k)) s;

CREATE FUNCTION pg_temp.fornitura(p_k text)
RETURNS TABLE(istanza_id bigint, ba_id bigint, soggetto_ruolo_id bigint)
LANGUAGE plpgsql AS $f$
DECLARE
    v_sogg uuid;
    v_sr   bigint;
    v_p    record;
    v_ist  bigint;
    v_ba   bigint;
BEGIN
    SELECT so.soggetto_id, so.soggetto_ruolo_id INTO v_sogg, v_sr FROM _sogg so WHERE so.k = p_k;
    SELECT * INTO v_p FROM _pdp WHERE k = p_k;
    INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id, pdp_id)
    VALUES (v_sogg, false, v_p.indirizzo_dettaglio_id, v_p.pdp_id)
    RETURNING id INTO v_ist;
    INSERT INTO anagrafiche.billing_account
        (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id)
    VALUES (v_ist, v_sr, v_p.utility_id::integer, script.fn_data_operativa() - 60,
            (SELECT categoria FROM _cfg))
    RETURNING id INTO v_ba;
    RETURN QUERY SELECT v_ist, v_ba, v_sr;
END
$f$;

SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE _f AS
SELECT 'A'::text AS k, f.* FROM pg_temp.fornitura('A') f
UNION ALL
SELECT 'B', f.* FROM pg_temp.fornitura('B') f
UNION ALL
SELECT 'C', f.* FROM pg_temp.fornitura('C') f;
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 5-8. Lo stato di nascita e il punto che non cambia
-- ============================================================
SELECT is(
    (SELECT p.stato_pdp_id FROM anagrafiche.pdp p JOIN _pdp x ON x.pdp_id = p.id WHERE x.k = 'A'),
    (SELECT pdp_ese FROM _cfg),
    '5) un PDP nuovo senza stato nasce in ESE');

SELECT throws_like(
    $$UPDATE anagrafiche.pdp SET pdp = pdp || 'X' WHERE id = (SELECT pdp_id FROM _pdp WHERE k = 'A')$$,
    '%valore interno della colonna pdp%',
    '6) il codice del PDP non si cambia -> E_CODICE_NON_MODIFICABILE (dal lucchetto)');

SELECT throws_like(
    $$UPDATE anagrafiche.pdp
         SET indirizzo_dettaglio_id = (SELECT indirizzo_dettaglio_id FROM _pdp WHERE k = 'B')
       WHERE id = (SELECT pdp_id FROM _pdp WHERE k = 'A')$$,
    '%del punto di prelievo non e'' modificabile%',
    '7) il civico del PDP non si cambia -> E_PDP_PUNTO_IMMUTABILE');

SELECT throws_like(
    $$UPDATE anagrafiche.pdp
         SET utility_id = (SELECT u.id FROM config.utilities u
                            WHERE u.id <> (SELECT utility_id FROM _pdp WHERE k = 'A')
                            ORDER BY u.id LIMIT 1)
       WHERE id = (SELECT pdp_id FROM _pdp WHERE k = 'A')$$,
    '%del punto di prelievo non e'' modificabile%',
    '8) la utility del PDP non si cambia -> E_PDP_PUNTO_IMMUTABILE');

-- ============================================================
-- 9-12. L'occupazione si legge dal periodo, il giorno che si chiede
-- ============================================================
CREATE TEMP TABLE _cli_a AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti
        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi + 10
      FROM _f f, _cfg c
     WHERE f.k = 'A'
    RETURNING id
)
SELECT id FROM ins;

SELECT is(
    anagrafiche.fn_check_pdp_occupato((SELECT pdp_id FROM _pdp WHERE k = 'A'), (SELECT oggi FROM _cfg)),
    false,
    '9) attivazione fra dieci giorni: oggi il PDP e'' libero');

SELECT is(
    anagrafiche.fn_check_pdp_occupato((SELECT pdp_id FROM _pdp WHERE k = 'A'), (SELECT oggi + 10 FROM _cfg)),
    true,
    '10) dal giorno dell''attivazione e'' occupato, senza che nessuno scriva niente');

SELECT is(
    anagrafiche.fn_cliente_del_pdp((SELECT pdp_id FROM _pdp WHERE k = 'A'), (SELECT oggi + 10 FROM _cfg)),
    (SELECT id FROM _cli_a),
    '11) fn_cliente_del_pdp risponde il cliente del giorno chiesto');

SELECT is(
    (SELECT p.stato_pdp_id FROM anagrafiche.pdp p JOIN _pdp x ON x.pdp_id = p.id WHERE x.k = 'A'),
    (SELECT pdp_ese FROM _cfg),
    '12) lo stato del PDP non segue il cliente: resta ESE');

-- ============================================================
-- 13-15. Il PDP dismesso
-- ============================================================
UPDATE anagrafiche.pdp SET stato_pdp_id = (SELECT pdp_dism FROM _cfg)
 WHERE id = (SELECT pdp_id FROM _pdp WHERE k = 'B');

SELECT throws_like(
    $$INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id, pdp_id)
      SELECT dbops.fn_pgtap_crea_soggetto_pg('Istanza su dismesso'), false, x.indirizzo_dettaglio_id, x.pdp_id
        FROM _pdp x WHERE x.k = 'B'$$,
    '%non vi nasce né vi si attiva una fornitura%',
    '13) un''istanza non nasce su un PDP dismesso -> E_PDP_FUORI_SERVIZIO');

SELECT throws_like(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
      SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi
        FROM _f f, _cfg c WHERE f.k = 'B'$$,
    '%non vi nasce né vi si attiva una fornitura%',
    '14) un cliente attivo non nasce su un PDP dismesso -> E_PDP_FUORI_SERVIZIO');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id,
           data_attivazione, data_chiusura)
      SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_ch, c.oggi - 50, c.oggi - 20
        FROM _f f, _cfg c WHERE f.k = 'B'$$,
    '15) un cliente che nasce chiuso su un PDP dismesso passa: e'' la storia');

-- ============================================================
-- 16. Il PDP staccato: chi c'e' resta, ma non si riattiva
-- ============================================================
CREATE TEMP TABLE _cli_c AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti
        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi - 30
      FROM _f f, _cfg c
     WHERE f.k = 'C'
    RETURNING id
)
SELECT id FROM ins;

UPDATE anagrafiche.clienti
   SET stato_cliente_id = (SELECT st_sf FROM _cfg),
       data_sospensione = (SELECT oggi - 10 FROM _cfg)
 WHERE id = (SELECT id FROM _cli_c);

UPDATE anagrafiche.pdp SET stato_pdp_id = (SELECT pdp_dtec FROM _cfg)
 WHERE id = (SELECT pdp_id FROM _pdp WHERE k = 'C');

SELECT throws_like(
    $$UPDATE anagrafiche.clienti
         SET stato_cliente_id = (SELECT st_at FROM _cfg),
             data_riattivazione = (SELECT oggi FROM _cfg)
       WHERE id = (SELECT id FROM _cli_c)$$,
    '%non vi nasce né vi si attiva una fornitura%',
    '16) un sospeso non si riattiva su un PDP staccato -> E_PDP_FUORI_SERVIZIO');

SELECT * FROM finish();
ROLLBACK;
