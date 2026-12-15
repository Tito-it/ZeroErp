-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: coerenza vendite_movimenti con contabile_riga_id
-- ------------------------------------------------------------
-- Indice test
-- 1) Presenza trigger function trgfn_vendite_movimenti_sync_contabile_from_riga
-- 2) Riferimenti minimi presenti (fattura/BA/centro/stati)
-- 3) Inserimento testate/righe contabili di test
-- 4) Derivazione contabile_id da contabile_riga_id
-- 5) Inserimento coerente con contabile_id manuale == contabile riga
-- 6) Blocco incoerenza contabile_id manuale vs riga
-- 7) Unicita parziale: primo aggancio contabile_riga_id ok
-- 8) Unicita parziale: blocco secondo aggancio stessa contabile_riga_id
--
-- rev 2026-12-14 (brief-db-revisione-pagamenti, giro 2b): il trigger di sync
--   pretende l'importo della riga (E_MOVIMENTO_RIFERIMENTO_INCOERENTE). Il
--   secondo aggancio del caso 8 porta lo stesso importo del primo, cosi' a
--   rifiutarlo e' l'unicita' che il caso prova, non l'importo.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(8);

-- ============================================================
-- 0) Costanti
-- ============================================================
CREATE TEMP TABLE tmp_costanti_vmcr AS
SELECT
  'pgtap_vm_contabile_riga'::text AS test_scope,
  ('VMCR_C1_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'))::text AS codice_contabile_1,
  ('VMCR_C2_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'))::text AS codice_contabile_2;

-- ============================================================
-- 1) Presenza trigger function
-- ============================================================
SELECT ok(
  EXISTS (
    SELECT 1
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'pagamenti'
      AND p.proname = 'trgfn_vendite_movimenti_sync_contabile_from_riga'
  ),
  'Presenza trigger function trgfn_vendite_movimenti_sync_contabile_from_riga'
);

-- ============================================================
-- 2) Riferimenti minimi
-- ============================================================
-- ⛔ LA FATTURA SI COSTRUISCE, TUTTA (2026-09-23). Questo blocco faceva gia'
--   la cosa giusta a meta': se una fattura non c'era la scriveva. Ma i suoi
--   mattoni li PESCAVA — il billing account «piu' recente», il registro, il
--   tipo documento, la valuta — e su un database ricostruito `anagrafiche` e
--   `vendite` sono a zero: tutte le colonne uscivano NULL, il ramo `ins`
--   inseriva zero righe per via dei suoi stessi `IS NOT NULL`, e il file
--   moriva sulla RLS di `vendite_contabili_righe` con una fattura che non
--   esisteva.
-- ⭐ Resta la lezione che il blocco portava e che il BB ha ereditato: il
--   registro si ALLINEA all'emittente (`script.fn_pgtap_registro_fattura`),
--   perche' dal 2026-08-30 `trgfn_fatture_guard_registro_emittente` non ammette
--   piu' che i due coincidano per caso.
CREATE TEMP TABLE tmp_fattura_ref AS
SELECT fattura_id, billing_account_id
  FROM dbops.fn_pgtap_crea_fattura('vendite movimenti contabile riga');

-- L'importo e' il caso del test, non del builder.
UPDATE vendite.fatture
   SET totale_a_pagare = 1.00,
       minimo = false,
       meta = meta || jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr))
 WHERE id = (SELECT fattura_id FROM tmp_fattura_ref);

CREATE TEMP TABLE tmp_centro_ref AS
WITH existing AS (
  SELECT c.id
  FROM pagamenti.centri_riscossione c
  WHERE c.attivo IS TRUE
  ORDER BY c.id
  LIMIT 1
), ins AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.centri_riscossione',
      jsonb_build_object(
        'codice', 'VMCR_CENTRO_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'),
        'codice_interno', 'VMCR_TEST',
        'descrizione', 'Centro riscossione test VM contabile riga',
        'is_compensazione', false,
        'is_fondo_fattura', false,
        'attivo', true,
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr)))) ->> 'id')::bigint AS id
    WHERE NOT EXISTS (SELECT 1 FROM existing)
)
SELECT id FROM existing
UNION ALL
SELECT id FROM ins;

CREATE TEMP TABLE tmp_stato_contabile_ref AS
WITH existing AS (
  SELECT s.id
  FROM pagamenti.vendite_contabili_stati s
  WHERE s.attivo IS TRUE
  ORDER BY s.id
  LIMIT 1
), ins AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_stati',
      jsonb_build_object(
        'codice', 'VMCR_STATO_CONT_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'),
        'codice_interno', 'VMCR_ST_CONT',
        'descrizione', 'Stato contabile test VMCR',
        'is_final', false,
        'ordine', 10,
        'attivo', true,
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr)))) ->> 'id')::bigint AS id
    WHERE NOT EXISTS (SELECT 1 FROM existing)
)
SELECT id FROM existing
UNION ALL
SELECT id FROM ins;

