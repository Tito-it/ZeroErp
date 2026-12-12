-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il soggetto sono la primitiva magazzino.fn_scrivi_movimento, i lucchetti e il
--   consumo dei blocchi, riservati: l'app ci arriva solo dai verbi, e i casi (giacenza negativa, storno
--   senza originale, gemella per lotto) li costruisce solo chi chiama la primitiva coi parametri che
--   sceglie. Forma 3 del criterio del runner, come i test della primitiva.
--
-- Test: il valore che ogni movimento sposta, la posizione nella disponibilita', lo storno e i suoi
--   rifiuti, la gemella per intera provenienza, i lucchetti presi e il ricalcolo.
--   Brief: brief-db-revisione-magazzino, sezione 13.
--
-- ⚠️ La concorrenza vera vuole due sessioni e un pgTAP ne ha una: qui si guarda QUALI lucchetti
--   restano presi (pg_locks), non chi aspetta chi.
--
-- Elenco test (plan 36):
--    Il valore:
--    1) 3 pezzi per 10: l'uscita di tutti porta via 10, non 9,999999
--    2) ...e la coppia vale zero
--    3) lo storno di quell'uscita rende 10 esatti
--    4) in discesa sotto zero: escono 5 su 2 che valevano 10 -> il valore va a zero
--    5) in salita: 5 pezzi a 4 da -3 -> valgono i 2 rimasti, 8
--    6) lo storno di quell'entrata riporta la coppia a zero
--    7) spostare tutto fra due scaffali non cambia il valore
--    8) due lotti di un trasferimento: ogni arrivo prende il valore della SUA uscita
--    La posizione:
--    9) da uno scaffale vuoto non si esce, anche se l'articolo e' altrove; la frase lo nomina
--   10) lotto e scaffale insieme: il lotto c'e', ma non li'
--    Lo storno:
--   11) causale di storno senza originale -> E_MAG_STORNO_INCOERENTE
--   12) lo storno di un carico passa sotto il blocco di un altro
--   13) ...ma non se la merce e' gia' uscita
--    La gemella:
--   14) un arrivo con un'altra riga di documento -> E_MAG_GEMELLA_NON_TROVATA
--    I lucchetti (pg_locks):
--   15) un'ENTRATA prende la coppia, in esclusiva
--   16) ...e il magazzino, condiviso
--   17) un seriale in entrata prende il suo lucchetto
--   18) il ricalcolo del magazzino intero lo prende in esclusiva
--   19) magazzini e articoli in numero diverso -> rifiuto
--   20) nessuna riga: nessun errore
--    Il consumo:
--   21) non si consuma su uno storno -> E_MAG_USCITA_NON_VALIDA
--   22) senza beneficiario: zero
--    La spia:
--   23) il mondo costruito dalla primitiva non ha divergenze
--   24) un valore senza merce, scritto fuori porta, si vede
--    L'annullo decide sul registro:
--   25) tolta la causale di magazzino alla causale di trasporto, la bolla emessa si annulla e STORNA
--   26) ...e la giacenza torna
--   27) le tre funzioni nuove non le esegue l'app
--    L'attesa con documento:
--   28) aperta per la bolla intera: la check della bolla non la conta fra le altrui
--   29) ...e l'emissione passa, come ha detto la check
--   30) aperta per una riga: chi chiede senza dire la riga la trova ALTRUI, non la perde
--   31) ...e chi dice quella riga la trova propria
--    Lo storno di un carico, entro il valore che c'e':
--   32) uscite in mezzo: lo storno porta via 82,5 e non 100, e i 5 rimasti valgono zero
--   33) ...ma il suo costo unitario resta quello dell'originale
--   34) ...e l'uscita dopo non ha un valore ne' un costo negativo
--   35) CONTROLLO: se il valore c'e', lo storno lo copia intero
--    Il consumo, il movimento che non c'e':
--   36) un identificativo valido senza movimento -> E_MAG_USCITA_NON_VALIDA
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(36);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('REGVAL');
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'emetti_ddt');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'blocca_merce');
END $az$;

