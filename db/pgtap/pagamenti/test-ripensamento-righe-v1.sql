-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: dopo la registrazione — il ripensamento delle righe
--       (pagamenti.fn_ripensa_righe), la chiusura della scartata
--       (pagamenti.fn_chiudi_scartata), l'elenco degli incassi da risolvere
--       (pagamenti.vw_incassi_da_risolvere) e la superficie delle due azioni
--       per riga (pagamenti.vw_vendite_contabili_righe_azioni)
-- ChangeSet: 20_code/pagamenti/20261214-16 (ripensamento) · -17 (scartata chiusa) ·
--            -25 (l'elenco) · -26 (la superficie) · -14 (il nucleo della
--            registrazione, che il ripensamento richiama) ·
--            20_code/script/20261214-18 (le due check)
-- Brief: brief-db-revisione-pagamenti §14.9 (giro 2b), §14.12 (D-G2b-1 (a))
--
-- Elenco test (plan 30):
--    1) la distinta registrata: abbinata POSTATA, sospesa DA_ATTRIBUIRE, scartate SCARTATA
--    2) l'elenco degli incassi da risolvere: la da attribuire e le due scartate
--    3) ⛔ destinazioni che non fanno la riga: E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA
--    4) ⛔ una destinazione di segno opposto, anche se la somma torna: stesso codice
--    5) ⛔ una riga di un'altra distinta: E_RIGA_CONTABILE_NON_RIPENSABILE
--    6) ⛔ una riga di una distinta non registrata: stesso codice
--    7) ⛔ un tipo di destinazione che non esiste, o un motivo senza la forzatura:
--       E_PAGAMENTI_CHIAMATA_NON_VALIDA
--    8) ⛔ una fattura che non c'e': E_FATTURA_NON_TROVATA
--    9) ⭐ ...e i rifiuti non hanno scritto niente: nessuna distinta di ripensamento
--   10) ⭐ il ripensamento: righe ripensate, righe create, movimenti, esito
--   11) la distinta nuova: GENERATA, CHIUSA, e dice da quale distinta nasce
--   12) lo storno della abbinata: POSTATA, importo opposto, sulla fattura di prima
--   13) lo storno della sospesa: DA_ATTRIBUIRE, importo opposto, senza fattura
--   14) ⭐ la scartata non ha movimento: niente storno, la destinazione e' SCARTATA
--   15) ⭐ QUADRATURA: per ogni riga ripensata i movimenti di originale, storno e
--       destinazioni sommano l'importo di partenza
--   16) ⭐ il saldo della fattura di partenza: -100 dello storno, +30 della sospesa attribuita
--   17) ...e quello della fattura nuova cala di 60
--   18) ⭐ l'elenco dopo: escono le ripensate, entrano le destinazioni ancora aperte
--   19) ⛔ una riga gia' ripensata non si ripensa: E_RIGA_CONTABILE_NON_RIPENSABILE
--   20) ⛔ uno storno non si ripensa: stesso codice
--   21) la scartata si chiude: RESTITUITA, con la nota, la data e l'autore
--   22) ...ed esce dall'elenco
--   23) ⛔ chiuderla di nuovo: E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE
--   24) ⛔ chiudere una riga che non e' scartata: stesso codice
--   25) ⛔ ripensare una scartata chiusa: E_RIGA_CONTABILE_NON_RIPENSABILE
--   26) ⛔ B chiude la scartata di A: E_RIGA_CONTABILE_NON_TROVATA
--   27) ⭐ lo storno sulla rata saldata passa senza capienza, e la rata torna da pagare
--   28) ⭐ la superficie delle azioni: il primo motivo delle due check, uno per
--       riga (gia' ripensata, scarto chiuso, distinta non registrata, storno, e
--       la scartata aperta che non ha motivi)
--   29) ...con la chiave i18n del motivo
--   30) l'elenco porta il motivo della chiusura: il denaro da attribuire non e' scarto
--
-- Scopo:
--  - una riga registrata non si modifica, si ripensa (Q8 (d), Q22): una distinta
--    nuova, lo storno di cio' che aveva un movimento, le destinazioni nuove, e la
--    registrazione col nucleo. Si prova sui FATTI che contano: il saldo delle
--    fatture (16-17) e la quadratura del denaro (15);
--  - ⭐ tutto si controlla PRIMA di scrivere (3-9): un rifiuto a meta' lascerebbe
--    una distinta orfana;
--  - la scartata esce dall'elenco senza toccare lo stato della riga (Q24 (a)):
--    un esito scritto una volta (21-25).
--
-- ⛔ IL MONDO SI COSTRUISCE: due aziende coi loro operatori, il cliente di A, due
--   fatture, una distinta MANUALE registrata dal verbo. I verbi sono SECURITY
--   DEFINER: il test gira come l'applicazione e passa da loro.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ LE AZIENDE SI COSTRUISCONO: A agisce, B prova il perimetro.
CREATE TEMP TABLE _mondi AS
SELECT 'A'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione, nel contesto di A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

