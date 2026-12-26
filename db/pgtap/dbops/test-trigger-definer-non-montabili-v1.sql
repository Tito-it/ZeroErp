-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test STRUTTURALE: una funzione trigger SECURITY DEFINER la monta solo il
--   proprietario
--
-- Decisione di Tid: Q-S-18 (2026-12-20), D-TF-1 (2026-12-23). ChangeSet:
--   90_end/20261223-76 (il forward), 90_end/ci_apply/20260205-41 (il loop dei
--   grant, che chiude la funzione di domani), scripts/sql/provision_zeroerp.sql
--   fase post (il blocco gemello). Regola: linee-guida-sql §11.8.
--
-- ⭐ PERCHE'. L'EXECUTE di una funzione trigger si controlla al CREATE TRIGGER,
--   non quando il trigger scatta. Una DEFINER gira come il proprietario: chi ha
--   l'EXECUTE la monta su una tabella sua e la fa lavorare, come proprietario,
--   sulle righe che sceglie lui. L'applicazione una tabella sua ce l'ha: una
--   temporanea (TEMP sul database) o una nello schema django (CREATE).
--
-- ⭐ PER SPECIE, NON PER NOME. Il criterio guarda ogni funzione trigger DEFINER
--   del database, fuori dalle estensioni: quella che nasce domani ci entra da
--   sola. Non c'e' l'eccezione delle funzioni di un superuser (il registro
--   dbops.sec_functions_owner): quelle restano di PUBLIC perche' qualcuno le
--   chiama, e una funzione trigger non la chiama nessuno.
--
-- ⚠️ E' IL PRESIDIO DELLE TRE SEDI (linee-guida-sql §11.8): verde su dev col
--   solo forward, rosso su un database ricostruito se il loop o il provisioning
--   perdono la regola. Su dev una funzione trigger DEFINER nuova nasce con
--   l'EXECUTE dell'app (privilegi di default) e resta rossa qui fino alla
--   passata ci_apply: e' la finestra che il loop chiude, non un falso rosso.
--
-- ⚠️ GIRA COME L'APPLICAZIONE (runner di default). I test 2-3 leggono il
--   catalogo e non dipendono da chi e' connesso. Il test 5 e' il comportamento,
--   e ha senso solo per un ruolo che NON possiede le funzioni: dal proprietario
--   (la prova di scripts/prova_changeset.py) si salta, dichiarandolo.
--
-- Elenco test (plan 5):
--   1 : il criterio non guarda il vuoto: le funzioni trigger DEFINER ci sono
--   2 : nessuna ha nell'ACL un EXECUTE a qualcuno che non sia il proprietario
--       (PUBLIC compreso; un ACL assente vale i default, cioe' PUBLIC)
--   3 : zeroerp_app non ne esegue nessuna, nemmeno per appartenenza a un ruolo
--   4 : gemello: su una tabella temporanea sua, chi gira il test un trigger lo
--       monta (con una funzione trigger sua): il 42501 del test 5 non viene dalla
--       tabella
--   5 : su quella tabella nessuna funzione trigger DEFINER si lascia montare
--
-- Read-only: tutto dentro BEGIN;/ROLLBACK;. Nessuna riga scritta.
-- ------------------------------------------------------------

BEGIN;

-- Contesto applicativo: il file non attraversa tabelle in RLS, ma la riga sta
-- qui perche' il preambolo e' un contratto (guardrail_pgtap_preambolo).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- Le funzioni trigger DEFINER del database, fuori dalle estensioni. Il nome si
-- compone da schema e funzione: una funzione trigger non ha argomenti, e il
-- testo di un regprocedure cambierebbe col search_path di chi legge.
CREATE TEMP TABLE _t_trg_definer ON COMMIT DROP AS
SELECT p.oid,
       p.proowner,
       n.nspname,
       p.proname,
       format('%I.%I', n.nspname, p.proname) AS nome,
       COALESCE(p.proacl, acldefault('f', p.proowner)) AS acl
  FROM pg_catalog.pg_proc p
  JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
 WHERE p.prosecdef
   AND p.prorettype = 'pg_catalog.trigger'::regtype
   AND NOT EXISTS (SELECT 1 FROM pg_catalog.pg_depend d
                    WHERE d.classid = 'pg_catalog.pg_proc'::regclass
                      AND d.objid   = p.oid
                      AND d.deptype = 'e');

SELECT cmp_ok(
    (SELECT count(*)::int FROM _t_trg_definer),
    '>', 0,
    '1. il criterio non guarda il vuoto: le funzioni trigger SECURITY DEFINER ci sono');

-- grantee = 0 e' PUBLIC: pg_roles non lo ha, e il nome lo da' il COALESCE.
SELECT is_empty(
    $$SELECT t.nome || ' <- ' || COALESCE(r.rolname, 'PUBLIC')
        FROM _t_trg_definer t
        CROSS JOIN LATERAL aclexplode(t.acl) a
        LEFT JOIN pg_catalog.pg_roles r ON r.oid = a.grantee
       WHERE a.privilege_type = 'EXECUTE'
         AND a.grantee <> t.proowner
       ORDER BY 1$$,
    '2. nessuna funzione trigger DEFINER ha un EXECUTE fuori dal proprietario: non la monta nessun altro');

SELECT is_empty(
    $$SELECT t.nome
        FROM _t_trg_definer t
       WHERE has_function_privilege('zeroerp_app', t.oid, 'EXECUTE')
       ORDER BY 1$$,
    '3. zeroerp_app non esegue nessuna funzione trigger DEFINER, nemmeno per appartenenza');

-- ============================================================
-- 4-5. Il comportamento: montarle da fuori
--   La madre e' una tabella temporanea: e' di chi gira il test, e l'app la crea
--   ovunque abbia TEMP. E' la strada piu' corta verso una tabella propria.
-- ============================================================
CREATE TEMP TABLE _t_madre (id bigint) ON COMMIT DROP;

-- Il gemello: una funzione trigger propria, INVOKER, sulla stessa tabella.
CREATE FUNCTION pg_temp.trgfn_pgtap_propria() RETURNS trigger
LANGUAGE plpgsql AS $f$ BEGIN RETURN NULL; END $f$;

SELECT lives_ok(
    $$ CREATE TRIGGER zz_pgtap_gemello AFTER INSERT ON pg_temp._t_madre
         FOR EACH ROW EXECUTE FUNCTION pg_temp.trgfn_pgtap_propria() $$,
    '4. gemello: sulla tabella temporanea un trigger con una funzione propria si monta');

-- Prova a montarle tutte e rende quelle che ci sono riuscite. Il 42501 e' il
-- rifiuto atteso; ogni altro errore risale e ferma il file, perche' vorrebbe
-- dire che il montaggio e' caduto prima di arrivare al permesso.
CREATE FUNCTION pg_temp.fn_pgtap_montate() RETURNS SETOF text
LANGUAGE plpgsql AS $f$
DECLARE
    -- Nudo: una riga della tabella temporanea della fixture.
    v_fn record;
BEGIN
    FOR v_fn IN SELECT t.nspname, t.proname, t.nome FROM _t_trg_definer t ORDER BY t.nome LOOP
        BEGIN
            EXECUTE format(
                'CREATE TRIGGER zz_pgtap_monta AFTER INSERT ON pg_temp._t_madre
                   FOR EACH ROW EXECUTE FUNCTION %I.%I()', v_fn.nspname, v_fn.proname);
            EXECUTE 'DROP TRIGGER zz_pgtap_monta ON pg_temp._t_madre';
            RETURN NEXT v_fn.nome;
        EXCEPTION WHEN insufficient_privilege THEN
            NULL;
        END;
    END LOOP;
END
$f$;

SELECT CASE
    WHEN EXISTS (SELECT 1 FROM _t_trg_definer t
                  WHERE pg_catalog.pg_has_role(current_user, t.proowner, 'USAGE'))
    THEN skip('5. chi gira il test possiede le funzioni (la prova da proprietario): '
              || 'il rifiuto si vede solo da un altro ruolo, e il runner e'' l''app', 1)
    ELSE is_empty(
        $$SELECT * FROM pg_temp.fn_pgtap_montate()$$,
        '5. nessuna funzione trigger DEFINER si lascia montare su una tabella di chi non la possiede')
END;

SELECT * FROM finish();
ROLLBACK;
