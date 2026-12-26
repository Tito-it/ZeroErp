-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: l'inventario vale alla CHIUSURA del suo giorno. Il piano conta il registro
--   fino a li', la registrazione scrive a quell'istante, e da li' gli articoli contati
--   non accettano piu' movimenti fino a quel giorno (script.fn_check_registro_chiuso).
--   Brief: brief-db-revisione-magazzino §14 (Q13, Q17, Q18).
--
-- ⚠️ La primitiva, che l'applicazione non esegue, ha la sua prova da proprietario in
--   test-fn-scrivi-movimento-controlli-v1 (24 e 25): qui il rifiuto arriva dai verbi.
--
-- ⚠️ Fixture COSTRUITA: due magazzini, cinque articoli, e i movimenti messi a giorni
--   scelti attorno a D = oggi - 3 con le rettifiche (la loro data e' il giorno del
--   movimento). In A: X, Y, W, V caricati prima di D; Z mosso solo dopo D.
--
-- Elenco test (plan 31):
--    1) il piano a D: X conta il movimento di D e non quello di D+1; Y invariata; Z primo carico
--    2) l'inventario di un giorno finito si puo' registrare
--    3) i movimenti portano l'ultimo istante di D; Y non ne scrive
--    4) le giacenze di oggi: la correzione piu' cio' che e' successo dopo
--    5) X e' chiuso a D e prima, aperto dal giorno dopo
--    6) Y, contata senza differenze, e' chiusa lo stesso
--    7) W, non contato, e' aperto
--    8) X nell'altro magazzino e' aperto
--    9) una rettifica di X con data D: il verbo rifiuta
--   10) ...e il pulsante e' spento col suo motivo
--   11) una rettifica di W con data D passa
--   12) una rettifica di X con data D+1 passa
--   13) un secondo inventario di X a D: chiuso
--   14) un inventario di X a D+1 parte dalla giacenza di D+1
--   15) ...e si registra: ora X e' chiuso fino a D+1
--   16) l'inventario di oggi: GIORNO_NON_FINITO
--   17) ...e il verbo rifiuta
--   18) l'inventario di domani: lo stesso
--   19) una differenza negativa oltre la merce rimasta: MERCE_GIA_USCITA
--   20) ...il verbo rifiuta
--   21) ...e non resta niente: testata CONFIRM, nessun movimento
--   22) la stessa merce con una differenza che c'e' ancora si registra
--   23) trasferimento da un magazzino chiuso: fermo alla partenza
--   24) trasferimento verso un magazzino chiuso: fermo all'arrivo
--   25) una bolla con la data di un giorno chiuso: la check lo dice
--   26) ...e il verbo non la emette
--   27) la bolla di oggi si emette
--   28) ...e si annulla: lo storno porta la data di adesso
--   29) un reso con la data di un giorno chiuso: la check lo dice
--   30) ...e il verbo non lo conferma
--   31) un parametro assente non e' «aperto»: E_MAG_CHIAMATA_NON_VALIDA
--   32) il motivo del trasferimento verso A (24) e' quello della primitiva vestito
--       dal documento: codice e valori suoi, reason REGISTRO_CHIUSO del documento,
--       nel dettaglio la famiglia, la riga, riga_reason e riga_reason_key
--   33) lo stesso per la bolla (25), col ddt_id
--   34) lo stesso per il reso (29), col reso_id
--   35) script.fn_primo_registro_chiuso guarda gli articoli nell'ordine dell'array
--       e, per ognuno, i magazzini nel loro: W aperto ovunque, poi Y chiuso in A
--       (B prima, aperto); con X prima di Y vince X
--   36) ...e torna NULL se il giorno e' aperto per tutti o se un array e' vuoto
--   37) una rettifica a D con tre righe, W aperto, poi Y e X chiusi: il motivo
--       nomina Y, e la riga e' quella di Y (la seconda), non la prima del documento
--
-- ⭐ 32-34 confrontano i valori del motivo con quelli che la primitiva da'
--   per lo stesso magazzino, articolo e giorno: si prova che la frase e' la sua.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(37);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('INVDATA');
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'emetti_ddt');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'conferma_reso');
END $az$;

