-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La lista delle impostazioni dice quanti hanno un valore loro:
--   script.fn_list_parameters_for_user, utenti_personalizzati e
--   categorie_personalizzate (20261226-51); ui.lista_colonna 1314 e 1315.
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.14 (riga 4e).
--
-- ⭐ Il caso si COSTRUISCE: un super admin, due operatori, una categoria, due
--   parametri del test. _TEST_NUM_A_ ha tre override per utente (uno spento) e
--   uno per categoria; _TEST_NUM_B_ solo uno per funzione.
--
-- Elenco test (plan 9):
--   il super admin
--    1) conta gli override accesi: due utenti, una categoria
--    2) ⭐ il conteggio non dipende dall'utente passato
--    3) zero e' NULL, e un override di un altro ambito non conta
--    4) una riga per parametro
--   gli altri
--    5) ⭐ l'operatore legge NULL, anche passando l'id del super admin
--    6) l'operatore legge lo stesso il proprio valore
--    7) senza utente in sessione: NULL
--    8) il super admin in una sessione di un'altra veste: NULL
--   il catalogo
--    9) ogni campo sorgente acceso della lista 108 e' una colonna della funzione,
--       e le due colonne nuove ci sono
--
-- ⚠️ Prima dell'apply il 9 e' rosso finche' il CSV non e' caricato:
--   scripts/prova_changeset.py non esegue i loadUpdateData.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scatterebbero al COMMIT, che qui non arriva.
SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(9);

-- ============================================================
-- Fixture
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.agisci(p_user integer, p_veste text DEFAULT 'OPERATORE')
RETURNS void LANGUAGE sql AS $$
    SELECT set_config('app.ruolo_applicativo', p_veste, false),
           set_config('app.current_user_id', coalesce(p_user::text, ''), false),
           set_config('app.current_emittente_id', '', false);
$$;

-- Le due colonne della riga di un parametro, come testo: «utenti|categorie».
CREATE OR REPLACE FUNCTION pg_temp.conteggi(p_code text, p_user integer)
RETURNS text LANGUAGE sql AS $$
    SELECT format('%s|%s', coalesce(l.utenti_personalizzati::text, 'NULL'),
                           coalesce(l.categorie_personalizzate::text, 'NULL'))
      FROM script.fn_list_parameters_for_user(p_user) l
     WHERE l.code = p_code;
$$;

CREATE TEMP TABLE t_chi AS
SELECT (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP num SA', true) o) AS sa,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP num uno')      o) AS op1,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP num due')      o) AS op2;

SELECT pg_temp.agisci((SELECT sa FROM t_chi));

INSERT INTO anagrafiche.categorie_clienti (id, codice, codice_interno, descrizione)
VALUES (9998, '_TEST_CAT_NUM_', '_TEST_CAT_NUM_', 'pgTAP conteggio personalizzazioni');

INSERT INTO config.parameters
       (id, code, default_value, description, ammette_override, tipo_valore, soglia_autorizzazione)
VALUES (99961, '_TEST_NUM_A_', 'DEF', 'pgTAP conteggi A', true, 'TESTO', false),
       (99962, '_TEST_NUM_B_', 'DEF', 'pgTAP conteggi B', true, 'TESTO', false);

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, django_user_id, attivo)
SELECT 99961, v.valore, v.chi, v.acceso
  FROM t_chi t
 CROSS JOIN LATERAL (VALUES ('UNO', t.op1, true), ('DUE', t.op2, true), ('SA', t.sa, false)) v(valore, chi, acceso);

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, categoria_cliente_id)
VALUES (99961, 'CAT', 9998);

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, function_name)
VALUES (99962, 'FUN', 'pgtap_conteggi');

-- ============================================================
-- Il super admin
-- ============================================================
SELECT is(pg_temp.conteggi('_TEST_NUM_A_', (SELECT sa FROM t_chi)), '2|1',
    '1. super admin: due utenti accesi (lo spento non conta) e una categoria');

SELECT is(pg_temp.conteggi('_TEST_NUM_A_', (SELECT op1 FROM t_chi)), '2|1',
    '2. il conteggio non dipende dall''utente passato');

SELECT is(pg_temp.conteggi('_TEST_NUM_B_', (SELECT sa FROM t_chi)), 'NULL|NULL',
    '3. zero e'' NULL, e un override per funzione non conta');

SELECT is(
    (SELECT count(*)::integer
       FROM script.fn_list_parameters_for_user((SELECT op1 FROM t_chi)) l
      WHERE l.code = '_TEST_NUM_A_'),
    1,
    '4. una riga per parametro, con piu'' override');

-- ============================================================
-- Gli altri
-- ============================================================
SELECT pg_temp.agisci((SELECT op1 FROM t_chi));

SELECT is(pg_temp.conteggi('_TEST_NUM_A_', (SELECT sa FROM t_chi)), 'NULL|NULL',
    '5. operatore: NULL, anche passando l''id del super admin');

SELECT is(
    (SELECT l.user_value
       FROM script.fn_list_parameters_for_user((SELECT op1 FROM t_chi)) l
      WHERE l.code = '_TEST_NUM_A_'),
    'UNO',
    '6. operatore: il proprio valore lo legge come prima');

SELECT pg_temp.agisci(NULL);

SELECT is(pg_temp.conteggi('_TEST_NUM_A_', (SELECT sa FROM t_chi)), 'NULL|NULL',
    '7. senza utente in sessione: NULL');

SELECT pg_temp.agisci((SELECT sa FROM t_chi), 'CLIENTE');

SELECT is(pg_temp.conteggi('_TEST_NUM_A_', (SELECT sa FROM t_chi)), 'NULL|NULL',
    '8. super admin in una sessione di un''altra veste: NULL');

-- ============================================================
-- Il catalogo
-- ============================================================
SELECT pg_temp.agisci((SELECT sa FROM t_chi));

SELECT is(
    (SELECT format('mancano: %s; nuove: %s',
                   coalesce(string_agg(c.campo_sorgente, ',' ORDER BY c.campo_sorgente)
                            FILTER (WHERE c.campo_sorgente <> ALL (f.colonne)), 'nessuno'),
                   count(*) FILTER (WHERE c.campo_sorgente IN ('utenti_personalizzati',
                                                               'categorie_personalizzate')))
       FROM ui.lista_colonna c
       JOIN ui.lista_definizione d ON d.id = c.lista_id
      CROSS JOIN (SELECT p.proargnames AS colonne
                    FROM pg_proc p
                   WHERE p.oid = 'script.fn_list_parameters_for_user'::regproc) f
      WHERE d.codice = 'config.parametri_impostazioni'
        AND c.attivo
        AND c.campo_sorgente IS NOT NULL),
    'mancano: nessuno; nuove: 2',
    '9. la lista 108 legge solo colonne della funzione, le due nuove comprese');

SELECT * FROM finish();
ROLLBACK;
