-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il codice fiscale calcolato dai dati della persona, e il carattere di
-- controllo in una sede sola.
--   script.fn_codice_fiscale_controllo                       (20261208-66)
--   script.fn_valida_codice_fiscale, che lo chiama            (-67)
--   dbops.fn_pgtap_cf_libero, che lo chiama                   (-68)
--   script.fn_codice_fiscale_calcolato                        (-69)
--   i codici E_CF_CALCOLO_*, a catalogo coi messaggi
--   Brief: brief-db-accessi-area-clienti §5.15.17 (8-bis).
--
-- ⭐ I casi si COSTRUISCONO (regola zero): il comune estero e' una regione,
--   una provincia e un comune nuovi sotto la Francia; il comune senza codice
--   e' un comune nuovo sotto la provincia di Roma, senza extra_country.
--   I codici attesi sono scritti a mano, calcolati fuori dal DB:
--   RSSMRA80A01H501U (Mario Rossi, Roma, 1980-01-01, il codice d'esempio),
--   RSSMRA80A41H501Y (Maria Rossi, stessa data e luogo: giorno + 40),
--   RSSMRA80A41Z110F (Maria Rossi nata in Francia: il codice dello stato).
--
-- Elenco test (plan 12):
--   La forma
--    1) volatilita' e sicurezza: controllo IMMUTABLE, calcolo STABLE e
--       INVOKER; l'applicazione li esegue
--   Il carattere di controllo
--    2) dai primi quindici, il sedicesimo; minuscole ammesse; omocodico
--       (RSSMRAULALMHRLM -> D, calcolato fuori dal DB); fuori forma NULL
--    3) la validazione formale da' lo stesso esito di prima: valido,
--       controllo sbagliato, minuscole, lunghezza, carattere estraneo, NULL
--    4) PRESIDIO: la validazione e la fixture non scrivono piu' l'algoritmo,
--       lo chiedono alla sua sede
--   Il calcolo
--    5) un codice vero noto: Mario Rossi, Roma
--    6) una donna: il giorno + 40
--    7) una persona nata all'estero: il codice dello stato
--    8) il giro completo: il codice calcolato e' valido e coerente coi dati
--       da cui nasce
--    9) ⛔ un rifiuto per ogni dato che manca, col suo campo, nell'ordine
--   10) ⛔ il sesso X e NULL: rifiutati (non sono un M)
--   11) i sei codici sono a catalogo, con la classe e un messaggio
--   La fixture
--   12) un codice valido e coerente coi dati, col controllo dalla sua sede
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-OP-cf-calcolato', false);

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op)); END $ctx$;

-- Il codice e la colonna dell'errore di dominio, o lo SQLSTATE; NULL = passa.
CREATE OR REPLACE FUNCTION pg_temp.rifiuto(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_c   text;  -- un nome di vincolo: nessuna colonna
    v_col text;  -- un nome di colonna: nessuna colonna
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
           SELECT 'Regione pgTAP cf calcolato', stato_id FROM _fr RETURNING id),
     p AS (INSERT INTO config.province (descrizione, sigla, regione_id)
           SELECT 'Provincia pgTAP cf calcolato', 'PCC', id FROM r RETURNING id)
INSERT INTO config.comuni (descrizione, provincia_id)
SELECT 'Comune pgTAP cf calcolato estero', id FROM p;
CREATE TEMP TABLE _estero AS
SELECT c.id AS comune_id FROM config.comuni c WHERE c.descrizione = 'Comune pgTAP cf calcolato estero';

CREATE TEMP TABLE _roma AS
SELECT c.id AS comune_id, c.provincia_id FROM config.comuni c WHERE c.extra_country ->> 'codice_catastale' = 'H501';

-- Un comune italiano che il catalogo non sa codificare: senza extra_country.
INSERT INTO config.comuni (descrizione, provincia_id)
SELECT 'Comune pgTAP cf senza codice', provincia_id FROM _roma;
CREATE TEMP TABLE _senza AS
SELECT c.id AS comune_id FROM config.comuni c WHERE c.descrizione = 'Comune pgTAP cf senza codice';

