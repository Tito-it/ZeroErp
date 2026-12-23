-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_scope_ef_via(utente, modo, valore)
--   «L'utente vede l'emittente di questa chiave?»: la domanda su UNA chiave,
--   per chi non sta in una policy (verbi, guard, letture DEFINER, backend).
--   Compone la canonica script.fn_check_user_emittente_scope col risolutore
--   script.fn_resolve_emittente_fiscale_id, ed e' l'unico posto in cui la
--   composizione e' scritta.
--
-- Elenco test (plan 16):
--    1) la funzione esiste con la firma (integer, text, bigint) -> boolean
--    2) STABLE, COST 5000, SECURITY INVOKER, LANGUAGE sql
--    3) zeroerp_app la puo' eseguire
--    4) operatore senza perimetro: false (fail-closed)
--    5) operatore con l'azienda A: chiave dell'azienda A -> true
--    6) operatore con l'azienda A: chiave dell'azienda B -> false
--    7) utente NULL -> false, non NULL
--    8) valore NULL -> false, non NULL
--    9) chiave che non si risolve, operatore con perimetro -> false
--   10) super admin, nessuna azienda attiva: chiave dell'azienda B -> true
--   11) super admin, nessuna azienda attiva: chiave che non si risolve -> true
--   12) super admin CON azienda attiva: chiave che non si risolve -> false
--   13) ogni modo del registro risponde, e mai NULL (conta i modi cattivi)
--   14) un modo fuori registro solleva E_PARAMETRO_INVALIDO
--   15) degli adattatori via_* restano solo via_efba e via_sr
--   16) la composizione canonica + risolutore sta scritta solo nel BB e in via_sr
--
-- Scopo:
--  - il BB non risponde MAI NULL: chi lo chiama non lo avvolge in COALESCE
--    (i verbi e i guard hanno tolto l'involucro contando su questo);
--  - le risposte sono quelle della canonica sull'emittente della chiave;
--  - la composizione non torna a essere scritta sul posto.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo si costruisce PRIMA del contesto: due aziende, ognuna col suo
--   operatore. Il contesto applicativo e' l'operatore della prima.
CREATE TEMP TABLE _t_a AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT auth_user_id FROM _t_a));
END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _t_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Due persone dalla madre: un operatore, che nasce senza aziende, e un super
--   admin senza azienda.
CREATE TEMP TABLE _t_op AS
SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('scope ef via operatore');

CREATE TEMP TABLE _t_sa AS
SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('scope ef via super admin', true);

-- ⚠️ L'azienda attiva di sessione restringe CHIUNQUE, qualunque utente si passi
--   alla funzione: con lei accesa «fuori perimetro» e «azienda diversa
--   dall'attiva» darebbero lo stesso false, e il test non saprebbe quale delle
--   due regole ha risposto. Qui si spegne; il caso 12 la riaccende apposta.
SELECT set_config('app.current_emittente_id', '', true);

-- Le chiavi: il soggetto_ruolo delle due aziende (modo 'soggetto_ruolo') e
--   quello della risorsa umana dell'operatore, che non e' un emittente.
CREATE TEMP TABLE _t_k AS
SELECT (SELECT soggetto_ruolo_id FROM _t_a)  AS sr_a,
       (SELECT soggetto_ruolo_id FROM _t_b)  AS sr_b,
       (SELECT soggetto_ruolo_id FROM _t_op) AS sr_non_emittente,
       (SELECT auth_user_id FROM _t_op)      AS op,
       (SELECT auth_user_id FROM _t_sa)      AS sa;

-- ============================================================
-- Asserzioni
-- ============================================================

-- 1-3) La forma
SELECT is(
    (SELECT pg_get_function_result(to_regprocedure('script.fn_scope_ef_via(integer, text, bigint)'))),
    'boolean',
    '1. script.fn_scope_ef_via(integer, text, bigint) esiste e risponde boolean');

SELECT is(
    (SELECT format('%s|%s|%s|%s', p.provolatile, p.procost, p.prosecdef::text, l.lanname)
       FROM pg_proc p
       JOIN pg_language l ON l.oid = p.prolang
      WHERE p.oid = to_regprocedure('script.fn_scope_ef_via(integer, text, bigint)')),
    's|5000|false|sql',
    '2. STABLE, COST 5000, SECURITY INVOKER, LANGUAGE sql');

SELECT ok(
    has_function_privilege('zeroerp_app',
                           to_regprocedure('script.fn_scope_ef_via(integer, text, bigint)'),
                           'EXECUTE'),
    '3. zeroerp_app la puo'' eseguire');

-- 4) Prima di dargli un'azienda: l'operatore non vede niente
SELECT is(
    (SELECT script.fn_scope_ef_via(k.op, 'soggetto_ruolo', k.sr_a) FROM _t_k k),
    false,
    '4. operatore senza perimetro: false (fail-closed)');

-- L'azienda A entra nel perimetro dell'operatore, dal verbo.
SELECT dbops.fn_pgtap_sposta_scope_operatore(
    (SELECT op FROM _t_k), (SELECT emittente_fiscale_id FROM _t_a));

