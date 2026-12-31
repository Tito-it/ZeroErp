-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: due letture dell'area clienti: «I miei ordini» per periodo, e il PDF di
--   un ordine e di una fattura.
-- Oggetti: shop.fn_ordini (p_dal, p_al); shop.fn_ordine_pdf, shop.fn_fattura_pdf
--   (da shop.fn_stampa_scaricabile); shop.fn_ordine (pdf_disponibile,
--   pdf_motivo_key, da shop.fn_ordine_componi).
-- ChangeSet: 20_code/shop/20261230-11, 20261230-12; 20_code/dbops/20261230-14.
-- Brief: brief-negozio-area-clienti §9 (R-13, R-14), §16.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio; gli ordini li scrive l'operatore sul conto
-- del cliente (il cliente legge anche quelli), con tre date: 40 giorni fa,
-- 10 giorni fa, oggi. Un secondo negozio da' l'ordine e la fattura di un altro.
-- ⭐ Le stampe le fa nascere dbops.fn_pgtap_crea_stampa, col suo PDF principale
--   e col tipo che il caso chiede: la lettura sceglie per tipo, e la fixture
--   senza tipo a una fattura darebbe il primo del vocabolario.
--   L'evento SUPERATO e il tentativo SDI li scrive il test: qui si prova chi li
--   LEGGE; la regola e' di script.fn_motivo_stampa_non_spedibile, provata in
--   documenti/test-stampa-non-spedibile-v1.
--
-- Elenco test (plan 25):
--   Il periodo
--    1) senza date: i tre ordini, e il totale e' tre (la chiamata di prima)
--    2) dal e al sullo stesso giorno: il solo ordine di quel giorno, estremi compresi
--    3) il solo «dal»: da quel giorno in poi
--    4) il solo «al»: fino a quel giorno
--    5) una pagina di una riga dentro un periodo di due: totale_righe e' due
--    6) un periodo senza ordini: nessuna riga
--   Il PDF dell'ordine
--    7) senza una stampa: il dettaglio dice che non c'e', col motivo
--    8) e la lettura risponde E_SHOP_PDF_NON_DISPONIBILE
--    9) con la stampa: chiave, nome, tipo e impronta del suo file
--   10) e il dettaglio dice che c'e', senza motivo
--   11) due stampe: vale l'ultima
--   12) l'ultima superata: vale quella di prima
--   23) una stampa piu' recente di un altro tipo non esce al posto di quella dell'ordine
--   24) e da sola non basta: senza una stampa del suo tipo, E_SHOP_PDF_NON_DISPONIBILE
--   13) l'ordine di un altro: E_ORD_NOT_FOUND
--   14) una bozza: E_ORD_NOT_FOUND
--   15) un operatore: E_ORD_NOT_FOUND
--   Il PDF della fattura
--   16) una fattura emessa e stampata, non ancora inviata allo SDI: E_SHOP_PDF_NON_DISPONIBILE
--   17) inviata allo SDI: il file della sua stampa
--   25) una stampa piu' recente di un altro tipo non esce al posto di quella della fattura
--   Da dove e' nato l'ordine (R-15; nel file sta dopo l'1)
--   26) elenco e dettaglio rendono il canale dell'ordine: ADMIN per quelli scritti
--       da un operatore
--   18) la stampa superata: E_SHOP_PDF_NON_DISPONIBILE
--   19) una fattura in bozza: E_FATTURA_NON_TROVATA
--   20) la fattura di un altro: E_FATTURA_NON_TROVATA
--   21) un operatore: E_FATTURA_NON_TROVATA
--   Il catalogo
--   22) E_SHOP_PDF_NON_DISPONIBILE e' a catalogo, col suo messaggio
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_altro AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio pdf altro');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio pdf');
GRANT SELECT ON t_mondo, t_altro TO PUBLIC;

CREATE TEMP TABLE t_oggi AS SELECT script.fn_data_operativa() AS oggi;
GRANT SELECT ON t_oggi TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- I documenti che i casi nominano: K = quale, id.
CREATE TEMP TABLE t_doc (k text PRIMARY KEY, id bigint);
GRANT SELECT ON t_doc TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.doc(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT id FROM t_doc WHERE k = p_k $$;

-- L'ordine e la fattura di un altro cliente, di un'altra azienda.
DO $fx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_altro)); END $fx$;
INSERT INTO t_doc
SELECT 'O_ALTRO', o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pdf altro', 'CONFERMATO',
           p_billing_account_id => (SELECT billing_account_id FROM t_altro)) o;
