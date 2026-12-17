-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la distinta dai verbi — i tre verbi della testata, la porta del
--       ripensamento, il sync del fondo del proprietario, e le regole della tabella
--       (nascita, testata ferma, anno, lucchetti dell'identita', legame col lotto)
-- ChangeSet: 00_schema/pagamenti/20261213-04 (nascita_ammessa) · 20_code/pagamenti/
--            20261213-05 (nascita) · -06 (testata ferma) · -07 (anno) · -08 (legame) ·
--            -09 (chiave di riuso) · -10 (fn_apri_distinta) · -11 (fn_modifica_distinta) ·
--            -12 (fn_cambia_stato_distinta) · -14 (la porta della correzione) ·
--            20261217-31 (il centro interno) ·
--            20_code/vendite/20261213-13 (il sync DEFINER) · 90_end/20261213-17 (lucchetti)
-- Brief: brief-db-revisione-pagamenti §14.2, §14.5 (giro 2a)
--
-- rev 2026-12-14 (giro 2b, §14.9): la distinta di correzione e la registrazione
--   tardiva escono. Il quarto verbo (1) e la porta del perimetro (24) sono quelli
--   del ripensamento, pagamenti.fn_ripensa_righe; le GUC di porta (26-27) sono due.
--
-- ⚠️ Gira come l'applicazione (runner di default): i verbi si provano con i permessi
--   dell'operatore; le righe che nessun verbo dell'operatore produce (una distinta
--   da far nascere male, una colonna d'identita' da cambiare) passano dalle fixture
--   dbops.fn_pgtap_apri_distinta e dbops.fn_pgtap_scrivi_pagamenti, e a giudicarle
--   sono i trigger della tabella.
--
-- Elenco test (plan 37):
--    1) i quattro verbi e il sync: SECURITY DEFINER, search_path fissato
--    2) con LETTURA sull'area aprire una distinta rifiuta: E_PERMESSO_NEGATO
--   3a) con TUTTO la distinta si apre
--    3) …e nasce MANUALE, in BOZZA, col totale dichiarato
--    4) modificare una colonna che l'operatore non compila: E_CAMPO_NON_AMMESSO
--    5) modificare la bozza: passa, e rende le colonne scritte
--    6) ⭐ la data contabile in un altro anno: E_CONTABILE_ANNO_IMMUTABILE
--    7) ⭐ B modifica la distinta di A: E_CONTABILE_NON_TROVATA
--    8) chiedere CHIUSA: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--    9) uno stato che il catalogo non ha: E_PAGAMENTI_CHIAMATA_NON_VALIDA
--  10a) il dichiarato torna vuoto (la quadratura non c'entra qui)
--   10) valida: la distinta e' VALIDATA
--  10b) chiedere lo stato che ha gia': nessun passaggio, nessun rifiuto
--   11) la testata di una VALIDATA non si modifica: E_CONTABILE_NON_MODIFICABILE
--   12) riapri e annulla: la distinta e' ANNULLATA
--   13) ⭐ sotto uno stato finale nessuna colonna cambia: E_CONTABILE_FINALE_IMMUTABILE
--   14) ⭐ B cambia lo stato della distinta di A: E_CONTABILE_NON_TROVATA
--   15) nascita: una MANUALE non nasce VALIDATA (registrabile): E_CONTABILE_NASCITA_NON_AMMESSA
--   16) nascita: una AUTOMATICA non nasce: E_CONTABILE_NASCITA_NON_AMMESSA
--   17) nascita: nessuna nasce CHIUSA: E_CONTABILE_NASCITA_NON_AMMESSA
--   18) nascita: una GENERATA nasce VALIDATA (la distinta del fondo)
--  18a) ⭐ il verbo su un centro interno (compensazioni): E_CONTABILE_CENTRO_INTERNO
--  18b) ⭐ …e sul centro dei fondi fattura
--  18c) ⭐ una AUTOMATICA su un centro interno: parla il centro, non la nascita
--  18d) una GENERATA sul centro interno nasce
--  18e) controllo: il verbo sul centro della banca passa
--   19) ⭐ il centro non cambia: E_CONTABILE_IDENTITA_IMMUTABILE
--   20) ⭐ l'origine non cambia: E_CONTABILE_IDENTITA_IMMUTABILE
--   21) ⭐ il codice non cambia: E_CODICE_NON_MODIFICABILE
--   22) ⭐ il legame col lotto di un'altra azienda: E_CONTABILE_LOTTO_ALTRA_AZIENDA
--   23) ⭐ S-B1: il get-or-create non riusa la distinta di una correzione
--  23b) controllo: senza l'atto, la GENERATA in bozza si riusa
--  23c) ⭐ S-B1: il get-or-create non riusa la distinta di un atto di sistemazione
--   24) ⭐ il ripensamento: B sulla distinta di A risponde E_CONTABILE_NON_TROVATA
--   25) ⭐ il sync: B sulla fattura di A risponde E_FATTURA_NON_TROVATA
--   26) ⭐ il sync spegne le GUC di porta solo per la chiamata: il chiamante le ritrova com'erano
--   27) ⭐ …anche quando il sync solleva e il chiamante prende l'errore
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- Due aziende, ciascuna col suo operatore.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(37);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cat AS
SELECT (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                               AS valuta_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1)   AS centro_banca_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'COMPENSAZIONI' ORDER BY c.id LIMIT 1) AS centro_altro_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'VALIDATA')                                            AS st_validata,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'CHIUSA')                                              AS st_chiusa;

