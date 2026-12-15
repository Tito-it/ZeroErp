-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: una distinta non si chiude con righe pronte da registrare, e la
--       matrice parla prima della chiusura —
--       pagamenti.trgfn_vendite_contabili_guard_chiusura
--       (trigger trg_vendite_contabili_a10_guard_verifica_chiusura_upd)
--
-- Elenco test (plan 11):
--  1) fixture: una distinta MANUALE in BOZZA con una riga ABBINATA
--  2) ⭐ BOZZA -> CHIUSA con una riga pronta: parla la MATRICE, non la chiusura
--  3) BOZZA -> VALIDATA passa
--  4) 🔴 VALIDATA -> CHIUSA senza conferma: E_CONTABILE_CHIUSURA_SENZA_CONFERMA
--  5) 🔴 VALIDATA -> CHIUSA con la conferma e una riga ABBINATA: E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE
--  6) ...e la distinta e' rimasta VALIDATA, senza conferma
--  7) 🔴 con la riga SOSPESA la chiusura e' ancora rifiutata: la sospesa diventa movimento
--  8) con la riga SCARTATA la chiusura con la conferma passa: la scartata resta
--  9) ...e la distinta e' CHIUSA
-- 10) l'ordine dei guard di stato e' quello dei nomi: transizione, validazione, verifica_chiusura
-- 11) Cleanup
--
-- Scopo:
--  - la regola della chiusura (4-9): una distinta entra in uno stato
--    registrato (is_registrata, CHIUSA) solo come conseguenza della
--    registrazione, che scrive la conferma nello stesso UPDATE (4) e porta
--    altrove ogni riga con codice_interno_alla_registrazione: l'abbinata
--    diventa POSTATA (5), la sospesa DA_ATTRIBUIRE (7). Una riga cosi'
--    lasciata sotto una CHIUSA sparirebbe da tutti i conti. La SCARTATA non
--    diventa movimento e non ferma la chiusura (8);
--  - ⭐ l'ordine (2, 10): i BEFORE ROW scattano in ordine alfabetico di nome.
--    Il trigger della chiusura si chiamava `…_a10_guard_chiusura_upd` e
--    parlava prima della matrice: un passaggio non ammesso verso CHIUSA
--    riceveva «ci sono righe pronte» invece di «passaggio non ammesso». Dal
--    2026-11-03 si chiama `…_a10_guard_verifica_chiusura_upd` e viene dopo.
--    ⚠️ Il test 2 asserisce il CODICE: e' l'unico modo perche' una rinomina
--    futura che rimette la chiusura davanti diventi rossa;
--  - ⚠️ la distinta si INSERISCE diretta, come in
--    test-righe-distinta-annullata-congelate-v1: la chiave di riuso di
--    fn_get_or_create_vendite_contabile potrebbe restituirne una esistente.
--  - ⚠️ MUTAZIONE: col nome vecchio del trigger il test 2 risponde
--    E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE e il 10 e' rosso.
--  - Rev 2026-12-14 (giro 2b della revisione pagamenti): la chiusura pretende
--    la conferma (4) e la sospesa la ferma come l'abbinata (7); prima la
--    sospesa «non pronta» lasciava chiudere.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(11);

-- ============================================================
-- Il codice del rifiuto (campo CONSTRAINT dell'eccezione)
-- ============================================================
CREATE FUNCTION pg_temp.codice_rifiuto(p_sql text)
RETURNS text
LANGUAGE plpgsql
AS $fn$
DECLARE
    v_codice text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN 'NESSUN_RIFIUTO';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
        RETURN COALESCE(NULLIF(v_codice, ''), 'SQLSTATE ' || SQLSTATE);
    END;
END;
$fn$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_costanti AS
SELECT 'pgtap_contabile_guard_chiusura'::text AS test_scope;

CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('contabile guard chiusura') c;

CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                      AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                     AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                             AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                          AS valuta_id,
       m.soggetto_ruolo_id                                                         AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1) AS centro_banca_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                AS st_abbinata,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SOSPESA'  ORDER BY s.id LIMIT 1)                AS st_sospesa,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                AS st_scartata,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'BOZZA'    ORDER BY s.id LIMIT 1)                AS d_bozza,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'VALIDATA' ORDER BY s.id LIMIT 1)                AS d_validata,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'CHIUSA'   ORDER BY s.id LIMIT 1)                AS d_chiusa
  FROM _mondo m;

CREATE TEMP TABLE tmp_fattura AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, 200.00,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))
    FROM tmp_refs r
  RETURNING id
)
SELECT id AS fattura_id FROM ins;

