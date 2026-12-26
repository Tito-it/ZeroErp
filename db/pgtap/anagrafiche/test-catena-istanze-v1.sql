-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- La catena delle istanze (parent_istanza_id) si ricalcola intera, da tutte le
-- righe del perimetro: sul PDP e, per le fittizie, sulla chiave del cliente
-- manuale. Brief: brief-db-catena-istanze-pdp D-1 … D-10 (Tid, 2026-12-01).
-- La cancellazione di un cliente (D-5) sta in test-catena-istanze-cancellazione-v1:
-- passa solo dalla porta di manutenzione, aperta alla sola sessione del migratore,
-- e questo file gira come l'applicazione (i casi 16-17 chiedono la RLS).
-- ChangeSet: 00_schema/anagrafiche/20261129-31, 20_code/anagrafiche/20261129-32 … -38.
--
-- Elenco test (plan 35):
--   1) la funzione vecchia trgfn_clienti_set_parent_istanza non c'e' piu'
--   2) su anagrafiche.clienti tre trigger AFTER, senza colonne, sulla funzione nuova
--   3) le tre funzioni del ricalcolo sono SECURITY DEFINER
--   4) c'e' chk_istanze_utilities_parent_non_se_stessa
--   PDP P: A, B, C attivi in fila
--   5) A non ha padre
--   6) B punta ad A
--   7) C punta a B
--   8) B annullato cambiando SOLO lo stato: B senza padre          (§2.1)
--   9) ... e C punta ad A                                          (§2.2)
--  10) D inserito fra A e C: D punta ad A
--  11) ... e C punta a D
--  12) D spostato prima di A, in un'istruzione: D senza padre
--  13) ... A punta a D
--  14) ... C punta ad A, nessun ciclo
--  15) un UPDATE che non tocca stato, date ne' PDP non riscrive le istanze (ctid)
--  16) PRECONDIZIONE: l'operatore dell'altra azienda non vede C
--  17) E dell'altra azienda, creato dal suo operatore: punta a C   (§2.3)
--  18) * il PDP dell'istanza di C non cambia: E_ISTANZA_PDP_CON_CLIENTE (D-2 a)
--  18-bis) * ...e per l'operatore dell'altra azienda E_MODIFICA_RISERVATA_AMMINISTRATORE
--   PDP Q
--  19) un PR con la data di attivazione non e' un anello: senza padre (D-9)
--  20) ... attivato, punta a G
--   PDP R (utility senza PDP obbligatorio)
--  21) un'istanza vera senza PDP, con un cliente, riceve il PDP: la copia sul cliente segue (D-8)
--  22) ... e l'istanza punta a J, il cliente precedente sul PDP
--  23) * un'istanza padre di se stessa: chk_istanze_utilities_parent_non_se_stessa (S35)
--   Fittizie
--  24) K2 punta a K1 (stessa chiave soggetto + utility + azienda)  (D-6)
--  25) il BA di K2 passa all'altra azienda: K2 senza padre (chiave nuova)
--  26) L2 punta a L1
--  27) l'istanza di L2 esce dalle fittizie: L2 senza padre
--  28) * l'istanza fittizia di L1 non riceve una seconda utility: E_ISTANZA_FITTIZIA_PIU_UTILITY (D-10)
--   L'istanza che diventa fittizia (rev 2026-12-01, /verifica-db)
--  29) PRECONDIZIONE: M2, istanza vera senza PDP con un cliente, non ha precedente
--  30) l'istanza di M2 entra nelle fittizie: punta a M1 (la chiave)      (§10.2.1)
--  31) * un'istanza vera con due utility non diventa fittizia: E_ISTANZA_FITTIZIA_PIU_UTILITY (D-10)
--   I lucchetti (rev 2026-12-01, V-2, 20261129-48)
--  32) PRECONDIZIONE: i lucchetti dei PDP S e T non sono presi
--  33) l'istanza vuota O passa da S a T: tiene i lucchetti di S e di T, con la chiave della sede comune
--  34) il ricalcolo di un PDP prende il lucchetto con la chiave di fn_chiave_lucchetto_catena_pdp
--  35) fn_prendi_lucchetti_catena salta i NULL e i doppioni
--   ⚠️ L'ORDINE dei lucchetti fra due sessioni un pgTAP non lo vede (una
--   transazione sola): 32-35 presidiano che trigger e ricalcoli leggano la
--   stessa chiave, senza la quale l'ordine non serve. L'ordine e' provato
--   su cluster usa-e-getta (brief-db-catena-istanze-pdp §11.8).
--
-- Fixture: soggetti, PDP, istanze, BA e clienti si COSTRUISCONO. Un soggetto
-- per fornitura sul PDP (la chiave «un cliente per soggetto, utility e
-- azienda» non deve entrare); per le fittizie un soggetto per coppia, perche'
-- la coppia E' la chiave. Le date stanno attorno alla data operativa.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente
--   (azienda e operatore propri), e il test passa a un secondo operatore per il
--   caso delle due aziende.

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(36);

