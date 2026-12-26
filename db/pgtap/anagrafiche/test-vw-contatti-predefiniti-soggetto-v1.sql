-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il contatto predefinito del contesto del soggetto ha UNA sede:
--   anagrafiche.vw_contatti_predefiniti_soggetto (soggetto_id, contatto_id), che i
--   tre lettori di default_contatto_id mettono in join:
--   anagrafiche.vw_soggetti_ruoli_dettaglio, anagrafiche.vw_risorse_umane_dettaglio,
--   script.fn_get_soggetto_dati_by_ruolo.
--   Brief: brief-db-revisione-script §4.4 (F-19; D-SU-6).
--   ChangeSet: 20261223-16 (la vista), -17, -18, -19 (i lettori).
--
-- Il caso si COSTRUISCE: un cliente (soggetto, ruolo, istanza) col suo
--   predefinito di soggetto, a cui si aggiungono un contatto qualunque e i
--   predefiniti degli altri due contesti (ruolo, istanza).
--
-- Elenco test (plan 10):
--   1) la vista e' security_invoker e l'applicazione ha il solo SELECT
--   2) il soggetto costruito ha un predefinito di soggetto: la vista lo rende
--   2b) ... ed e' uno: la fixture non e' vuota
--   3) ⭐ coi predefiniti di ruolo e d'istanza e un contatto qualunque in piu', la
--        vista rende ancora una riga sola, la stessa
--   4) vw_soggetti_ruoli_dettaglio: una riga per il ruolo, col predefinito di soggetto
--   5) fn_get_soggetto_dati_by_ruolo: una riga, con lo stesso contatto
--   6) il predefinito passa a un altro contatto del soggetto: la vista rende quello
--   7) ... e i lettori lo seguono, una riga ciascuno
--   8) ⭐ le due viste di dettaglio leggono la sede e non anagrafiche.contatti
--   9) ⭐ fn_get_soggetto_dati_by_ruolo legge la sede e non anagrafiche.contatti
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- Il mondo
-- ============================================================
CREATE TEMP TABLE _m ON COMMIT DROP AS
SELECT c.soggetto_id, c.soggetto_ruolo_id, c.istanza_utility_id
  FROM dbops.fn_pgtap_crea_cliente('PGT-F19') c;

CREATE TEMP TABLE _pred ON COMMIT DROP AS
SELECT c.id AS contatto_id
  FROM anagrafiche.contatti c
  JOIN _m m ON m.soggetto_id = c.soggetto_id
 WHERE c.soggetto_ruolo_id IS NULL AND c.istanza_utility_id IS NULL AND c.is_default;

-- 1
SELECT is(
    (SELECT c.reloptions::text || ' '
            || has_table_privilege('zeroerp_app', c.oid, 'SELECT')::text || ' '
            || has_table_privilege('zeroerp_app', c.oid, 'INSERT, UPDATE, DELETE')::text
       FROM pg_class c WHERE c.oid = 'anagrafiche.vw_contatti_predefiniti_soggetto'::regclass),
    '{security_invoker=on} true false',
    'la vista e'' security_invoker, e l''applicazione ha il solo SELECT');

-- 2
SELECT is(
    ARRAY(SELECT v.contatto_id FROM anagrafiche.vw_contatti_predefiniti_soggetto v
            JOIN _m m ON m.soggetto_id = v.soggetto_id),
    ARRAY(SELECT p.contatto_id FROM _pred p),
    'il predefinito di soggetto del cliente costruito');

SELECT is((SELECT count(*)::int FROM _pred), 1, 'il cliente costruito nasce con un predefinito di soggetto');

-- Un contatto qualunque, e i predefiniti degli altri due contesti. Un soggetto ha al
-- piu' un contatto per tipo (uq_contatti_soggetto_tipo): tre tipi di prova.
INSERT INTO config.tipi_contatti (id, descrizione, codice_interno, codice)
VALUES (2147483641, 'pgTAP F19 qualunque', 'PGTF19A', 'PGTF19A'),
       (2147483642, 'pgTAP F19 ruolo',     'PGTF19B', 'PGTF19B'),
       (2147483643, 'pgTAP F19 istanza',   'PGTF19C', 'PGTF19C');

-- I predefiniti di ruolo e d'istanza che il builder avesse gia' creato lasciano il posto.
UPDATE anagrafiche.contatti c
   SET is_default = false
  FROM _m m
 WHERE c.soggetto_id = m.soggetto_id
   AND (c.soggetto_ruolo_id IS NOT NULL OR c.istanza_utility_id IS NOT NULL)
   AND c.is_default;

INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, nominativo, is_default)
SELECT 2147483641, m.soggetto_id, 'pgTAP F19 qualunque', false FROM _m m;
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, is_default)
SELECT 2147483642, m.soggetto_id, m.soggetto_ruolo_id, 'pgTAP F19 ruolo', true FROM _m m;
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, istanza_utility_id, nominativo, is_default)
SELECT 2147483643, m.soggetto_id, m.soggetto_ruolo_id, m.istanza_utility_id, 'pgTAP F19 istanza', true FROM _m m;