INSERT INTO t_doc
SELECT 'F_ALTRO', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('pdf altro', 'EMESSA', (SELECT billing_account_id FROM t_altro)) f;

-- I tre ordini del cliente, una bozza, e le sue fatture.
SELECT pg_temp.operatore();
INSERT INTO t_doc
SELECT 'O_40', o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pdf 40', 'CONFERMATO',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo),
           p_data_ordine => (SELECT oggi - 40 FROM t_oggi)) o;
INSERT INTO t_doc
SELECT 'O_10', o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pdf 10', 'CONFERMATO',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo),
           p_data_ordine => (SELECT oggi - 10 FROM t_oggi)) o;
INSERT INTO t_doc
SELECT 'O_0', o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pdf 0', 'CONFERMATO',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo),
           p_data_ordine => (SELECT oggi FROM t_oggi)) o;
INSERT INTO t_doc
SELECT 'O_BOZZA', o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pdf bozza', 'DRAFT',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo)) o;
INSERT INTO t_doc
SELECT 'F_EMESSA', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('pdf emessa', 'EMESSA', (SELECT billing_account_id FROM t_mondo)) f;
INSERT INTO t_doc
SELECT 'F_BOZZA', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('pdf bozza', 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

DO $fx$ BEGIN
    IF (SELECT count(*) FROM t_doc) <> 8 THEN
        RAISE EXCEPTION 'fixture: gli otto documenti non sono nati';
    END IF;
END $fx$;

-- Le stampe: K = quale, la stampa, e il suo file principale come lo deve rendere
-- la lettura ('chiave|nome|tipo|impronta'). L'atteso si scrive qui, dal contesto
-- dell'operatore: il cliente i file non li legge.
CREATE TEMP TABLE t_stampa (k text PRIMARY KEY, documento_generato_id bigint, atteso text);
GRANT SELECT ON t_stampa TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.stampa(p_k text, p_sorgente text, p_doc text, p_tipo text) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE
    v_s record;
BEGIN
    SELECT s.documento_generato_id, s.file_id INTO v_s
      FROM dbops.fn_pgtap_crea_stampa(p_sorgente::varchar, pg_temp.doc(p_doc), NULL,
                                      (SELECT emittente_fiscale_id FROM t_mondo), p_tipo::varchar) s;
    INSERT INTO t_stampa
    SELECT p_k, v_s.documento_generato_id,
           format('%s|%s|%s|%s', f.storage_key, f.file_name, f.mime_type, f.sha256)
      FROM documenti.documenti_generati_file f
     WHERE f.id = v_s.file_id;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.atteso(p_k text) RETURNS text
LANGUAGE sql AS $$ SELECT atteso FROM t_stampa WHERE k = p_k $$;

-- Segna una stampa come superata.
CREATE OR REPLACE FUNCTION pg_temp.supera(p_k text) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
    SELECT s.documento_generato_id, 'SUPERATO', 'OK', '{"pgtap": true}'::jsonb FROM t_stampa s WHERE s.k = p_k
$$;

-- Il file che la lettura rende per un ordine o una fattura, nella stessa forma.
CREATE OR REPLACE FUNCTION pg_temp.pdf_ordine(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', p.storage_key, p.file_name, p.mime_type, p.sha256)
      FROM shop.fn_ordine_pdf(pg_temp.doc(p_k)) p
$$;
CREATE OR REPLACE FUNCTION pg_temp.pdf_fattura(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', p.storage_key, p.file_name, p.mime_type, p.sha256)
      FROM shop.fn_fattura_pdf(pg_temp.doc(p_k)) p
$$;

-- Gli ordini che il cliente legge in un periodo: 'chiavi in ordine|totale_righe'.
CREATE OR REPLACE FUNCTION pg_temp.ordini(p_dal date, p_al date, p_limite integer DEFAULT 50) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s', coalesce(string_agg(d.k, ',' ORDER BY o.data DESC), '-'),
                           coalesce(max(o.totale_righe), 0))
      FROM shop.fn_ordini(p_limite, 0, p_dal, p_al) o
      JOIN t_doc d ON d.id = o.ordine_id
$$;

-- ============================================================
-- Il periodo
-- ============================================================
SELECT pg_temp.cliente();

SELECT is(
    (SELECT format('%s|%s', string_agg(d.k, ',' ORDER BY o.data DESC), max(o.totale_righe))
       FROM shop.fn_ordini(50, 0) o JOIN t_doc d ON d.id = o.ordine_id),
    'O_0,O_10,O_40|3',
    '1) senza date: i tre ordini e non la bozza, con la chiamata a due argomenti');

-- Da dove e' nato l'ordine (R-15): i tre li ha scritti un operatore. Il canale
-- SHOP lo prova test-negozio-carrello-e-conferma-v1, dove l'ordine nasce dal carrello.
SELECT is(
    (SELECT format('%s|%s|%s', count(*), string_agg(DISTINCT o.canale_origine::text, ','),
                   shop.fn_ordine(pg_temp.doc('O_10'))->>'canale_origine')
       FROM shop.fn_ordini(50, 0) o),
    '3|ADMIN|ADMIN',
    '26) elenco e dettaglio rendono il canale dell''ordine: ADMIN per quelli scritti da un operatore');

SELECT is((SELECT pg_temp.ordini(oggi - 10, oggi - 10) FROM t_oggi), 'O_10|1',
          '2) dal e al sullo stesso giorno: il solo ordine di quel giorno, estremi compresi');

SELECT is((SELECT pg_temp.ordini(oggi - 10, NULL) FROM t_oggi), 'O_0,O_10|2',
          '3) il solo «dal»: da quel giorno in poi');

SELECT is((SELECT pg_temp.ordini(NULL, oggi - 10) FROM t_oggi), 'O_10,O_40|2',
          '4) il solo «al»: fino a quel giorno');

SELECT is((SELECT pg_temp.ordini(oggi - 10, oggi, 1) FROM t_oggi), 'O_0|2',
          '5) una pagina di una riga dentro un periodo di due ordini: totale_righe conta il periodo');

SELECT is((SELECT pg_temp.ordini(oggi - 30, oggi - 20) FROM t_oggi), '-|0',
          '6) un periodo senza ordini: nessuna riga');

-- ============================================================
-- Il PDF dell'ordine
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', o->>'pdf_disponibile', o->>'pdf_motivo_key')
       FROM (SELECT shop.fn_ordine(pg_temp.doc('O_10')) AS o) x),
    'false|shop.documenti.pdf_reason.non_disponibile',
    '7) senza una stampa il dettaglio dell''ordine dice che il PDF non c''e'', col motivo');

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_ordine_pdf(%s)', pg_temp.doc('O_10'))),
          'E_SHOP_PDF_NON_DISPONIBILE', '8) e la lettura risponde E_SHOP_PDF_NON_DISPONIBILE');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.stampa('O_10_A', 'ORDINE_VENDITA', 'O_10', 'ORDINE_VENDITA'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.pdf_ordine('O_10'), pg_temp.atteso('O_10_A'),
          '9) con la stampa: chiave, nome, tipo e impronta del suo file principale');