CREATE TEMP TABLE tmp_a AS
SELECT c.billing_account_id, c.utility_id, c.soggetto_ruolo_id AS cliente_sr
  FROM dbops.fn_pgtap_crea_cliente_ba('distinta giro 2a A', NULL,
                                      (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
ALTER TABLE tmp_a ADD COLUMN fattura_id bigint, ADD COLUMN contabile_id bigint;

WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(),
         m.soggetto_ruolo_id, a.billing_account_id, k.tipo_doc_fiscale_id, k.valuta_id,
         a.utility_id, 100.00, jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a')
    FROM _mondi m, tmp_a a, tmp_cat k
   WHERE m.lato = 'A'
  RETURNING id
)
UPDATE tmp_a SET fattura_id = (SELECT id FROM ins);

-- Le istruzioni da provare.
CREATE OR REPLACE FUNCTION pg_temp.apri() RETURNS text LANGUAGE sql AS $f$
  SELECT format('UPDATE tmp_a SET contabile_id = pagamenti.fn_apri_distinta(%s, script.fn_data_operativa(), NULL, 150.00)',
                (SELECT centro_banca_id FROM tmp_cat));
$f$;
CREATE OR REPLACE FUNCTION pg_temp.modifica(p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_modifica_distinta(%s, %L::jsonb)', (SELECT contabile_id FROM tmp_a), p_dati);
$f$;
CREATE OR REPLACE FUNCTION pg_temp.stato(p_stato text) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_cambia_stato_distinta(%s, %L)', (SELECT contabile_id FROM tmp_a), p_stato);
$f$;
CREATE OR REPLACE FUNCTION pg_temp.scrivi(p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass, %L::jsonb, jsonb_build_object('id', %s))$q$,
                p_dati, (SELECT contabile_id FROM tmp_a));
$f$;
CREATE OR REPLACE FUNCTION pg_temp.nasce(p_stato text, p_origine text) RETURNS text LANGUAGE sql AS $f$
  SELECT format($q$SELECT dbops.fn_pgtap_apri_distinta(
                     p_centro_riscossione_id => %s, p_data_contabile => script.fn_data_operativa() + 3,
                     p_codice_stato_interno  => %L, p_origine => %L,
                     p_meta => jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a'))$q$,
                (SELECT centro_banca_id FROM tmp_cat), p_stato, p_origine);
$f$;

-- ============================================================
-- 1 La forma
-- ============================================================
SELECT is(
  (SELECT count(*)::integer FROM pg_catalog.pg_proc p
    WHERE p.oid IN ('pagamenti.fn_apri_distinta'::regproc,
                    'pagamenti.fn_modifica_distinta'::regproc,
                    'pagamenti.fn_cambia_stato_distinta'::regproc,
                    'pagamenti.fn_ripensa_righe'::regproc,
                    'vendite.fn_sync_contabili_fondo_fattura'::regproc)
      AND p.prosecdef
      AND EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%')),
  5,
  '1) i quattro verbi e il sync: SECURITY DEFINER, search_path fissato');

-- ============================================================
-- 2-7 Aprire e modificare
-- ============================================================
DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'LETTURA');
END $lv$;
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.apri()), 'E_PERMESSO_NEGATO',
  '2) con LETTURA sull''area aprire una distinta rifiuta');

DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'TUTTO');
END $lv$;
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.apri()), NULL::text, '3a) con TUTTO la distinta si apre');

