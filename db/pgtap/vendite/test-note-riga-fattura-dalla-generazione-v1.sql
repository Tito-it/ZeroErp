-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le note di riga della fattura le scrive solo la generazione, copiandole
--   dall'attivita' fatturabile quando l'attivita' si lega alla riga.
--   vendite.trgfn_note_fatture_guard_riga_dalla_generazione (a05 su
--   vendite.note_fatture), vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura
--   (z10, AFTER INSERT OR UPDATE OF fattura_riga_id su vendite.attivita_fatturabili).
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2
--   (D-RD-11, D-RD-19; §11.2 K-4). ChangeSet 20261208-31, -32.
--
-- Elenco test (plan 9):
--   1) ⭐ PRESIDIO: il guard e' montato a05, BEFORE INSERT/UPDATE/DELETE per riga
--   2) ⭐ PRESIDIO: la copia e' montata z10, AFTER INSERT OR UPDATE OF
--      fattura_riga_id, SECURITY DEFINER col search_path fissato
--   3) ⭐ legata l'attivita' alla riga, le sue note ci sono, ognuna una volta
--      sola, col flag di stampa e la posizione (D-RD-11)
--   4) una nota di riga scritta a mano: E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE
--   5) ⭐ la sola GUC della porta, accesa dall'app, non apre
--   6) una nota di testata sulla fattura in bozza si scrive
--   7) ...ma non diventa di riga
--   8) una nota copiata non si cambia a mano
--   9) ...e non si toglie
--
-- ⚠️ Gira come l'applicazione (zeroerp_app). Lanciato dal proprietario delle
--   tabelle (scripts/prova_changeset.py) il 5 e' rosso per costruzione: il
--   proprietario e' la porta.
-- ⚠️ Non provato qui: un UPDATE di fattura_riga_id su un'attivita' gia' legata
--   (la funzione non copia). Lo ferma prima vendite.trgfn_attivita_fatturabili_guard_fatturato,
--   E_RIGA_GIA_FATTURATA, anche quando non cambia niente.
-- ⚠️ Non provato qui: la pulizia del lotto (vendite.fn_cleanup_fatture_by_ids),
--   che toglie le note dalla porta del reset ed e' riservata al proprietario.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: commessa e attivita' da dbops.fn_pgtap_crea_commessa,
--   l'emissione col verbo vero vendite.fn_emit_attivita_fatturabili_da_commessa,
--   la fattura agganciata da dbops.fn_pgtap_fattura_attivita. Si legge solo il
--   seed degli stili di nota.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

CREATE TEMP TABLE _stile AS
SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE';

CREATE TEMP TABLE _comm AS
SELECT c.commessa_id, c.attivita_id FROM dbops.fn_pgtap_crea_commessa('pgTAP note riga fattura', NULL, NULL, true) c;

-- L'emissione dalla commessa, col verbo vero: l'attivita' fatturabile nasce libera.
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _comm));

CREATE TEMP TABLE _af AS
SELECT af.id AS af_id
  FROM vendite.attivita_fatturabili af
 WHERE af.commessa_attivita_id = (SELECT attivita_id FROM _comm)
   AND af.fattura_riga_id IS NULL;

-- Le note dell'attivita': due diverse, e una ripetuta.
INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq, testo, in_stampa, id_stile)
SELECT 'ATTIVITA', f.af_id, f.af_id, 'RIGA', v.posizione, v.seq, v.testo, v.in_stampa, s.id
  FROM _af f, _stile s,
       (VALUES ('BEFORE', 1, 'prima, da stampare', true),
               ('AFTER',  1, 'dopo, interna',      false),
               ('AFTER',  2, 'dopo, interna',      false)) AS v(posizione, seq, testo, in_stampa);

-- Il legame alla riga, come lo scrive la pipeline: il builder trova l'attivita'
-- gia' emessa e libera, crea la fattura in bozza e la riga, e scrive
-- fattura_riga_id. La copia scatta li'.
CREATE TEMP TABLE _fatt AS
SELECT f.attivita_fatturabile_id AS af_id, f.fattura_id, f.fattura_riga_id
  FROM dbops.fn_pgtap_fattura_attivita('pgTAP note riga fattura', ARRAY[(SELECT attivita_id FROM _comm)]) f;

