-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test monta il trigger dello storico
--   (script.trgfn_storico_generic) su una madre costruita. Dal 2026-11-29 la
--   funzione e' riservata al proprietario (REVOKE EXECUTE da PUBLIC e
--   zeroerp_app): l'applicazione non monta trigger, e senza EXECUTE il
--   CREATE TRIGGER e' rifiutato. E' il percorso delle migrazioni, non dell'app.
--
-- Test: la vista di presidio dello scope di storico vede una madre costruita
--   dbops.vw_storico_scope_da_dichiarare · dbops.storico_scope_policy
--   I casi 30 e 31 di test-storico-scope-policy-v1, spostati qui il 2026-11-30
--   (brief-db-storico-scrivibile-dall-app, giro 1: il lettore mancato).
--
-- Elenco test (plan 2):
--    1  : una madre col trigger e senza riga di mappa → SENZA_RIGA
--    2  : la stessa, con RLS accesa e riga NESSUNO → PROTETTA_NESSUNO (e non più SENZA_RIGA)
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(2);

-- Una madre COSTRUITA col trigger di storico e nessuna riga di mappa. Il
-- trigger non scatta mai (nessuna scrittura): basta che sia montato.
CREATE TEMP TABLE zz_madre_prova (id bigint PRIMARY KEY, storicizza boolean NOT NULL DEFAULT true) ON COMMIT DROP;
CREATE TRIGGER trg_zz_madre_prova_z90_storico_upd_dlt BEFORE UPDATE OR DELETE ON zz_madre_prova
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_madre_prova_id');

SELECT is((SELECT string_agg(v.motivo, ',') FROM dbops.vw_storico_scope_da_dichiarare v
            WHERE v.madre LIKE '%.zz_madre_prova'),
          'SENZA_RIGA',
          '1. una madre col trigger e senza riga di mappa: la vista la elenca come SENZA_RIGA');

-- La stessa madre, protetta e dichiarata NESSUNO: la sua storia è aperta.
ALTER TABLE zz_madre_prova ENABLE ROW LEVEL SECURITY;
INSERT INTO dbops.storico_scope_policy (id, schema_tabella, nome_tabella, modo, ragione) VALUES
    (900201, 'pg_temp', 'zz_madre_prova', 'NESSUNO',
     'Madre di prova del pgTAP dichiarata NESSUNO con la RLS accesa: serve a provare che la vista veda il debito.');

SELECT is((SELECT string_agg(v.motivo, ',') FROM dbops.vw_storico_scope_da_dichiarare v
            WHERE v.madre LIKE '%.zz_madre_prova'),
          'PROTETTA_NESSUNO',
          '2. la stessa madre in RLS con riga NESSUNO: PROTETTA_NESSUNO, e non più SENZA_RIGA');

SELECT * FROM finish();
ROLLBACK;