-- Registrare, ripensare e chiudere una scartata chiedono registra_distinta.
DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'registra_distinta');
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'registra_distinta');
END $az$;

-- ⚠️ 3. VINCOLI DIFFERITI: senza, non verrebbero mai esercitati.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(30);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('ripensamento righe') c;

CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                       AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                      AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                              AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                           AS valuta_id,
       m.soggetto_ruolo_id                                                          AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
         ORDER BY c.id LIMIT 1)                                                     AS centro_banca_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                 AS stato_abbinata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SOSPESA' ORDER BY s.id LIMIT 1)                  AS stato_sospesa_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                 AS stato_scartata_id
  FROM _mondi m
 WHERE m.lato = 'A';

-- Due fatture dello stesso cliente: F1 da 300, F2 da 200.
CREATE TEMP TABLE tmp_fatture AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, v.totale,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_righe', 'et', v.et)
    FROM tmp_refs r, (VALUES ('F1', 300.00), ('F2', 200.00)) v(et, totale)
  RETURNING id, meta ->> 'et' AS et
)
SELECT * FROM ins;

-- F1 in due rate: R1 da 100, che RA salda, e R2 da 200. ⭐ Con R1 saldata lo
-- storno di RA (-100 sulla rata) e' «il verso sbagliato» per la capienza:
-- passa solo perche' il guard della rata lascia andare lo storno (27).
CREATE TEMP TABLE tmp_rate AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT (SELECT id FROM tmp_fatture WHERE et = 'F1'), v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('test_scope', 'pgtap_ripensamento_righe', 'et', v.et)
    FROM (VALUES (1, 100.00, 'R1'), (2, 200.00, 'R2')) v(n, importo, et)
  RETURNING id, meta ->> 'et' AS et
)
SELECT * FROM ins;

-- La distinta di partenza (D) e una in bozza che non si registra (DB).
CREATE TEMP TABLE tmp_distinte AS
SELECT 'D'::text AS et, dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_ripensamento_righe'),
    p_origine               => 'MANUALE') AS id
UNION ALL
SELECT 'DB'::text, dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - 1,
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_ripensamento_righe'),
    p_origine               => 'MANUALE');

