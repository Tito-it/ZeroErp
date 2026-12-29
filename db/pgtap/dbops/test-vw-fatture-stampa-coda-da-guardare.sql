-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture deve RETRODATARE `data_update`, e l'audit
--   trigger (trgfn_audit_data_user_generic) lo riporta a now() a ogni
--   scrittura: l'unico modo di scrivere una data nel passato e' spegnere quel
--   trigger dentro la transazione — DDL che solo il proprietario puo' fare, e
--   che il ROLLBACK annulla. Verificato provando: da app la data non si
--   retrodata. ⭐ Che l'operatore la legga col proprio perimetro e' il modello
--   della vista (security_invoker), non l'oggetto di questo file.
--
-- Test: dbops.vw_fatture_stampa_coda_da_guardare — la gemella per la stampa
-- ChangeSet: 20260911-12
-- Brief: brief-db-quattro-processi-senza-presidio §4 · §10.1 (D1, D2)
--
-- Elenco test (plan 7):
--  1) ⛔ ERRORE compare, e il motivo lo dice
--  2) ⛔ IN_CORSO da oltre un'ora compare: il worker e' morto a meta'
--  3) ⛔ PENDING da oltre un'ora compare: IL DRENATORE NON STA GIRANDO
--  4) ✅ PENDING appena accodata NON compare: la soglia esiste davvero
--  5) ✅ IN_CORSO appena presa NON compare
--  6) ⚠️ archiviata non compare: qualcuno l'ha gia' guardata
--  7) le sei righe sono in coda: le assenze di 4, 5 e 6 non sono a vuoto
--
-- ────────────────────────────────────────────────────────────────
-- ⭐ E' IL GEMELLO RIGA PER RIGA di dbops/test-vw-coda-lavori-da-guardare.sql,
--   meno un caso: la stampa non ha ANNULLATO (quattro stati contro cinque).
--   Le due code sono simmetriche per decisione, e lo era anche il buco: il
--   presidio ce l'aveva una sola.
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   una riga di coda vuole una FATTURA (FK), e un vincolo univoco ammette UNA
--   riga viva per fattura: le quattro fatture le fa il builder. Prima si cercavano
--   nel database, e da zero i sei test saltavano tutti.
--   ⛔ L'audit trigger nasce da ci_apply e puo' NON ESISTERE: lo si spegne solo
--   se c'e' (pg_trigger), mai con un DDL a secco.
--
-- ⚠️ `data_update` si scrive a mano, indietro nel tempo: la soglia e' una
--   regola sul dato e si prova sul dato. Non si aspetta un'ora.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- ============================================================
-- Fixture: quattro fatture costruite, sei righe di coda
-- ============================================================
CREATE TEMP TABLE _fat (ids bigint[], tipo_id bigint);

DO $fat$
DECLARE
    v_ids bigint[] := '{}';
    v_ba  bigint;
    r     record;
BEGIN
    FOR i IN 1..4 LOOP
        SELECT f.fattura_id, f.billing_account_id INTO STRICT r
          FROM dbops.fn_pgtap_crea_fattura('stampa coda ' || i, 'DRAFT', v_ba) f;
        v_ids := v_ids || r.fattura_id;
        v_ba  := r.billing_account_id;   -- le altre sullo stesso cliente
    END LOOP;

    INSERT INTO _fat (ids, tipo_id)
    SELECT v_ids, s.id FROM config.sorgenti s WHERE s.codice_interno = 'FATTURA';
END
$fat$;

-- ⚠️ L'audit trigger riporterebbe data_update a now(): si spegne nella
--   transazione, e il ROLLBACK lo riaccende. E' l'unico DDL del file.
-- ⛔ SOLO SE ESISTE: quel trigger lo genera ci_apply, e senza automazioni non
--   c'e'. Un DDL a secco farebbe morire il file — e' la regola «niente DDL su un trigger che nasce da ci_apply».
DO $trg$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_trigger
                WHERE tgrelid = 'vendite.fatture_stampa_coda'::regclass
                  AND tgname  = 'trg_fatture_stampa_coda_audit_data_user_upd') THEN
        ALTER TABLE vendite.fatture_stampa_coda
            DISABLE TRIGGER trg_fatture_stampa_coda_audit_data_user_upd;
    END IF;
END
$trg$;

DO $fixture$
DECLARE
    v_ids  bigint[];
    v_tipo bigint;