CREATE OR REPLACE FUNCTION pg_temp.nota_fattura(p_riga bigint, p_testo text)
RETURNS text LANGUAGE sql AS $f$
    SELECT format($$INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, testo, id_stile)
                    VALUES ('FATTURA', %s, %s, %L, %L, %L, %s)$$,
                  (SELECT fattura_id FROM _fatt), COALESCE(p_riga::text, 'NULL'),
                  CASE WHEN p_riga IS NULL THEN 'DOCUMENTO' ELSE 'RIGA' END,
                  CASE WHEN p_riga IS NULL THEN 'HEADER' ELSE 'AFTER' END,
                  p_testo, (SELECT id FROM _stile));
$f$;

CREATE OR REPLACE FUNCTION pg_temp.note_della_riga() RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(n.posizione || '|' || n.testo || '|' || n.in_stampa, ',' ORDER BY n.posizione DESC, n.seq)
      FROM vendite.note n
     WHERE n.target_tipo = 'FATTURA'
       AND n.target_id = (SELECT fattura_id FROM _fatt)
       AND n.target_riga_id = (SELECT fattura_riga_id FROM _fatt);
$f$;

-- ============================================================
-- 1-2) I montaggi
-- ============================================================
SELECT is(
    (SELECT t.tgname || ':' || (t.tgtype & 31)::text
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'vendite.note_fatture'::regclass
        AND t.tgfoid = 'vendite.trgfn_note_fatture_guard_riga_dalla_generazione()'::regprocedure
        AND NOT t.tgisinternal),
    'trg_note_fatture_a05_guard_riga_dalla_generazione_ins_upd_dlt:31',
    '1) il guard: a05, BEFORE INSERT/UPDATE/DELETE per riga');

SELECT is(
    (SELECT t.tgname || ':' || (t.tgtype & 31)::text || ':' || p.prosecdef::text || ':'
            || array_to_string(p.proconfig, ',') || ':'
            || (SELECT string_agg(a.attname, ',') FROM pg_catalog.pg_attribute a
                 WHERE a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr))
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_proc p ON p.oid = t.tgfoid
      WHERE t.tgrelid = 'vendite.attivita_fatturabili'::regclass
        AND t.tgfoid = 'vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura()'::regprocedure
        AND NOT t.tgisinternal),
    'trg_attivita_fatturabili_z10_note_alla_riga_fattura_ins_upd:21:true:search_path=pg_catalog, public, pg_temp:fattura_riga_id',
    '2) la copia: z10, AFTER INSERT OR UPDATE OF fattura_riga_id per riga, SECURITY DEFINER col search_path fissato');

-- ============================================================
-- 3) La copia
-- ============================================================
SELECT is(
    (SELECT af_id FROM _fatt)::text || '|' || pg_temp.note_della_riga(),
    (SELECT af_id FROM _af)::text || '|BEFORE|prima, da stampare|true,AFTER|dopo, interna|false',
    '3) le note dell''attivita'' sulla riga a cui si lega, ognuna una volta sola, col flag di stampa e la posizione');

-- ============================================================
-- 4-9) Il guard
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(pg_temp.nota_fattura((SELECT fattura_riga_id FROM _fatt), 'scritta a mano')),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '4) una nota di riga scritta a mano');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        format($$SELECT set_config('zeroerp.note_fattura_riga', %L, true); %s$$,
               (SELECT fattura_riga_id FROM _fatt)::text,
               pg_temp.nota_fattura((SELECT fattura_riga_id FROM _fatt), 'dalla sola GUC'))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '5) la sola GUC della porta, accesa dall''app, non apre');

DO $gucvuota$ BEGIN PERFORM set_config('zeroerp.note_fattura_riga', '', true); END $gucvuota$;

SELECT lives_ok(
    pg_temp.nota_fattura(NULL, 'nota di testata'),
    '6) una nota di testata sulla fattura in bozza si scrive');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$UPDATE vendite.note SET anchor_tipo = 'RIGA', target_riga_id = %s, posizione = 'AFTER'
           WHERE target_tipo = 'FATTURA' AND target_id = %s AND testo = 'nota di testata'$$,
        (SELECT fattura_riga_id FROM _fatt), (SELECT fattura_id FROM _fatt))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '7) ...ma non diventa di riga');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$UPDATE vendite.note SET testo = 'cambiata' WHERE target_tipo = 'FATTURA' AND target_riga_id = %s$$,
        (SELECT fattura_riga_id FROM _fatt))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '8) una nota copiata non si cambia a mano');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$DELETE FROM vendite.note WHERE target_tipo = 'FATTURA' AND target_riga_id = %s$$,
        (SELECT fattura_riga_id FROM _fatt))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '9) ...e non si toglie');

SELECT * FROM finish();
ROLLBACK;
