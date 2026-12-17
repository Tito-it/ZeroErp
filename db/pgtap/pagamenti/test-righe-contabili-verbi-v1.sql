-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: le righe della distinta dai verbi — crea, modifica, abbina, cambia stato,
--       elimina — e le regole della tabella che li accompagnano (nascita, cliente
--       della fattura, capienza del documento, forzatura, lucchetto)
-- ChangeSet: 00_schema/pagamenti/20261214-70 (nascita_ammessa) · -71 (centesimi, motivo) ·
--            20_code/pagamenti/20261214-72 (nascita) · -73 (cliente) · -74 (lucchetti) ·
--            -76 (capienza senza rata) · -79 (building block) · -82 … -86 (i
--            cinque verbi) · -87 (la superficie) · 20_code/script/20261214-80 (le due check)
-- Brief: brief-db-revisione-pagamenti §15 (giro 3)
--
-- ⚠️ Gira come l'applicazione (runner di default): i verbi si provano coi permessi
--   dell'operatore. Cio' che nessun verbo produce (una nascita sbagliata, un cliente
--   diverso) passa dalla fixture dbops.fn_pgtap_scrivi_pagamenti, e a giudicarlo sono i
--   trigger della tabella. I permessi sulla tabella stanno in
--   test-porta-pagamenti-postura-v1; la riga vista dalla sola fattura in
--   test-righe-guard-distinta-vista-dalla-fattura-v1; il legame col fondo che non cambia in
--   vendite/test-fondo-fattura-eseguito.
--
-- Elenco test (plan 46):
--    1) i cinque verbi: SECURITY DEFINER, search_path fissato
--    2) con LETTURA sull'area nessuno dei cinque scrive: E_PERMESSO_NEGATO
--    3) crea senza fattura: nasce DA_ABBINARE, senza cliente
--    4) crea con la fattura: nasce ABBINATA, col cliente della fattura
--    5) il cliente non si riceve: E_CAMPO_NON_AMMESSO
--    6) la rata senza la fattura: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--    7) il motivo senza la forzatura: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--    8) un importo coi millesimi: il vincolo della tabella
--    9) ⭐ senza rata la capienza si chiede sul documento
--   10) ...e il messaggio parla della fattura, coi numeri
--   11) ...confermando entra, e il motivo resta scritto
--   12) correggere un dato che non e' l'importo: la forzatura resta
--   13) ⭐ S-C3: cambiare l'importo senza ridichiarare la forzatura: capienza
--   14) ...con un importo che ci rientra passa, e la forzatura cade
--   15) correggere la destinazione dal verbo dei fatti: E_CAMPO_NON_AMMESSO
--   16) abbina: destinazione, cliente e stato insieme
--   17) ⭐ riabbinare a un'altra fattura rilegge il cliente
--   18) abbina senza fattura: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--   19) ⭐ abbina alla fattura di un'altra azienda: E_FATTURA_NON_TROVATA
--   20) ⭐ B sulla riga di A, coi quattro verbi: E_RIGA_CONTABILE_NON_TROVATA
--   21) ⭐ B crea sulla distinta di A: E_CONTABILE_NON_TROVATA
--   22) chiedere ABBINATA, POSTATA o uno stato che non c'e': chiamata non valida
--   23) sospendi: stato e motivo insieme, la fattura resta
--   24) scarta una sospesa
--   25) elimina: la riga resta, spenta
--   26) una riga eliminata, per i verbi, non c'e'
--   27) sotto la VALIDATA i fatti non si correggono e le righe non si aggiungono
--   28) ...ma abbinare si puo'
--   29) ⭐ Q28: sotto una GENERATA i tre gesti rifiutano: E_RIGA_CONTABILE_DISTINTA_GENERATA
--   30) ...e non si aggiunge ne' si elimina: E_RIGA_CONTABILE_DISTINTA_NON_MANUALE
--   31) la superficie dice lo stesso motivo, e niente dove il gesto si puo' fare
--   32) ⭐ nascita: SOSPESA, SCARTATA, IMPORTATA non sono stati in cui si nasce
--   33) ⭐ il cliente di un'altra fattura: E_RIGA_CONTABILE_CLIENTE_DIVERSO
--   34) ⭐ S-C7: la fattura in bozza cambia cliente, e la registrazione si ferma
--   35) ...sospendere non si ferma sul cliente cambiato
--   36) ...e riabbinando la distinta si registra sul cliente nuovo
--   37) sotto la registrata i tre gesti rifiutano: E_RIGA_CONTABILE_DISTINTA_REGISTRATA
--   38) ⭐ abbinare prende il lucchetto della fattura, fino alla fine della transazione
--   39) i verbi lasciano spente le due GUC di porta
--   40) i verbi delle tre azioni nuove sono nel registro delle azioni di riga
--   41) un motivo di forzatura vuoto vale come non mandato, per creare e per correggere
--   42) ⭐ la rata dai verbi: crea e abbina la scrivono, quella di un'altra fattura si rifiuta
--   43) ⭐ abbina su una rata piena: si ferma, forzando passa, riabbinando la forzatura cade
--   44) ⭐ D-G3-1: «correggi» ha le sue colonne, spente sotto la validata dove si abbina
--   45) ...e li' il motivo di una sospesa si cambia col verbo dello stato
--   46) ⭐ D-G3-2: i fatti di una riga arrivata da un file non si correggono (presidio: una
--       AUTOMATICA non nasce finche' non c'e' l'import, quindi si giudica la testata)
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- Due aziende, ciascuna col suo operatore.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: B costruisce la sua fattura, poi si passa ad A.
DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'pagamenti', 'TUTTO');
END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(46);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cat AS
SELECT (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                               AS valuta_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1)   AS centro_id;

