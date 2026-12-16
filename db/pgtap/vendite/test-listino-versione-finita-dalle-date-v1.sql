-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la versione di listino finita la dicono le date, non uno stato.
--   script.fn_validita_finita, vendite.fn_listino_versione_stato_visibile,
--   vendite.fn_listino_versione_ferma, e i lettori: «Chiudi», il guard per stato,
--   le righe, il congelamento dell'offerta, l'attivazione, le righe vive.
--   Brief: brief-db-listino-versione-chiusa-dalle-date, giro 1a.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - finita = la fine e' passata alla data operativa; il giorno della fine e' dentro;
--   - una finita con una versione successiva fuori dalla bozza e' ferma; una bozza
--     dopo non conta, una futura si';
--   - una finita che e' l'ultima del listino si riapre, con una data da oggi in
--     avanti o togliendo la fine, se le sue righe oggi sarebbero ammesse;
--   - i prezzi di una finita non si scrivono e non si rettificano, anche prima del
--     giro del job; riaperta, si rettifica;
--   - l'offerta non congela una bozza ne' una finita; una futura si';
--   - l'attivazione chiude le precedenti in corso, anche nel passato, e non accorcia
--     una gia' finita;
--   - lo stato CHIUSA scritto dal job non cambia niente di tutto questo.
--
-- ⭐ TUTTO COSTRUITO: un listino per caso, dai builder; date relative a oggi.
--   Ogni listino nasce con la sua versione V, attivata, finita cento giorni fa.
--
-- Elenco test (plan 31):
--   1) fn_validita_finita: manca, ieri, oggi, domani
--   2) lo stato visibile: bozza (anche con la fine passata), futura, in vigore
--      (anche all'ultimo giorno), finita, con l'ordine
--   3) lo stato visibile di una riga CHIUSA dal job: finita
--   4) finita e ultima: «Chiudi» acceso
--   5) con una bozza dopo: ancora acceso
--   6) con una futura attivata dopo: spento, VERSIONE_CHIUSA con la chiave sua
--   7) ... e il verbo rifiuta con E_LISTINO_VERSIONE_NON_CHIUDIBILE
--   8) ... e il guard dice che il campo non si cambia, con la parola «finita»
--   9) la finita e ultima non si chiude nel passato
--  10) la finita e ultima non si tocca con un UPDATE diretto: la porta e' dei verbi
--  11) la riapertura con una data: torna in vigore oggi
--  12) la riapertura togliendo la fine: in vigore, aperta
--  13) una CHIUSA dal job si riapre anche lei, senza fine
--  14) ... le sue righe tornano «non in bozza», e la rettifica passa
--  15) la finita non ancora passata dal job: righe e rettifica dicono VERSIONE_CHIUSA
--  16) ... e il messaggio dice «finita»
--  17) una bozza con la fine passata si scrive
--  18) offerta: la futura si congela
--  19) offerta: la finita e la bozza no
--  20) l'anteprima dell'attivazione con decorrenza passata chiude la precedente
--  21) ... l'attivazione le da' una fine passata, e la precedente e' ferma
--  22) una gia' finita che tocca la decorrenza nuova non e' fra quelle da chiudere
--  23) ... e l'attivazione si ferma sull'esclusione
--  24) una bozza con la fine passata si attiva, e nasce finita
--  25) la finita e ultima, col prezzo di un articolo ancora a posto, si riapre
--  26) un articolo in una versione in corso non cambia tipologia; uno solo in una
--      finita si': la riga non e' viva
--  27) ... e quella versione non si riapre: RIGA_NON_AMMESSA con la chiave sua
--  28) ... il verbo la rifiuta, con una data e togliendo la fine
--  29) ... e il messaggio nomina l'articolo
--  30) un articolo ritirato mentre la versione era finita non ferma la riapertura
--  31) i due verbi bloccano il listino prima della versione (presidio sulla FORMA)
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(31);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE t_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('versione finita dalle date');

