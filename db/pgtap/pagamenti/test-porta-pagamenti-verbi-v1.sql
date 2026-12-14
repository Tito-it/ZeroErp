-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: i tre verbi della prima meta' della porta di pagamenti chiedono il
--   permesso e rimettono il perimetro: la registrazione, la creazione e la
--   conferma di una sistemazione.
-- Riferimento: brief-db-revisione-pagamenti §13 (giro 1); changeSet
--   20_code/pagamenti/20261212-12 (fn_posta_contabile), -13
--   (fn_conferma_sistemazione), -14 (fn_crea_sistemazione).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - i tre verbi sono SECURITY DEFINER col search_path fissato;
--   - registrare chiede registra_distinta, prima di tutto: senza, E_PERMESSO_NEGATO;
--   - creare e confermare un atto chiedono il livello TUTTO sull'area pagamenti:
--     con LETTURA, E_PERMESSO_NEGATO;
--   - DUE EMITTENTI: la distinta, la fattura e l'atto di un'altra azienda «non ci
--     sono» (E_CONTABILE_NON_TROVATA, E_FATTURA_NON_TROVATA,
--     E_SISTEMAZIONE_NON_TROVATA), anche col permesso;
--   - creato dal verbo, l'atto e' in BOZZA con emittente e cliente della fattura
--     d'origine, che il chiamante non passa;
--   - col permesso e nel perimetro la registrazione arriva al guard di stato
--     (una BOZZA non si registra: E_CONTABILE_NON_REGISTRABILE);
--   - ⭐ PORTE «GUC + proprietario»: la registrazione e la conferma girano come
--     proprietario, e una GUC di porta accesa dal chiamante aprirebbe la porta
--     dentro il verbo. Le due GUC (zeroerp.allow_contabile_riga_delete_override,
--     zeroerp.maintenance_reset_lotto_draft) accese prima della chiamata sono
--     vuote dopo. (rev 2026-12-14, giro 2b di brief-db-revisione-pagamenti: la
--     terza, app.registrazione_tardiva_riga_id, e' uscita con la registrazione
--     tardiva; la registrazione passa dalla fixture
--     dbops.fn_pgtap_registra_distinta, che chiama il verbo come chi la chiama.) ⚠️ Il caso vuole una chiamata RIUSCITA: un errore annulla
--     anche il set_config del verbo, e la GUC tornerebbe accesa comunque.
--
-- ⛔ IL MONDO SI COSTRUISCE: due aziende coi loro operatori
--   (dbops.fn_pgtap_crea_emittente_operatore), senza azioni. Le cose di A si
--   costruiscono nel contesto di A; poi agisce B sulle cose di A.
-- ⚠️ Gira come l'applicazione (runner di default).
--
-- Elenco test (plan 13):
--    1) i tre verbi: SECURITY DEFINER, search_path fissato
--    2) senza registra_distinta la registrazione rifiuta: E_PERMESSO_NEGATO
--    3) col permesso arriva al guard di stato: E_CONTABILE_NON_REGISTRABILE
--    4) con LETTURA sull'area la creazione rifiuta: E_PERMESSO_NEGATO
--    5) con TUTTO l'atto nasce, in BOZZA
--    6) … con emittente e cliente della fattura d'origine
--    7) con LETTURA sull'area la conferma rifiuta: E_PERMESSO_NEGATO
--    8) ⭐ B registra la distinta di A: E_CONTABILE_NON_TROVATA
--    9) ⭐ B crea un atto sulla fattura di A: E_FATTURA_NON_TROVATA
--   10) ⭐ B conferma l'atto di A: E_SISTEMAZIONE_NON_TROVATA
--   11) … e l'atto di A e' ancora in BOZZA
--   12) ⭐ le due GUC di porta accese davanti alla registrazione: spente dopo
--   13) ⭐ … e davanti alla conferma (una compensazione): spente dopo
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- Due aziende, ciascuna col suo operatore.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B' AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: A, per costruirne le cose.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(13);

-- ============================================================
-- Fixture: la fattura di A, gia' incassata oltre il totale, e una sua distinta in bozza
-- ============================================================
CREATE TEMP TABLE tmp_cat AS
SELECT (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                               AS valuta_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1)   AS centro_banca_id;