CREATE TEMP TABLE tmp_clienti AS
SELECT 'CB'::text AS et, c.billing_account_id, c.utility_id
  FROM dbops.fn_pgtap_crea_cliente_ba('righe dai verbi B') c;

CREATE TEMP TABLE tmp_fatture (et text, id bigint);

CREATE OR REPLACE FUNCTION pg_temp.fattura(p_et text, p_lato text, p_cliente text, p_totale numeric)
RETURNS void LANGUAGE sql AS $f$
  WITH ins AS (
    INSERT INTO vendite.fatture (
        registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
        tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
    SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(),
           m.soggetto_ruolo_id, c.billing_account_id, k.tipo_doc_fiscale_id, k.valuta_id,
           c.utility_id, p_totale, jsonb_build_object('test_scope', 'pgtap_righe_contabili_verbi')
      FROM _mondi m, tmp_clienti c, tmp_cat k
     WHERE m.lato = p_lato AND c.et = p_cliente
    RETURNING id
  )
  INSERT INTO tmp_fatture SELECT p_et, id FROM ins;
$f$;

DO $fx$ BEGIN PERFORM pg_temp.fattura('FB', 'B', 'CB', 100.00); END $fx$;

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'registra_distinta');
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'TUTTO');
END $ctx$;

-- Due clienti di A. F1 e F3 del primo, F2 del secondo; F1 ha due rate.
INSERT INTO tmp_clienti
SELECT 'C1', c.billing_account_id, c.utility_id FROM dbops.fn_pgtap_crea_cliente_ba('righe dai verbi A1') c;
INSERT INTO tmp_clienti
SELECT 'C2', c.billing_account_id, c.utility_id FROM dbops.fn_pgtap_crea_cliente_ba('righe dai verbi A2') c;

DO $fx$ BEGIN
  PERFORM pg_temp.fattura('F1', 'A', 'C1', 100.00);
  PERFORM pg_temp.fattura('F2', 'A', 'C2', 500.00);
  PERFORM pg_temp.fattura('F3', 'A', 'C1',  80.00);
END $fx$;

CREATE TEMP TABLE tmp_rate AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT (SELECT id FROM tmp_fatture WHERE et = 'F1'), v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('test_scope', 'pgtap_righe_contabili_verbi')
    FROM (VALUES (1, 60.00), (2, 40.00)) v(n, importo)
  RETURNING id, numero_rata
)
SELECT * FROM ins;

-- D: la distinta di lavoro. DR: quella che si registra. DG: una prodotta dal sistema.
-- In giorni diversi: aprire di nuovo lo stesso giorno riusa la bozza che c'e'.
CREATE TEMP TABLE tmp_distinte AS
SELECT 'D'::text AS et, pagamenti.fn_apri_distinta((SELECT centro_id FROM tmp_cat), script.fn_data_operativa()) AS id;
INSERT INTO tmp_distinte
SELECT 'DR', pagamenti.fn_apri_distinta((SELECT centro_id FROM tmp_cat), script.fn_data_operativa() + 1);
INSERT INTO tmp_distinte
SELECT 'DG', dbops.fn_pgtap_apri_distinta(
               p_centro_riscossione_id => (SELECT centro_id FROM tmp_cat),
               p_data_contabile        => script.fn_data_operativa() + 4,
               p_meta                  => jsonb_build_object('test_scope', 'pgtap_righe_contabili_verbi'));

