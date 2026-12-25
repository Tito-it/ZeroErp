-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: le liste dei documenti portano di che ordinarsi per numero
--       (20261225-14 … -21)
--       Brief: brief-db-progressivo-numerico-sui-documenti §9, F3.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - ogni lista che mostra il numero di un documento numerato su un registro
--     porta, accanto, anno, serie (dove il documento ce l'ha) e progressivo:
--     del documento della riga e di quello d'origine che la riga nomina;
--   - i valori sono quelli del documento;
--   - ordinando per (anno, serie, progressivo) con la forma che regge i vuoti,
--     chi non ha progressivo resta in fondo nei due versi.
-- ------------------------------------------------------------
-- Elenco test (plan 10):
--  1) ⭐ ogni lista ha le sue colonne d'ordinamento, coi tipi del documento
--  2) le viste restano security_invoker
--  3) lista delle bolle: la bolla e l'ordine d'origine
--  4) lista degli ordini
--  5) lista dei resi: il reso e la bolla d'origine
--  6) resi da riconsegnare: reso e bolla
--  7) competenza, le attivita': la commessa
--  8) competenza, i gruppi: la commessa, e un gruppo resta una riga
--  9) ordinati in su: 9 prima di 10, il numero da fuori in fondo
-- 10) ordinati in giu': 10 prima di 9, il numero da fuori ancora in fondo
--
-- ⚠️ Gli accrediti e gli incassi da risolvere hanno qui la sola forma (1): i
--   loro mondi li costruiscono test-fn-resi-da-accreditare-chiusura-v1 (che
--   confronta vista e funzione riga per riga) e test-ripensamento-righe-v1.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP progressivo liste');

SELECT plan(10);

-- ============================================================
-- 1/2) La forma
-- ============================================================
CREATE TEMP TABLE _attese (vista regclass, colonna text, tipo text) ON COMMIT DROP;
INSERT INTO _attese
SELECT v.vista::regclass, c.colonna,
       CASE WHEN c.colonna ~ 'anno$' THEN 'smallint'
            WHEN c.colonna ~ 'serie$' THEN 'character varying(8)'
            ELSE 'bigint' END
  FROM (VALUES
    ('vendite.vw_ddt_lista',                ARRAY['anno','serie','progressivo','ordine_origine_anno','ordine_origine_serie','ordine_origine_progressivo']),
    ('vendite.vw_ordini_lista',             ARRAY['anno','serie','progressivo']),
    ('vendite.vw_resi_lista',               ARRAY['anno','progressivo','ddt_origine_anno','ddt_origine_serie','ddt_origine_progressivo']),
    ('vendite.vw_resi_da_accreditare',      ARRAY['reso_anno','reso_progressivo','ddt_anno','ddt_serie','ddt_progressivo']),
    ('vendite.vw_resi_da_riconsegnare',     ARRAY['reso_anno','reso_progressivo','ddt_anno','ddt_serie','ddt_progressivo']),
    ('pagamenti.vw_incassi_da_risolvere',   ARRAY['contabile_anno','contabile_progressivo']),
    ('vendite.vw_dash_competenza_attivita', ARRAY['commessa_anno','commessa_progressivo']),
    ('vendite.vw_dash_competenza_gruppi',   ARRAY['commessa_anno','commessa_progressivo'])
  ) AS v(vista, colonne)
  CROSS JOIN LATERAL unnest(v.colonne) AS c(colonna);

SELECT is(
    (SELECT string_agg(a.vista::oid::regclass::text || '.' || a.colonna, ', ' ORDER BY a.vista::oid, a.colonna)
       FROM _attese a
      WHERE NOT EXISTS (
            SELECT 1 FROM pg_catalog.pg_attribute t
             WHERE t.attrelid = a.vista AND t.attname = a.colonna AND NOT t.attisdropped
               AND pg_catalog.format_type(t.atttypid, t.atttypmod) = a.tipo)),
    NULL,
    '1) Ogni lista porta anno, serie e progressivo dei documenti che nomina, coi loro tipi');