BEGIN
    SELECT ids, tipo_id INTO v_ids, v_tipo FROM _fat;
    -- ⭐ Ogni riga porta il proprio nome in ultimo_errore (jsonb, chiave pgtap):
    --   le asserzioni
    --   interrogano il presidio per NOME, cosi' le righe vere gia' presenti
    --   non falsano niente.
    INSERT INTO vendite.fatture_stampa_coda
        (sorgente_tipo_id, sorgente_id, ultimo_errore, stato, tentativi, data_update)
    VALUES
        -- 1) si e' arresa (non viva: puo' condividere la fattura con la 2)
        (v_tipo, v_ids[1], '{"pgtap": "errore"}',           'ERRORE',   5, now()),
        -- 2) presa e mai chiusa: il worker e' morto a meta'
        (v_tipo, v_ids[1], '{"pgtap": "in_corso_stantio"}', 'IN_CORSO', 1, now() - interval '3 hours'),
        -- 3) ⛔ mai presa: nessuno sta drenando la coda
        (v_tipo, v_ids[2], '{"pgtap": "pending_vecchio"}',  'PENDING',  0, now() - interval '3 hours'),
        -- 4) appena accodata: e' normale
        (v_tipo, v_ids[3], '{"pgtap": "pending_fresco"}',   'PENDING',  0, now()),
        -- 5) appena presa: sta lavorando
        (v_tipo, v_ids[4], '{"pgtap": "in_corso_fresco"}',  'IN_CORSO', 1, now());
    -- 6) fallita, ma gia' guardata e messa via
    INSERT INTO vendite.fatture_stampa_coda
        (sorgente_tipo_id, sorgente_id, ultimo_errore, stato, tentativi, data_update,
         archiviato, archiviato_il, archiviato_da)
    VALUES
        (v_tipo, v_ids[1], '{"pgtap": "archiviato"}', 'ERRORE', 5, now(), true, now(), 'pgtap');
END
$fixture$;

DO $trg$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_trigger
                WHERE tgrelid = 'vendite.fatture_stampa_coda'::regclass
                  AND tgname  = 'trg_fatture_stampa_coda_audit_data_user_upd') THEN
        ALTER TABLE vendite.fatture_stampa_coda
            ENABLE TRIGGER trg_fatture_stampa_coda_audit_data_user_upd;
    END IF;
END
$trg$;

-- ============================================================
-- 1..3. ⛔ I tre guasti, e i tre motivi
-- ============================================================
SELECT is(
    (SELECT motivo FROM dbops.vw_fatture_stampa_coda_da_guardare
      WHERE ultimo_errore ->> 'pgtap' = 'errore'),
    'fallito: tentativi esauriti',
    '1. la stampa fallita compare, e il motivo lo dice');

SELECT is(
    (SELECT motivo FROM dbops.vw_fatture_stampa_coda_da_guardare
      WHERE ultimo_errore ->> 'pgtap' = 'in_corso_stantio'),
    'preso e mai chiuso: il worker e'' morto a meta''',
    '2. IN_CORSO da oltre un''ora compare: il worker e'' morto a meta'' (e il reaper non e'' passato)');

-- ⭐ Il caso che conta di piu' e si vede di meno.
SELECT is(
    (SELECT motivo FROM dbops.vw_fatture_stampa_coda_da_guardare
      WHERE ultimo_errore ->> 'pgtap' = 'pending_vecchio'),
    'mai preso: il drenatore della stampa non sta girando',
    '3. PENDING da oltre un''ora compare: il drenatore della stampa non sta girando');

-- ============================================================
-- 4..6. ✅ Cio' che NON deve comparire
--   ⚠️ Un'assenza vale solo se la riga in coda c'e': lo dice il 7.
-- ============================================================
SELECT is_empty(
    $$SELECT id FROM dbops.vw_fatture_stampa_coda_da_guardare
       WHERE ultimo_errore ->> 'pgtap' = 'pending_fresco'$$,
    '4. una stampa appena accodata non compare: la soglia esiste davvero');

SELECT is_empty(
    $$SELECT id FROM dbops.vw_fatture_stampa_coda_da_guardare
       WHERE ultimo_errore ->> 'pgtap' = 'in_corso_fresco'$$,
    '5. una stampa appena presa non compare: sta lavorando');

SELECT is_empty(
    $$SELECT id FROM dbops.vw_fatture_stampa_coda_da_guardare
       WHERE ultimo_errore ->> 'pgtap' = 'archiviato'$$,
    '6. una stampa archiviata non compare: qualcuno l''ha gia'' guardata');

-- 7) Le sei righe sono in coda: senza, 4, 5 e 6 sarebbero verdi a vuoto.
SELECT is(
    (SELECT count(*)::int FROM vendite.fatture_stampa_coda
      WHERE ultimo_errore ->> 'pgtap' IN ('errore', 'in_corso_stantio', 'pending_vecchio',
                                          'pending_fresco', 'in_corso_fresco', 'archiviato')),
    6,
    '7. le sei righe costruite sono in coda');

SELECT * FROM finish();

ROLLBACK;