-- Un documento interno in CONFIRM, con una riga sola.
CREATE FUNCTION pg_temp.rettifica(p_mag bigint, p_art uuid, p_qta numeric, p_data date) RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
    v_id := dbops.fn_pgtap_crea_rettifica(p_mag, jsonb_build_object('data', p_data));
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, p_art, p_qta,
                CASE WHEN p_qta > 0 THEN '{"costo_unitario": 5}'::jsonb ELSE '{}'::jsonb END);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', v_id, 'CONFIRM');
    RETURN v_id;
END $f$;
CREATE FUNCTION pg_temp.inventario(p_mag bigint, p_art uuid, p_qta numeric, p_data date) RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
    v_id := dbops.fn_pgtap_crea_inventario(p_mag, jsonb_build_object('data', p_data));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_id, p_art, p_qta);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_id, 'CONFIRM');
    RETURN v_id;
END $f$;
CREATE FUNCTION pg_temp.bolla(p_mag bigint, p_art uuid, p_qta numeric, p_data date) RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
    v_id := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _m), (SELECT cliente_soggetto_ruolo_id FROM _m),
                                    'VENDITA', p_mag, p_data => p_data);
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    VALUES (v_id, 1, p_art, 'merce', p_qta, p_qta, 10, (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1));
    RETURN v_id;
END $f$;
-- Il motivo di un documento interno: codice e reason, o '-' se si puo' registrare.
CREATE FUNCTION pg_temp.motivo(p_famiglia text, p_id bigint) RETURNS text LANGUAGE sql AS $f$
    SELECT COALESCE((c.m -> 0 ->> 'codice') || ':' || (c.m -> 0 ->> 'reason'), '-')
      FROM (SELECT script.fn_check_documento_interno_registrabile(p_famiglia, p_id) AS m) c;
$f$;

CREATE TEMP TABLE _f (d date, a bigint, b bigint, x uuid, y uuid, z uuid, w uuid, v uuid, ddt1 bigint, inv bigint);
DO $fix$
DECLARE
    v_d date := script.fn_data_operativa() - 3;
    v_a bigint; v_b bigint; v_x uuid; v_y uuid; v_z uuid; v_w uuid; v_v uuid; v_ddt bigint; v_inv bigint;
BEGIN
    v_a := dbops.fn_pgtap_crea_magazzino('PGT-IAD-A', false);
    v_b := dbops.fn_pgtap_crea_magazzino('PGT-IAD-B', false);
    v_x := dbops.fn_pgtap_crea_articolo('PGT-IAD-X', true, false, false);
    v_y := dbops.fn_pgtap_crea_articolo('PGT-IAD-Y', true, false, false);
    v_z := dbops.fn_pgtap_crea_articolo('PGT-IAD-Z', true, false, false);
    v_w := dbops.fn_pgtap_crea_articolo('PGT-IAD-W', true, false, false);
    v_v := dbops.fn_pgtap_crea_articolo('PGT-IAD-V', true, false, false);

    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_x, 10, v_d - 10));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_y, 10, v_d - 10));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_w, 10, v_d - 10));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_v, 10, v_d - 10));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_b, v_x,  5, v_d - 10));

    -- La bolla da cui nasce il reso: un pezzo di X, il giorno prima di D.
    v_ddt := pg_temp.bolla(v_a, v_x, 1, v_d - 1);
    PERFORM vendite.fn_cambia_stato_ddt(v_ddt, 'EMESSO');
    PERFORM vendite.fn_cambia_stato_ddt(v_ddt, 'SPEDITO');
    PERFORM vendite.fn_cambia_stato_ddt(v_ddt, 'CONSEGNATO');

    -- X a D: 10 - 1 + 1 = 10. Il -2 del giorno dopo non riguarda il conteggio.
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_x,  1, v_d));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_x, -2, v_d + 1));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_z,  5, v_d + 1));
    PERFORM magazzino.fn_posta_rettifica(pg_temp.rettifica(v_a, v_v, -7, v_d + 1));

    v_inv := dbops.fn_pgtap_crea_inventario(v_a, jsonb_build_object('data', v_d));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_x, 8);
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_y, 10);
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_z, 3, '{"costo_unitario": 5}'::jsonb);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_inv, 'CONFIRM');
    INSERT INTO _f VALUES (v_d, v_a, v_b, v_x, v_y, v_z, v_w, v_v, v_ddt, v_inv);
