-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il codice fiscale di una persona e' coerente coi suoi dati.
--   script.fn_codice_fiscale_cognome, _nome, _data, _luogo         (20261205-08)
--   script.fn_check_codice_fiscale_coerente                        (-09)
--   anagrafiche.trgfn_soggetti_guard_cf_coerente, due montaggi a11  (-10)
--   dbops.fn_pgtap_cf_libero coi dati; la versione senza, ritirata  (-11, -15)
--   Brief: brief-db-accessi-area-clienti §5.6.5 punto 1 (D-IC-1), §5.15.2 (Q-CF-1 … Q-CF-3), §5.15 (L1).
--
-- ⭐ I casi si COSTRUISCONO (regola zero): il comune estero e' una regione,
--   una provincia e un comune nuovi sotto la Francia; la persona dei guard la
--   crea la fixture, col codice coerente; l'incoerenza la scrive il test.
--   RSSMRA80A01H501U e' il codice di Mario Rossi, nato a Roma il 1980-01-01:
--   il test 6 lo prova valido prima di usarlo.
--
-- Elenco test (plan 22):
--   La forma
--    1) i due montaggi: BEFORE INSERT e BEFORE UPDATE, fase a11, dopo la forma
--    2) le funzioni: volatilita' (anche il controllo e il calcolo, 20261208-66, -69); la versione senza dati ritirata
--   Le parti
--    3) il cognome: consonanti, vocali, X; accenti e apostrofi tolti; senza lettere NULL
--    4) il nome: quattro consonanti -> la prima, la terza, la quarta
--    5) la data: anno, mese, giorno, +40 per F
--    6) il codice d'esempio e' valido; il luogo di Roma e' H501
--    7) il luogo di un comune estero e' il codice del suo stato (Q-CF-1)
--   La check
--    8) coerente: []
--    9) coerente anche omocodico
--   10) i cinque motivi, nell'ordine del codice, coi campi
--   11) il primo motivo coi valori
--   12) il sesso X e NULL non si giudicano; F col giorno oltre 40
--   13) il luogo non a catalogo non si giudica (Q-CF-2); a catalogo si'
--   14) un codice che non e' di sedici caratteri: []
--   15) la fixture: un codice coerente con data, sesso F e comune estero
--   Il guard
--   16) ⛔ l'operatore crea una persona col codice di un altro: E_CF_INCOERENTE_COGNOME / cognome
--   17) ⛔ il codice malformato parla prima: E_CF_NON_VALIDO
--   18) ⛔ l'operatore cambia il cognome: E_CF_INCOERENTE_COGNOME / cognome
--   19) ⛔ l'operatore cambia il sesso: E_CF_INCOERENTE_SESSO / sesso
--   20) il SUPER_ADMIN scrive il codice incoerente (Q-CF-3)
--   21) l'operatore cambia un campo che non c'entra su quel soggetto: passa
--   22) ⛔ l'operatore tocca il nome su quel soggetto: il codice deve tornare coerente
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-cf-coerente', true);
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-OP-cf-coerente', false);

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op)); END $ctx$;

