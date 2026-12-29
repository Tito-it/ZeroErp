-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: refactor quantita/qta_operativa su vendite.offerte_commerciali_eccezioni.
--       Migrations 20260531-07 (chk nonzero), 20260531-09 (fn generica
--       default fonte), 20260531-10 (bind default fonte offerte + rebind
--       contratti), 20260531-11 (bind qta_from_operativa su offerte).
--
-- L'offerta diventa lo specchio del contratto: stessa conversione UoM
-- (qta_operativa -> quantita) e stesso default fonte da tipo_erogazione.
--
-- Indice test (1..13):
--   Struttura/specularita':
--   1) trigger qta_from_operativa presente su offerte
--   2) trigger default_fonte presente su offerte
--   3) funzione generica script.trgfn_righe_default_fonte_qta presente
--   4) vecchia vendite.trgfn_contratti_righe_default_fonte_qta ASSENTE
--   5) trigger contratti ri-bindato alla funzione generica script.*
--   6) chk_offerte_eccezioni_qta_operativa_nonzero presente
--   Fixture:
--   7) offerta BOZZA creata + articoli di test
--   Comportamento:
--   8)  FISSA qta_operativa=5 -> quantita=5 (conversione, factor 1)
--   9)  default fonte: UNA_TANTUM senza fonte -> trigger imposta FISSA
--   10) non-FISSA (CONSUMO+MANUALE) qta_operativa NULL -> no raise (fonte governa)
--   11) FISSA qta_operativa NULL -> E_QTA_MISSING (P0001)
--   12) factor!=1 (unita' operativa a fattore 6): qta_operativa=2, factor NULL -> quantita=12, snapshot=6
--   13) qta_operativa=0 -> check_violation 23514
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;
SELECT plan(13);

-- ============================================================
-- 1) trigger qta_from_operativa presente
-- ============================================================
SELECT has_trigger('vendite','offerte_commerciali_eccezioni',
    'trg_offerte_commerciali_eccezioni_a10_qta_from_operativa_iu',
    '1) trigger qta_from_operativa presente su offerte (20260531-11)');

-- ============================================================
-- 2) trigger default_fonte presente
-- ============================================================
SELECT has_trigger('vendite','offerte_commerciali_eccezioni',
    'trg_offerte_commerciali_eccezioni_a10_default_fonte_qta_ins_upd',
    '2) trigger default_fonte presente su offerte (20260531-10)');

-- ============================================================
-- 3) funzione generica presente
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
            WHERE n.nspname='script' AND p.proname='trgfn_righe_default_fonte_qta'),
    '3) script.trgfn_righe_default_fonte_qta presente (generica)');

-- ============================================================
-- 4) vecchia funzione vendite.* rimossa
-- ============================================================
SELECT ok(
    NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
            WHERE n.nspname='vendite' AND p.proname='trgfn_contratti_righe_default_fonte_qta'),
    '4) vendite.trgfn_contratti_righe_default_fonte_qta rimossa (deduplicazione)');

-- ============================================================
-- 5) trigger contratti ri-bindato alla funzione generica
-- ============================================================
SELECT is(
    (SELECT n.nspname || '.' || p.proname
       FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid
       JOIN pg_namespace n ON n.oid=p.pronamespace
      WHERE t.tgrelid='vendite.contratti_righe'::regclass
        AND t.tgname='trg_contratti_righe_a10_default_fonte_qta_ins_upd'),
    'script.trgfn_righe_default_fonte_qta',
    '5) trigger contratti default_fonte ri-bindato a script.trgfn_righe_default_fonte_qta');

-- ============================================================
-- 6) chk nonzero presente
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM pg_constraint c
             JOIN pg_class r ON r.oid=c.conrelid
             JOIN pg_namespace n ON n.oid=r.relnamespace
            WHERE n.nspname='vendite' AND r.relname='offerte_commerciali_eccezioni'
              AND c.conname='chk_offerte_eccezioni_qta_operativa_nonzero'),
    '6) chk_offerte_eccezioni_qta_operativa_nonzero presente');

