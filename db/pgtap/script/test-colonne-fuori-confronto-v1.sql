-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le colonne fuori dal confronto della riga, da una sede sola
--   script.fn_colonne_fuori_confronto (20261201-53) e il ritiro delle copie
--   (20261201-54 … -65, -67).
--   Brief: brief-db-guard-confronto-riga-colonne-generate (F-2 a, §3-bis).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - fuori dal confronto fra la riga di prima e quella nuova stanno le
--     colonne tecniche e le colonne GENERATE della tabella;
--   - in un trigger BEFORE la riga nuova porta le generate ancora vuote: un
--     guard che confronta la riga non le vede cambiare, quindi un salvataggio
--     identico passa;
--   - il guard non diventa cieco: un cambio vero di una colonna da cui la
--     generata deriva e' ancora rifiutato.
--
-- ⭐ TUTTO COSTRUITO: le due tabelle sono temporanee e nascono qui, con i guard
--   generici montati sopra come li monta il dominio. Nessuna tabella del
--   database deve avere oggi una colonna generata perche' il test provi il
--   caso (regola zero: la regola vale per il guard, non per la tabella).
--
-- Elenco test (plan 12):
--   1) il BB esiste: STABLE, SECURITY INVOKER, PARALLEL SAFE
--   2) il BB legge script.fn_colonne_tecniche (pg_depend: BEGIN ATOMIC)
--   3) su una tabella con una colonna generata: le tecniche piu' la generata
--   4) su una tabella senza colonne generate: le sole tecniche
--   5) su un oid che non e' una tabella: le sole tecniche, senza errore
--   6) esclusione immutabile: un UPDATE che non cambia niente passa
--   7) esclusione immutabile: il cambio della colonna da cui la generata deriva e' rifiutato
--   8) riga in attesa di approvazione: un UPDATE che non cambia niente passa
--   9) riga in attesa di approvazione: il cambio della colonna da cui la generata deriva e' rifiutato
--  10) presidio sulla forma: le tredici funzioni del ritiro leggono il BB
--  11) presidio sulla forma: nessun corpo, fuori dal BB, cerca le generate da se'
--  12) presidio sulla forma: nessuna funzione montata BEFORE legge le sole tecniche
--
-- ⚠️ I test 6-9 provano i due guard generici (script.trgfn_righe_guard_*), che
--   si montano su una tabella qualunque. Gli altri undici del ritiro sono scritti
--   per la loro tabella, e provarli vorrebbe una colonna generata aggiunta a una
--   tabella condivisa dentro il test: li copre il presidio sulla forma (10),
--   dichiarato tale. I test 10-12 leggono prosrc, il testo scritto delle
--   funzioni PL/pgSQL: non dipende dal search_path.
-- rev 2026-12-02 (/verifica-db): il test 11 riconosceva una grafia sola
--   (attgenerated <> ''); ora anche !=, = 's', IN (...) e is_generated.
--   Il test 10 prende anche config.trgfn_email_allegato_guard_solo_bozza
--   (20261201-67, Q-3 a): il censimento non l'aveva visto.
-- rev 2026-12-04 (Q-4 a): il test 12 guarda avanti. Il 10 e' un elenco chiuso
--   e l'11 ferma chi cerca le generate da se'; un guard NUOVO che confronta la
--   riga togliendo le sole tecniche (la forma di prima del giro) lo ferma il 12.
--   Non vede chi confronta la riga intera senza nemmeno le tecniche, ne' chi
--   le legge attraverso un'altra funzione: quei casi restano alla regola di
--   linee-guida-trigger.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- ============================================================
-- FIXTURE
-- ============================================================
-- Una riga di documento con una colonna generata dalla quantita'. Le colonne
-- sono quelle che i due guard generici leggono.
CREATE TEMP TABLE tmp_fc_riga (
    id                             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    contratto_id                   bigint,
    articolo_id                    bigint,  -- il contesto del rifiuto dell'esclusione
    tipo_eccezione                 text,
    quantita                       numeric,
    quantita_doppia                numeric GENERATED ALWAYS AS (quantita * 2) STORED,
    stato_approvazione_prezzo      config.stato_approvazione_prezzo,
    pratica_approvazione_prezzo_id bigint,
    meta                           jsonb,
    data_update                    timestamptz,
    user_update                    text,
    tx_id                          uuid
);