CREATE TEMP TABLE tmp_righe (et text, id bigint);

CREATE OR REPLACE FUNCTION pg_temp.f(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT id FROM tmp_fatture WHERE et = p_et; $f$;
CREATE OR REPLACE FUNCTION pg_temp.d(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT id FROM tmp_distinte WHERE et = p_et; $f$;
CREATE OR REPLACE FUNCTION pg_temp.r(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT id FROM tmp_righe WHERE et = p_et; $f$;
CREATE OR REPLACE FUNCTION pg_temp.cliente(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT billing_account_id FROM tmp_clienti WHERE et = p_et; $f$;

-- Le istruzioni da provare.
CREATE OR REPLACE FUNCTION pg_temp.crea(p_distinta text, p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_crea_riga_contabile(%s, %L::jsonb)', pg_temp.d(p_distinta), p_dati); $f$;
CREATE OR REPLACE FUNCTION pg_temp.modifica(p_riga text, p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_modifica_riga_contabile(%s, %L::jsonb)', pg_temp.r(p_riga), p_dati); $f$;
CREATE OR REPLACE FUNCTION pg_temp.abbina(p_riga text, p_fattura text) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_abbina_riga_contabile(%s, %L::bigint)', pg_temp.r(p_riga), pg_temp.f(p_fattura)); $f$;
CREATE OR REPLACE FUNCTION pg_temp.stato(p_riga text, p_stato text) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_cambia_stato_riga_contabile(%s, %L)', pg_temp.r(p_riga), p_stato); $f$;
CREATE OR REPLACE FUNCTION pg_temp.elimina(p_riga text) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_elimina_riga_contabile(%s)', pg_temp.r(p_riga)); $f$;

-- Gli esiti di piu' istruzioni, nell'ordine in cui si danno.
CREATE OR REPLACE FUNCTION pg_temp.esiti(VARIADIC p_sql text[]) RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(DISTINCT COALESCE(dbops.fn_pgtap_codice_errore(x.s), 'PASSA'), ',') FROM unnest(p_sql) x(s); $f$;

-- La riga in una frase: stato, fattura e cliente per etichetta, forzatura, motivo.
CREATE OR REPLACE FUNCTION pg_temp.riga(p_et text) RETURNS text LANGUAGE sql AS $f$
  SELECT concat_ws('|', s.codice_interno,
                   COALESCE((SELECT f.et FROM tmp_fatture f WHERE f.id = cr.fattura_id), '-'),
                   COALESCE((SELECT c.et FROM tmp_clienti c WHERE c.billing_account_id = cr.billing_account_id), '-'),
                   cr.importo::numeric(18,2), CASE WHEN cr.forzata THEN 'forzata' ELSE 'no' END,
                   COALESCE(cr.motivo_forzatura, '-'))
    FROM pagamenti.vendite_contabili_righe cr
    JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = cr.stato_id
   WHERE cr.id = pg_temp.r(p_et); $f$;

-- ============================================================
-- 1-2 La forma e il permesso
-- ============================================================
SELECT is(
  (SELECT count(*)::integer FROM pg_catalog.pg_proc p
    WHERE p.oid IN ('pagamenti.fn_crea_riga_contabile'::regproc,
                    'pagamenti.fn_modifica_riga_contabile'::regproc,
                    'pagamenti.fn_abbina_riga_contabile'::regproc,
                    'pagamenti.fn_cambia_stato_riga_contabile'::regproc,
                    'pagamenti.fn_elimina_riga_contabile'::regproc)
      AND p.prosecdef
      AND EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%')),
  5,
  '1) i cinque verbi: SECURITY DEFINER, search_path fissato');

-- La riga su cui si lavora, creata col permesso.
INSERT INTO tmp_righe
SELECT 'R1', pagamenti.fn_crea_riga_contabile(pg_temp.d('D'), '{"importo": 30.00, "riferimento_ente": "PGTAP_R1"}'::jsonb);

DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'LETTURA');
END $lv$;
SELECT is(
  pg_temp.esiti(pg_temp.crea('D', '{"importo": 1.00}'), pg_temp.modifica('R1', '{"importo": 1.00}'),
                pg_temp.abbina('R1', 'F1'), pg_temp.stato('R1', 'SOSPESA'), pg_temp.elimina('R1')),
  'E_PERMESSO_NEGATO',
  '2) con LETTURA sull''area nessuno dei cinque scrive');
DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'TUTTO');
END $lv$;

-- ============================================================
-- 3-11 Creare, e la capienza del documento
-- ============================================================
SELECT is(pg_temp.riga('R1'), 'DA_ABBINARE|-|-|30.00|no|-',
  '3) senza fattura la riga nasce da abbinare');

INSERT INTO tmp_righe
SELECT 'R2', pagamenti.fn_crea_riga_contabile(pg_temp.d('D'),
                 jsonb_build_object('importo', 70.00, 'fattura_id', pg_temp.f('F1')));
SELECT is(pg_temp.riga('R2'), 'ABBINATA|F1|C1|70.00|no|-',
  '4) con la fattura nasce abbinata, col cliente della fattura');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D',
            jsonb_build_object('importo', 1.00, 'fattura_id', pg_temp.f('F1'), 'billing_account_id', pg_temp.cliente('C2')))),
  'E_CAMPO_NON_AMMESSO',
  '5) il cliente non si riceve: e'' quello della fattura');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D',
            jsonb_build_object('importo', 1.00, 'scadenza_id', (SELECT id FROM tmp_rate WHERE numero_rata = 1)))),
  'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '6) la rata senza la fattura non ha senso');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D',
            jsonb_build_object('importo', 1.00, 'fattura_id', pg_temp.f('F1'), 'motivo_forzatura', 'perche'' si'''))),
  'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '7) un motivo senza la forzatura spiega un gesto mai fatto');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D', '{"importo": 10.005}')),
  'chk_vendite_contabili_righe_importo_centesimi',
  '8) un importo coi millesimi non e'' denaro: lo dice il vincolo');