-- Scopo: la data operativa spostata di p_giorni.
CREATE FUNCTION pg_temp.oggi(p_giorni integer DEFAULT 0) RETURNS date LANGUAGE sql STABLE AS
$fx$ SELECT script.fn_data_operativa() + p_giorni $fx$;

CREATE TEMP TABLE t_v (k text PRIMARY KEY, id bigint, listino_id bigint, tipologia_id smallint);

-- Un listino per caso, con la sua V finita cento giorni fa.
DO $fx$
DECLARE k text;
BEGIN
    FOREACH k IN ARRAY ARRAY['ULTIMA', 'FERMA', 'DATA', 'APERTA', 'JOB', 'PASSATO', 'TOCCA', 'RIGA', 'RIGA2', 'RITIRATO', 'OFF'] LOOP
        INSERT INTO t_v
        SELECT k, l.listino_versione_id, l.listino_id, l.tipologia_id
          FROM dbops.fn_pgtap_crea_listino((SELECT utility_id FROM t_m), 'finita ' || k,
                                           pg_temp.oggi(-200), pg_temp.oggi(-100)) l;
    END LOOP;
END $fx$;

CREATE FUNCTION pg_temp.v(p_k text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM t_v WHERE k = p_k $fx$;

CREATE TEMP TABLE t_art AS
SELECT s.k, dbops.fn_pgtap_crea_articolo(
           ('PGT-VFD-' || s.k || '-' || substr(md5(clock_timestamp()::text || s.k), 1, 8))::varchar, false,
           p_listino_tipologia_id => (SELECT tipologia_id FROM t_v WHERE k = 'ULTIMA')) AS id
  FROM (VALUES ('A'), ('X'), ('Y'), ('R')) s(k);

CREATE FUNCTION pg_temp.art(p_k text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM t_art WHERE k = p_k $fx$;

-- Scopo: una bozza nuova nel listino del caso p_caso, col prezzo di p_art.
CREATE FUNCTION pg_temp.bozza(p_k text, p_caso text, p_dal date, p_al date, p_art text DEFAULT 'A')
RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE v_id bigint;
BEGIN
    INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal, valido_al)
    SELECT listino_id, 'PGT_' || p_k, p_dal, p_al FROM t_v WHERE k = p_caso
    RETURNING id INTO v_id;
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v_id, ARRAY[pg_temp.art(p_art)], 100);
    INSERT INTO t_v SELECT p_k, v_id, listino_id, tipologia_id FROM t_v WHERE k = p_caso;
    RETURN v_id;
END $fx$;