-- La stessa senza colonne generate.
CREATE TEMP TABLE tmp_fc_senza (
    id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quantita numeric
);

-- I montaggi, come sulle righe dei contratti.
CREATE TRIGGER trg_tmp_fc_riga_a05_esclusione_immutabile_upd
    BEFORE UPDATE ON tmp_fc_riga
    FOR EACH ROW
    WHEN (OLD.tipo_eccezione = 'ESCLUSIONE')
    EXECUTE FUNCTION script.trgfn_righe_guard_esclusione_immutabile('contratto_id');

CREATE TRIGGER trg_tmp_fc_riga_a10_guard_pending_upd
    BEFORE UPDATE ON tmp_fc_riga
    FOR EACH ROW
    EXECUTE FUNCTION script.trgfn_righe_guard_pending('contratto_id');

INSERT INTO tmp_fc_riga (contratto_id, tipo_eccezione, quantita, stato_approvazione_prezzo)
VALUES (1, 'ESCLUSIONE', 3, NULL),
       (1, 'OVERRIDE',   5, 'PENDING');

CREATE FUNCTION pg_temp.rid(p_tipo text) RETURNS bigint
LANGUAGE sql STABLE AS $$ SELECT id FROM tmp_fc_riga WHERE tipo_eccezione = p_tipo $$;

-- ============================================================
-- 1-5) Il BB
-- ============================================================
SELECT is(
    (SELECT p.provolatile::text || ':' || p.prosecdef::text || ':' || p.proparallel::text
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script' AND p.proname = 'fn_colonne_fuori_confronto'),
    's:false:s',
    '1) il BB esiste: STABLE, SECURITY INVOKER, PARALLEL SAFE'
);

SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_depend d
          JOIN pg_proc p ON p.oid = d.objid
          JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE d.classid = 'pg_proc'::regclass
           AND n.nspname = 'script' AND p.proname = 'fn_colonne_fuori_confronto'
           AND d.refclassid = 'pg_proc'::regclass
           AND d.refobjid = 'script.fn_colonne_tecniche()'::regprocedure),
    '2) il BB legge script.fn_colonne_tecniche (pg_depend): l''elenco delle tecniche resta in un posto solo'
);

SELECT is(
    script.fn_colonne_fuori_confronto('pg_temp.tmp_fc_riga'::regclass),
    script.fn_colonne_tecniche() || ARRAY['quantita_doppia']::text[],
    '3) su una tabella con una colonna generata: le tecniche piu'' la generata'
);

SELECT is(
    script.fn_colonne_fuori_confronto('pg_temp.tmp_fc_senza'::regclass),
    script.fn_colonne_tecniche(),
    '4) su una tabella senza colonne generate: le sole tecniche'
);

SELECT is(
    script.fn_colonne_fuori_confronto(0::oid),
    script.fn_colonne_tecniche(),
    '5) su un oid che non e'' una tabella: le sole tecniche, senza errore'
);

-- ============================================================
-- 6-9) I guard generici, su una tabella con una colonna generata
-- ============================================================
-- Il salvataggio identico: in BEFORE la generata e' vuota nella riga nuova.
SELECT lives_ok(
    format($$UPDATE tmp_fc_riga SET quantita = quantita WHERE id = %s$$, pg_temp.rid('ESCLUSIONE')),
    '6) esclusione immutabile: un UPDATE che non cambia niente passa, anche con una colonna generata'
);

SELECT throws_like(
    format($$UPDATE tmp_fc_riga SET quantita = 4 WHERE id = %s$$, pg_temp.rid('ESCLUSIONE')),
    '%Un articolo escluso non si modifica%',
    '7) esclusione immutabile: il cambio della quantita'' (da cui deriva la generata) e'' rifiutato'
);

SELECT lives_ok(
    format($$UPDATE tmp_fc_riga SET quantita = quantita WHERE id = %s$$, pg_temp.rid('OVERRIDE')),
    '8) riga in attesa di approvazione: un UPDATE che non cambia niente passa, anche con una colonna generata'
);

SELECT throws_like(
    format($$UPDATE tmp_fc_riga SET quantita = 6 WHERE id = %s$$, pg_temp.rid('OVERRIDE')),
    '%in attesa di approvazione prezzo%',
    '9) riga in attesa di approvazione: il cambio della quantita'' (da cui deriva la generata) e'' rifiutato'
);

