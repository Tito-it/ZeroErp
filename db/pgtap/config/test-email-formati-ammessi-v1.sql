-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i formati di file che una mail ammette come allegato stanno nel
--   database, col vocabolario comune dei formati, e si leggono soltanto.
-- Oggetti:
--   config.email_formati_ammessi; config.formati_file.
--
-- Elenco test (plan 8):
--   La lista
--   1) la mail ammette PDF, Word, Excel, JPEG, PNG, GIF, testo e CSV
--   2) ... e a ciascuno corrisponde il suo tipo MIME
--   3) i formati delle sole stampe e dei modelli (SVG, WEBP, CSS) non entrano
--   La forma
--   4) il formato e' una chiave verso il vocabolario, che non si cancella sotto
--   5) un formato si ammette una volta sola
--   6) la lista non ha storico
--   La sola lettura
--   7) all'applicazione solo SELECT
--   8) come applicazione, una scrittura risponde 42501
--
-- Scopo:
--  - 1-3 leggono il catalogo di seed, che e' il contratto (80_data): non c'e'
--    un mondo da costruire, la lista e' la stessa per ogni azienda.
--  - 7 e' la terza sede della postura (linee-guida-sql §11.8): il forward
--    90_end/20261219-33, il loop 90_end/ci_apply/20260205-41 e il provisioning
--    devono dire la stessa cosa, e su un database ricostruito da zero lo dice
--    solo questo test.
--  - Il rifiuto di un allegato in un formato non elencato lo prova il test del
--    controllo sugli allegati, non questo.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- La lista
-- ============================================================
-- 1
SELECT is(
  (SELECT string_agg(ff.codice_interno, ',' ORDER BY ff.codice_interno)
     FROM config.email_formati_ammessi ea
     JOIN config.formati_file ff ON ff.id = ea.formato_file_id),
  'CSV,DOC,DOCX,GIF,JPEG,PDF,PNG,TXT,XLS,XLSX',
  '1) la mail ammette PDF, Word, Excel, JPEG, PNG, GIF, testo e CSV');

-- 2
SELECT is(
  (SELECT string_agg(ff.codice_interno || '=' || ff.mime_type, ' ' ORDER BY ff.codice_interno)
     FROM config.email_formati_ammessi ea
     JOIN config.formati_file ff ON ff.id = ea.formato_file_id),
  'CSV=text/csv'
  ' DOC=application/msword'
  ' DOCX=application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  ' GIF=image/gif'
  ' JPEG=image/jpeg'
  ' PDF=application/pdf'
  ' PNG=image/png'
  ' TXT=text/plain'
  ' XLS=application/vnd.ms-excel'
  ' XLSX=application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  '2) a ogni formato ammesso corrisponde il suo tipo MIME');

-- 3
SELECT is(
  (SELECT count(*)::int
     FROM config.email_formati_ammessi ea
     JOIN config.formati_file ff ON ff.id = ea.formato_file_id
    WHERE ff.codice_interno IN ('SVG', 'WEBP', 'CSS')),
  0,
  '3) SVG, WEBP e CSS restano formati delle stampe e dei modelli');

-- ============================================================
-- La forma
-- ============================================================
-- 4
SELECT is(
  (SELECT c.confrelid::regclass::oid = 'config.formati_file'::regclass::oid
          AND c.confdeltype = 'r' AND c.confupdtype = 'r'
     FROM pg_catalog.pg_constraint c
    WHERE c.conrelid = 'config.email_formati_ammessi'::regclass
      AND c.conname = 'fk_email_formati_ammessi_formato'),
  true,
  '4) il formato e'' una FK RESTRICT verso config.formati_file');

-- 5
SELECT is(
  (SELECT pg_catalog.pg_get_constraintdef(c.oid)
     FROM pg_catalog.pg_constraint c
    WHERE c.conrelid = 'config.email_formati_ammessi'::regclass
      AND c.conname = 'uq_email_formati_ammessi_formato'),
  'UNIQUE (formato_file_id)',
  '5) un formato si ammette una volta sola');

-- 6
SELECT is(
  to_regclass('storico.email_formati_ammessi') IS NULL,
  true,
  '6) la lista non ha storico');

-- ============================================================
-- La sola lettura
-- ============================================================
-- 7
SELECT is(
  (SELECT string_agg(p, ', ' ORDER BY p)
     FROM unnest(ARRAY['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p
    WHERE has_table_privilege('zeroerp_app', 'config.email_formati_ammessi', p)
          IS DISTINCT FROM (p = 'SELECT')),
  NULL,
  '7) all''applicazione solo SELECT');

-- 8
SELECT throws_ok(
  $$UPDATE config.email_formati_ammessi SET id = id WHERE false$$,
  '42501',
  NULL,
  '8) come applicazione, una scrittura risponde 42501');

SELECT * FROM finish();
ROLLBACK;