-- Su F1 (100) sono gia' dichiarati 70: 50 non ci rientrano, e la riga non nomina una rata.
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D',
            jsonb_build_object('importo', 50.00, 'fattura_id', pg_temp.f('F1')))),
  'E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
  '9) senza rata la capienza si chiede sul documento');

SELECT throws_like(pg_temp.crea('D', jsonb_build_object('importo', 50.00, 'fattura_id', pg_temp.f('F1'))),
  'Sulla fattura % restano 30.00 da regolare: un importo di 50.00 non ci rientra.',
  '10) ...e il messaggio parla della fattura, coi numeri');

INSERT INTO tmp_righe
SELECT 'R3', pagamenti.fn_crea_riga_contabile(pg_temp.d('D'),
                 jsonb_build_object('importo', 50.00, 'fattura_id', pg_temp.f('F1'),
                                    'forzata', true, 'motivo_forzatura', 'ha pagato due volte'));
SELECT is(pg_temp.riga('R3'), 'ABBINATA|F1|C1|50.00|forzata|ha pagato due volte',
  '11) confermando entra, e il motivo resta scritto');

-- ============================================================
-- 12-15 Correggere i fatti, e la forzatura che vale una volta
-- ============================================================
DO $m$ BEGIN PERFORM pagamenti.fn_modifica_riga_contabile(pg_temp.r('R3'), '{"riferimento_ente": "PGTAP_R3"}'); END $m$;
SELECT is(pg_temp.riga('R3'), 'ABBINATA|F1|C1|50.00|forzata|ha pagato due volte',
  '12) correggere un dato che non e'' l''importo lascia la forzatura');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica('R3', '{"importo": 5000.00}')),
  'E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
  '13) una riga gia'' forzata non accetta un importo qualunque: la forzatura valeva per quello di prima');

DO $m$ BEGIN PERFORM pagamenti.fn_modifica_riga_contabile(pg_temp.r('R3'), '{"importo": 30.00}'); END $m$;
SELECT is(pg_temp.riga('R3'), 'ABBINATA|F1|C1|30.00|no|-',
  '14) un importo che ci rientra passa, e la forzatura cade col suo motivo');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica('R3', jsonb_build_object('fattura_id', pg_temp.f('F2')))),
  'E_CAMPO_NON_AMMESSO',
  '15) la destinazione non si corregge fra i fatti: si abbina');

