-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il blocco e' di qualcuno. Un blocco intestato a un cliente ferma le bolle
--   degli altri e non la sua; la sua lo consuma, dal piu' vecchio, e lascia aperto
--   il resto; l'annullo della bolla lo riapre. Uno con la sola nota ferma tutti.
--   Il blocco sta sull'articolo, e la check della bolla lo conta per articolo.
--   Brief: brief-db-revisione-magazzino, sezione 13.
--
-- Il mondo: un magazzino senza ubicazioni; SEMPLICE 10 pezzi; A_LOTTI 5 nel lotto A
--   e 5 nel lotto B; due clienti, ROSSI e BIANCHI; ROSSI anche in un secondo ruolo.
--
-- Elenco test (plan 21):
--    1) un blocco con il lotto -> E_MAG_BLOCCO_SOLO_ARTICOLO
--    2) un blocco su un articolo per lotti, senza il lotto -> si apre
--    3) blocco per ROSSI, bolla per BIANCHI oltre il libero -> fermata
--    4) la check della bolla per ROSSI non ha motivi
--    5) ...e la bolla per ROSSI si emette
--    6) il blocco e' CHIUSA, col movimento che l'ha consumato e quanto
--    7) il residuo e' un blocco nuovo: 5 pezzi, stesso beneficiario e stessa nota
--    8) la seconda bolla per ROSSI consuma due blocchi, dal piu' vecchio
--    9) ...e ne resta uno da 1 pezzo
--   10) annullata: i due blocchi tornano, per quanto era stato consumato
--   11) ...e il riservato a ROSSI e' di nuovo 7
--   12) un blocco per ROSSI in un altro ruolo lo ferma: il ruolo conta
--   13) un blocco con la sola nota ferma anche ROSSI
--   14) una bolla di trasferimento verso ROSSI: i suoi blocchi la fermano
--   15) ...e sotto il libero parte senza consumarne nessuno
--   16) due lotti da 5 con 3 pezzi bloccati per altri: la CHECK lo dice, non il registro
--   17) sul solo fisico ogni lotto passerebbe: il motivo e' il totale dell'articolo
--   18) il beneficiario della bolla di vendita e' il destinatario
--   19) ...e quello della bolla di trasferimento non c'e'
--   20) l'annullo di una bolla mai emessa non scrive movimenti e non da' errore
--   21) liberare un blocco gia' consumato: E_MAG_BLOCCO_GIA_CHIUSO
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
-- Con il contesto aperto i due mondi cliente riusano l'azienda di chi agisce.
CREATE TEMP TABLE _rossi   AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('BLKROSSI');
CREATE TEMP TABLE _bianchi AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('BLKBIANCHI');
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'emetti_ddt');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'blocca_merce');
END $az$;

CREATE TEMP TABLE _fix (mag bigint, mag_b bigint, art_s uuid, art_l uuid, lotto_a bigint, lotto_b bigint,
                        rossi bigint, bianchi bigint, rossi_altro_ruolo bigint);
DO $fix$
DECLARE
    v_mag bigint; v_mag_b bigint; v_s uuid; v_l uuid; v_la bigint; v_lb bigint; v_inv bigint;
BEGIN
    v_mag   := dbops.fn_pgtap_crea_magazzino('PGT-BLK-MAG', false);
    v_mag_b := dbops.fn_pgtap_crea_magazzino('PGT-BLK-B', false);
    v_s  := dbops.fn_pgtap_crea_articolo('PGT-BLK-SEMPLICE', true, false, false);
    v_l  := dbops.fn_pgtap_crea_articolo('PGT-BLK-A-LOTTI',  true, true,  false);
    v_la := dbops.fn_pgtap_crea_lotto_di_magazzino(v_l, 'PGT-BLK-LA', script.fn_data_operativa() - 10);
    v_lb := dbops.fn_pgtap_crea_lotto_di_magazzino(v_l, 'PGT-BLK-LB', script.fn_data_operativa() - 5);
    INSERT INTO _fix
    SELECT v_mag, v_mag_b, v_s, v_l, v_la, v_lb, r.cliente_soggetto_ruolo_id, b.cliente_soggetto_ruolo_id, NULL
      FROM _rossi r, _bianchi b;

    v_inv := dbops.fn_pgtap_crea_inventario(v_mag);
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_s, 10, jsonb_build_object('costo_unitario', 5));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_l, 5, jsonb_build_object('lotto_id', v_la, 'costo_unitario', 3));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_l, 5, jsonb_build_object('lotto_id', v_lb, 'costo_unitario', 3));
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_inv, 'CONFIRM');
    PERFORM magazzino.fn_posta_inventario(v_inv);
