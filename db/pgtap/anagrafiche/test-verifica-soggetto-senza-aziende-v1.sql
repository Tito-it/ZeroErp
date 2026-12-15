-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il soggetto che nessuna azienda serve lo verifica il SUPER_ADMIN.
--   anagrafiche.fn_check_verifica_soggetto                      (20261214-43)
--   anagrafiche.fn_verifica_soggetto, che la solleva            (invariato)
--   Brief: brief-db-revisione-anagrafiche-fix §4 M1, §5 D3.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): un soggetto senza billing account,
--   da verificare (come lo lascia un'iscrizione confermata), e un cliente
--   dell'azienda A, da verificare anche lui. Prima della cura il SUPER_ADMIN
--   rispondeva come ogni operatore: 3 e 4 erano rossi.
-- ⭐ La controprova (6): quando un'azienda serve il soggetto, l'eccezione non
--   vale. Il SUPER_ADMIN che lavora sull'azienda B non verifica il cliente di
--   A: una cura troppo larga («il SUPER_ADMIN passa sempre») e' rossa qui.
-- ⚠️ Il billing account senza azienda non si costruisce: ogni billing account
--   nasce col suo collegamento. Lo copre lo stesso ramo (nessuna azienda).
--
-- Elenco test (plan 7):
--   L'operatore
--    1) la check per l'operatore di A sul soggetto senza conti: il motivo
--    2) ⛔ l'operatore di A lo verifica: E_SOGGETTO_VERIFICA_FUORI_AZIENDA
--   Il SUPER_ADMIN
--    3) la check per il SUPER_ADMIN sul soggetto senza conti: nessun motivo
--    4) il SUPER_ADMIN lo verifica: true, e il segno e' spento
--    5) il SUPER_ADMIN senza azienda di lavoro sul cliente di A: nessun motivo
--       (il suo perimetro sono tutte le aziende)
--    6) il SUPER_ADMIN che lavora su B (emittente attivo), sul cliente di A: il motivo
--   L'operatore, sul servito
--    7) l'operatore di A verifica il suo cliente: true
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il contesto lo apre il builder del mondo, e il
--   test lo sposta fra l'operatore di A e il SUPER_ADMIN di fixture.

SELECT plan(7);

-- ============================================================
-- Fixture
-- ============================================================
-- Il mondo dell'azienda A: operatore, contesto aperto su di lui, cliente.
CREATE TEMP TABLE t_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('verifica senza aziende');

-- L'azienda B, dove lavorera' il SUPER_ADMIN del caso 6.
CREATE TEMP TABLE t_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Il soggetto senza conti, creato dall'operatore di A.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_m)); END $ctx$;

CREATE TEMP TABLE t_s AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('SenzaAziende') AS soggetto_id;

SELECT dbops.fn_pgtap_segna_da_verificare((SELECT soggetto_id FROM t_s));
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT cliente_soggetto_id FROM t_m));
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_m), 'anagrafiche', 'TUTTO');

-- ============================================================
-- L'operatore
-- ============================================================
SELECT is(
  (SELECT m -> 0 ->> 'codice'
     FROM (SELECT anagrafiche.fn_check_verifica_soggetto((SELECT soggetto_id FROM t_s)) AS m) x),
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '1) la check per l''operatore di A, sul soggetto che nessuna azienda serve: il motivo');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT anagrafiche.fn_verifica_soggetto(%L)$$, (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '2) l''operatore di A verifica il soggetto senza conti: rifiutato');

-- ============================================================
-- Il SUPER_ADMIN
-- ============================================================
CREATE TEMP TABLE t_ctx AS
SELECT dbops.fn_pgtap_entra_come_super_admin('verifica senza aziende') AS prima;

SELECT is(
  anagrafiche.fn_check_verifica_soggetto((SELECT soggetto_id FROM t_s)),
  '[]'::jsonb,
  '3) la check per il SUPER_ADMIN, sul soggetto che nessuna azienda serve: nessun motivo');

-- ⚠️ La chiamata e la lettura in due istruzioni: dentro una sola, la lettura
--   vede la fotografia di prima del verbo.
CREATE TEMP TABLE t_v AS
SELECT anagrafiche.fn_verifica_soggetto((SELECT soggetto_id FROM t_s)) AS era;

SELECT is(
  (SELECT era::text FROM t_v) || ' '
    || (SELECT s.da_verificare::text FROM anagrafiche.soggetti s WHERE s.id = (SELECT soggetto_id FROM t_s)),
  'true false',
  '4) il SUPER_ADMIN verifica il soggetto senza conti: true, e il segno e'' spento');

-- Nessuna azienda di lavoro: l'emittente attivo lasciato dal contesto
--   dell'operatore di A si svuota, e il perimetro sono tutte le aziende.
SELECT set_config('app.current_emittente_id', '', true);

SELECT is(
  anagrafiche.fn_check_verifica_soggetto((SELECT cliente_soggetto_id FROM t_m)),
  '[]'::jsonb,
  '5) il SUPER_ADMIN senza azienda di lavoro, sul cliente di A: nessun motivo');

-- Il SUPER_ADMIN lavora su B: l'emittente attivo di sessione restringe
--   chiunque, anche lui (script.fn_check_user_emittente_scope). E' la GUC che
--   il backend scrive con l'azienda di lavoro; la whitelist non lo restringe.
SELECT set_config('app.current_emittente_id', (SELECT emittente_fiscale_id FROM t_b)::text, true);

SELECT is(
  (SELECT m -> 0 ->> 'codice'
     FROM (SELECT anagrafiche.fn_check_verifica_soggetto((SELECT cliente_soggetto_id FROM t_m)) AS m) x),
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '6) il SUPER_ADMIN che lavora su B, sul cliente che A serve: il motivo, l''eccezione non vale');

-- L'emittente di lavoro del caso 6 non resta all'operatore di A.
SELECT set_config('app.current_emittente_id', '', true);
SELECT dbops.fn_pgtap_rimetti_contesto((SELECT prima FROM t_ctx));

-- ============================================================
-- L'operatore, sul servito
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_m)); END $ctx$;

SELECT is(
  anagrafiche.fn_verifica_soggetto((SELECT cliente_soggetto_id FROM t_m)),
  true,
  '7) l''operatore di A verifica il cliente che la sua azienda serve: true');

SELECT * FROM finish();
ROLLBACK;
