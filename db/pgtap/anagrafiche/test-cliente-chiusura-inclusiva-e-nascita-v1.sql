-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La data di chiusura del cliente e' l'ultimo giorno di fornitura, e il
-- cliente non nasce annullato.
-- Brief: brief-db-revisione-anagrafiche §33.4 D-T3-9, D-T3-8, D-T3-5
-- (Tid, 2026-11-30); sviluppo-gestione-clienti-v2 §6.
--
-- Indice test (18):
--   1) subentro: il cedente e' chiuso il giorno prima dell'attivazione nuova
--   2) il giorno di chiusura del cedente il PDP e' occupato (S1: era libero)
--   3) ... ed e' il cedente il cliente di quel giorno
--   4) dal giorno dopo e' il subentrante
--   5) chiusura = attivazione: il periodo non e' vuoto, contiene quel giorno
--   6) lo stesso giorno su due clienti dello stesso PDP e' sovrapposizione (E_PDP_OCCUPATO)
--   7) un cliente non nasce annullato (AN) -> E_CLIENTE_NASCE_ANNULLATO
--   8) ne' aggregante (AG, gruppo AN) -> E_CLIENTE_NASCE_ANNULLATO
--   9) un cliente nasce pre-contrattuale: la regola non tocca gli altri stati
--  10) il trigger del ruolo cliente non c'e' piu' (D-T3-5)
--  11) un cliente senza ruolo prende quello del suo BA (la copia)
--  12) un ruolo diverso da quello del BA -> E_DOC_CLIENTE_DIVERSO_DA_BA
--  13) nato senza date, chiede l'attivazione esattamente ogni stato di fornitura
--      (anagrafiche.fn_stati_cliente_fornitura; brief-db-catena-istanze-pdp V-1)
--  14) la frase del 6 nomina il punto di prelievo e il conto del cliente che lo occupa
--  15) lo stesso rifiuto quando a sovrapporsi e' un cambio di data, sul campo della data
--  16) il vincolo ex_clienti_no_overlap_stesso_pdp resta, per due scritture contemporanee
--  17) la chiusura portata avanti sul cliente di dopo: lo stesso rifiuto, su data_chiusura
--  18) un secondo cliente sullo stesso conto e negli stessi giorni: E_PDP_OCCUPATO, non il vincolo
--
-- Fixture: come anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql. I
-- builder dei soggetti si chiamano prima della fase differita.
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(18);

CREATE TEMP TABLE _cfg AS
SELECT script.fn_data_operativa()                                         AS oggi,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AT')  AS st_at,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'CH')  AS st_ch,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AN')  AS st_an,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AG')  AS st_ag,
       (SELECT id FROM config.stati_cliente WHERE codice_interno = 'PR')  AS st_pr,
       (SELECT cc.id FROM anagrafiche.categorie_clienti cc
         WHERE cc.attivo IS TRUE ORDER BY cc.id LIMIT 1)                  AS categoria;

-- P: il PDP del subentro. Q: il PDP della chiusura nel giorno e della
-- sovrapposizione. Sei soggetti, uno per fornitura.
CREATE TEMP TABLE _pdp AS
SELECT 'P'::text AS k, p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p
UNION ALL
SELECT 'Q', p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p;

CREATE TEMP TABLE _sogg AS
SELECT k, pk, s.soggetto_id, dbops.fn_pgtap_crea_soggetto_ruolo(s.soggetto_id, 'CL') AS soggetto_ruolo_id
  FROM (SELECT v.k, v.pk, dbops.fn_pgtap_crea_soggetto_pg('Chiusura ' || v.k) AS soggetto_id
          FROM (VALUES ('CED', 'P'), ('SUB', 'P'), ('UNO', 'Q'), ('DUE', 'Q'),
                       ('ANN', 'Q'), ('PRE', 'Q'), ('RU1', 'Q'), ('RU2', 'Q')) v(k, pk)) s;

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
    SELECT x.* INTO v_p FROM _pdp x JOIN _sogg so ON so.pk = x.k WHERE so.k = p_k;
    INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id, pdp_id)
    VALUES (v_sogg, false, v_p.indirizzo_dettaglio_id, v_p.pdp_id)
    RETURNING id INTO v_ist;
    INSERT INTO anagrafiche.billing_account
        (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id)
    VALUES (v_ist, v_sr, v_p.utility_id::integer, script.fn_data_operativa() - 200,
            (SELECT categoria FROM _cfg))
    RETURNING id INTO v_ba;
    RETURN QUERY SELECT v_ist, v_ba, v_sr;
END
$f$;

SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE _f AS
SELECT so.k, f.* FROM _sogg so, LATERAL pg_temp.fornitura(so.k) f;
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 1-4. Il subentro sullo stesso PDP: nessun giorno senza cliente
-- ============================================================
CREATE TEMP TABLE _ced AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti
        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi - 100
      FROM _f f, _cfg c WHERE f.k = 'CED'
    RETURNING id
)
SELECT id FROM ins;

SELECT script.fn_subentro_cliente((SELECT pdp_id FROM _pdp WHERE k = 'P'), (SELECT oggi FROM _cfg));

