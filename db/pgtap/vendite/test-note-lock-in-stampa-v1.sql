-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: fuori bozza (e sulla fattura congelata) le note da stampare sono ferme,
--   quelle interne no, e una nota interna non diventa da stampare.
--   La condizione dei lucchetti: script.fn_doc_lock_condizione_vale, l'argomento
--   [7] della grammatica (script.fn_doc_lock_regola) letto da
--   vendite.trgfn_doc_righe_lock_fuori_bozza, l'argomento [2] di
--   vendite.trgfn_fattura_satellite_guard_congelamento; i sette montaggi.
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2
--   (D-RD-16, D-RD-27; §11.2 K-2). ChangeSet 20261208-24 … -28.
--
-- Elenco test (plan 20):
--   1) ⭐ PRESIDIO: le sei partizioni delle note dei documenti col lucchetto
--      montano il lucchetto fuori bozza, a05, con la testata in target_id, il
--      codice E_NOTA_DOC_NON_BOZZA e la condizione in_stampa
--   2) ⭐ PRESIDIO: le note della fattura montano il guard di congelamento, a03,
--      con E_FATTURA_NOTA_CONGELATA e la condizione in_stampa
--   3) la grammatica legge la condizione dall'ottavo argomento
--   4) nove argomenti sono un montaggio sbagliato
--   5) la condizione vale se la colonna e' vera prima o dopo, e senza colonna
--      vale sempre
--   6) il messaggio di E_NOTA_DOC_NON_BOZZA chiede tre valori, quanti il
--      lucchetto ne passa
--   7) in bozza una nota da stampare si scrive
--   8) ⭐ fuori bozza una nota da stampare non si aggiunge: E_NOTA_DOC_NON_BOZZA
--   9) fuori bozza una nota interna si aggiunge
--  10) ...e si modifica
--  11) ⭐ ...ma non diventa da stampare: E_NOTA_DOC_NON_BOZZA
--  12) una nota da stampare non si modifica
--  13) ...non torna interna
--  14) ...e non si toglie
--  15) una nota interna si toglie
--  16) le note da stampare sono rimaste com'erano
--  17) ⭐ fattura congelata: una nota da stampare non si aggiunge,
--      E_FATTURA_NOTA_CONGELATA
--  18) una nota interna si aggiunge
--  19) ...ma non diventa da stampare: E_FATTURA_NOTA_CONGELATA
--  20) una nota da stampare scritta in bozza non si toglie
--
-- ⚠️ Non provato qui: le altre cinque partizioni una per una. Il corpo e' uno,
--   e il presidio 1 dice che lo montano tutte con gli stessi argomenti.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: il preventivo da dbops.fn_pgtap_crea_preventivo,
--   la fattura da dbops.fn_pgtap_crea_fattura, gli stati da
--   dbops.fn_pgtap_porta_a_stato. Si legge solo il seed degli stili di nota.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(20);

CREATE TEMP TABLE _stile AS
SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE';

-- Una nota di testata del documento, col suo flag di stampa.
CREATE OR REPLACE FUNCTION pg_temp.nota(p_tipo text, p_testata bigint, p_testo text, p_in_stampa boolean)
RETURNS text LANGUAGE sql AS $f$
    SELECT format($$INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, posizione, testo, in_stampa, id_stile)
                    VALUES (%L, %s, 'DOCUMENTO', 'HEADER', %L, %L, %s)$$,
                  p_tipo, p_testata, p_testo, p_in_stampa, (SELECT id FROM _stile));
$f$;

CREATE OR REPLACE FUNCTION pg_temp.id_nota(p_tipo text, p_testata bigint, p_testo text)
RETURNS bigint LANGUAGE sql AS $f$
    SELECT n.id FROM vendite.note n
     WHERE n.target_tipo = p_tipo AND n.target_id = p_testata AND n.testo = p_testo;
$f$;