SELECT is(
    (SELECT count(*)::int
       FROM (SELECT DISTINCT a.vista FROM _attese a) x
       JOIN pg_catalog.pg_class c ON c.oid = x.vista
      WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_options_to_table(c.reloptions) o
                         WHERE o.option_name = 'security_invoker' AND o.option_value IN ('on', 'true'))),
    0,
    '2) Le viste restano security_invoker: chi legge vede il suo perimetro');

-- ============================================================
-- Il mondo: un ordine evaso da una bolla, un reso confermato, una commessa
-- ============================================================
CREATE TEMP TABLE _d AS
SELECT b.ddt_id, b.ordine_id
  FROM dbops.fn_pgtap_crea_ddt_da_ordine('progressivo liste', 'CONSEGNATO',
           (SELECT billing_account_id FROM _m), 3, 10,
           dbops.fn_pgtap_crea_articolo('PGTAP-PROGR-LISTE', false)) b;

CREATE TEMP TABLE _r AS
SELECT reso_id
  FROM dbops.fn_pgtap_crea_reso('progressivo liste', (SELECT ddt_id FROM _d), 1, 'RESO_PER_RICONSEGNA');

CREATE TEMP TABLE _c AS
SELECT commessa_id
  FROM dbops.fn_pgtap_crea_commessa('progressivo liste', NULL, (SELECT billing_account_id FROM _m),
                                    p_con_attivita => true);

-- ============================================================
-- 3-6) Bolle, ordini, resi
-- ============================================================
SELECT is(
    (SELECT ROW(v.progressivo, v.ordine_origine_anno, v.ordine_origine_serie, v.ordine_origine_progressivo)::text
       FROM vendite.vw_ddt_lista v WHERE v.id = (SELECT ddt_id FROM _d)),
    (SELECT ROW(d.progressivo, o.anno, o.serie, o.progressivo)::text
       FROM vendite.ddt d, vendite.ordini o
      WHERE d.id = (SELECT ddt_id FROM _d) AND o.id = (SELECT ordine_id FROM _d)
        AND num_nulls(d.progressivo, o.anno, o.progressivo) = 0),
    '3) La lista delle bolle porta il progressivo della bolla e la terna dell''ordine d''origine');

SELECT is(
    (SELECT v.progressivo FROM vendite.vw_ordini_lista v WHERE v.id = (SELECT ordine_id FROM _d)),
    (SELECT o.progressivo FROM vendite.ordini o
      WHERE o.id = (SELECT ordine_id FROM _d) AND o.progressivo IS NOT NULL),
    '4) La lista degli ordini porta il progressivo dell''ordine');

SELECT is(
    (SELECT ROW(v.progressivo, v.ddt_origine_anno, v.ddt_origine_serie, v.ddt_origine_progressivo)::text
       FROM vendite.vw_resi_lista v WHERE v.id = (SELECT reso_id FROM _r)),
    (SELECT ROW(r.progressivo, d.anno, d.serie, d.progressivo)::text
       FROM vendite.resi r, vendite.ddt d
      WHERE r.id = (SELECT reso_id FROM _r) AND d.id = (SELECT ddt_id FROM _d)
        AND num_nulls(r.progressivo, d.anno, d.progressivo) = 0),
    '5) La lista dei resi porta il progressivo del reso e la terna della bolla d''origine');

SELECT is(
    (SELECT ROW(v.reso_anno, v.reso_progressivo, v.ddt_anno, v.ddt_serie, v.ddt_progressivo)::text
       FROM vendite.vw_resi_da_riconsegnare v WHERE v.reso_id = (SELECT reso_id FROM _r)),
    (SELECT ROW(r.anno, r.progressivo, d.anno, d.serie, d.progressivo)::text
       FROM vendite.resi r, vendite.ddt d
      WHERE r.id = (SELECT reso_id FROM _r) AND d.id = (SELECT ddt_id FROM _d)
        AND num_nulls(r.progressivo, d.progressivo) = 0),
    '6) I resi da riconsegnare portano il numero nudo del reso e della bolla');

