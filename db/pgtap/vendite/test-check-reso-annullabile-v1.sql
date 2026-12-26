-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: quando un reso si puo' annullare — script.fn_check_reso_annullabile,
--   letta dal verbo vendite.fn_annulla_reso e dal pulsante «Annulla» di
--   script.fn_available_actions_reso. Qui il motivo della merce: lo storno dei
--   carichi del reso toglierebbe da una posizione piu' di quanto ha adesso.
--   Ri-spedito e accreditato hanno i loro file (test-annulla-reso-gate-accredito-v1
--   per l'accredito, test-resi-motore-v1 per la ri-spedizione).
--   Brief: brief-db-revisione-magazzino §16.
--
-- Il mondo: un magazzino, un articolo semplice gestito caricato a 10 e uno non
--   gestito. Una bolla consegna 4 del primo e 2 del secondo. Il reso A riporta 2
--   del primo e si conferma: il magazzino ha 8. Il reso C riporta 1 del non
--   gestito, confermato: non carica niente.
--
-- Elenco test (plan 16):
--    1) reso in bozza: nessun carico, nessun motivo
--    2) confermato, con la merce al suo posto: nessun motivo
--    3) ...e «Annulla» e' acceso, con `reasons` presente e null
--    4) una rettifica porta via 7: restano 1, lo storno ne toglierebbe 2 ->
--       E_RESO_ANNULLO_MERCE_USCITA, reason RESO_MERCE_USCITA
--    5) ...coi valori della frase: articolo, magazzino, 1 presenti, 2 da togliere
--    6) ...il dettaglio dice la causa della primitiva, il reso, e la reason e la
--       chiave della primitiva (riga_reason, riga_reason_key)
--    7) ...«Annulla» spento col motivo e la sua chiave
--    8) ...`reasons` e' l'array della check, intero
--    9) ...l'azione resta nell'elenco: grigia, non sparita
--   10) ...e il verbo rifiuta col codice della check, nel canale CONSTRAINT
--   11) la merce torna (una rettifica di +1): nessun motivo
--   12) ...e l'annullo passa: il reso e' ANNULLATO e i suoi movimenti si pareggiano
--   13) il reso B riporta di nuovo 2; la merce riparte tutta e il magazzino si
--       ritira: E_RESO_ANNULLO_MERCE_USCITA, 0 presenti e 2 da togliere. Il ritiro
--       non e' un motivo a se': lo dice la merce
--   14) ...e il verbo rifiuta col codice della check, non con quello del ritiro
--   15) il reso C, senza carichi, a magazzino ritirato: nessun motivo
--   16) ...e si annulla
--
-- ⚠️ Il codice del verbo si legge dal canale CONSTRAINT, non dal testo: e' il
--    contratto di script.fn_log_and_raise_error, e non lega il test alla frase.
-- ⚠️ Un magazzino si ritira solo vuoto: il reso coi carichi ci arriva quando la
--    sua merce e' gia' ripartita, e il motivo e' la merce (test 13).
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('RESOANN');
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'emetti_ddt');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _m), 'conferma_reso');
    -- il ritiro del magazzino (13-16) passa dal verbo, che chiede TUTTO sull'area
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _m), 'magazzino', 'TUTTO');
END $az$;

CREATE TEMP TABLE _f (mag bigint, art uuid, ddt bigint, r1 bigint, reso bigint, reso_c bigint);
DO $fix$
DECLARE v_mag bigint; v_art uuid; v_art_n uuid; v_inv bigint; v_ddt bigint; v_iva integer; v_rs bigint; v_rn bigint;
        v_reso bigint; v_reso_c bigint;