END $fix$;

-- ROSSI in un secondo ruolo: lo stesso soggetto, un altro soggetto-ruolo.
DO $r$ BEGIN
    UPDATE _fix SET rossi_altro_ruolo =
        dbops.fn_pgtap_crea_soggetto_ruolo((SELECT cliente_soggetto_id FROM _rossi), 'FO');
END $r$;

CREATE FUNCTION pg_temp.bolla(p_cliente text, p_causale varchar, p_qta numeric, p_arrivo bigint DEFAULT NULL)
RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_ddt bigint; v_m record;
BEGIN
    IF p_cliente = 'ROSSI' THEN SELECT * INTO v_m FROM _rossi; ELSE SELECT * INTO v_m FROM _bianchi; END IF;
    v_ddt := dbops.fn_pgtap_crea_ddt(v_m.billing_account_id, v_m.cliente_soggetto_ruolo_id, p_causale,
                                     (SELECT mag FROM _fix), p_arrivo);
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT v_ddt, 1, art_s, 'semplice', p_qta, p_qta, 10,
           (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1) FROM _fix;
    RETURN v_ddt;
END $f$;

-- I blocchi aperti dell'articolo semplice, come si leggono: «quantita'» di chi.
CREATE FUNCTION pg_temp.aperti(p_sr bigint) RETURNS text LANGUAGE sql AS $f$
    SELECT COALESCE(string_agg(trim_scale(-a.qta)::text, ',' ORDER BY a.id), '-')
      FROM magazzino.movimenti_attesi a
     WHERE a.magazzino_id = (SELECT mag FROM _fix) AND a.articolo_id = (SELECT art_s FROM _fix)
       AND a.stato = 'APERTA' AND a.soggetto_ruolo_id IS NOT DISTINCT FROM p_sr
$f$;

-- 1-2) il blocco sta sull'articolo
SELECT throws_like(
    $$ SELECT magazzino.fn_apri_blocco(mag, art_l, 1, rossi, NULL, lotto_a) FROM _fix $$,
    '%Un blocco riserva una quantità dell''articolo%',
    '1) un blocco con il lotto: E_MAG_BLOCCO_SOLO_ARTICOLO');
CREATE TEMP TABLE _bl AS SELECT magazzino.fn_apri_blocco(mag, art_l, 3, bianchi, 'per la fiera') AS id FROM _fix;
SELECT is(
    (SELECT (a.stato, trim_scale(a.qta), a.lotto_id)::text FROM magazzino.movimenti_attesi a WHERE a.id = (SELECT id FROM _bl)),
    '(APERTA,-3,)',
    '2) un articolo per lotti si blocca senza il lotto: si riserva una quantita''');

-- 3-7) il blocco di ROSSI
CREATE TEMP TABLE _b1 AS SELECT magazzino.fn_apri_blocco(mag, art_s, 8, rossi, 'promessi a Rossi') AS id FROM _fix;
CREATE TEMP TABLE _d AS SELECT pg_temp.bolla('BIANCHI', 'VENDITA', 3) AS bianchi,
                               pg_temp.bolla('ROSSI',   'VENDITA', 3) AS rossi1,
                               pg_temp.bolla('ROSSI',   'VENDITA', 6) AS rossi2;
SELECT throws_like(
    $$ SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT bianchi FROM _d), 'EMESSO') $$,
    '%ha 2 pezzi disponibili (8 bloccati per altri): richiesti 3.%',
    '3) il blocco di ROSSI ferma la bolla di BIANCHI: E_MAG_MERCE_BLOCCATA');
SELECT is(
    (SELECT script.fn_check_ddt_merce(d) FROM vendite.ddt d WHERE d.id = (SELECT rossi1 FROM _d)),
    '[]'::jsonb,
    '4) la check della bolla di ROSSI: il suo blocco non e'' un motivo');
CREATE TEMP TABLE _e1 AS SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT rossi1 FROM _d), 'EMESSO');
SELECT is((SELECT trim_scale(sum(qta)) FROM _e1), -3::numeric, '5) ...e si emette: escono 3 pezzi');
SELECT is(
    (SELECT (a.stato, trim_scale(a.qta), trim_scale(a.consumo_qta), a.data_chiusura IS NOT NULL,
             a.consumato_da_movimento_id = (SELECT movimento_id FROM _e1))::text
       FROM magazzino.movimenti_attesi a WHERE a.id = (SELECT id FROM _b1)),
    '(CHIUSA,-8,3,t,t)',
    '6) il blocco e'' chiuso: quanto era, quanto ne e'' stato preso e da quale uscita');