-- ============================================================
-- 10-11) Presidi sulla forma
-- ============================================================
SELECT is(
    (SELECT string_agg(r.schema_name || '.' || r.fn_name, ', ' ORDER BY r.schema_name, r.fn_name)
       FROM (VALUES
               ('script',      'trgfn_storico_generic'),
               ('script',      'trgfn_seed_primo_impianto'),
               ('script',      'trgfn_righe_guard_pending'),
               ('script',      'trgfn_righe_guard_esclusione_immutabile'),
               ('vendite',     'trgfn_listini_versioni_guard_per_stato'),
               ('vendite',     'trgfn_listini_righe_comp_guard_immutabilita_v5'),
               ('vendite',     'trgfn_listini_righe_guard_stato'),
               ('vendite',     'trgfn_doc_testata_lock_fuori_bozza'),
               ('vendite',     'trgfn_doc_righe_lock_fuori_bozza'),
               ('anagrafiche', 'trgfn_istanze_dati_precontrattuali_protect_update'),
               -- il varco dell'atto terminale: dal giro 4a dell'immutabilita' sta in a05
               ('pagamenti',   'trgfn_sistemazioni_guard_atto_terminale'),
               ('pratiche',    'trgfn_template_flussi_guard_immutabile'),
               ('config',      'trgfn_email_allegato_guard_solo_bozza')
            ) AS r(schema_name, fn_name)
      WHERE NOT EXISTS (
            SELECT 1
              FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = r.schema_name AND p.proname = r.fn_name
               AND strpos(p.prosrc, 'script.fn_colonne_fuori_confronto(TG_RELID)') > 0)),
    NULL,
    '10) le tredici funzioni del ritiro leggono script.fn_colonne_fuori_confronto(TG_RELID)'
);

-- Una funzione che cerca da se' le generate di una tabella e' una copia del BB.
-- Gemello «esiste»: il BB stesso le cerca (prosqlbody, non prosrc: BEGIN ATOMIC).
SELECT is(
    COALESCE(
      (SELECT string_agg(n.nspname || '.' || p.proname, ', ' ORDER BY n.nspname, p.proname)
         FROM pg_proc p
         JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE p.prokind = 'f'
          AND n.nspname NOT IN ('pg_catalog', 'information_schema', 'public', 'pgagent', 'topology')
          AND n.nspname NOT LIKE 'pg\_%'
          AND NOT EXISTS (SELECT 1 FROM pg_depend e
                           WHERE e.classid = 'pg_proc'::regclass AND e.objid = p.oid AND e.deptype = 'e')
          -- Le grafie di chi CERCA le generate: <> o != '', = 's', IN ('s', …),
          -- is_generated = 'ALWAYS'. Chi le ESCLUDE (attgenerated = '', le colonne
          -- scrivibili) fa un'altra domanda e non e' una copia.
          AND p.prosrc ~* 'attgenerated\s*(<>|!=)\s*''''|attgenerated\s*(=|IN\s*\()\s*''[sv]''|is_generated\s*=\s*''ALWAYS'''),
      '')
    || CASE WHEN EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                          WHERE n.nspname = 'script' AND p.proname = 'fn_colonne_fuori_confronto'
                            AND pg_get_functiondef(p.oid) ~ 'attgenerated')
            THEN '' ELSE 'manca il BB che le cerca' END,
    '',
    '11) nessun corpo PL/pgSQL, fuori dal BB, cerca da se'' le colonne generate di una tabella'
);

-- Una funzione montata BEFORE che toglie dal confronto le sole tecniche vede
-- cambiare le generate (vuote nella riga nuova). Montata solo AFTER, le vede
-- calcolate: non e' in difetto e non entra.
SELECT is(
    COALESCE(
      (SELECT string_agg(DISTINCT n.nspname || '.' || p.proname, ', ')
         FROM pg_trigger t
         JOIN pg_proc p      ON p.oid = t.tgfoid
         JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE NOT t.tgisinternal
          AND (t.tgtype & 2) = 2
          AND strpos(p.prosrc, 'fn_colonne_tecniche') > 0
          AND strpos(p.prosrc, 'fn_colonne_fuori_confronto') = 0),
      ''),
    '',
    '12) nessuna funzione montata BEFORE legge script.fn_colonne_tecniche senza script.fn_colonne_fuori_confronto'
);

SELECT * FROM finish();
ROLLBACK;
