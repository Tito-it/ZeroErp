-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: le date del mandato SEPA — il guard anagrafiche.trgfn_sepa_mandati_guard
--       e il vincolo chk_sepa_mandati_date di pagamenti.sepa_mandati
--
-- Elenco test (plan 8):
--   Il mandato attivo ha la data di attivazione
--    1) nasce ATTIVO senza la data: E_DATA_ERRATA
--    2) diventa ATTIVO senza la data: E_DATA_ERRATA
--    3) diventa ATTIVO con la data: passa
--   L'ordine delle date
--    4) attivato prima della firma: chk_sepa_mandati_date
--    5) attivato il giorno della firma: passa
--    6) revocato prima dell'attivazione: chk_sepa_mandati_date
--    7) revocato il giorno dell'attivazione: passa, anche senza la data di firma
--    8) una firma futura aggiunta a un mandato gia' attivo: chk_sepa_mandati_date
--
-- ⚠️ Gira come l'applicazione (runner di default). I mandati li scrive la fixture
--   dbops.fn_pgtap_scrivi_pagamenti: l'app li legge soltanto.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- Fixture: un cliente, col suo conto di addebito
-- ============================================================
CREATE TEMP TABLE _cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('mandati date');
CREATE TEMP TABLE _fil AS
SELECT bank_branch_id AS id FROM dbops.fn_pgtap_crea_filiale_bancaria('mandati date');

CREATE TEMP TABLE _conto AS
WITH ins AS (
  INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo)
  SELECT dbops.fn_pgtap_iban(id, 'MANDATIDATE'), id, true FROM _fil
  RETURNING id
)
SELECT id FROM ins;

-- Padre e figlio in due istruzioni: la policy del legame deve vedere il conto.
CREATE TEMP TABLE _legame AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
      (soggetto_ruolo_id, conto_bancario_id, uso, predefinito)
  SELECT c.soggetto_ruolo_id, k.id, 'PAGAMENTO', false FROM _cli c, _conto k
  RETURNING id
)
SELECT id FROM ins;

-- Un mandato nuovo in IN_VALIDAZIONE; p_altro vince.
CREATE FUNCTION pg_temp.dati(p_umr text, p_altro jsonb) RETURNS jsonb LANGUAGE sql AS $fx$
  SELECT jsonb_build_object('soggetto_ruolo_conto_id', (SELECT id FROM _legame),
                            'billing_account_id', (SELECT billing_account_id FROM _cli),
                            'umr', p_umr, 'schema', 'CORE', 'stato', 'IN_VALIDAZIONE') || p_altro
$fx$;

CREATE FUNCTION pg_temp.esito_nasce(p_umr text, p_altro jsonb) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format(
           'SELECT dbops.fn_pgtap_scrivi_pagamenti(''pagamenti.sepa_mandati'', %L::jsonb)',
           pg_temp.dati(p_umr, p_altro)))
$fx$;

CREATE FUNCTION pg_temp.esito_cambia(p_umr text, p_dati jsonb) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format(
           'SELECT dbops.fn_pgtap_scrivi_pagamenti(''pagamenti.sepa_mandati'', %L::jsonb, %L::jsonb)',
           p_dati, jsonb_build_object('id', (SELECT m.id FROM pagamenti.sepa_mandati m WHERE m.umr = p_umr))))
$fx$;

CREATE TEMP TABLE _mandato AS
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sepa_mandati', pg_temp.dati('PGTAP-DATE-1', '{}')) AS riga;

-- ============================================================
-- 1-3) Il mandato attivo ha la data di attivazione
-- ============================================================
SELECT is(pg_temp.esito_nasce('PGTAP-DATE-2', '{"stato": "ATTIVO"}'), 'E_DATA_ERRATA',
  '1) un mandato non nasce ATTIVO senza la data di attivazione');

SELECT is(pg_temp.esito_cambia('PGTAP-DATE-1', '{"stato": "ATTIVO"}'), 'E_DATA_ERRATA',
  '2) ...e non lo diventa');

SELECT is(pg_temp.esito_cambia('PGTAP-DATE-1', '{"stato": "ATTIVO", "data_attivazione": "2026-03-10"}'), NULL,
  '3) con la data il mandato diventa ATTIVO');

-- ============================================================
-- 4-8) L'ordine delle date: firma, attivazione, revoca
-- ============================================================
SELECT is(
  pg_temp.esito_nasce('PGTAP-DATE-3', '{"data_firma": "2026-03-10", "data_attivazione": "2026-03-09"}'),
  'chk_sepa_mandati_date',
  '4) un mandato non si attiva prima della firma');

SELECT is(
  pg_temp.esito_nasce('PGTAP-DATE-4', '{"data_firma": "2026-03-10", "data_attivazione": "2026-03-10"}'),
  NULL,
  '5) ...il giorno della firma si''');

SELECT is(
  pg_temp.esito_nasce('PGTAP-DATE-5', '{"data_attivazione": "2026-03-10", "data_revoca": "2026-03-09"}'),
  'chk_sepa_mandati_date',
  '6) un mandato non si revoca prima dell''attivazione');

SELECT is(
  pg_temp.esito_nasce('PGTAP-DATE-6', '{"data_attivazione": "2026-03-10", "data_revoca": "2026-03-10"}'),
  NULL,
  '7) ...il giorno dell''attivazione si''');

SELECT is(
  pg_temp.esito_cambia('PGTAP-DATE-1', '{"data_firma": "2026-03-11"}'),
  'chk_sepa_mandati_date',
  '8) una firma successiva all''attivazione non si aggiunge a un mandato attivo');

SELECT * FROM finish();
ROLLBACK;