-- Il codice e la colonna dell'errore di dominio, o lo SQLSTATE; NULL = passa.
CREATE OR REPLACE FUNCTION pg_temp.rifiuto(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_c text; v_col text;
BEGIN
    EXECUTE p_sql;
    RETURN NULL;
EXCEPTION
    WHEN SQLSTATE 'P0001' THEN
        GET STACKED DIAGNOSTICS v_c = CONSTRAINT_NAME, v_col = COLUMN_NAME;
        RETURN v_c || ' / ' || COALESCE(v_col, '-');
    WHEN OTHERS THEN
        RETURN SQLSTATE || ' ' || SQLERRM;
END $$;

-- Il comune estero: una regione, una provincia e un comune sotto la Francia.
CREATE TEMP TABLE _fr AS SELECT st.id AS stato_id FROM config.stati st WHERE st.codice_iso2 = 'FR' ORDER BY st.id LIMIT 1;
WITH r AS (INSERT INTO config.regioni (descrizione, stato_id)
           SELECT 'Regione pgTAP cf', stato_id FROM _fr RETURNING id),
     p AS (INSERT INTO config.province (descrizione, sigla, regione_id)
           SELECT 'Provincia pgTAP cf', 'PCF', id FROM r RETURNING id)
INSERT INTO config.comuni (descrizione, provincia_id)
SELECT 'Comune pgTAP cf', id FROM p;
CREATE TEMP TABLE _estero AS
SELECT c.id AS comune_id FROM config.comuni c WHERE c.descrizione = 'Comune pgTAP cf';

-- Un codice di luogo che il catalogo non ha, scelto qui: un comune soppresso.
CREATE TEMP TABLE _ignoto AS
SELECT v.codice FROM (VALUES ('A000'), ('Z998'), ('Z997'), ('Z990')) v(codice)
 WHERE NOT EXISTS (SELECT 1 FROM config.comuni c WHERE c.extra_country ->> 'codice_catastale' = v.codice)
   AND NOT EXISTS (SELECT 1 FROM config.stati st WHERE st.extra_country ->> 'codice_catastale' = v.codice)
 ORDER BY v.codice LIMIT 1;

CREATE TEMP TABLE _roma AS
SELECT c.id AS comune_id FROM config.comuni c WHERE c.extra_country ->> 'codice_catastale' = 'H501';

-- La persona dei guard: Mario Rossi, codice coerente dalla fixture.
CREATE TEMP TABLE _p AS SELECT dbops.fn_pgtap_crea_soggetto_pf('Rossi', 'Mario') AS id;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
  (SELECT string_agg(t.tgname || ':' || CASE WHEN (t.tgtype & 4) <> 0 THEN 'I' ELSE '' END
                                     || CASE WHEN (t.tgtype & 16) <> 0 THEN 'U' ELSE '' END,
                     ',' ORDER BY t.tgname COLLATE "C")
     FROM pg_trigger t
    WHERE t.tgrelid = 'anagrafiche.soggetti'::regclass
      AND t.tgfoid = 'anagrafiche.trgfn_soggetti_guard_cf_coerente()'::regprocedure
      AND (t.tgtype & 2) <> 0
      AND t.tgname COLLATE "C" > (SELECT max(x.tgname COLLATE "C") FROM pg_trigger x
                                   WHERE x.tgrelid = 'anagrafiche.soggetti'::regclass
                                     AND x.tgfoid = 'anagrafiche.trgfn_soggetti_valida_cf_piva_dispatch()'::regprocedure)),
  'trg_soggetti_a11_guard_cf_coerente_ins:I,trg_soggetti_a11_guard_cf_coerente_upd:U',
  '1) il guard e'' montato BEFORE INSERT e BEFORE UPDATE, in a11, dopo la forma del codice');

SELECT is(
  (SELECT string_agg(p.proname || ':' || p.provolatile::text, ',' ORDER BY p.proname)
     FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'script' AND p.proname LIKE '%codice_fiscale%'
      AND p.proname <> 'fn_valida_codice_fiscale')
  || ' / ' || coalesce(to_regprocedure('dbops.fn_pgtap_cf_libero()')::text, 'ritirata'),
  'fn_check_codice_fiscale_coerente:s,fn_codice_fiscale_calcolato:s,fn_codice_fiscale_cognome:s,'
  'fn_codice_fiscale_controllo:i,fn_codice_fiscale_data:i,fn_codice_fiscale_luogo:s,fn_codice_fiscale_nome:s / ritirata',
  '2) le parti e la check, con la volatilita''; la fixture senza dati ritirata');

-- ============================================================
-- Le parti
-- ============================================================
SELECT is(
  ARRAY[script.fn_codice_fiscale_cognome('Rossi'), script.fn_codice_fiscale_cognome('Fo'),
        script.fn_codice_fiscale_cognome('D''Amico'), script.fn_codice_fiscale_cognome('De Àlava'),
        script.fn_codice_fiscale_cognome('  '), script.fn_codice_fiscale_cognome(NULL)],
  ARRAY['RSS', 'FOX', 'DMC', 'DLV', NULL, NULL],
  '3) il cognome: consonanti, vocali, X; accenti, apostrofi e spazi tolti; senza lettere NULL');

SELECT is(
  ARRAY[script.fn_codice_fiscale_nome('Mario'), script.fn_codice_fiscale_nome('Gianfranco'),
        script.fn_codice_fiscale_nome('Lia'), script.fn_codice_fiscale_nome('Niccolò')],  -- N C C L: quattro consonanti
  ARRAY['MRA', 'GFR', 'LIA', 'NCL'],
  '4) il nome: con quattro consonanti la prima, la terza e la quarta; altrimenti come il cognome');

