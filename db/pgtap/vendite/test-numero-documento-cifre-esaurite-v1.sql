-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il numero del documento si ferma quando finisce le cifre del registro
--       vendite.fn_assegna_numero_documento (20261221-40)
--       Brief: brief-db-revisione-script §8.1.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - fino all'ultimo progressivo che sta nelle cifre il numero si compone;
--   - il progressivo dopo si rifiuta: tagliato ripeterebbe un numero gia'
--     consegnato;
--   - un registro con zero cifre non consegna nessun numero;
--   - il codice e' a catalogo, TECNICO, come quello dei codici.
-- ------------------------------------------------------------
-- Elenco test (plan 5):
-- 1) l'ultimo numero che sta in due cifre: QCE99
-- 2) il numero dopo: E_NUMERO_DOCUMENTO_CIFRE_ESAURITE, con registro, numero e cifre
-- 3) un registro con zero cifre si ferma al primo numero
-- 4) il codice e' a catalogo, TECNICO
-- 5) il gemello: un registro con le cifre che bastano consegna il suo numero
--
-- ⚠️ I verbi stanno in istruzioni separate dalle asserzioni: la numerazione
--   scrive. I registri sono RESO_VENDITA e ORDINE_VENDITA sotto NESSUNA,
--   perche' l'anno non entri nella stringa, e su una utility valorizzata,
--   perche' lo slot «per tutte le utility» e' gia' del provisioning.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(5);

-- ============================================================
-- Fixture: due registri dello stesso emittente, a due e a zero cifre.
-- ============================================================
CREATE TEMP TABLE tmp_cif AS
WITH base AS (
  SELECT r.emittente_soggetto_ruolo_id AS sr,
         (SELECT u.id FROM config.utilities u ORDER BY u.id LIMIT 1) AS ut
    FROM vendite.registri_fatturazione r
   WHERE r.emittente_soggetto_ruolo_id IS NOT NULL
   ORDER BY r.id
   LIMIT 1),
a AS (
  INSERT INTO vendite.registri_fatturazione
      (codice, descrizione, emittente_soggetto_ruolo_id, famiglia_documento,
       prefisso, lunghezza_numero, reset_policy, utility_id)
  SELECT 'PGTAP-CIFRE-2', 'pgTAP cifre: reso a due cifre', base.sr, 'RESO_VENDITA',
         'QCE', 2, 'NESSUNA', base.ut FROM base
  RETURNING id),
b AS (
  INSERT INTO vendite.registri_fatturazione
      (codice, descrizione, emittente_soggetto_ruolo_id, famiglia_documento,
       prefisso, lunghezza_numero, reset_policy, utility_id)
  SELECT 'PGTAP-CIFRE-0', 'pgTAP cifre: ordine a zero cifre', base.sr, 'ORDINE_VENDITA',
         'QCZ', 0, 'NESSUNA', base.ut FROM base
  RETURNING id)
SELECT (SELECT id FROM a) AS reg_a, (SELECT id FROM b) AS reg_b,
       (SELECT sr FROM base) AS sr, (SELECT ut FROM base) AS ut;

-- Il primo numero del registro a due cifre: serve al gemello (test 5).
CREATE TEMP TABLE tmp_cif_primo AS
SELECT v.numero
  FROM tmp_cif t,
       vendite.fn_assegna_numero_documento(
           p_famiglia_documento          => 'RESO_VENDITA',
           p_emittente_soggetto_ruolo_id => t.sr,
           p_data                        => DATE '2126-04-10',
           p_utility_id                  => t.ut) v;

-- Dal secondo al novantanovesimo: l'ultimo resta nella tabella.
CREATE TEMP TABLE tmp_cif_ultimo AS
SELECT v.numero, v.progressivo
  FROM tmp_cif t,
       generate_series(2, 99) g,
       LATERAL vendite.fn_assegna_numero_documento(
           p_famiglia_documento          => 'RESO_VENDITA',
           p_emittente_soggetto_ruolo_id => t.sr,
           p_data                        => DATE '2126-04-10',
           p_utility_id                  => t.ut) v;

-- ============================================================
-- 1/2) Le due cifre: l'ultimo numero passa, quello dopo no
-- ============================================================
SELECT is(
    (SELECT numero FROM tmp_cif_ultimo ORDER BY progressivo DESC LIMIT 1),
    'QCE99',
    '1) L''ultimo progressivo che sta in due cifre si compone: QCE99');

SELECT throws_ok(
    $$ SELECT * FROM vendite.fn_assegna_numero_documento(
           p_famiglia_documento          => 'RESO_VENDITA',
           p_emittente_soggetto_ruolo_id => (SELECT sr FROM tmp_cif),
           p_data                        => DATE '2126-04-10',
           p_utility_id                  => (SELECT ut FROM tmp_cif)) $$,
    'P0001',
    'Il registro PGTAP-CIFRE-2 ha finito le cifre: il numero 100 non sta in 2 cifre.',
    '2) Il progressivo dopo si rifiuta: tagliato sarebbe QCE10, un numero gia'' consegnato');

-- ============================================================
-- 3) Zero cifre: nessun numero
-- ============================================================
SELECT throws_ok(
    $$ SELECT * FROM vendite.fn_assegna_numero_documento(
           p_famiglia_documento          => 'ORDINE_VENDITA',
           p_emittente_soggetto_ruolo_id => (SELECT sr FROM tmp_cif),
           p_data                        => DATE '2126-04-10',
           p_utility_id                  => (SELECT ut FROM tmp_cif)) $$,
    'P0001',
    'Il registro PGTAP-CIFRE-0 ha finito le cifre: il numero 1 non sta in 0 cifre.',
    '3) Un registro con zero cifre non consegna il primo numero: sarebbe il solo prefisso');

-- ============================================================
-- 4) Il catalogo
-- ============================================================
SELECT is(
    (SELECT classe FROM config.codici_errore WHERE codice = 'E_NUMERO_DOCUMENTO_CIFRE_ESAURITE'),
    'TECNICO',
    '4) E_NUMERO_DOCUMENTO_CIFRE_ESAURITE e'' a catalogo, TECNICO');

-- ============================================================
-- 5) Il gemello: dentro le cifre il numero e' quello di prima
-- ============================================================
SELECT is(
    (SELECT numero FROM tmp_cif_primo),
    'QCE01',
    '5) Dentro le cifre il numero si completa come prima: QCE01');

SELECT * FROM finish();

ROLLBACK;
