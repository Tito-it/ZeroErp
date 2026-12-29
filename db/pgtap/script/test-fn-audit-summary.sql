-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_audit_summary(p_audit_source_code, p_storico_id)
--   (Fase 5 P1 2026-04-29).
--
-- Strategia:
--   - 4 guard sul contratto parametri.
--   - 1 source inesistente.
--   - 1 storico_id inesistente.
--   - 1 caso buono su uno storico costruito: un override di area scritto e poi
--     cambiato, di cui si legge il contenuto del diff (rev 2026-12-29: prima si
--     cercava una riga di storico qualunque, e se ne guardava solo la forma).
--
-- Niente SAVEPOINT (azzera il counter pgTAP).
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(7);

-- =========================================================
-- I 6 errori sollevati dalla fn passano per
-- script.fn_log_and_raise_error(): il messaggio finale viene letto da
-- config.messaggi_errore (codici 406-408) con sostituzione %s. I
-- pattern throws_like matchano sottostringhe stabili dei messaggi
-- italiani; cambiare un messaggio nel CSV richiede aggiornare anche
-- questi pattern (caso noto, accettato per i18n).
-- =========================================================

-- =========================================================
-- 1..2) Guard p_audit_source_code (codice 406)
-- =========================================================
SELECT throws_like(
    $$ SELECT script.fn_audit_summary(NULL::text, 1::bigint) $$,
    '%p_audit_source_code non valido%',
    '1) audit_source_code NULL -> raise E_AUDIT_SUMMARY_PARAM_NON_VALIDO'
);

SELECT throws_like(
    $$ SELECT script.fn_audit_summary('   '::text, 1::bigint) $$,
    '%p_audit_source_code non valido%',
    '2) audit_source_code blank -> raise E_AUDIT_SUMMARY_PARAM_NON_VALIDO'
);

-- =========================================================
-- 3..4) Guard p_storico_id (codice 406)
-- =========================================================
SELECT throws_like(
    $$ SELECT script.fn_audit_summary('user_override_aree'::text, NULL::bigint) $$,
    '%p_storico_id non valido%',
    '3) storico_id NULL -> raise E_AUDIT_SUMMARY_PARAM_NON_VALIDO'
);

SELECT throws_like(
    $$ SELECT script.fn_audit_summary('user_override_aree'::text, 0::bigint) $$,
    '%p_storico_id non valido%',
    '4) storico_id <= 0 -> raise E_AUDIT_SUMMARY_PARAM_NON_VALIDO'
);

-- =========================================================
-- 5) Source inesistente -> codice 407 E_AUDIT_SOURCE_NON_TROVATO
-- =========================================================
SELECT throws_like(
    $$ SELECT script.fn_audit_summary('source_che_non_esiste_mai'::text, 1::bigint) $$,
    '%non trovato in dbops.audit_sources%',
    '5) audit_source_code non registrato -> raise E_AUDIT_SOURCE_NON_TROVATO'
);

-- =========================================================
-- 6) Storico_id inesistente -> codice 408 E_AUDIT_SNAPSHOT_NON_TROVATO
-- =========================================================
SELECT throws_like(
    $$ SELECT script.fn_audit_summary('user_override_aree'::text, 999999999::bigint) $$,
    '%snapshot non trovato%',
    '6) storico_id non presente in storico.user_override_aree -> raise E_AUDIT_SNAPSHOT_NON_TROVATO'
);

-- =========================================================
-- 7) Il caso buono, sullo storico di un override di area dell'operatore costruito.
--    Il verbo riscrive l'elenco: il cambio di livello toglie la voce di prima e ne scrive una
--    nuova. Quindi la prima voce ha due versioni: la nascita (ogni campo e' una modifica, con
--    old vuoto) e la fine (nessuna modifica).
-- =========================================================
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('audit summary');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _op), 'catalogo', 'LETTURA');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _op), 'catalogo', 'TUTTO');

CREATE TEMP TABLE _versioni AS
SELECT row_number() OVER (ORDER BY s.id) AS n, script.fn_audit_summary('user_override_aree', s.id) AS r
  FROM storico.user_override_aree s
 WHERE s.snapshot ->> 'auth_user_id' = (SELECT auth_user_id::text FROM _op)
   AND s.snapshot ->> 'livello' = 'LETTURA';

SELECT is(
    (SELECT string_agg(
                (SELECT string_agg(coalesce(d ->> 'old', '-') || '>' || (d ->> 'new'), ',')
                   FROM jsonb_array_elements(v.r -> 'diff') d WHERE d ->> 'field' = 'livello')
                || ' ' || (v.r ->> 'summary' = jsonb_array_length(v.r -> 'diff') || ' modifiche')::text, ' | ' ORDER BY v.n)
       FROM _versioni v WHERE v.n = 1)
    || ' / ' || (SELECT (v.r -> 'diff')::text || ' ' || (v.r ->> 'summary') FROM _versioni v WHERE v.n = 2),
    '->LETTURA true / [] 0 modifiche',
    '7) nascita dell''override: il livello fra le modifiche, contate nel summary; la fine non ne ha'
);

SELECT * FROM finish();
ROLLBACK;
