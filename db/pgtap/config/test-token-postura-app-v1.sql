-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il token monouso e' dei verbi: l'app non ha nessun privilegio sulla
--       tabella, e le due funzioni senza guard le raggiungono solo i verbi
-- ChangeSet: 90_end/20261210-60 (il forward), le liste v_tabelle_nessun_accesso_app
--            e v_fn_riservate del loop 90_end/ci_apply/20260205-41, i blocchi «IL
--            TOKEN E' DEI VERBI» e «LA PORTA SULLE FUNZIONI» di
--            scripts/sql/provision_zeroerp.sql; 20261210-56 (il presidio RLS);
--            90_end/20261214-35, la voce config.tipi_token_monouso di
--            v_tabelle_sola_lettura_app e il blocco «I TIPI DI TOKEN MONOUSO» del
--            provisioning (7, 8)
-- Brief: brief-db-accessi-area-clienti §5.15.16, F (giro 2);
--        brief-db-revisione-anagrafiche-fix, D2 (7, 8)
--
-- ⭐ E' il presidio delle TRE sedi (linee-guida-sql §11.8): sul database ricostruito
--   da zero il provisioning gira per ultimo, e senza la sua riga riaprirebbe la
--   tabella in silenzio.
-- Gira come l'applicazione (runner di default): 2 e 5 provano il rifiuto vero. Da
--   proprietario passerebbero, e sono rossi per costruzione con PGTAP_RUNNER=owner.
-- Che i flussi funzionino senza privilegi lo prova config/test-token-verbi-v1, che
--   gira come app e non nomina la tabella.
--
-- Elenco test (plan 8):
--    1) nessun privilegio dell'app ne' di PUBLIC sulla tabella, nemmeno su una
--       colonna
--    2) ⛔ SELECT, INSERT, UPDATE e DELETE dell'app: permesso negato (42501)
--    3) nessuna vista leggibile dall'app legge la tabella
--    4) anagrafiche.fn_togli_revoca_veste e script.fn_azzera_tentativi_credenziale:
--       ne' dell'app ne' di PUBLIC
--    5) ⛔ l'app che le chiama: permesso negato (42501)
--    6) il presidio della RLS non nomina piu' la tabella: ne' scoperta ne' a registro
--    7) il vocabolario dei tipi di token: all'app e a PUBLIC solo SELECT
--    8) ⛔ l'app lo legge; INSERT, UPDATE e DELETE: permesso negato (42501)
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- Esegue un'istruzione e ne restituisce lo SQLSTATE, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

-- Le ACL dal catalogo: nessuna voce per un ruolo diverso dal proprietario che sia
-- l'app o PUBLIC (grantee 0).
SELECT is(
    (SELECT string_agg(DISTINCT x.privilege_type, ', ' ORDER BY x.privilege_type)
       FROM (SELECT g.grantee, g.privilege_type
               FROM pg_class c CROSS JOIN LATERAL aclexplode(c.relacl) g
              WHERE c.oid = 'config.token_monouso'::regclass
             UNION ALL
             SELECT g.grantee, g.privilege_type
               FROM pg_attribute a CROSS JOIN LATERAL aclexplode(a.attacl) g
              WHERE a.attrelid = 'config.token_monouso'::regclass) x
      WHERE x.grantee = 0 OR x.grantee = (SELECT oid FROM pg_roles WHERE rolname = 'zeroerp_app')),
    NULL,
    '1) l''app e PUBLIC non hanno nessun privilegio sul token, nemmeno su una colonna');

SELECT is(
    (SELECT string_agg(pg_temp.sqlstate(x.istr), '|' ORDER BY x.n)
       FROM (VALUES (1, 'SELECT id FROM config.token_monouso WHERE false'),
                    (2, 'INSERT INTO config.token_monouso (token_hash) SELECT ''x'' WHERE false'),
                    (3, 'UPDATE config.token_monouso SET utilizzato = utilizzato WHERE false'),
                    (4, 'DELETE FROM config.token_monouso WHERE false')) x(n, istr)),
    '42501|42501|42501|42501',
    '2) lettura, inserimento, modifica e cancellazione dell''app: permesso negato');

-- Una vista senza security_invoker leggerebbe coi permessi del proprietario.
SELECT is(
    (SELECT string_agg(DISTINCT r.ev_class::regclass::text, ', ')
       FROM pg_depend d JOIN pg_rewrite r ON r.oid = d.objid
      WHERE d.classid = 'pg_rewrite'::regclass
        AND d.refclassid = 'pg_class'::regclass
        AND d.refobjid = 'config.token_monouso'::regclass
        AND has_table_privilege('zeroerp_app', r.ev_class, 'SELECT')),
    NULL,
    '3) nessuna vista dell''app legge il token');

SELECT is(
    (SELECT count(*) || '|' || COALESCE(string_agg(p.proname, ', ' ORDER BY p.proname)
                                         FILTER (WHERE has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
                                                    OR has_function_privilege('public', p.oid, 'EXECUTE')), '')
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE (n.nspname, p.proname) IN (('anagrafiche', 'fn_togli_revoca_veste'),
                                       ('script', 'fn_azzera_tentativi_credenziale'))),
    '2|',
    '4) il segno della revoca e il freno del login: funzioni dei verbi, non dell''app');

SELECT is(
    pg_temp.sqlstate('SELECT anagrafiche.fn_togli_revoca_veste(1)') || '|' ||
    pg_temp.sqlstate('SELECT script.fn_azzera_tentativi_credenziale(1)'),
    '42501|42501',
    '5) l''app che le chiama da se'': permesso negato');

SELECT is(
    (SELECT string_agg(v.criterio || ' ' || v.stato, ', ') FROM dbops.vw_rls_perimetro_scoperto v
      WHERE (v.schema_tabella, v.nome_tabella) = ('config', 'token_monouso')),
    NULL,
    '6) il presidio della RLS non la nomina piu'': chiusa a tutti, e fuori dal registro del debito');

-- ============================================================
-- 7-8 Il vocabolario dei tipi: lo possiede il CSV, l'app lo legge
-- ============================================================
SELECT is(
    (SELECT string_agg(DISTINCT x.privilege_type, ', ' ORDER BY x.privilege_type)
       FROM (SELECT g.grantee, g.privilege_type
               FROM pg_class c CROSS JOIN LATERAL aclexplode(c.relacl) g
              WHERE c.oid = 'config.tipi_token_monouso'::regclass
             UNION ALL
             SELECT g.grantee, g.privilege_type
               FROM pg_attribute a CROSS JOIN LATERAL aclexplode(a.attacl) g
              WHERE a.attrelid = 'config.tipi_token_monouso'::regclass) x
      WHERE x.grantee = 0 OR x.grantee = (SELECT oid FROM pg_roles WHERE rolname = 'zeroerp_app')),
    'SELECT',
    '7) il vocabolario dei tipi di token: all''app e a PUBLIC solo la lettura');

SELECT is(
    (SELECT string_agg(pg_temp.sqlstate(x.istr), '|' ORDER BY x.n)
       FROM (VALUES (1, 'SELECT id FROM config.tipi_token_monouso WHERE false'),
                    (2, 'INSERT INTO config.tipi_token_monouso (codice_interno) SELECT ''X'' WHERE false'),
                    (3, 'UPDATE config.tipi_token_monouso SET invito = invito WHERE false'),
                    (4, 'DELETE FROM config.tipi_token_monouso WHERE false')) x(n, istr)),
    'ok|42501|42501|42501',
    '8) l''app legge il vocabolario; inserimento, modifica e cancellazione: permesso negato');

SELECT * FROM finish();
ROLLBACK;
