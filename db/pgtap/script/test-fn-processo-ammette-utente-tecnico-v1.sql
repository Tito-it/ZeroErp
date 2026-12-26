-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: quale processo puo' avere un utente tecnico, e la porta di manutenzione
--   chiamata male
--   script.fn_processo_ammette_utente_tecnico (20261221-06), sede unica della
--   regola; script.fn_porta_manutenzione_aperta (20261221-11).
--   Brief: brief-db-revisione-script §4.2 (A2-2, A2-3).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - si': processo vivo, DOMINIO, su un canale che nessuna persona accoda;
--   - no: gli altri due valori di classe, il canale CODA, il processo ritirato;
--   - il ritiro vale dal suo giorno: con la data di domani il processo e' vivo;
--   - un valore che manca vale no;
--   - chi applica la regola la legge da li';
--   - la porta chiamata senza un parametro obbligatorio lo dice.
--
-- Elenco test (plan 7):
--   1) i tre canali senza persona: si'
--   2) il canale CODA: no
--   3) MANUTENZIONE e AMMINISTRAZIONE: no
--   4) ritirato oggi: no; ritiro domani: si'
--   5) classe o canale assenti: no
--   6) i due verbi e le due viste di dbops dipendono dalla sede
--   7) la porta di manutenzione senza operazione: E_SCRIPT_CHIAMATA_NON_VALIDA
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

SELECT is(
    (SELECT string_agg(script.fn_processo_ammette_utente_tecnico('DOMINIO', c, NULL)::text, ',')
       FROM unnest(ARRAY['PGAGENT', 'COMMAND', 'CODA_AUTOMATICA']) c),
    'true,true,true',
    '1) DOMINIO vivo sui tre canali che nessuna persona accoda: si''');
SELECT is(script.fn_processo_ammette_utente_tecnico('DOMINIO', 'CODA', NULL), false,
    '2) canale CODA: no, l''identita'' la porta l''operatore che accoda');
SELECT is(
    (SELECT string_agg(script.fn_processo_ammette_utente_tecnico(k, 'COMMAND', NULL)::text, ',')
       FROM unnest(ARRAY['MANUTENZIONE', 'AMMINISTRAZIONE']) k),
    'false,false',
    '3) le altre classi: no');
SELECT is(
    script.fn_processo_ammette_utente_tecnico('DOMINIO', 'COMMAND', script.fn_data_operativa())::text
    || '|' || script.fn_processo_ammette_utente_tecnico('DOMINIO', 'COMMAND', script.fn_data_operativa() + 1)::text,
    'false|true',
    '4) ritirato da oggi: no; ritiro da domani: ancora si''');
SELECT is(
    script.fn_processo_ammette_utente_tecnico(NULL, 'COMMAND', NULL)::text
    || '|' || script.fn_processo_ammette_utente_tecnico('DOMINIO', NULL, NULL)::text,
    'false|false',
    '5) un valore che manca vale no');

-- Le viste dal catalogo delle dipendenze; i corpi plpgsql dal testo, che e'
-- l'unico posto dove la chiamata si vede.
SELECT is(
    (SELECT count(DISTINCT r.ev_class)
       FROM pg_depend d
       JOIN pg_rewrite r ON r.oid = d.objid
      WHERE d.classid = 'pg_rewrite'::regclass
        AND d.refclassid = 'pg_proc'::regclass
        AND d.refobjid = 'script.fn_processo_ammette_utente_tecnico(text, text, date)'::regprocedure
        AND r.ev_class IN ('dbops.vw_emittenti_non_serviti'::regclass,
                           'dbops.vw_processi_dominio_senza_identita'::regclass))
    || '|' ||
    (SELECT count(*)
       FROM pg_proc p
      WHERE p.oid IN ('script.fn_applica_crea_utente_tecnico(text, character varying, character varying)'::regprocedure,
                      'script.fn_riattiva_utente_tecnico(text, character varying)'::regprocedure)
        AND position('script.fn_processo_ammette_utente_tecnico(' IN p.prosrc) > 0),
    '2|2',
    '6) le due viste e i due verbi leggono la regola dalla sede');

SELECT throws_ok(
    $$ SELECT script.fn_porta_manutenzione_aperta('app.pgtap_porta', 'config.stati'::regclass, NULL) $$,
    'P0001',
    'Chiamata non valida a script.fn_porta_manutenzione_aperta: chiave, tabella e operazione sono obbligatorie.',
    '7) la porta di manutenzione senza operazione dice chi e'' stato chiamato male, e perche''');

SELECT * FROM finish();
ROLLBACK;
