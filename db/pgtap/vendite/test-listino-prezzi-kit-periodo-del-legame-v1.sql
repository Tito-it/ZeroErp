-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il prezzo di un componente porta il periodo del suo legame di distinta, non
--   quello della versione di listino.
--   script.trgfn_listini_righe_comp_guard_coerenza_bom,
--   catalogo.trgfn_articoli_componenti_prolunga_prezzi (e la porta di
--   vendite.trgfn_listini_righe_comp_guard_immutabilita_v5),
--   vendite.fn_clona_versione_listino, vendite.fn_prezzi_legame_oltre_la_fine,
--   script.fn_check_versione_listino_attivabile.
--   Brief: brief-db-listino-versione-chiusa-dalle-date, giro 1a (D-8, §11.1 e §11.2).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - chi ha fissato una versione trova i prezzi del kit anche dopo la fine della
--     versione, come quelli di un articolo semplice: ne' un errore, ne' il prezzo
--     dell'articolo sciolto;
--   - prolungata una versione, o allungata una bozza, i prezzi del kit la seguono;
--   - un legame che si allunga porta con se' i suoi prezzi, in ogni azienda: per ogni
--     versione l'ultimo periodo attivo, non gli altri e non le righe spente;
--   - il clone scrive il periodo del legame, uno per legame;
--   - chiudendo un legame, l'esito guarda l'inizio piu' alto fra riga e versione;
--   - un prezzo che non vale in nessun giorno della versione non conta per attivarla.
--
-- ⭐ TUTTO COSTRUITO: due aziende (MIA e ALTRUI), il kit K con F1 (sciolto 110, nel kit
--   80) e F2 (solo nel kit, 40), un listino per caso; date relative a oggi.
--
-- Elenco test (plan 22):
--   1) un prezzo col periodo del legame, piu' largo della versione, entra
--   2) un prezzo fuori dal periodo del legame no (la FK temporale)
--   3) A: versione fissata che finisce perche' si attiva la successiva: 80 e 40
--   4) B: versione fissata con la fine scritta gia' in bozza: 80 e 40
--   5) C: versione prolungata con «Chiudi», giorno nella parte nuova: 80 e 40
--   6) D: bozza allungata dopo aver scritto i prezzi: 80 e 40
--   7) l'articolo sciolto resta a 110
--   8) il legame L3 finisce: il suo prezzo finisce con lui
--   9) L3 si allunga: il prezzo in corso lo segue, anche in una versione attivata
--  10) ... anche nel listino di un'altra azienda
--  11) ... il periodo precedente e la riga spenta restano com'erano
--  12) L3 perde la fine: il prezzo resta aperto con lui
--  13) la porta si richiude
--  14) il clone: un componente per legame, col periodo del legame e l'ultimo prezzo
--  15) il clone salta il legame che non tocca la versione nuova
--  16) chiudere L1 a oggi: CHIUDE, BLOCCA e TOGLIE secondo l'inizio della versione
--  17) ... con lo stato visibile di ogni versione
--  18) ... e l'inizio di un prezzo e' quello della versione, se viene dopo il legame
--  19) una bozza coi soli prezzi di un legame finito prima non si attiva: senza righe
--  20) ... e basta un giorno in comune perche' si attivi
--  21) un kit a quota fissa fuori dal periodo non chiede la periodicita'
--  22) ... dentro il periodo si'
-- ------------------------------------------------------------

BEGIN;

-- L'azienda ALTRUI, prima del contesto.
CREATE TEMP TABLE t_altrui AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE t_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('prezzi del kit dal legame');
CREATE TEMP TABLE t_mio AS SELECT current_setting('app.current_user_id')::integer AS utente;

-- Scopo: la data operativa spostata di p_giorni.
CREATE FUNCTION pg_temp.oggi(p_giorni integer DEFAULT 0) RETURNS date LANGUAGE sql STABLE AS
$fx$ SELECT script.fn_data_operativa() + p_giorni $fx$;

CREATE TEMP TABLE t_l (k text PRIMARY KEY, listino_id bigint, tipologia_id smallint);
CREATE TEMP TABLE t_v (k text PRIMARY KEY, id bigint);

