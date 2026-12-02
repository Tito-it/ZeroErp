-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le colonne che il database scrive da se', da una sede sola
--   script.fn_colonne_tecniche, script.fn_colonne_audit (20261129-49) e il ritiro
--   delle quindici copie (20261129-50 … -64).
--   Brief: brief-db-storico-continuo-versioni-e-tabelle (blocco A1, D-C-3).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - le tecniche sono le colonne che il database riscrive a ogni UPDATE:
--     data_update, user_update, tx_id. data_insert e user_insert non ci sono:
--     un loro cambio e' un cambio vero;
--   - le colonne di audit sono le tecniche piu' data_insert e user_insert, e
--     l'elenco delle tecniche sta in un posto solo (la seconda legge la prima);
--   - nessun'altra funzione riscrive l'elenco delle tecniche a mano.
-- rev 2026-12-02 (brief-db-guard-confronto-riga-colonne-generate, 20261201-54 … -65):
--   otto delle copie ritirate confrontano la riga, e dal ritiro delle generate
--   (con il diff dell'audit, 20261201-66, nove)
--   leggono script.fn_colonne_fuori_confronto, che legge le tecniche: il test 6
--   le cerca col BB nuovo. Il BB stesso lo prova test-colonne-fuori-confronto-v1.
--
-- Elenco test (plan 6):
--   1) i due BB esistono: IMMUTABLE, SECURITY INVOKER, PARALLEL SAFE
--   2) le tecniche: esattamente data_update, user_update, tx_id
--   3) le colonne di audit: le tecniche piu' data_insert e user_insert, nient'altro
--   4) fn_colonne_audit dipende da fn_colonne_tecniche (pg_depend: BEGIN ATOMIC)
--   5) presidio sulla forma: nessuna funzione, oltre al BB, scrive i tre
--      letterali delle tecniche
--   6) presidio sulla forma: le quindici funzioni ritirate leggono il BB
--
-- ⚠️ I test 5-6 leggono il corpo delle funzioni (pg_get_functiondef), e sono
--   dichiarati presidi sulla forma: fermano una copia nuova scritta con i tre
--   letterali, non una scritta in un altro modo (un elenco costruito per
--   concatenazione, un letterale in un argomento di trigger). Il comportamento
--   lo provano i pgTAP delle funzioni che cambiano insieme (le tre che
--   escludevano anche data_insert e user_insert): dati precontrattuali,
--   template dei flussi, diff dell'audit.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- 1) Gli oggetti e la loro forma
SELECT is(
    (SELECT string_agg(p.proname || ':' || p.provolatile::text || ':' || p.prosecdef::text
                       || ':' || p.proparallel::text, ' ' ORDER BY p.proname)
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script'
        AND p.proname IN ('fn_colonne_tecniche', 'fn_colonne_audit')),
    'fn_colonne_audit:i:false:s fn_colonne_tecniche:i:false:s',
    '1) i due BB esistono: IMMUTABLE, SECURITY INVOKER, PARALLEL SAFE'
);

-- 2) Le tecniche
SELECT is(
    (SELECT array_agg(c ORDER BY c) FROM unnest(script.fn_colonne_tecniche()) AS c),
    ARRAY['data_update', 'tx_id', 'user_update']::text[],
    '2) le tecniche sono data_update, user_update, tx_id: data_insert e user_insert non ci sono'
);

-- 3) Le colonne di audit
SELECT is(
    (SELECT array_agg(c ORDER BY c) FROM unnest(script.fn_colonne_audit()) AS c),
    (SELECT array_agg(c ORDER BY c)
       FROM unnest(script.fn_colonne_tecniche() || ARRAY['data_insert', 'user_insert']::text[]) AS c),
    '3) le colonne di audit sono le tecniche piu'' data_insert e user_insert, nient''altro'
);

