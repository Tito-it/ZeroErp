-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: lo schema dbops e' in sola lettura per l'app, tranne le tabelle che scrive.
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.11, L-1 (D-VS-9).
--   ChangeSet: 90_end/20261225-13 (forward), 20_code/dbops/20261225-12 (la fixture),
--   90_end/ci_apply/20260205-41 (v_dbops_scritte_dall_app),
--   scripts/sql/provision_zeroerp.sql (fase post).
--
-- ⭐ E' il presidio che tiene allineate le TRE sedi della postura (linee-guida SQL
--   §11.8), e la regola e' dello schema: i test 1-2 leggono il catalogo, non un elenco
--   di tabelle chiuse. Una tabella nuova di dbops che nasce scrivibile e' rossa qui: o
--   si chiude, o entra nell'elenco delle scritte nelle tre sedi e qui, con chi la scrive.
--
-- Elenco test (plan 10):
--   POSTURA
--    1) le tabelle che l'app scrive sono esattamente quelle dichiarate, coi loro verbi
--    2) l'app legge tutte le tabelle di dbops
--    3) una tabella che il proprietario crea domani non nasce scrivibile dall'app
--   COMPORTAMENTO, come app
--    4) dbops.fk_index_policy (il testo che il proprietario esegue): 42501
--    5) dbops.automazione_overlap (le espressioni del DDL): 42501
--    6) il verbo dell'accensione, INVOKER, scrive ancora la sua tabella
--   LA FIXTURE dbops.fn_pgtap_scrivi_registro
--    7) scrive un registro ammesso
--    8) i due registri che diventano DDL sono fuori elenco
--    9) e' SECURITY DEFINER col search_path fissato, e PUBLIC non la esegue
--   10) il cancello dell'ambiente viene prima di ogni scrittura
--
-- ⚠️ 4-5 provano l'APP: da owner sono rossi per costruzione.
-- ⚠️ 10 e' un presidio sul testo: l'app non puo' costruire un'installazione PRODUZIONE.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- 1-3 Postura
-- ============================================================
SELECT results_eq(
    $$ SELECT c.relname::text COLLATE "C",
              concat_ws(',',
                  CASE WHEN has_table_privilege('zeroerp_app', c.oid, 'INSERT')   THEN 'INSERT'   END,
                  CASE WHEN has_table_privilege('zeroerp_app', c.oid, 'UPDATE')   THEN 'UPDATE'   END,
                  CASE WHEN has_table_privilege('zeroerp_app', c.oid, 'DELETE')   THEN 'DELETE'   END,
                  CASE WHEN has_table_privilege('zeroerp_app', c.oid, 'TRUNCATE') THEN 'TRUNCATE' END)
         FROM pg_class c
        WHERE c.relnamespace = 'dbops'::regnamespace
          AND c.relkind IN ('r', 'p')
          AND has_table_privilege('zeroerp_app', c.oid, 'INSERT, UPDATE, DELETE, TRUNCATE')
        ORDER BY 1 $$,
    $$ VALUES ('ai_query_log'::text COLLATE "C", 'INSERT,UPDATE,DELETE'::text),
              ('audit_log',           'INSERT'),
              ('coda_lavori',         'INSERT,UPDATE,DELETE'),
              ('error_log',           'INSERT'),
              ('idempotency_keys',    'INSERT,UPDATE,DELETE'),
              ('processi_accensione', 'INSERT,UPDATE,DELETE'),
              ('request_log',         'INSERT,UPDATE,DELETE'),
              ('sessioni_utente',     'INSERT,UPDATE,DELETE') $$,
    '1) le tabelle di dbops che l''app scrive sono esattamente quelle dichiarate, coi loro verbi');

SELECT is(
    (SELECT string_agg(c.relname, ', ' ORDER BY c.relname)
       FROM pg_class c
      WHERE c.relnamespace = 'dbops'::regnamespace
        AND c.relkind IN ('r', 'p')
        AND NOT has_table_privilege('zeroerp_app', c.oid, 'SELECT')),
    NULL,
    '2) l''app legge tutte le tabelle di dbops');