CREATE TEMP TABLE tmp_stato_riga_ref AS
WITH existing AS (
  SELECT s.id
  FROM pagamenti.vendite_contabili_righe_stati s
  WHERE s.attivo IS TRUE
  ORDER BY s.id
  LIMIT 1
), ins AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe_stati',
      jsonb_build_object(
        'codice', 'VMCR_STATO_RIGA_' || to_char(clock_timestamp(), 'YYMMDDHH24MISSMS'),
        'codice_interno', 'VMCR_ST_RIGA',
        'descrizione', 'Stato riga test VMCR',
        'is_postabile', true,
        'is_final', false,
        'ordine', 10,
        'attivo', true,
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr)))) ->> 'id')::bigint AS id
    WHERE NOT EXISTS (SELECT 1 FROM existing)
)
SELECT id FROM existing
UNION ALL
SELECT id FROM ins;

SELECT ok(
  (SELECT count(*) = 1 FROM tmp_fattura_ref)
  AND (SELECT fattura_id IS NOT NULL AND billing_account_id IS NOT NULL
       FROM tmp_fattura_ref)
  AND (SELECT count(*) = 1 FROM tmp_centro_ref)
  AND (SELECT count(*) = 1 FROM tmp_stato_contabile_ref)
  AND (SELECT count(*) = 1 FROM tmp_stato_riga_ref),
  'Riferimenti minimi presenti (fattura/BA/centro/stati)'
);

-- ============================================================
-- 3) Setup contabili e righe
-- ============================================================
CREATE TEMP TABLE tmp_contabili AS
-- La testata e' di sola lettura per l'app: le due distinte nascono dalla fixture.
WITH c1 AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'codice', (SELECT codice_contabile_1 FROM tmp_costanti_vmcr),
             'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'stato_id', (SELECT id FROM tmp_stato_contabile_ref),
             'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'contabile_1')))
          ->> 'id')::bigint AS id
), c2 AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'codice', (SELECT codice_contabile_2 FROM tmp_costanti_vmcr),
             'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'stato_id', (SELECT id FROM tmp_stato_contabile_ref),
             'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'contabile_2')))
          ->> 'id')::bigint AS id
), r1 AS (
  INSERT INTO pagamenti.vendite_contabili_righe (
    contabile_id,
    riferimento_ente,
    data_pagamento,
    data_valuta,
    data_operazione,
    importo,
    fattura_id,
    billing_account_id,
    stato_id,
    meta
  )
  SELECT
    (SELECT id FROM c1),
    'VMCR_R1',
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    10.00,
    (SELECT fattura_id FROM tmp_fattura_ref),
    (SELECT billing_account_id FROM tmp_fattura_ref),
    (SELECT id FROM tmp_stato_riga_ref),
    jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'riga_1')
  RETURNING id
), r2 AS (
  INSERT INTO pagamenti.vendite_contabili_righe (
    contabile_id,
    riferimento_ente,
    data_pagamento,
    data_valuta,
    data_operazione,
    importo,
    fattura_id,
    billing_account_id,
    stato_id,
    meta
  )
  SELECT
    (SELECT id FROM c1),
    'VMCR_R2',
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    20.00,
    (SELECT fattura_id FROM tmp_fattura_ref),
    (SELECT billing_account_id FROM tmp_fattura_ref),
    (SELECT id FROM tmp_stato_riga_ref),
    jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'riga_2')
  RETURNING id
)
SELECT
  (SELECT id FROM c1) AS contabile_1_id,
  (SELECT id FROM c2) AS contabile_2_id,
  (SELECT id FROM r1) AS riga_1_id,
  (SELECT id FROM r2) AS riga_2_id;

SELECT ok(
  (SELECT contabile_1_id IS NOT NULL
      AND contabile_2_id IS NOT NULL
      AND riga_1_id IS NOT NULL
      AND riga_2_id IS NOT NULL
   FROM tmp_contabili),
  'Inserimento testate/righe contabili di test'
);

-- ============================================================
-- 4) Derivazione contabile_id da contabile_riga_id
-- ============================================================
CREATE TEMP TABLE tmp_mov_derivato AS
WITH ins AS (
  SELECT (r ->> 'id')::bigint AS id, (r ->> 'contabile_id')::bigint AS contabile_id
    FROM (SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object(
        'fattura_id', (SELECT fattura_id FROM tmp_fattura_ref),
        'billing_account_id', (SELECT billing_account_id FROM tmp_fattura_ref),
        'data_effettiva', script.fn_data_operativa(),
        'data_registrazione', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', 10.00,
        'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
        'contabile_riga_id', (SELECT riga_1_id FROM tmp_contabili),
        'contabile_id', NULL,
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'derivato'))) AS r) x
)
SELECT * FROM ins;