SELECT is(
    (SELECT format('%s|%s', o->>'pdf_disponibile', coalesce(o->>'pdf_motivo_key', '-'))
       FROM (SELECT shop.fn_ordine(pg_temp.doc('O_10')) AS o) x),
    'true|-',
    '10) e il dettaglio dell''ordine dice che il PDF c''e'', senza motivo');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.stampa('O_10_B', 'ORDINE_VENDITA', 'O_10', 'ORDINE_VENDITA'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(
    (SELECT format('%s|%s', pg_temp.pdf_ordine('O_10') = pg_temp.atteso('O_10_B'),
                            pg_temp.atteso('O_10_B') <> pg_temp.atteso('O_10_A'))),
    't|t',
    '11) due stampe dello stesso ordine: vale l''ultima');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.supera('O_10_B'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.pdf_ordine('O_10'), pg_temp.atteso('O_10_A'),
          '12) l''ultima stampa superata non esce: vale quella di prima');

-- La stessa sorgente puo' avere stampe di piu' tipi: qui un ordine ne ha una
-- seconda, piu' recente, di un tipo che la lettura dell'ordine non nomina.
SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM pg_temp.stampa('O_10_X', 'ORDINE_VENDITA', 'O_10', 'DDT_VENDITA');
    PERFORM pg_temp.stampa('O_40_X', 'ORDINE_VENDITA', 'O_40', 'DDT_VENDITA');
END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.pdf_ordine('O_10'), pg_temp.atteso('O_10_A'),
          '23) una stampa piu'' recente di un altro tipo non esce al posto di quella dell''ordine');