CREATE TEMP TABLE tmp_a AS
SELECT c.billing_account_id, c.utility_id
  FROM dbops.fn_pgtap_crea_cliente_ba('porta pagamenti A', NULL,
                                      (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;

ALTER TABLE tmp_a ADD COLUMN fattura_id bigint, ADD COLUMN contabile_id bigint, ADD COLUMN atto_id bigint;

WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(),
         m.soggetto_ruolo_id, a.billing_account_id, k.tipo_doc_fiscale_id, k.valuta_id,
         a.utility_id, 100.00, jsonb_build_object('test_scope', 'pgtap_porta_pagamenti')
    FROM _mondi m, tmp_a a, tmp_cat k
   WHERE m.lato = 'A'
  RETURNING id
)
UPDATE tmp_a SET fattura_id = (SELECT id FROM ins);

UPDATE tmp_a SET contabile_id = dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_cat),
    p_data_contabile        => script.fn_data_operativa(),
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_porta_pagamenti'),
    p_origine               => 'MANUALE',
    p_emittente_fiscale_id  => (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'A'));

-- I verbi come istruzioni da provare.
CREATE OR REPLACE FUNCTION pg_temp.posta() RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT * FROM dbops.fn_pgtap_registra_distinta(%s)', (SELECT contabile_id FROM tmp_a));
$f$;
CREATE OR REPLACE FUNCTION pg_temp.crea() RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT pagamenti.fn_crea_sistemazione(%s, %L, %s)',
                (SELECT fattura_id FROM tmp_a), 'RIMBORSO', 10.00);
$f$;
CREATE OR REPLACE FUNCTION pg_temp.conferma() RETURNS text LANGUAGE sql AS $f$
  SELECT format('SELECT * FROM pagamenti.fn_conferma_sistemazione(%s, NULL)', (SELECT atto_id FROM tmp_a));
$f$;

-- ============================================================
-- 1 La forma
-- ============================================================
SELECT is(
  (SELECT count(*)::integer FROM pg_catalog.pg_proc p
    WHERE p.oid IN ('pagamenti.fn_posta_contabile'::regproc,
                    'pagamenti.fn_conferma_sistemazione'::regproc,
                    'pagamenti.fn_crea_sistemazione'::regproc)
      AND p.prosecdef
      AND EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%')),
  3,
  '1) i tre verbi: SECURITY DEFINER, search_path fissato');

-- ============================================================
-- 2-7 Il permesso, nell'azienda di chi agisce
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.posta()), 'E_PERMESSO_NEGATO',
  '2) senza registra_distinta la registrazione rifiuta');

DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'registra_distinta');
END $az$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.posta()), 'E_CONTABILE_NON_REGISTRABILE',
  '3) col permesso e nel perimetro arriva al guard di stato: una BOZZA non si registra');

DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'LETTURA');
END $lv$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea()), 'E_PERMESSO_NEGATO',
  '4) con LETTURA sull''area la creazione dell''atto rifiuta');

DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'TUTTO');
END $lv$;

UPDATE tmp_a SET atto_id = pagamenti.fn_crea_sistemazione(
    (SELECT fattura_id FROM tmp_a), 'RIMBORSO', 10.00, NULL, '  ');

SELECT is(
  (SELECT s.stato || ' / ' || (s.motivo IS NULL)::text
     FROM pagamenti.sistemazioni s WHERE s.id = (SELECT atto_id FROM tmp_a)),
  'BOZZA / true',
  '5) con TUTTO l''atto nasce in BOZZA, e il motivo di soli spazi e'' assente');

SELECT is(
  (SELECT s.emittente_soggetto_ruolo_id = i.emittente_soggetto_ruolo_id
          AND s.cliente_soggetto_ruolo_id = i.cliente_soggetto_ruolo_id
     FROM pagamenti.sistemazioni s,
          script.fn_get_fattura_intestazione((SELECT fattura_id FROM tmp_a)) i
    WHERE s.id = (SELECT atto_id FROM tmp_a)),
  true,
  '6) emittente e cliente dell''atto sono quelli della fattura d''origine');

DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'LETTURA');
END $lv$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.conferma()), 'E_PERMESSO_NEGATO',
  '7) con LETTURA sull''area la conferma rifiuta');

-- ============================================================
-- 8-11 Il perimetro: agisce B, col permesso, sulle cose di A
-- ============================================================
DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctxb$;

DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'registra_distinta');
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'pagamenti', 'TUTTO');
END $az$;

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.posta()), 'E_CONTABILE_NON_TROVATA',
  '8) B registra la distinta di A: non c''e''');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.crea()), 'E_FATTURA_NON_TROVATA',
  '9) B crea un atto sulla fattura di A: non c''e''');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.conferma()), 'E_SISTEMAZIONE_NON_TROVATA',
  '10) B conferma l''atto di A: non c''e''');

