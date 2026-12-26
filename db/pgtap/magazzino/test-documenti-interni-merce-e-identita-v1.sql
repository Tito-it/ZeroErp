-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i documenti interni di magazzino — la merce che manca si dice prima del
--   clic, gli scaffali sono del magazzino del documento, le identita' sono ferme.
--   * script.fn_check_documento_interno_registrabile giudica la merce di
--     rettifica e trasferimento movimento per movimento, nell'ordine della
--     registrazione, e coi codici della primitiva;
--   * lo spostamento fra scaffali dello stesso magazzino non guarda i blocchi
--     (magazzino.fn_scrivi_movimento, p_magazzino_arrivo_id);
--   * magazzino.trgfn_documento_interno_righe_guard_ubicazione: lo scaffale di
--     una riga e' del magazzino della testata, alla scrittura;
--   * i lucchetti di colonna su partenza, arrivo e provenienza, e le FK della
--     provenienza a RESTRICT, letti dal catalogo; la porta delle righe in
--     CONFIRM montata al solo inventario;
--   * nessun trasferimento fra due aziende.
--   Gira come l'APPLICAZIONE. I casi che solo uno scrittore privilegiato fa
--   scattare (la primitiva chiamata a mano, l'UPDATE delle colonne d'identita',
--   la riga scritta da proprietario in CONFIRM) sono in
--   test-documenti-interni-identita-owner-v1.
--   Brief: brief-db-revisione-magazzino §16.
--
-- Il mondo: l'azienda 1 con i magazzini A (scaffali U1, U2) e B (scaffale UB);
--   l'azienda 2 con il magazzino X (scaffale XU). Un articolo semplice caricato in
--   A/U1: 10 a 5. Un articolo a seriale, col seriale S1 caricato in A/U1.
--
-- Elenco test (plan 25):
--    1) rettifica di -20 su 10: il primo motivo e' E_MAG_GIACENZA_INSUFFICIENTE,
--       reason MERCE_NON_DISPONIBILE, e nel dettaglio la reason e la chiave della
--       primitiva (riga_reason, riga_reason_key)
--    2) ...«Registra» e' spento con lo stesso motivo e i valori della primitiva
--    3) ...e il verbo rifiuta con lo stesso codice
--    4) trasferimento di 50 da A a B: E_MAG_GIACENZA_INSUFFICIENTE
--    5) ...e la capability del trasferimento (l'involucro) spegne «Registra»
--    6) rettifica -15 poi +5 sullo stesso scaffale: rifiutata, coi numeri del
--       primo movimento (10 presenti, 15 richiesti)
--    7) rettifica +5 poi -15: si registra (la check ha [] e il verbo passa)
--    8) ...e U1 resta a 0
--    9) seriale S1, gia' in A, ricaricato da una rettifica: E_MAG_ASSET_POSIZIONE_INCOERENTE,
--       reason SERIALE_FUORI_POSTO e la sua chiave; il motivo e' della check, non
--       di una primitiva, e il dettaglio non porta riga_reason
--   10) seriale S1, -1 poi +1 nella stessa rettifica: nessun motivo
--   11) tutta la merce bloccata: da U1 a U2 nello stesso magazzino, nessun motivo
--   12) ...e si registra: U1 e U2 come atteso, il blocco resta
--   13) col blocco, un trasferimento da A a B: E_MAG_MERCE_BLOCCATA
--   14) ...e il verbo rifiuta con lo stesso codice
--   15) riga di rettifica in bozza con lo scaffale di B -> E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO,
--       col codice dello scaffale
--   16) ...con lo scaffale di un'altra azienda: la frase porta l'id, non il codice
--   17) riga d'inventario con lo scaffale di B -> E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO
--   18) trasferimento A -> B: la partenza su UB -> rifiutata
--   19) ...l'arrivo su U1 -> rifiutato
--   20) ...partenza U1 e arrivo UB -> accettata
--   21) una riga che il verbo sposta su uno scaffale di un altro magazzino -> rifiutata
--   22) i lucchetti di partenza, arrivo e provenienza ci sono, per colonna
--   23) le FK della provenienza di rettifiche e trasferimenti sono ON UPDATE RESTRICT
--   24) la porta della GUC la porta il solo montaggio dell'inventario
--   25) trasferimento verso un magazzino dell'azienda 2 -> «non trovato» (fuori perimetro)
--   26) il seriale S1 scaricato due volte nella stessa rettifica: la seconda riga lo
--       trova assente (E_MAG_ASSET_POSIZIONE_INCOERENTE, SERIALE_FUORI_POSTO), con
--       la riga giusta e senza riga_reason
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- L'azienda 2: un magazzino e uno scaffale.
CREATE TEMP TABLE _az2 AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az2)); END $ctx$;
CREATE TEMP TABLE _x (mag bigint, ubi bigint);
DO $x$
DECLARE v_m bigint; v_tipo bigint;
BEGIN
    SELECT t.id INTO v_tipo FROM config.tipi_ubicazione t WHERE t.attivo ORDER BY t.id LIMIT 1;
    IF v_tipo IS NULL THEN
        RAISE EXCEPTION 'fixture: serve un tipo di ubicazione attivo (seed di catalogo)';
    END IF;
    v_m := dbops.fn_pgtap_crea_magazzino('PGT-G5-X', true);
    INSERT INTO _x VALUES (v_m, dbops.fn_pgtap_crea_ubicazione(v_m, 'PGT-G5-XU', p_tipo_id => v_tipo));