-- ============================================================
-- 7/8) La commessa nella competenza
-- ============================================================
SELECT is(
    (SELECT DISTINCT ROW(v.commessa_anno, v.commessa_progressivo)::text
       FROM vendite.vw_dash_competenza_attivita v WHERE v.commessa_id = (SELECT commessa_id FROM _c)),
    (SELECT ROW(c.anno, c.progressivo)::text FROM vendite.commesse c
      WHERE c.id = (SELECT commessa_id FROM _c) AND num_nulls(c.anno, c.progressivo) = 0),
    '7) Le attivita'' della competenza portano anno e progressivo della commessa');

SELECT is(
    (SELECT string_agg(ROW(v.commessa_anno, v.commessa_progressivo)::text, ' + ')
       FROM vendite.vw_dash_competenza_gruppi v WHERE v.commessa_id = (SELECT commessa_id FROM _c)),
    (SELECT ROW(c.anno, c.progressivo)::text FROM vendite.commesse c
      WHERE c.id = (SELECT commessa_id FROM _c) AND num_nulls(c.anno, c.progressivo) = 0),
    '8) I gruppi pure, e il gruppo resta una riga sola');

-- ============================================================
-- 9/10) L'ordine, coi vuoti in fondo nei due versi
-- ============================================================
-- Una seconda azienda: il suo registro degli ordini non ha ancora numerato, e
-- le cifre si possono ancora scegliere (una sola, poi due).
CREATE TEMP TABLE _az2 AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az2)); END $ctx$;
CREATE TEMP TABLE _m2 AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP progressivo ordine');

UPDATE vendite.registri_fatturazione r SET lunghezza_numero = 1
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m2);

CREATE TEMP TABLE _o (nascita integer, ordine_id bigint) ON COMMIT DROP;
INSERT INTO _o
SELECT i, x.ordine_id
  FROM generate_series(1, 9) i,
       LATERAL dbops.fn_pgtap_crea_ordine('progr liste ' || i, 'DRAFT', (SELECT billing_account_id FROM _m2)) x;

UPDATE vendite.registri_fatturazione r SET lunghezza_numero = 2
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m2);

INSERT INTO _o
SELECT 10, x.ordine_id
  FROM dbops.fn_pgtap_crea_ordine('progr liste 10', 'DRAFT', (SELECT billing_account_id FROM _m2)) x;

-- L'undicesimo ha un numero scritto da chi lo crea: nessun progressivo.
WITH i AS (
    INSERT INTO vendite.ordini (soggetto_ruolo_id, billing_account_id, utility_id, valuta_id, emittente_fiscale_id, numero)
    SELECT o.soggetto_ruolo_id, o.billing_account_id, o.utility_id, o.valuta_id, o.emittente_fiscale_id, 'A-DA-FUORI'
      FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _o WHERE nascita = 1)
    RETURNING id)
INSERT INTO _o SELECT 11, i.id FROM i;

SELECT is(
    (SELECT array_agg(x.nascita ORDER BY
                CASE WHEN v.progressivo IS NOT NULL
                     THEN ROW(v.anno, COALESCE(v.serie, ''), v.progressivo) END ASC NULLS LAST)
       FROM _o x JOIN vendite.vw_ordini_lista v ON v.id = x.ordine_id),
    ARRAY[1,2,3,4,5,6,7,8,9,10,11],
    '9) In su: la progressione vera, e il numero scritto da fuori in fondo');

SELECT is(
    (SELECT array_agg(x.nascita ORDER BY
                CASE WHEN v.progressivo IS NOT NULL
                     THEN ROW(v.anno, COALESCE(v.serie, ''), v.progressivo) END DESC NULLS LAST)
       FROM _o x JOIN vendite.vw_ordini_lista v ON v.id = x.ordine_id),
    ARRAY[10,9,8,7,6,5,4,3,2,1,11],
    '10) In giu'': la progressione rovesciata, e il numero scritto da fuori ancora in fondo');

SELECT * FROM finish();

ROLLBACK;