CREATE TEMP TABLE _fix (a bigint, b bigint, u bigint, u1 bigint, u2 bigint, src bigint);
DO $fix$
DECLARE v_u bigint;
BEGIN
    v_u := dbops.fn_pgtap_crea_magazzino('PGT-RV-U', true);
    INSERT INTO _fix
    SELECT dbops.fn_pgtap_crea_magazzino('PGT-RV-A', false), dbops.fn_pgtap_crea_magazzino('PGT-RV-B', false),
           v_u, dbops.fn_pgtap_crea_ubicazione(v_u, 'PGT-RV-U1'), dbops.fn_pgtap_crea_ubicazione(v_u, 'PGT-RV-U2'),
           (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'INVENTARIO');
END $fix$;

-- Un movimento scritto dalla primitiva, con un documento suo (un inventario di una riga) o con la
-- riga passata: la gemella di un trasferimento e lo storno vogliono la stessa.
CREATE FUNCTION pg_temp.riga(p_mag bigint, p_art uuid) RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_inv bigint; v_r bigint;
BEGIN
    INSERT INTO magazzino.inventari (magazzino_id) VALUES (p_mag) RETURNING id INTO v_inv;
    INSERT INTO magazzino.inventari_righe (inventario_id, articolo_id, qta_contata) VALUES (v_inv, p_art, 1) RETURNING id INTO v_r;
    RETURN v_r;
END $f$;
CREATE FUNCTION pg_temp.scrivi(p_mag bigint, p_art uuid, p_causale varchar, p_qta numeric, p_costo numeric DEFAULT NULL,
                               p_lotto bigint DEFAULT NULL, p_ubi bigint DEFAULT NULL, p_transfer uuid DEFAULT NULL,
                               p_riga bigint DEFAULT NULL, p_asset bigint DEFAULT NULL)
RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_r bigint := COALESCE(p_riga, pg_temp.riga(p_mag, p_art));
BEGIN
    RETURN magazzino.fn_scrivi_movimento(p_mag, p_art, p_causale, p_qta, (SELECT src FROM _fix), v_r,
               p_costo_unitario => p_costo, p_lotto_id => p_lotto, p_ubicazione_id => p_ubi, p_asset_id => p_asset,
               p_transfer_uid => p_transfer,
               p_sorgente_id => (SELECT ir.inventario_id FROM magazzino.inventari_righe ir WHERE ir.id = v_r));
END $f$;
CREATE FUNCTION pg_temp.storna(p_mov bigint) RETURNS bigint LANGUAGE sql AS $f$
    SELECT s.movimento_id FROM magazzino.movimenti m,
           LATERAL magazzino.fn_storna_movimenti_sorgente(m.sorgente_tipo_id, ARRAY[m.sorgente_riga], p_sorgente_id => m.sorgente_id) s
     WHERE m.id = p_mov
$f$;
CREATE FUNCTION pg_temp.valore(p_mov bigint) RETURNS numeric LANGUAGE sql AS $f$
    SELECT trim_scale(m.valore) FROM magazzino.movimenti m WHERE m.id = p_mov $f$;
CREATE FUNCTION pg_temp.copia(p_mag bigint, p_art uuid) RETURNS numeric LANGUAGE sql AS $f$
    SELECT trim_scale(v.valore) FROM magazzino.valore_giacenza v WHERE v.magazzino_id = p_mag AND v.articolo_id = p_art $f$;
-- La meta' bassa di una chiave a due argomenti, come la mostra pg_locks (oid senza segno).
CREATE FUNCTION pg_temp.k(p text) RETURNS oid LANGUAGE sql AS $f$ SELECT (hashtext(p)::bigint & 4294967295)::oid $f$;

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RV-ZERO', true, false, false) AS zero,
       dbops.fn_pgtap_crea_articolo('PGT-RV-NEG',  true, false, false) AS neg,
       dbops.fn_pgtap_crea_articolo('PGT-RV-UBI',  true, false, false) AS ubi,
       dbops.fn_pgtap_crea_articolo('PGT-RV-LOT',  true, true,  false) AS lot,
       dbops.fn_pgtap_crea_articolo('PGT-RV-STO',  true, false, false) AS sto,
       dbops.fn_pgtap_crea_articolo('PGT-RV-SER',  true, false, true)  AS ser,
       dbops.fn_pgtap_crea_articolo('PGT-RV-DDT',  true, false, false) AS ddt;

-- 1-3) zero esatto: un pezzo a 10 e due a 0, media 3,333333
CREATE TEMP TABLE _z (uscita bigint, storno bigint);
DO $z$
DECLARE v bigint;
BEGIN
    PERFORM pg_temp.scrivi(a, zero, 'INV_INIZIALE', 1, 10), pg_temp.scrivi(a, zero, 'RETT_POS', 2, 0) FROM _fix, _art;
    SELECT pg_temp.scrivi(a, zero, 'SCARICO_VEN', -3) INTO v FROM _fix, _art;
    INSERT INTO _z VALUES (v);