SELECT is(
  (SELECT format('%s|%s|%s', c.origine, s.codice_interno, c.importo_dichiarato)
     FROM pagamenti.vendite_contabili c
     JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
    WHERE c.id = (SELECT contabile_id FROM tmp_a)),
  'MANUALE|BOZZA|150.00',
  '3) con TUTTO la distinta nasce MANUALE, in BOZZA, col totale dichiarato');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica(
          jsonb_build_object('centro_riscossione_id', (SELECT centro_altro_id FROM tmp_cat)))),
  'E_CAMPO_NON_AMMESSO',
  '4) modificare una colonna che l''operatore non compila: rifiutato');

SELECT is(
  pagamenti.fn_modifica_distinta((SELECT contabile_id FROM tmp_a),
                                 jsonb_build_object('importo_dichiarato', 120.00)) ->> 'importo_dichiarato',
  '120.00',
  '5) modificare la bozza: passa, e rende le colonne scritte');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica(
          jsonb_build_object('data_contabile', (script.fn_data_operativa() + interval '1 year')::date))),
  'E_CONTABILE_ANNO_IMMUTABILE',
  '6) la data contabile in un altro anno: il numero e'' del registro di quell''anno');

DO $ctxb$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'pagamenti', 'TUTTO');
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'registra_distinta');
END $ctxb$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica(jsonb_build_object('importo_dichiarato', 1.00))),
  'E_CONTABILE_NON_TROVATA',
  '7) B modifica la distinta di A: per B non esiste');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.stato('VALIDATA')),
  'E_CONTABILE_NON_TROVATA',
  '14) B cambia lo stato della distinta di A: per B non esiste');

SELECT is(dbops.fn_pgtap_codice_errore(
          format($q$SELECT * FROM pagamenti.fn_ripensa_righe(%s, '[{"contabile_riga_id": 1, "destinazioni": []}]'::jsonb, 'pgtap')$q$,
                 (SELECT contabile_id FROM tmp_a))),
  'E_CONTABILE_NON_TROVATA',
  '24) il ripensamento: B sulla distinta di A, che per B non esiste');

SELECT is(dbops.fn_pgtap_codice_errore(
          format('SELECT * FROM vendite.fn_sync_contabili_fondo_fattura(%s)', (SELECT fattura_id FROM tmp_a))),
  'E_FATTURA_NON_TROVATA',
  '25) il sync: B sulla fattura di A, che per B non esiste');

-- Il lotto di B, per il legame del 22: nasce nell'azienda di chi agisce.
CREATE TEMP TABLE tmp_lotto_b AS
SELECT l.lotto_id FROM dbops.fn_pgtap_crea_lotto('distinta giro 2a B') l;

DO $ctxa$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
END $ctxa$;

-- ============================================================
-- 8-13 Lo stato
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.stato('CHIUSA')), 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '8) chiedere CHIUSA: una distinta si chiude registrandola');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.stato('NON_ESISTE')), 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '9) uno stato che il catalogo non ha: chiamata non valida');

-- La quadratura: il dichiarato (120) contro le righe (nessuna) la renderebbe invalida.
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica(jsonb_build_object('importo_dichiarato', NULL))),
  NULL::text, '10a) il dichiarato torna vuoto: sul manuale e'' facoltativo');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.stato('VALIDATA')), NULL::text,
  '10) valida: la distinta passa a VALIDATA');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.stato('VALIDATA')), NULL::text,
  '10b) chiedere lo stato che la distinta ha gia'': non e'' un passaggio, nessun guard lo giudica');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.modifica(jsonb_build_object('importo_dichiarato', 1.00))),
  'E_CONTABILE_NON_MODIFICABILE',
  '11) la testata di una VALIDATA non si modifica: prima la si riporta in bozza');

DO $st$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT contabile_id FROM tmp_a), 'BOZZA');
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT contabile_id FROM tmp_a), 'ANNULLATA');
END $st$;
SELECT is(
  (SELECT s.codice_interno FROM pagamenti.vendite_contabili c
     JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
    WHERE c.id = (SELECT contabile_id FROM tmp_a)),
  'ANNULLATA',
  '12) riapri e annulla: la distinta e'' ANNULLATA');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.scrivi(
          jsonb_build_object('data_registrazione', script.fn_data_operativa() + 1))),
  'E_CONTABILE_FINALE_IMMUTABILE',
  '13) sotto uno stato finale nessuna colonna cambia');