SELECT is(
  (SELECT contabile_id::bigint FROM tmp_mov_derivato),
  (SELECT contabile_1_id::bigint FROM tmp_contabili),
  'Derivazione contabile_id da contabile_riga_id'
);

-- ============================================================
-- 5) Inserimento coerente con contabile_id manuale uguale a riga
-- ============================================================
CREATE TEMP TABLE tmp_mov_coerente AS
WITH ins AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object(
        'fattura_id', (SELECT fattura_id FROM tmp_fattura_ref),
        'billing_account_id', (SELECT billing_account_id FROM tmp_fattura_ref),
        'data_effettiva', script.fn_data_operativa(),
        'data_registrazione', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', 20.00,
        'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
        'contabile_riga_id', (SELECT riga_2_id FROM tmp_contabili),
        'contabile_id', (SELECT contabile_1_id FROM tmp_contabili),
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'coerente'))) ->> 'id')::bigint AS id
)
SELECT * FROM ins;

SELECT is(
  (SELECT count(*)::int FROM tmp_mov_coerente),
  1,
  'Inserimento coerente con contabile_id manuale == contabile riga'
);

-- ============================================================
-- 6) Blocco incoerenza contabile_id manuale vs riga
-- ============================================================
SELECT throws_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object(
        'fattura_id', (SELECT fattura_id FROM tmp_fattura_ref),
        'billing_account_id', (SELECT billing_account_id FROM tmp_fattura_ref),
        'data_effettiva', script.fn_data_operativa(),
        'data_registrazione', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', 30.00,
        'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
        'contabile_riga_id', (SELECT riga_1_id FROM tmp_contabili),
        'contabile_id', (SELECT contabile_2_id FROM tmp_contabili),
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'incoerente')));
  $$,
  'P0001',
  NULL,
  'Blocco incoerenza contabile_id manuale vs riga'
);

-- ============================================================
-- 7) Unicita parziale: primo aggancio stessa riga
-- ============================================================
-- ⚠️ La riga e il movimento in due istruzioni: il movimento lo scrive la
--   fixture, e una riga nata nella stessa istruzione non la vedrebbe.
CREATE TEMP TABLE tmp_riga_3 AS
WITH r3 AS (
  INSERT INTO pagamenti.vendite_contabili_righe (
    contabile_id,
    riferimento_ente,
    data_pagamento,
    data_valuta,
    data_operazione,
    importo,
    fattura_id,
    billing_account_id,
    stato_id,
    meta
  )
  SELECT
    (SELECT contabile_1_id FROM tmp_contabili),
    'VMCR_R3',
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    script.fn_data_operativa(),
    40.00,
    (SELECT fattura_id FROM tmp_fattura_ref),
    (SELECT billing_account_id FROM tmp_fattura_ref),
    (SELECT id FROM tmp_stato_riga_ref),
    jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'riga_3')
  RETURNING id
)
SELECT id FROM r3;

CREATE TEMP TABLE tmp_riga_unica AS
WITH m1 AS (
  SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object(
        'fattura_id', (SELECT fattura_id FROM tmp_fattura_ref),
        'billing_account_id', (SELECT billing_account_id FROM tmp_fattura_ref),
        'data_effettiva', script.fn_data_operativa(),
        'data_registrazione', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', 40.00,
        'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
        'contabile_riga_id', (SELECT id FROM tmp_riga_3),
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'unico_1'))) ->> 'id')::bigint AS id
)
SELECT
  (SELECT id FROM tmp_riga_3) AS riga_3_id,
  (SELECT id FROM m1) AS movimento_1_id;

SELECT is(
  (SELECT count(*)::int FROM tmp_riga_unica WHERE movimento_1_id IS NOT NULL),
  1,
  'Unicita parziale: primo aggancio contabile_riga_id ok'
);

-- ============================================================
-- 8) Unicita parziale: secondo aggancio stessa riga bloccato
-- ============================================================
SELECT throws_ok(
  $$
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object(
        'fattura_id', (SELECT fattura_id FROM tmp_fattura_ref),
        'billing_account_id', (SELECT billing_account_id FROM tmp_fattura_ref),
        'data_effettiva', script.fn_data_operativa(),
        'data_registrazione', script.fn_data_operativa(),
        'data_valuta', script.fn_data_operativa(),
        'importo', 40.00,
        'centro_riscossione_id', (SELECT id FROM tmp_centro_ref),
        'contabile_riga_id', (SELECT riga_3_id FROM tmp_riga_unica),
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_vmcr), 'case', 'unico_2')));
  $$,
  '23505',
  NULL,
  'Unicita parziale: blocco secondo aggancio stessa contabile_riga_id'
);

SELECT * FROM finish();

ROLLBACK;