END $z$;
SELECT is(pg_temp.valore((SELECT uscita FROM _z)), -10::numeric, '1) l''uscita di tutta la merce porta via tutto il valore: 10, non 9,999999');
SELECT is((SELECT pg_temp.copia(a, zero) FROM _fix, _art), 0::numeric, '2) ...e la coppia vale zero');
UPDATE _z SET storno = pg_temp.storna(uscita);
SELECT is((SELECT (pg_temp.valore(storno), pg_temp.copia(a, zero))::text FROM _z, _fix, _art), '(10,10)',
    '3) lo storno rende il valore esatto');

-- 4-6) attraverso lo zero, con la causale che lo ammette
UPDATE magazzino.causali SET consente_stock_negativo = true WHERE codice_interno = 'SCARICO_VEN';
CREATE TEMP TABLE _n (giu bigint, su bigint);
DO $n$
DECLARE v1 bigint; v2 bigint;
BEGIN
    PERFORM pg_temp.scrivi(a, neg, 'INV_INIZIALE', 2, 5) FROM _fix, _art;
    SELECT pg_temp.scrivi(a, neg, 'SCARICO_VEN', -5) INTO v1 FROM _fix, _art;
    INSERT INTO _n VALUES (v1);
END $n$;
SELECT is((SELECT (pg_temp.valore(giu), pg_temp.copia(a, neg))::text FROM _n, _fix, _art), '(-10,0)',
    '4) sotto zero: l''uscita porta via il valore che c''era, e la coppia vale zero');
UPDATE _n SET su = (SELECT pg_temp.scrivi(a, neg, 'RETT_POS', 5, 4) FROM _fix, _art);
SELECT is((SELECT (pg_temp.valore(su), pg_temp.copia(a, neg))::text FROM _n, _fix, _art), '(8,8)',
    '5) da -3 entrano 5 a 4: in casa ne restano 2, e valgono 8');
UPDATE magazzino.causali SET consente_stock_negativo = false WHERE codice_interno = 'SCARICO_VEN';
UPDATE magazzino.causali SET consente_stock_negativo = true  WHERE codice_interno = 'STORNO_NEG';
DO $n$ BEGIN PERFORM pg_temp.storna(su) FROM _n; END $n$;
SELECT is((SELECT pg_temp.copia(a, neg) FROM _fix, _art), 0::numeric,
    '6) lo storno di quell''entrata riporta la coppia sotto zero, e a valore zero');
UPDATE magazzino.causali SET consente_stock_negativo = false WHERE codice_interno = 'STORNO_NEG';

-- 7) fra due scaffali dello stesso magazzino: 10 in 3 pezzi, tutti spostati
DO $u$
DECLARE v_r bigint; v_t uuid := '00000000-0000-0000-0000-00000000bb01';
BEGIN
    PERFORM pg_temp.scrivi(u, ubi, 'INV_INIZIALE', 1, 10, p_ubi => u1), pg_temp.scrivi(u, ubi, 'RETT_POS', 2, 0, p_ubi => u1) FROM _fix, _art;
    SELECT pg_temp.riga(u, ubi) INTO v_r FROM _fix, _art;
    PERFORM pg_temp.scrivi(u, ubi, 'TRASF_OUT', -3, p_ubi => u1, p_transfer => v_t, p_riga => v_r) FROM _fix, _art;
    PERFORM pg_temp.scrivi(u, ubi, 'TRASF_IN',   3, p_ubi => u2, p_transfer => v_t, p_riga => v_r) FROM _fix, _art;
END $u$;
SELECT is((SELECT pg_temp.copia(u, ubi) FROM _fix, _art), 10::numeric, '7) spostare tutto fra due scaffali: il valore resta 10');