END $fix$;

-- ============================================================
-- 1-4 Il taglio alla data
-- ============================================================
SELECT is(
    (SELECT string_agg(right(a.codice, 1) || ':' || p.esito || ':' || trim_scale(p.qta_sistema)::text || ':' || trim_scale(p.delta)::text,
                       ' ' ORDER BY a.codice)
       FROM magazzino.fn_inventario_piano((SELECT inv FROM _f)) p JOIN catalogo.articoli a ON a.id = p.articolo_id),
    'X:RETT_NEG:10:-2 Y:INVARIATA:10:0 Z:INV_INIZIALE:0:3',
    '1) il piano a D: dentro il movimento di D, fuori quello di D+1; chi si e'' mosso solo dopo e'' al primo carico');

SELECT is(pg_temp.motivo('INVENTARIO', (SELECT inv FROM _f)), '-',
    '2) l''inventario di un giorno finito si puo'' registrare');

CREATE TEMP TABLE _post AS SELECT * FROM magazzino.fn_posta_inventario((SELECT inv FROM _f));
SELECT is(
    (SELECT string_agg(right(a.codice, 1) || ':' || trim_scale(m.qta)::text || ':' ||
                       (m.data_mov = script.fn_inizio_giorno_operativo(f.d + 1) - interval '1 microsecond')::text, ' ' ORDER BY a.codice)
       FROM _post p JOIN magazzino.movimenti m ON m.id = p.movimento_id
       JOIN catalogo.articoli a ON a.id = m.articolo_id CROSS JOIN _f f),
    'X:-2:true Z:3:true',
    '3) i movimenti portano l''ultimo istante di D; Y, invariata, non ne scrive');

SELECT is(
    (SELECT string_agg(right(a.codice, 1) || ':' || trim_scale(g.qta)::text, ' ' ORDER BY a.codice)
       FROM magazzino.vw_giacenza g JOIN catalogo.articoli a ON a.id = g.articolo_id CROSS JOIN _f f
      WHERE g.magazzino_id = f.a AND g.articolo_id IN (f.x, f.y, f.z)),
    'X:6 Y:10 Z:8',
    '4) le giacenze di oggi: il contato a D piu'' cio'' che e'' successo dopo');

-- ============================================================
-- 5-8 Che cosa si chiude
-- ============================================================
SELECT is(
    (SELECT string_agg(COALESCE(script.fn_check_registro_chiuso(f.a, f.x, f.d + g.n) -> 0 ->> 'reason', 'aperto'), ' ' ORDER BY g.n)
       FROM _f f CROSS JOIN (VALUES (-30), (0), (1)) AS g(n)),
    'REGISTRO_CHIUSO REGISTRO_CHIUSO aperto',
    '5) X: chiuso a D e prima, aperto dal giorno dopo');
SELECT is(
    (SELECT (script.fn_check_registro_chiuso(a, y, d) -> 0 -> 'dettaglio' ->> 'inventario_id')::bigint FROM _f),
    (SELECT inv FROM _f),
    '6) Y, contata senza differenze, e'' chiusa lo stesso, e il motivo nomina l''inventario');
SELECT is((SELECT script.fn_check_registro_chiuso(a, w, d) FROM _f), '[]'::jsonb,
    '7) W, che nessuno ha contato, e'' aperto');
SELECT is((SELECT script.fn_check_registro_chiuso(b, x, d) FROM _f), '[]'::jsonb,
    '8) X nell''altro magazzino e'' aperto');

-- ============================================================
-- 9-15 I documenti interni dopo il conteggio
-- ============================================================
CREATE TEMP TABLE _r AS SELECT pg_temp.rettifica(a, x, 1, d) AS chiusa, pg_temp.rettifica(a, w, 1, d) AS non_contato,
                               pg_temp.rettifica(a, x, 1, d + 1) AS dopo FROM _f;
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_posta_rettifica(%s)', (SELECT chiusa FROM _r))),
    'E_MAG_REGISTRO_CHIUSO',
    '9) una rettifica di X con data D: il verbo rifiuta');