-- ============================================================
-- 1-6) Montaggi, grammatica, condizione
-- ============================================================
SELECT is(
    (SELECT string_agg(t.tgrelid::regclass::text || ':' || t.tgname || ':'
                       || array_to_string(dbops.fn_trigger_argomenti(t.tgargs), '|')
                       || ':' || (t.tgtype & 31)::text,
                       ',' ORDER BY t.tgrelid::regclass::text)
       FROM pg_catalog.pg_trigger t
      WHERE t.tgfoid = 'vendite.trgfn_doc_righe_lock_fuori_bozza()'::regprocedure
        AND NOT t.tgisinternal
        AND t.tgrelid::regclass::text LIKE 'vendite.note%'),
    'vendite.note_contratto:trg_note_contratto_a05_doc_bozza_ins_upd_dlt:CONTRATTO|target_id|DRAFT|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31,'
    || 'vendite.note_ddt:trg_note_ddt_a05_doc_bozza_ins_upd_dlt:DDT_VENDITA|target_id|DRAFT|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31,'
    || 'vendite.note_offerte_commerciali:trg_note_offerte_commerciali_a05_doc_bozza_ins_upd_dlt:OFFERTA_COMMERCIALE|target_id|BOZZA|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31,'
    || 'vendite.note_ordini:trg_note_ordini_a05_doc_bozza_ins_upd_dlt:ORDINE_VENDITA|target_id|DRAFT|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31,'
    || 'vendite.note_preventivo:trg_note_preventivo_a05_doc_bozza_ins_upd_dlt:PREVENTIVO|target_id|DRAFT|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31,'
    || 'vendite.note_resi:trg_note_resi_a05_doc_bozza_ins_upd_dlt:RESO_VENDITA|target_id|DRAFT|TESTATA|||E_NOTA_DOC_NON_BOZZA|in_stampa:31',
    '1) le sei note dei documenti: lucchetto fuori bozza in a05, BEFORE INSERT/UPDATE/DELETE per riga, condizione in_stampa');

SELECT is(
    (SELECT string_agg(t.tgname || ':' || array_to_string(dbops.fn_trigger_argomenti(t.tgargs), '|')
                       || ':' || (t.tgtype & 31)::text, ',')
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'vendite.note_fatture'::regclass
        AND t.tgfoid = 'vendite.trgfn_fattura_satellite_guard_congelamento()'::regprocedure
        AND NOT t.tgisinternal),
    'trg_note_fatture_a03_guard_congelamento_ins_upd_dlt:target_id|E_FATTURA_NOTA_CONGELATA|in_stampa:31',
    '2) le note della fattura: guard di congelamento in a03, condizione in_stampa');

SELECT is(
    (SELECT r ->> 'condizione' || '|' || COALESCE(r ->> 'errore', 'ok')
       FROM script.fn_doc_lock_regola('RIGHE',
              ARRAY['PREVENTIVO', 'target_id', 'DRAFT', 'TESTATA', '', '', 'E_NOTA_DOC_NON_BOZZA', 'in_stampa']) AS r),
    'in_stampa|ok',
    '3) la grammatica legge la condizione dall''ottavo argomento');

SELECT isnt(
    script.fn_doc_lock_regola('RIGHE',
        ARRAY['PREVENTIVO', 'target_id', 'DRAFT', 'TESTATA', '', '', 'E_NOTA_DOC_NON_BOZZA', 'in_stampa', 'x']) ->> 'errore',
    NULL,
    '4) nove argomenti: montaggio sbagliato');

SELECT is(
    ARRAY[script.fn_doc_lock_condizione_vale(NULL, '{"c": false}', '{"c": false}'),
          script.fn_doc_lock_condizione_vale('c', '{"c": false}', '{"c": false}'),
          script.fn_doc_lock_condizione_vale('c', NULL, '{"c": true}'),
          script.fn_doc_lock_condizione_vale('c', '{"c": true}', '{"c": false}'),
          script.fn_doc_lock_condizione_vale('c', NULL, '{"c": false}')],
    ARRAY[true, false, true, true, false],
    '5) la condizione: senza colonna sempre; vera prima o dopo; falsa prima e dopo no');

SELECT is(
    (SELECT (length(me.messaggio) - length(replace(me.messaggio, '%s', ''))) / 2
       FROM config.messaggi_errore me
      WHERE me.codice = 'E_NOTA_DOC_NON_BOZZA' AND me.lingua = 'it'),
    3,
    '6) E_NOTA_DOC_NON_BOZZA chiede tre valori: etichetta, stato, verbo');

-- ============================================================
-- 7-16) Il preventivo
-- ============================================================
CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP note in stampa', 'DRAFT') p;

SELECT lives_ok(
    pg_temp.nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P stampa', true),
    '7) in bozza una nota da stampare si scrive');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.preventivi', (SELECT preventivo_id FROM _prev), 'ANNULLATO');