-- ============================================================
-- 15-18 La nascita
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce('VALIDATA', 'MANUALE')), 'E_CONTABILE_NASCITA_NON_AMMESSA',
  '15) una MANUALE non nasce VALIDATA: «ho finito» e'' il gesto dell''operatore');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce('BOZZA', 'AUTOMATICA')), 'E_CONTABILE_NASCITA_NON_AMMESSA',
  '16) una AUTOMATICA non nasce finche'' non c''e'' l''import');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce('CHIUSA', 'GENERATA')), 'E_CONTABILE_NASCITA_NON_AMMESSA',
  '17) nessuna distinta nasce CHIUSA: ci si arriva registrando');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce('VALIDATA', 'GENERATA')), NULL::text,
  '18) una GENERATA nasce VALIDATA: e'' la distinta del fondo');

-- Il centro interno si cerca dalla bandiera, non dal nome: e' la bandiera che decide.
CREATE OR REPLACE FUNCTION pg_temp.apri_su(p_centro_id bigint) RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_apri_distinta(%s, script.fn_data_operativa() + 6)', p_centro_id);
$f$;
CREATE OR REPLACE FUNCTION pg_temp.nasce_interna(p_stato text, p_origine text) RETURNS text LANGUAGE sql AS $f$
  SELECT format($q$SELECT dbops.fn_pgtap_apri_distinta(
                     p_centro_riscossione_id => %s, p_data_contabile => script.fn_data_operativa() + 6,
                     p_codice_stato_interno  => %L, p_origine => %L,
                     p_meta => jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a'))$q$,
                (SELECT c.id FROM pagamenti.centri_riscossione c WHERE c.is_compensazione), p_stato, p_origine);
$f$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.apri_su(
          (SELECT c.id FROM pagamenti.centri_riscossione c WHERE c.is_compensazione))),
  'E_CONTABILE_CENTRO_INTERNO',
  '18a) l''operatore non apre una distinta sul centro delle compensazioni');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.apri_su(
          (SELECT c.id FROM pagamenti.centri_riscossione c WHERE c.is_fondo_fattura))),
  'E_CONTABILE_CENTRO_INTERNO',
  '18b) ne'' sul centro dei fondi fattura');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce_interna('BOZZA', 'AUTOMATICA')),
  'E_CONTABILE_CENTRO_INTERNO',
  '18c) nemmeno una distinta arrivata da un file sta su un centro interno');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.nasce_interna('BOZZA', 'GENERATA')), NULL::text,
  '18d) una distinta prodotta dal sistema su un centro interno nasce');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.apri_su((SELECT centro_banca_id FROM tmp_cat))), NULL::text,
  '18e) controllo: sul centro della banca la stessa chiamata passa');

-- ============================================================
-- 19-22 L'identita' e il legame (dalle fixture: nessun verbo li cambia)
-- ============================================================
CREATE TEMP TABLE tmp_gen AS
SELECT dbops.fn_pgtap_apri_distinta(
         p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_cat),
         p_data_contabile        => script.fn_data_operativa() + 5,
         p_meta                  => jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a')) AS id;

CREATE OR REPLACE FUNCTION pg_temp.scrivi_gen(p_dati jsonb) RETURNS text LANGUAGE sql AS $f$
  SELECT format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass, %L::jsonb, jsonb_build_object('id', %s))$q$,
                p_dati, (SELECT id FROM tmp_gen));
$f$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.scrivi_gen(
          jsonb_build_object('centro_riscossione_id', (SELECT centro_altro_id FROM tmp_cat)))),
  'E_CONTABILE_IDENTITA_IMMUTABILE',
  '19) il centro di una distinta non cambia');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.scrivi_gen(jsonb_build_object('origine', 'MANUALE'))),
  'E_CONTABILE_IDENTITA_IMMUTABILE',
  '20) la strada da cui una distinta nasce non cambia');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.scrivi_gen(jsonb_build_object('codice', 'PGTAP-ALTRO-CODICE'))),
  'E_CODICE_NON_MODIFICABILE',
  '21) il numero di una distinta non si riscrive');

SELECT is(dbops.fn_pgtap_codice_errore(format(
          $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_lotti'::regclass,
               jsonb_build_object('contabile_id', %s, 'lotto_id', %s))$q$,
          (SELECT id FROM tmp_gen), (SELECT lotto_id FROM tmp_lotto_b))),
  'E_CONTABILE_LOTTO_ALTRA_AZIENDA',
  '22) una distinta di A non si lega a un lotto di B');