END $x$;

-- L'azienda 1.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'blocca_merce');
END $az$;

CREATE TEMP TABLE _f (a bigint, b bigint, u1 bigint, u2 bigint, ub bigint, art uuid, art_s uuid, s1 bigint);
DO $fix$
DECLARE v_tipo bigint; v_a bigint; v_b bigint; v_u1 bigint; v_u2 bigint; v_ub bigint;
        v_art uuid; v_art_s uuid; v_s1 bigint; v_inv bigint;
BEGIN
    SELECT t.id INTO v_tipo FROM config.tipi_ubicazione t WHERE t.attivo ORDER BY t.id LIMIT 1;
    v_a  := dbops.fn_pgtap_crea_magazzino('PGT-G5-A', true);
    v_b  := dbops.fn_pgtap_crea_magazzino('PGT-G5-B', true);
    v_u1 := dbops.fn_pgtap_crea_ubicazione(v_a, 'PGT-G5-U1', p_tipo_id => v_tipo);
    v_u2 := dbops.fn_pgtap_crea_ubicazione(v_a, 'PGT-G5-U2', p_tipo_id => v_tipo);
    v_ub := dbops.fn_pgtap_crea_ubicazione(v_b, 'PGT-G5-UB', p_tipo_id => v_tipo);
    v_art   := dbops.fn_pgtap_crea_articolo('PGT-G5-ART', true, false, false);
    v_art_s := dbops.fn_pgtap_crea_articolo('PGT-G5-SER', true, false, true);
    v_s1    := dbops.fn_pgtap_crea_asset(v_art_s, 'PGT-G5-S1');
    INSERT INTO _f VALUES (v_a, v_b, v_u1, v_u2, v_ub, v_art, v_art_s, v_s1);

    v_inv := dbops.fn_pgtap_crea_inventario(v_a,
                 jsonb_build_object('data', script.fn_data_operativa() - 1));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_art, 10,
                jsonb_build_object('ubicazione_id', v_u1, 'costo_unitario', 5));
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_art_s, 1,
                jsonb_build_object('ubicazione_id', v_u1, 'asset_id', v_s1, 'costo_unitario', 100));
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_inv, 'CONFIRM');
    PERFORM magazzino.fn_posta_inventario(v_inv);
END $fix$;