SELECT is(
    (SELECT (c ->> 'can_registra') || ':' || (c ->> 'can_registra_reason_key')
       FROM script.fn_available_actions_rettifica((SELECT chiusa FROM _r)) AS c),
    'false:magazzino.documenti_interni.registra_reason.registro_chiuso',
    '10) ...e «Registra» e'' spento col suo motivo');
SELECT lives_ok(format('SELECT magazzino.fn_posta_rettifica(%s)', (SELECT non_contato FROM _r)),
    '11) una rettifica di W con data D passa: nessuno lo ha contato');
SELECT lives_ok(format('SELECT magazzino.fn_posta_rettifica(%s)', (SELECT dopo FROM _r)),
    '12) una rettifica di X con data D+1 passa');

CREATE TEMP TABLE _i2 AS SELECT pg_temp.inventario(a, x, 7, d) AS stesso, pg_temp.inventario(a, x, 7, d + 1) AS dopo FROM _f;
SELECT is(pg_temp.motivo('INVENTARIO', (SELECT stesso FROM _i2)), 'E_MAG_REGISTRO_CHIUSO:REGISTRO_CHIUSO',
    '13) un secondo inventario di X a D: il giorno e'' gia'' chiuso');
SELECT is(
    (SELECT p.esito || ':' || trim_scale(p.qta_sistema)::text FROM magazzino.fn_inventario_piano((SELECT dopo FROM _i2)) p),
    'INVARIATA:7',
    '14) l''inventario di X a D+1 parte dalla giacenza di D+1 (8 contati, -2, +1), correzione di D compresa');
DO $p$ BEGIN PERFORM magazzino.fn_posta_inventario((SELECT dopo FROM _i2)); END $p$;
SELECT is(
    (SELECT script.fn_check_registro_chiuso(a, x, d + 1) -> 0 -> 'dettaglio' ->> 'contato_al' FROM _f),
    (SELECT (d + 1)::text FROM _f),
    '15) ...e si registra: X ora e'' chiuso fino a D+1, il conteggio piu'' recente');

-- ============================================================
-- 16-18 Il giorno dev'essere finito
-- ============================================================
CREATE TEMP TABLE _i3 AS SELECT pg_temp.inventario(a, w, 1, script.fn_data_operativa()) AS oggi,
                                pg_temp.inventario(a, w, 1, script.fn_data_operativa() + 1) AS domani FROM _f;
SELECT is(pg_temp.motivo('INVENTARIO', (SELECT oggi FROM _i3)), 'E_MAG_INVENTARIO_GIORNO_APERTO:GIORNO_NON_FINITO',
    '16) l''inventario di oggi non si registra: il giorno non e'' finito');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_posta_inventario(%s)', (SELECT oggi FROM _i3))),
    'E_MAG_INVENTARIO_GIORNO_APERTO',
    '17) ...e il verbo rifiuta');
SELECT is(pg_temp.motivo('INVENTARIO', (SELECT domani FROM _i3)), 'E_MAG_INVENTARIO_GIORNO_APERTO:GIORNO_NON_FINITO',
    '18) l''inventario di domani: lo stesso motivo');

-- ============================================================
-- 19-22 La correzione di allora contro la merce di adesso.
--   V: 10 a D, poi ne escono 7, in casa ce ne sono 3.
-- ============================================================
CREATE TEMP TABLE _i4 AS SELECT pg_temp.inventario(a, v, 4, d) AS troppo, pg_temp.inventario(a, v, 8, d) AS giusto FROM _f;
SELECT is(pg_temp.motivo('INVENTARIO', (SELECT troppo FROM _i4)), 'E_MAG_GIACENZA_INSUFFICIENTE:MERCE_GIA_USCITA',
    '19) contati 4 su 10 ma ne sono gia'' usciti 7: la correzione di -6 non trova la merce');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_posta_inventario(%s)', (SELECT troppo FROM _i4))),
    'E_MAG_GIACENZA_INSUFFICIENTE',
    '20) ...il verbo rifiuta');
SELECT is(
    (SELECT (i.stato_mag_inventario, (SELECT count(*) FROM magazzino.movimenti m
                                       WHERE m.sorgente_tipo_id = (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'INVENTARIO')
                                         AND m.sorgente_id = i.id))::text
       FROM magazzino.inventari i WHERE i.id = (SELECT troppo FROM _i4)),
    '(CONFIRM,0)',
    '21) ...e non resta niente: testata CONFIRM, nessun movimento');
