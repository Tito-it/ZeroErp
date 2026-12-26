-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: il registro degli errori conserva i valori, e la frase si compone in un posto solo
--       script.fn_messaggio_errore_riga, script.fn_messaggio_errore_composto e i
--       loro lettori: fn_get_messaggio, fn_log_and_raise_error, fn_log_error_only.
--
-- ChangeSet: 20261226-79 … -84
-- Brief: brief-db-revisione-script §5.8 (Q-S-17, G-30)
--
-- ⭐ LA REGOLA. dbops.error_log conserva l'id del messaggio e i VALORI, non la
--   frase: chi rilegge la ricompone nella sua lingua, col testo di catalogo del
--   momento e con la stessa funzione che la compone quando l'errore si solleva.
--
-- ⚠️ I test 19-22 scrivono dal canale di log: hanno bisogno di un canale che
--   funziona, e dove non c'e' si saltano. Le loro righe sopravvivono al ROLLBACK
--   (function_name «pgtap.registro_valori…») e scadono come le altre.
--
-- Elenco test (plan 22):
--   LA RIGA DI CATALOGO (fn_messaggio_errore_riga)
--    1 : la lingua chiesta
--    2 : lingua senza riga → italiano
--    3 : senza parametro, la lingua di sessione
--    4 : GUC vuota → italiano
--    5 : la riga vince intera: la causa che manca non si prende dall'italiano
--    6 : codice fuori catalogo → nessuna riga
--   LA FRASE (fn_messaggio_errore_composto)
--    7 : i segnaposto riempiti, nell'ordine
--    8 : gli stessi valori, un'altra lingua
--    9 : senza valori (elenco vuoto, NULL) → il modello com'e', nessun errore
--   10 : valori insufficienti → il modello, e il perche'
--   11 : piu' valori dei segnaposto, o un valore NULL → si compone
--   12 : codice fuori catalogo → una riga, col segnaposto di ripiego
--   13 : dichiarano ROWS 1 tutte e due
--   I LETTORI
--   14 : fn_get_messaggio con meno valori dei segnaposto non solleva
--   15 : fn_log_and_raise_error solleva la frase composta, con causa e soluzione
--   16 : ... con valori insufficienti: P0001, il codice, il modello
--   LA COLONNA E IL PRESIDIO
--   17 : dbops.error_log.valori e' text[], ammette NULL e non ha default
--   18 : ⛔ nessun'altra funzione legge config.messaggi_errore
--   IL CANALE (skip dove non c'e')
--   19 : i valori arrivano intatti: apostrofo, virgola, virgolette, barra, graffe, vuoto, NULL
--   20 : nessun valore → elenco vuoto, non NULL
--   21 : fn_log_and_raise_error registra i valori che ha usato per sollevare
--   22 : codice fuori catalogo: il codice in testa ai valori, e la frase riletta lo nomina
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- Fixture
-- ============================================================
INSERT INTO config.codici_errore (codice, classe) VALUES
    ('TEST_RV_DUE',   'DATO_ERRATO'),
    ('TEST_RV_SOLOIT', 'DATO_ERRATO');

-- Id fissi 9xxx: come negli altri test dei messaggi, la sequenza e' disallineata
-- dai valori del seed.
INSERT INTO config.messaggi_errore (id, codice, lingua, messaggio, causa, soluzione) VALUES
    (9931, 'TEST_RV_DUE',    'it', 'Il documento %s e'' del %s.', 'Causa IT', 'Soluzione IT'),
    (9932, 'TEST_RV_DUE',    'en', 'Dated %2$s: document %1$s.',  NULL,       'Solution EN'),
    (9933, 'TEST_RV_SOLOIT', 'it', 'Solo italiano',               'Causa IT', NULL);

SET LOCAL myapp.user_language = 'it';

