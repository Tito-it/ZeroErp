-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Una soglia di autorizzazione non la scrive l'interessato:
--   config.parameters.soglia_autorizzazione             (20261224-84)
--   config.trgfn_parameter_overrides_guard_soglia       (20261224-85)
--   script.fn_list_parameters_for_user, colonna in coda (20261224-86)
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.1 (S-2, D-VS-1).
--
-- ⭐ Il caso si COSTRUISCE: un operatore col suo emittente, un super admin,
--   due parametri del test, uno soglia e uno libero. Quali parametri reali siano
--   soglie lo dice il CSV; i soli nominati sono i due del difetto (19).
--
-- Elenco test (plan 21):
--   forma
--    1) la colonna e' NOT NULL
--    2) il guard e' SECURITY INVOKER
--    3) montato BEFORE INSERT OR UPDATE OR DELETE, per riga, senza UPDATE OF
--    4) ordina dopo il perimetro emittente e prima della forma del valore
--   l'operatore, sulla soglia
--    5) ⭐ INSERT del proprio override personale -> E_PERMESSO_NEGATO (il difetto)
--    6) idem con la riga spenta
--    7) INSERT per il proprio emittente -> E_PERMESSO_NEGATO
--    8) UPDATE del valore di un override messo dall'amministratore
--    9) UPDATE del solo `attivo`
--   10) ⭐ DELETE dell'override restrittivo messo dall'amministratore
--   11) UPDATE che sposta un override libero su una soglia
--   12) UPDATE che sposta un override da una soglia a un parametro libero
--   13) il valore dell'amministratore e' ancora quello risolto
--   14) con un valore fuori forma parla il permesso, non la forma
--   l'operatore, sul parametro libero
--   15) INSERT, UPDATE e DELETE del proprio override passano
--   il super admin, sulla soglia
--   16) scrive, modifica e cancella l'override di un altro utente
--   senza utente in sessione
--   17) ⭐ il presupposto: questa sessione non e' il proprietario della tabella
--   18) app senza utente -> E_PERMESSO_NEGATO
--   il catalogo e la lista
--   19) le due soglie di prezzo sono marcate
--   20) la lista espone true sulla soglia
--   21) la lista espone false sul parametro libero
--
-- ⚠️ Runner: APPLICATIVO. scripts/prova_changeset.py gira da owner: li' 17 e
--   18 sono rossi per costruzione (il proprietario senza utente passa), e 19 lo
--   e' finche' il CSV non e' caricato. L'esito vero arriva dopo l'apply.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scatterebbero al COMMIT, che qui non arriva.
SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(21);

-- ============================================================
-- Fixture
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.agisci(p_user integer)
RETURNS void LANGUAGE sql AS $$
    SELECT set_config('app.ruolo_applicativo', 'OPERATORE', false),
           set_config('app.current_user_id', coalesce(p_user::text, ''), false),
           set_config('app.current_emittente_id', '', false);
$$;

CREATE TEMP TABLE t_op AS
SELECT c.emittente_fiscale_id AS ef, c.auth_user_id AS op
  FROM dbops.fn_pgtap_crea_emittente_operatore() c;

CREATE TEMP TABLE t_sa AS
SELECT o.auth_user_id AS sa
  FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP SA soglia', true) o;

INSERT INTO config.parameters
       (id, code, default_value, description, ammette_override, tipo_valore, soglia_autorizzazione)
VALUES (99971, '_TEST_SOGLIA_',        '0', 'pgTAP soglia di autorizzazione', true, 'DECIMALE_NON_NEGATIVO', true),
       (99972, '_TEST_LIBERO_',        '0', 'pgTAP parametro libero',         true, 'DECIMALE_NON_NEGATIVO', false),
       (99973, '_TEST_LIBERO_SPOSTA_', '0', 'pgTAP parametro libero (2)',     true, 'DECIMALE_NON_NEGATIVO', false);