DO $ctxa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctxa$;

SELECT is(
  (SELECT s.stato FROM pagamenti.sistemazioni s WHERE s.id = (SELECT atto_id FROM tmp_a))::text,
  'BOZZA',
  '11) l''atto di A e'' ancora in BOZZA');

-- ============================================================
-- 12-13 Le porte «GUC + proprietario»: chi chiama le accende, il verbo le spegne
-- ============================================================
-- Le due GUC accese come le accenderebbe da se' l'applicazione, prima della chiamata.
CREATE OR REPLACE FUNCTION pg_temp.accendi_guc() RETURNS void LANGUAGE sql AS $f$
  SELECT set_config('zeroerp.allow_contabile_riga_delete_override', 'on', true),
         set_config('zeroerp.maintenance_reset_lotto_draft', 'on', true);
$f$;
-- Le due GUC dopo la chiamata, nell'ordine di accendi_guc.
CREATE OR REPLACE FUNCTION pg_temp.guc() RETURNS text LANGUAGE sql AS $f$
  SELECT format('[%s|%s]',
                current_setting('zeroerp.allow_contabile_riga_delete_override', true),
                current_setting('zeroerp.maintenance_reset_lotto_draft', true));
$f$;

-- A torna al livello TUTTO (il 7 lo aveva lasciato a LETTURA); ha gia' registra_distinta.
DO $lv$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'pagamenti', 'TUTTO');
END $lv$;

-- 12) La registrazione deve RIUSCIRE: la distinta vuota di A, portata a VALIDATA,
--     si registra con l'esito NULLA_DA_POSTARE, dopo lo spegnimento.
-- La testata e' di sola lettura per l'app (giro 2a): la valida il verbo della distinta.
DO $vd$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT contabile_id FROM tmp_a), 'VALIDATA');
END $vd$;

SELECT pg_temp.accendi_guc();
CREATE TEMP TABLE tmp_esito_posta AS
SELECT * FROM dbops.fn_pgtap_registra_distinta((SELECT contabile_id FROM tmp_a));

SELECT is(
  (SELECT esito FROM tmp_esito_posta) || ' ' || pg_temp.guc(),
  'NULLA_DA_POSTARE [|]',
  '12) le due GUC di porta accese davanti alla registrazione sono spente dopo');

-- 13) La conferma deve RIUSCIRE: una compensazione dalla fattura di A, sovra-incassata
--     da un movimento della fixture, verso una seconda fattura dello stesso cliente.
ALTER TABLE tmp_a ADD COLUMN fattura_b_id bigint, ADD COLUMN atto_comp_id bigint;

WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(),
         m.soggetto_ruolo_id, a.billing_account_id, k.tipo_doc_fiscale_id, k.valuta_id,
         a.utility_id, 100.00, jsonb_build_object('test_scope', 'pgtap_porta_pagamenti')
    FROM _mondi m, tmp_a a, tmp_cat k
   WHERE m.lato = 'A'
  RETURNING id
)
UPDATE tmp_a SET fattura_b_id = (SELECT id FROM ins);

-- Il sovra-incasso: duecento euro su cento. Il movimento a mano lo scrive la fixture.
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
           jsonb_build_object('fattura_id', a.fattura_id, 'billing_account_id', a.billing_account_id,
                              'data_effettiva', script.fn_data_operativa(),
                              'data_registrazione', script.fn_data_operativa(),
                              'importo', 200.00,
                              'meta', jsonb_build_object('test_scope', 'pgtap_porta_pagamenti')))
  FROM tmp_a a;

UPDATE tmp_a SET atto_comp_id = pagamenti.fn_crea_sistemazione(
    (SELECT fattura_id FROM tmp_a), 'COMPENSAZIONE', 5.00,
    (SELECT fattura_b_id FROM tmp_a), 'pgtap porta pagamenti');

SELECT pg_temp.accendi_guc();
CREATE TEMP TABLE tmp_esito_conferma AS
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto_comp_id FROM tmp_a));

SELECT is(
  ((SELECT contabile_id FROM tmp_esito_conferma) IS NOT NULL)::text || ' ' || pg_temp.guc(),
  'true [|]',
  '13) le due GUC di porta accese davanti alla conferma sono spente dopo');

SELECT * FROM finish();
ROLLBACK;
