-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Presidio: una funzione che puo' sollevare dai rubinetti dell'errore non e'
-- PARALLEL SAFE ne' RESTRICTED.
-- Brief: brief-db-revisione-anagrafiche §33.4 D-T3-7 (Tid, 2026-11-30).
--
-- script.fn_log_and_raise_error, script.fn_raise_primo_motivo_se_presente e
-- script.fn_log_error_only scrivono il log da una connessione dblink: cambiano
-- lo stato del database, e sono PARALLEL UNSAFE. Chi le chiama non e' piu'
-- sicuro di loro. Il test conta i cattivi: zero. Se ne nasce uno, il nome e'
-- nel messaggio del rosso.
--
-- ⚠️ La ricerca e' sul testo del corpo (prosrc): un commento che nomina un
--   rubinetto accende il rosso anche senza chiamata. Un falso rosso si
--   corregge togliendo l'etichetta, che per una funzione che solleva e'
--   comunque sbagliata, non aggiungendo un'eccezione qui.
-- ------------------------------------------------------------
BEGIN;

-- pgtap-contesto: escluso — legge solo pg_proc: nessuna riga, nessuna policy da esercitare.

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(1);

SELECT is(
    (SELECT string_agg(p.oid::regprocedure::text, ', ' ORDER BY p.oid::regprocedure::text)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
        AND p.proparallel IN ('s', 'r')
        AND p.prosrc ~ '(fn_log_and_raise_error|fn_raise_primo_motivo_se_presente|fn_log_error_only)'),
    NULL,
    'nessuna funzione PARALLEL SAFE o RESTRICTED chiama un rubinetto dell''errore');

SELECT * FROM finish();
ROLLBACK;