-- L'amministratore da' all'operatore una soglia personale di 5.
SELECT pg_temp.agisci((SELECT sa FROM t_sa));
INSERT INTO config.parameter_overrides (id, parameter_id, overridden_value, django_user_id)
SELECT 99981, 99971, '5', op FROM t_op;
-- Un override dell'operatore su un parametro libero, da spostare.
INSERT INTO config.parameter_overrides (id, parameter_id, overridden_value, function_name)
VALUES (99982, 99973, '100', 'pgtap_soglia_sposta');

-- ============================================================
-- Forma
-- ============================================================
SELECT col_not_null('config', 'parameters', 'soglia_autorizzazione',
    '1. soglia_autorizzazione NOT NULL');

SELECT is(
    (SELECT p.prosecdef FROM pg_proc p
      WHERE p.oid = 'config.trgfn_parameter_overrides_guard_soglia()'::regprocedure),
    false,
    '2. il guard e'' SECURITY INVOKER');

-- tgtype: 1 ROW, 2 BEFORE, 4 INSERT, 8 DELETE, 16 UPDATE. tgattr vuoto: niente OF.
SELECT is(
    (SELECT format('%s|%s', t.tgtype::int & 31, cardinality(t.tgattr::int2[]))
       FROM pg_trigger t
      WHERE t.tgrelid = 'config.parameter_overrides'::regclass
        AND t.tgfoid  = 'config.trgfn_parameter_overrides_guard_soglia'::regproc
        AND NOT t.tgisinternal),
    '31|0',
    '3. montato BEFORE INSERT OR UPDATE OR DELETE, per riga, senza UPDATE OF');

SELECT ok(
    (SELECT e.tgname::text COLLATE "C" < s.tgname::text
        AND s.tgname::text COLLATE "C" < v.tgname::text
       FROM pg_trigger e, pg_trigger s, pg_trigger v
      WHERE e.tgrelid = 'config.parameter_overrides'::regclass
        AND s.tgrelid = e.tgrelid
        AND v.tgrelid = e.tgrelid
        AND e.tgfoid = 'config.trgfn_parameter_overrides_guard_emittente_scope'::regproc
        AND s.tgfoid = 'config.trgfn_parameter_overrides_guard_soglia'::regproc
        AND v.tgfoid = 'config.trgfn_parameter_overrides_guard_tipo_valore'::regproc),
    '4. ordina dopo il perimetro emittente e prima della forma del valore');

-- ============================================================
-- L'operatore, sulla soglia
-- ============================================================
SELECT pg_temp.agisci((SELECT op FROM t_op));

-- L'ambito dell'operatore e' gia' occupato dalla riga 99981: il guard e'
-- BEFORE, quindi parla prima del vincolo di unicita'.
SELECT throws_like(
    format($$INSERT INTO config.parameter_overrides (parameter_id, overridden_value, django_user_id)
             VALUES (99971, '100', %s)$$, (SELECT op FROM t_op)),
    '%Non hai i permessi%',
    '5. operatore: il proprio override su una soglia -> E_PERMESSO_NEGATO');

SELECT throws_like(
    format($$INSERT INTO config.parameter_overrides (parameter_id, overridden_value, django_user_id, attivo)
             VALUES (99971, '100', %s, false)$$, (SELECT op FROM t_op)),
    '%Non hai i permessi%',
    '6. operatore: anche spento -> E_PERMESSO_NEGATO');

SELECT throws_like(
    format($$INSERT INTO config.parameter_overrides (parameter_id, overridden_value, emittente_fiscale_id)
             VALUES (99971, '100', %s)$$, (SELECT ef FROM t_op)),
    '%Non hai i permessi%',
    '7. operatore: la soglia del proprio emittente -> E_PERMESSO_NEGATO');

SELECT throws_like(
    $$UPDATE config.parameter_overrides SET overridden_value = '100' WHERE id = 99981$$,
    '%Non hai i permessi%',
    '8. operatore: UPDATE del valore messo dall''amministratore -> E_PERMESSO_NEGATO');

SELECT throws_like(
    $$UPDATE config.parameter_overrides SET attivo = false WHERE id = 99981$$,
    '%Non hai i permessi%',
    '9. operatore: UPDATE del solo attivo -> E_PERMESSO_NEGATO');