-- ============================================================
-- 16-21 Abbinare, e il perimetro
-- ============================================================
DO $a$ BEGIN PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('R1'), pg_temp.f('F3')); END $a$;
SELECT is(pg_temp.riga('R1'), 'ABBINATA|F3|C1|30.00|no|-',
  '16) abbina: destinazione, cliente e stato in una scrittura');

DO $a$ BEGIN PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('R1'), pg_temp.f('F2')); END $a$;
SELECT is(pg_temp.riga('R1'), 'ABBINATA|F2|C2|30.00|no|-',
  '17) riabbinare a un''altra fattura rilegge il cliente');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.abbina('R1', 'NESSUNA')), 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '18) abbinare senza dire a quale fattura: chiamata non valida');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.abbina('R1', 'FB')), 'E_FATTURA_NON_TROVATA',
  '19) la fattura di un''altra azienda, per A, non esiste');

DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctxb$;
SELECT is(
  pg_temp.esiti(pg_temp.modifica('R1', '{"importo": 1.00}'), pg_temp.abbina('R1', 'FB'),
                pg_temp.stato('R1', 'SOSPESA'), pg_temp.elimina('R1')),
  'E_RIGA_CONTABILE_NON_TROVATA',
  '20) la riga di A, per B, non esiste: i quattro verbi rispondono uguale');
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea('D', '{"importo": 1.00}')), 'E_CONTABILE_NON_TROVATA',
  '21) ...e nemmeno la distinta');
DO $ctxa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctxa$;

-- ============================================================
-- 22-26 Le altre decisioni, ed eliminare
-- ============================================================
SELECT is(
  pg_temp.esiti(pg_temp.stato('R1', 'ABBINATA'), pg_temp.stato('R1', 'POSTATA'), pg_temp.stato('R1', 'NON_ESISTE')),
  'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '22) si abbina col suo verbo, e gli stati col movimento li scrive la registrazione');

DO $s$ BEGIN PERFORM pagamenti.fn_cambia_stato_riga_contabile(pg_temp.r('R1'), 'SOSPESA', 'da capire'); END $s$;
SELECT is(
  pg_temp.riga('R1') || '|' || (SELECT motivo_sospeso FROM pagamenti.vendite_contabili_righe WHERE id = pg_temp.r('R1')),
  'SOSPESA|F2|C2|30.00|no|-|da capire',
  '23) sospendi: stato e motivo insieme, e la fattura resta come proposta');

DO $s$ BEGIN PERFORM pagamenti.fn_cambia_stato_riga_contabile(pg_temp.r('R1'), 'SCARTATA', 'non nostro'); END $s$;
SELECT is(split_part(pg_temp.riga('R1'), '|', 1), 'SCARTATA', '24) una sospesa si scarta');

DO $e$ BEGIN PERFORM pagamenti.fn_elimina_riga_contabile(pg_temp.r('R3')); END $e$;
SELECT is((SELECT attivo FROM pagamenti.vendite_contabili_righe WHERE id = pg_temp.r('R3')), false,
  '25) elimina: la riga resta, spenta');

SELECT is(
  pg_temp.esiti(pg_temp.modifica('R3', '{"importo": 1.00}'), pg_temp.abbina('R3', 'F1'),
                pg_temp.stato('R3', 'SOSPESA'), pg_temp.elimina('R3')),
  'E_RIGA_CONTABILE_NON_TROVATA',
  '26) una riga eliminata, per i verbi, non c''e''');

-- ============================================================
-- 27-28 Sotto la validata
-- ============================================================
DO $v$ BEGIN PERFORM pagamenti.fn_cambia_stato_distinta(pg_temp.d('D'), 'VALIDATA'); END $v$;
SELECT is(
  pg_temp.esiti(pg_temp.modifica('R2', '{"importo": 1.00}'), pg_temp.crea('D', '{"importo": 1.00}'),
                pg_temp.elimina('R2')),
  'E_RIGA_CONTABILE_DISTINTA_VALIDATA',
  '27) sotto la validata i fatti sono fermi: non si correggono, non si aggiungono, non si eliminano');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.abbina('R2', 'F2')), NULL::text,
  '28) ...ma abbinare si puo'': e'' una decisione, non un cambio del contenuto');

-- ============================================================
-- 29-31 La distinta prodotta dal sistema
-- ============================================================
INSERT INTO tmp_righe
SELECT 'RG', (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
                'contabile_id', pg_temp.d('DG'), 'importo', 20.00,
                'fattura_id', pg_temp.f('F2'), 'billing_account_id', pg_temp.cliente('C2'),
                'stato_id', (SELECT id FROM pagamenti.vendite_contabili_righe_stati WHERE codice_interno = 'ABBINATA')))
              ->> 'id')::bigint;