-- 5-6) Dentro e fuori
SELECT is(
    (SELECT script.fn_scope_ef_via(k.op, 'soggetto_ruolo', k.sr_a) FROM _t_k k),
    true,
    '5. operatore con l''azienda A: chiave dell''azienda A -> true');

SELECT is(
    (SELECT script.fn_scope_ef_via(k.op, 'soggetto_ruolo', k.sr_b) FROM _t_k k),
    false,
    '6. operatore con l''azienda A: chiave dell''azienda B -> false');

-- 7-9) Mai NULL
SELECT is(
    (SELECT script.fn_scope_ef_via(NULL, 'soggetto_ruolo', k.sr_a) FROM _t_k k),
    false,
    '7. utente NULL -> false, non NULL');

SELECT is(
    (SELECT script.fn_scope_ef_via(k.op, 'soggetto_ruolo', NULL) FROM _t_k k),
    false,
    '8. valore NULL -> false, non NULL');

SELECT is(
    (SELECT script.fn_scope_ef_via(k.op, 'soggetto_ruolo', k.sr_non_emittente) FROM _t_k k),
    false,
    '9. chiave che non si risolve, operatore con perimetro -> false');

-- 10-12) Chi vede tutte le aziende
SELECT is(
    (SELECT script.fn_scope_ef_via(k.sa, 'soggetto_ruolo', k.sr_b) FROM _t_k k),
    true,
    '10. super admin, nessuna azienda attiva: chiave dell''azienda B -> true');

-- ⚠️ Fatto di modello, fissato qui perche' chi chiama ci conta: a chi vede
--   tutte le aziende una chiave che non si risolve da' true. Che la riga non
--   esista lo dice chi chiama, leggendola.
SELECT is(
    (SELECT script.fn_scope_ef_via(k.sa, 'soggetto_ruolo', k.sr_non_emittente) FROM _t_k k),
    true,
    '11. super admin, nessuna azienda attiva: chiave che non si risolve -> true');

SELECT set_config('app.current_emittente_id',
                  (SELECT emittente_fiscale_id::text FROM _t_a), true);

SELECT is(
    (SELECT script.fn_scope_ef_via(k.sa, 'soggetto_ruolo', k.sr_non_emittente) FROM _t_k k),
    false,
    '12. super admin CON azienda attiva: chiave che non si risolve -> false');

SELECT set_config('app.current_emittente_id', '', true);

-- 13) Ogni modo del registro: l'operatore con perimetro, su una chiave che non
--   esiste (id positivo fuori scala), riceve false. Si contano i modi che
--   rispondono altro, NULL compreso; il conteggio dei modi provati fa da
--   gemello, perche' zero cattivi su zero modi sarebbe verde a vuoto.
SELECT is(
    (SELECT format('%s cattivi su %s',
                   count(*) FILTER (WHERE script.fn_scope_ef_via(k.op, m.modo, 2147483647)
                                          IS DISTINCT FROM false),
                   CASE WHEN count(*) >= 36 THEN 'tutti' ELSE count(*)::text END)
       FROM dbops.emittente_modi m
      CROSS JOIN _t_k k),
    '0 cattivi su tutti',
    '13. ogni modo del registro risponde false su una chiave che non esiste, mai NULL');

-- 14) Fuori registro
SELECT is(
    dbops.fn_pgtap_codice_errore(
        format($$SELECT script.fn_scope_ef_via(%s, 'modo_che_non_esiste', 1)$$,
               (SELECT op FROM _t_k))),
    'E_PARAMETRO_INVALIDO',
    '14. un modo fuori registro solleva E_PARAMETRO_INVALIDO');

-- 15) Gli adattatori per chiave che il BB ha sostituito non ci sono piu'
SELECT is(
    (SELECT array_agg(p.proname::text ORDER BY p.proname::text)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname ~ '^fn_scope_ef_whitelist_via_'),
    ARRAY['fn_scope_ef_whitelist_via_efba', 'fn_scope_ef_whitelist_via_sr'],
    '15. degli adattatori via_* restano solo via_efba e via_sr');

-- 16) La composizione non si riscrive sul posto.
--   Il corpo di una plpgsql, o di una sql fra apici, resta com'e' stato
--   scritto: lo schema nella regex e' facoltativo. Una BEGIN ATOMIC non ha
--   prosrc: il suo corpo lo da' pg_get_function_sqlbody, coi nomi qualificati.
SELECT is(
    (SELECT array_agg(format('%I.%I', n.nspname, p.proname) ORDER BY 1)
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE coalesce(pg_catalog.pg_get_function_sqlbody(p.oid), p.prosrc)
            ~ 'fn_check_user_emittente_scope\s*\([^;]*?fn_resolve_emittente_fiscale_id\s*\('),
    ARRAY['script.fn_scope_ef_via', 'script.fn_scope_ef_whitelist_via_sr'],
    '16. la composizione canonica + risolutore sta scritta solo nel BB e in via_sr');

SELECT * FROM finish();
ROLLBACK;