-- ============================================================
-- 1-4. La forma
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'anagrafiche' AND p.proname = 'trgfn_clienti_set_parent_istanza'),
    0,
    '1) trgfn_clienti_set_parent_istanza non c''e'' piu''');

SELECT is(
    (SELECT string_agg(format('%s|%s|%s', t.tgname,
                              CASE WHEN (t.tgtype & 2) = 2 THEN 'BEFORE' ELSE 'AFTER' END,
                              CASE WHEN t.tgattr::text = '' THEN 'senza OF' ELSE 'con OF' END),
                       ',' ORDER BY t.tgname COLLATE "C")
       FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.clienti'::regclass
        AND t.tgfoid = 'anagrafiche.trgfn_clienti_ricalcola_catena_istanze()'::regprocedure),
    'trg_clienti_z10_ricalcola_catena_istanze_dlt|AFTER|senza OF,'
    'trg_clienti_z10_ricalcola_catena_istanze_ins|AFTER|senza OF,'
    'trg_clienti_z10_ricalcola_catena_istanze_upd|AFTER|senza OF',
    '2) su anagrafiche.clienti tre trigger AFTER, senza colonne, sulla funzione nuova');

SELECT is(
    (SELECT count(*)::int FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'anagrafiche' AND p.prosecdef
        AND p.proname IN ('fn_ricalcola_catena_istanze_pdp', 'fn_ricalcola_catena_istanze_chiave',
                          'fn_ricalcola_catena_dell_istanza')),
    3,
    '3) le tre funzioni del ricalcolo sono SECURITY DEFINER');

SELECT is(
    (SELECT count(*)::int FROM pg_constraint c
      WHERE c.conrelid = 'anagrafiche.istanze_utilities'::regclass
        AND c.conname = 'chk_istanze_utilities_parent_non_se_stessa'
        AND c.contype = 'c'),
    1,
    '4) c''e'' chk_istanze_utilities_parent_non_se_stessa');

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('catena istanze');

CREATE TEMP TABLE _t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Il builder dell'altra azienda non deve lasciare il suo contesto.
DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _t_mondo));
END $ctx$;

CREATE TEMP TABLE _cfg AS
SELECT script.fn_data_operativa() AS oggi,
       (SELECT cc.id FROM anagrafiche.categorie_clienti cc
         WHERE cc.attivo IS TRUE ORDER BY cc.id LIMIT 1)                    AS categoria,
       (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'FONIA') AS ut_fonia,
       (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'BASE')  AS ut_base;

CREATE FUNCTION pg_temp.stato(p_codice text) RETURNS integer
LANGUAGE sql AS $$
    SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = p_codice
$$;

-- PDP P, Q (gas), R (BASE, che non chiede il PDP).
CREATE TEMP TABLE _pdp AS
SELECT 'P'::text AS k, p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'Q', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'R', p.* FROM dbops.fn_pgtap_crea_pdp('BASE') p
UNION ALL
-- S, T, U: i lucchetti (32-35).
SELECT 'S', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'T', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'U', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p;