SELECT throws_like(
    $$DELETE FROM config.parameter_overrides WHERE id = 99981$$,
    '%Non hai i permessi%',
    '10. operatore: DELETE dell''override dell''amministratore -> E_PERMESSO_NEGATO');

SELECT throws_like(
    $$UPDATE config.parameter_overrides SET parameter_id = 99971 WHERE id = 99982$$,
    '%Non hai i permessi%',
    '11. operatore: spostare un override libero su una soglia -> E_PERMESSO_NEGATO');

SELECT throws_like(
    $$UPDATE config.parameter_overrides SET parameter_id = 99972 WHERE id = 99981$$,
    '%Non hai i permessi%',
    '12. operatore: spostare via un override da una soglia -> E_PERMESSO_NEGATO');

SELECT is(
    script.fn_get_parameter_full('_TEST_SOGLIA_', p_django_user_id := (SELECT op FROM t_op)),
    '5',
    '13. la soglia risolta per l''operatore resta quella dell''amministratore');

SELECT throws_like(
    format($$INSERT INTO config.parameter_overrides (parameter_id, overridden_value, django_user_id)
             VALUES (99971, 'abc', %s)$$, (SELECT op FROM t_op)),
    '%Non hai i permessi%',
    '14. operatore, valore fuori forma: parla il permesso, non la forma');

-- ============================================================
-- L'operatore, sul parametro libero
-- ============================================================
SELECT lives_ok(
    format($$INSERT INTO config.parameter_overrides (id, parameter_id, overridden_value, django_user_id)
             VALUES (99983, 99972, '10', %s);
             UPDATE config.parameter_overrides SET overridden_value = '20' WHERE id = 99983;
             DELETE FROM config.parameter_overrides WHERE id = 99983$$, (SELECT op FROM t_op)),
    '15. operatore, parametro libero: scrive, modifica e cancella il proprio override');

-- ============================================================
-- Il super admin, sulla soglia
-- ============================================================
SELECT pg_temp.agisci((SELECT sa FROM t_sa));

SELECT lives_ok(
    format($$UPDATE config.parameter_overrides SET overridden_value = '7' WHERE id = 99981;
             DELETE FROM config.parameter_overrides WHERE id = 99981;
             INSERT INTO config.parameter_overrides (id, parameter_id, overridden_value, django_user_id)
             VALUES (99984, 99971, '8', %s)$$, (SELECT op FROM t_op)),
    '16. super admin: modifica, cancella e scrive la soglia di un altro utente');

-- ============================================================
-- Senza utente in sessione
-- ============================================================
SELECT pg_temp.agisci(NULL);

SELECT ok(
    NOT script.fn_is_proprietario_tabella('config.parameter_overrides'::regclass),
    '17. presupposto: questa sessione non e'' il proprietario della tabella (runner applicativo)');

SELECT throws_like(
    $$UPDATE config.parameter_overrides SET overridden_value = '100' WHERE id = 99984$$,
    '%Non hai i permessi%',
    '18. applicazione senza utente -> E_PERMESSO_NEGATO');

-- ============================================================
-- Il catalogo e la lista
-- ============================================================
SELECT is(
    (SELECT count(*)::integer FROM config.parameters p
      WHERE p.code IN ('VENDITE_MAX_SCONTO_PCT', 'VENDITE_MAX_MAGGIORAZIONE_PCT')
        AND p.soglia_autorizzazione),
    2,
    '19. le due soglie di prezzo sono marcate');

SELECT is(
    (SELECT l.soglia_autorizzazione FROM script.fn_list_parameters_for_user(NULL::integer) l
      WHERE l.code = '_TEST_SOGLIA_'),
    true,
    '20. la lista espone soglia_autorizzazione = true sulla soglia');

SELECT is(
    (SELECT l.soglia_autorizzazione FROM script.fn_list_parameters_for_user(NULL::integer) l
      WHERE l.code = '_TEST_LIBERO_'),
    false,
    '21. la lista espone soglia_autorizzazione = false sul parametro libero');

SELECT * FROM finish();
ROLLBACK;
