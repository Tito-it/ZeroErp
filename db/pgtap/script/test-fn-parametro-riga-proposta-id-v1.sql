-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il giudizio sul valore di un parametro che propone una riga ha UNA sede:
--   script.fn_parametro_riga_proposta_id cerca la riga nella tabella e nella
--   colonna che config.parameter_fk_surrogate dichiara per il parametro, e
--   solleva E_DEFAULT_ERRATO se il valore non ne nomina nessuna.
--   script.fn_parameter_fk_surrogate_regola (p_anche_spente).
--   Brief: brief-db-revisione-script §4.4 (Q-S-10; D-SU-5).
--   ChangeSet: 20261223-08 (il risolutore), -09 (il BB), -10 ... -13 (i lettori).
--
-- I casi si COSTRUISCONO: una tabella di prova e una regola del registro che la
--   dichiara. I lettori veri (tipo di contatto, stato, garanzia, iscrizione)
--   hanno i loro test: anagrafiche/test-tipo-contatto-proposto-v1,
--   test-clienti-garanzia-tipo-catalogo-v1, test-iscrizione-v1.
--
-- Elenco test (plan 14):
--   1) il risolutore ha una firma sola, e nessun risolutore di passaggio
--   2) il valore nomina una riga: il suo id
--   3) il valore non nomina nessuna riga -> E_DEFAULT_ERRATO
--   4) il messaggio nomina la tabella del registro, il parametro e il valore
--   5) ⭐ regola spenta: il risolutore di chi scrive non la vede piu' ...
--   6) ... quello di chi legge si'
--   7) ... e il BB giudica ancora: la riga buona
--   8) ... e rifiuta ancora il valore senza riga (D-SU-5)
--   9) il valore nomina piu' righe -> E_SCRIPT_CHIAMATA_NON_VALIDA, mai una a caso
--  10) parametro senza regola -> E_SCRIPT_CHIAMATA_NON_VALIDA
--  11) ⭐ ogni chiamata al BB passa il parametro come letterale (presidio sulla FORMA)
--  12) ⭐ ogni parametro passato al BB ha la sua regola, EXACT, su una tabella con la colonna id
--  13) i lettori del BB sono quelli dichiarati: una copia nuova del giudizio si vede qui
--  14) ⭐ un lettore vero, col registro spento: lo stato proposto scritto con la regola
--        spenta e senza uno stato che lo porti -> E_DEFAULT_ERRATO da script.fn_stato_proposto_id
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- Il mondo: una tabella di prova e la regola che la dichiara
-- ============================================================
CREATE TEMP TABLE _bersaglio (id bigint PRIMARY KEY, codice text NOT NULL) ON COMMIT DROP;
INSERT INTO _bersaglio VALUES (101, 'UNO'), (102, 'DOPPIO'), (103, 'DOPPIO');

INSERT INTO config.parameter_fk_surrogate (code_pattern, match_mode, target_schema, target_table, target_column, note)
VALUES ('PGTAP_QS10_PROPOSTO', 'EXACT', 'pg_temp', '_bersaglio', 'codice', 'pgTAP: regola di prova');

-- 1
SELECT is(
    (SELECT array_agg(p.pronargs::int)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname LIKE 'fn_parameter_fk_surrogate_regola%'),
    ARRAY[2],
    'script.fn_parameter_fk_surrogate_regola ha una firma sola, a due parametri');

-- 2
SELECT is(script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'UNO', 'script.pgtap'),
          101::bigint, 'il valore nomina una riga: il suo id');

-- 3
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'NESSUNO', 'script.pgtap')$$),
    'E_DEFAULT_ERRATO',
    'il valore non nomina nessuna riga: E_DEFAULT_ERRATO');

-- 4
SELECT throws_like(
    $$SELECT script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'NESSUNO', 'script.pgtap',
                                                  jsonb_build_object('chi', 'pgtap'))$$,
    '%pg_temp._bersaglio%PGTAP_QS10_PROPOSTO%NESSUNO%',
    'il messaggio nomina la tabella del registro, il parametro e il valore');

-- 5-8: la regola spenta
UPDATE config.parameter_fk_surrogate SET enabled = false WHERE code_pattern = 'PGTAP_QS10_PROPOSTO';

SELECT is(script.fn_parameter_fk_surrogate_regola('PGTAP_QS10_PROPOSTO'), NULL,
          'regola spenta: chi rifiuta alla scrittura non la vede');