-- Un soggetto con ruolo CL per chiave.
-- ⚠️ I builder dei soggetti fanno SET CONSTRAINTS ALL IMMEDIATE in coda: si
--   chiamano PRIMA della fase differita, non dentro.
CREATE TEMP TABLE _sogg AS
SELECT k, s.soggetto_id, dbops.fn_pgtap_crea_soggetto_ruolo(s.soggetto_id, 'CL') AS soggetto_ruolo_id
  FROM (SELECT k, dbops.fn_pgtap_crea_soggetto_pg('Catena ' || k) AS soggetto_id
          FROM (VALUES ('A'), ('B'), ('C'), ('D'), ('E'), ('F'), ('G'),
                       ('H'), ('J'), ('K'), ('L'), ('M'), ('N'), ('O')) v(k)) s;

CREATE TEMP TABLE _f (k text PRIMARY KEY, istanza_id bigint, ba_id bigint, soggetto_ruolo_id bigint);

-- Istanza e BA di una fornitura. p_pdp: la chiave del PDP, NULL per una
-- fittizia; p_vera_su: un'istanza vera senza PDP, sul civico di quel PDP.
CREATE FUNCTION pg_temp.fornitura(p_k text, p_sogg text, p_pdp text, p_utility integer,
                                  p_vera_su text DEFAULT NULL)
RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_sogg uuid;
    v_sr   bigint;
    v_pdp  bigint;
    v_civ  bigint;
    v_ut   integer;
    v_ist  bigint;
    v_ba   bigint;
BEGIN
    SELECT so.soggetto_id, so.soggetto_ruolo_id INTO v_sogg, v_sr FROM _sogg so WHERE so.k = p_sogg;
    IF p_pdp IS NOT NULL THEN
        SELECT x.pdp_id, x.indirizzo_dettaglio_id, x.utility_id::integer
          INTO v_pdp, v_civ, v_ut FROM _pdp x WHERE x.k = p_pdp;
        INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id, pdp_id)
        VALUES (v_sogg, false, v_civ, v_pdp)
        RETURNING id INTO v_ist;
    ELSIF p_vera_su IS NOT NULL THEN
        SELECT x.indirizzo_dettaglio_id, x.utility_id::integer
          INTO v_civ, v_ut FROM _pdp x WHERE x.k = p_vera_su;
        INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id)
        VALUES (v_sogg, false, v_civ)
        RETURNING id INTO v_ist;
    ELSE
        v_ut := p_utility;
        INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia)
        VALUES (v_sogg, true)
        RETURNING id INTO v_ist;
    END IF;

    INSERT INTO anagrafiche.billing_account
        (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id)
    VALUES (v_ist, v_sr, v_ut, script.fn_data_operativa() - 500, (SELECT categoria FROM _cfg))
    RETURNING id INTO v_ba;

    INSERT INTO _f VALUES (p_k, v_ist, v_ba, v_sr);
END
$f$;

-- Un cliente sulla fornitura p_k. Le date in giorni dalla data operativa.
CREATE FUNCTION pg_temp.cliente_sql(p_k text, p_stato text, p_att integer, p_chiu integer DEFAULT NULL)
RETURNS text
LANGUAGE sql AS $$
    SELECT format(
        'INSERT INTO anagrafiche.clienti (billing_account_id, istanza_utility_id, soggetto_ruolo_id, '
        'stato_cliente_id, data_attivazione, data_chiusura) VALUES (%s, %s, %s, pg_temp.stato(%L), %s, %s)',
        f.ba_id, f.istanza_id, f.soggetto_ruolo_id, p_stato,
        CASE WHEN p_att IS NULL THEN 'NULL' ELSE format('script.fn_data_operativa() + %s', p_att) END,
        CASE WHEN p_chiu IS NULL THEN 'NULL' ELSE format('script.fn_data_operativa() + %s', p_chiu) END)
      FROM _f f WHERE f.k = p_k
$$;

