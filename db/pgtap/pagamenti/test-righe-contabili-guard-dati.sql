-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i due guard sulla riga contabile — bagaglio dello stato e distinta finale
--
-- Presidia i passi S1-6 e S1-7 del lotto 2 del cantiere incassi.
--
-- Elenco test (plan 7):
-- 1) Una riga DA_ABBINARE senza fattura entra: quello stato non pretende niente
-- 2) 🔴 S1-6: una riga ABBINATA senza fattura è rifiutata
-- 3) 🔴 S1-6: una riga ABBINATA senza cliente è rifiutata
-- 4) Una riga ABBINATA completa entra — e la RATA non serve
-- 5) 🔴 S1-7: una riga non si aggiunge sotto una distinta CHIUSA
-- 6) 🔴 S1-7: e nemmeno si SPOSTA sotto una distinta CHIUSA
-- 7) 🔴 S1-20: una distinta con righe pronte non si chiude
--
-- Scopo:
--  - il test 4 presidia una DECISIONE, non un vuoto: la rata resta facoltativa
--    anche su ABBINATA, perché la riga del fondo fattura ha fattura sì e rata no
--    — è un saldo per trasferimento. Se un giorno qualcuno «completasse» il
--    guard aggiungendo la rata, questo test lo fermerebbe;
--  - i test 5 e 6 sono le DUE mosse della porta d'ingresso di C-5: aggiungere e
--    spostare. Chiudere solo la prima lascerebbe l'altra aperta;
--  - il test 7 è la porta d'uscita, quella che capita davvero.
--  - Rev 2026-12-14 (giro 2b della revisione pagamenti): una distinta si chiude
--    solo registrandola (la chiusura pretende la conferma, e la sospesa ferma la
--    chiusura come l'abbinata). Il test 7 asserisce il codice; i test 5 e 6
--    lavorano su una distinta chiusa dalla registrazione.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- ============================================================
-- Fixture
--   ⚠️ Niente LIMIT 1 senza ORDER BY, e la condizione che rende il caso
--   significativo — la fattura dev'essere VISIBILE (la RLS filtra da sé) e
--   avere il billing account — è scelta UNA volta.
-- ============================================================
-- ⛔ LA FATTURA SI COSTRUISCE (2026-09-23). Su un database ricostruito
--   `vendite.fatture` e' a zero: `fattura_id` e `ba_id` uscivano NULL e il
--   caso 4 — «una riga ABBINATA CON fattura e cliente entra» — sbatteva contro
--   il guard che pretende proprio quei due dati. Cioe' il test rosso diceva il
--   vero sul prodotto e il falso su se stesso: non stava misurando il ramo
--   permissivo, stava misurando l'assenza di una fattura.
-- ⚠️ Centro e stati restano pescati: sono seed di `80_data`.
CREATE TEMP TABLE tmp_rcgd_fatt AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('righe contabili guard dati');

CREATE TEMP TABLE tmp_rcgd AS
SELECT
  (SELECT fattura_id         FROM tmp_rcgd_fatt)                               AS fattura_id,
  (SELECT billing_account_id FROM tmp_rcgd_fatt)                               AS ba_id,
  (SELECT c.id FROM pagamenti.centri_riscossione c
    WHERE c.codice_interno = 'BANCA')                                          AS centro_id,
  (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
    WHERE s.codice_interno = 'DA_ABBINARE')                                    AS st_da_abbinare,
  (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
    WHERE s.codice_interno = 'ABBINATA')                                       AS st_abbinata,
  (SELECT s.id FROM pagamenti.vendite_contabili_stati s
    WHERE s.codice_interno = 'VALIDATA')                                       AS st_validata,
  (SELECT s.id FROM pagamenti.vendite_contabili_stati s
    WHERE s.codice_interno = 'CHIUSA')                                         AS st_chiusa;

CREATE TEMP TABLE tmp_rcgd_dist AS
WITH ins0 AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'codice', 'RCGD_A_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'),
             'centro_riscossione_id', r.centro_id,
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb)) AS riga
    FROM tmp_rcgd r
), ins AS (
  SELECT id
    FROM (SELECT r.* FROM ins0, jsonb_populate_record(NULL::pagamenti.vendite_contabili, ins0.riga) r) x
)
SELECT id AS aperta FROM ins;

-- ============================================================
-- 1) DA_ABBINARE senza fattura: quello stato non pretende niente
-- ============================================================
SELECT lives_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', d.aperta,
      'importo', 10.00,
      'stato_id', r.st_da_abbinare,
      'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb))
    FROM tmp_rcgd_dist d, tmp_rcgd r;
  $$,
  'Una riga DA_ABBINARE entra senza fattura: quello stato non pretende l''abbinamento'
);

-- ============================================================
-- 2) 🔴 ABBINATA senza fattura
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', d.aperta,
      'importo', 20.00,
      'billing_account_id', r.ba_id,
      'stato_id', r.st_abbinata,
      'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb))
    FROM tmp_rcgd_dist d, tmp_rcgd r;
  $$),
  'E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO',
  'Una riga ABBINATA senza fattura e'' rifiutata'
);