SELECT is(script.fn_parameter_fk_surrogate_regola('PGTAP_QS10_PROPOSTO', true),
          (SELECT r.id FROM config.parameter_fk_surrogate r WHERE r.code_pattern = 'PGTAP_QS10_PROPOSTO'),
          'regola spenta: chi legge il parametro la vede');

SELECT is(script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'UNO', 'script.pgtap'),
          101::bigint, 'regola spenta: il BB rende ancora la riga');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'NESSUNO', 'script.pgtap')$$),
    'E_DEFAULT_ERRATO',
    'regola spenta: il BB rifiuta ancora il valore senza riga');

UPDATE config.parameter_fk_surrogate SET enabled = true WHERE code_pattern = 'PGTAP_QS10_PROPOSTO';

-- 9
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_parametro_riga_proposta_id('PGTAP_QS10_PROPOSTO', 'DOPPIO', 'script.pgtap')$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    'il valore nomina piu'' righe: errore di montaggio, mai una riga a caso');

-- 10
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_parametro_riga_proposta_id('PGTAP_QS10_SENZA_REGOLA', 'UNO', 'script.pgtap')$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    'parametro senza regola: errore di montaggio');

-- ============================================================
-- I presidi: chi chiama il BB
-- ============================================================
-- La chiamata si riconosce dalla parentesi attaccata al nome: nei commenti il nome
-- sta in una frase.
CREATE TEMP TABLE _chiamate ON COMMIT DROP AS
SELECT format('%I.%I', n.nspname, p.proname) AS funzione,
       (SELECT count(*) FROM regexp_matches(p.prosrc, 'fn_parametro_riga_proposta_id\(', 'g')) AS chiamate,
       ARRAY(SELECT m[1] FROM regexp_matches(p.prosrc, 'fn_parametro_riga_proposta_id\(\s*''([^'']+)''', 'g') m) AS codici
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
   AND p.prokind = 'f'
   AND p.oid <> 'script.fn_parametro_riga_proposta_id'::regproc
   AND p.prosrc ~ 'fn_parametro_riga_proposta_id\(';

-- 11
SELECT is(
    (SELECT coalesce(string_agg(c.funzione, ', ' ORDER BY c.funzione), '')
       FROM _chiamate c WHERE c.chiamate <> cardinality(c.codici)),
    '',
    'ogni chiamata al BB passa il codice del parametro come letterale');

-- 12
SELECT is(
    (SELECT coalesce(string_agg(DISTINCT x.codice, ', ' ORDER BY x.codice), '')
       FROM _chiamate c
      CROSS JOIN LATERAL unnest(c.codici) AS x(codice)
      WHERE NOT EXISTS (
                SELECT 1
                  FROM config.parameter_fk_surrogate r
                  JOIN pg_namespace tn ON tn.nspname = r.target_schema
                  JOIN pg_class tc ON tc.relnamespace = tn.oid AND tc.relname = r.target_table
                  JOIN pg_attribute ta ON ta.attrelid = tc.oid AND ta.attname = 'id' AND NOT ta.attisdropped
                 WHERE r.match_mode = 'EXACT'
                   AND r.code_pattern = x.codice)),
    '',
    'ogni parametro passato al BB ha la sua regola EXACT, su una tabella con la colonna id');

-- 13
SELECT is(
    ARRAY(SELECT c.funzione FROM _chiamate c ORDER BY c.funzione),
    ARRAY['anagrafiche.fn_garanzia_tipo_proposto',
          'anagrafiche.fn_iscrizione_cliente_proposto',
          'script.fn_stato_proposto_id',
          'script.fn_tipo_contatto_proposto_id'],
    'i lettori del BB sono i quattro dichiarati');

-- 14: per ultimo, rompe la configurazione
UPDATE config.parameter_fk_surrogate SET enabled = false WHERE code_pattern = 'STATO_PROPOSTO_ISO2';
UPDATE config.parameters SET default_value = '@@' WHERE code = 'STATO_PROPOSTO_ISO2';

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT script.fn_stato_proposto_id('pgTAP')$$),
    'E_DEFAULT_ERRATO',
    'registro spento e stato proposto senza stato: il lettore rifiuta ancora');

SELECT * FROM finish();
ROLLBACK;