SELECT is(
  pg_temp.esiti(pg_temp.modifica('RG', '{"riferimento_ente": "x"}'), pg_temp.abbina('RG', 'F3'),
                pg_temp.stato('RG', 'SOSPESA')),
  'E_RIGA_CONTABILE_DISTINTA_GENERATA',
  '29) la riga di una distinta prodotta dal sistema dice cio'' che dice il suo atto: non si lavora a mano');

SELECT is(
  pg_temp.esiti(pg_temp.crea('DG', '{"importo": 1.00}'), pg_temp.elimina('RG')),
  'E_RIGA_CONTABILE_DISTINTA_NON_MANUALE',
  '30) ...e non vi si aggiunge ne'' si elimina');

SELECT is(
  (SELECT string_agg(t.et || '=' || COALESCE(v.lavorazione_blocco_reason, '-'), ',' ORDER BY t.et)
     FROM pagamenti.vw_vendite_contabili_righe_azioni v
     JOIN tmp_righe t ON t.id = v.contabile_riga_id
    WHERE t.et IN ('R2', 'R3', 'RG')),
  'R2=-,R3=NON_ATTIVA,RG=DISTINTA_GENERATA',
  '31) la superficie dice il motivo che il verbo solleverebbe, e niente dove il gesto si puo'' fare');

-- ============================================================
-- 32-33 Le regole della tabella (dalla fixture: nessun verbo le produce)
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.nasce(p_stato text, p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, %L::jsonb)$q$,
                p_dati || jsonb_build_object('contabile_id', pg_temp.d('DR'), 'importo', 1.00,
                    'motivo_sospeso', 'x',
                    'stato_id', (SELECT id FROM pagamenti.vendite_contabili_righe_stati WHERE codice_interno = p_stato))); $f$;

SELECT is(
  pg_temp.esiti(pg_temp.nasce('SOSPESA', '{}'), pg_temp.nasce('SCARTATA', '{}'), pg_temp.nasce('IMPORTATA', '{}')),
  'E_RIGA_CONTABILE_NASCITA_NON_AMMESSA',
  '32) una riga nasce da abbinare o abbinata: gli altri stati si raggiungono lavorandola');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.nasce('ABBINATA',
      jsonb_build_object('fattura_id', pg_temp.f('F2'), 'billing_account_id', pg_temp.cliente('C1')))),
  'E_RIGA_CONTABILE_CLIENTE_DIVERSO',
  '33) il cliente di una riga e'' quello della sua fattura');

-- ============================================================
-- 34-37 S-C7: la fattura in bozza cambia cliente dopo l'abbinamento
-- ============================================================
INSERT INTO tmp_righe
SELECT 'RR', pagamenti.fn_crea_riga_contabile(pg_temp.d('DR'),
                 jsonb_build_object('importo', 80.00, 'fattura_id', pg_temp.f('F3')));
INSERT INTO tmp_righe
SELECT 'RS', pagamenti.fn_crea_riga_contabile(pg_temp.d('DR'),
                 jsonb_build_object('importo', 5.00, 'fattura_id', pg_temp.f('F3'), 'forzata', true));

UPDATE vendite.fatture SET billing_account_id = pg_temp.cliente('C2') WHERE id = pg_temp.f('F3');
DO $v$ BEGIN PERFORM pagamenti.fn_cambia_stato_distinta(pg_temp.d('DR'), 'VALIDATA'); END $v$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT * FROM dbops.fn_pgtap_registra_distinta(%s)', pg_temp.d('DR'))),
  'E_RIGA_CONTABILE_CLIENTE_DIVERSO',
  '34) la registrazione si ferma, invece di scrivere il denaro sul cliente di prima');

DO $s$ BEGIN PERFORM pagamenti.fn_cambia_stato_riga_contabile(pg_temp.r('RS'), 'SOSPESA', 'cliente cambiato'); END $s$;
SELECT is(pg_temp.riga('RS'), 'SOSPESA|F3|C2|5.00|no|-',
  '35) sospendere non si ferma: il cliente si rilegge dalla fattura, e la forzatura cade');

