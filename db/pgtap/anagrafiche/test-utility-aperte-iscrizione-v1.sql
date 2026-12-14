-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: anagrafiche.fn_utility_aperte_iscrizione e' riservata al
--   proprietario (90_end/20261214-47): l'app ci arriva solo dal verbo DEFINER
--   anagrafiche.fn_registra_iscrizione, e il file la chiama per nome. Nessun
--   caso dipende dal perimetro dell'operatore; che l'app non la esegua lo dice
--   anagrafiche/test-funzioni-interne-riservate-v1 (6).
-- pgTAP test per Zero ERP
--
-- Le utility che un'azienda apre a chi si iscrive da se'.
--   anagrafiche.emittenti_fiscali_utilities.aperta_iscrizione   (20261204-36)
--   anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp (-37)
--   config.trgfn_utilities_guard_pdp_su_aperta                  (-38)
--   anagrafiche.fn_utility_aperte_iscrizione                    (-39)
--   Brief: brief-db-accessi-area-clienti §5.6.5 punto 2 (D-IS-2-bis), §5.15 (L2).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due aziende nuove
--   (dbops.fn_pgtap_crea_emittente_operatore), che gestiscono ogni utility
--   ammessa per l'emittente fiscale e non ne aprono nessuna. TEL non chiede
--   il PDP, ENE si'.
--
-- Elenco test (plan 11):
--   La forma
--    1) la colonna: NOT NULL, default false
--    2) i due guard montati, uno per tabella
--    3) la funzione: STABLE, INVOKER
--   Le utility aperte
--    4) un'azienda nuova non ne apre nessuna: l'iscrizione e' chiusa
--    5) l'azienda A apre TEL
--    6) A rende solo TEL; B resta chiusa
--   Il PDP, nei due versi
--    7) ⛔ A apre ENE, che chiede il PDP: E_UTILITY_PDP_NON_APRIBILE
--    8) ⛔ B gestisce ENE da capo, gia' aperta: E_UTILITY_PDP_NON_APRIBILE
--    9) ⛔ TEL, aperta in A, passa a chiedere il PDP: E_UTILITY_APERTA_ISCRIZIONE
--   10) chiusa ovunque, TEL chiede il PDP
--   La chiamata
--   11) ⛔ azienda NULL: E_SCRIPT_CHIAMATA_NON_VALIDA
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(11);

-- Esegue un'istruzione e ne restituisce il codice di dominio, lo SQLSTATE per
-- un altro errore, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome d'errore, nessuna colonna
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _u AS
SELECT (SELECT u.id FROM config.utilities u WHERE u.codice = 'ENE') AS ene,
       (SELECT u.id FROM config.utilities u WHERE u.codice = 'TEL') AS tel;

-- ============================================================
-- La forma
-- ============================================================
SELECT ok(
  (SELECT a.attnotnull AND pg_get_expr(d.adbin, d.adrelid) = 'false'
     FROM pg_attribute a
     JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_utilities'::regclass
      AND a.attname = 'aperta_iscrizione'
      AND NOT a.attisdropped),
  '1) aperta_iscrizione: NOT NULL, default false');

SELECT is(
  (SELECT array_agg(format('%I.%I', n.nspname, c.relname) ORDER BY n.nspname, c.relname)
     FROM pg_trigger t
     JOIN pg_class c ON c.oid = t.tgrelid
     JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE NOT t.tgisinternal
      AND t.tgfoid IN ('anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp()'::regprocedure,
                       'config.trgfn_utilities_guard_pdp_su_aperta()'::regprocedure)),
  ARRAY['anagrafiche.emittenti_fiscali_utilities', 'config.utilities'],
  '2) i due guard montati, uno sulla riga dell''azienda e uno sull''utility');

SELECT ok(
  (SELECT p.provolatile = 's' AND NOT p.prosecdef
     FROM pg_proc p
    WHERE p.oid = 'anagrafiche.fn_utility_aperte_iscrizione(bigint)'::regprocedure),
  '3) la funzione delle utility aperte: STABLE, INVOKER');

-- ============================================================
-- Le utility aperte
-- ============================================================
SELECT is(
  (SELECT count(*)::int
     FROM anagrafiche.fn_utility_aperte_iscrizione((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'))),
  0,
  '4) un''azienda nuova non apre nessuna utility: l''iscrizione e'' chiusa');

SELECT is(
  pg_temp.codice(format(
    $$UPDATE anagrafiche.emittenti_fiscali_utilities SET aperta_iscrizione = true
       WHERE emittente_soggetto_ruolo_id = %s AND utility_id = %s$$,
    (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), (SELECT tel FROM _u))),
  'ok',
  '5) l''azienda A apre TEL, che non chiede il PDP');

SELECT is(
  (SELECT array_agg(a.codice::text ORDER BY a.codice)
     FROM anagrafiche.fn_utility_aperte_iscrizione((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) a)
  || ARRAY[(SELECT count(*)::text
              FROM anagrafiche.fn_utility_aperte_iscrizione((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B')))],
  ARRAY['TEL', '0'],
  '6) A rende solo TEL; B, che non ha aperto niente, resta chiusa');

-- ============================================================
-- Il PDP, nei due versi
-- ============================================================
SELECT is(
  pg_temp.codice(format(
    $$UPDATE anagrafiche.emittenti_fiscali_utilities SET aperta_iscrizione = true
       WHERE emittente_soggetto_ruolo_id = %s AND utility_id = %s$$,
    (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), (SELECT ene FROM _u))),
  'E_UTILITY_PDP_NON_APRIBILE',
  '7) A apre ENE, che chiede il PDP: rifiutata');

-- B smette di gestire ENE (nessun conto la usa) e la riprende gia' aperta.
DELETE FROM anagrafiche.emittenti_fiscali_utilities
 WHERE emittente_soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B')
   AND utility_id = (SELECT ene FROM _u);

SELECT is(
  pg_temp.codice(format(
    $$INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id, aperta_iscrizione)
      VALUES (%s, %s, true)$$,
    (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'), (SELECT ene FROM _u))),
  'E_UTILITY_PDP_NON_APRIBILE',
  '8) una riga nuova che nasce aperta su ENE: rifiutata');

SELECT is(
  pg_temp.codice(format(
    $$UPDATE config.utilities SET richiede_pdp = true WHERE id = %s$$, (SELECT tel FROM _u))),
  'E_UTILITY_APERTA_ISCRIZIONE',
  '9) TEL, aperta in A, passa a chiedere il PDP: rifiutato');

-- Chiusa ovunque, non solo in A: un'altra azienda del database potrebbe
-- tenerla aperta, e il caso si costruisce (la transazione torna indietro).
UPDATE anagrafiche.emittenti_fiscali_utilities SET aperta_iscrizione = false
 WHERE utility_id = (SELECT tel FROM _u)
   AND aperta_iscrizione;

SELECT is(
  pg_temp.codice(format(
    $$UPDATE config.utilities SET richiede_pdp = true WHERE id = %s$$, (SELECT tel FROM _u))),
  'ok',
  '10) chiusa all''iscrizione ovunque, TEL chiede il PDP');

-- ============================================================
-- La chiamata
-- ============================================================
SELECT is(
  pg_temp.codice($$SELECT * FROM anagrafiche.fn_utility_aperte_iscrizione(NULL)$$),
  'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '11) azienda NULL: chiamata non valida');

SELECT * FROM finish();
ROLLBACK;