-- Scopo: un listino per caso, con una versione vecchia che non tocca le altre.
CREATE FUNCTION pg_temp.listino(p_k text) RETURNS void LANGUAGE sql AS $fx$
  INSERT INTO t_l SELECT p_k, l.listino_id, l.tipologia_id
    FROM dbops.fn_pgtap_crea_listino((SELECT utility_id FROM t_m), 'kit ' || p_k,
                                     pg_temp.oggi(-500), pg_temp.oggi(-450)) l
$fx$;
SELECT pg_temp.listino(k) FROM unnest(ARRAY['A', 'B', 'C', 'D', 'L3', 'CLONE', 'ESITO']) k;

CREATE TEMP TABLE t_art AS
SELECT s.k, dbops.fn_pgtap_crea_articolo(
           ('PGT-KPL-' || s.k || '-' || substr(md5(clock_timestamp()::text || s.k), 1, 8))::varchar, false,
           p_listino_tipologia_id => (SELECT tipologia_id FROM t_l WHERE k = 'A'),
           p_is_composito => s.k = 'K') AS id
  FROM (VALUES ('K'), ('F1'), ('F2'), ('F3')) s(k);

CREATE FUNCTION pg_temp.art(p_k text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM t_art WHERE k = p_k $fx$;

INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal, valido_al)
VALUES (pg_temp.art('K'), pg_temp.art('F1'), 1, pg_temp.oggi(-300), NULL),
       (pg_temp.art('K'), pg_temp.art('F2'), 1, pg_temp.oggi(-300), NULL),
       (pg_temp.art('K'), pg_temp.art('F3'), 1, pg_temp.oggi(-300), pg_temp.oggi(20));

CREATE FUNCTION pg_temp.leg(p_f text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT ac.id FROM catalogo.articoli_componenti ac WHERE ac.componente_id = pg_temp.art(p_f) $fx$;

-- Scopo: il prezzo di un componente nella versione, nel periodo dato (default: quello
--   del legame, come lo scrive l'applicazione).
CREATE FUNCTION pg_temp.prezzo(p_v text, p_f text, p_prezzo numeric,
                               p_dal date DEFAULT NULL, p_al date DEFAULT NULL, p_attivo boolean DEFAULT true)
RETURNS bigint LANGUAGE sql AS $fx$
  INSERT INTO vendite.listini_righe_componenti (listino_versione_id, articolo_componente_id,
         articolo_padre_id, articolo_figlio_id, prezzo, valido_dal, valido_al, attivo)
  SELECT (SELECT id FROM t_v WHERE k = p_v), ac.id, ac.prodotto_id, ac.componente_id, p_prezzo,
         COALESCE(p_dal, ac.valido_dal), CASE WHEN p_dal IS NULL THEN ac.valido_al ELSE p_al END, p_attivo
    FROM catalogo.articoli_componenti ac
   WHERE ac.id = pg_temp.leg(p_f)
  RETURNING id
$fx$;

-- Scopo: una bozza nel listino del caso, con F1 sciolto a 110 e, se chiesto, il kit
--   con F1 a 80 e F2 a 40.
CREATE FUNCTION pg_temp.bozza(p_k text, p_l text, p_dal date, p_al date, p_kit boolean DEFAULT true)
RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE v_id bigint;
BEGIN
    INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal, valido_al)
    SELECT listino_id, 'PGT_' || p_k, p_dal, p_al FROM t_l WHERE k = p_l
    RETURNING id INTO v_id;
    INSERT INTO t_v VALUES (p_k, v_id);
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v_id, ARRAY[pg_temp.art('F1')], 110);
    IF p_kit THEN
        PERFORM pg_temp.prezzo(p_k, 'F1', 80);
        PERFORM pg_temp.prezzo(p_k, 'F2', 40);
    END IF;
    RETURN v_id;
END $fx$;

CREATE FUNCTION pg_temp.v(p_k text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM t_v WHERE k = p_k $fx$;

CREATE FUNCTION pg_temp.attiva(p_k text) RETURNS text LANGUAGE sql AS
$fx$ SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v(p_k), 'ATTIVA') $fx$;