DO $a$ BEGIN PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('RR'), pg_temp.f('F3')); END $a$;
CREATE TEMP TABLE tmp_registrazione AS
SELECT * FROM dbops.fn_pgtap_registra_distinta(pg_temp.d('DR'));
SELECT is(pg_temp.riga('RR'), 'POSTATA|F3|C2|80.00|no|-',
  '36) riabbinata, la riga si registra sul cliente nuovo');

SELECT is(
  pg_temp.esiti(pg_temp.modifica('RR', '{"importo": 1.00}'), pg_temp.abbina('RR', 'F2'), pg_temp.stato('RR', 'SOSPESA')),
  'E_RIGA_CONTABILE_DISTINTA_REGISTRATA',
  '37) sotto la registrata la riga ha il suo esito: si ripensa');

-- ============================================================
-- 38-40 Il lucchetto, le porte, il registro
-- ============================================================
SELECT is(
  (SELECT count(*)::integer FROM pg_catalog.pg_locks l
    WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted AND l.objsubid = 2
      AND l.classid::bigint = (hashtext('pagamenti.capienza.fattura')::bigint & 4294967295)
      AND l.objid::bigint   = (hashtext(pg_temp.f('F3')::text)::bigint & 4294967295)),
  1,
  '38) chi abbina tiene il lucchetto della fattura fino alla fine della transazione');

DO $g$ BEGIN
  PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', 'on', true);
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', 'on', true);
  PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('R2'), pg_temp.f('F2'));
END $g$;
SELECT is(
  current_setting('zeroerp.allow_contabile_riga_delete_override', true) || '|'
  || current_setting('zeroerp.maintenance_reset_lotto_draft', true),
  '|',
  '39) un verbo spegne le porte «GUC piu'' proprietario»: chi le accende prima non passa da qui');

SELECT is(
  (SELECT string_agg(a.codice_interno, ',' ORDER BY a.codice_interno)
     FROM config.azioni_riga a
    WHERE a.superficie = 'pagamenti.vw_vendite_contabili_righe_azioni'
      AND a.fn_check IN ('script.fn_check_riga_contabile_lavorabile',
                         'script.fn_check_riga_contabile_modificabile')
      AND a.attivo IS TRUE
      AND to_regproc(a.verbo) IS NOT NULL),
  'ABBINA_RIGA_CONTABILE,CAMBIA_STATO_RIGA_CONTABILE,MODIFICA_RIGA_CONTABILE',
  '40) le tre azioni sono nel registro, coi loro verbi');

-- ============================================================
-- 41-43 Il motivo vuoto, e la rata dai verbi
-- ============================================================
-- Una distinta e una fattura a due rate (60 e 40) tutte loro.
INSERT INTO tmp_distinte
SELECT 'DV', pagamenti.fn_apri_distinta((SELECT centro_id FROM tmp_cat), script.fn_data_operativa() + 2);
DO $fx$ BEGIN PERFORM pg_temp.fattura('F4', 'A', 'C1', 100.00); END $fx$;
CREATE TEMP TABLE tmp_rate_f4 AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT pg_temp.f('F4'), v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('test_scope', 'pgtap_righe_contabili_verbi')
    FROM (VALUES (1, 60.00), (2, 40.00)) v(n, importo)
  RETURNING id, numero_rata
)
SELECT * FROM ins;

INSERT INTO tmp_righe
SELECT 'RV', pagamenti.fn_crea_riga_contabile(pg_temp.d('DV'),
                 jsonb_build_object('importo', 60.00, 'fattura_id', pg_temp.f('F4'),
                                    'scadenza_id', (SELECT id FROM tmp_rate_f4 WHERE numero_rata = 1)));
INSERT INTO tmp_righe
SELECT 'RW', pagamenti.fn_crea_riga_contabile(pg_temp.d('DV'), '{"importo": 40.00}'::jsonb);

SELECT is(
  pg_temp.esiti(pg_temp.crea('DV', '{"importo": 1.00, "motivo_forzatura": " "}'),
                pg_temp.modifica('RV', '{"riferimento_ente": "PGTAP_RV", "motivo_forzatura": ""}')),
  'PASSA',
  '41) un motivo di forzatura vuoto vale come non mandato: non chiede la forzatura');

DO $a$ BEGIN
  PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('RW'), pg_temp.f('F4'),
                                             (SELECT id FROM tmp_rate_f4 WHERE numero_rata = 2));
