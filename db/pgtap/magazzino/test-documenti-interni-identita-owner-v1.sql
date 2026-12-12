-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il soggetto sono le reti che solo uno scrittore privilegiato fa
--   scattare: la primitiva chiamata a mano (riservata, l'app ci arriva dai verbi),
--   l'UPDATE delle colonne d'identita' dei documenti interni (nessun verbo le accetta)
--   e la riga scritta da proprietario in CONFIRM con la GUC del posting (forma 3).
--
-- Test: i documenti interni di magazzino, le reti dietro i verbi.
--   * magazzino.fn_scrivi_movimento: p_magazzino_arrivo_id vale solo per
--     l'uscita di un trasferimento;
--   * i lucchetti di colonna su partenza e arrivo del trasferimento e sulla
--     provenienza;
--   * magazzino.trgfn_documento_interno_righe_guard_testata: in CONFIRM una
--     riga di rettifica non entra nemmeno da proprietario con la GUC, perche'
--     il montaggio della rettifica non la porta.
--   Il percorso dell'applicazione (verbi, check, capability, il guard dello
--   scaffale) e' in test-documenti-interni-merce-e-identita-v1, che gira come app.
--   Brief: brief-db-revisione-magazzino §16.
--
-- Il mondo: un'azienda con i magazzini A (scaffale U1) e B; un articolo.
--
-- Elenco test (plan 5):
--   1) la primitiva: p_magazzino_arrivo_id su un'entrata -> E_MAG_CHIAMATA_NON_VALIDA
--   2) partenza del trasferimento cambiata in tabella -> E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE
--   3) arrivo del trasferimento cambiato -> E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE
--   4) provenienza della rettifica cambiata -> E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE
--   5) rettifica in CONFIRM: una riga non entra nemmeno con la GUC del posting,
--      da proprietario -> E_MAG_DOCUMENTO_RIGHE_CONGELATE
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
DO $az$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _az), 'magazzino', 'TUTTO');
END $az$;

CREATE TEMP TABLE _f (a bigint, b bigint, u1 bigint, art uuid, rett bigint, trasf bigint);
DO $fix$
DECLARE v_tipo bigint; v_a bigint; v_b bigint;
BEGIN
    SELECT t.id INTO v_tipo FROM config.tipi_ubicazione t WHERE t.attivo ORDER BY t.id LIMIT 1;
    IF v_tipo IS NULL THEN
        RAISE EXCEPTION 'fixture: serve un tipo di ubicazione attivo (seed di catalogo)';
    END IF;
    v_a := dbops.fn_pgtap_crea_magazzino('PGT-G5O-A', true);
    v_b := dbops.fn_pgtap_crea_magazzino('PGT-G5O-B', true);
    INSERT INTO _f VALUES (
        v_a, v_b,
        dbops.fn_pgtap_crea_ubicazione(v_a, 'PGT-G5O-U1', p_tipo_id => v_tipo),
        dbops.fn_pgtap_crea_articolo('PGT-G5O-ART', true, false, false),
        dbops.fn_pgtap_crea_rettifica(v_a),
        dbops.fn_pgtap_crea_trasferimento(v_a, v_b));
END $fix$;

-- 1) la primitiva: l'arrivo vale solo per un'uscita di trasferimento
SELECT throws_like(
    format($q$SELECT magazzino.fn_scrivi_movimento(%s, %L::uuid, 'RETT_POS', 1, %s, p_sorgente_id => 1,
                                                   p_ubicazione_id => %s, p_costo_unitario => 1,
                                                   p_magazzino_arrivo_id => %s)$q$,
           (SELECT a FROM _f), (SELECT art FROM _f),
           (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'RETTIFICA'),
           (SELECT u1 FROM _f), (SELECT a FROM _f)),
    '%p_magazzino_arrivo_id%',
    '1) la primitiva: p_magazzino_arrivo_id su un''entrata e'' una chiamata non valida');

-- 2-4) identita' ferme, anche per chi scrive la tabella
SELECT throws_like(
    format('UPDATE magazzino.trasferimenti SET magazzino_id_from = %s WHERE id = %s', (SELECT b FROM _f), (SELECT trasf FROM _f)),
    'I magazzini di un documento interno non si cambiano (colonna magazzino_id_from)%',
    '2) la partenza del trasferimento non si cambia');
SELECT throws_like(
    format('UPDATE magazzino.trasferimenti SET magazzino_id_to = %s WHERE id = %s', (SELECT a FROM _f), (SELECT trasf FROM _f)),
    'I magazzini di un documento interno non si cambiano (colonna magazzino_id_to)%',
    '3) l''arrivo del trasferimento non si cambia');
SELECT throws_like(
    format($q$UPDATE magazzino.rettifiche SET sorgente_tipo_id = (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'RETTIFICA'),
                                              sorgente_id = 1 WHERE id = %s$q$, (SELECT rett FROM _f)),
    'La provenienza di un documento interno non si cambia%',
    '4) la provenienza della rettifica non si cambia');

-- 5) la porta delle righe in CONFIRM: del solo inventario
SELECT dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', (SELECT rett FROM _f), 'CONFIRM');
SELECT set_config('zeroerp.magazzino_posting_rettifica', (SELECT rett FROM _f)::text, true);
SELECT throws_like(
    format($q$INSERT INTO magazzino.rettifiche_righe (rettifica_id, articolo_id, qta_delta, ubicazione_id, costo_unitario)
              VALUES (%s, %L::uuid, 1, %s, 1)$q$, (SELECT rett FROM _f), (SELECT art FROM _f), (SELECT u1 FROM _f)),
    '%CONFIRM%',
    '5) rettifica confermata: una riga non entra nemmeno con la GUC del posting, da proprietario');
SELECT set_config('zeroerp.magazzino_posting_rettifica', '', true);

SELECT * FROM finish();
ROLLBACK;
