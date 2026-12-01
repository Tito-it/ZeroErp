-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_parametro_obbligatorio_di_sessione
--       Il valore di un parametro che il chiamante non puo' fare a meno di
--       avere, con la cascata degli override della sessione; assente o vuoto
--       E_CONFIG_MANCANTE. Building block della famiglia «codice proposto da
--       un parametro» (regola del 2, Tid 2026-12-01).
--       Brief: brief-db-tipi-di-garanzia-del-cliente §3.10. ChangeSet: 20261201-11 … -14.
--
-- Elenco test (plan 8):
--  1) il BB esiste
--  2) senza override: il valore del parametro
--  3) l'override per funzione (p_chi) vince: la cascata passa da qui
--  4) il parametro vuoto: E_CONFIG_MANCANTE
--  5) il parametro di soli spazi: E_CONFIG_MANCANTE
--  6) il parametro che non esiste: lo ferma la cascata (E_ERRORE_PARAMETRI_TABELLA)
--  7) ⭐ regola del 2: le tre funzioni del codice proposto chiamano il BB
--  8) ⭐ ... e nessuna rilegge il parametro da sola (la copia e' ritirata)
--
-- Scopo:
--  - il parametro lo costruisce il test (regola zero): nessun parametro di oggi
--    decide l'esito, e gli spazi non passerebbero il registro FK-surrogata di
--    un parametro vero;
--  - 7-8 leggono il corpo delle funzioni (prosrc, il testo scritto, non quello
--    che PostgreSQL ricostruisce): una quarta copia della lettura obbligatoria
--    in una delle tre lo fa diventare rosso.
--  - Gira come app: l'app scrive config.parameters e parameter_overrides.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

SELECT has_function('script', 'fn_parametro_obbligatorio_di_sessione',
    ARRAY['character varying', 'text'],
    '1) script.fn_parametro_obbligatorio_di_sessione(varchar, text) esiste');

-- ============================================================
-- Fixture: un parametro del test, testo libero, con override
-- ============================================================
INSERT INTO config.parameters (id, code, default_value, description, ammette_override, tipo_valore)
SELECT COALESCE(max(p.id), 0) + 1000, 'PGTAP_BB_OBBLIGATORIO', 'VALORE_DEFAULT',
       'pgTAP: il parametro del test del BB', true, 'TESTO'
  FROM config.parameters p;

SELECT is(script.fn_parametro_obbligatorio_di_sessione('PGTAP_BB_OBBLIGATORIO', 'pgTAP chi'),
    'VALORE_DEFAULT',
    '2) senza override: il valore del parametro');

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, function_name)
SELECT p.id, 'VALORE_OVERRIDE', 'pgTAP chi'
  FROM config.parameters p WHERE p.code = 'PGTAP_BB_OBBLIGATORIO';

SELECT is(script.fn_parametro_obbligatorio_di_sessione('PGTAP_BB_OBBLIGATORIO', 'pgTAP chi'),
    'VALORE_OVERRIDE',
    '3) l''override per funzione vince: il BB legge con la cascata di sessione');

DELETE FROM config.parameter_overrides o
 USING config.parameters p
 WHERE p.id = o.parameter_id AND p.code = 'PGTAP_BB_OBBLIGATORIO';

-- ============================================================
-- 4-6) Il valore che manca
-- ============================================================
UPDATE config.parameters SET default_value = '' WHERE code = 'PGTAP_BB_OBBLIGATORIO';

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT script.fn_parametro_obbligatorio_di_sessione('PGTAP_BB_OBBLIGATORIO', 'pgTAP')$$),
    'E_CONFIG_MANCANTE',
    '4) il parametro vuoto: E_CONFIG_MANCANTE');

UPDATE config.parameters SET default_value = '   ' WHERE code = 'PGTAP_BB_OBBLIGATORIO';

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT script.fn_parametro_obbligatorio_di_sessione('PGTAP_BB_OBBLIGATORIO', 'pgTAP')$$),
    'E_CONFIG_MANCANTE',
    '5) il parametro di soli spazi: E_CONFIG_MANCANTE');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT script.fn_parametro_obbligatorio_di_sessione('PGTAP_BB_NON_ESISTE', 'pgTAP')$$),
    'E_ERRORE_PARAMETRI_TABELLA',
    '6) il parametro che non esiste: lo ferma la cascata');

-- ============================================================
-- 7-8) Regola del 2: una sede sola per la lettura obbligatoria
-- ============================================================
SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('script.fn_stato_proposto_id(text)'::regprocedure,
                      'script.fn_tipo_contatto_proposto_id(text)'::regprocedure,
                      'anagrafiche.fn_garanzia_tipo_proposto(text)'::regprocedure)
        AND p.prosrc LIKE '%script.fn_parametro_obbligatorio_di_sessione(%'),
    3,
    '7) le tre funzioni del codice proposto chiamano il BB');

SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('script.fn_stato_proposto_id(text)'::regprocedure,
                      'script.fn_tipo_contatto_proposto_id(text)'::regprocedure,
                      'anagrafiche.fn_garanzia_tipo_proposto(text)'::regprocedure)
        AND (p.prosrc LIKE '%fn_get_parameter_di_sessione(%'
             OR p.prosrc LIKE '%''E_CONFIG_MANCANTE''%')),   -- il codice sollevato, non un commento
    0,
    '8) nessuna delle tre rilegge il parametro da sola ne'' solleva E_CONFIG_MANCANTE: la copia e'' ritirata');

SELECT * FROM finish();
ROLLBACK;
