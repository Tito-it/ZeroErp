-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_get_setup_status e dbops.vw_operatori_senza_emittente
--       Il banner di setup e il presidio danno la stessa risposta.
--       Brief: brief-db-revisione-script §4.2 (A2-1, Q-S-3).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - «da assegnare» e' una persona che entra nell'applicazione e non vede
--     niente: veste OPERATORE utilizzabile oggi, account acceso, non super
--     admin, senza azienda;
--   - un super admin globale non e' da assegnare: il banner lo conta altrove;
--   - la veste scaduta e l'account spento escono: nessuno entra.
--
-- Elenco test (plan 9):
--  1) Output ha tutte e 5 le chiavi attese
--  2) emittenti_attivi e' un numero >= 0
--  3) un operatore senza azienda: +1 fra i da assegnare, e la vista lo mostra
--  4) un super admin senza azienda: +1 fra gli admin globali, 0 fra i da assegnare
--  5) la vista non lo mostra
--  6) assegnata l'azienda, l'operatore esce dal conto e dalla vista
--  7) la veste scaduta ieri non e' da assegnare
--  8) l'account spento non e' da assegnare
--
-- Fixture: operatori umani costruiti, che nascono senza azienda. I numeri si
--   confrontano con quelli di prima: chi c'e' gia' nel database non conta.
-- ------------------------------------------------------------

BEGIN;

-- L'azienda da assegnare al 6, prima del contesto (il builder crea la sua).
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

CREATE TEMP TABLE _prima AS SELECT script.fn_get_setup_status() AS s;

-- La differenza di un contatore rispetto a prima.
CREATE FUNCTION pg_temp.piu(p_chiave text) RETURNS integer LANGUAGE sql STABLE
AS $$ SELECT (script.fn_get_setup_status() ->> p_chiave)::integer - (SELECT (s ->> p_chiave)::integer FROM _prima) $$;
CREATE FUNCTION pg_temp.in_vista(p_user integer) RETURNS boolean LANGUAGE sql STABLE
AS $$ SELECT EXISTS (SELECT 1 FROM dbops.vw_operatori_senza_emittente v WHERE v.auth_user_id = p_user) $$;

SELECT is(
    (SELECT (s ? 'emittenti_attivi')
        AND (s ? 'operatori_totali')
        AND (s ? 'operatori_assegnati')
        AND (s ? 'operatori_admin_globali')
        AND (s ? 'operatori_non_assegnati')
       FROM _prima),
    true,
    '1) output jsonb con le 5 chiavi attese'
);

SELECT cmp_ok(
    (SELECT (s->>'emittenti_attivi')::int FROM _prima),
    '>=',
    0,
    '2) emittenti_attivi >= 0'
);

CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('setup da assegnare');
SELECT is(
    pg_temp.piu('operatori_non_assegnati') || '|' || pg_temp.in_vista((SELECT auth_user_id FROM _op)),
    '1|true',
    '3) un operatore senza azienda e'' da assegnare, nel banner e nella vista');

CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('setup super admin', true);
SELECT is(
    pg_temp.piu('operatori_admin_globali') || '|' || pg_temp.piu('operatori_non_assegnati')
    || '|' || pg_temp.piu('operatori_totali'),
    '1|1|2',
    '4) un super admin senza azienda conta fra gli admin globali, non fra i da assegnare');
SELECT is(pg_temp.in_vista((SELECT auth_user_id FROM _sa)), false,
    '5) la vista non mostra il super admin');

SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _sa));
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT auth_user_id FROM _op), (SELECT emittente_fiscale_id FROM _az));
SELECT is(
    pg_temp.piu('operatori_non_assegnati') || '|' || pg_temp.in_vista((SELECT auth_user_id FROM _op))
    || '|' || pg_temp.piu('operatori_assegnati'),
    '0|false|1',
    '6) assegnata l''azienda, esce dal conto e dalla vista');

CREATE TEMP TABLE _sc AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('setup scaduto');
SELECT dbops.fn_pgtap_imposta_veste((SELECT identita_id FROM _sc),
    jsonb_build_object('valido_dal', script.fn_data_operativa() - 10, 'valido_al', script.fn_data_operativa() - 1));
SELECT is(
    pg_temp.piu('operatori_non_assegnati') || '|' || pg_temp.in_vista((SELECT auth_user_id FROM _sc)),
    '0|false',
    '7) la veste scaduta ieri non e'' da assegnare');

CREATE TEMP TABLE _sp AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('setup spento');
SELECT is(pg_temp.in_vista((SELECT auth_user_id FROM _sp)), true, '8-pre) (fixture) acceso, sarebbe da assegnare');
UPDATE django.auth_user SET is_active = false WHERE id = (SELECT auth_user_id FROM _sp);
SELECT is(
    pg_temp.piu('operatori_non_assegnati') || '|' || pg_temp.in_vista((SELECT auth_user_id FROM _sp)),
    '0|false',
    '8) l''account spento non e'' da assegnare: non entra nell''applicazione');

SELECT * FROM finish();
ROLLBACK;