-- Le righe: RA abbinata a F1 (100), RS sospesa (30), RX e RY scartate (10 e 5);
-- RB sotto la bozza.
CREATE TEMP TABLE tmp_righe AS
WITH ins AS (
  SELECT nata.id, nata.meta ->> 'et' AS et
    FROM tmp_refs r,
         (VALUES ('RA', 'D',  'ABB', 100.00),
                 ('RS', 'D',  'SOS',  30.00),
                 ('RX', 'D',  'SCA',  10.00),
                 ('RY', 'D',  'SCA',   5.00),
                 ('RB', 'DB', 'SOS',   7.00)) v(et, dist, stato, importo)
   CROSS JOIN LATERAL jsonb_populate_record(
          NULL::pagamenti.vendite_contabili_righe,
          dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
      'contabile_id', (SELECT id FROM tmp_distinte WHERE et = v.dist),
      'riferimento_ente', 'PGTAP_RIP_' || v.et,
      'data_pagamento', script.fn_data_operativa(),
      'data_valuta', script.fn_data_operativa(),
      'importo', v.importo,
      'fattura_id', CASE WHEN v.stato = 'ABB' THEN (SELECT id FROM tmp_fatture WHERE et = 'F1') END,
      'billing_account_id', CASE WHEN v.stato = 'ABB' THEN r.billing_account_id END,
      'scadenza_id', CASE WHEN v.stato = 'ABB' THEN (SELECT id FROM tmp_rate WHERE et = 'R1') END,
      'stato_id', CASE v.stato WHEN 'ABB' THEN r.stato_abbinata_id
      WHEN 'SOS' THEN r.stato_sospesa_id
      ELSE r.stato_scartata_id END,
      'motivo_sospeso', CASE WHEN v.stato <> 'ABB' THEN 'da capire' END,
      'meta', jsonb_build_object('test_scope', 'pgtap_ripensamento_righe', 'et', v.et)))) nata
)
SELECT * FROM ins;

-- La registrazione di D, dal verbo, con la dichiarazione che l'operatore ha visto.
DO $vd$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM tmp_distinte WHERE et = 'D'), 'VALIDATA');
END $vd$;

CREATE TEMP TABLE tmp_registrazione AS
SELECT * FROM pagamenti.fn_posta_contabile((SELECT id FROM tmp_distinte WHERE et = 'D'), 1, 100.00, 1, 30.00);

-- Lo stato delle righe di D, per etichetta.
CREATE OR REPLACE FUNCTION pg_temp.stati(p_et text[]) RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(t.et || ':' || s.codice_interno, ',' ORDER BY t.et)
    FROM tmp_righe t
    JOIN pagamenti.vendite_contabili_righe r ON r.id = t.id
    JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = r.stato_id
   WHERE t.et = ANY (p_et);
$f$;

-- L'elenco da risolvere, ristretto alle distinte del test (la di partenza e
-- quelle che ne nascono), con l'etichetta della riga d'origine.
CREATE OR REPLACE FUNCTION pg_temp.elenco() RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(format('%s:%s:%s', v.riferimento_ente, v.situazione, v.importo), ',' ORDER BY v.riferimento_ente, v.importo)
    FROM pagamenti.vw_incassi_da_risolvere v
    JOIN pagamenti.vendite_contabili c ON c.id = v.contabile_id
   WHERE v.contabile_id = (SELECT id FROM tmp_distinte WHERE et = 'D')
      OR c.meta ->> 'ripensamento_di' = (SELECT c0.codice FROM pagamenti.vendite_contabili c0
                                          WHERE c0.id = (SELECT id FROM tmp_distinte WHERE et = 'D'));
$f$;

-- Il ripensamento come testo, per i rifiuti.
CREATE OR REPLACE FUNCTION pg_temp.ripensa(p_ripensamenti jsonb, p_dist text DEFAULT 'D') RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT * FROM pagamenti.fn_ripensa_righe(%s, %L::jsonb, %L)',
                (SELECT id FROM tmp_distinte WHERE et = p_dist), p_ripensamenti, 'pgtap ripensamento');
$f$;