BEGIN
    v_mag := dbops.fn_pgtap_crea_magazzino('PGT-RA-MAG', false);
    v_art := dbops.fn_pgtap_crea_articolo('PGT-RA-ART', true, false, false);
    v_art_n := dbops.fn_pgtap_crea_articolo('PGT-RA-NON-GEST', false, false, false);

    v_inv := dbops.fn_pgtap_crea_inventario(v_mag);
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, v_art, 10, jsonb_build_object('costo_unitario', 5));
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_inv, 'CONFIRM');
    PERFORM magazzino.fn_posta_inventario(v_inv);

    SELECT i.id INTO v_iva FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1;
    v_ddt := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _m), (SELECT cliente_soggetto_ruolo_id FROM _m),
                                     'VENDITA', v_mag);
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    VALUES (v_ddt, 1, v_art, 'semplice', 4, 4, 10, v_iva) RETURNING id INTO v_rs;
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    VALUES (v_ddt, 2, v_art_n, 'non gestito', 2, 2, 10, v_iva) RETURNING id INTO v_rn;
    PERFORM 1 FROM vendite.fn_cambia_stato_ddt(v_ddt, 'EMESSO');
    PERFORM 1 FROM vendite.fn_cambia_stato_ddt(v_ddt, 'SPEDITO');
    PERFORM 1 FROM vendite.fn_cambia_stato_ddt(v_ddt, 'CONSEGNATO');

    SELECT b.reso_id INTO v_reso
      FROM dbops.fn_pgtap_crea_reso('RESOANN', v_ddt, 2, p_stato_codice_interno => 'DRAFT',
                                    p_ddt_riga_id => v_rs) b;
    SELECT b.reso_id INTO v_reso_c
      FROM dbops.fn_pgtap_crea_reso('RESOANN', v_ddt, 1, p_stato_codice_interno => 'DRAFT',
                                    p_ddt_riga_id => v_rn) b;
    PERFORM vendite.fn_conferma_reso(v_reso_c);
    INSERT INTO _f VALUES (v_mag, v_art, v_ddt, v_rs, v_reso, v_reso_c);
END $fix$;

-- Una rettifica del magazzino del reso, costruita e registrata.
CREATE FUNCTION pg_temp.rettifica(p_qta numeric) RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_id bigint;
BEGIN
    v_id := dbops.fn_pgtap_crea_rettifica((SELECT mag FROM _f));
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_id, (SELECT art FROM _f), p_qta,
                CASE WHEN p_qta > 0 THEN jsonb_build_object('costo_unitario', 5) ELSE '{}'::jsonb END);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', v_id, 'CONFIRM');
    PERFORM magazzino.fn_posta_rettifica(v_id);
END $$;

-- L'azione «Annulla» del pulsante.
CREATE FUNCTION pg_temp.annulla() RETURNS jsonb LANGUAGE sql AS $$
    SELECT a FROM jsonb_array_elements(
               script.fn_available_actions_reso((SELECT reso FROM _f)) -> 'available_actions') a
     WHERE a ->> 'key' = 'annulla'
$$;

-- L'esito del verbo come (sqlstate, codice di dominio).
CREATE FUNCTION pg_temp.esito_annullo(p_reso bigint DEFAULT NULL) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_cod text;
BEGIN
    PERFORM vendite.fn_annulla_reso(COALESCE(p_reso, (SELECT reso FROM _f)));
    RETURN 'OK';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
    RETURN SQLSTATE || '|' || COALESCE(NULLIF(v_cod, ''), '-');
END $$;

-- 1) in bozza
SELECT is(
    script.fn_check_reso_annullabile((SELECT reso FROM _f)),
    '[]'::jsonb,
    '1) reso in bozza: nessun carico, nessun motivo');

-- 2-3) confermato, la merce al suo posto
SELECT vendite.fn_conferma_reso((SELECT reso FROM _f));
SELECT is(
    script.fn_check_reso_annullabile((SELECT reso FROM _f)),
    '[]'::jsonb,
    '2) confermato, con la merce al suo posto: nessun motivo');
SELECT is(
    (SELECT (a ->> 'enabled') || ':' || jsonb_typeof(a -> 'reasons') FROM pg_temp.annulla() a),
    'true:null',
    '3) ...e «Annulla» e'' acceso, con `reasons` presente e null');

-- 4-10) la merce riparte
SELECT pg_temp.rettifica(-7);
CREATE TEMP TABLE _c AS SELECT script.fn_check_reso_annullabile((SELECT reso FROM _f)) AS motivi;
SELECT is(
    (SELECT (motivi -> 0 ->> 'codice') || ' ' || (motivi -> 0 ->> 'reason') || ' ' || jsonb_array_length(motivi) FROM _c),
    'E_RESO_ANNULLO_MERCE_USCITA RESO_MERCE_USCITA 1',
    '4) via 7 dei 9: restano 1, lo storno ne toglierebbe 2');
SELECT is(
    (SELECT motivi -> 0 -> 'valori' FROM _c),
    '["PGT-RA-ART", "PGT-RA-MAG", "1", "2"]'::jsonb,
    '5) ...coi valori della frase: articolo, magazzino, 1 presente, 2 da togliere');
