-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: la catena delle istanze — chi ricalcola piu' perimetri prende prima
--       tutti i lucchetti, e il cliente tace sul PDP copiato dall'istanza
--
-- Elenco test (plan 8):
--   1) il trigger del cliente scatta all'UPDATE di data o stato, non del PDP
--   2) il trigger del cliente non ricalcola piu' il PDP lasciato: lo fa l'istanza
--   3) sulla cancellazione il trigger del cliente prende tutti i lucchetti prima del primo ricalcolo
--   4) il ricalcolo dell'istanza fittizia prende tutti i lucchetti prima del ciclo delle chiavi
--   5) il trigger dell'istanza legge le chiavi dei clienti dalla funzione condivisa
--   6) il trigger del collegamento mette fra i suoi lucchetti le chiavi dei clienti delle sue istanze
--   7) la funzione delle chiavi e' SECURITY DEFINER col search_path fissato
--   8) ... eseguibile dall'app, non da PUBLIC
--
-- Scopo:
--   presidiare la cura di F13 e di F12. F13: clienti.pdp_id e' sempre la copia
--   del PDP dell'istanza, e il trigger dell'istanza ricalcola gia' il PDP
--   lasciato e la catena nuova; il trigger del cliente ripeteva lo stesso
--   lavoro senza scrivere. F12: chi ricalcola piu' di un perimetro in
--   un'istruzione prende tutti i lucchetti prima, in ordine
--   (anagrafiche.fn_prendi_lucchetti_catena).
--   ⚠️ Una sessione sola non vede l'attesa: il file asserisce la FORMA (il
--   montaggio e l'ordine nei corpi). Il comportamento della catena resta
--   provato da test-catena-istanze-v1 e test-catena-istanze-cancellazione-v1.
--   Il trigger si cerca per funzione ed evento, non per nome.
--
-- Brief: brief-db-revisione-anagrafiche-fix §2 F12, F13; §5 D5, D6; §7.7
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

CREATE TEMP TABLE _def AS
SELECT p.proname AS nome, pg_get_functiondef(p.oid) AS def
  FROM pg_proc p
 WHERE p.pronamespace = 'anagrafiche'::regnamespace
   AND p.proname IN ('trgfn_clienti_ricalcola_catena_istanze',
                     'fn_ricalcola_catena_dell_istanza',
                     'trgfn_istanze_utilities_ricalcola_catena',
                     'trgfn_efba_ricalcola_catena_istanze');

-- «a» compare nel corpo, e prima di «b».
CREATE FUNCTION pg_temp.prima(p_nome text, p_a text, p_b text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT strpos(d.def, p_a) > 0 AND strpos(d.def, p_a) < strpos(d.def, p_b)
      FROM _def d WHERE d.nome = p_nome
$$;

-- ============================================================
-- 1-2. F13
-- ============================================================
SELECT ok(
    (SELECT bool_and(pg_get_triggerdef(t.oid) LIKE '%stato_cliente_id%'
                     AND pg_get_triggerdef(t.oid) NOT LIKE '%pdp_id%')
            AND count(*) = 1
       FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.clienti'::regclass
        AND t.tgfoid = 'anagrafiche.trgfn_clienti_ricalcola_catena_istanze'::regproc
        AND pg_get_triggerdef(t.oid) LIKE '%AFTER UPDATE ON%'),
    '1) il trigger del cliente scatta all''UPDATE di data o stato, non del PDP (un montaggio solo)');

SELECT ok(
    (SELECT strpos(def, 'fn_ricalcola_catena_istanze_pdp(') = 0
       FROM _def WHERE nome = 'trgfn_clienti_ricalcola_catena_istanze'),
    '2) il trigger del cliente non ricalcola piu'' il PDP lasciato: lo fa l''istanza');

-- ============================================================
-- 3-6. F12
-- ============================================================
SELECT ok(
    pg_temp.prima('trgfn_clienti_ricalcola_catena_istanze',
                  'anagrafiche.fn_prendi_lucchetti_catena(', 'anagrafiche.fn_ricalcola_catena_dell_istanza(OLD'),
    '3) sulla cancellazione il trigger del cliente prende tutti i lucchetti prima del primo ricalcolo');

SELECT ok(
    pg_temp.prima('fn_ricalcola_catena_dell_istanza',
                  'anagrafiche.fn_prendi_lucchetti_catena(', 'anagrafiche.fn_ricalcola_catena_istanze_chiave('),
    '4) il ricalcolo dell''istanza fittizia prende tutti i lucchetti prima del ciclo delle chiavi');

SELECT ok(
    pg_temp.prima('trgfn_istanze_utilities_ricalcola_catena',
                  'anagrafiche.fn_lucchetti_catena_clienti_istanza(', 'UPDATE anagrafiche.clienti'),
    '5) il trigger dell''istanza legge le chiavi dei clienti dalla funzione condivisa, prima di scrivere');

SELECT ok(
    pg_temp.prima('trgfn_efba_ricalcola_catena_istanze',
                  'anagrafiche.fn_lucchetti_catena_clienti_istanza(', 'FOR v_sr_id'),
    '6) il trigger del collegamento mette fra i suoi lucchetti le chiavi dei clienti delle sue istanze');

-- ============================================================
-- 7-8. La funzione delle chiavi
-- ============================================================
SELECT ok(
    (SELECT p.prosecdef AND 'search_path=pg_catalog, pg_temp' = ANY (p.proconfig)
       FROM pg_proc p
      WHERE p.oid = 'anagrafiche.fn_lucchetti_catena_clienti_istanza'::regproc),
    '7) la funzione delle chiavi e'' SECURITY DEFINER col search_path fissato');

SELECT ok(
    has_function_privilege('zeroerp_app', 'anagrafiche.fn_lucchetti_catena_clienti_istanza(bigint)', 'EXECUTE')
    AND NOT EXISTS (
        SELECT 1
          FROM pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
         WHERE p.oid = 'anagrafiche.fn_lucchetti_catena_clienti_istanza'::regproc
           AND a.grantee = 0),
    '8) ... eseguibile dall''app, non da PUBLIC');

SELECT * FROM finish();
ROLLBACK;