-- ============================================================
-- 1-6. La riga di catalogo
-- ============================================================
SELECT is((SELECT id FROM script.fn_messaggio_errore_riga('TEST_RV_DUE', 'en')), 9932::bigint,
          '1. la riga della lingua chiesta');

SELECT is((SELECT id FROM script.fn_messaggio_errore_riga('TEST_RV_SOLOIT', 'en')), 9933::bigint,
          '2. lingua senza riga: l''italiano');

SET LOCAL myapp.user_language = 'en';
SELECT is((SELECT id FROM script.fn_messaggio_errore_riga('TEST_RV_DUE')), 9932::bigint,
          '3. senza parametro: la lingua di sessione');

SET LOCAL myapp.user_language = '';
SELECT is((SELECT id FROM script.fn_messaggio_errore_riga('TEST_RV_DUE')), 9931::bigint,
          '4. lingua di sessione vuota: l''italiano');

SELECT is((SELECT ROW(causa, soluzione)::text FROM script.fn_messaggio_errore_riga('TEST_RV_DUE', 'en')),
          ROW(NULL::text, 'Solution EN')::text,
          '5. la riga vince intera: la causa che manca resta vuota');

SELECT is_empty($$SELECT * FROM script.fn_messaggio_errore_riga('TEST_RV_ASSENTE', 'it')$$,
          '6. codice fuori catalogo: nessuna riga');

-- ============================================================
-- 7-13. La frase
-- ============================================================
SELECT is((SELECT ROW(messaggio, causa, soluzione, errore_composizione)::text
             FROM script.fn_messaggio_errore_composto('TEST_RV_DUE', ARRAY['7/A', '1 marzo'], 'it')),
          ROW('Il documento 7/A e'' del 1 marzo.', 'Causa IT', 'Soluzione IT', NULL::text)::text,
          '7. i segnaposto riempiti nell''ordine, con causa e soluzione');

SELECT is((SELECT messaggio FROM script.fn_messaggio_errore_composto('TEST_RV_DUE', ARRAY['7/A', '1 marzo'], 'en')),
          'Dated 1 marzo: document 7/A.',
          '8. gli stessi valori nella lingua di chi legge');

SELECT is((SELECT array_agg(ROW(c.messaggio, c.errore_composizione)::text)
             FROM (VALUES (ARRAY[]::text[]), (NULL::text[])) v(valori)
            CROSS JOIN LATERAL script.fn_messaggio_errore_composto('TEST_RV_DUE', v.valori, 'it') c),
          array_fill(ROW('Il documento %s e'' del %s.', NULL::text)::text, ARRAY[2]),
          '9. senza valori (elenco vuoto o NULL): il modello com''e'', nessun errore');

SELECT ok((SELECT messaggio = 'Il documento %s e'' del %s.' AND errore_composizione IS NOT NULL
             FROM script.fn_messaggio_errore_composto('TEST_RV_DUE', ARRAY['7/A'], 'it')),
          '10. valori insufficienti: il modello com''e'', e errore_composizione dice perche''');

SELECT is((SELECT array_agg(c.messaggio ORDER BY v.ord)
             FROM (VALUES (1, ARRAY['7/A', 'oggi', 'in piu']), (2, ARRAY['7/A', NULL])) v(ord, valori)
            CROSS JOIN LATERAL script.fn_messaggio_errore_composto('TEST_RV_DUE', v.valori, 'it') c
            WHERE c.errore_composizione IS NULL),
          ARRAY['Il documento 7/A e'' del oggi.', 'Il documento 7/A e'' del .'],
          '11. un valore in piu'' si ignora, un valore NULL lascia il vuoto');

SELECT is((SELECT array_agg(ROW(messaggio, causa, soluzione, errore_composizione)::text)
             FROM script.fn_messaggio_errore_composto('TEST_RV_ASSENTE', ARRAY['x'], 'it')),
          ARRAY[ROW('[MESSAGGIO NON DEFINITO: TEST_RV_ASSENTE]', NULL::text, NULL::text, NULL::text)::text],
          '12. codice fuori catalogo: una riga, col testo di ripiego');