CREATE FUNCTION pg_temp.ist(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT f.istanza_id FROM _f f WHERE f.k = p_k $$;

CREATE FUNCTION pg_temp.cid(p_k text) RETURNS bigint
LANGUAGE sql AS $$
    SELECT c.id FROM anagrafiche.clienti c JOIN _f f ON f.ba_id = c.billing_account_id WHERE f.k = p_k
$$;

-- Il padre dell'istanza della fornitura p_k, letto come chiave di fornitura.
CREATE FUNCTION pg_temp.padre(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT COALESCE((SELECT f2.k FROM _f f2 WHERE f2.istanza_id = iu.parent_istanza_id), '-')
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = pg_temp.ist(p_k)
$$;

SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.fornitura('A', 'A', 'P', NULL);
SELECT pg_temp.fornitura('B', 'B', 'P', NULL);
SELECT pg_temp.fornitura('C', 'C', 'P', NULL);
SELECT pg_temp.fornitura('D', 'D', 'P', NULL);
SELECT pg_temp.fornitura('G', 'G', 'Q', NULL);
SELECT pg_temp.fornitura('F', 'F', 'Q', NULL);
SELECT pg_temp.fornitura('J', 'J', 'R', NULL);
SELECT pg_temp.fornitura('H', 'H', NULL, NULL, 'R');
SELECT pg_temp.fornitura('K1', 'K', NULL, (SELECT ut_fonia FROM _cfg));
SELECT pg_temp.fornitura('K2', 'K', NULL, (SELECT ut_fonia FROM _cfg));
SELECT pg_temp.fornitura('L1', 'L', NULL, (SELECT ut_fonia FROM _cfg));
SELECT pg_temp.fornitura('L2', 'L', NULL, (SELECT ut_fonia FROM _cfg));
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 5-7. A, B, C in fila sul PDP P
-- ============================================================
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('A', 'AT', -300, -251));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('B', 'AT', -200, -151));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('C', 'AT', -100));

SELECT is(pg_temp.padre('A'), '-', '5) A non ha padre');
SELECT is(pg_temp.padre('B'), 'A', '6) B punta ad A');
SELECT is(pg_temp.padre('C'), 'B', '7) C punta a B');

-- ============================================================
-- 8-9. B annullato: nel SET solo lo stato (le date le azzera set_periodo)
-- ============================================================
UPDATE anagrafiche.clienti SET stato_cliente_id = pg_temp.stato('AN') WHERE id = pg_temp.cid('B');

SELECT is(pg_temp.padre('B'), '-', '8) B annullato cambiando solo lo stato: senza padre');
SELECT is(pg_temp.padre('C'), 'A', '9) ... e C punta ad A');

-- ============================================================
-- 10-14. D inserito in mezzo, poi spostato prima di A
-- ============================================================
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('D', 'AT', -180, -160));

SELECT is(pg_temp.padre('D'), 'A', '10) D inserito fra A e C: punta ad A');
SELECT is(pg_temp.padre('C'), 'D', '11) ... e C punta a D');

UPDATE anagrafiche.clienti
   SET data_attivazione = script.fn_data_operativa() - 400,
       data_chiusura    = script.fn_data_operativa() - 351
 WHERE id = pg_temp.cid('D');

SELECT is(pg_temp.padre('D'), '-', '12) D spostato prima di A, in un''istruzione: senza padre');
SELECT is(pg_temp.padre('A'), 'D', '13) ... A punta a D');
SELECT is(pg_temp.padre('C'), 'A', '14) ... C punta ad A, nessun ciclo');

-- ============================================================
-- 15. Un UPDATE neutro non riscrive le istanze
-- ============================================================
CREATE TEMP TABLE _ctid AS
SELECT iu.id, iu.ctid::text AS t
  FROM anagrafiche.istanze_utilities iu
 WHERE iu.id IN (pg_temp.ist('A'), pg_temp.ist('B'), pg_temp.ist('C'), pg_temp.ist('D'));

UPDATE anagrafiche.clienti SET codice_cliente_importato = 'CATENA-NEUTRO' WHERE id = pg_temp.cid('C');