-- ============================================================
-- Fixture: offerta BOZZA + articoli distinti (uq one_aggiunta_per_articolo)
-- rev 2026-12-29: gli articoli si costruiscono (guida pgTAP, «Il mondo si costruisce»). Prima
--   l'articolo a fattore 6 si cercava nel catalogo: dove mancava il caso 12 si saltava.
--   Sono senza tipologia: decide la natura di vendita, che per tutti ammette UNA_TANTUM/FISSA
--   e CONSUMO/MANUALE (il caso 10).
-- ============================================================
CREATE TEMP TABLE tmp_oe_offerta AS
SELECT * FROM dbops.fn_pgtap_crea_offerta('qta from operativa offerte');

CREATE TEMP TABLE tmp_oe_arts AS
SELECT v.seq, v.sigla,
       dbops.fn_pgtap_crea_articolo('PGT-OE-' || v.sigla, false, p_natura_vendita_id => n.id) AS articolo_id
  FROM (VALUES (1, 'FISSA5'), (2, 'DEFFONTE'), (3, 'CONSUMO'), (4, 'QTANULL'), (5, 'F6')) AS v(seq, sigla),
       (SELECT ne.natura_vendita_id AS id
          FROM config.nature_vendita_erogazioni ne
         WHERE (ne.tipo_erogazione, ne.fonte_quantita_attesa)
               IN (('UNA_TANTUM', 'FISSA'), ('CONSUMO', 'MANUALE'))
         GROUP BY ne.natura_vendita_id HAVING count(*) = 2
         ORDER BY ne.natura_vendita_id LIMIT 1) n;

-- L'unita' operativa di F6: la prima attiva diversa dalla sua base, a fattore 6.
CREATE TEMP TABLE tmp_oe_uom AS
SELECT u.id AS uom_id
  FROM catalogo.unita_misura u
 WHERE u.attivo
   AND u.id <> (SELECT a.uom_id FROM catalogo.articoli a
                 WHERE a.id = (SELECT articolo_id FROM tmp_oe_arts WHERE sigla = 'F6'))
 ORDER BY u.id LIMIT 1;
INSERT INTO catalogo.articoli_uom_operativa (articolo_id, uom_id, factor_to_base)
SELECT a.articolo_id, u.uom_id, 6 FROM tmp_oe_arts a, tmp_oe_uom u WHERE a.sigla = 'F6';

SELECT is(
    (SELECT count(*)::int FROM tmp_oe_offerta) || '/' ||
    (SELECT count(*)::int FROM tmp_oe_arts WHERE articolo_id IS NOT NULL),
    '1/5',
    '7) fixture: offerta BOZZA creata + 5 articoli di test');

-- ============================================================
-- 8-9 / 12) INSERT top-level con RETURNING in tmp_oe_res
-- ============================================================
CREATE TEMP TABLE tmp_oe_res (label text, quantita numeric, fonte text, factor_to_base numeric);

-- 8) FISSA esplicita, qta_operativa=5 -> quantita=5 (art seq=1)
WITH ins AS (
    INSERT INTO vendite.offerte_commerciali_eccezioni
        (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa, prezzo_unitario, qta_operativa)
    SELECT o.id, na.articolo_id, 'AGGIUNTA', 'UNA_TANTUM', 'FISSA', 100, 5
      FROM vendite.offerte_commerciali o, tmp_oe_arts na
     WHERE o.id = (SELECT offerta_id FROM tmp_oe_offerta) AND na.seq=1
    RETURNING quantita, fonte_quantita_attesa, factor_to_base
)
INSERT INTO tmp_oe_res SELECT 'fissa5', quantita, fonte_quantita_attesa, factor_to_base FROM ins;

-- 9) default fonte: UNA_TANTUM senza fonte -> FISSA (art seq=2)
WITH ins AS (
    INSERT INTO vendite.offerte_commerciali_eccezioni
        (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, prezzo_unitario, qta_operativa)
    SELECT o.id, na.articolo_id, 'AGGIUNTA', 'UNA_TANTUM', 100, 1
      FROM vendite.offerte_commerciali o, tmp_oe_arts na
     WHERE o.id = (SELECT offerta_id FROM tmp_oe_offerta) AND na.seq=2
    RETURNING quantita, fonte_quantita_attesa, factor_to_base
)
INSERT INTO tmp_oe_res SELECT 'deffonte', quantita, fonte_quantita_attesa, factor_to_base FROM ins;