SELECT is((SELECT string_agg(p.proname || '=' || p.prorows::int, ', ' ORDER BY p.proname)
             FROM pg_proc p
            WHERE p.pronamespace = 'script'::regnamespace
              AND p.proname IN ('fn_messaggio_errore_riga', 'fn_messaggio_errore_composto')),
          'fn_messaggio_errore_composto=1, fn_messaggio_errore_riga=1',
          '13. le due funzioni dichiarano ROWS 1');

-- ============================================================
-- 14-16. I lettori
-- ============================================================
SELECT is(script.fn_get_messaggio('TEST_RV_DUE', '7/A', 'it'), 'Il documento %s e'' del %s.',
          '14. fn_get_messaggio con meno valori dei segnaposto: il modello, non un errore');

CREATE FUNCTION pg_temp.solleva(p_codice text, p_valori text[], p_funzione text)
RETURNS text
LANGUAGE plpgsql
AS $fn$
DECLARE
    v_stato text; v_vincolo text; v_msg text; v_detail text; v_hint text;
BEGIN
    PERFORM script.fn_log_and_raise_error('pgtap', p_funzione, p_codice,
                                          '{}'::jsonb, NULL::uuid, VARIADIC p_valori);
    RETURN 'non ha sollevato';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_stato = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME,
                            v_msg = MESSAGE_TEXT, v_detail = PG_EXCEPTION_DETAIL,
                            v_hint = PG_EXCEPTION_HINT;
    RETURN concat_ws('|', v_stato, v_vincolo, v_msg, v_detail, v_hint);
END;
$fn$;

SELECT is(pg_temp.solleva('TEST_RV_DUE', ARRAY['7/A', '1 marzo'], 'pgtap.registro_valori.frase'),
          'P0001|TEST_RV_DUE|Il documento 7/A e'' del 1 marzo.|Causa IT|Soluzione IT',
          '15. fn_log_and_raise_error: codice, frase composta, causa e soluzione');

SELECT is(pg_temp.solleva('TEST_RV_DUE', ARRAY['7/A'], 'pgtap.registro_valori.arita'),
          'P0001|TEST_RV_DUE|Il documento %s e'' del %s.|Causa IT|Soluzione IT',
          '16. valori insufficienti: l''errore di dominio parte lo stesso, col modello');

-- ============================================================
-- 17-18. La colonna e il presidio
-- ============================================================
SELECT is((SELECT ROW(format_type(a.atttypid, a.atttypmod), a.attnotnull, a.atthasdef)::text
             FROM pg_attribute a
            WHERE a.attrelid = 'dbops.error_log'::regclass
              AND a.attname = 'valori' AND NOT a.attisdropped),
          ROW('text[]', false, false)::text,
          '17. dbops.error_log.valori: text[], ammette NULL (riga di prima), nessun default');

-- ⛔ Chi rilegge il catalogo da se' torna ad avere una cascata delle lingue sua.
--   Il corpo di una BEGIN ATOMIC non sta in prosrc: queste si leggono tutte, e la sede,
--   che e' una di loro, si toglie per firma.
SELECT is_empty(
    $$SELECT p.oid::regprocedure::text
        FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
       WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
         AND n.nspname !~ '^pg_temp'
         AND p.oid <> 'script.fn_messaggio_errore_riga(text,text)'::regprocedure
         AND (p.prosrc LIKE '%messaggi_errore%' OR p.prosqlbody IS NOT NULL)
         AND dbops.fn_corpo_funzione(p.oid) ~* '(from|join)\s+(config\.)?messaggi_errore\y'$$,
    '18. config.messaggi_errore la legge solo script.fn_messaggio_errore_riga');