-- Un documento costruito: testata, righe ({art, qta, campi}), confermato.
CREATE TEMP TABLE _doc (nome text PRIMARY KEY, id bigint);
CREATE FUNCTION pg_temp.rett(p_nome text, p_righe jsonb) RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE v_id bigint; r jsonb;
BEGIN
    v_id := dbops.fn_pgtap_crea_rettifica((SELECT a FROM _f));
    FOR r IN SELECT * FROM jsonb_array_elements(p_righe) LOOP
        PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, (r ->> 'art')::uuid, (r ->> 'qta')::numeric, r -> 'campi');
    END LOOP;
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', v_id, 'CONFIRM');
    INSERT INTO _doc VALUES (p_nome, v_id);
    RETURN v_id;
END $$;
CREATE FUNCTION pg_temp.trasf(p_nome text, p_to bigint, p_art uuid, p_qta numeric, p_da bigint, p_a bigint)
RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE v_id bigint;
BEGIN
    v_id := dbops.fn_pgtap_crea_trasferimento((SELECT a FROM _f), p_to);
    PERFORM dbops.fn_pgtap_crea_riga_trasferimento(v_id, p_art, p_qta,
                jsonb_build_object('ubicazione_id_da', p_da, 'ubicazione_id_a', p_a));
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('TRASFERIMENTO', v_id, 'CONFIRM');
    INSERT INTO _doc VALUES (p_nome, v_id);
    RETURN v_id;
END $$;
CREATE FUNCTION pg_temp.primo(p_famiglia text, p_nome text) RETURNS jsonb LANGUAGE sql AS $$
    SELECT script.fn_check_documento_interno_registrabile(p_famiglia, (SELECT id FROM _doc WHERE nome = p_nome)) -> 0
$$;

-- 1-3) rettifica di -20 su 10
SELECT pg_temp.rett('meno20', jsonb_build_array(jsonb_build_object(
           'art', (SELECT art FROM _f), 'qta', -20, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f)))));
SELECT is(
    (SELECT p ->> 'codice' || ' ' || (p ->> 'reason') || ' ' || (p #>> '{dettaglio,riga_reason}')
            || ' ' || (p #>> '{dettaglio,riga_reason_key}')
       FROM pg_temp.primo('RETTIFICA', 'meno20') p),
    'E_MAG_GIACENZA_INSUFFICIENTE MERCE_NON_DISPONIBILE GIACENZA_INSUFFICIENTE magazzino.disponibilita.blocco.giacenza_insufficiente',
    '1) rettifica di -20 su 10: la merce manca, col codice della primitiva e la sua reason nel dettaglio');
SELECT is(
    (SELECT jsonb_build_array(c -> 'can_registra', c -> 'can_registra_reason_key', c #> '{can_registra_reason_valori,2}', c #> '{can_registra_reason_valori,3}')
       FROM script.fn_available_actions_rettifica((SELECT id FROM _doc WHERE nome = 'meno20')) c),
    '[false, "magazzino.documenti_interni.registra_reason.merce_non_disponibile", "10", "20"]'::jsonb,
    '2) ...«Registra» spento col motivo e i numeri della primitiva (10 presenti, 20 richiesti)');
SELECT throws_like(
    format('SELECT * FROM magazzino.fn_posta_rettifica(%s)', (SELECT id FROM _doc WHERE nome = 'meno20')),
    'Giacenza insufficiente%',
    '3) ...e il verbo rifiuta con lo stesso codice');

-- 4-5) trasferimento di 50 da A a B
SELECT pg_temp.trasf('t50', (SELECT b FROM _f), (SELECT art FROM _f), 50, (SELECT u1 FROM _f), (SELECT ub FROM _f));
SELECT is(
    (SELECT p ->> 'codice' FROM pg_temp.primo('TRASFERIMENTO', 't50') p),
    'E_MAG_GIACENZA_INSUFFICIENTE',
    '4) trasferimento di 50 da A a B: la merce manca');
SELECT is(
    (SELECT (c -> 'can_registra')::text || ' ' || (c ->> 'can_registra_reason')
       FROM script.fn_available_actions_trasferimento((SELECT id FROM _doc WHERE nome = 't50')) c),
    'false MERCE_NON_DISPONIBILE',
    '5) ...e la capability del trasferimento spegne «Registra»');

-- 6-8) l'ordine delle righe
SELECT pg_temp.rett('meno_poi_piu', jsonb_build_array(
    jsonb_build_object('art', (SELECT art FROM _f), 'qta', -15, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f))),
    jsonb_build_object('art', (SELECT art FROM _f), 'qta',   5, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'costo_unitario', 5))));