-- ============================================================
-- 3) 🔴 ABBINATA senza cliente
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', d.aperta,
      'importo', 30.00,
      'fattura_id', r.fattura_id,
      'stato_id', r.st_abbinata,
      'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb))
    FROM tmp_rcgd_dist d, tmp_rcgd r;
  $$),
  'E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO',
  'Una riga ABBINATA senza billing account e'' rifiutata'
);

-- ============================================================
-- 4) ABBINATA completa entra — e la RATA non serve
--   ⚠️ È una DECISIONE: la riga del fondo fattura ha fattura sì e rata no.
-- ============================================================
SELECT lives_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', d.aperta,
      'importo', 40.00,
      'fattura_id', r.fattura_id,
      'billing_account_id', r.ba_id,
      'stato_id', r.st_abbinata,
      'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb))
    FROM tmp_rcgd_dist d, tmp_rcgd r;
  $$,
  'Una riga ABBINATA con fattura e cliente entra: la rata NON e'' richiesta'
);

-- ============================================================
-- 7) 🔴 S1-20 — la distinta ha righe pronte e non si chiude
--   ⚠️ Sta prima dei test 5 e 6 perché quelli hanno bisogno di una distinta
--   GIÀ chiusa, e per chiuderla vanno prima tolte le righe pronte.
-- ============================================================
-- ⭐ Rev 2026-09-18 (D20-a): la riga DA_ABBINARE del test 1 va guardata prima
--   di validare — una riga non lavorata non entra in VALIDATA. Si sospende:
--   il test 1 resta sull'INSERT, la regola nuova ha il suo presidio in
--   test-contabile-validabile-v1.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
    'stato_id', (SELECT id FROM pagamenti.vendite_contabili_righe_stati
    WHERE codice_interno = 'SOSPESA'),
    'motivo_sospeso', 'guardata, in attesa'), jsonb_build_object('contabile_id', (SELECT aperta FROM tmp_rcgd_dist), 'stato_id', (SELECT st_da_abbinare FROM tmp_rcgd))); END $fx$;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', (SELECT st_validata FROM tmp_rcgd)),
           jsonb_build_object('id', (SELECT aperta FROM tmp_rcgd_dist))); END $fx$;

-- ⭐ Rev 2026-12-14 (giro 2b della revisione pagamenti): la chiusura porta la
--   conferma, come la scrive la registrazione, perche' il rifiuto sia quello
--   delle righe e non E_CONTABILE_CHIUSURA_SENZA_CONFERMA. Si asserisce il
--   codice.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', %s, 'data_conferma', %L),
           jsonb_build_object('id', %s))$q$,
    (SELECT st_chiusa FROM tmp_rcgd), script.fn_data_operativa(),
    (SELECT aperta FROM tmp_rcgd_dist))),
  'E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE',
  'Una distinta con righe da registrare non si chiude: si chiude registrandola'
);

-- ⭐ Rev 2026-12-14 (giro 2b): la distinta si chiude registrandola. Sospendere
--   le abbinate non basta piu': anche la sospesa, registrando, diventa
--   movimento (da attribuire).
--   Registrare chiede l'azione registra_distinta all'utente di sessione.
DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'registra_distinta');
END $fx$;

CREATE TEMP TABLE tmp_rcgd_registrazione AS
SELECT * FROM dbops.fn_pgtap_registra_distinta((SELECT aperta FROM tmp_rcgd_dist));

-- ============================================================
-- 5) 🔴 S1-7 — non si AGGIUNGE una riga sotto una distinta chiusa
-- ============================================================
SELECT throws_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', d.aperta,
      'importo', 50.00,
      'stato_id', r.st_da_abbinare,
      'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb))
    FROM tmp_rcgd_dist d, tmp_rcgd r;
  $$,
  'P0001',
  NULL,
  'Una riga non si aggiunge sotto una distinta chiusa'
);

-- ============================================================
-- 6) 🔴 S1-7 — e nemmeno si SPOSTA lì
--   Serve una seconda distinta, aperta, da cui spostare.
-- ============================================================
CREATE TEMP TABLE tmp_rcgd_dist2 AS
WITH ins0 AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'codice', 'RCGD_B_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'),
             'centro_riscossione_id', r.centro_id,
             'data_contabile', script.fn_data_operativa() + 1,
             'data_registrazione', script.fn_data_operativa(),
             'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati"}'::jsonb)) AS riga
    FROM tmp_rcgd r
), ins AS (
  SELECT id
    FROM (SELECT r.* FROM ins0, jsonb_populate_record(NULL::pagamenti.vendite_contabili, ins0.riga) r) x
)
SELECT id AS aperta2 FROM ins;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', d.aperta2,
    'importo', 60.00,
    'stato_id', r.st_da_abbinare,
    'meta', '{"test_scope":"pgtap_righe_contabili_guard_dati","case":"da_spostare"}'::jsonb))
  FROM tmp_rcgd_dist2 d, tmp_rcgd r; END $fx$;

SELECT throws_ok(
  $$ SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('contabile_id', (SELECT aperta FROM tmp_rcgd_dist)),
          (SELECT jsonb_build_object('id', cr.id) FROM pagamenti.vendite_contabili_righe cr
            WHERE cr.meta ->> 'case' = 'da_spostare')) $$,
  'P0001',
  NULL,
  'Una riga non si sposta sotto una distinta chiusa'
);

SELECT * FROM finish();
ROLLBACK;