-- La chiamata del calcolo, come istruzione.
CREATE OR REPLACE FUNCTION pg_temp.calcolo(p_cognome text, p_nome text, p_data date, p_sesso text, p_comune integer)
RETURNS text LANGUAGE sql AS $$
    SELECT format('SELECT script.fn_codice_fiscale_calcolato(%L, %L, %L, %L, %s)',
                  p_cognome, p_nome, p_data, p_sesso, COALESCE(p_comune::text, 'NULL'))
$$;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname || ':' || p.provolatile::text || ':' || p.prosecdef || ':'
                       || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'), ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname IN ('fn_codice_fiscale_controllo', 'fn_codice_fiscale_calcolato')),
    'fn_codice_fiscale_calcolato:s:false:true,fn_codice_fiscale_controllo:i:false:true',
    '1) il controllo IMMUTABLE, il calcolo STABLE; tutti e due INVOKER, l''applicazione li esegue');

-- ============================================================
-- Il carattere di controllo
-- ============================================================
SELECT is(
    concat_ws('|',
        script.fn_codice_fiscale_controllo('RSSMRA80A01H501'),
        script.fn_codice_fiscale_controllo('rssmra80a01h501'),
        script.fn_codice_fiscale_controllo('RSSMRAULALMHRLM'),
        COALESCE(script.fn_codice_fiscale_controllo('RSSMRA80A01H50'), 'NULL'),
        COALESCE(script.fn_codice_fiscale_controllo('RSSMRA80A01H50!'), 'NULL'),
        COALESCE(script.fn_codice_fiscale_controllo(NULL), 'NULL')),
    'U|U|D|NULL|NULL|NULL',
    '2) dai primi quindici il sedicesimo; minuscole ammesse; fuori forma NULL');

SELECT is(
    ARRAY[script.fn_valida_codice_fiscale('RSSMRA80A01H501U'),
          script.fn_valida_codice_fiscale('RSSMRA80A01H501V'),
          script.fn_valida_codice_fiscale('rssmra80a01h501u'),
          script.fn_valida_codice_fiscale('RSSMRA80A01H501'),
          script.fn_valida_codice_fiscale('RSSMRA80A01H50-U'),
          script.fn_valida_codice_fiscale('RSSMRAULALMHRLMD'),
          script.fn_valida_codice_fiscale(NULL)],
    ARRAY[true, false, true, false, false, true, false],
    '3) la validazione formale: valido, controllo sbagliato, minuscole, corto, carattere estraneo, omocodico, NULL');

SELECT is(
    (SELECT string_agg(p.proname || ':' || (pg_get_functiondef(p.oid) LIKE '%THEN 23%') || ':'
                       || (pg_get_functiondef(p.oid) LIKE '%fn_codice_fiscale_controllo%'),
                       ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('script.fn_valida_codice_fiscale(text)'::regprocedure,
                      'dbops.fn_pgtap_cf_libero(text, text, character, date, integer)'::regprocedure)),
    'fn_pgtap_cf_libero:false:true,fn_valida_codice_fiscale:false:true',
    '4) la validazione e la fixture non scrivono l''algoritmo: lo chiedono alla sua sede');

-- ============================================================
-- Il calcolo
-- ============================================================
SELECT is(script.fn_codice_fiscale_calcolato('Rossi', 'Mario', DATE '1980-01-01', 'M', (SELECT comune_id FROM _roma)),
    'RSSMRA80A01H501U',
    '5) un codice vero noto: Mario Rossi, nato a Roma il 1980-01-01');

SELECT is(script.fn_codice_fiscale_calcolato('Rossi', 'Maria', DATE '1980-01-01', 'F', (SELECT comune_id FROM _roma)),
    'RSSMRA80A41H501Y',
    '6) una donna: il giorno di nascita + 40');

SELECT is(script.fn_codice_fiscale_calcolato('Rossi', 'Maria', DATE '1980-01-01', 'F', (SELECT comune_id FROM _estero)),
    'RSSMRA80A41Z110F',
    '7) una persona nata all''estero: il luogo e'' il codice dello stato');

CREATE TEMP TABLE _giro AS
SELECT script.fn_codice_fiscale_calcolato('D''Àngelo', 'Gianfranco', DATE '1975-12-12', 'F', (SELECT comune_id FROM _estero)) AS cf;
SELECT is(
    (SELECT script.fn_valida_codice_fiscale(g.cf)::text || '|'
            || script.fn_check_codice_fiscale_coerente(g.cf, 'D''Àngelo', 'Gianfranco', DATE '1975-12-12', 'F',
                                                       (SELECT comune_id FROM _estero))::text
       FROM _giro g),
    'true|[]',
    '8) il giro completo: il codice calcolato e'' valido e coerente coi dati da cui nasce');

SELECT is(
    ARRAY[pg_temp.rifiuto(pg_temp.calcolo(' ''- ', 'Mario', DATE '1980-01-01', 'M', (SELECT comune_id FROM _roma))),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', '123', DATE '1980-01-01', 'M', (SELECT comune_id FROM _roma))),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', NULL, 'M', (SELECT comune_id FROM _roma))),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', DATE '1980-01-01', 'M', NULL)),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', DATE '1980-01-01', 'M', -1)),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', DATE '1980-01-01', 'M', (SELECT comune_id FROM _senza))),
          pg_temp.rifiuto(pg_temp.calcolo(NULL, NULL, NULL, NULL, NULL))],
    ARRAY['E_CF_CALCOLO_COGNOME_MANCANTE / cognome',
          'E_CF_CALCOLO_NOME_MANCANTE / nome',
          'E_CF_CALCOLO_DATA_NASCITA_MANCANTE / data_nascita',
          'E_CF_CALCOLO_COMUNE_MANCANTE / comune_id',
          'E_CF_CALCOLO_COMUNE_MANCANTE / comune_id',
          'E_CF_CALCOLO_LUOGO_SENZA_CODICE / comune_id',
          'E_CF_CALCOLO_COGNOME_MANCANTE / cognome'],
    '9) un rifiuto per ogni dato che manca, col suo campo; con tutto mancante parla il primo, il cognome');

