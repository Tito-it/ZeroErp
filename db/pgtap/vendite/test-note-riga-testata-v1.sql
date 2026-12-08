-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il validatore delle note di riga legge la riga fuori dalla row security,
--   con un lettore che prende tabella e colonna dal montaggio.
--   script.fn_note_riga_testata (SECURITY DEFINER), chiamato da
--   script.trgfn_note_validate_generic.
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2
--   (D-RD-20; §11.2 K-3). ChangeSet 20261208-29, -30.
--
-- Elenco test (plan 7):
--   1) ⭐ PRESIDIO: il lettore e' SECURITY DEFINER col search_path fissato
--   2) ⭐ PRESIDIO: il validatore lo chiama, e non legge piu' le righe da se'
--   3) il lettore risponde la testata della riga
--   4) ⭐ il lettore non risponde per un trigger che non e' un validatore delle
--      note: E_DBOPS_CHIAMATA_NON_VALIDA (i nomi non li sceglie il chiamante)
--   5) una nota sulla riga del suo documento si scrive
--   6) una nota sulla riga di un altro documento: E_NOTE_RIGA_MISMATCH
--   7) ⭐ l'operatore di un'altra azienda che ancora una nota del suo documento
--      alla riga che non vede: E_NOTE_RIGA_MISMATCH, letto dal proprietario
--
-- ⚠️ Non provato qui: il montaggio che nomina una tabella o una colonna che non
--   c'e' (E_NOTE_CONFIG). Montare un trigger di prova chiede il proprietario, e
--   il test gira come l'applicazione.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: i preventivi da dbops.fn_pgtap_crea_preventivo,
--   l'articolo da dbops.fn_pgtap_crea_articolo, la seconda azienda da
--   dbops.fn_pgtap_crea_emittente_operatore. Si legge solo il seed degli stili di
--   nota e delle aliquote.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

CREATE TEMP TABLE _stile AS
SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE';

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-NRT-MERCE', false) AS articolo_id;

CREATE TEMP TABLE _iva AS
SELECT i.id AS iva_id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1;

CREATE TEMP TABLE _prev AS
SELECT 'A'::text AS tag, p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP note riga A', 'DRAFT') p
UNION ALL
SELECT 'B', p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP note riga B', 'DRAFT') p;

INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
SELECT p.preventivo_id, a.articolo_id, 'riga ' || p.tag, 10.00, 1, i.iva_id
  FROM _prev p, _art a, _iva i;

CREATE OR REPLACE FUNCTION pg_temp.prev(p_tag text) RETURNS bigint LANGUAGE sql AS $f$
    SELECT preventivo_id FROM _prev WHERE tag = p_tag;
$f$;

CREATE TEMP TABLE _riga AS
SELECT p.tag, pr.id
  FROM _prev p JOIN vendite.preventivi_righe pr ON pr.preventivo_id = p.preventivo_id;

CREATE OR REPLACE FUNCTION pg_temp.nota_di_riga(p_testata bigint, p_riga bigint, p_testo text)
RETURNS text LANGUAGE sql AS $f$
    SELECT format($$INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, testo, id_stile)
                    VALUES ('PREVENTIVO', %s, %s, 'RIGA', 'AFTER', %L, %s)$$,
                  p_testata, p_riga, p_testo, (SELECT id FROM _stile));
$f$;

-- ============================================================
-- 1-4) Il lettore
-- ============================================================
SELECT is(
    (SELECT p.prosecdef::text || '|' || array_to_string(p.proconfig, ',')
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.fn_note_riga_testata(oid, name, bigint)'::regprocedure),
    'true|search_path=pg_catalog, public, pg_temp',
    '1) il lettore e'' SECURITY DEFINER col search_path fissato');

SELECT is(
    (SELECT (p.prosrc LIKE '%script.fn_note_riga_testata(TG_RELID, TG_NAME%')::text
            || '|' || (p.prosrc LIKE '%EXECUTE format%')::text
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.trgfn_note_validate_generic()'::regprocedure),
    'true|false',
    '2) il validatore chiama il lettore e non legge le righe da se''');

SELECT is(
    (SELECT r.configurato::text || '|' || r.testata_id::text
       FROM script.fn_note_riga_testata('vendite.note_preventivo'::regclass::oid,
                                        'trg_note_preventivo_validate_ins_upd',
                                        (SELECT id FROM _riga WHERE tag = 'A')) AS r),
    'true|' || pg_temp.prev('A'),
    '3) il lettore risponde la testata della riga');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$SELECT * FROM script.fn_note_riga_testata(%s, %L, %s)$$,
        'vendite.note_preventivo'::regclass::oid,
        'trg_note_preventivo_audit_data_user_upd',
        (SELECT id FROM _riga WHERE tag = 'A'))),
    'E_DBOPS_CHIAMATA_NON_VALIDA',
    '4) un trigger che non e'' un validatore delle note: E_DBOPS_CHIAMATA_NON_VALIDA');

-- ============================================================
-- 5-7) Il validatore
-- ============================================================
SELECT lives_ok(
    pg_temp.nota_di_riga(pg_temp.prev('A'), (SELECT id FROM _riga WHERE tag = 'A'), 'nota della riga A'),
    '5) una nota sulla riga del suo documento si scrive');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        pg_temp.nota_di_riga(pg_temp.prev('A'), (SELECT id FROM _riga WHERE tag = 'B'), 'riga di B su A')),
    'E_NOTE_RIGA_MISMATCH',
    '6) una nota sulla riga di un altro documento: E_NOTE_RIGA_MISMATCH');

-- L'operatore di un'altra azienda, col suo preventivo.
CREATE TEMP TABLE _op_c AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctxc$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _op_c)); END $ctxc$;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _prev_c AS
SELECT p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP note riga C', 'DRAFT') p;

SELECT is(
    dbops.fn_pgtap_codice_errore(
        pg_temp.nota_di_riga((SELECT preventivo_id FROM _prev_c), (SELECT id FROM _riga WHERE tag = 'A'),
                             'riga altrui')),
    'E_NOTE_RIGA_MISMATCH',
    '7) la riga di un''altra azienda, che non vede: E_NOTE_RIGA_MISMATCH');

SELECT * FROM finish();
ROLLBACK;