SELECT is(
  ARRAY[script.fn_codice_fiscale_data(DATE '1980-01-01', 'M'), script.fn_codice_fiscale_data(DATE '1980-01-01', 'F'),
        script.fn_codice_fiscale_data(DATE '2005-12-31', 'X'), script.fn_codice_fiscale_data(NULL, 'M')],
  ARRAY['80A01', '80A41', '05T31', NULL],
  '5) la data: anno, lettera del mese, giorno, +40 per F; senza data NULL');

SELECT is(
  ARRAY[script.fn_valida_codice_fiscale('RSSMRA80A01H501U')::text,
        script.fn_codice_fiscale_luogo((SELECT comune_id FROM _roma))],
  ARRAY['true', 'H501'],
  '6) il codice d''esempio e'' valido, e il luogo di Roma e'' H501');

SELECT is(
  script.fn_codice_fiscale_luogo((SELECT comune_id FROM _estero)),
  (SELECT st.extra_country ->> 'codice_catastale' FROM config.stati st WHERE st.id = (SELECT stato_id FROM _fr)),
  '7) il luogo di un comune estero e'' il codice del suo stato (Q-CF-1)');

-- ============================================================
-- La check
-- ============================================================
SELECT is(
  script.fn_check_codice_fiscale_coerente('RSSMRA80A01H501U', 'Rossi', 'Mario', DATE '1980-01-01', 'M',
                                          (SELECT comune_id FROM _roma)),
  '[]'::jsonb,
  '8) coerente: nessun motivo');

-- L'omocodia: 80 -> UL, 01 -> LM, 501 -> RLM; il carattere di controllo si
--   cerca come fa la fixture.
SELECT is(
  (SELECT script.fn_check_codice_fiscale_coerente(c.cf, 'Rossi', 'Mario', DATE '1980-01-01', 'M',
                                                  (SELECT comune_id FROM _roma))
     FROM (SELECT 'RSSMRAULALMHRLM' || l AS cf
             FROM unnest(string_to_array('A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z', ',')) l
            WHERE script.fn_valida_codice_fiscale('RSSMRAULALMHRLM' || l)) c),
  '[]'::jsonb,
  '9) coerente anche omocodico: le lettere delle cifre si sciolgono');

SELECT is(
  (SELECT string_agg(m ->> 'codice' || '/' || (m -> 'dettaglio' ->> 'campo'), ',')
     FROM jsonb_array_elements(script.fn_check_codice_fiscale_coerente(
              'RSSMRA80A01H501U', 'Bianchi', 'Luigi', DATE '1981-02-02', 'F',
              (SELECT c.id FROM config.comuni c WHERE c.extra_country ->> 'codice_catastale' = 'F205'))) m),
  'E_CF_INCOERENTE_COGNOME/cognome,E_CF_INCOERENTE_NOME/nome,E_CF_INCOERENTE_DATA_NASCITA/data_nascita,'
  'E_CF_INCOERENTE_SESSO/sesso,E_CF_INCOERENTE_LUOGO_NASCITA/comune_id',
  '10) tutti incoerenti: i cinque motivi nell''ordine del codice, ciascuno col suo campo');

SELECT is(
  script.fn_check_codice_fiscale_coerente('rssmra 80a01 h501u', 'Bianchi', NULL, NULL, NULL, NULL) -> 0,
  jsonb_build_object('codice', 'E_CF_INCOERENTE_COGNOME', 'reason', 'COGNOME',
                     'dettaglio', jsonb_build_object('campo', 'cognome', 'atteso', 'BNC', 'letto', 'RSS'),
                     'valori', jsonb_build_array('RSSMRA80A01H501U', 'Bianchi')),
  '11) il primo motivo: il codice nella forma confrontata e il cognome nei valori; i dati assenti non si giudicano');

SELECT is(
  ARRAY[jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A01H501U', NULL, NULL, NULL, 'X', NULL)),
        jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A01H501U', NULL, NULL, NULL, NULL, NULL)),
        jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A41H501Y', NULL, NULL, DATE '1980-01-01', 'F', NULL)),
        jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A41H501Y', NULL, NULL, NULL, 'M', NULL))],
  ARRAY[0, 0, 0, 1],
  '12) il sesso X e NULL non si giudicano; il giorno oltre 40 e'' di una donna, e la data si legge a meno di 40');

SELECT is(
  ARRAY[jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A01' || (SELECT codice FROM _ignoto) || 'U',
                                                                     NULL, NULL, NULL, NULL, (SELECT comune_id FROM _roma))),
        jsonb_array_length(script.fn_check_codice_fiscale_coerente('RSSMRA80A01H501U', NULL, NULL, NULL, NULL,
                                                                     (SELECT comune_id FROM _estero)))],
  ARRAY[0, 1],
  '13) un luogo che il catalogo non conosce non si giudica (Q-CF-2); Roma per un nato in Francia si''');

