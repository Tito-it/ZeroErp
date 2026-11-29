-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test STRUTTURALE: una SECURITY DEFINER non si esegue per default
--
-- Decisione di Tid, 2026-11-29 (b). ChangeSet: 90_end/20261128-32 (il forward),
--   90_end/ci_apply/20260205-41 (il loop dei grant, che chiude la DEFINER di
--   domani nei suoi schemi), scripts/sql/provision_zeroerp.sql fase post
--   (zeroerp_job su maintenance.fn_sveglia_accesa). Regola: linee-guida-sql §11.8.
--
-- ⭐ PERCHE' LE DEFINER E SOLO LORO. Una DEFINER gira come il proprietario:
--   aperta a PUBLIC la chiama ogni ruolo che si connette, non solo l'app a cui
--   e' destinata (che la riceve per nome). Una INVOKER gira coi permessi di chi
--   chiama, e l'EXECUTE di PUBLIC non gli da' niente: resta fuori.
--
-- ⭐ L'ECCEZIONE, A CRITERIO: le DEFINER di un SUPERUSER (postgres, il registro
--   dbops.sec_functions_owner). L'ACL non le difende — il cambio di proprietario
--   la rimappa — e si difendono nel corpo (linee-guida-sql §11.8). Le chiamano
--   anche zeroerp_log (dblink) e zeroerp_job: restano aperte, e il test 2 lo
--   dice invece di tacerlo.
--
-- ⚠️ GIRA COME L'APPLICAZIONE (runner di default). Il caso costruito (una DEFINER
--   nuova) chiede DDL, che l'app non puo' fare: il presidio e' il criterio sul
--   catalogo, che vale per ogni routine presente, e il test 3 dice che non
--   guarda il vuoto.
--
-- Elenco test (plan 5):
--   1 : nessuna DEFINER di un proprietario non superuser e' eseguibile da PUBLIC
--   2 : le DEFINER di superuser aperte a PUBLIC sono quelle del registro
--       dbops.sec_functions_owner e fn_sync_functions_owner (l'eccezione
--       dichiarata, per nome)
--   3 : il criterio non e' vuoto: le DEFINER di un proprietario non superuser ci sono
--   4 : l'app esegue maintenance.fn_sveglia_accesa (la legge il BE), per nome
--   5 : zeroerp_job esegue maintenance.fn_sveglia_accesa (il cancello dei passi
--       pgAgent); skip se il ruolo non c'e'
--
-- Read-only: tutto dentro BEGIN;/ROLLBACK;. Nessuna riga scritta.
-- ------------------------------------------------------------

BEGIN;

-- Contesto applicativo: il file non attraversa tabelle in RLS, ma la riga sta
-- qui perche' il preambolo e' un contratto (guardrail_pgtap_preambolo).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- Le DEFINER del database, fuori dalle estensioni, col proprietario.
CREATE TEMP TABLE _t_definer ON COMMIT DROP AS
SELECT p.oid,
       format('%I.%I(%s)', n.nspname, p.proname, pg_get_function_identity_arguments(p.oid)) AS firma,
       r.rolsuper AS di_superuser,
       has_function_privilege('public', p.oid, 'EXECUTE') AS aperta_a_public
  FROM pg_catalog.pg_proc p
  JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
  JOIN pg_catalog.pg_roles r     ON r.oid = p.proowner
 WHERE p.prosecdef
   AND n.nspname NOT IN ('pg_catalog', 'information_schema')
   AND NOT EXISTS (SELECT 1 FROM pg_catalog.pg_depend d
                    WHERE d.classid = 'pg_catalog.pg_proc'::regclass
                      AND d.objid   = p.oid
                      AND d.deptype = 'e');

SELECT is_empty(
    $$SELECT firma FROM _t_definer WHERE aperta_a_public AND NOT di_superuser ORDER BY 1$$,
    '1. nessuna SECURITY DEFINER di un proprietario non superuser e'' eseguibile da PUBLIC');

-- L'eccezione e' un registro, non un'abitudine: per nome (schema, funzione), perche'
--   arg_types del registro e' scritto a mano, con gli alias dei tipi. Piu' lo
--   strumento che il registro lo applica, dbops.fn_sync_functions_owner: e' di
--   postgres e fuori dal registro, e si difende leggendo session_user (il «caso
--   unico» di linee-guida-sql §11.8, presidio dbops/test-sec-functions-owner-riservato-v1).
SELECT set_eq(
    $$SELECT n.nspname || '.' || p.proname
        FROM _t_definer t
        JOIN pg_catalog.pg_proc p      ON p.oid = t.oid
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
       WHERE t.aperta_a_public AND t.di_superuser$$,
    $$SELECT s.schema_name || '.' || s.function_name
        FROM dbops.sec_functions_owner s
        JOIN pg_catalog.pg_namespace n ON n.nspname = s.schema_name
        JOIN pg_catalog.pg_proc p      ON p.pronamespace = n.oid AND p.proname = s.function_name
       WHERE p.prosecdef
      UNION
      SELECT 'dbops.fn_sync_functions_owner'$$,
    '2. le DEFINER aperte a PUBLIC sono quelle di superuser del registro dbops.sec_functions_owner');

SELECT cmp_ok(
    (SELECT count(*)::int FROM _t_definer WHERE NOT di_superuser),
    '>', 0,
    '3. il criterio non guarda il vuoto: le DEFINER di un proprietario non superuser ci sono');

-- «Per nome»: la voce dell'app nell'ACL, non has_function_privilege, che
--   risponde true anche da PUBLIC e non distinguerebbe il grant mancante.
SELECT ok(
    EXISTS (SELECT 1
              FROM pg_catalog.pg_proc p,
                   aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a
             WHERE p.oid = 'maintenance.fn_sveglia_accesa(text)'::regprocedure
               AND a.grantee = 'zeroerp_app'::regrole
               AND a.privilege_type = 'EXECUTE'),
    '4. l''app esegue maintenance.fn_sveglia_accesa per nome, non da PUBLIC');

SELECT CASE
         WHEN EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'zeroerp_job')
         THEN ok(has_function_privilege('zeroerp_job', 'maintenance.fn_sveglia_accesa(text)', 'EXECUTE'),
                 '5. zeroerp_job esegue maintenance.fn_sveglia_accesa: il cancello dei passi pgAgent')
         ELSE skip('5. zeroerp_job non c''e'' su questo database: niente passi pgAgent da servire', 1)
       END;

SELECT * FROM finish();
ROLLBACK;