-- Scopo: lo stato visibile di una versione, 'CODICE/ordine'.
CREATE FUNCTION pg_temp.visibile(p_k text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT sv.codice || '/' || sv.ordine
    FROM vendite.listini_versioni lv
   CROSS JOIN LATERAL vendite.fn_listino_versione_stato_visibile(
                          lv.stato_doc_listino_versione_id, lv.valido_dal, lv.valido_al) sv
   WHERE lv.id = pg_temp.v(p_k)
$fx$;

-- Scopo: il motivo e la chiave di «Chiudi» sulla superficie, 'ACCESO' se non ce n'e'.
CREATE FUNCTION pg_temp.chiudi(p_k text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT COALESCE(a.chiusura_blocco_reason || ' ' || a.chiusura_blocco_reason_key, 'ACCESO')
    FROM vendite.vw_listini_versioni_azioni a WHERE a.versione_id = pg_temp.v(p_k)
$fx$;

-- Scopo: il verbo «Chiudi», come istruzione.
CREATE FUNCTION pg_temp.verbo(p_k text, p_al date) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT format('SELECT * FROM vendite.fn_programma_chiusura_versione_listino(%s, %L)', pg_temp.v(p_k), p_al)
$fx$;

-- Scopo: i codici di «si scrive» e «si rettifica» per la prima riga della versione.
CREATE FUNCTION pg_temp.righe(p_k text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT COALESCE(script.fn_check_listino_riga_scrivibile(r.listino_versione_id, r.id) -> 0 ->> 'codice', '-')
         || ' ' || COALESCE(script.fn_check_listino_riga_rettificabile(r.id) -> 0 ->> 'codice', '-')
    FROM vendite.listini_righe r
   WHERE r.listino_versione_id = pg_temp.v(p_k) ORDER BY r.id LIMIT 1
$fx$;

-- ============================================================
-- 1-3) I building block
-- ============================================================
SELECT is(
    ARRAY[script.fn_validita_finita(NULL), script.fn_validita_finita(pg_temp.oggi(-1)),
          script.fn_validita_finita(pg_temp.oggi()), script.fn_validita_finita(pg_temp.oggi(1))],
    ARRAY[false, true, false, false],
    '1) finita solo con la fine passata: senza fine no, ieri si'', oggi e domani no');

SELECT is(
    (SELECT string_agg(sv.codice || '/' || sv.ordine, ' ' ORDER BY c.n)
       FROM (VALUES (1, 'BOZZA', -10, NULL::int), (2, 'BOZZA', -10, -5), (3, 'ATTIVA', 5, 9),
                    (4, 'ATTIVA', -10, NULL), (5, 'ATTIVA', 0, 0), (6, 'ATTIVA', -10, -1)) c(n, stato, dal, al)
      CROSS JOIN LATERAL vendite.fn_listino_versione_stato_visibile(
                script.fn_doc_stato_id('vendite.listini_versioni'::regclass, c.stato),
                pg_temp.oggi(c.dal), pg_temp.oggi(c.al)) sv),
    'IN_BOZZA/1 IN_BOZZA/1 FUTURA/2 IN_VIGORE/3 IN_VIGORE/3 FINITA/4',
    '2) lo stato visibile: la bozza anche con la fine passata, futura, in vigore fino all''ultimo giorno, finita');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('JOB'), 'CHIUSA');
SELECT is(pg_temp.visibile('JOB') || ' ' || pg_temp.visibile('ULTIMA'), 'FINITA/4 FINITA/4',
    '3) passata dal job o no, la versione con la fine passata e'' finita');

-- ============================================================
-- 4-8) Ferma o no
-- ============================================================
SELECT is(pg_temp.chiudi('ULTIMA'), 'ACCESO', '4) finita e ultima del listino: «Chiudi» acceso');

DO $fx$ BEGIN PERFORM pg_temp.bozza('FERMA_B', 'FERMA', pg_temp.oggi(10), NULL); END $fx$;
SELECT is(pg_temp.chiudi('FERMA'), 'ACCESO', '5) una bozza dopo non conta: ancora acceso');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('FERMA_B'), 'ATTIVA');
SELECT is(pg_temp.chiudi('FERMA'),
    'VERSIONE_CHIUSA vendite.listini.azione_reason.versione_chiusa_con_successiva',
    '6) una futura attivata dopo conta: spento, col motivo e la chiave suoi');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.verbo('FERMA', pg_temp.oggi(5))),
    'E_LISTINO_VERSIONE_NON_CHIUDIBILE',
    '7) ... e il verbo rifiuta con lo stesso motivo');

SELECT throws_like(
    format('UPDATE vendite.listini_versioni SET valido_al = %L WHERE id = %s', pg_temp.oggi(5), pg_temp.v('FERMA')),
    '% finita: il campo valido_al non si puo''%',
    '8) ... e il guard: di una ferma non si cambia nemmeno la fine, e la chiama finita');

-- ============================================================
-- 9-14) La riapertura
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.verbo('ULTIMA', pg_temp.oggi(-1))),
    'E_LISTINO_VERSIONE_FINE_NEL_PASSATO',
    '9) la fine nuova di una finita non sta nel passato');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('UPDATE vendite.listini_versioni SET valido_al = %L WHERE id = %s',
                                        pg_temp.oggi(5), pg_temp.v('ULTIMA'))),
    'E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO',
    '10) la fine di una finita e ultima cambia solo dal verbo');

