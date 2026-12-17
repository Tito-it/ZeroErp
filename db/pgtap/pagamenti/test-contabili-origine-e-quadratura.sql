-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: origine della distinta, quadratura col dichiarato, distinta per operatore
--
-- Presidia i passi S1-18, S1-19 e S1-22 del lotto 2 del cantiere incassi.
--
-- Elenco test (plan 8):
-- 1) Il vocabolario di origine è a TRE valori
-- 2) Una AUTOMATICA senza totale dichiarato è rifiutata (il vincolo, dal catalogo: oggi una AUTOMATICA non nasce)
-- 3) Una GENERATA con un totale dichiarato è rifiutata
-- 4) 🔴 S1-22: validare con un dichiarato che non quadra è rifiutato
-- 5) ⚠️ La quadratura conta anche le righe SCARTATE
-- 6) Senza dichiarato non si controlla niente
-- 7) 🔴 S1-19: due operatori aprono DUE distinte manuali, non una
-- 8) 🔴 Riaprire in BOZZA una distinta non manuale è rifiutato
--
-- Scopo:
--  - il test 5 è il più importante e il meno ovvio: se una riga scartata uscisse
--    dalla somma, il PRIMO SCARTO romperebbe la quadratura di una distinta sana.
--    La quadratura dice «abbiamo letto tutto ciò che c'era», non «tutto è nostro»;
--  - il test 7 è la prova che il lock chiesto non serve: due operatori non
--    condividono una distinta manuale, quindi non c'è niente da contendere;
--  - il test 8 presidia una regola che la MATRICE non porta: VALIDATA -> BOZZA è
--    seminata come ammessa, e la restrizione a MANUALE vive nel guard. Chi legge
--    la sola matrice non la vede.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

CREATE TEMP TABLE tmp_coq AS
SELECT
  (SELECT c.id FROM pagamenti.centri_riscossione c WHERE c.codice_interno = 'BANCA') AS centro_id,
  -- ⭐ Rev 2026-09-18 (D20-a): le righe della fixture sono SOSPESE, non piu'
  --   DA_ABBINARE — una riga non lavorata non entra in VALIDATA, e qui la
  --   posta e' la QUADRATURA, non il lavoro non finito. Quel motivo ha il suo
  --   presidio in test-contabile-validabile-v1.
  (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
    WHERE s.codice_interno = 'SOSPESA')                                              AS st_sospesa,
  (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
    WHERE s.codice_interno = 'SCARTATA')                                             AS st_scartata,
  (SELECT s.id FROM pagamenti.vendite_contabili_stati s
    WHERE s.codice_interno = 'VALIDATA')                                             AS st_validata,
  (SELECT s.id FROM pagamenti.vendite_contabili_stati s
    WHERE s.codice_interno = 'BOZZA')                                                AS st_bozza;

-- ============================================================
-- 1) Il vocabolario è a tre
-- ============================================================
SELECT is(
  (SELECT count(*)::int FROM pg_constraint
    WHERE conrelid = 'pagamenti.vendite_contabili'::regclass
      AND conname = 'chk_vendite_contabili_origine'
      AND pg_get_constraintdef(oid) LIKE '%GENERATA%'),
  1,
  'origine ammette anche GENERATA: il sync dei fondi non e'' ne'' manuale ne'' automatica'
);

-- ============================================================
-- 2) AUTOMATICA senza dichiarato
-- ============================================================
-- ⚠️ Una AUTOMATICA oggi non nasce (guard di nascita, finche' non c'e' l'import:
--   lo prova pagamenti/test-distinta-giro-2a-v1): il vincolo resta come regola per
--   l'import, e si legge dal catalogo.
SELECT is(
  (SELECT count(*)::int FROM pg_constraint
    WHERE conrelid = 'pagamenti.vendite_contabili'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) LIKE '%AUTOMATICA%'
      AND pg_get_constraintdef(oid) LIKE '%importo_dichiarato IS NOT NULL%'),
  1,
  'Una distinta AUTOMATICA deve dichiarare il totale: e'' l''autocontrollo dell''import'
);

-- ============================================================
-- 3) GENERATA con dichiarato
-- ============================================================
SELECT throws_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'centro_riscossione_id', c.centro_id,
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'origine', 'GENERATA', 'importo_dichiarato', 100.00,
             'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb))
    FROM tmp_coq c;
  $$,
  '23514',
  NULL,
  'Una distinta GENERATA non puo'' dichiarare un totale: nessuna sorgente l''ha fatto'
);

-- ============================================================
-- Fixture: una manuale che dichiara 100 e contiene 60 + 30 scartati
-- ============================================================
CREATE TEMP TABLE tmp_coq_dist AS
WITH ins AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'centro_riscossione_id', c.centro_id,
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'origine', 'MANUALE', 'importo_dichiarato', 100.00,
             'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb)) AS riga
    FROM tmp_coq c
)
SELECT (riga ->> 'id')::bigint AS contabile_id FROM ins;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', d.contabile_id,
    'importo', 60.00,
    'stato_id', c.st_sospesa,
    'motivo_sospeso', 'in attesa',
    'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb))
  FROM tmp_coq_dist d, tmp_coq c; END $fx$;