-- 12) factor!=1 (unita' operativa a fattore 6): qta_operativa=2, factor NULL -> quantita=12, snapshot=6
WITH ins AS (
    INSERT INTO vendite.offerte_commerciali_eccezioni
        (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa, prezzo_unitario, qta_operativa, uom_operativa_id)
    SELECT o.id, na.articolo_id, 'AGGIUNTA', 'UNA_TANTUM', 'FISSA', 100, 2, u.uom_id
      FROM vendite.offerte_commerciali o, tmp_oe_arts na, tmp_oe_uom u
     WHERE o.id = (SELECT offerta_id FROM tmp_oe_offerta) AND na.sigla = 'F6'
    RETURNING quantita, fonte_quantita_attesa, factor_to_base
)
INSERT INTO tmp_oe_res SELECT 'f6', quantita, fonte_quantita_attesa, factor_to_base FROM ins;

SELECT is(
    (SELECT quantita FROM tmp_oe_res WHERE label='fissa5'),
    5::numeric,
    '8) FISSA qta_operativa=5 -> quantita=5 (conversione attiva sull''offerta)');

SELECT is(
    (SELECT fonte FROM tmp_oe_res WHERE label='deffonte'),
    'FISSA',
    '9) UNA_TANTUM senza fonte -> default_fonte imposta FISSA (specularita'' contratto)');

SELECT is(
    (SELECT trim_scale(quantita) || ' a fattore ' || trim_scale(factor_to_base) FROM tmp_oe_res WHERE label='f6'),
    '12 a fattore 6',
    '12) factor!=1: qta_operativa=2 -> quantita=12 e factor snapshot=6');

-- ============================================================
-- 10) non-FISSA (CONSUMO+MANUALE) qta_operativa NULL -> no raise (art seq=3)
-- ============================================================
SELECT lives_ok(
    format(
        $$INSERT INTO vendite.offerte_commerciali_eccezioni
            (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa, prezzo_unitario)
          VALUES (%s, %L::uuid, 'AGGIUNTA', 'CONSUMO', 'MANUALE', 50)$$,
        (SELECT offerta_id FROM tmp_oe_offerta),
        (SELECT articolo_id FROM tmp_oe_arts WHERE seq=3)
    ),
    '10) CONSUMO+MANUALE, qta_operativa NULL -> no raise (fonte governa la nullabilita'')');

-- ============================================================
-- 11) FISSA qta_operativa NULL -> E_QTA_MISSING (art seq=4)
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$INSERT INTO vendite.offerte_commerciali_eccezioni
            (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa, prezzo_unitario)
          VALUES (%s, %L::uuid, 'AGGIUNTA', 'UNA_TANTUM', 'FISSA', 100)$$,
        (SELECT offerta_id FROM tmp_oe_offerta),
        (SELECT articolo_id FROM tmp_oe_arts WHERE seq=4)
    )),
    'E_QTA_MISSING',
    '11) FISSA qta_operativa NULL -> E_QTA_MISSING (specularita'' contratto)');

-- ============================================================
-- 13) qta_operativa=0 -> check_violation 23514
-- ⛔ rev 2026-10-13 (brief-db-articoli-ammessi-per-documento, Lotto 3b, A-5):
--   era un'OVERRIDE di un articolo fuori listino, scelta per non sbattere
--   sull'unicita' dell'AGGIUNTA dello stesso articolo; dal Lotto 3b l'OVERRIDE
--   pretende l'articolo nel listino e parlava prima del CHECK. Il soggetto e'
--   il CHECK: un'AGGIUNTA di un articolo costruito apposta (MERCE senza
--   tipologia: UNA_TANTUM/FISSA nel perimetro), che nessun listino contiene.
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$INSERT INTO vendite.offerte_commerciali_eccezioni
            (offerta_id, articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa, prezzo_unitario, qta_operativa)
          VALUES (%s, %L::uuid, 'AGGIUNTA', 'UNA_TANTUM', 'FISSA', 100, 0)$$,
        (SELECT offerta_id FROM tmp_oe_offerta),
        dbops.fn_pgtap_crea_articolo('PGT-OE-QZERO', false)
    )),
    'chk_offerte_eccezioni_qta_operativa_nonzero',
    '13) qta_operativa=0 -> chk_offerte_eccezioni_qta_operativa_nonzero (23514)');

SELECT * FROM finish();
ROLLBACK;