-- ============================================================
-- 19-22. Il canale
-- ============================================================
RESET myapp.dblink_log_connection;
SET LOCAL myapp.log_with_dblink = 'on';
SET LOCAL dbops.tx_id = '';

CREATE TEMP TABLE _canale ON COMMIT DROP AS
SELECT dbops.fn_get_or_create_session_tx_id() AS tx_id;

CREATE TEMP TABLE _valori ON COMMIT DROP AS
SELECT ARRAY['l''acqua', 'a,b', 'dice "x"', 'c:\n', '{y}', '', NULL]::text[] AS v;

SELECT script.fn_log_error_only('pgtap', 'pgtap.registro_valori.intatti', 'E_VALIDAZIONE',
                                '{}'::jsonb, NULL::uuid, VARIADIC (SELECT v FROM _valori));
SELECT script.fn_log_error_only('pgtap', 'pgtap.registro_valori.nessuno', 'E_VALIDAZIONE',
                                '{}'::jsonb, NULL::uuid, VARIADIC ARRAY[]::text[]);
SELECT pg_temp.solleva('E_VALIDAZIONE', ARRAY['uno', 'due'], 'pgtap.registro_valori.sollevato');
SELECT script.fn_log_error_only('pgtap', 'pgtap.registro_valori.fuori_catalogo', 'TEST_RV_ASSENTE',
                                '{}'::jsonb, NULL::uuid, VARIADIC ARRAY['primo']);

-- Le righe del canale sono di un'altra transazione, gia' confermata.
CREATE TEMP TABLE _righe ON COMMIT DROP AS
SELECT e.function_name, e.valori, m.codice, c.messaggio
  FROM dbops.error_log e
  JOIN config.messaggi_errore m ON m.id = e.messaggio_errore_id
 CROSS JOIN LATERAL script.fn_messaggio_errore_composto(m.codice, e.valori, 'it') c
 WHERE e.tx_id = (SELECT tx_id FROM _canale)
   AND e.function_name LIKE 'pgtap.registro\_valori.%';

SELECT CASE WHEN (SELECT tx_id <> script.uuid_nil() FROM _canale)
    THEN is((SELECT valori FROM _righe WHERE function_name = 'pgtap.registro_valori.intatti'),
            (SELECT v FROM _valori),
            '19. i valori arrivano intatti: apostrofo, virgola, virgolette, barra, graffe, vuoto, NULL')
    ELSE skip('19. canale di log non operativo in questo ambiente', 1)
END;

SELECT CASE WHEN (SELECT tx_id <> script.uuid_nil() FROM _canale)
    THEN is((SELECT valori FROM _righe WHERE function_name = 'pgtap.registro_valori.nessuno'),
            ARRAY[]::text[],
            '20. nessun valore: elenco vuoto, non NULL')
    ELSE skip('20. canale di log non operativo in questo ambiente', 1)
END;

SELECT CASE WHEN (SELECT tx_id <> script.uuid_nil() FROM _canale)
    THEN is((SELECT valori FROM _righe WHERE function_name = 'pgtap.registro_valori.sollevato'),
            ARRAY['uno', 'due'],
            '21. fn_log_and_raise_error registra i valori con cui ha sollevato')
    ELSE skip('21. canale di log non operativo in questo ambiente', 1)
END;

SELECT CASE WHEN (SELECT tx_id <> script.uuid_nil() FROM _canale)
    THEN is((SELECT ROW(codice, valori, messaggio LIKE '%TEST_RV_ASSENTE%')::text
               FROM _righe WHERE function_name = 'pgtap.registro_valori.fuori_catalogo'),
            ROW('E_MESSAGGIO_NON_DEFINITO', ARRAY['TEST_RV_ASSENTE', 'primo'], true)::text,
            '22. codice fuori catalogo: il codice in testa ai valori, e la frase riletta lo nomina')
    ELSE skip('22. canale di log non operativo in questo ambiente', 1)
END;

SELECT * FROM finish();
ROLLBACK;