-- Scopo: il prezzo di un articolo per chi ha fissato la versione, a un giorno:
--   nel kit K, o sciolto. L'esito al posto del prezzo se non c'e'.
CREATE FUNCTION pg_temp.risolvi(p_v text, p_f text, p_data date, p_nel_kit boolean DEFAULT true)
RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT COALESCE(r.esito_codice, trim_scale(r.prezzo_finale)::text)
    FROM vendite.fn_resolve_prezzo_listino_v2_esito(
             pg_temp.art(p_f), (SELECT a.uom_id FROM catalogo.articoli a WHERE a.id = pg_temp.art(p_f)), p_data,
             (SELECT billing_account_id FROM t_m), (SELECT utility_id FROM t_m),
             script.fn_pgtap_emittente_sr_operatore(),
             p_articolo_padre_contesto       => CASE WHEN p_nel_kit THEN pg_temp.art('K') END,
             p_listino_versione_id_preferito => pg_temp.v(p_v)) r
$fx$;

CREATE FUNCTION pg_temp.kit(p_v text, p_data date) RETURNS text LANGUAGE sql STABLE AS
$fx$ SELECT pg_temp.risolvi(p_v, 'F1', p_data) || ' ' || pg_temp.risolvi(p_v, 'F2', p_data) $fx$;

-- ============================================================
-- 1-2) Il periodo ammesso
-- ============================================================
DO $fx$ BEGIN PERFORM pg_temp.bozza('B', 'B', pg_temp.oggi(-50), pg_temp.oggi(10), false); END $fx$;

SELECT lives_ok($$SELECT pg_temp.prezzo('B', 'F1', 80), pg_temp.prezzo('B', 'F2', 40)$$,
    '1) un prezzo col periodo del legame, piu'' largo della versione, entra');

SELECT throws_ok(
    $$SELECT pg_temp.prezzo('B', 'F3', 5, pg_temp.oggi(21), pg_temp.oggi(30))$$,
    '23503', NULL,
    '2) un prezzo fuori dal periodo del legame no: lo tiene la FK temporale');

-- ============================================================
-- 3-7) Chi ha fissato la versione trova i prezzi del kit
-- ============================================================
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('A1', 'A', pg_temp.oggi(-50), NULL);
    PERFORM pg_temp.attiva('A1');
    PERFORM pg_temp.bozza('A2', 'A', pg_temp.oggi(20), NULL);
    PERFORM pg_temp.attiva('A2');

    PERFORM pg_temp.attiva('B');

    PERFORM pg_temp.bozza('C', 'C', pg_temp.oggi(-50), pg_temp.oggi(10));
    PERFORM pg_temp.attiva('C');
    PERFORM vendite.fn_programma_chiusura_versione_listino(pg_temp.v('C'), pg_temp.oggi(60));

    PERFORM pg_temp.bozza('D', 'D', pg_temp.oggi(-50), pg_temp.oggi(10));
    UPDATE vendite.listini_versioni SET valido_al = pg_temp.oggi(60) WHERE id = pg_temp.v('D');
    PERFORM pg_temp.attiva('D');
END $fx$;

SELECT is(
    (SELECT lv.valido_al FROM vendite.listini_versioni lv WHERE lv.id = pg_temp.v('A1')) || ' '
    || pg_temp.kit('A1', pg_temp.oggi(40)),
    pg_temp.oggi(19) || ' 80 40',
    '3) A: la versione fissata finisce perche'' si attiva la successiva, i prezzi del kit restano');
SELECT is(pg_temp.kit('B', pg_temp.oggi(40)), '80 40',
    '4) B: la versione fissata ha la fine scritta gia'' in bozza, i prezzi del kit restano');
SELECT is(pg_temp.kit('C', pg_temp.oggi(40)), '80 40',
    '5) C: la versione prolungata ha i prezzi del kit nella parte nuova');
SELECT is(pg_temp.kit('D', pg_temp.oggi(40)), '80 40',
    '6) D: la bozza allungata dopo aver scritto i prezzi li ha nella parte nuova');