CREATE TEMP TABLE _sub AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti
        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi
      FROM _f f, _cfg c WHERE f.k = 'SUB'
    RETURNING id
)
SELECT id FROM ins;

SELECT is(
    (SELECT data_chiusura FROM anagrafiche.clienti WHERE id = (SELECT id FROM _ced)),
    (SELECT oggi - 1 FROM _cfg),
    '1) subentro: il cedente e'' chiuso il giorno prima dell''attivazione nuova');

SELECT is(
    anagrafiche.fn_check_pdp_occupato((SELECT pdp_id FROM _pdp WHERE k = 'P'), (SELECT oggi - 1 FROM _cfg)),
    true,
    '2) il giorno di chiusura del cedente il PDP e'' occupato: nessun giorno senza cliente');

SELECT is(
    anagrafiche.fn_cliente_del_pdp((SELECT pdp_id FROM _pdp WHERE k = 'P'), (SELECT oggi - 1 FROM _cfg)),
    (SELECT id FROM _ced),
    '3) ... ed e'' il cedente il cliente di quel giorno');

SELECT is(
    anagrafiche.fn_cliente_del_pdp((SELECT pdp_id FROM _pdp WHERE k = 'P'), (SELECT oggi FROM _cfg)),
    (SELECT id FROM _sub),
    '4) dal giorno dopo e'' il subentrante');

-- ============================================================
-- 5-6. Un giorno solo, e lo stesso giorno a due
-- ============================================================
CREATE TEMP TABLE _uno AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti
        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id,
         data_attivazione, data_chiusura)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_ch, c.oggi - 30, c.oggi - 30
      FROM _f f, _cfg c WHERE f.k = 'UNO'
    RETURNING id, periodo
)
SELECT id, periodo FROM ins;

SELECT ok(
    (SELECT NOT isempty(periodo) AND periodo @> (SELECT oggi - 30 FROM _cfg) FROM _uno),
    '5) chiusura = attivazione: un giorno di fornitura, il periodo lo contiene');

-- Scopo: che cosa rifiuta un'istruzione: la frase e la colonna da accendere.
CREATE FUNCTION pg_temp.rifiuto(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE v_campo text;
BEGIN
    EXECUTE p_sql;
    RETURN 'PASSA';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_campo = COLUMN_NAME;
    RETURN v_campo || ' · ' || SQLERRM;
END
$f$;
-- La frase attesa: il PDP Q e il conto del cliente che lo occupa.
CREATE FUNCTION pg_temp.occupato(p_campo text, p_k text DEFAULT 'UNO') RETURNS text
LANGUAGE sql AS $f$
    SELECT p_campo || ' · ' || format(m.messaggio, p.pdp_codice, ba.codice)
      FROM config.messaggi_errore m, _pdp p, _f f
      JOIN anagrafiche.billing_account ba ON ba.id = f.ba_id
     WHERE m.codice = 'E_PDP_OCCUPATO' AND m.lingua = 'it' AND p.k = 'Q' AND f.k = p_k
$f$;

CREATE TEMP TABLE _due AS
SELECT format('INSERT INTO anagrafiche.clienti
                   (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
               VALUES (%s, %s, %s, %s, %L)',
              f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi - 30) AS sql
  FROM _f f, _cfg c WHERE f.k = 'DUE';

SELECT is(
    dbops.fn_pgtap_codice_errore((SELECT sql FROM _due)),
    'E_PDP_OCCUPATO',
    '6) attivarsi il giorno di chiusura del precedente sullo stesso PDP e'' sovrapposizione');

-- ============================================================
-- 7-9. Lo stato di nascita
-- ============================================================
SELECT throws_like(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id)
      SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_an
        FROM _f f, _cfg c WHERE f.k = 'ANN'$$,
    '%non può nascere nello stato%',
    '7) un cliente non nasce annullato -> E_CLIENTE_NASCE_ANNULLATO');

SELECT throws_like(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id)
      SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_ag
        FROM _f f, _cfg c WHERE f.k = 'ANN'$$,
    '%non può nascere nello stato%',
    '8) ne'' aggregante (gruppo AN) -> E_CLIENTE_NASCE_ANNULLATO');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id)
      SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_pr
        FROM _f f, _cfg c WHERE f.k = 'PRE'$$,
    '9) un cliente nasce pre-contrattuale: la regola tocca solo il gruppo AN');

-- ============================================================
-- 10. Il ruolo
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.clienti'::regclass
        AND t.tgfoid IN (SELECT p.oid FROM pg_proc p
                          WHERE p.proname = 'trgfn_clienti_guard_ruolo_cliente')),
    0,
    '10) il trigger del ruolo cliente non c''e'' piu'': lo garantiscono la FK e il guard del BA');

CREATE TEMP TABLE _ru1 AS
WITH ins AS (
    INSERT INTO anagrafiche.clienti (istanza_utility_id, billing_account_id, stato_cliente_id)
    SELECT f.istanza_id, f.ba_id, c.st_pr
      FROM _f f, _cfg c WHERE f.k = 'RU1'
    RETURNING soggetto_ruolo_id)