SELECT is(
    (SELECT string_agg(a.privilege_type, ',' ORDER BY a.privilege_type)
       FROM pg_default_acl d
      CROSS JOIN LATERAL aclexplode(d.defaclacl) a
       JOIN pg_roles r ON r.oid = a.grantee
      WHERE d.defaclnamespace = 'dbops'::regnamespace
        AND d.defaclobjtype = 'r'
        AND d.defaclrole = (SELECT c.relowner FROM pg_class c WHERE c.oid = 'dbops.fk_index_policy'::regclass)
        AND r.rolname = 'zeroerp_app'
        AND a.privilege_type IN ('INSERT', 'UPDATE', 'DELETE', 'TRUNCATE')),
    NULL,
    '3) una tabella che il proprietario crea domani in dbops non nasce scrivibile dall''app');

-- ============================================================
-- 4-6 Comportamento
-- ============================================================
SELECT throws_ok(
    $$ UPDATE dbops.fk_index_policy SET dll_command = dll_command WHERE false $$,
    '42501', NULL,
    '4) come app, il testo degli indici non si scrive: permesso negato');

SELECT throws_ok(
    $$ UPDATE dbops.automazione_overlap SET key_expressions = key_expressions WHERE false $$,
    '42501', NULL,
    '5) come app, le espressioni dei vincoli di sovrapposizione non si scrivono: permesso negato');

SELECT lives_ok(
    $$ SELECT dbops.fn_imposta_accensione_processo('smoke_notturno', false, 'pgTAP: postura di dbops') $$,
    '6) il verbo dell''accensione, INVOKER, scrive ancora dbops.processi_accensione');

-- ============================================================
-- 7-10 La fixture dei test
-- ============================================================
SELECT is(
    dbops.fn_pgtap_scrivi_registro('dbops.processi',
        '{"id": 9861, "codice": "PGTAP_POSTURA_DBOPS", "descrizione": "prova", "classe": "MANUTENZIONE",
          "canale": "CODA", "causa_fallimento": "PROGRAMMA"}'::jsonb) ->> 'codice',
    'PGTAP_POSTURA_DBOPS',
    '7) la fixture scrive un registro ammesso e ne rende la riga');

SELECT is(
    format('%s|%s',
        dbops.fn_pgtap_codice_errore($$SELECT dbops.fn_pgtap_scrivi_registro('dbops.fk_index_policy', '{"motivo": "x"}'::jsonb)$$),
        dbops.fn_pgtap_codice_errore($$SELECT dbops.fn_pgtap_scrivi_registro('dbops.automazione_overlap', '{"enabled": false}'::jsonb)$$)),
    'E_SCRIPT_CHIAMATA_NON_VALIDA|E_SCRIPT_CHIAMATA_NON_VALIDA',
    '8) i registri il cui testo diventa DDL del proprietario sono fuori elenco');

SELECT is(
    (SELECT format('%s|%s|%s', p.prosecdef, array_to_string(p.proconfig, ';'),
                   EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                            WHERE a.grantee = 0))
       FROM pg_proc p
      WHERE p.oid = 'dbops.fn_pgtap_scrivi_registro(regclass, jsonb, jsonb)'::regprocedure),
    't|search_path=pg_catalog, public, pg_temp|f',
    '9) la fixture e'' SECURITY DEFINER col search_path fissato, e PUBLIC non la esegue');

SELECT ok(
    (SELECT strpos(p.prosrc, 'E_DATI_DI_SVILUPPO_IN_PRODUZIONE') > 0
            AND strpos(p.prosrc, 'NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente)')
                BETWEEN 1 AND strpos(p.prosrc, 'RETURN script.fn_scrivi_riga_da_jsonb')
       FROM pg_proc p
      WHERE p.oid = 'dbops.fn_pgtap_scrivi_registro(regclass, jsonb, jsonb)'::regprocedure),
    '10) il cancello dell''ambiente viene prima della scrittura');

SELECT * FROM finish();
ROLLBACK;