-- 4) Una sede sola per l'elenco delle tecniche
SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_depend d
         WHERE d.classid = 'pg_proc'::regclass
           AND d.objid = 'script.fn_colonne_audit()'::regprocedure
           AND d.refclassid = 'pg_proc'::regclass
           AND d.refobjid = 'script.fn_colonne_tecniche()'::regprocedure),
    '4) fn_colonne_audit legge fn_colonne_tecniche (pg_depend): un DROP delle tecniche e'' rifiutato'
);

-- 5) Presidio sulla forma: nessuna copia nuova dei tre letterali
SELECT is(
    (SELECT string_agg(n.nspname || '.' || p.proname, ', ' ORDER BY n.nspname, p.proname)
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE p.prokind = 'f'
        AND n.nspname NOT IN ('pg_catalog', 'information_schema', 'public', 'pgagent', 'topology')
        AND n.nspname NOT LIKE 'pg\_%'
        AND NOT EXISTS (SELECT 1 FROM pg_depend e
                         WHERE e.classid = 'pg_proc'::regclass AND e.objid = p.oid AND e.deptype = 'e')
        AND p.oid <> 'script.fn_colonne_tecniche()'::regprocedure
        AND pg_get_functiondef(p.oid) LIKE '%''data_update''%'
        AND pg_get_functiondef(p.oid) LIKE '%''user_update''%'
        AND pg_get_functiondef(p.oid) LIKE '%''tx_id''%'),
    NULL,
    '5) nessuna funzione, oltre a script.fn_colonne_tecniche, scrive a mano i tre letterali delle tecniche'
);

-- 6) Presidio sulla forma: le copie ritirate leggono il BB
SELECT is(
    (SELECT string_agg(r.schema_name || '.' || r.fn_name, ', ' ORDER BY r.schema_name, r.fn_name)
       FROM (VALUES
               ('script',      'trgfn_righe_guard_esclusione_immutabile',          'script.fn_colonne_fuori_confronto('),
               ('script',      'trgfn_righe_guard_pending',                        'script.fn_colonne_fuori_confronto('),
               ('script',      'fn_doc_lock_regola',                               'script.fn_colonne_tecniche()'),
               ('script',      'fn_audit_summary',                                 'script.fn_colonne_fuori_confronto('),
               ('pagamenti',   'trgfn_sistemazioni_guard_transizione',             'script.fn_colonne_fuori_confronto('),
               ('vendite',     'trgfn_listini_versioni_guard_per_stato',           'script.fn_colonne_fuori_confronto('),
               ('vendite',     'trgfn_listini_righe_guard_stato',                  'script.fn_colonne_fuori_confronto('),
               ('vendite',     'trgfn_listini_righe_comp_guard_immutabilita_v5',   'script.fn_colonne_fuori_confronto('),
               ('vendite',     'fn_doc_porta_ritiro_ammette',                      'script.fn_colonne_tecniche()'),
               ('anagrafiche', 'trgfn_istanze_dati_precontrattuali_protect_update','script.fn_colonne_fuori_confronto('),
               ('pratiche',    'trgfn_template_flussi_guard_immutabile',           'script.fn_colonne_fuori_confronto('),
               ('script',      'fn_get_entita_ruolo_detail',                       'script.fn_colonne_audit()'),
               ('config',      'fn_pannello_colonne_scrivibili',                   'script.fn_colonne_audit()'),
               ('dbops',       'fn_pgtap_scrivi_override',                         'script.fn_colonne_audit()'),
               ('dbops',       'fn_seed_primo_impianto_argomenti',                 'script.fn_colonne_audit()')
            ) AS r(schema_name, fn_name, bb)
      WHERE NOT EXISTS (
            SELECT 1
              FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = r.schema_name AND p.proname = r.fn_name
               AND strpos(pg_get_functiondef(p.oid), r.bb) > 0)),
    NULL,
    '6) le quindici copie ritirate leggono il BB (tecniche, audit o fuori dal confronto, secondo il significato)'
);

SELECT * FROM finish();
ROLLBACK;