CREATE TEMP TABLE t_data AS
SELECT * FROM vendite.fn_programma_chiusura_versione_listino(pg_temp.v('DATA'), pg_temp.oggi(30));
SELECT is(
    (SELECT d.valido_al_prima || ' ' || d.valido_al_dopo || ' ' || pg_temp.visibile('DATA') FROM t_data d)
    || ' ' || (vendite.fn_listino_versione_in_vigore((SELECT listino_id FROM t_v WHERE k = 'DATA'), pg_temp.oggi())
               = pg_temp.v('DATA'))::text,
    pg_temp.oggi(-100) || ' ' || pg_temp.oggi(30) || ' IN_VIGORE/3 true',
    '11) riaperta con una data: torna in vigore oggi');

CREATE TEMP TABLE t_aperta AS
SELECT * FROM vendite.fn_programma_chiusura_versione_listino(pg_temp.v('APERTA'), NULL);
SELECT is(
    (SELECT COALESCE(a.valido_al_dopo::text, 'senza fine') || ' ' || pg_temp.visibile('APERTA') FROM t_aperta a),
    'senza fine IN_VIGORE/3',
    '12) riaperta togliendo la fine: in vigore, aperta');

CREATE TEMP TABLE t_job AS
SELECT * FROM vendite.fn_programma_chiusura_versione_listino(pg_temp.v('JOB'), NULL);
SELECT is(
    (SELECT s.codice_interno || ' ' || COALESCE(lv.valido_al::text, 'senza fine') || ' ' || pg_temp.visibile('JOB')
       FROM vendite.listini_versioni lv
       JOIN config.stati_doc_listino_versioni s ON s.id = lv.stato_doc_listino_versione_id
      WHERE lv.id = pg_temp.v('JOB')),
    'CHIUSA senza fine IN_VIGORE/3',
    '13) una CHIUSA dal job si riapre anche lei, e nessun vincolo pretende la fine');

SELECT is(pg_temp.righe('JOB'), 'E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA -',
    '14) ... le sue righe non sono in bozza, e il prezzo si rettifica: e'' il listino in uso');

-- ============================================================
-- 15-17) Le righe
-- ============================================================
SELECT is(pg_temp.righe('ULTIMA'), 'E_RIGA_LISTINO_VERSIONE_CHIUSA E_RIGA_LISTINO_VERSIONE_CHIUSA',
    '15) finita e non ancora passata dal job: le righe non si scrivono e non si rettificano');

SELECT throws_like(
    format('UPDATE vendite.listini_righe SET prezzo = prezzo + 1 WHERE listino_versione_id = %s', pg_temp.v('ULTIMA')),
    '%appartiene a una versione finita.%',
    '16) ... e il messaggio dice «finita», non il codice dello stato');

DO $fx$ BEGIN PERFORM pg_temp.bozza('BOZZA_VECCHIA', 'ULTIMA', pg_temp.oggi(-90), pg_temp.oggi(-80)); END $fx$;
SELECT lives_ok(
    format('UPDATE vendite.listini_righe SET prezzo = prezzo + 1 WHERE listino_versione_id = %s', pg_temp.v('BOZZA_VECCHIA')),
    '17) una bozza con la fine gia'' passata si scrive: decide prima la bozza');

-- ============================================================
-- 18-19) L'offerta
-- ============================================================
DO $fx$ BEGIN PERFORM pg_temp.bozza('OFF_FUT', 'OFF', pg_temp.oggi(10), NULL); END $fx$;
CREATE TEMP TABLE t_off AS
SELECT script.fn_check_listino_congelabile('OFFERTA_COMMERCIALE', (SELECT listino_id FROM t_v WHERE k = 'OFF'),
                                           pg_temp.v('OFF_FUT')) -> 0 ->> 'codice' AS bozza;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('OFF_FUT'), 'ATTIVA');
