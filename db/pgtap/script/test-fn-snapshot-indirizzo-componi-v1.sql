-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La forma dello snapshot di un indirizzo ha UNA sede:
--   script.fn_snapshot_indirizzo_componi lo compone dai pezzi, e le due gemelle
--   (script.fn_snapshot_indirizzo, script.fn_snapshot_indirizzo_soggetto) la chiamano.
--   Brief: brief-db-revisione-script §4.4 (F-13).
--   ChangeSet: 20261223-14 (il BB), -15 (le gemelle).
--
-- Il BB non legge tabelle: i casi sono i suoi argomenti. Le gemelle sui due
--   layer, con indirizzi costruiti, le prova vendite/test-indirizzi-documenti-simmetria-v1.
--
-- Elenco test (plan 7):
--   1) normalizzato: la via e' via_norm + civico; le sette chiavi
--   2) libero: la via e' indirizzo_libero, via_norm e civico non contano
--   3) larghezza fissa: prov e stato perdono il riempimento a spazi
--   4) normalizzato senza civico: nessuno spazio in coda
--   5) i pezzi vuoti (NULL, '', spazi) non lasciano chiavi
--   6) ⭐ le due gemelle chiamano il BB ...
--   7) ⭐ ... e nessun'altra funzione compone a mano lo snapshot (presidio sulla FORMA)
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- 1
SELECT is(
    script.fn_snapshot_indirizzo_componi('Rossi Mario', true, 'Via Roma', '12', 'non conta',
                                         '83100', 'Avellino', 'AV', 'IT', 'Via Roma 12, 83100 Avellino (AV)'),
    jsonb_build_object('intestazione', 'Rossi Mario', 'via', 'Via Roma 12', 'cap', '83100',
                       'citta', 'Avellino', 'prov', 'AV', 'stato', 'IT',
                       'display', 'Via Roma 12, 83100 Avellino (AV)'),
    'normalizzato: via_norm + civico, le sette chiavi');

-- 2
SELECT is(
    script.fn_snapshot_indirizzo_componi('Rossi Mario', false, 'Via Roma', '12', 'Contrada Piana snc',
                                         '83100', 'Avellino', 'AV', 'IT', NULL) ->> 'via',
    'Contrada Piana snc',
    'libero: la via e'' indirizzo_libero');

-- 3
SELECT is(
    script.fn_snapshot_indirizzo_componi(NULL, true, 'Via Roma', '12', NULL,
                                         '83100', 'Avellino', 'AV        '::character(10)::text,
                                         'IT '::text, NULL),
    jsonb_build_object('via', 'Via Roma 12', 'cap', '83100', 'citta', 'Avellino', 'prov', 'AV', 'stato', 'IT'),
    'prov e stato a larghezza fissa perdono gli spazi; intestazione e display assenti non lasciano chiavi');

-- 4
SELECT is(
    script.fn_snapshot_indirizzo_componi(NULL, true, 'Via Roma', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
    jsonb_build_object('via', 'Via Roma'),
    'normalizzato senza civico: la via senza spazio in coda');

-- 5
SELECT is(
    script.fn_snapshot_indirizzo_componi('  ', true, NULL, NULL, 'non conta', '', NULL, ' ', NULL, ''),
    '{}'::jsonb,
    'i pezzi vuoti non lasciano chiavi');

-- 6
SELECT is(
    ARRAY(SELECT p.proname::text
            FROM pg_proc p
           WHERE p.pronamespace = 'script'::regnamespace
             AND p.proname <> 'fn_snapshot_indirizzo_componi'
             AND p.prosrc ~ 'fn_snapshot_indirizzo_componi\('
           ORDER BY 1),
    ARRAY['fn_snapshot_indirizzo', 'fn_snapshot_indirizzo_soggetto'],
    'le due gemelle chiamano il BB');

-- 7
SELECT is(
    (SELECT coalesce(string_agg(format('%I.%I', n.nspname, p.proname), ', ' ORDER BY n.nspname, p.proname), '')
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
        AND p.oid <> 'script.fn_snapshot_indirizzo_componi'::regproc
        AND p.prosrc ~ $re$'intestazione'\s*,[^;]*'via'\s*,[^;]*'cap'\s*,[^;]*'citta'\s*,[^;]*'prov'\s*,$re$),
    '',
    'nessun''altra funzione compone a mano le chiavi dello snapshot');

SELECT * FROM finish();
ROLLBACK;