SELECT is(pg_temp.risolvi('C', 'F1', pg_temp.oggi(40), false), '110',
    '7) l''articolo sciolto tiene il suo prezzo');

-- ============================================================
-- 8-13) Il legame che si allunga
-- ============================================================
-- MIA: due periodi di L3 (il secondo in corso) e una riga spenta. ALTRUI: uno.
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('L3', 'L3', pg_temp.oggi(-50), NULL, false);
    PERFORM pg_temp.prezzo('L3', 'F3', 5, pg_temp.oggi(-300), pg_temp.oggi(-10));
    PERFORM pg_temp.prezzo('L3', 'F3', 6, pg_temp.oggi(-9), pg_temp.oggi(20));
    PERFORM pg_temp.prezzo('L3', 'F3', 7, pg_temp.oggi(0), pg_temp.oggi(15), false);
    PERFORM pg_temp.attiva('L3');

    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altrui));
    PERFORM pg_temp.listino('ALTRUI');
    PERFORM pg_temp.bozza('ALTRUI', 'ALTRUI', pg_temp.oggi(-50), NULL, false);
    PERFORM pg_temp.prezzo('ALTRUI', 'F3', 9);
    PERFORM pg_temp.attiva('ALTRUI');
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT utente FROM t_mio));
END $fx$;

-- Scopo: le fini dei prezzi di L3 in una versione, 'prezzo:giorni da oggi'.
CREATE FUNCTION pg_temp.fini(p_v text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT string_agg(trim_scale(c.prezzo) || ':' || COALESCE((c.valido_al - pg_temp.oggi())::text, 'aperta'),
                    ' ' ORDER BY c.prezzo)
    FROM vendite.listini_righe_componenti c
   WHERE c.listino_versione_id = pg_temp.v(p_v) AND c.articolo_componente_id = pg_temp.leg('F3')
$fx$;

-- Scopo: la stessa cosa, letta dall'operatore di ALTRUI.
CREATE FUNCTION pg_temp.fini_altrui() RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v text;
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altrui));
    v := pg_temp.fini('ALTRUI');
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT utente FROM t_mio));
    RETURN v;
END $fx$;

SELECT is(pg_temp.fini('L3'), '5:-10 6:20 7:15', '8) prima: il prezzo in corso finisce col legame, fra venti giorni');

UPDATE catalogo.articoli_componenti SET valido_al = pg_temp.oggi(80) WHERE id = pg_temp.leg('F3');

SELECT is(split_part(pg_temp.fini('L3'), ' ', 2), '6:80',
    '9) il legame si allunga: il prezzo in corso lo segue, in una versione attivata');
SELECT is(pg_temp.fini_altrui(), '9:80', '10) ... anche nel listino di un''altra azienda');
SELECT is(split_part(pg_temp.fini('L3'), ' ', 1) || ' ' || split_part(pg_temp.fini('L3'), ' ', 3), '5:-10 7:15',
    '11) ... il periodo precedente e la riga spenta restano com''erano');

UPDATE catalogo.articoli_componenti SET valido_al = NULL WHERE id = pg_temp.leg('F3');
SELECT is(pg_temp.fini('L3') || ' ' || pg_temp.fini_altrui(), '5:-10 6:aperta 7:15 9:aperta',
    '12) il legame perde la fine: il prezzo resta aperto con lui');

SELECT is(COALESCE(current_setting('zeroerp.legame_distinta_chiudi', true), ''), '',
    '13) la porta dei prezzi del legame si richiude');

-- ============================================================
-- 14-15) Il clone
-- ============================================================
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('SORG', 'CLONE', pg_temp.oggi(-50), NULL, false);
    PERFORM pg_temp.prezzo('SORG', 'F1', 70, pg_temp.oggi(-300), pg_temp.oggi(-10));
    PERFORM pg_temp.prezzo('SORG', 'F1', 75, pg_temp.oggi(-9), NULL);
    PERFORM pg_temp.prezzo('SORG', 'F2', 40);
END $fx$;

