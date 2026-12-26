-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova due operatori: il contesto lo imposta
--   a mano, un operatore alla volta.
-- pgTAP test FUNZIONALE RLS — il legame della veste segue la veste
--   ChangeSet 20261204-04; 80_data/changelog/20261224-20 (il registro delle
--   regole di scope, ritirato, aveva la stessa policy).
--
-- ⭐ IL PUNTO DI QUESTO FILE. config.profili_accesso_bindings ha una policy
--   «via veste»: un legame si vede se e' per ruolo applicativo (senza veste)
--   o se la sessione vede la veste, e l'EXISTS sulla veste passa dalla RLS di
--   anagrafiche.identita_digitali.
-- ⚠️ In questa tabella una veste CLIENTE non compare: dal 20261127-49 un
--   profilo personale si lega solo a una veste OPERATORE, e il profilo del
--   cliente sta sul ruolo applicativo. Le vesti non CLIENTE le vede ogni
--   sessione, quindi qui la policy e' una rete: il file prova che non toglie
--   niente a nessuno. Il NO non si costruisce, perche' il modello non ammette
--   la riga che lo darebbe.
--
-- ⛔ GIRA COME APPLICAZIONE, e senza FORCE. Da proprietario col FORCE locale
--   la policy del legame chiede la veste, la RLS della veste chiede
--   script.fn_get_emittenti_scope_pk_ids, che e' SECURITY DEFINER e chiede il
--   SUPER_ADMIN leggendo vesti e legami: ricorsione infinita. Stessa trappola
--   di rls/test-rls-pagamenti-perimetro.
--   Le fixture passano dai builder dbops.fn_pgtap_*, che l'applicazione chiama.
--
-- Elenco test (plan 3):
--  1) struttura: la tabella ha la RLS accesa e la policy via veste
--  2) il legame per ruolo applicativo (CLIENTE_STANDARD, seed) resta per tutti
--  3) il legame AD_HOC della veste OPERATORE di A lo vede anche l'operatore di B
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(3);

-- ============================================================
-- Due aziende, ognuna col suo operatore
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;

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
    (SELECT array_agg(p.polname::text ORDER BY p.polname::text)
       FROM pg_class c
       JOIN pg_policy p ON p.polrelid = c.oid
      WHERE c.oid = 'config.profili_accesso_bindings'::regclass
        AND c.relrowsecurity),
    ARRAY['rls_profili_accesso_bindings_via_veste'],
    '1. il legame dei profili ha la RLS accesa e la policy via veste'
);

-- ============================================================
-- 2, 3. La rete non toglie niente: visti dall'operatore di B
-- ============================================================
DO $perimetro$
DECLARE
    v_pab  bigint := (SELECT id FROM _pab);
    v_n    integer;
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));

    SELECT count(*) INTO v_n
      FROM config.profili_accesso_bindings b
      JOIN config.profili_accesso p ON p.id = b.profilo_accesso_id
     WHERE p.codice = 'CLIENTE_STANDARD'
       AND b.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo;
    PERFORM set_config('pgtap.per_ruolo', v_n::text, true);
    SELECT count(*) INTO v_n FROM config.profili_accesso_bindings b WHERE b.id = v_pab;
    PERFORM set_config('pgtap.ad_hoc', v_n::text, true);
END
$perimetro$;

SELECT is(current_setting('pgtap.per_ruolo', true), '1',
          '2. il legame per ruolo applicativo (CLIENTE_STANDARD) resta per tutti');

SELECT is(current_setting('pgtap.ad_hoc', true), '1',
          '3. il legame AD_HOC della veste OPERATORE di A lo vede anche l''operatore di B');

SELECT * FROM finish();
ROLLBACK;
