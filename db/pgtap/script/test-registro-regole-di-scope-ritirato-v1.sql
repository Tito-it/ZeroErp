-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il registro delle regole di scope e le funzioni che gli giravano
--   intorno sono ritirati, e il ritiro tiene anche dopo ci_apply (le
--   automazioni lavorano per pattern: una madre sopravvissuta si vedrebbe
--   ricreare l'ombra, e una FK sopravvissuta il trigger sul padre).
-- ChangeSet: 20_code/script/20261224-16, -17; 20_code/dbops/20261224-18;
--   80_data/changelog/20261224-19, -20, -21
--
-- Indice test (plan 10):
--   1) le due tabelle del registro non esistono
--   2) le loro ombre di storico non esistono e non sono rinate
--   3) le cinque funzioni ritirate non esistono, in nessuna firma
--   4) della famiglia fn_scope_ef_whitelist* resta solo via_efba
--   5) nessun trigger nomina piu' le due tabelle negli argomenti (quello sul
--      padre anagrafiche.identita_digitali non e' rimasto e non e' rinato)
--   6) nessuna funzione nomina piu' un nome ritirato
--   7) nessuna policy e nessuna vista nomina piu' un nome ritirato
--   8) nessun COMMENT nomina piu' un nome ritirato
--   9) nessuna riga per le due tabelle in dbops.storico_scope_policy e in
--      config.storico_set_storicizza
--  10) nessuna riga per le loro FK in dbops.fk_index_policy
--
-- ⭐ Perche' un test per un DROP: il test gira in CI dopo ci_apply, cioe' dopo
--   il giro che potrebbe far rinascere un'ombra o un trigger, e dopo la
--   convergenza di 90_end che riscrive il COMMENT dei risolutori. E tiene a
--   zero i nomi: chi ne riscrive uno in un corpo o in un COMMENT lo vede rosso.
--
-- ⚠️ I nomi si cercano SENZA schema: il testo che PostgreSQL ricostruisce
--   (policy, viste, BEGIN ATOMIC) lo toglie quando lo schema e' nel percorso
--   di chi legge. \m e \M sono i confini di parola: fn_scope_ef_whitelist non
--   trova fn_scope_ef_whitelist_via_efba, che resta, e scope_policy non trova
--   dbops.storico_scope_policy, che e' un'altra cosa.
-- ------------------------------------------------------------

BEGIN;

-- Il test legge solo il catalogo e tre registri senza RLS: la veste
-- applicativa si dichiara comunque, e' il contratto del runner.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- Nessuna scrittura: la riga e' obbligatoria (guardrail_pgtap_preambolo) e innocua.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- I nomi ritirati, in una sede sola per tutto il file.
CREATE TEMP TABLE _ritirati AS
SELECT '\m(fn_scope_ef_whitelist|fn_scope_ef_whitelist_via_sr|fn_scope_ba_ownership'
       || '|fn_scope_fornitore_ownership|fn_check_ba_visible_for_emittenti'
       || '|scope_policy|identita_scope_bindings)\M' AS regex;

SELECT is_empty(
    $$SELECT n.nspname || '.' || c.relname
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
       WHERE n.nspname = 'config'
         AND c.relname IN ('scope_policy', 'identita_scope_bindings')$$,
    '1) config.scope_policy e config.identita_scope_bindings non esistono');

SELECT is_empty(
    $$SELECT n.nspname || '.' || c.relname
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
       WHERE n.nspname = 'storico'
         AND c.relname IN ('scope_policy', 'identita_scope_bindings')$$,
    '2) le due ombre di storico non esistono e non sono rinate a ci_apply');

SELECT is_empty(
    $$SELECT p.proname::text
        FROM pg_proc p
       WHERE p.pronamespace = 'script'::regnamespace
         AND p.proname IN ('fn_scope_ef_whitelist', 'fn_scope_ef_whitelist_via_sr',
                           'fn_scope_ba_ownership', 'fn_scope_fornitore_ownership',
                           'fn_check_ba_visible_for_emittenti')$$,
    '3) le cinque funzioni ritirate non esistono, in nessuna firma');

SELECT is(
    (SELECT array_agg(p.proname::text ORDER BY p.proname::text)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname ~ '^fn_scope_ef_whitelist'),
    ARRAY['fn_scope_ef_whitelist_via_efba'],
    '4) della famiglia fn_scope_ef_whitelist* resta solo via_efba');

-- Per argomenti, non per nome: il nome generato porta un hash. Gli argomenti
--   sono separati da un byte nullo, che encode() scrive `\000`: lo zero finale
--   farebbe parola con l'argomento che segue, e \m non troverebbe niente.
SELECT is_empty(
    $$SELECT t.tgrelid::oid::text || ' ' || t.tgname
        FROM pg_trigger t
       WHERE NOT t.tgisinternal
         AND replace(encode(t.tgargs, 'escape'), '\000', ' ')
             ~ '\m(scope_policy|identita_scope_bindings)\M'$$,
    '5) nessun trigger nomina le due tabelle negli argomenti');

SELECT is_empty(
    $$SELECT n.nspname || '.' || p.proname
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
       WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
         AND n.nspname !~ '^pg_temp'
         AND p.prokind IN ('f', 'p')
         AND pg_get_functiondef(p.oid) ~ (SELECT regex FROM _ritirati)$$,
    '6) nessuna funzione nomina piu'' un nome ritirato');

SELECT is_empty(
    $$SELECT 'policy ' || pol.schemaname || '.' || pol.tablename || '.' || pol.policyname
        FROM pg_policies pol
       WHERE coalesce(pol.qual, '') || ' ' || coalesce(pol.with_check, '')
             ~ (SELECT regex FROM _ritirati)
      UNION ALL
      SELECT 'vista ' || v.schemaname || '.' || v.viewname
        FROM pg_views v
       WHERE v.schemaname NOT IN ('pg_catalog', 'information_schema')
         AND v.definition ~ (SELECT regex FROM _ritirati)$$,
    '7) nessuna policy e nessuna vista nomina piu'' un nome ritirato');

SELECT is_empty(
    $$SELECT pg_describe_object(d.classoid, d.objoid, d.objsubid)
        FROM pg_description d
       WHERE d.description ~ (SELECT regex FROM _ritirati)$$,
    '8) nessun COMMENT nomina piu'' un nome ritirato');

SELECT is(
    (SELECT count(*)::int FROM dbops.storico_scope_policy
      WHERE schema_tabella = 'config'
        AND nome_tabella IN ('scope_policy', 'identita_scope_bindings'))
  + (SELECT count(*)::int FROM config.storico_set_storicizza
      WHERE table_name IN ('config.scope_policy', 'config.identita_scope_bindings')),
    0,
    '9) nessuna riga per le due tabelle in dbops.storico_scope_policy e in config.storico_set_storicizza');

SELECT is(
    (SELECT count(*)::int FROM dbops.fk_index_policy
      WHERE schema_name = 'config'
        AND table_name IN ('scope_policy', 'identita_scope_bindings')),
    0,
    '10) nessuna riga per le loro FK in dbops.fk_index_policy');

SELECT * FROM finish();
ROLLBACK;
