-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le funzioni interne di anagrafiche non le esegue l'applicazione.
-- Oggetti: anagrafiche.fn_credenziale_di_altra_persona,
--   anagrafiche.fn_guard_credenziale_stessa_persona,
--   anagrafiche.fn_guard_riuso_credenziale_confermato,
--   anagrafiche.fn_guard_gestione_veste,
--   anagrafiche.fn_iscrizione_cliente_proposto,
--   anagrafiche.fn_utility_aperte_iscrizione,
--   anagrafiche.fn_check_decisione_iscrizione (la controprova).
-- Brief: brief-db-revisione-anagrafiche-fix §2 F8, §5 D1 (Tid, 2026-12-13: le
--   funzioni che chiama solo un verbo perdono l'EXECUTE di PUBLIC e dell'app,
--   col REVOKE di §11.8 delle linee guida SQL).
--
-- ⭐ Il difetto: sono INVOKER ed eseguibili da PUBLIC e da zeroerp_app. Non e'
--   un buco di sicurezza: chiamate dall'app risponderebbero sotto la RLS, cioe'
--   una risposta sbagliata a chi non e' un verbo. Ognuna la chiamano solo
--   verbi DEFINER o madri riservate (censimento del 2026-12-14 sui corpi e
--   sulle viste).
-- ⭐ fn_check_decisione_iscrizione resta dell'app: la legge
--   anagrafiche.vw_iscrizioni_azioni, che e' security_invoker. Era nell'elenco
--   di F8, ed e' la controprova (7).
-- ⚠️ L'elenco 1-6 e' quello di F8, non il censimento di D1: il giro lo allarga a
--   tutte le funzioni interne dello schema, e questo test con lui.
-- ⛔ Rosso fino alla correzione di F8 (1-6).
--
-- Elenco test (plan 7):
--   1-6) ⛔ la funzione non e' eseguibile da zeroerp_app ne' da PUBLIC
--   7)   controprova: fn_check_decisione_iscrizione e' dell'app, perche' la
--        legge una vista security_invoker
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- 'app|public' di una firma: t/f per ciascuno.
CREATE OR REPLACE FUNCTION pg_temp.eseguibile(p regprocedure) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s', has_function_privilege('zeroerp_app', p, 'EXECUTE'),
                           has_function_privilege('public', p, 'EXECUTE'))
$$;

SELECT is(pg_temp.eseguibile('anagrafiche.fn_credenziale_di_altra_persona(integer, uuid, text)'),
          'f|f', '1) fn_credenziale_di_altra_persona: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_credenziale_stessa_persona(integer, uuid, text, text, text)'),
          'f|f', '2) fn_guard_credenziale_stessa_persona: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_riuso_credenziale_confermato(text, integer, integer, text)'),
          'f|f', '3) fn_guard_riuso_credenziale_confermato: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_gestione_veste(integer, config.ruolo_applicativo, bigint)'),
          'f|f', '4) fn_guard_gestione_veste: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_iscrizione_cliente_proposto(bigint)'),
          'f|f', '5) fn_iscrizione_cliente_proposto: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_utility_aperte_iscrizione(bigint)'),
          'f|f', '6) fn_utility_aperte_iscrizione: ne'' dell''app ne'' di PUBLIC');

SELECT is(
    (SELECT has_function_privilege('zeroerp_app', 'anagrafiche.fn_check_decisione_iscrizione(bigint)', 'EXECUTE')
        AND 'security_invoker=true' = ANY (c.reloptions)
       FROM pg_class c WHERE c.oid = 'anagrafiche.vw_iscrizioni_azioni'::regclass),
    true,
    '7) controprova: fn_check_decisione_iscrizione e'' dell''app, la legge una vista security_invoker');

SELECT * FROM finish();
ROLLBACK;