CREATE OR REPLACE FUNCTION pg_temp.riga(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT id FROM tmp_righe WHERE et = p_et;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.fattura(p_et text) RETURNS bigint LANGUAGE sql AS $f$
  SELECT id FROM tmp_fatture WHERE et = p_et;
$f$;

-- ============================================================
-- 1-2 La partenza
-- ============================================================
SELECT is(pg_temp.stati(ARRAY['RA', 'RS', 'RX', 'RY']),
  'RA:POSTATA,RS:DA_ATTRIBUIRE,RX:SCARTATA,RY:SCARTATA',
  '1) la distinta registrata: abbinata POSTATA, sospesa DA_ATTRIBUIRE, scartate SCARTATA');

SELECT is(pg_temp.elenco(),
  'PGTAP_RIP_RS:DA_ATTRIBUIRE:30.00,PGTAP_RIP_RX:NON_NOSTRO:10.00,PGTAP_RIP_RY:NON_NOSTRO:5.00',
  '2) l''elenco degli incassi da risolvere: la da attribuire e le due scartate');

-- Il saldo delle due fatture PRIMA del ripensamento.
CREATE TEMP TABLE tmp_saldi_prima AS
SELECT f.et, (SELECT sf.saldo FROM pagamenti.fn_get_saldo_fattura(f.id) sf) AS saldo
  FROM tmp_fatture f;

-- ============================================================
-- 3-9 I rifiuti, tutti prima di scrivere
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RA'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'FATTURA', 'importo', 60.00, 'fattura_id', pg_temp.fattura('F2'))))))),
  'E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA',
  '3) destinazioni che non fanno la riga: non quadra');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RA'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'FATTURA', 'importo', 120.00, 'fattura_id', pg_temp.fattura('F2')),
             jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', -20.00, 'motivo', 'segno sbagliato')))))),
  'E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA',
  '4) una destinazione di segno opposto, anche se la somma torna');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RB'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'NON_NOSTRA', 'importo', 7.00)))))),
  'E_RIGA_CONTABILE_NON_RIPENSABILE',
  '5) una riga di un''altra distinta non si ripensa da questa');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RB'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'NON_NOSTRA', 'importo', 7.00)))), 'DB')),
  'E_RIGA_CONTABILE_NON_RIPENSABILE',
  '6) una riga di una distinta non registrata non si ripensa: si lavora');

SELECT is(
  ARRAY[
    dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RX'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'REGALO', 'importo', 10.00)))))),
    dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RS'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'FATTURA', 'importo', 30.00, 'fattura_id', pg_temp.fattura('F2'),
                                'motivo_forzatura', 'senza la forzatura'))))))],
  ARRAY['E_PAGAMENTI_CHIAMATA_NON_VALIDA', 'E_PAGAMENTI_CHIAMATA_NON_VALIDA'],
  '7) una destinazione malformata: un tipo che non esiste, un motivo senza la forzatura');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RS'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'FATTURA', 'importo', 30.00, 'fattura_id', 999999999)))))),
  'E_FATTURA_NON_TROVATA',
  '8) una fattura che non c''e''');

SELECT is(
  (SELECT count(*)::integer FROM pagamenti.vendite_contabili c
    WHERE c.meta ->> 'ripensamento_di' = (SELECT c0.codice FROM pagamenti.vendite_contabili c0
                                           WHERE c0.id = (SELECT id FROM tmp_distinte WHERE et = 'D'))),
  0,
  '9) i rifiuti non hanno scritto niente: nessuna distinta di ripensamento');