CREATE TEMP TABLE t_clone AS
SELECT * FROM vendite.fn_clona_versione_listino(pg_temp.v('SORG'), 'PGT_CLONE', pg_temp.oggi(100), pg_temp.oggi(200));

SELECT is(
    (SELECT c.componenti_copiati || ' ' || c.componenti_saltati || ' ' ||
            (SELECT string_agg(trim_scale(x.prezzo) || ':' || (x.valido_dal - pg_temp.oggi()) || ':'
                               || COALESCE((x.valido_al - pg_temp.oggi())::text, 'aperta'), ' ' ORDER BY x.prezzo)
               FROM vendite.listini_righe_componenti x WHERE x.listino_versione_id = c.versione_id)
       FROM t_clone c),
    '2 0 40:-300:aperta 75:-300:aperta',
    '14) il clone: uno per legame, col periodo del legame; di due periodi vale l''ultimo prezzo');

-- L4: un legame gia' finito fra dieci giorni, che la versione nuova non tocca.
INSERT INTO t_art SELECT 'F4', dbops.fn_pgtap_crea_articolo(
    ('PGT-KPL-F4-' || substr(md5(clock_timestamp()::text), 1, 8))::varchar, false,
    p_listino_tipologia_id => (SELECT tipologia_id FROM t_l WHERE k = 'A'));
INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal, valido_al)
VALUES (pg_temp.art('K'), pg_temp.art('F4'), 1, pg_temp.oggi(-300), pg_temp.oggi(10));
SELECT pg_temp.prezzo('SORG', 'F4', 3);
SELECT is(
    (SELECT c.componenti_copiati || ' ' || c.componenti_saltati
       FROM vendite.fn_clona_versione_listino(pg_temp.v('SORG'), 'PGT_CLONE2', pg_temp.oggi(100)) c),
    '2 1',
    '15) il legame che finisce prima della versione nuova si salta, e si conta');

-- ============================================================
-- 16-18) Gli esiti della chiusura di un legame
-- ============================================================
-- Un legame tutto suo, F5: una versione finita, una in vigore, una futura, una bozza.
INSERT INTO t_art SELECT 'F5', dbops.fn_pgtap_crea_articolo(
    ('PGT-KPL-F5-' || substr(md5(clock_timestamp()::text), 1, 8))::varchar, false,
    p_listino_tipologia_id => (SELECT tipologia_id FROM t_l WHERE k = 'A'));
INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal)
VALUES (pg_temp.art('K'), pg_temp.art('F5'), 1, pg_temp.oggi(-300));
DO $fx$
DECLARE r record;
BEGIN
    FOR r IN SELECT * FROM (VALUES ('E1', -200, -100), ('E2', -50, 50), ('E3', 60, 90), ('E4', 100, NULL::int)) e(k, dal, al) LOOP
        PERFORM pg_temp.bozza(r.k, 'ESITO', pg_temp.oggi(r.dal), pg_temp.oggi(r.al), false);
        PERFORM pg_temp.prezzo(r.k, 'F5', 1);
        IF r.k <> 'E4' THEN PERFORM pg_temp.attiva(r.k); END IF;
    END LOOP;
END $fx$;

CREATE TEMP TABLE t_esito AS
SELECT v.k, x.* FROM vendite.fn_prezzi_legame_oltre_la_fine(pg_temp.leg('F5'), pg_temp.oggi()) x
  JOIN t_v v ON v.id = x.listino_versione_id;

SELECT is((SELECT string_agg(k || ':' || esito, ' ' ORDER BY k) FROM t_esito),
    'E1:CHIUDE E2:CHIUDE E3:BLOCCA E4:TOGLIE',
    '16) chiudere a oggi: la finita e quella in corso si accorciano, la futura blocca, la bozza si toglie');
SELECT is((SELECT string_agg(k || ':' || stato_visibile, ' ' ORDER BY k) FROM t_esito),
    'E1:FINITA E2:IN_VIGORE E3:FUTURA E4:IN_BOZZA',
    '17) ... con lo stato visibile di ogni versione');