-- ============================================================
-- 23 S-B1: la chiave di riuso
-- ============================================================
-- Una distinta MANUALE in bozza di A, nel giorno di dopodomani, che corregge un'altra:
-- per tutto il resto e' quella che il get-or-create riuserebbe.
CREATE TEMP TABLE tmp_corr AS
SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
          jsonb_build_object(
            'centro_riscossione_id', (SELECT centro_banca_id FROM tmp_cat),
            'emittente_soggetto_ruolo_id', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
            'data_contabile', script.fn_data_operativa() + 2,
            'data_registrazione', script.fn_data_operativa(),
            'origine', 'MANUALE',
            'contabile_corretta_id', (SELECT id FROM tmp_gen),
            'meta', jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a'))) ->> 'id')::bigint AS id;

SELECT isnt(
  pagamenti.fn_apri_distinta((SELECT centro_banca_id FROM tmp_cat), script.fn_data_operativa() + 2),
  (SELECT id FROM tmp_corr),
  '23) il get-or-create non riusa la distinta di una correzione: e'' un documento proprio');

-- La distinta di un atto di sistemazione nasce GENERATA in BOZZA, senza lotto
-- (pagamenti.fn_conferma_sistemazione): la stessa chiave di una GENERATA in bozza
-- chiesta al get-or-create. Prima il controllo che senza l'atto la si riuserebbe.
CREATE OR REPLACE FUNCTION pg_temp.gen_bozza() RETURNS bigint LANGUAGE sql AS $f$
  SELECT dbops.fn_pgtap_apri_distinta(
           p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_cat),
           p_data_contabile        => script.fn_data_operativa() + 4,
           p_meta                  => jsonb_build_object('test_scope', 'pgtap_distinta_giro_2a'));
$f$;
CREATE TEMP TABLE tmp_atto AS SELECT pg_temp.gen_bozza() AS contabile_id;

SELECT is(pg_temp.gen_bozza(), (SELECT contabile_id FROM tmp_atto),
  '23b) controllo: senza l''atto la GENERATA in bozza dello stesso giorno si riusa');

-- L'atto nasce in BOZZA e si conferma con la sua distinta, come fa
-- pagamenti.fn_conferma_sistemazione (chk_sistemazioni_eseguita).
DO $atto$
DECLARE v_atto bigint;
BEGIN
  v_atto := (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sistemazioni'::regclass,
               jsonb_build_object(
                 'destinazione', 'RIMBORSO', 'importo', 10,
                 'cliente_soggetto_ruolo_id', (SELECT cliente_sr FROM tmp_a),
                 'emittente_soggetto_ruolo_id', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                 'fattura_origine_id', (SELECT fattura_id FROM tmp_a),
                 'motivo', 'pgTAP distinta giro 2a: la distinta dell''atto')) ->> 'id')::bigint;
  PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sistemazioni'::regclass,
            jsonb_build_object('stato', 'CONFERMATA', 'data_esecuzione', now(),
                               'contabile_id', (SELECT contabile_id FROM tmp_atto)),
            jsonb_build_object('id', v_atto));
END $atto$;

SELECT isnt(pg_temp.gen_bozza(), (SELECT contabile_id FROM tmp_atto),
  '23c) il get-or-create non riusa la distinta di un atto di sistemazione: e'' dell''atto');

-- ============================================================
-- 26 Il sync spegne le GUC di porta
-- ============================================================
DO $guc$ BEGIN
  PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', 'on', true);
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', 'on', true);
  PERFORM vendite.fn_sync_contabili_fondo_fattura((SELECT fattura_id FROM tmp_a));
END $guc$;

SELECT is(
  concat_ws('|', current_setting('zeroerp.allow_contabile_riga_delete_override', true),
                 current_setting('zeroerp.maintenance_reset_lotto_draft', true)),
  'on|on',
  '26) il chiamante ritrova le sue GUC com''erano: il sync le spegne per la chiamata, non per il resto della transazione');

-- Il sync di B sulla fattura di A solleva dopo aver spento le GUC (il perimetro
-- viene dopo lo spegnimento): il chiamante prende l'errore e le ritrova.
DO $guc_err$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
  BEGIN
    PERFORM vendite.fn_sync_contabili_fondo_fattura((SELECT fattura_id FROM tmp_a));
  EXCEPTION WHEN raise_exception THEN
    NULL;
  END;
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
END $guc_err$;

SELECT is(
  concat_ws('|', current_setting('zeroerp.allow_contabile_riga_delete_override', true),
                 current_setting('zeroerp.maintenance_reset_lotto_draft', true)),
  'on|on',
  '27) anche dopo un errore preso dal chiamante: lo spegnimento si annulla con la sottotransazione');

-- Il contesto non resta acceso sul resto del file.
DO $guc0$ BEGIN
  PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
END $guc0$;

SELECT * FROM finish();
ROLLBACK;