-- 8) un trasferimento di due lotti, A un pezzo e B due: 10 in tutto
CREATE TEMP TABLE _l (la bigint, lb bigint, in_a bigint, in_b bigint);
DO $l$
DECLARE v_la bigint; v_lb bigint; v_r bigint; v_t uuid := '00000000-0000-0000-0000-00000000bb02'; v1 bigint; v2 bigint;
BEGIN
    SELECT dbops.fn_pgtap_crea_lotto_di_magazzino(lot, 'PGT-RV-LA'), dbops.fn_pgtap_crea_lotto_di_magazzino(lot, 'PGT-RV-LB') INTO v_la, v_lb FROM _art;
    PERFORM pg_temp.scrivi(a, lot, 'INV_INIZIALE', 1, 10, v_la), pg_temp.scrivi(a, lot, 'RETT_POS', 2, 0, v_lb) FROM _fix, _art;
    SELECT pg_temp.riga(a, lot) INTO v_r FROM _fix, _art;
    PERFORM pg_temp.scrivi(a, lot, 'TRASF_OUT', -1, NULL, v_la, p_transfer => v_t, p_riga => v_r) FROM _fix, _art;
    PERFORM pg_temp.scrivi(a, lot, 'TRASF_OUT', -2, NULL, v_lb, p_transfer => v_t, p_riga => v_r) FROM _fix, _art;
    SELECT pg_temp.scrivi(b, lot, 'TRASF_IN', 1, NULL, v_la, p_transfer => v_t, p_riga => v_r) INTO v1 FROM _fix, _art;
    SELECT pg_temp.scrivi(b, lot, 'TRASF_IN', 2, NULL, v_lb, p_transfer => v_t, p_riga => v_r) INTO v2 FROM _fix, _art;
    INSERT INTO _l VALUES (v_la, v_lb, v1, v2);
END $l$;
SELECT is((SELECT (pg_temp.valore(in_a), pg_temp.valore(in_b), pg_temp.copia(b, lot), pg_temp.copia(a, lot))::text FROM _l, _fix, _art),
    '(3.333333,6.666667,10,0)',
    '8) ogni arrivo prende il valore della sua uscita: il trasferimento non perde e non crea valore');

-- 9-10) la posizione
SELECT throws_like(
    $$ SELECT pg_temp.scrivi(u, ubi, 'SCARICO_VEN', -1, p_ubi => u1) FROM _fix, _art $$,
    '%nel magazzino PGT-RV-U (ubicazione PGT-RV-U1): disponibili 0, richiesti 1.%',
    '9) lo scaffale vuoto non fa uscire la merce dell''altro, e la frase dice quale');
DO $p$ BEGIN
    PERFORM pg_temp.scrivi(u, lot, 'INV_INIZIALE', 2, 1, la, u1), pg_temp.scrivi(u, lot, 'RETT_POS', 2, 1, lb, u2) FROM _fix, _art, _l;
END $p$;
SELECT throws_like(
    $$ SELECT pg_temp.scrivi(u, lot, 'SCARICO_VEN', -1, NULL, la, u2) FROM _fix, _art, _l $$,
    '%(ubicazione PGT-RV-U2, lotto PGT-RV-LA): disponibili 0, richiesti 1.%',
    '10) il lotto e lo scaffale hanno merce, ma non quel lotto su quello scaffale');

-- 11-13) lo storno
SELECT throws_like(
    $$ SELECT pg_temp.scrivi(a, sto, 'STORNO_POS', 1) FROM _fix, _art $$,
    '%una causale di storno vuole il movimento che storna%',
    '11) uno storno senza originale: E_MAG_STORNO_INCOERENTE');
CREATE TEMP TABLE _s (carico bigint, carico2 bigint, storno bigint);
DO $s$
DECLARE v1 bigint; v2 bigint;
BEGIN
    SELECT pg_temp.scrivi(a, sto, 'INV_INIZIALE', 5, 2) INTO v1 FROM _fix, _art;
    PERFORM magazzino.fn_apri_blocco(a, sto, 5, NULL, 'promessi') FROM _fix, _art;
    INSERT INTO _s VALUES (v1);
END $s$;
SELECT lives_ok($$ UPDATE _s SET storno = pg_temp.storna(carico) $$,
    '12) lo storno di un carico passa sotto un blocco: il fatto vince sulla promessa');
DO $s$
DECLARE v2 bigint;
BEGIN
    SELECT pg_temp.scrivi(a, sto, 'RETT_POS', 5, 2) INTO v2 FROM _fix, _art;
    PERFORM pg_temp.scrivi(a, sto, 'RETT_NEG', -3) FROM _fix, _art;
    UPDATE _s SET carico2 = v2;