SELECT is(
    (SELECT jsonb_build_array(p ->> 'codice', p -> 'valori' -> 2, p -> 'valori' -> 3) FROM pg_temp.primo('RETTIFICA', 'meno_poi_piu') p),
    '["E_MAG_GIACENZA_INSUFFICIENTE", "10", "15"]'::jsonb,
    '6) -15 poi +5: rifiutata, coi numeri del primo movimento');
SELECT pg_temp.rett('piu_poi_meno', jsonb_build_array(
    jsonb_build_object('art', (SELECT art FROM _f), 'qta',   5, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'costo_unitario', 5)),
    jsonb_build_object('art', (SELECT art FROM _f), 'qta', -15, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f)))));
SELECT is(
    (SELECT script.fn_check_documento_interno_registrabile('RETTIFICA', id)
       || jsonb_build_array((SELECT count(*) FROM magazzino.fn_posta_rettifica(id)))
       FROM _doc WHERE nome = 'piu_poi_meno'),
    '[2]'::jsonb,
    '7) +5 poi -15: nessun motivo, e il verbo scrive i due movimenti');
SELECT is(
    (SELECT COALESCE(sum(m.qta), 0) FROM magazzino.movimenti m
      WHERE m.articolo_id = (SELECT art FROM _f) AND m.ubicazione_id = (SELECT u1 FROM _f)),
    0::numeric,
    '8) ...e U1 resta a 0');