CREATE TEMP TABLE tmp_distinta AS
WITH ins0 AS (
  SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
           jsonb_build_object(
             'centro_riscossione_id', r.centro_banca_id,
             'data_contabile', script.fn_data_operativa(),
             'data_registrazione', script.fn_data_operativa(),
             'stato_id', r.d_bozza,
             'origine', 'MANUALE',
             'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)))) AS riga
    FROM tmp_refs r
), ins AS (
  SELECT id
    FROM (SELECT r.* FROM ins0, jsonb_populate_record(NULL::pagamenti.vendite_contabili, ins0.riga) r) x
)
SELECT id FROM ins;

-- Una riga ABBINATA: la registrazione la porta a POSTATA.
CREATE TEMP TABLE tmp_riga AS
WITH ins AS (
    SELECT nata.id
      FROM tmp_refs r
     CROSS JOIN LATERAL jsonb_populate_record(
            NULL::pagamenti.vendite_contabili_righe,
            dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
        'contabile_id', (SELECT id FROM tmp_distinta),
        'riferimento_ente', 'PGTAP_CHIUSURA_PRONTA',
        'data_pagamento', script.fn_data_operativa(),
        'importo', 50.00,
        'fattura_id', (SELECT fattura_id FROM tmp_fattura),
        'billing_account_id', r.billing_account_id,
        'stato_id', r.st_abbinata,
        'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))) nata
)
SELECT id FROM ins;

SELECT ok(
    (SELECT count(*) = 1 FROM tmp_distinta) AND (SELECT count(*) = 1 FROM tmp_riga),
    '1) fixture: una distinta MANUALE in BOZZA con una riga ABBINATA');

-- ============================================================
-- 2. L'ordine: la matrice prima della chiusura
-- ============================================================
SELECT is(
    pg_temp.codice_rifiuto(format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass, jsonb_build_object('stato_id', %s), jsonb_build_object('id', %s))$q$,
        (SELECT d_chiusa FROM tmp_refs), (SELECT id FROM tmp_distinta))),
    'E_CONTABILE_TRANSIZIONE_NON_AMMESSA',
    '2) BOZZA -> CHIUSA con una riga pronta: parla la matrice, non la chiusura');

-- ============================================================
-- 3-9. La regola della chiusura
-- ============================================================
-- Il passaggio a CHIUSA, senza e con la conferma che la registrazione
-- scrive nello stesso UPDATE.
CREATE FUNCTION pg_temp.chiudi(p_conferma boolean)
RETURNS text
LANGUAGE sql
AS $fn$
    SELECT pg_temp.codice_rifiuto(format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass, jsonb_build_object('stato_id', %s, 'data_conferma', %L), jsonb_build_object('id', %s))$q$,
        (SELECT d_chiusa FROM tmp_refs),
        CASE WHEN p_conferma THEN script.fn_data_operativa()::text END,
        (SELECT id FROM tmp_distinta)));
$fn$;

SELECT is(
    pg_temp.codice_rifiuto(format(
        $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass, jsonb_build_object('stato_id', %s), jsonb_build_object('id', %s))$q$,
        (SELECT d_validata FROM tmp_refs), (SELECT id FROM tmp_distinta))),
    'NESSUN_RIFIUTO',
    '3) BOZZA -> VALIDATA passa: la riga e'' lavorata');

SELECT is(pg_temp.chiudi(false),
    'E_CONTABILE_CHIUSURA_SENZA_CONFERMA',
    '4) VALIDATA -> CHIUSA senza conferma: a chiudere non e'' la registrazione');

SELECT is(pg_temp.chiudi(true),
    'E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE',
    '5) VALIDATA -> CHIUSA con una riga abbinata ancora da registrare: rifiutata');

SELECT ok(
    (SELECT c.stato_id = (SELECT d_validata FROM tmp_refs) AND c.data_conferma IS NULL
       FROM pagamenti.vendite_contabili c WHERE c.id = (SELECT id FROM tmp_distinta)),
    '6) ...e la distinta e'' rimasta VALIDATA, senza conferma');

-- La riga si sospende (una decisione: sotto una validata e' ammessa). Alla
-- registrazione diventerebbe incasso da attribuire: ferma la chiusura.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
    'stato_id', (SELECT st_sospesa FROM tmp_refs),
    'motivo_sospeso', 'da verificare'), jsonb_build_object('id', (SELECT id FROM tmp_riga))); END $fx$;

SELECT is(pg_temp.chiudi(true),
    'E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE',
    '7) con la riga sospesa la chiusura e'' ancora rifiutata: la sospesa diventa movimento');

-- La riga si scarta: non e' nostra, alla registrazione resta com'e'.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
    'stato_id', (SELECT st_scartata FROM tmp_refs),
    'fattura_id', NULL,
    'billing_account_id', NULL,
    'motivo_sospeso', 'non nostro'), jsonb_build_object('id', (SELECT id FROM tmp_riga))); END $fx$;

SELECT is(pg_temp.chiudi(true),
    'NESSUN_RIFIUTO',
    '8) con la sola riga scartata la chiusura con la conferma passa');

SELECT is(
    (SELECT c.stato_id FROM pagamenti.vendite_contabili c WHERE c.id = (SELECT id FROM tmp_distinta)),
    (SELECT d_chiusa FROM tmp_refs),
    '9) ...e la distinta e'' CHIUSA');

-- ============================================================
-- 10. L'ordine dei guard di stato, scritto nei nomi
-- ============================================================
SELECT is(
    (SELECT array_agg(t.tgname::text ORDER BY t.tgname)
       FROM pg_trigger t
      WHERE t.tgrelid = 'pagamenti.vendite_contabili'::regclass
        AND NOT t.tgisinternal
        AND t.tgname IN ('trg_vendite_contabili_a10_guard_transizione_upd',
                         'trg_vendite_contabili_a10_guard_validazione_upd',
                         'trg_vendite_contabili_a10_guard_verifica_chiusura_upd',
                         'trg_vendite_contabili_a10_guard_chiusura_upd')),
    ARRAY['trg_vendite_contabili_a10_guard_transizione_upd',
          'trg_vendite_contabili_a10_guard_validazione_upd',
          'trg_vendite_contabili_a10_guard_verifica_chiusura_upd']::text[],
    '10) i guard di stato scattano nell''ordine dei nomi: transizione, validazione, verifica_chiusura');

-- ============================================================
-- Cleanup
-- ============================================================
SELECT ok(true, '11) Cleanup: la transazione viene annullata, nessun residuo');

SELECT * FROM finish();
ROLLBACK;