SELECT is(
    script.fn_check_listino_congelabile('OFFERTA_COMMERCIALE', (SELECT listino_id FROM t_v WHERE k = 'OFF'),
                                        pg_temp.v('OFF_FUT')),
    '[]'::jsonb,
    '18) l''offerta congela una versione futura');

SELECT is(
    (SELECT bozza FROM t_off) || ' ' ||
    (script.fn_check_listino_congelabile('OFFERTA_COMMERCIALE', (SELECT listino_id FROM t_v WHERE k = 'OFF'),
                                         pg_temp.v('OFF')) -> 0 ->> 'codice'),
    'E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA',
    '19) non congela una bozza, ne'' una finita che il job non ha ancora visto');

-- ============================================================
-- 20-24) L'attivazione
-- ============================================================
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('PASSATO_1', 'PASSATO', pg_temp.oggi(-50), NULL);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('PASSATO_1'), 'ATTIVA');
    PERFORM pg_temp.bozza('PASSATO_2', 'PASSATO', pg_temp.oggi(-20), NULL);
END $fx$;
SELECT is(
    (SELECT string_agg((d.versione_id = pg_temp.v('PASSATO_1'))::text || ' ' || d.valido_al_dopo, ',')
       FROM vendite.fn_versioni_listino_da_chiudere(pg_temp.v('PASSATO_2')) d),
    'true ' || pg_temp.oggi(-21),
    '20) l''anteprima con decorrenza passata: la sola precedente in corso, al giorno prima');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('PASSATO_2'), 'ATTIVA');
SELECT is(
    pg_temp.visibile('PASSATO_1') || ' ' || vendite.fn_listino_versione_ferma(pg_temp.v('PASSATO_1'))::text
    || ' ' || pg_temp.visibile('PASSATO_2') || ' ' || vendite.fn_listino_versione_ferma(pg_temp.v('PASSATO_2'))::text,
    'FINITA/4 true IN_VIGORE/3 false',
    '21) ... l''attivazione le da'' una fine gia'' passata: finita e ferma; la nuova e'' in vigore');

DO $fx$ BEGIN PERFORM pg_temp.bozza('TOCCA_2', 'TOCCA', pg_temp.oggi(-120), NULL); END $fx$;
SELECT is_empty(
    format('SELECT * FROM vendite.fn_versioni_listino_da_chiudere(%s)', pg_temp.v('TOCCA_2')),
    '22) una gia'' finita che tocca la decorrenza nuova non si accorcia');

SELECT throws_ok(
    format($q$SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', %s, 'ATTIVA')$q$, pg_temp.v('TOCCA_2')),
    '23P01', NULL,
    '23) ... e l''attivazione si ferma sull''esclusione fra periodi');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('BOZZA_VECCHIA'), 'ATTIVA');
SELECT is(pg_temp.visibile('BOZZA_VECCHIA'), 'FINITA/4',
    '24) una bozza con la fine gia'' passata si attiva, e nasce finita');

-- ============================================================
-- 25-30) Le righe di una finita non sono vive, e la riapertura le rigiudica
-- ============================================================
-- L'articolo X sta in una versione ancora in corso, Y solo in una finita, l'ultima
-- del suo listino.
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('RIGA_X', 'RIGA', pg_temp.oggi(-30), NULL, 'X');
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('RIGA_X'), 'ATTIVA');
    PERFORM pg_temp.bozza('RIGA_Y', 'RIGA2', pg_temp.oggi(-90), pg_temp.oggi(-60), 'Y');
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('RIGA_Y'), 'ATTIVA');
END $fx$;

-- La correzione della struttura la fa il SUPER_ADMIN; il contesto si rimette dopo.
CREATE TEMP TABLE t_ctx AS SELECT current_setting('app.current_user_id', true) AS prima;
CREATE TEMP TABLE t_sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-versione-finita', true);