SELECT is(
    (SELECT count(*)::int FROM _ctid x JOIN anagrafiche.istanze_utilities iu ON iu.id = x.id
      WHERE iu.ctid::text = x.t),
    4,
    '15) un UPDATE che non tocca stato, date ne'' PDP non riscrive le istanze del PDP');

-- ============================================================
-- 16-17. Il cliente dell'altra azienda
-- ============================================================
UPDATE anagrafiche.clienti SET data_chiusura = script.fn_data_operativa() - 1 WHERE id = pg_temp.cid('C');

DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _t_altro));
END $ctx$;

SELECT is(
    (SELECT count(*)::int FROM anagrafiche.clienti c WHERE c.id = (SELECT c2.id FROM anagrafiche.clienti c2
       WHERE c2.istanza_utility_id = (SELECT istanza_id FROM _f WHERE k = 'C'))),
    0,
    '16) PRECONDIZIONE: l''operatore dell''altra azienda non vede C');

SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.fornitura('E', 'E', 'P', NULL);
SET CONSTRAINTS ALL IMMEDIATE;
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('E', 'AT', 0));

DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _t_mondo));
END $ctx$;

SELECT is(pg_temp.padre('E'), 'C', '17) E dell''altra azienda, creato dal suo operatore: punta a C');

-- ============================================================
-- 18. Il PDP di un'istanza con un cliente non cambia
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.istanze_utilities SET pdp_id = %s WHERE id = %s',
        (SELECT pdp_id FROM _pdp WHERE k = 'Q'), pg_temp.ist('C'))),
    'E_ISTANZA_PDP_CON_CLIENTE',
    '18) il PDP dell''istanza di C non cambia: E_ISTANZA_PDP_CON_CLIENTE');

-- L'istanza non ha row security, il suo cliente si': l'operatore dell'altra azienda e'
-- fermato, ma non legge che l'istanza ha un cliente.
DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _t_altro));
END $ctx$;

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.istanze_utilities SET pdp_id = %s WHERE id = %s',
        (SELECT pdp_id FROM _pdp WHERE k = 'Q'), pg_temp.ist('C'))),
    'E_MODIFICA_RISERVATA_AMMINISTRATORE',
    '18-bis) ...e l''operatore dell''altra azienda legge il motivo generico');

DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _t_mondo));
END $ctx$;

-- ============================================================
-- 19-20. Il pre-contrattuale non e' un anello (PDP Q)
-- ============================================================
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('G', 'AT', -100, -11));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('F', 'PR', 10));

SELECT is(pg_temp.padre('F'), '-', '19) un PR con la data di attivazione non e'' un anello: senza padre');

UPDATE anagrafiche.clienti SET stato_cliente_id = pg_temp.stato('AT') WHERE id = pg_temp.cid('F');

SELECT is(pg_temp.padre('F'), 'G', '20) ... attivato, punta a G');

-- ============================================================
-- 21-22. Il primo PDP di un'istanza con un cliente (PDP R, BASE)
-- ============================================================
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('J', 'AT', -100, -61));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('H', 'AT', -50));

UPDATE anagrafiche.istanze_utilities
   SET pdp_id = (SELECT pdp_id FROM _pdp WHERE k = 'R')
 WHERE id = pg_temp.ist('H');

SELECT is(
    (SELECT c.pdp_id FROM anagrafiche.clienti c WHERE c.id = pg_temp.cid('H')),
    (SELECT pdp_id FROM _pdp WHERE k = 'R'),
    '21) l''istanza vera senza PDP riceve il PDP: la copia sul cliente segue');
SELECT is(pg_temp.padre('H'), 'J', '22) ... e l''istanza punta a J, il cliente precedente sul PDP');

-- ============================================================
-- 23. S35
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.istanze_utilities SET parent_istanza_id = id WHERE id = %s', pg_temp.ist('D'))),
    'chk_istanze_utilities_parent_non_se_stessa',
    '23) un''istanza padre di se stessa: chk_istanze_utilities_parent_non_se_stessa');