SELECT is(
    (SELECT string_agg((a.stato, trim_scale(a.qta), a.nota, a.sorgente_tipo_id IS NULL)::text, ' ')
       FROM magazzino.movimenti_attesi a
      WHERE a.soggetto_ruolo_id = (SELECT rossi FROM _fix)
        AND a.meta ->> 'residuo_del_blocco' = (SELECT id::text FROM _b1)),
    '(APERTA,-5,"promessi a Rossi",t)',
    '7) il residuo e'' un blocco nuovo con lo stesso beneficiario e la stessa nota');

-- 8-9) due blocchi, dal piu' vecchio: 5 (il residuo), poi 2. La bolla ne porta via 6.
DO $g$ BEGIN
    -- Giacenza 7 e 5 gia' riservati a ROSSI: altri 2.
    PERFORM magazzino.fn_apri_blocco(mag, art_s, 2, rossi, 'altri due') FROM _fix;
END $g$;
CREATE TEMP TABLE _e2 AS SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT rossi2 FROM _d), 'EMESSO');
SELECT is(
    (SELECT string_agg(trim_scale(a.consumo_qta)::text, ',' ORDER BY a.id)
       FROM magazzino.movimenti_attesi a WHERE a.consumato_da_movimento_id = (SELECT movimento_id FROM _e2)),
    '5,1',
    '8) una bolla da 6 consuma due blocchi, dal piu'' vecchio: 5 e poi 1');
SELECT is(pg_temp.aperti((SELECT rossi FROM _fix)), '1', '9) ...e ne resta uno da 1 pezzo');

-- 10-11) l'annullo
DO $a$ BEGIN PERFORM vendite.fn_cambia_stato_ddt((SELECT rossi2 FROM _d), 'ANNULLATO'); END $a$;
SELECT is(
    (SELECT string_agg(trim_scale(n.qta)::text || ':' || n.nota, ' ' ORDER BY n.id)
       FROM magazzino.movimenti_attesi v
       JOIN magazzino.movimenti_attesi n ON n.meta ->> 'riaperto_dal_blocco' = v.id::text AND n.stato = 'APERTA'
      WHERE v.consumato_da_movimento_id = (SELECT movimento_id FROM _e2)),
    '-5:promessi a Rossi -1:altri due',
    '10) annullata la bolla, i blocchi tornano aperti per quanto era stato consumato');
SELECT is(
    (SELECT trim_scale(-sum(a.qta)) FROM magazzino.movimenti_attesi a
      WHERE a.soggetto_ruolo_id = (SELECT rossi FROM _fix) AND a.stato = 'APERTA'),
    7::numeric,
    '11) ...e il riservato a ROSSI e'' quello di prima: 7');

-- 12-13) giacenza 7, tutta riservata a ROSSI. Si liberano i suoi blocchi e se ne aprono altri.
CREATE FUNCTION pg_temp.libera_tutto() RETURNS void LANGUAGE plpgsql AS $f$
DECLARE v bigint;
BEGIN
    FOR v IN SELECT a.id FROM magazzino.movimenti_attesi a
              WHERE a.magazzino_id = (SELECT mag FROM _fix) AND a.articolo_id = (SELECT art_s FROM _fix)
                AND a.stato = 'APERTA' LOOP
        PERFORM magazzino.fn_libera_blocco(v, 'giro di prova');
    END LOOP;
END $f$;
DO $g$ BEGIN
    PERFORM pg_temp.libera_tutto();
    PERFORM magazzino.fn_apri_blocco(mag, art_s, 7, rossi_altro_ruolo, NULL) FROM _fix;
END $g$;
CREATE TEMP TABLE _d3 AS SELECT pg_temp.bolla('ROSSI', 'VENDITA', 2) AS ddt;
SELECT throws_like(
    $$ SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _d3), 'EMESSO') $$,
    '%(7 bloccati per altri)%',
    '12) un blocco per ROSSI in un altro ruolo non e'' della bolla al ROSSI cliente');
DO $g$ BEGIN
    PERFORM pg_temp.libera_tutto();
    PERFORM magazzino.fn_apri_blocco(mag, art_s, 7, NULL, 'in attesa di controllo qualita''') FROM _fix;