END $s$;
SELECT throws_like($$ SELECT pg_temp.storna(carico2) FROM _s $$,
    '%disponibili 2, richiesti 5.%',
    '13) ...ma merce gia'' uscita non si storna');

-- 14) la gemella con un'altra riga
SELECT throws_like(
    $$ SELECT pg_temp.scrivi(b, ubi, 'TRASF_IN', 3, p_transfer => '00000000-0000-0000-0000-00000000bb01') FROM _fix, _art $$,
    '%non ha una e una sola uscita per questa riga%',
    '14) stesso trasferimento e stesso articolo, altra riga di documento: E_MAG_GEMELLA_NON_TROVATA');

-- 15-17) i lucchetti che un'entrata tiene. Un articolo che nessun altro passo ha toccato.
DO $e$
DECLARE v_asset bigint;
BEGIN
    SELECT dbops.fn_pgtap_crea_asset(ser, 'PGT-RV-SN1') INTO v_asset FROM _art;
    PERFORM pg_temp.scrivi(b, ser, 'INV_INIZIALE', 1, 7, p_asset => v_asset) FROM _fix, _art;
    CREATE TEMP TABLE _asset AS SELECT v_asset AS id;
END $e$;
SELECT is(
    (SELECT string_agg(l.mode, ',') FROM pg_locks l, _fix, _art
      WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted
        AND l.classid = pg_temp.k('magazzino.registro.coppia') AND l.objid = pg_temp.k(b::text || ':' || ser::text)),
    'ExclusiveLock',
    '15) anche un''ENTRATA prende il lucchetto della coppia');
SELECT is(
    (SELECT string_agg(l.mode, ',') FROM pg_locks l, _fix
      WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted
        AND l.classid = pg_temp.k('magazzino.registro.magazzino') AND l.objid = pg_temp.k(b::text)),
    'ShareLock',
    '16) ...e quello del magazzino, condiviso: chi scrive altri articoli non aspetta');
SELECT is(
    (SELECT string_agg(l.mode, ',') FROM pg_locks l, _asset
      WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted
        AND l.classid = pg_temp.k('magazzino.registro.seriale') AND l.objid = pg_temp.k(_asset.id::text)),
    'ExclusiveLock',
    '17) un seriale prende il suo: non entra in due magazzini insieme');

-- 18) il ricalcolo
CREATE TEMP TABLE _ric AS SELECT r.* FROM _fix, LATERAL magazzino.fn_ricalcola_valore_giacenza(b) r;
SELECT ok(
    EXISTS (SELECT 1 FROM pg_locks l, _fix
      WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted AND l.mode = 'ExclusiveLock'
        AND l.classid = pg_temp.k('magazzino.registro.magazzino') AND l.objid = pg_temp.k(b::text)),
    '18) il ricalcolo del magazzino intero lo prende in esclusiva');

-- 19-20) la forma della chiamata
SELECT throws_like(
    $$ SELECT magazzino.fn_prendi_lucchetti_registro(ARRAY[a, b], ARRAY[zero]) FROM _fix, _art $$,
    '%in parallelo: stesso numero di elementi%',
    '19) magazzini e articoli in numero diverso: E_MAG_CHIAMATA_NON_VALIDA');
SELECT lives_ok(
    $$ SELECT magazzino.fn_prendi_lucchetti_registro(NULL, NULL, NULL) $$,
    '20) un documento senza righe non chiede niente');

-- 21-22) il consumo
SELECT throws_like(
    $$ SELECT magazzino.fn_consuma_blocchi(storno, cliente_soggetto_ruolo_id) FROM _z, _m $$,
    '%non può consumare i blocchi: serve un''uscita del registro, non uno storno%',
    '21) i blocchi li consuma un''uscita, non uno storno: E_MAG_USCITA_NON_VALIDA');
SELECT is((SELECT magazzino.fn_consuma_blocchi(uscita, NULL) FROM _z), 0::numeric, '22) nessun beneficiario: niente da consumare');

-- 23-24) la spia
SELECT is(
    (SELECT count(*) FROM dbops.vw_magazzino_valore_giacenza_divergente d, _fix WHERE d.magazzino_id IN (a, b, u)),
    0::bigint,
    '23) il mondo scritto dalla primitiva non ha divergenze');