SELECT is(
  script.fn_check_codice_fiscale_coerente('01234567890', 'Bianchi', 'Luigi', DATE '1981-02-02', 'F', NULL),
  '[]'::jsonb,
  '14) un codice che non e'' di sedici caratteri: nessun motivo (la forma e'' di fn_valida_codice_fiscale)');

SELECT is(
  (SELECT script.fn_check_codice_fiscale_coerente(c.cf, 'Dupont', 'Marie', DATE '1990-07-14', 'F',
                                                  (SELECT comune_id FROM _estero))
          || to_jsonb(script.fn_valida_codice_fiscale(c.cf))
     FROM (SELECT dbops.fn_pgtap_cf_libero('Dupont', 'Marie', 'F', DATE '1990-07-14',
                                           (SELECT comune_id FROM _estero)) AS cf) c),
  '[true]'::jsonb,
  '15) la fixture: un codice valido e coerente con data, sesso F e comune estero');

-- ============================================================
-- Il guard
-- ============================================================
SET CONSTRAINTS ALL DEFERRED;

SELECT is(
  pg_temp.rifiuto($$SELECT anagrafiche.fn_crea_soggetto_pf(
                        p_cognome := 'Bianchi', p_nome := 'Mario', p_codice_fiscale := 'RSSMRA80A01H501U',
                        p_email := 'pgtap-cf@example.com', p_sesso := 'M', p_stato_iso2 := 'IT',
                        p_tipo_soggetto_dettaglio_id := (SELECT d.id FROM config.tipi_soggetto_dettaglio d
                                                          WHERE d.codice_interno = 'PR' AND d.stato_id = 1))$$),
  'E_CF_INCOERENTE_COGNOME / cognome',
  '16) l''operatore crea una persona col codice di un altro: il cognome non torna');

SELECT is(
  pg_temp.rifiuto($$SELECT anagrafiche.fn_crea_soggetto_pf(
                        p_cognome := 'Bianchi', p_nome := 'Mario', p_codice_fiscale := 'RSSMRA80A01H501X',
                        p_email := 'pgtap-cf@example.com', p_sesso := 'M', p_stato_iso2 := 'IT',
                        p_tipo_soggetto_dettaglio_id := (SELECT d.id FROM config.tipi_soggetto_dettaglio d
                                                          WHERE d.codice_interno = 'PR' AND d.stato_id = 1))$$),
  'E_CF_NON_VALIDO / codice_fiscale',
  '17) un codice malformato si dice malformato, non incoerente: la forma (a10) parla prima');

SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
  pg_temp.rifiuto(format($$UPDATE anagrafiche.soggetti SET cognome = 'Bianchi' WHERE id = %L$$, (SELECT id FROM _p))),
  'E_CF_INCOERENTE_COGNOME / cognome',
  '18) l''operatore cambia il cognome e il codice non torna piu''');

SELECT is(
  pg_temp.rifiuto(format($$UPDATE anagrafiche.soggetti SET sesso = 'F' WHERE id = %L$$, (SELECT id FROM _p))),
  'E_CF_INCOERENTE_SESSO / sesso',
  '19) l''operatore cambia il sesso e il codice non torna piu''');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _sa)); END $ctx$;

SELECT is(
  pg_temp.rifiuto(format($$UPDATE anagrafiche.soggetti SET cognome = 'Verdi' WHERE id = %L$$, (SELECT id FROM _p))),
  NULL,
  '20) il SUPER_ADMIN scrive il dato incoerente col codice: e'' il codice della tessera (Q-CF-3)');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op)); END $ctx$;

SELECT is(
  pg_temp.rifiuto(format($$UPDATE anagrafiche.soggetti SET split_payment = split_payment, titolo_cortesia_id = NULL
                          WHERE id = %L$$, (SELECT id FROM _p))),
  NULL,
  '21) sul soggetto col codice incoerente, un campo che non c''entra si salva');

SELECT is(
  pg_temp.rifiuto(format($$UPDATE anagrafiche.soggetti SET nome = 'Marione' WHERE id = %L$$, (SELECT id FROM _p))),
  'E_CF_INCOERENTE_COGNOME / cognome',
  '22) toccati i dati del codice, il codice deve tornare coerente: parla il primo motivo, il cognome');

SELECT * FROM finish();
ROLLBACK;