-- Si ricarica U1 a 10 per i casi che seguono.
SELECT pg_temp.rett('ricarica', jsonb_build_array(jsonb_build_object(
           'art', (SELECT art FROM _f), 'qta', 10, 'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'costo_unitario', 5))));
SELECT count(*) FROM magazzino.fn_posta_rettifica((SELECT id FROM _doc WHERE nome = 'ricarica'));

-- 9-10) il seriale
SELECT pg_temp.rett('s1_dentro', jsonb_build_array(jsonb_build_object(
           'art', (SELECT art_s FROM _f), 'qta', 1,
           'campi', jsonb_build_object('ubicazione_id', (SELECT u2 FROM _f), 'asset_id', (SELECT s1 FROM _f), 'costo_unitario', 100))));
SELECT is(
    (SELECT p ->> 'codice' || ' ' || (p ->> 'reason') || ' ' || (p ->> 'reason_key')
            || ' ' || ((p -> 'dettaglio') ?| ARRAY['riga_reason', 'riga_reason_key'])::text
            || ' ' || ((p -> 'dettaglio') ?& ARRAY['asset_id', 'famiglia', 'documento_id', 'riga_id', 'causale', 'gia_spostato'])::text
       FROM pg_temp.primo('RETTIFICA', 's1_dentro') p),
    'E_MAG_ASSET_POSIZIONE_INCOERENTE SERIALE_FUORI_POSTO magazzino.documenti_interni.registra_reason.seriale_fuori_posto false true',
    '9) un seriale gia'' in magazzino non si ricarica: il motivo e'' della check, senza riga_reason, col dettaglio del documento');
SELECT pg_temp.rett('s1_sposta', jsonb_build_array(
    jsonb_build_object('art', (SELECT art_s FROM _f), 'qta', -1,
                       'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'asset_id', (SELECT s1 FROM _f))),
    jsonb_build_object('art', (SELECT art_s FROM _f), 'qta', 1,
                       'campi', jsonb_build_object('ubicazione_id', (SELECT u2 FROM _f), 'asset_id', (SELECT s1 FROM _f), 'costo_unitario', 100))));
SELECT is(
    script.fn_check_documento_interno_registrabile('RETTIFICA', (SELECT id FROM _doc WHERE nome = 's1_sposta')),
    '[]'::jsonb,
    '10) -1 poi +1 dello stesso seriale: nessun motivo');

-- 11-14) i blocchi
SELECT magazzino.fn_apri_blocco((SELECT a FROM _f), (SELECT art FROM _f), 10, NULL, 'pgTAP giro 5');
SELECT pg_temp.trasf('scaffali', (SELECT a FROM _f), (SELECT art FROM _f), 4, (SELECT u1 FROM _f), (SELECT u2 FROM _f));
SELECT is(
    script.fn_check_documento_interno_registrabile('TRASFERIMENTO', (SELECT id FROM _doc WHERE nome = 'scaffali')),
    '[]'::jsonb,
    '11) tutta la merce bloccata: da U1 a U2 nello stesso magazzino, nessun motivo');
-- il posting in un'istruzione sua: una SELECT che lo chiama e legge i movimenti nella stessa
-- istruzione non vede le righe che il verbo ha appena scritto
CREATE TEMP TABLE _p_scaffali AS
SELECT * FROM magazzino.fn_posta_trasferimento((SELECT id FROM _doc WHERE nome = 'scaffali'));
SELECT is(
    (SELECT array_agg(trim_scale(m.qta)::text ORDER BY m.id)
       FROM _p_scaffali p
       JOIN magazzino.movimenti m ON m.id = p.movimento_id)
    || ARRAY[(SELECT count(*)::text FROM magazzino.movimenti_attesi a
               WHERE a.magazzino_id = (SELECT a FROM _f) AND a.articolo_id = (SELECT art FROM _f) AND a.stato = 'APERTA')],
    ARRAY['-4', '4', '1'],
    '12) ...e si registra: 4 da U1 a U2, e il blocco resta aperto');
SELECT pg_temp.trasf('bloccato', (SELECT b FROM _f), (SELECT art FROM _f), 1, (SELECT u2 FROM _f), (SELECT ub FROM _f));
SELECT is(
    (SELECT p ->> 'codice' FROM pg_temp.primo('TRASFERIMENTO', 'bloccato') p),
    'E_MAG_MERCE_BLOCCATA',
    '13) col blocco, da A a B: la merce e'' bloccata');
SELECT throws_like(
    format('SELECT * FROM magazzino.fn_posta_trasferimento(%s)', (SELECT id FROM _doc WHERE nome = 'bloccato')),
    '%bloccat%',
    '14) ...e il verbo rifiuta con lo stesso codice');

-- 15-21) lo scaffale e' del magazzino del documento
CREATE TEMP TABLE _bozza AS
SELECT dbops.fn_pgtap_crea_rettifica((SELECT a FROM _f)) AS rett,
       dbops.fn_pgtap_crea_inventario((SELECT a FROM _f)) AS inv,
       dbops.fn_pgtap_crea_trasferimento((SELECT a FROM _f), (SELECT b FROM _f)) AS trasf;
SELECT throws_like(
    format($q$SELECT dbops.fn_pgtap_crea_riga_rettifica(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT rett FROM _bozza), (SELECT art FROM _f), jsonb_build_object('ubicazione_id', (SELECT ub FROM _f), 'costo_unitario', 1)),
    'L''ubicazione PGT-G5-UB non è del magazzino PGT-G5-A%',
    '15) rettifica in bozza con lo scaffale di B: rifiutata, col codice dello scaffale');
SELECT throws_like(
    format($q$SELECT dbops.fn_pgtap_crea_riga_rettifica(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT rett FROM _bozza), (SELECT art FROM _f), jsonb_build_object('ubicazione_id', (SELECT ubi FROM _x), 'costo_unitario', 1)),
    format('L''ubicazione %s non è del magazzino PGT-G5-A%%', (SELECT ubi FROM _x)),
    '16) ...con lo scaffale di un''altra azienda: la frase porta l''id, non il codice');
SELECT throws_like(
    format($q$SELECT dbops.fn_pgtap_crea_riga_inventario(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT inv FROM _bozza), (SELECT art FROM _f), jsonb_build_object('ubicazione_id', (SELECT ub FROM _f))),
    'L''ubicazione PGT-G5-UB non è del magazzino PGT-G5-A%',
    '17) inventario in bozza con lo scaffale di B: rifiutato');
SELECT throws_like(
    format($q$SELECT dbops.fn_pgtap_crea_riga_trasferimento(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT trasf FROM _bozza), (SELECT art FROM _f),
           jsonb_build_object('ubicazione_id_da', (SELECT ub FROM _f), 'ubicazione_id_a', (SELECT ub FROM _f))),
    'L''ubicazione PGT-G5-UB non è del magazzino PGT-G5-A%',
    '18) trasferimento da A a B: la partenza su uno scaffale di B, rifiutata');
SELECT throws_like(
    format($q$SELECT dbops.fn_pgtap_crea_riga_trasferimento(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT trasf FROM _bozza), (SELECT art FROM _f),
           jsonb_build_object('ubicazione_id_da', (SELECT u1 FROM _f), 'ubicazione_id_a', (SELECT u2 FROM _f))),
    'L''ubicazione PGT-G5-U2 non è del magazzino PGT-G5-B%',
    '19) ...l''arrivo su uno scaffale di A, rifiutato');
SELECT lives_ok(
    format($q$SELECT dbops.fn_pgtap_crea_riga_trasferimento(%s, %L::uuid, 1, %L::jsonb)$q$,
           (SELECT trasf FROM _bozza), (SELECT art FROM _f),
           jsonb_build_object('ubicazione_id_da', (SELECT u1 FROM _f), 'ubicazione_id_a', (SELECT ub FROM _f))),
    '20) ...partenza su A e arrivo su B: accettata');
-- La modifica dal verbo, come l'applicazione: un UPDATE della sola colonna
-- dell'arrivo, che il montaggio (UPDATE OF) deve vedere.
SELECT throws_like(
    format($q$SELECT magazzino.fn_modifica_riga_documento_interno('TRASFERIMENTO', %s, %s, %L::jsonb)$q$,
           (SELECT trasf FROM _bozza),
           (SELECT r.id FROM magazzino.trasferimenti_righe r WHERE r.trasferimento_id = (SELECT trasf FROM _bozza)),
           jsonb_build_object('ubicazione_id_a', (SELECT u2 FROM _f))),
    'L''ubicazione PGT-G5-U2 non è del magazzino PGT-G5-B%',
    '21) il verbo sposta l''arrivo di una riga su uno scaffale di A: rifiutata');

-- 22-23) identita' ferme: i lucchetti e le FK, dal catalogo (il rifiuto e' nel file owner)
SELECT is(
    (SELECT array_agg(c.relname::text || '.' || a.attname::text ORDER BY c.relname, a.attname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
       JOIN pg_catalog.pg_attribute a ON a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr)
      WHERE t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
        AND t.tgrelid IN ('magazzino.inventari'::regclass, 'magazzino.rettifiche'::regclass, 'magazzino.trasferimenti'::regclass)
        AND (a.attname::text LIKE 'sorgente%' OR a.attname::text LIKE 'magazzino_id_%')),
    ARRAY['inventari.sorgente_id', 'inventari.sorgente_riga', 'inventari.sorgente_tipo_id', 'inventari.sorgente_uid',
          'rettifiche.sorgente_id', 'rettifiche.sorgente_riga', 'rettifiche.sorgente_tipo_id', 'rettifiche.sorgente_uid',
          'trasferimenti.magazzino_id_from', 'trasferimenti.magazzino_id_to',
          'trasferimenti.sorgente_id', 'trasferimenti.sorgente_riga', 'trasferimenti.sorgente_tipo_id', 'trasferimenti.sorgente_uid']::text[],
    '22) partenza, arrivo e provenienza dei documenti interni sono sotto lucchetto, colonna per colonna');
