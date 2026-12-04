-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova due operatori e una veste CLIENTE: il
--   contesto lo imposta a mano, una veste alla volta.
-- pgTAP test FUNZIONALE RLS — i legami della veste seguono la veste
--   ChangeSet 20261204-04, brief brief-db-accessi-area-clienti §5.13 (lotto G),
--   D-VC-10 (a).
--
-- ⭐ IL PUNTO DI QUESTO FILE. Da 20261203-55 la veste CLIENTE la vede
--   l'operatore della sua azienda e la sua credenziale. I suoi legami
--   (config.identita_scope_bindings, config.profili_accesso_bindings) hanno
--   una policy «via veste»: l'EXISTS sulla veste passa dalla RLS di
--   anagrafiche.identita_digitali. Qui il SI' e il NO si costruiscono: due
--   aziende, un cliente di A con la sua veste, un legame a una regola di scope.
-- ⚠️ In config.profili_accesso_bindings una veste CLIENTE non compare: dal
--   20261127-49 un profilo personale si lega solo a una veste OPERATORE, e
--   il profilo del cliente sta sul ruolo applicativo. Lì la policy e' una
--   rete, e il file prova che non toglie niente a nessuno (test 7, 8).
--
-- ⛔ GIRA COME APPLICAZIONE, e senza FORCE (rev 2026-12-04). La prima stesura
--   girava da proprietario con il FORCE locale sulle tre tabelle, ed e' andata
--   in ricorsione infinita sullo scratch («superato il limite di profondita'
--   dello stack»): la policy del legame chiede la veste, la RLS della veste
--   chiede script.fn_get_emittenti_scope_pk_ids, che e' SECURITY DEFINER e
--   chiede il SUPER_ADMIN leggendo vesti e legami. Senza FORCE il proprietario
--   salta la RLS e la catena si ferma li'; con il FORCE ci rientra, e ricomincia.
--   Su dbdev era verde per il piano: con l'indice su auth_user_id il ramo
--   «non CLIENTE» della policy della veste chiudeva l'OR prima di valutare il
--   ramo che ricorre. Stessa trappola di rls/test-rls-pagamenti-perimetro.
--   Le fixture passano dai builder dbops.fn_pgtap_*, che l'applicazione chiama.
--
-- Elenco test (plan 8):
--  1) struttura: le due tabelle hanno la RLS accesa e la loro policy
--  2) ⭐ l'operatore di A vede il legame della veste del suo cliente, quello di B no
--  3) ⭐ la veste CLIENTE vede il proprio legame (self_ownership della veste)
--  4) ⛔ senza veste, il legame della veste CLIENTE non si vede: fail-closed
--  5) ⛔ WITH CHECK: l'operatore di B non lega la veste del cliente di A
--  6) ⭐ e l'operatore di A si' (la policy non chiude la porta giusta)
--  7) il legame per ruolo applicativo (CLIENTE_STANDARD, seed) resta per tutti
--  8) il legame AD_HOC della veste OPERATORE di A lo vede anche l'operatore di B
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- Due aziende, il cliente di A con la sua veste CLIENTE
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Da qui si agisce come l'operatore di A: il cliente nasce suo (il legame
--   BA -> emittente lo scrive il trigger z90 verso l'emittente di chi agisce,
--   come in rls/test-rls-pagamenti-perimetro), e suo e' il legame della veste.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _cliente AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('RLS legami veste A') c;

CREATE TEMP TABLE _veste (auth_user_id int, identita_id bigint);
DO $veste$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined)
    VALUES ('_pgtap_legami_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    INSERT INTO _veste
    SELECT v_au, dbops.fn_pgtap_crea_veste(
               v_au, (SELECT soggetto_ruolo_id FROM _cliente), 'CLIENTE', NULL, true);
END
$veste$;

-- Il legame della veste CLIENTE a una regola di scope, scritto dall'operatore
--   di A: la policy vuole che chi scrive veda la veste.
CREATE TEMP TABLE _isb AS
WITH i AS (
    INSERT INTO config.identita_scope_bindings (identita_digitale_id, scope_policy_id, parametri)
    VALUES ((SELECT identita_id FROM _veste),
            (SELECT sp.id FROM config.scope_policy sp WHERE sp.codice = 'BA_OWNERSHIP'),
            '{}'::jsonb)
    RETURNING id
)
SELECT id FROM i;

-- Il profilo AD_HOC legato alla veste OPERATORE di A, dai verbi del SUPER_ADMIN.
CREATE TEMP TABLE _ah AS
SELECT dbops.fn_pgtap_scrivi_profilo_accesso(
           'AD_HOC',
           '_PGTAP_LV_' || upper(substring(md5(clock_timestamp()::text) from 1 for 8)),
           'Profilo AD_HOC di test pgTAP dei legami della veste') AS profilo_id;
CREATE TEMP TABLE _pab AS
SELECT dbops.fn_pgtap_lega_profilo_identita(
           (SELECT profilo_id FROM _ah),
           (SELECT identita_id FROM _mondi WHERE lato = 'A')) AS id;

-- ============================================================
-- 1. La struttura
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM pg_class c
      WHERE c.oid IN ('config.identita_scope_bindings'::regclass,
                      'config.profili_accesso_bindings'::regclass)
        AND c.relrowsecurity
        AND EXISTS (SELECT 1 FROM pg_policy p WHERE p.polrelid = c.oid)),
    2,
    '1. i due legami della veste hanno la RLS accesa e la loro policy'
);