-- 3
SELECT is(
    ARRAY(SELECT v.contatto_id FROM anagrafiche.vw_contatti_predefiniti_soggetto v
            JOIN _m m ON m.soggetto_id = v.soggetto_id),
    ARRAY(SELECT p.contatto_id FROM _pred p),
    'coi predefiniti di ruolo e d''istanza e un contatto in piu'': una riga sola, la stessa');

-- 4
SELECT is(
    ARRAY(SELECT d.default_contatto_id FROM anagrafiche.vw_soggetti_ruoli_dettaglio d
            JOIN _m m ON m.soggetto_ruolo_id = d.soggetto_ruolo_id),
    ARRAY(SELECT p.contatto_id FROM _pred p),
    'vw_soggetti_ruoli_dettaglio: una riga per il ruolo, col predefinito di soggetto');

-- 5
SELECT is(
    ARRAY(SELECT f.default_contatto_id FROM _m m
           CROSS JOIN LATERAL script.fn_get_soggetto_dati_by_ruolo(m.soggetto_ruolo_id) f),
    ARRAY(SELECT p.contatto_id FROM _pred p),
    'fn_get_soggetto_dati_by_ruolo: una riga, con lo stesso contatto');

-- 6-7: il predefinito di soggetto passa a un altro contatto del soggetto
UPDATE anagrafiche.contatti c
   SET is_default = true
  FROM _m m
 WHERE c.soggetto_id = m.soggetto_id AND c.tipo_contatto_id = 2147483641;

SELECT is(
    ARRAY(SELECT v.contatto_id FROM anagrafiche.vw_contatti_predefiniti_soggetto v
            JOIN _m m ON m.soggetto_id = v.soggetto_id),
    ARRAY(SELECT c.id FROM anagrafiche.contatti c JOIN _m m ON m.soggetto_id = c.soggetto_id
           WHERE c.tipo_contatto_id = 2147483641),
    'il predefinito passa a un altro contatto: la vista rende quello, una riga sola');

SELECT is(
    ARRAY(SELECT d.default_contatto_id FROM anagrafiche.vw_soggetti_ruoli_dettaglio d
            JOIN _m m ON m.soggetto_ruolo_id = d.soggetto_ruolo_id)
    || ARRAY(SELECT f.default_contatto_id FROM _m m
              CROSS JOIN LATERAL script.fn_get_soggetto_dati_by_ruolo(m.soggetto_ruolo_id) f),
    ARRAY(SELECT c.id FROM anagrafiche.contatti c JOIN _m m ON m.soggetto_id = c.soggetto_id
           CROSS JOIN generate_series(1, 2)
           WHERE c.tipo_contatto_id = 2147483641),
    '... e i lettori lo seguono, una riga ciascuno');

-- 8: dipendenze registrate delle due viste di dettaglio
SELECT is(
    ARRAY(SELECT format('%s sede=%s contatti=%s', v.relname,
                        EXISTS (SELECT 1 FROM pg_depend d JOIN pg_rewrite r ON r.oid = d.objid
                                 WHERE r.ev_class = v.oid
                                   AND d.refclassid = 'pg_class'::regclass
                                   AND d.refobjid = 'anagrafiche.vw_contatti_predefiniti_soggetto'::regclass),
                        EXISTS (SELECT 1 FROM pg_depend d JOIN pg_rewrite r ON r.oid = d.objid
                                 WHERE r.ev_class = v.oid
                                   AND d.refclassid = 'pg_class'::regclass
                                   AND d.refobjid = 'anagrafiche.contatti'::regclass))
            FROM pg_class v
           WHERE v.oid IN ('anagrafiche.vw_soggetti_ruoli_dettaglio'::regclass,
                           'anagrafiche.vw_risorse_umane_dettaglio'::regclass)
           ORDER BY v.relname),
    ARRAY['vw_risorse_umane_dettaglio sede=t contatti=f',
          'vw_soggetti_ruoli_dettaglio sede=t contatti=f'],
    'le due viste di dettaglio leggono la sede, non anagrafiche.contatti');

-- 9
SELECT is(
    (SELECT (p.prosrc ~ 'anagrafiche\.vw_contatti_predefiniti_soggetto')::text || ' '
            || (p.prosrc ~ 'anagrafiche\.contatti\M')::text
       FROM pg_proc p WHERE p.oid = 'script.fn_get_soggetto_dati_by_ruolo(bigint)'::regprocedure),
    'true false',
    'fn_get_soggetto_dati_by_ruolo legge la sede, non anagrafiche.contatti');

SELECT * FROM finish();
ROLLBACK;