SELECT is(
    (SELECT format('%s|%s',
                   pg_temp.codice(format('SELECT * FROM shop.fn_ordine_pdf(%s)', pg_temp.doc('O_40'))),
                   shop.fn_ordine(pg_temp.doc('O_40'))->>'pdf_disponibile')),
    'E_SHOP_PDF_NON_DISPONIBILE|false',
    '24) e da sola non basta: senza una stampa del suo tipo il PDF non c''e'', per la lettura e per il dettaglio');

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_ordine_pdf(%s)', pg_temp.doc('O_ALTRO'))),
          'E_ORD_NOT_FOUND', '13) l''ordine di un altro: E_ORD_NOT_FOUND');

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_ordine_pdf(%s)', pg_temp.doc('O_BOZZA'))),
          'E_ORD_NOT_FOUND', '14) una bozza: E_ORD_NOT_FOUND');

SELECT pg_temp.operatore();
SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_ordine_pdf(%s)', pg_temp.doc('O_10'))),
          'E_ORD_NOT_FOUND', '15) un operatore non passa dalla lettura del cliente: E_ORD_NOT_FOUND');

-- ============================================================
-- Il PDF della fattura
-- ============================================================
DO $fx$ BEGIN PERFORM pg_temp.stampa('F_A', 'FATTURA', 'F_EMESSA', 'FATTURA_VENDITA'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_fattura_pdf(%s)', pg_temp.doc('F_EMESSA'))),
          'E_SHOP_PDF_NON_DISPONIBILE',
          '16) una fattura emessa e stampata, non ancora inviata allo SDI: E_SHOP_PDF_NON_DISPONIBILE');

-- L'invio allo SDI vuole una fattura numerata: il numero dal motore, poi anno e
-- numero sulla fattura.
SELECT pg_temp.operatore();
DO $fx$
DECLARE
    v_numero vendite.fatture.numero%TYPE;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = pg_temp.doc('F_EMESSA');
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = pg_temp.doc('F_EMESSA');
END $fx$;
INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
SELECT pg_temp.doc('F_EMESSA'), 1, s.id FROM config.stati_sdi s WHERE s.codice_interno = 'INVIATA';
SELECT pg_temp.cliente();

SELECT is(pg_temp.pdf_fattura('F_EMESSA'), pg_temp.atteso('F_A'),
          '17) inviata allo SDI: il file della sua stampa');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.stampa('F_X', 'FATTURA', 'F_EMESSA', 'ORDINE_VENDITA'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.pdf_fattura('F_EMESSA'), pg_temp.atteso('F_A'),
          '25) una stampa piu'' recente di un altro tipo non esce al posto di quella della fattura');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.supera('F_A'); END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_fattura_pdf(%s)', pg_temp.doc('F_EMESSA'))),
          'E_SHOP_PDF_NON_DISPONIBILE', '18) la sola stampa e'' superata: E_SHOP_PDF_NON_DISPONIBILE');

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_fattura_pdf(%s)', pg_temp.doc('F_BOZZA'))),
          'E_FATTURA_NON_TROVATA', '19) una fattura in bozza: E_FATTURA_NON_TROVATA');

SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_fattura_pdf(%s)', pg_temp.doc('F_ALTRO'))),
          'E_FATTURA_NON_TROVATA', '20) la fattura di un altro: E_FATTURA_NON_TROVATA');

SELECT pg_temp.operatore();
SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_fattura_pdf(%s)', pg_temp.doc('F_EMESSA'))),
          'E_FATTURA_NON_TROVATA', '21) un operatore non passa dalla lettura del cliente: E_FATTURA_NON_TROVATA');

-- ============================================================
-- Il catalogo
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', c.classe, m.messaggio)
       FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice = 'E_SHOP_PDF_NON_DISPONIBILE'),
    'CONFLITTO_STATO|Il PDF non è ancora disponibile.',
    '22) E_SHOP_PDF_NON_DISPONIBILE e'' a catalogo, col suo messaggio');

SELECT * FROM finish();
ROLLBACK;