DO $p$ BEGIN PERFORM magazzino.fn_posta_inventario((SELECT giusto FROM _i4)); END $p$;
SELECT is(
    (SELECT trim_scale(g.qta)::text FROM magazzino.vw_giacenza g CROSS JOIN _f f WHERE g.magazzino_id = f.a AND g.articolo_id = f.v),
    '1',
    '22) contati 8: la correzione di -2 c''e'' ancora, e restano 1');

-- ============================================================
-- 23-24 Il trasferimento scrive in due magazzini. X e' chiuso in A, aperto in B.
-- ============================================================
CREATE TEMP TABLE _t (da_a bigint, verso_a bigint);
DO $t$
DECLARE v_1 bigint; v_2 bigint; f record;
BEGIN
    SELECT * INTO f FROM _f;
    v_1 := dbops.fn_pgtap_crea_trasferimento(f.a, f.b, jsonb_build_object('data', f.d));
    PERFORM dbops.fn_pgtap_crea_riga_trasferimento(v_1, f.x, 1);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('TRASFERIMENTO', v_1, 'CONFIRM');
    v_2 := dbops.fn_pgtap_crea_trasferimento(f.b, f.a, jsonb_build_object('data', f.d));
    PERFORM dbops.fn_pgtap_crea_riga_trasferimento(v_2, f.x, 1);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('TRASFERIMENTO', v_2, 'CONFIRM');
    INSERT INTO _t VALUES (v_1, v_2);
END $t$;
SELECT is(
    (SELECT (m -> 0 ->> 'codice') || ':' || (m -> 0 -> 'dettaglio' ->> 'magazzino_id')
       FROM (SELECT script.fn_check_documento_interno_registrabile('TRASFERIMENTO', (SELECT da_a FROM _t)) AS m) c),
    (SELECT 'E_MAG_REGISTRO_CHIUSO:' || a FROM _f),
    '23) trasferimento da A con data D: fermo alla partenza');
SELECT is(
    (SELECT (m -> 0 ->> 'codice') || ':' || (m -> 0 -> 'dettaglio' ->> 'magazzino_id')
       FROM (SELECT script.fn_check_documento_interno_registrabile('TRASFERIMENTO', (SELECT verso_a FROM _t)) AS m) c),
    (SELECT 'E_MAG_REGISTRO_CHIUSO:' || a FROM _f),
    '24) trasferimento verso A con data D: la partenza e'' aperta, fermo all''arrivo');

-- ============================================================
-- 25-28 La bolla
-- ============================================================
CREATE TEMP TABLE _b AS SELECT pg_temp.bolla(a, x, 2, d) AS chiusa, pg_temp.bolla(a, x, 2, script.fn_data_operativa()) AS oggi FROM _f;
SELECT is(
    (SELECT (m -> 0 ->> 'codice') || ':' || (m -> 0 ->> 'reason_key')
       FROM (SELECT script.fn_check_ddt_merce(d) AS m FROM vendite.ddt d WHERE d.id = (SELECT chiusa FROM _b)) c),
    'E_MAG_REGISTRO_CHIUSO:vendite.ddt.azione_reason.registro_chiuso',
    '25) una bolla con la data di un giorno chiuso: la check lo dice');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT vendite.fn_cambia_stato_ddt(%s, %L)', (SELECT chiusa FROM _b), 'EMESSO')),
    'E_MAG_REGISTRO_CHIUSO',
    '26) ...e il verbo non la emette');
SELECT lives_ok(format('SELECT vendite.fn_cambia_stato_ddt(%s, %L)', (SELECT oggi FROM _b), 'EMESSO'),
    '27) la bolla di oggi si emette');
SELECT lives_ok(format('SELECT vendite.fn_cambia_stato_ddt(%s, %L)', (SELECT oggi FROM _b), 'ANNULLATO'),
    '28) ...e si annulla: lo storno porta la data di adesso, non quella di un giorno chiuso');