SELECT is(
    (SELECT array_agg(c.conname::text || ':' || c.confupdtype::text ORDER BY c.conname)
       FROM pg_catalog.pg_constraint c
      WHERE c.conname IN ('fk_mag_rettifiche_sorgente_tipo', 'fk_mag_trasf_sorgente_tipo')),
    ARRAY['fk_mag_rettifiche_sorgente_tipo:r', 'fk_mag_trasf_sorgente_tipo:r']::text[],
    '23) le FK della provenienza di rettifiche e trasferimenti sono ON UPDATE RESTRICT');

-- 24) la porta delle righe in CONFIRM: montata al solo inventario (il rifiuto e' nel file owner)
SELECT is(
    (SELECT array_agg(c.relname::text || ':' || t.tgnargs ORDER BY c.relname)
       FROM pg_catalog.pg_trigger t JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE t.tgfoid = 'magazzino.trgfn_documento_interno_righe_guard_testata()'::regprocedure),
    ARRAY['inventari_righe:4', 'rettifiche_righe:3', 'trasferimenti_righe:3'],
    '24) la GUC del posting la porta il solo montaggio dell''inventario');

-- 25) nessun trasferimento fra due aziende
SELECT throws_like(
    format('SELECT dbops.fn_pgtap_crea_trasferimento(%s, %s)', (SELECT a FROM _f), (SELECT mag FROM _x)),
    format('Magazzino %s non trovato%%', (SELECT mag FROM _x)),
    '25) trasferimento verso un magazzino dell''azienda 2: per chi scrive dall''azienda 1 non esiste');