DO $f$ BEGIN
    UPDATE magazzino.movimenti m SET valore = valore + 1 WHERE m.id = (SELECT storno FROM _s);
    UPDATE magazzino.movimenti m SET valore = valore + 1 WHERE m.id = (SELECT giu FROM _n);
    UPDATE magazzino.valore_giacenza v SET valore = valore + 1 FROM _fix, _art
     WHERE v.magazzino_id = a AND v.articolo_id = neg;
END $f$;
SELECT is(
    (SELECT (d.valore_copia = d.valore_registro, trim_scale(d.valore_copia), trim_scale(d.giacenza))::text
       FROM dbops.vw_magazzino_valore_giacenza_divergente d, _fix, _art WHERE d.magazzino_id = a AND d.articolo_id = neg),
    '(t,1,-3)',
    '24) copia e registro d''accordo su un valore senza merce: la spia lo dice lo stesso');

-- 25-26) l'annullo dopo che la configurazione e' cambiata
CREATE TEMP TABLE _d (ddt bigint);
DO $d$
DECLARE v_ddt bigint;
BEGIN
    PERFORM pg_temp.scrivi(a, ddt, 'INV_INIZIALE', 10, 5) FROM _fix, _art;
    v_ddt := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _m), (SELECT cliente_soggetto_ruolo_id FROM _m), 'VENDITA', (SELECT a FROM _fix));
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT v_ddt, 1, _art.ddt, 'semplice', 4, 4, 10, (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1) FROM _art;
    PERFORM vendite.fn_cambia_stato_ddt(v_ddt, 'EMESSO');
    INSERT INTO _d VALUES (v_ddt);
    CREATE TEMP TABLE _ct AS SELECT codice, causale_magazzino FROM config.causali_trasporto WHERE codice = 'VENDITA';
    UPDATE config.causali_trasporto SET causale_magazzino = NULL WHERE codice = 'VENDITA';
END $d$;
CREATE TEMP TABLE _an AS SELECT * FROM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _d), 'ANNULLATO');
SELECT is((SELECT (count(*), trim_scale(sum(qta)))::text FROM _an), '(1,4)',
    '25) la causale di trasporto non muove piu'' merce, ma l''annullo storna cio'' che il registro ha');
SELECT is(
    (SELECT trim_scale(g.qta) FROM magazzino.vw_giacenza g, _fix, _art WHERE g.magazzino_id = a AND g.articolo_id = _art.ddt),
    10::numeric, '26) ...e la giacenza torna a 10');

-- 27) la postura
SELECT is(
    (SELECT string_agg(p.proname || '=' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')::text || '/' || p.prosecdef::text, ' ' ORDER BY p.proname)
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'magazzino'
        AND p.proname IN ('fn_prendi_lucchetti_registro', 'fn_consuma_blocchi', 'fn_riapri_blocchi_consumati')),
    'fn_consuma_blocchi=false/true fn_prendi_lucchetti_registro=false/true fn_riapri_blocchi_consumati=false/true',
    '27) lucchetti, consumo e riapertura: DEFINER, e l''app non li esegue');

-- 28-31) l'attesa con documento. Giacenza 10, tutta attesa dalla bolla.
UPDATE config.causali_trasporto c SET causale_magazzino = _ct.causale_magazzino FROM _ct WHERE c.codice = _ct.codice;
CREATE TEMP TABLE _w (ddt bigint, riga bigint, src bigint, attesa bigint);
DO $w$
DECLARE v_ddt bigint; v_riga bigint; v_src bigint; v_att bigint;
BEGIN
    SELECT s.id INTO v_src FROM config.sorgenti s WHERE s.codice_interno = 'DDT_VENDITA';
    v_ddt := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _m), (SELECT cliente_soggetto_ruolo_id FROM _m), 'VENDITA', (SELECT a FROM _fix));
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT v_ddt, 1, _art.ddt, 'attesa', 4, 4, 10, (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1) FROM _art
    RETURNING id INTO v_riga;
    INSERT INTO magazzino.movimenti_attesi (articolo_id, magazzino_id, qta, causale_id, stato, sorgente_tipo_id, sorgente_id)
    SELECT _art.ddt, _fix.a, -10, (SELECT c.id FROM magazzino.causali c WHERE c.codice_interno = 'SCARICO_VEN'), 'APERTA', v_src, v_ddt
      FROM _fix, _art
    RETURNING id INTO v_att;
    INSERT INTO _w VALUES (v_ddt, v_riga, v_src, v_att);