-- ============================================================
-- 24-28. Le fittizie
-- ============================================================
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('K1', 'AT', -100, -51));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('K2', 'AT', -50));

SELECT is(pg_temp.padre('K2'), 'K1', '24) K2 punta a K1 (stessa chiave soggetto + utility + azienda)');

UPDATE anagrafiche.emittenti_fiscali_billing_account
   SET emittente_soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _t_altro)
 WHERE billing_account_id = (SELECT ba_id FROM _f WHERE k = 'K2');

SELECT is(pg_temp.padre('K2'), '-', '25) il BA di K2 passa all''altra azienda: K2 senza padre');

SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('L1', 'AT', -100, -51));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('L2', 'AT', -50));

SELECT is(pg_temp.padre('L2'), 'L1', '26) L2 punta a L1');

UPDATE anagrafiche.istanze_utilities
   SET fittizia = false,
       indirizzo_dettaglio_id = dbops.fn_pgtap_crea_indirizzo_dettaglio('catena L2')
 WHERE id = pg_temp.ist('L2');

SELECT is(pg_temp.padre('L2'), '-', '27) l''istanza di L2 esce dalle fittizie: senza padre');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'INSERT INTO anagrafiche.billing_account (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id) '
        'VALUES (%s, %s, %s, script.fn_data_operativa() - 10, %s)',
        pg_temp.ist('L1'), (SELECT soggetto_ruolo_id FROM _f WHERE k = 'L1'),
        (SELECT ut_base FROM _cfg), (SELECT categoria FROM _cfg))),
    'E_ISTANZA_FITTIZIA_PIU_UTILITY',
    '28) l''istanza fittizia di L1 non riceve una seconda utility: E_ISTANZA_FITTIZIA_PIU_UTILITY');

-- ============================================================
-- 29-31. L'istanza che diventa fittizia
--   M1 fittizia e M2 vera senza PDP, stesso soggetto, utility e azienda: M2
--   non e' nella catena della chiave finche' non diventa fittizia. N e' vera,
--   con billing account di due utility e nessun cliente.
-- ============================================================
CREATE TEMP TABLE _civ AS
SELECT dbops.fn_pgtap_crea_indirizzo_dettaglio('catena M2') AS m2,
       dbops.fn_pgtap_crea_indirizzo_dettaglio('catena N')  AS n;

-- Un'istanza vera senza PDP, sul civico p_civ, coi billing account delle utility date.
CREATE FUNCTION pg_temp.vera_senza_pdp(p_k text, p_sogg text, p_civ bigint, p_utility integer[])
RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_sogg uuid;
    v_sr   bigint;
    v_ist  bigint;
    v_ba   bigint;
    v_ut   integer;
BEGIN
    SELECT so.soggetto_id, so.soggetto_ruolo_id INTO v_sogg, v_sr FROM _sogg so WHERE so.k = p_sogg;
    INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id)
    VALUES (v_sogg, false, p_civ)
    RETURNING id INTO v_ist;
    FOREACH v_ut IN ARRAY p_utility LOOP
        INSERT INTO anagrafiche.billing_account
            (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id)
        VALUES (v_ist, v_sr, v_ut, script.fn_data_operativa() - 500, (SELECT categoria FROM _cfg))
        RETURNING id INTO v_ba;
    END LOOP;
    -- Il billing account della fornitura e' l'ultimo (M2 ne ha uno solo).
    INSERT INTO _f VALUES (p_k, v_ist, v_ba, v_sr);
END
$f$;

SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.fornitura('M1', 'M', NULL, (SELECT ut_fonia FROM _cfg));
SELECT pg_temp.vera_senza_pdp('M2', 'M', (SELECT m2 FROM _civ), ARRAY[(SELECT ut_fonia FROM _cfg)]);
SELECT pg_temp.vera_senza_pdp('N', 'N', (SELECT n FROM _civ),
                              ARRAY[(SELECT ut_fonia FROM _cfg), (SELECT ut_base FROM _cfg)]);