-- ============================================================
-- 10-18 Il ripensamento — il verbo in un'istruzione SEPARATA
-- ============================================================
-- RA (100 su F1) va per 60 su F2 e per 40 da attribuire; RS (30 da attribuire)
-- va su F1; RX (10 scartata) non era nostra davvero.
CREATE TEMP TABLE tmp_ripensamento AS
SELECT * FROM pagamenti.fn_ripensa_righe(
    (SELECT id FROM tmp_distinte WHERE et = 'D'),
    jsonb_build_array(
      jsonb_build_object('contabile_riga_id', pg_temp.riga('RA'),
        'destinazioni', jsonb_build_array(
           jsonb_build_object('tipo', 'FATTURA', 'importo', 60.00, 'fattura_id', pg_temp.fattura('F2')),
           jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', 40.00, 'motivo', 'il resto da capire'))),
      jsonb_build_object('contabile_riga_id', pg_temp.riga('RS'),
        'destinazioni', jsonb_build_array(
           jsonb_build_object('tipo', 'FATTURA', 'importo', 30.00, 'fattura_id', pg_temp.fattura('F1')))),
      jsonb_build_object('contabile_riga_id', pg_temp.riga('RX'),
        'destinazioni', jsonb_build_array(
           jsonb_build_object('tipo', 'NON_NOSTRA', 'importo', 10.00)))),
    'pgtap ripensamento');

-- Due storni (RA e RS hanno un movimento, RX no) e quattro destinazioni; cinque
-- movimenti: i due storni, le due fatture e il da attribuire.
SELECT is(
  (SELECT format('%s|%s|%s|%s', righe_ripensate, righe_create, movimenti_creati, esito) FROM tmp_ripensamento),
  '3|6|5|POSTATA',
  '10) il ripensamento: tre righe ripensate, sei create, cinque movimenti');

SELECT is(
  (SELECT format('%s|%s|%s|%s', c.origine, s.codice_interno, c.meta ->> 'origine',
                 (c.meta ->> 'ripensamento_di') = (SELECT c0.codice FROM pagamenti.vendite_contabili c0
                                                    WHERE c0.id = (SELECT id FROM tmp_distinte WHERE et = 'D')))
     FROM pagamenti.vendite_contabili c
     JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
    WHERE c.id = (SELECT distinta_id FROM tmp_ripensamento)),
  'GENERATA|CHIUSA|RIPENSAMENTO|t',
  '11) la distinta nuova: GENERATA, CHIUSA, e dice da quale distinta nasce');

SELECT is(
  (SELECT format('%s|%s|%s', s.codice_interno, r.importo, r.fattura_id = pg_temp.fattura('F1'))
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = r.stato_id
    WHERE r.ripensa_riga_id = pg_temp.riga('RA') AND r.ruolo_ripensamento = 'STORNO'),
  'POSTATA|-100.00|t',
  '12) lo storno della abbinata: POSTATA, importo opposto, sulla fattura di prima');

SELECT is(
  (SELECT format('%s|%s|%s', s.codice_interno, r.importo, num_nulls(r.fattura_id, r.billing_account_id))
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = r.stato_id
    WHERE r.ripensa_riga_id = pg_temp.riga('RS') AND r.ruolo_ripensamento = 'STORNO'),
  'DA_ATTRIBUIRE|-30.00|2',
  '13) lo storno della sospesa: DA_ATTRIBUIRE, importo opposto, senza fattura');

SELECT is(
  (SELECT string_agg(format('%s:%s', r.ruolo_ripensamento, s.codice_interno), ',' ORDER BY r.id)
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = r.stato_id
    WHERE r.ripensa_riga_id = pg_temp.riga('RX')),
  'DESTINAZIONE:SCARTATA',
  '14) la scartata non ha movimento: niente storno, la destinazione e'' SCARTATA');

-- Per ogni riga ripensata: movimenti dell'originale + dello storno + delle
-- destinazioni = importo dell'originale, se l'originale aveva un movimento.
SELECT is(
  (SELECT string_agg(format('%s:%s', t.et,
             (SELECT COALESCE(sum(m.importo), 0)
                FROM pagamenti.vendite_movimenti m
                JOIN pagamenti.vendite_contabili_righe r ON r.id = m.contabile_riga_id
               WHERE r.id = t.id OR r.ripensa_riga_id = t.id)), ',' ORDER BY t.et)
     FROM tmp_righe t
    WHERE t.et IN ('RA', 'RS')),
  'RA:100.00,RS:30.00',
  '15) per ogni riga ripensata il denaro e'' sempre quello: originale, storno e destinazioni');

SELECT is(
  (SELECT sf.saldo FROM pagamenti.fn_get_saldo_fattura(pg_temp.fattura('F1')) sf),
  (SELECT saldo + 100.00 - 30.00 FROM tmp_saldi_prima WHERE et = 'F1'),
  '16) il saldo della fattura di partenza: risale dello storno, cala della sospesa attribuita');

SELECT is(
  (SELECT sf.saldo FROM pagamenti.fn_get_saldo_fattura(pg_temp.fattura('F2')) sf),
  (SELECT saldo - 60.00 FROM tmp_saldi_prima WHERE et = 'F2'),
  '17) ...e quello della fattura nuova cala di 60');

-- Escono RS (ripensata) e RX (ripensata); resta RY; entrano il da attribuire di
-- RA (40) e la non nostra di RX (10). Lo storno di RS non e' un incasso aperto.
SELECT is(pg_temp.elenco(),
  'PGTAP_RIP_RA:DA_ATTRIBUIRE:40.00,PGTAP_RIP_RX:NON_NOSTRO:10.00,PGTAP_RIP_RY:NON_NOSTRO:5.00',
  '18) l''elenco dopo: escono le ripensate, entrano le destinazioni ancora aperte');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RA'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', 100.00, 'motivo', 'di nuovo')))))),
  'E_RIGA_CONTABILE_NON_RIPENSABILE',
  '19) una riga gia'' ripensata non si ripensa: si ripensano le sue destinazioni');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          'SELECT * FROM pagamenti.fn_ripensa_righe(%s, %L::jsonb, %L)',
          (SELECT distinta_id FROM tmp_ripensamento),
          jsonb_build_array(jsonb_build_object(
            'contabile_riga_id', (SELECT r.id FROM pagamenti.vendite_contabili_righe r
                                   WHERE r.ripensa_riga_id = pg_temp.riga('RA') AND r.ruolo_ripensamento = 'STORNO'),
            'destinazioni', jsonb_build_array(
               jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', -100.00, 'motivo', 'storno')))),
          'pgtap ripensamento')),
  'E_RIGA_CONTABILE_NON_RIPENSABILE',
  '20) uno storno non si ripensa');