-- ============================================================
-- 29-30 Il reso della bolla consegnata prima di D
-- ============================================================
CREATE TEMP TABLE _rs AS
SELECT b.reso_id AS reso
  FROM dbops.fn_pgtap_crea_reso('INVDATA', (SELECT ddt1 FROM _f), 1, p_stato_codice_interno => 'DRAFT',
                                p_data => (SELECT d FROM _f)) b;
SELECT is(
    (SELECT (m -> 0 ->> 'codice') || ':' || (m -> 0 ->> 'reason_key')
       FROM (SELECT script.fn_check_reso_merce(r) AS m FROM vendite.resi r WHERE r.id = (SELECT reso FROM _rs)) c),
    'E_MAG_REGISTRO_CHIUSO:vendite.reso.azione_reason.registro_chiuso',
    '29) un reso con la data di un giorno chiuso: la check lo dice');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT vendite.fn_conferma_reso(%s)', (SELECT reso FROM _rs))),
    'E_MAG_REGISTRO_CHIUSO',
    '30) ...e il verbo non lo conferma');

-- ============================================================
-- 31 Il guard di parametro
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore('SELECT script.fn_check_registro_chiuso(a, x, NULL) FROM _f'),
    'E_MAG_CHIAMATA_NON_VALIDA',
    '31) un giorno assente non e'' «aperto»: la chiamata e'' rotta');