-- ============================================================
-- 4) 🔴 60 dichiarati 100: non quadra
-- ============================================================
SELECT throws_ok(
  $$ SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', (SELECT st_validata FROM tmp_coq)),
           jsonb_build_object('id', (SELECT contabile_id FROM tmp_coq_dist))) $$,
  'P0001',
  NULL,
  'Validare con un totale dichiarato che non quadra e'' rifiutato'
);

-- ============================================================
-- 5) ⚠️ E la riga SCARTATA fa quadrare: quel denaro E' arrivato
--   Se le scartate uscissero dalla somma, il primo scarto romperebbe una
--   distinta sana.
-- ============================================================
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', d.contabile_id,
    'importo', 40.00,
    'stato_id', c.st_scartata,
    'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb))
  FROM tmp_coq_dist d, tmp_coq c; END $fx$;

SELECT lives_ok(
  $$ SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', (SELECT st_validata FROM tmp_coq)),
           jsonb_build_object('id', (SELECT contabile_id FROM tmp_coq_dist))) $$,
  'La quadratura conta anche le righe SCARTATE: quel denaro e'' arrivato comunque'
);

-- ============================================================
-- 6) Senza dichiarato non si controlla niente
-- ============================================================
CREATE TEMP TABLE tmp_coq_libera AS
WITH ins AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'centro_riscossione_id', c.centro_id,
             'data_contabile', script.fn_data_operativa() + 2,
             'data_registrazione', script.fn_data_operativa(),
             'origine', 'MANUALE',
             'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb)) AS riga
    FROM tmp_coq c
)
SELECT (riga ->> 'id')::bigint AS contabile_id FROM ins;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', d.contabile_id,
    'importo', 7.00,
    'stato_id', c.st_sospesa,
    'motivo_sospeso', 'in attesa',
    'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb))
  FROM tmp_coq_libera d, tmp_coq c; END $fx$;

SELECT lives_ok(
  $$ SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', (SELECT st_validata FROM tmp_coq)),
           jsonb_build_object('id', (SELECT contabile_id FROM tmp_coq_libera))) $$,
  'Senza totale dichiarato non si controlla niente: sul manuale e'' facoltativo'
);

-- ============================================================
-- 7) 🔴 S1-19 — due operatori, due distinte
--   ⚠️ Si cambia SOLO la GUC dell'utente applicativo: e' quella che
--   fn_get_or_create_vendite_contabile confronta con user_insert.
-- ============================================================
CREATE TEMP TABLE tmp_coq_op AS
SELECT set_config('app.jwt_user', 'pgtap_operatore_anna', true) AS ignora;

CREATE TEMP TABLE tmp_coq_anna AS
SELECT dbops.fn_pgtap_apri_distinta(
           p_centro_riscossione_id => (SELECT centro_id FROM tmp_coq),
           p_data_contabile        => script.fn_data_operativa() + 3,
           p_origine               => 'MANUALE') AS id;

SELECT set_config('app.jwt_user', 'pgtap_operatore_marco', true);

CREATE TEMP TABLE tmp_coq_marco AS
SELECT dbops.fn_pgtap_apri_distinta(
           p_centro_riscossione_id => (SELECT centro_id FROM tmp_coq),
           p_data_contabile        => script.fn_data_operativa() + 3,
           p_origine               => 'MANUALE') AS id;

SELECT isnt(
  (SELECT id FROM tmp_coq_anna),
  (SELECT id FROM tmp_coq_marco),
  'Due operatori nello stesso giorno e canale ottengono DUE distinte manuali: la contesa non esiste'
);

-- ============================================================
-- 8) 🔴 Riaprire una distinta non manuale
--   VALIDATA -> BOZZA e' in matrice; la restrizione vive nel guard.
-- ============================================================
CREATE TEMP TABLE tmp_coq_gen AS
WITH ins AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'centro_riscossione_id', c.centro_id,
             'data_contabile', script.fn_data_operativa() + 4,
             'data_registrazione', script.fn_data_operativa(),
             'stato_id', c.st_validata, 'origine', 'GENERATA',
             'meta', '{"test_scope":"pgtap_contabili_origine"}'::jsonb)) AS riga
    FROM tmp_coq c
)
SELECT (riga ->> 'id')::bigint AS contabile_id FROM ins;

SELECT is(
  dbops.fn_pgtap_codice_errore(
  $$ SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object('stato_id', (SELECT st_bozza FROM tmp_coq)),
           jsonb_build_object('id', (SELECT contabile_id FROM tmp_coq_gen))) $$),
  'E_CONTABILE_RIAPERTURA_NON_MANUALE',
  'Una distinta non manuale non si riapre: la matrice lo ammette, il guard no'
);

SELECT * FROM finish();
ROLLBACK;