SELECT is(
    ARRAY[pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', DATE '1980-01-01', 'X', (SELECT comune_id FROM _roma))),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', DATE '1980-01-01', NULL, (SELECT comune_id FROM _roma))),
          pg_temp.rifiuto(pg_temp.calcolo('Rossi', 'Mario', NULL, 'X', (SELECT comune_id FROM _roma)))],
    ARRAY['E_CF_CALCOLO_SESSO_NON_VALIDO / sesso',
          'E_CF_CALCOLO_SESSO_NON_VALIDO / sesso',
          'E_CF_CALCOLO_SESSO_NON_VALIDO / sesso'],
    '10) il sesso X e NULL sono rifiutati, prima della data: nel calcolo non sono un M');

SELECT is(
    (SELECT string_agg(c.codice || '=' || c.classe || ':' || (m.messaggio IS NOT NULL), ' | ' ORDER BY c.codice COLLATE "C")
       FROM config.codici_errore c
       LEFT JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice LIKE 'E\_CF\_CALCOLO\_%'),
    'E_CF_CALCOLO_COGNOME_MANCANTE=DATO_ERRATO:true | E_CF_CALCOLO_COMUNE_MANCANTE=DATO_ERRATO:true | '
    'E_CF_CALCOLO_DATA_NASCITA_MANCANTE=DATO_ERRATO:true | E_CF_CALCOLO_LUOGO_SENZA_CODICE=NON_DISPONIBILE:true | '
    'E_CF_CALCOLO_NOME_MANCANTE=DATO_ERRATO:true | E_CF_CALCOLO_SESSO_NON_VALIDO=DATO_ERRATO:true',
    '11) i sei codici del calcolo sono a catalogo, con la classe e un messaggio');

-- ============================================================
-- La fixture
-- ============================================================
CREATE TEMP TABLE _fix AS
SELECT dbops.fn_pgtap_cf_libero('Rossi', 'Maria', 'F', DATE '1980-01-01', (SELECT comune_id FROM _estero)) AS cf;
SELECT is(
    (SELECT script.fn_valida_codice_fiscale(f.cf)::text || '|'
            || script.fn_check_codice_fiscale_coerente(f.cf, 'Rossi', 'Maria', DATE '1980-01-01', 'F',
                                                       (SELECT comune_id FROM _estero))::text
       FROM _fix f),
    'true|[]',
    '12) la fixture: un codice valido e coerente coi dati');

SELECT * FROM finish();
ROLLBACK;