END $w$;
SELECT is(
    (SELECT script.fn_check_ddt_merce(d) FROM vendite.ddt d WHERE d.id = (SELECT ddt FROM _w)),
    '[]'::jsonb,
    '28) la merce attesa dalla bolla stessa non ferma la bolla: il pulsante resta acceso');
SELECT lives_ok(
    $$ SELECT vendite.fn_cambia_stato_ddt(ddt, 'EMESSO') FROM _w $$,
    '29) ...e l''emissione passa: la check e la primitiva danno la stessa risposta');
-- Restano 6 pezzi, e l'attesa ora e' della sola riga.
UPDATE magazzino.movimenti_attesi SET sorgente_riga = (SELECT riga FROM _w), qta = -6 WHERE id = (SELECT attesa FROM _w);
SELECT is(
    (SELECT script.fn_check_disponibilita_uscita(_fix.a, _art.ddt, 1, p_sorgente_tipo_id => _w.src, p_sorgente_id => _w.ddt) -> 0 ->> 'codice'
       FROM _fix, _art, _w),
    'E_MAG_MERCE_BLOCCATA',
    '30) attesa di una riga, chiesta senza la riga: e'' altrui e si conta, non sparisce dalla somma');
SELECT is(
    (SELECT script.fn_check_disponibilita_uscita(_fix.a, _art.ddt, 1, p_sorgente_tipo_id => _w.src, p_sorgente_riga => _w.riga, p_sorgente_id => _w.ddt)
       FROM _fix, _art, _w),
    '[]'::jsonb,
    '31) ...chiesta con la riga, e'' propria');

-- 32-35) due carichi (10 a 10, 10 a 1), un'uscita di 5 alla media, lo storno del primo
CREATE TEMP TABLE _v AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RV-CAP', true, false, false) AS cap,
       dbops.fn_pgtap_crea_articolo('PGT-RV-INT', true, false, false) AS intero,
       NULL::bigint AS st_cap, NULL::bigint AS st_int, NULL::bigint AS dopo;
DO $v$
DECLARE v1 bigint; v2 bigint; v_s1 bigint; v_s2 bigint;
BEGIN
    SELECT pg_temp.scrivi(a, cap, 'INV_INIZIALE', 10, 10), pg_temp.scrivi(a, intero, 'INV_INIZIALE', 10, 10) INTO v1, v2 FROM _fix, _v;
    PERFORM pg_temp.scrivi(a, cap, 'RETT_POS', 10, 1), pg_temp.scrivi(a, intero, 'RETT_POS', 10, 1) FROM _fix, _v;
    PERFORM pg_temp.scrivi(a, cap, 'SCARICO_VEN', -5) FROM _fix, _v;
    v_s1 := pg_temp.storna(v1);
    v_s2 := pg_temp.storna(v2);
    UPDATE _v SET st_cap = v_s1, st_int = v_s2;
END $v$;
SELECT is((SELECT (pg_temp.valore(st_cap), pg_temp.copia(a, cap))::text FROM _fix, _v), '(-82.5,0)',
    '32) lo storno si ferma al valore che c''e'': i 5 pezzi rimasti valgono zero, non -17,5');
SELECT is((SELECT trim_scale(m.costo_unitario) FROM magazzino.movimenti m, _v WHERE m.id = st_cap), 10::numeric,
    '33) ...e il costo scritto resta quello dell''originale (M-8)');
UPDATE _v SET dopo = (SELECT pg_temp.scrivi(a, cap, 'SCARICO_VEN', -2) FROM _fix, _v);
SELECT is(
    (SELECT (pg_temp.valore(dopo), trim_scale(COALESCE(m.costo_unitario, 0)))::text FROM _v, magazzino.movimenti m WHERE m.id = dopo),
    '(0,0)', '34) l''uscita dopo esce a zero, mai a un costo negativo');
SELECT is((SELECT (pg_temp.valore(st_int), pg_temp.copia(a, intero))::text FROM _fix, _v), '(-100,10)',
    '35) senza uscite in mezzo lo storno porta via tutto il suo valore');

-- 36) il movimento che non c'e'
SELECT throws_like(
    $$ SELECT magazzino.fn_consuma_blocchi(9223372036854775807, cliente_soggetto_ruolo_id) FROM _m $$,
    'Il movimento 9223372036854775807 non può consumare i blocchi%',
    '36) un identificativo valido senza movimento: E_MAG_USCITA_NON_VALIDA');

SELECT * FROM finish();
ROLLBACK;