SELECT is(
    dbops.fn_pgtap_codice_errore(pg_temp.nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P stampa 2', true)),
    'E_NOTA_DOC_NON_BOZZA',
    '8) fuori bozza una nota da stampare non si aggiunge');

SELECT lives_ok(
    pg_temp.nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P interna', false),
    '9) fuori bozza una nota interna si aggiunge');

SELECT lives_ok(
    format($$UPDATE vendite.note SET testo = 'P interna bis' WHERE id = %s$$,
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P interna')),
    '10) ...e si modifica');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('UPDATE vendite.note SET in_stampa = true WHERE id = %s',
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P interna bis'))),
    'E_NOTA_DOC_NON_BOZZA',
    '11) ...ma non diventa da stampare');

SELECT is(
    dbops.fn_pgtap_codice_errore(format($$UPDATE vendite.note SET testo = 'P stampa cambiata' WHERE id = %s$$,
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P stampa'))),
    'E_NOTA_DOC_NON_BOZZA',
    '12) una nota da stampare non si modifica');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('UPDATE vendite.note SET in_stampa = false WHERE id = %s',
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P stampa'))),
    'E_NOTA_DOC_NON_BOZZA',
    '13) ...non torna interna');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('DELETE FROM vendite.note WHERE id = %s',
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P stampa'))),
    'E_NOTA_DOC_NON_BOZZA',
    '14) ...e non si toglie');

SELECT lives_ok(
    format('DELETE FROM vendite.note WHERE id = %s',
           pg_temp.id_nota('PREVENTIVO', (SELECT preventivo_id FROM _prev), 'P interna bis')),
    '15) una nota interna si toglie');

SELECT is(
    (SELECT string_agg(n.testo || ':' || n.in_stampa, ',' ORDER BY n.id)
       FROM vendite.note n
      WHERE n.target_tipo = 'PREVENTIVO' AND n.target_id = (SELECT preventivo_id FROM _prev)),
    'P stampa:true',
    '16) resta la sola nota da stampare, com''era');

-- ============================================================
-- 17-20) La fattura congelata
-- ============================================================
CREATE TEMP TABLE _fatt AS
SELECT f.fattura_id, f.auth_user_id
  FROM dbops.fn_pgtap_crea_fattura('pgTAP note in stampa') f;

DO $ctxf$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _fatt)); END $ctxf$;

SET CONSTRAINTS ALL IMMEDIATE;

-- In bozza la nota da stampare della fattura si scrive: e' la fixture del 20.
DO $nf$ BEGIN EXECUTE pg_temp.nota('FATTURA', (SELECT fattura_id FROM _fatt), 'F stampa', true); END $nf$;

-- Lo step DRAFT del lotto: senza indirizzi e intestazione congelati la fattura
-- non lascia la bozza.
SELECT vendite.fn_snapshot_indirizzi_fattura(f.fattura_id),
       vendite.fn_snapshot_intestazione_fattura(f.fattura_id)
  FROM _fatt f;

SELECT dbops.fn_pgtap_porta_a_stato('vendite.fatture', (SELECT fattura_id FROM _fatt), s.codice_interno)
  FROM config.stati_doc_fiscale s
 WHERE s.codice_interno = 'INVIATA' AND s.congela_fiscale;

SELECT is(
    dbops.fn_pgtap_codice_errore(pg_temp.nota('FATTURA', (SELECT fattura_id FROM _fatt), 'F stampa 2', true)),
    'E_FATTURA_NOTA_CONGELATA',
    '17) fattura congelata: una nota da stampare non si aggiunge');

SELECT lives_ok(
    pg_temp.nota('FATTURA', (SELECT fattura_id FROM _fatt), 'F interna', false),
    '18) una nota interna si aggiunge');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('UPDATE vendite.note SET in_stampa = true WHERE id = %s',
           pg_temp.id_nota('FATTURA', (SELECT fattura_id FROM _fatt), 'F interna'))),
    'E_FATTURA_NOTA_CONGELATA',
    '19) ...ma non diventa da stampare');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('DELETE FROM vendite.note WHERE id = %s',
           pg_temp.id_nota('FATTURA', (SELECT fattura_id FROM _fatt), 'F stampa'))),
    'E_FATTURA_NOTA_CONGELATA',
    '20) una nota da stampare scritta in bozza non si toglie');

SELECT * FROM finish();
ROLLBACK;