-- Scopo: il SUPER_ADMIN porta l'articolo a un'altra tipologia di listino: il codice
--   d'errore, 'passa' se passa.
CREATE FUNCTION pg_temp.cambia_tipologia(p_art text) RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v text;
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_sa));
    v := COALESCE(dbops.fn_pgtap_codice_errore(
             format('SELECT catalogo.fn_articolo_correggi_struttura(%L, %L::jsonb)', pg_temp.art(p_art),
                    jsonb_build_object('listino_tipologia_id',
                        (SELECT min(t.id) FROM config.listini_tipologie t
                          WHERE t.attivo AND t.id <> (SELECT tipologia_id FROM t_v WHERE k = 'RIGA'))))), 'passa');
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT prima FROM t_ctx)::integer);
    RETURN v;
END $fx$;

SELECT is(pg_temp.chiudi('RIGA_Y'), 'ACCESO',
    '25) prima: la finita col prezzo di Y e'' l''ultima del listino, e si riapre');

SELECT is(pg_temp.cambia_tipologia('X') || ' ' || pg_temp.cambia_tipologia('Y'),
    'E_ARTICOLO_STRUTTURA_RIGHE_APERTE passa',
    '26) X, in una versione in corso, non cambia tipologia; Y, solo in una finita, si'': la sua riga non e'' viva');

SELECT is(pg_temp.chiudi('RIGA_Y'),
    'RIGA_NON_AMMESSA vendite.listini.azione_reason.riapertura_riga_non_ammessa',
    '27) ... e quella versione non si riapre piu'': la superficie dice perche''');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(pg_temp.verbo('RIGA_Y', pg_temp.oggi(5))),
          dbops.fn_pgtap_codice_errore(pg_temp.verbo('RIGA_Y', NULL))],
    ARRAY['E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA', 'E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA'],
    '28) ... il verbo la rifiuta, con una data e togliendo la fine');

SELECT throws_like(
    pg_temp.verbo('RIGA_Y', pg_temp.oggi(5)),
    '%l''articolo ' || (SELECT a.codice FROM catalogo.articoli a WHERE a.id = pg_temp.art('Y')) || ' oggi%',
    '29) ... e nomina l''articolo');

-- Il ritiro vale per una scelta nuova, non per la riga che c'e' gia'.
DO $fx$ BEGIN
    PERFORM pg_temp.bozza('RIGA_R', 'RITIRATO', pg_temp.oggi(-90), pg_temp.oggi(-60), 'R');
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', pg_temp.v('RIGA_R'), 'ATTIVA');
    UPDATE catalogo.articoli SET obsoleto_dal = pg_temp.oggi(-1) WHERE id = pg_temp.art('R');
END $fx$;
SELECT is(
    (SELECT script.fn_e_obsoleto(a.obsoleto_dal)::text FROM catalogo.articoli a WHERE a.id = pg_temp.art('R'))
    || ' ' || pg_temp.chiudi('RIGA_R')
    || ' ' || COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.verbo('RIGA_R', pg_temp.oggi(5))), 'passa'),
    'true ACCESO passa',
    '30) un articolo ritirato non ferma la riapertura, ne'' sulla superficie ne'' nel verbo');

-- ============================================================
-- 31) La forma — presidio sulla FORMA, dichiarato tale
-- ============================================================
-- Due sessioni insieme non si costruiscono in una transazione: si guarda che tutti
-- e due i verbi blocchino il listino, e prima della versione.
SELECT is(
    (SELECT count(*)::int
       FROM unnest(ARRAY['vendite.fn_attiva_versione_listino', 'vendite.fn_programma_chiusura_versione_listino']) f(n)
      CROSS JOIN LATERAL (SELECT regexp_replace(pg_get_functiondef(f.n::regproc), '--[^\n]*', '', 'g') AS t) x
      WHERE x.t ~ 'FROM vendite\.listini l\s.*FOR NO KEY UPDATE.*FROM vendite\.listini_versioni lv\s.*FOR UPDATE'),
    2,
    '31) i due verbi bloccano il listino prima della versione');

SELECT * FROM finish();
ROLLBACK;