SELECT is(
    (SELECT jsonb_build_array(motivi #> '{0,dettaglio,causa}', (motivi #>> '{0,dettaglio,reso_id}')::bigint = (SELECT reso FROM _f),
                              motivi #> '{0,dettaglio,riga_reason}', motivi #> '{0,dettaglio,riga_reason_key}') FROM _c),
    '["E_MAG_GIACENZA_INSUFFICIENTE", true, "GIACENZA_INSUFFICIENTE", "magazzino.disponibilita.blocco.giacenza_insufficiente"]'::jsonb,
    '6) ...il dettaglio dice la causa della primitiva, il reso, e la reason della primitiva');
SELECT is(
    (SELECT jsonb_build_array(a -> 'enabled', a -> 'reason', a -> 'reason_key') FROM pg_temp.annulla() a),
    '[false, "RESO_MERCE_USCITA", "vendite.reso.annulla_reason.merce_uscita"]'::jsonb,
    '7) ...«Annulla» spento col motivo e la sua chiave');
SELECT is(
    (SELECT a -> 'reasons' FROM pg_temp.annulla() a),
    (SELECT motivi FROM _c),
    '8) ...`reasons` e'' l''array della check, intero');
SELECT is(
    (SELECT count(*)::int FROM pg_temp.annulla())::text || '|'
      || (script.fn_available_actions_reso((SELECT reso FROM _f)) ->> 'can_change_state'),
    '1|true',
    '9) ...l''azione resta nell''elenco: grigia, non sparita');
CREATE TEMP TABLE _e1 AS SELECT pg_temp.esito_annullo() AS esito;
SELECT is(
    (SELECT esito FROM _e1),
    'P0001|E_RESO_ANNULLO_MERCE_USCITA',
    '10) ...e il verbo rifiuta col codice della check');

-- 11-12) la merce torna
SELECT pg_temp.rettifica(1);
SELECT is(
    script.fn_check_reso_annullabile((SELECT reso FROM _f)),
    '[]'::jsonb,
    '11) la merce torna: nessun motivo');
CREATE TEMP TABLE _e2 AS SELECT pg_temp.esito_annullo() AS esito;
SELECT is(
    (SELECT esito FROM _e2) || '|'
      || (SELECT sdr.codice_interno FROM vendite.resi r
            JOIN config.stati_doc_reso sdr ON sdr.id = r.stato_doc_reso_id
           WHERE r.id = (SELECT reso FROM _f)) || '|'
      || (SELECT trim_scale(COALESCE(sum(m.qta), 0))::text FROM magazzino.movimenti m
            JOIN config.sorgenti so ON so.id = m.sorgente_tipo_id AND so.codice_interno = 'RESO_VENDITA'
           WHERE m.sorgente_id = (SELECT reso FROM _f)),
    'OK|ANNULLATO|0',
    '12) ...e l''annullo passa: il reso e'' ANNULLATO e i suoi movimenti si pareggiano');

-- 13-16) il magazzino ritirato
CREATE TEMP TABLE _b AS
SELECT b.reso_id AS reso
  FROM dbops.fn_pgtap_crea_reso('RESOANN', (SELECT ddt FROM _f), 2, p_stato_codice_interno => 'DRAFT',
                                p_ddt_riga_id => (SELECT r1 FROM _f)) b;
SELECT vendite.fn_conferma_reso((SELECT reso FROM _b));
SELECT pg_temp.rettifica(-2);
-- Il ritiro dal verbo, come l'applicazione: la tabella l'app non la scrive.
SELECT magazzino.fn_modifica_magazzino((SELECT mag FROM _f),
                                       jsonb_build_object('obsoleto_dal', script.fn_data_operativa()));
CREATE TEMP TABLE _cb AS SELECT script.fn_check_reso_annullabile((SELECT reso FROM _b)) AS motivi;
SELECT is(
    (SELECT jsonb_build_array(motivi #> '{0,codice}', motivi #> '{0,valori,2}', motivi #> '{0,valori,3}') FROM _cb),
    '["E_RESO_ANNULLO_MERCE_USCITA", "0", "2"]'::jsonb,
    '13) il reso B, la merce ripartita tutta e il magazzino ritirato: lo dice la merce, 0 su 2');
CREATE TEMP TABLE _e3 AS SELECT pg_temp.esito_annullo((SELECT reso FROM _b)) AS esito;
SELECT is(
    (SELECT esito FROM _e3),
    'P0001|E_RESO_ANNULLO_MERCE_USCITA',
    '14) ...e il verbo rifiuta col codice della check, non con quello del ritiro');
SELECT is(
    script.fn_check_reso_annullabile((SELECT reso_c FROM _f)),
    '[]'::jsonb,
    '15) il reso C, senza carichi, a magazzino ritirato: nessun motivo');
CREATE TEMP TABLE _e4 AS SELECT pg_temp.esito_annullo((SELECT reso_c FROM _f)) AS esito;
SELECT is(
    (SELECT esito FROM _e4),
    'OK',
    '16) ...e si annulla');

SELECT * FROM finish();
ROLLBACK;