-- ============================================================
-- 21-26 La scartata chiusa
-- ============================================================
CREATE TEMP TABLE tmp_chiusa AS
SELECT pagamenti.fn_chiudi_scartata(pg_temp.riga('RY'), 'RESTITUITA', 'bonifico di ritorno') AS id;

SELECT is(
  (SELECT format('%s|%s|%s|%s|%s', r.id = (SELECT id FROM tmp_chiusa), r.esito_scarto, r.nota_esito_scarto,
                 r.data_esito_scarto IS NOT NULL, r.user_esito_scarto IS NOT NULL)
     FROM pagamenti.vendite_contabili_righe r
    WHERE r.id = pg_temp.riga('RY')),
  't|RESTITUITA|bonifico di ritorno|t|t',
  '21) la scartata si chiude: RESTITUITA, con la nota, la data e l''autore');

SELECT is(pg_temp.elenco(),
  'PGTAP_RIP_RA:DA_ATTRIBUIRE:40.00,PGTAP_RIP_RX:NON_NOSTRO:10.00',
  '22) ...ed esce dall''elenco');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          'SELECT pagamenti.fn_chiudi_scartata(%s, %L)', pg_temp.riga('RY'), 'SPIEGATA')),
  'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
  '23) chiuderla di nuovo: l''esito si scrive una volta');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          'SELECT pagamenti.fn_chiudi_scartata(%s, %L)', pg_temp.riga('RA'), 'SPIEGATA')),
  'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
  '24) chiudere una riga che non e'' scartata');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.ripensa(jsonb_build_array(jsonb_build_object(
          'contabile_riga_id', pg_temp.riga('RY'),
          'destinazioni', jsonb_build_array(
             jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', 5.00, 'motivo', 'era nostro')))))),
  'E_RIGA_CONTABILE_NON_RIPENSABILE',
  '25) una scartata chiusa non si ripensa');

-- La scartata nata dal ripensamento di RX, letta da A: B non la vede.
CREATE TEMP TABLE tmp_scartata_rx AS
SELECT r.id FROM pagamenti.vendite_contabili_righe r
 WHERE r.ripensa_riga_id = pg_temp.riga('RX');

DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctxb$;

SELECT is(dbops.fn_pgtap_codice_errore(format(
          'SELECT pagamenti.fn_chiudi_scartata(%s, %L)',
          (SELECT id FROM tmp_scartata_rx), 'SPIEGATA')),
  'E_RIGA_CONTABILE_NON_TROVATA',
  '26) B chiude la scartata di A: per B non esiste');

-- ============================================================
-- 27 Lo storno non chiede la capienza della rata
-- ============================================================
DO $ctxa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctxa$;

-- R1 era saldata da RA: lo storno porta la stessa rata, POSTATA, e la rata
-- torna da pagare. Senza il passaggio dello storno nel guard della rata il
-- ripensamento del caso 10 si sarebbe fermato sulla capienza.
-- ⚠️ 70 e non 100: nello stesso ripensamento la sospesa RS (30) va su F1 senza
--    rata, e il saldo la imputa alla rata piu' vecchia, cioe' a R1.
SELECT is(
  (SELECT format('%s|%s|%s', r.scadenza_id = (SELECT id FROM tmp_rate WHERE et = 'R1'),
                 s.codice_interno,
                 (SELECT sr.saldo FROM pagamenti.fn_get_saldo_rata((SELECT id FROM tmp_rate WHERE et = 'R1')) sr)::numeric(18,2))
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = r.stato_id
    WHERE r.ripensa_riga_id = pg_temp.riga('RA') AND r.ruolo_ripensamento = 'STORNO'),
  't|POSTATA|70.00',
  '27) lo storno sulla rata saldata passa senza capienza, e la rata torna da pagare');

-- ============================================================
-- 28-30 La superficie delle due azioni per riga (D-G2b-1 (a))
-- ============================================================
-- ⭐ Le colonne sono il PRIMO motivo delle check che i verbi sollevano: i
--    rifiuti 6, 19, 20, 23-25 sono gli stessi motivi, visti dalla superficie.
--    Un motivo per riga, costruito dai casi di prima; «-» = il gesto si propone.
CREATE OR REPLACE FUNCTION pg_temp.azioni() RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(format('%s=%s/%s', x.et,
                           COALESCE(a.ripensamento_blocco_reason, '-'),
                           COALESCE(a.chiusura_scarto_blocco_reason, '-')), ',' ORDER BY x.et)
    FROM (VALUES ('1_RA',        pg_temp.riga('RA')),
                 ('2_RY',        pg_temp.riga('RY')),
                 ('3_RB',        pg_temp.riga('RB')),
                 ('4_storno_RA', (SELECT r.id FROM pagamenti.vendite_contabili_righe r
                                   WHERE r.ripensa_riga_id = pg_temp.riga('RA')
                                     AND r.ruolo_ripensamento = 'STORNO')),
                 ('5_dest_RX',   (SELECT id FROM tmp_scartata_rx))) x(et, id)
    LEFT JOIN pagamenti.vw_vendite_contabili_righe_azioni a ON a.contabile_riga_id = x.id;
$f$;

SELECT is(pg_temp.azioni(),
  '1_RA=GIA_RIPENSATA/NON_SCARTATA,2_RY=SCARTO_CHIUSO/GIA_CHIUSA,'
  || '3_RB=DISTINTA_NON_REGISTRATA/DISTINTA_NON_REGISTRATA,4_storno_RA=STORNO/NON_SCARTATA,'
  || '5_dest_RX=-/-',
  '28) la superficie delle azioni: il primo motivo delle due check, riga per riga');

SELECT is(
  (SELECT a.ripensamento_blocco_reason_key || '|' || a.chiusura_scarto_blocco_reason_key
     FROM pagamenti.vw_vendite_contabili_righe_azioni a
    WHERE a.contabile_riga_id = pg_temp.riga('RA')),
  'pagamenti.righe.ripensa_reason.gia_ripensata|pagamenti.righe.chiudi_scarto_reason.non_scartata',
  '29) ...con la chiave i18n del motivo');

SELECT is(
  (SELECT string_agg(format('%s:%s', v.riferimento_ente, COALESCE(v.chiusura_scarto_blocco_reason, '-')),
                     ',' ORDER BY v.riferimento_ente)
     FROM pagamenti.vw_incassi_da_risolvere v
     JOIN pagamenti.vendite_contabili c ON c.id = v.contabile_id
    WHERE c.meta ->> 'ripensamento_di' = (SELECT c0.codice FROM pagamenti.vendite_contabili c0
                                           WHERE c0.id = (SELECT id FROM tmp_distinte WHERE et = 'D'))),
  'PGTAP_RIP_RA:NON_SCARTATA,PGTAP_RIP_RX:-',
  '30) l''elenco porta il motivo della chiusura: il denaro da attribuire non e'' scarto');

SELECT * FROM finish();
ROLLBACK;