-- ============================================================
-- 32-34 Il motivo delegato: la primitiva, vestita dal documento
-- ============================================================
-- Il motivo, ridotto a cio' che si confronta: il dettaglio del documento e i
--   valori, accanto a quelli che la primitiva da' per lo stesso caso.
CREATE FUNCTION pg_temp.vestito(p_motivo jsonb, p_chiavi text[]) RETURNS jsonb LANGUAGE sql AS $$
    SELECT jsonb_build_object(
        'codice',     p_motivo ->> 'codice',
        'reason',     p_motivo ->> 'reason',
        'riga',       jsonb_build_array(p_motivo #> '{dettaglio,riga_reason}', p_motivo #> '{dettaglio,riga_reason_key}'),
        'documento',  (SELECT jsonb_object_agg(k, p_motivo #> ARRAY['dettaglio', k]) FROM unnest(p_chiavi) k),
        'valori_suoi', p_motivo -> 'valori' = script.fn_check_registro_chiuso(
                           (p_motivo #>> '{dettaglio,magazzino_id}')::bigint,
                           (p_motivo #>> '{dettaglio,articolo_id}')::uuid,
                           (p_motivo #>> '{dettaglio,giorno}')::date) -> 0 -> 'valori')
$$;
SELECT is(
    pg_temp.vestito(script.fn_check_documento_interno_registrabile('TRASFERIMENTO', (SELECT verso_a FROM _t)) -> 0,
                    ARRAY['famiglia', 'documento_id', 'riga_id']),
    jsonb_build_object(
        'codice', 'E_MAG_REGISTRO_CHIUSO', 'reason', 'REGISTRO_CHIUSO',
        'riga', jsonb_build_array('REGISTRO_CHIUSO', 'magazzino.registro.blocco.registro_chiuso'),
        'documento', jsonb_build_object(
            'famiglia', 'TRASFERIMENTO', 'documento_id', (SELECT verso_a FROM _t),
            'riga_id', (SELECT r.id FROM magazzino.trasferimenti_righe r WHERE r.trasferimento_id = (SELECT verso_a FROM _t))),
        'valori_suoi', true),
    '32) il trasferimento verso A: il motivo della primitiva vestito dal documento, con la sua riga');
SELECT is(
    pg_temp.vestito((SELECT script.fn_check_ddt_merce(d) -> 0 FROM vendite.ddt d WHERE d.id = (SELECT chiusa FROM _b)),
                    ARRAY['ddt_id']),
    jsonb_build_object(
        'codice', 'E_MAG_REGISTRO_CHIUSO', 'reason', 'REGISTRO_CHIUSO',
        'riga', jsonb_build_array('REGISTRO_CHIUSO', 'magazzino.registro.blocco.registro_chiuso'),
        'documento', jsonb_build_object('ddt_id', (SELECT chiusa FROM _b)),
        'valori_suoi', true),
    '33) la bolla: lo stesso vestito, col ddt_id');
SELECT is(
    pg_temp.vestito((SELECT script.fn_check_reso_merce(r) -> 0 FROM vendite.resi r WHERE r.id = (SELECT reso FROM _rs)),
                    ARRAY['reso_id']),
    jsonb_build_object(
        'codice', 'E_MAG_REGISTRO_CHIUSO', 'reason', 'REGISTRO_CHIUSO',
        'riga', jsonb_build_array('REGISTRO_CHIUSO', 'magazzino.registro.blocco.registro_chiuso'),
        'documento', jsonb_build_object('reso_id', (SELECT reso FROM _rs)),
        'valori_suoi', true),
    '34) il reso: lo stesso vestito, col reso_id');

-- ============================================================
-- 35-36 Il primo articolo col giorno chiuso
-- ============================================================
SELECT is(
    (SELECT (SELECT m #>> '{dettaglio,articolo_id}' FROM script.fn_primo_registro_chiuso(ARRAY[f.b, f.a], ARRAY[f.w, f.y, f.x], f.d) m)
            || ' ' || (SELECT m #>> '{dettaglio,magazzino_id}' FROM script.fn_primo_registro_chiuso(ARRAY[f.b, f.a], ARRAY[f.w, f.y, f.x], f.d) m)
            || ' ' || (SELECT m #>> '{dettaglio,articolo_id}' FROM script.fn_primo_registro_chiuso(ARRAY[f.b, f.a], ARRAY[f.x, f.y], f.d) m)
       FROM _f f),
    (SELECT f.y || ' ' || f.a || ' ' || f.x FROM _f f),
    '35) gli articoli nell''ordine dell''array, per ognuno i magazzini nel loro: Y in A, e con X prima vince X');
SELECT is(
    (SELECT jsonb_build_array(script.fn_primo_registro_chiuso(ARRAY[f.a, f.b], ARRAY[f.w], f.d),
                              script.fn_primo_registro_chiuso(ARRAY[f.a], '{}'::uuid[], f.d),
                              script.fn_primo_registro_chiuso('{}'::bigint[], ARRAY[f.x], f.d))
       FROM _f f),
    '[null, null, null]'::jsonb,
    '36) W aperto ovunque, o un array vuoto: nessun motivo');

-- ============================================================
-- 37 Piu' righe: la riga del motivo e' la prima riga dell'articolo chiuso
-- ============================================================
CREATE TEMP TABLE _r3 (id bigint, riga_w bigint, riga_y bigint, riga_x bigint);
DO $r3$
DECLARE v_id bigint; f record;
BEGIN
    SELECT * INTO f FROM _f;
    v_id := dbops.fn_pgtap_crea_rettifica(f.a, jsonb_build_object('data', f.d));
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, f.w, 1, '{"costo_unitario": 5}'::jsonb);
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, f.y, 1, '{"costo_unitario": 5}'::jsonb);
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, f.x, 1, '{"costo_unitario": 5}'::jsonb);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', v_id, 'CONFIRM');
    INSERT INTO _r3
    SELECT v_id,
           (SELECT r.id FROM magazzino.rettifiche_righe r WHERE r.rettifica_id = v_id AND r.articolo_id = f.w),
           (SELECT r.id FROM magazzino.rettifiche_righe r WHERE r.rettifica_id = v_id AND r.articolo_id = f.y),
           (SELECT r.id FROM magazzino.rettifiche_righe r WHERE r.rettifica_id = v_id AND r.articolo_id = f.x);
END $r3$;
SELECT is(
    (SELECT jsonb_build_array(m #>> '{dettaglio,articolo_id}', (m #>> '{dettaglio,riga_id}')::bigint,
                              (SELECT t.riga_w < t.riga_y AND t.riga_y < t.riga_x FROM _r3 t))
       FROM (SELECT script.fn_check_documento_interno_registrabile('RETTIFICA', (SELECT id FROM _r3)) -> 0 AS m) c),
    (SELECT jsonb_build_array(f.y::text, t.riga_y, true) FROM _f f CROSS JOIN _r3 t),
    '37) tre righe, W aperto e poi Y e X chiusi: il motivo nomina Y con la sua riga, la seconda');

SELECT * FROM finish();
ROLLBACK;