SET CONSTRAINTS ALL IMMEDIATE;

SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('M1', 'AT', -100, -51));
SELECT dbops.fn_pgtap_codice_errore(pg_temp.cliente_sql('M2', 'AT', -50));

SELECT is(pg_temp.padre('M2'), '-',
    '29) PRECONDIZIONE: M2, istanza vera senza PDP con un cliente, non ha precedente');

UPDATE anagrafiche.istanze_utilities SET fittizia = true WHERE id = pg_temp.ist('M2');

SELECT is(pg_temp.padre('M2'), 'M1', '30) l''istanza di M2 entra nelle fittizie: punta a M1 (la chiave)');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.istanze_utilities SET fittizia = true WHERE id = %s', pg_temp.ist('N'))),
    'E_ISTANZA_FITTIZIA_PIU_UTILITY',
    '31) un''istanza vera con due utility non diventa fittizia: E_ISTANZA_FITTIZIA_PIU_UTILITY');

-- ============================================================
-- 32-35. I lucchetti della catena (V-2)
--   Un lucchetto advisory a un argomento bigint sta in pg_locks spezzato:
--   classid i 32 bit alti, objid i 32 bassi, objsubid 1.
-- ============================================================
CREATE FUNCTION pg_temp.tiene_lucchetto(p_chiave bigint) RETURNS boolean
LANGUAGE sql AS $$
    SELECT EXISTS (
        SELECT 1 FROM pg_locks l
         WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted
           AND l.objsubid = 1
           AND l.classid::bigint = ((p_chiave >> 32) & 4294967295)
           AND l.objid::bigint   = (p_chiave & 4294967295))
$$;

CREATE FUNCTION pg_temp.lucchetto_pdp(p_k text) RETURNS bigint
LANGUAGE sql AS $$
    SELECT anagrafiche.fn_chiave_lucchetto_catena_pdp(x.pdp_id) FROM _pdp x WHERE x.k = p_k
$$;

SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.fornitura('O', 'O', 'S', NULL);
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
    format('%s|%s', pg_temp.tiene_lucchetto(pg_temp.lucchetto_pdp('S')),
                    pg_temp.tiene_lucchetto(pg_temp.lucchetto_pdp('T'))),
    'f|f',
    '32) PRECONDIZIONE: i lucchetti dei PDP S e T non sono presi');

UPDATE anagrafiche.istanze_utilities
   SET pdp_id = (SELECT pdp_id FROM _pdp WHERE k = 'T'),
       indirizzo_dettaglio_id = (SELECT indirizzo_dettaglio_id FROM _pdp WHERE k = 'T')
 WHERE id = pg_temp.ist('O');

SELECT is(
    format('%s|%s', pg_temp.tiene_lucchetto(pg_temp.lucchetto_pdp('S')),
                    pg_temp.tiene_lucchetto(pg_temp.lucchetto_pdp('T'))),
    't|t',
    '33) l''istanza vuota O passa da S a T: tiene i lucchetti di S e di T, con la chiave della sede comune');

SELECT anagrafiche.fn_ricalcola_catena_istanze_pdp((SELECT pdp_id FROM _pdp WHERE k = 'U'));

SELECT ok(
    pg_temp.tiene_lucchetto(pg_temp.lucchetto_pdp('U')),
    '34) il ricalcolo di un PDP prende il lucchetto con la chiave di fn_chiave_lucchetto_catena_pdp');

SELECT anagrafiche.fn_prendi_lucchetti_catena(
    ARRAY[NULL, anagrafiche.fn_chiave_lucchetto_catena_chiave(-1, -1, -1),
                anagrafiche.fn_chiave_lucchetto_catena_chiave(-1, -1, -1)]);

SELECT ok(
    pg_temp.tiene_lucchetto(anagrafiche.fn_chiave_lucchetto_catena_chiave(-1, -1, -1)),
    '35) fn_prendi_lucchetti_catena salta i NULL e i doppioni, e prende il lucchetto');

SELECT * FROM finish();

ROLLBACK;