-- 26) il seriale in uscita che non c'e' piu': il primo -1 lo porta via, il secondo lo trova assente
SELECT pg_temp.rett('s1_due_volte', jsonb_build_array(
    jsonb_build_object('art', (SELECT art_s FROM _f), 'qta', -1,
                       'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'asset_id', (SELECT s1 FROM _f))),
    jsonb_build_object('art', (SELECT art_s FROM _f), 'qta', -1,
                       'campi', jsonb_build_object('ubicazione_id', (SELECT u1 FROM _f), 'asset_id', (SELECT s1 FROM _f)))));
SELECT is(
    (SELECT jsonb_build_array(p ->> 'codice', p ->> 'reason', p ->> 'reason_key',
                              p #>> '{valori,0}', (p #>> '{valori,1}') LIKE 'assente dal magazzino %',
                              (p #>> '{dettaglio,riga_id}')::bigint
                                  = (SELECT max(r.id) FROM magazzino.rettifiche_righe r
                                      WHERE r.rettifica_id = (SELECT id FROM _doc WHERE nome = 's1_due_volte')),
                              (p -> 'dettaglio') ?| ARRAY['riga_reason', 'riga_reason_key'],
                              p #> '{dettaglio,gia_spostato}')
       FROM pg_temp.primo('RETTIFICA', 's1_due_volte') p),
    jsonb_build_array('E_MAG_ASSET_POSIZIONE_INCOERENTE', 'SERIALE_FUORI_POSTO',
                      'magazzino.documenti_interni.registra_reason.seriale_fuori_posto',
                      'PGT-G5-S1', true, true, false, 0),
    '26) lo stesso seriale scaricato due volte: la seconda riga lo trova assente, motivo della check senza riga_reason');

SELECT * FROM finish();
ROLLBACK;