SELECT is((SELECT string_agg(k || ':' || (valido_dal - pg_temp.oggi()), ' ' ORDER BY k) FROM t_esito),
    'E1:-200 E2:-50 E3:60 E4:100',
    '18) ... l''inizio del prezzo e'' quello della versione, non quello del legame');

-- ============================================================
-- 19-22) L'attivazione conta i prezzi che valgono nella versione
-- ============================================================
-- Scopo: una bozza nel listino ATT, senza prezzi.
CREATE FUNCTION pg_temp.vuota(p_k text, p_dal date, p_al date) RETURNS void LANGUAGE sql AS $fx$
  WITH n AS (INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal, valido_al)
             SELECT listino_id, 'PGT_' || p_k, p_dal, p_al FROM t_l WHERE k = 'ATT' RETURNING id)
  INSERT INTO t_v SELECT p_k, id FROM n
$fx$;

-- Scopo: il codice del primo motivo che ferma l'attivazione, '-' se non ce n'e'.
CREATE FUNCTION pg_temp.attivabile(p_k text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT COALESCE(script.fn_check_versione_listino_attivabile(pg_temp.v(p_k)) -> 0 ->> 'codice', '-')
$fx$;

-- F4: il legame finisce fra dieci giorni.
DO $fx$ BEGIN
    PERFORM pg_temp.listino('ATT');
    PERFORM pg_temp.vuota('FUORI', pg_temp.oggi(11), pg_temp.oggi(30));
    PERFORM pg_temp.prezzo('FUORI', 'F4', 3);
END $fx$;
SELECT is(
    pg_temp.attivabile('FUORI') || ' ' || COALESCE(dbops.fn_pgtap_codice_errore(
        format('SELECT * FROM vendite.fn_attiva_versione_listino(%s)', pg_temp.v('FUORI'))), 'passa'),
    'E_LISTINO_VERSIONE_SENZA_RIGHE E_LISTINO_VERSIONE_SENZA_RIGHE',
    '19) il legame finisce il giorno prima della versione: nessun prezzo che valga, la check e il verbo la fermano');

UPDATE vendite.listini_versioni SET valido_dal = pg_temp.oggi(10) WHERE id = pg_temp.v('FUORI');
SELECT is(
    pg_temp.attivabile('FUORI') || ' ' || COALESCE(dbops.fn_pgtap_codice_errore(
        format('SELECT * FROM vendite.fn_attiva_versione_listino(%s)', pg_temp.v('FUORI'))), 'passa'),
    '- passa',
    '20) ... con un giorno in comune il prezzo conta, e la versione si attiva');

-- Un kit a quota fissa, col legame che finisce fra dieci giorni e senza periodicita'.
INSERT INTO t_art SELECT s.k, dbops.fn_pgtap_crea_articolo(
    ('PGT-KPL-' || s.k || '-' || substr(md5(clock_timestamp()::text || s.k), 1, 8))::varchar, false,
    p_listino_tipologia_id => (SELECT t.id FROM config.listini_tipologie t WHERE t.codice = 'QUOTA_FISSA'),
    p_is_composito => s.k = 'KQ')
  FROM (VALUES ('KQ'), ('FQ')) s(k);
INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal, valido_al)
VALUES (pg_temp.art('KQ'), pg_temp.art('FQ'), 1, pg_temp.oggi(-300), pg_temp.oggi(10));
DO $fx$ BEGIN
    PERFORM pg_temp.vuota('QUOTA', pg_temp.oggi(40), pg_temp.oggi(60));
    PERFORM pg_temp.prezzo('QUOTA', 'FQ', 4);
    PERFORM pg_temp.prezzo('QUOTA', 'F1', 80);
END $fx$;
SELECT is(pg_temp.attivabile('QUOTA'), '-',
    '21) il kit a quota fissa fuori dal periodo non chiede la periodicita''');

UPDATE vendite.listini_versioni SET valido_dal = pg_temp.oggi(5) WHERE id = pg_temp.v('QUOTA');
SELECT is(pg_temp.attivabile('QUOTA'), 'E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA',
    '22) ... dentro il periodo si''');

SELECT * FROM finish();
ROLLBACK;
