-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test monta un trigger su vendite.listini_versioni per tenere fermo lo stato, e l'applicazione trigger non ne crea
--
-- Test: dbops.fn_pgtap_porta_a_stato — lo stato raggiunto e' quello chiesto
-- Riferimento: brief-db-revisione-dbops D70 (giro 8, blocco 8a); changeSet
--   20261108-42; 20261224-83 (l'azione si concede solo a chi non ce l'ha:
--   brief-db-fattura-numerata-non-inviata §13.7 B).
-- ⚠️ Caso cambiato (brief-db-listino-versione-chiusa-dalle-date, giro 1b): i test
--   1 e 2 usavano la chiusura delle versioni di listino scadute, ritirata.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - la fixture restituisce lo stato raggiunto, e lo stato raggiunto e'
--     sempre quello chiesto: un verbo che non porta dove deve e' un errore
--     del test, e solleva nominando lo stato rimasto;
--   - il caso che lo produce, costruito: un trigger del test tiene ferma la
--     colonna di stato della versione di listino, quindi il verbo finisce
--     senza errori e lo stato non cambia;
--   - tolto il trigger, la stessa chiamata arriva ad ATTIVA;
--   - una testata gia' nello stato chiesto torna quello stato, senza passi;
--   - uno stato che il vocabolario non ha e' un errore del test.
--
-- Elenco test (plan 6):
--   1) versione in BOZZA con lo stato tenuto fermo, chiesta ATTIVA: solleva,
--      rimasta BOZZA
--   2) senza il trigger, chiesta ATTIVA: ATTIVA
--   3) versione ATTIVA chiesta ATTIVA: ATTIVA, senza passi
--   4) chiesta CHIUSA: la versione di listino non ha quello stato, solleva
--   5) l'operatore senza l'azione del passaggio la riceve, e il documento passa
--   6) il SUPER_ADMIN ce l'ha gia': il documento passa e non gli si scrive niente
-- ------------------------------------------------------------

BEGIN;
-- Contesto applicativo (preambolo, guardrail_pgtap_preambolo): il builder del
-- mondo lo riapre poi sul suo operatore.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- ============================================================
-- FIXTURE — il mondo apre anche il contesto applicativo
-- ============================================================
CREATE TEMP TABLE tmp_pas_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('porta a stato');

-- Una versione in BOZZA, con la riga d'appoggio del builder: si puo' attivare.
CREATE TEMP TABLE tmp_pas_bozza AS
SELECT * FROM dbops.fn_pgtap_crea_listino(
    (SELECT utility_id FROM tmp_pas_mondo), 'porta a stato', p_in_bozza => true);

-- Scopo: rimettere lo stato di prima. Il nome del trigger viene dopo i guard:
--   i controlli passano tutti, e la riga resta com'era.
CREATE FUNCTION pg_temp.trgfn_stato_fermo() RETURNS trigger LANGUAGE plpgsql AS $fx$
BEGIN
    NEW.stato_doc_listino_versione_id := OLD.stato_doc_listino_versione_id;
    RETURN NEW;
END $fx$;

CREATE TRIGGER trg_zz_pgtap_stato_fermo
    BEFORE UPDATE ON vendite.listini_versioni
    FOR EACH ROW EXECUTE FUNCTION pg_temp.trgfn_stato_fermo();

-- ============================================================
-- 1..4
-- ============================================================
SELECT throws_like(
    $$SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni',
           (SELECT listino_versione_id FROM tmp_pas_bozza), 'ATTIVA')$$,
    'fn_pgtap_porta_a_stato: %chiesta in ATTIVA, e'' rimasta in BOZZA%',
    '1) il verbo finisce senza errori e lo stato non cambia: la fixture lo dice');

DROP TRIGGER trg_zz_pgtap_stato_fermo ON vendite.listini_versioni;

SELECT is(
    dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni',
        (SELECT listino_versione_id FROM tmp_pas_bozza), 'ATTIVA'),
    'ATTIVA',
    '2) la stessa chiamata senza il trigger: arriva ad ATTIVA');

SELECT is(
    dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni',
        (SELECT listino_versione_id FROM tmp_pas_bozza), 'ATTIVA'),
    'ATTIVA',
    '3) versione gia'' ATTIVA chiesta ATTIVA: torna ATTIVA, senza passi');

SELECT throws_like(
    $$SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni',
           (SELECT listino_versione_id FROM tmp_pas_bozza), 'CHIUSA')$$,
    'fn_pgtap_porta_a_stato: nessuno stato attivo con codice_interno = CHIUSA%',
    '4) chiesta CHIUSA: la versione di listino non ha quello stato');

-- ============================================================
-- 5-6) L'azione del passaggio: concessa solo a chi non ce l'ha
-- ============================================================
-- Due preventivi in bozza con la loro riga, dell'operatore del mondo.
CREATE TEMP TABLE tmp_pas_prev AS
SELECT v.n, (SELECT p.preventivo_id
               FROM dbops.fn_pgtap_crea_preventivo_con_righe('porta a stato ' || v.n, 'DRAFT') p LIMIT 1) AS id
  FROM (VALUES (5), (6)) v(n);

-- Quante eccezioni su emetti_preventivo ha chi agisce.
CREATE FUNCTION pg_temp.eccezioni() RETURNS bigint LANGUAGE sql STABLE AS $fx$
    SELECT count(*)
      FROM config.user_override_azioni o
      JOIN config.azioni_processo a ON a.id = o.azione_id
     WHERE o.auth_user_id = current_setting('app.current_user_id')::integer
       AND a.permission_codename = 'emetti_preventivo'
$fx$;

CREATE TEMP TABLE tmp_pas_esito (n integer, prima bigint, stato text, dopo bigint);
INSERT INTO tmp_pas_esito SELECT 5, pg_temp.eccezioni();
UPDATE tmp_pas_esito SET stato = dbops.fn_pgtap_porta_a_stato('vendite.preventivi',
    (SELECT id FROM tmp_pas_prev WHERE n = 5), 'EMESSO') WHERE n = 5;
UPDATE tmp_pas_esito SET dopo = pg_temp.eccezioni() WHERE n = 5;

SELECT is((SELECT prima || '/' || stato || '/' || dopo FROM tmp_pas_esito WHERE n = 5), '0/EMESSO/1',
    '5) l''operatore senza emetti_preventivo riceve l''azione, e il preventivo si emette');

DO $sa$ BEGIN PERFORM dbops.fn_pgtap_entra_come_super_admin('porta a stato'); END $sa$;

INSERT INTO tmp_pas_esito SELECT 6, pg_temp.eccezioni();
UPDATE tmp_pas_esito SET stato = dbops.fn_pgtap_porta_a_stato('vendite.preventivi',
    (SELECT id FROM tmp_pas_prev WHERE n = 6), 'EMESSO') WHERE n = 6;
UPDATE tmp_pas_esito SET dopo = pg_temp.eccezioni() WHERE n = 6;

SELECT is((SELECT prima || '/' || stato || '/' || dopo FROM tmp_pas_esito WHERE n = 6), '0/EMESSO/0',
    '6) il SUPER_ADMIN ha gia'' l''azione: il preventivo si emette e non gli si scrive nessuna eccezione');

SELECT * FROM finish();
ROLLBACK;