SELECT soggetto_ruolo_id FROM ins;

SELECT is(
    (SELECT soggetto_ruolo_id FROM _ru1),
    (SELECT soggetto_ruolo_id FROM _f WHERE k = 'RU1'),
    '11) un cliente senza ruolo prende quello del suo BA: lo scrive la copia');

SELECT throws_like(
    $$INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id)
      SELECT (SELECT soggetto_ruolo_id FROM _f WHERE k = 'PRE'), f.istanza_id, f.ba_id, c.st_pr
        FROM _f f, _cfg c WHERE f.k = 'RU2'$$,
    '%non corrisponde al billing account%',
    '12) un ruolo diverso da quello del BA si ferma (E_DOC_CLIENTE_DIVERSO_DA_BA)');

-- ============================================================
-- 13. Lo stato che pretende l'attivazione (rev 2026-12-01, V-1)
--   Ogni stato del catalogo, fatto nascere senza date sulla fornitura ANN
--   (7 e 8 non l'hanno occupata). Chi nascerebbe solleva apposta: la riga
--   si annulla e la fornitura resta libera per lo stato dopo.
--   L'elenco atteso e' scritto qui: e' il contratto, non una copia da
--   allineare (un fn_stati_cliente_fornitura svuotato non passa a vuoto).
-- ============================================================
CREATE FUNCTION pg_temp.nasce_senza_date(p_stato_id integer) RETURNS text
LANGUAGE plpgsql AS $f$
BEGIN
    INSERT INTO anagrafiche.clienti
          (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id)
    SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, p_stato_id
      FROM _f f WHERE f.k = 'ANN';
    RAISE EXCEPTION 'NASCE';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLERRM;
END
$f$;

SELECT is(
    (SELECT string_agg(sc.codice_interno, ',' ORDER BY sc.codice_interno COLLATE "C")
       FROM config.stati_cliente sc
      WHERE pg_temp.nasce_senza_date(sc.id) LIKE '%deve avere la data di attivazione%'),
    'AT,CF,CH,CM,CW,RS,SC,SF',
    '13) nato senza date, chiede l''attivazione esattamente ogni stato di fornitura');

-- ============================================================
-- 14-18. Il punto di prelievo occupato: che cosa si legge
-- ============================================================
SELECT is(
    pg_temp.rifiuto((SELECT sql FROM _due)),
    pg_temp.occupato('istanza_utility_id'),
    '14) la frase nomina il punto di prelievo e il conto del cliente che lo occupa');

INSERT INTO anagrafiche.clienti
    (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi - 20
  FROM _f f, _cfg c WHERE f.k = 'DUE';

SELECT is(
    pg_temp.rifiuto(format('UPDATE anagrafiche.clienti SET data_attivazione = %L WHERE billing_account_id = %s',
                           (SELECT oggi - 30 FROM _cfg), (SELECT ba_id FROM _f WHERE k = 'DUE'))),
    pg_temp.occupato('data_attivazione'),
    '15) l''attivazione portata indietro sul cliente di prima: lo stesso rifiuto, sul campo della data');

SELECT is(
    (SELECT count(*)::int FROM pg_constraint
      WHERE conrelid = 'anagrafiche.clienti'::regclass
        AND conname = 'ex_clienti_no_overlap_stesso_pdp' AND contype = 'x'),
    1,
    '16) il vincolo resta, per due scritture contemporanee');

-- DUE finisce ieri senza essere ancora chiuso, e da oggi c'e' ANN.
UPDATE anagrafiche.clienti SET data_chiusura = (SELECT oggi - 1 FROM _cfg)
 WHERE billing_account_id = (SELECT ba_id FROM _f WHERE k = 'DUE');
INSERT INTO anagrafiche.clienti
    (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
SELECT f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi
  FROM _f f, _cfg c WHERE f.k = 'ANN';

SELECT is(
    pg_temp.rifiuto(format('UPDATE anagrafiche.clienti SET data_chiusura = %L WHERE billing_account_id = %s',
                           (SELECT oggi FROM _cfg), (SELECT ba_id FROM _f WHERE k = 'DUE'))),
    pg_temp.occupato('data_chiusura', 'ANN'),
    '17) la chiusura portata avanti sul cliente di dopo: lo stesso rifiuto, su data_chiusura');

SELECT is(
    pg_temp.rifiuto((SELECT format('INSERT INTO anagrafiche.clienti
                                        (soggetto_ruolo_id, istanza_utility_id, billing_account_id, stato_cliente_id, data_attivazione)
                                    VALUES (%s, %s, %s, %s, %L)',
                                   f.soggetto_ruolo_id, f.istanza_id, f.ba_id, c.st_at, c.oggi)
                       FROM _f f, _cfg c WHERE f.k = 'ANN')),
    pg_temp.occupato('istanza_utility_id', 'ANN'),
    '18) un secondo cliente sullo stesso conto: il punto e'' occupato, e lo dice il guard');

SELECT * FROM finish();
ROLLBACK;