END $a$;
SELECT is(
  (SELECT string_agg(t.et || '=' || q.numero_rata, ',' ORDER BY t.et)
     FROM tmp_righe t
     JOIN pagamenti.vendite_contabili_righe cr ON cr.id = t.id
     JOIN tmp_rate_f4 q ON q.id = cr.scadenza_id
    WHERE t.et IN ('RV', 'RW'))
  || '|' || dbops.fn_pgtap_codice_errore(format('SELECT pagamenti.fn_abbina_riga_contabile(%s, %s, %s)',
              pg_temp.r('RW'), pg_temp.f('F4'), (SELECT id FROM tmp_rate WHERE numero_rata = 1))),
  'RV=1,RW=2|E_RIGA_CONTABILE_RATA_INCOERENTE',
  '42) crea e abbina scrivono la rata, e quella di un''altra fattura si rifiuta');

-- La rata 1 e' piena (60 di RV): i 40 di RW non ci rientrano.
CREATE TEMP TABLE tmp_forzatura AS
SELECT 1 AS passo, dbops.fn_pgtap_codice_errore(format('SELECT pagamenti.fn_abbina_riga_contabile(%s, %s, %s)',
                     pg_temp.r('RW'), pg_temp.f('F4'), (SELECT id FROM tmp_rate_f4 WHERE numero_rata = 1))) AS esito;
DO $a$ BEGIN
  PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('RW'), pg_temp.f('F4'),
            (SELECT id FROM tmp_rate_f4 WHERE numero_rata = 1), true, 'pagata due volte');
END $a$;
INSERT INTO tmp_forzatura SELECT 2, pg_temp.riga('RW');
DO $a$ BEGIN
  PERFORM pagamenti.fn_abbina_riga_contabile(pg_temp.r('RW'), pg_temp.f('F4'),
            (SELECT id FROM tmp_rate_f4 WHERE numero_rata = 2));
END $a$;
INSERT INTO tmp_forzatura SELECT 3, pg_temp.riga('RW');
SELECT is(
  (SELECT array_agg(esito ORDER BY passo) FROM tmp_forzatura),
  ARRAY['E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
        'ABBINATA|F4|C1|40.00|forzata|pagata due volte',
        'ABBINATA|F4|C1|40.00|no|-'],
  '43) la forzatura vale per l''abbinamento che la dichiara: riabbinando altrove cade');

-- ============================================================
-- 44-46 Correggere i fatti chiede di piu' che decidere (D e' ancora validata)
-- ============================================================
SELECT is(
  (SELECT string_agg(t.et || '=' || COALESCE(v.modifica_blocco_reason_key, '-'), ',' ORDER BY t.et)
     FROM pagamenti.vw_vendite_contabili_righe_azioni v
     JOIN tmp_righe t ON t.id = v.contabile_riga_id
    WHERE t.et IN ('R2', 'R3', 'RG')),
  'R2=pagamenti.righe.modifica_reason.distinta_validata,'
  || 'R3=pagamenti.righe.lavora_reason.non_attiva,'
  || 'RG=pagamenti.righe.lavora_reason.distinta_generata',
  '44) «correggi» e'' spento sotto la validata, dove abbinare resta acceso');

-- R1 e' SCARTATA sotto la validata D: i fatti sono fermi, il motivo no.
DO $s$ BEGIN PERFORM pagamenti.fn_cambia_stato_riga_contabile(pg_temp.r('R1'), 'SCARTATA', 'motivo corretto'); END $s$;
SELECT is(
  (SELECT motivo_sospeso FROM pagamenti.vendite_contabili_righe WHERE id = pg_temp.r('R1')),
  'motivo corretto',
  '45) il motivo e'' di una decisione: si cambia anche sotto la validata, col verbo dello stato');

-- La check della modifica chiede alla sede del predicato, e quella dice no a un file.
SELECT is(
  (SELECT script.fn_check_riga_contabile_eliminabile_su_distinta(
            jsonb_populate_record(c, '{"origine": "AUTOMATICA"}'::jsonb)) -> 0 ->> 'codice'
     FROM pagamenti.vendite_contabili c WHERE c.id = pg_temp.d('D'))
  || '|' || (position('script.fn_check_riga_contabile_eliminabile_su_distinta(' IN
              pg_get_functiondef('script.fn_check_riga_contabile_modificabile(bigint)'::regprocedure)) > 0)::text,
  'E_RIGA_CONTABILE_DISTINTA_NON_MANUALE|true',
  '46) i fatti di una riga arrivata da un file restano quelli del file');

SELECT * FROM finish();
ROLLBACK;