END $g$;
SELECT throws_like(
    $$ SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _d3), 'EMESSO') $$,
    '%(7 bloccati per altri)%',
    '13) un blocco con la sola nota non e'' di nessuno: ferma anche ROSSI');

-- 14-15) la bolla di trasferimento sposta, non consegna
DO $g$ BEGIN
    PERFORM pg_temp.libera_tutto();
    PERFORM magazzino.fn_apri_blocco(mag, art_s, 5, rossi, 'promessi a Rossi') FROM _fix;
END $g$;
CREATE TEMP TABLE _d4 AS SELECT pg_temp.bolla('ROSSI', 'TRASFERIMENTO', 3, (SELECT mag_b FROM _fix)) AS troppa,
                                pg_temp.bolla('ROSSI', 'TRASFERIMENTO', 2, (SELECT mag_b FROM _fix)) AS giusta;
SELECT throws_like(
    $$ SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT troppa FROM _d4), 'EMESSO') $$,
    '%(5 bloccati per altri)%',
    '14) un trasferimento non consegna a nessuno: il blocco di ROSSI lo ferma');
DO $g$ BEGIN PERFORM vendite.fn_cambia_stato_ddt((SELECT giusta FROM _d4), 'EMESSO'); END $g$;
SELECT is(pg_temp.aperti((SELECT rossi FROM _fix)), '5',
    '15) ...e quello che sta nel libero parte senza consumarlo');

-- 16-17) due lotti: 5 + 5 in casa, 3 riservati a BIANCHI, la bolla di ROSSI li vuole tutti
CREATE TEMP TABLE _d5 (ddt bigint);
DO $d$
DECLARE v_ddt bigint; v_r bigint;
BEGIN
    v_ddt := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _rossi), (SELECT rossi FROM _fix), 'VENDITA', (SELECT mag FROM _fix));
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT v_ddt, 1, art_l, 'a lotti', 10, 10, 10, (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1)
      FROM _fix RETURNING id INTO v_r;
    INSERT INTO vendite.ddt_righe_prelievi (ddt_riga_id, qta, lotto_id)
    SELECT v_r, 5, lotto_a FROM _fix UNION ALL SELECT v_r, 5, lotto_b FROM _fix;
    INSERT INTO _d5 VALUES (v_ddt);
END $d$;
SELECT is(
    (SELECT script.fn_check_ddt_merce(d) -> 0 ->> 'codice' FROM vendite.ddt d WHERE d.id = (SELECT ddt FROM _d5)),
    'E_MAG_MERCE_BLOCCATA',
    '16) due lotti da 5 con 7 liberi: lo dice la check, prima che il registro si fermi sul secondo');
SELECT is(
    (SELECT (trim_scale((x.m #>> '{dettaglio,richiesta}')::numeric), trim_scale((x.m #>> '{dettaglio,disponibile}')::numeric))::text
       FROM (SELECT script.fn_check_ddt_merce(d) -> 0 AS m FROM vendite.ddt d WHERE d.id = (SELECT ddt FROM _d5)) x),
    '(10,7)',
    '17) ...e il conto e'' il totale dell''articolo, non un lotto alla volta');

-- 18-19) il beneficiario
SELECT is((SELECT vendite.fn_ddt_beneficiario(d) FROM vendite.ddt d WHERE d.id = (SELECT ddt FROM _d5)),
    (SELECT rossi FROM _fix), '18) il beneficiario di una bolla di vendita e'' il destinatario');
SELECT is((SELECT vendite.fn_ddt_beneficiario(d) FROM vendite.ddt d WHERE d.id = (SELECT giusta FROM _d4)),
    NULL::bigint, '19) una bolla di trasferimento non ne ha uno');

-- 20) una bozza che si annulla
CREATE TEMP TABLE _an AS SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _d5), 'ANNULLATO');
SELECT is((SELECT count(*) FROM _an), 0::bigint, '20) annullare una bozza: nessun movimento, nessun errore');

-- 21) un blocco consumato non si libera
SELECT throws_like(
    $$ SELECT magazzino.fn_libera_blocco((SELECT id FROM _b1), 'tardi') $$,
    '%Il blocco % non è più aperto%',
    '21) un blocco consumato da un''uscita: E_MAG_BLOCCO_GIA_CHIUSO');

SELECT * FROM finish();
ROLLBACK;