-- ============================================================
-- 2..8. Il perimetro, esercitato
-- ============================================================
DO $perimetro$
DECLARE
    v_isb  bigint := (SELECT id FROM _isb);
    v_pab  bigint := (SELECT id FROM _pab);
    v_ef   bigint := (SELECT sp.id FROM config.scope_policy sp WHERE sp.codice = 'EF_WHITELIST');
    v_a    text;
    v_b    text;
    v_n    integer;
BEGIN
    -- L'operatore di A, poi quello di B.
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
    SELECT count(*)::text INTO v_a FROM config.identita_scope_bindings b WHERE b.id = v_isb;
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
    SELECT count(*)::text INTO v_b FROM config.identita_scope_bindings b WHERE b.id = v_isb;
    PERFORM set_config('pgtap.operatori', v_a || '/' || v_b, true);

    -- ⛔ L'operatore di B prova a legare la veste del cliente di A.
    BEGIN
        INSERT INTO config.identita_scope_bindings (identita_digitale_id, scope_policy_id, parametri)
        VALUES ((SELECT identita_id FROM _veste), v_ef, '{}'::jsonb);
        PERFORM set_config('pgtap.scrittura_b', 'PASSATA', true);
    EXCEPTION WHEN insufficient_privilege THEN
        PERFORM set_config('pgtap.scrittura_b', 'RIFIUTATA', true);
    WHEN OTHERS THEN
        PERFORM set_config('pgtap.scrittura_b', 'ALTRO ' || SQLSTATE || ' ' || SQLERRM, true);
    END;

    -- Il legame per ruolo applicativo e quello della veste OPERATORE di A,
    -- visti dall'operatore di B.
    SELECT count(*) INTO v_n
      FROM config.profili_accesso_bindings b
      JOIN config.profili_accesso p ON p.id = b.profilo_accesso_id
     WHERE p.codice = 'CLIENTE_STANDARD'
       AND b.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo;
    PERFORM set_config('pgtap.per_ruolo', v_n::text, true);
    SELECT count(*) INTO v_n FROM config.profili_accesso_bindings b WHERE b.id = v_pab;
    PERFORM set_config('pgtap.ad_hoc', v_n::text, true);

    -- ⭐ L'operatore di A lega la veste del suo cliente. La sottotransazione
    --   si annulla da se' (P0099): il soggetto del caso e' la policy.
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
    BEGIN
        INSERT INTO config.identita_scope_bindings (identita_digitale_id, scope_policy_id, parametri)
        VALUES ((SELECT identita_id FROM _veste), v_ef, '{}'::jsonb);
        RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'passata: si annulla';
    EXCEPTION WHEN SQLSTATE 'P0099' THEN
        PERFORM set_config('pgtap.scrittura_a', 'PASSATA', true);
    WHEN OTHERS THEN
        PERFORM set_config('pgtap.scrittura_a', 'RIFIUTATA ' || SQLSTATE || ' ' || SQLERRM, true);
    END;

    -- La veste CLIENTE, come la darebbe il middleware.
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_identita_id', (SELECT identita_id FROM _veste)::text, true);
    PERFORM set_config('app.current_user_id', (SELECT auth_user_id FROM _veste)::text, true);
    SELECT count(*) INTO v_n FROM config.identita_scope_bindings b WHERE b.id = v_isb;
    PERFORM set_config('pgtap.veste', v_n::text, true);

    -- ⛔ Nessuna veste e nessun utente: fail-closed.
    PERFORM set_config('app.ruolo_applicativo', '', true);
    PERFORM set_config('app.current_identita_id', '', true);
    PERFORM set_config('app.current_user_id', '', true);
    SELECT count(*) INTO v_n FROM config.identita_scope_bindings b WHERE b.id = v_isb;
    PERFORM set_config('pgtap.senza_veste', v_n::text, true);
END
$perimetro$;

SELECT is(current_setting('pgtap.operatori', true), '1/0',
          '2. l''operatore di A vede il legame della veste del suo cliente, quello di B no');

SELECT is(current_setting('pgtap.veste', true), '1',
          '3. la veste CLIENTE vede il proprio legame');

SELECT is(current_setting('pgtap.senza_veste', true), '0',
          '4. senza veste il legame della veste CLIENTE non si vede: fail-closed');

SELECT is(current_setting('pgtap.scrittura_b', true), 'RIFIUTATA',
          '5. l''operatore di B non lega la veste del cliente di A (WITH CHECK)');

SELECT is(current_setting('pgtap.scrittura_a', true), 'PASSATA',
          '6. l''operatore di A la lega');

SELECT is(current_setting('pgtap.per_ruolo', true), '1',
          '7. il legame per ruolo applicativo (CLIENTE_STANDARD) resta per tutti');

SELECT is(current_setting('pgtap.ad_hoc', true), '1',
          '8. il legame AD_HOC della veste OPERATORE di A lo vede anche l''operatore di B');

SELECT * FROM finish();
ROLLBACK;
