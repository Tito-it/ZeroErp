-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le note che un documento di vendita stampa, in ordine stabile.
--   vendite.fn_note_da_stampare (SECURITY INVOKER), letta dal builder della
--   stampa. Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2,
--   lotto D (Q-LD-1 … Q-LD-4). ChangeSet 20261208-58, 20261210-27 (la colonna
--   target_kit_key; le note della testa di un kit le prova
--   vendite/test-righe-catena-kit-v1).
--
-- Elenco test (plan 10):
--   1) ⭐ PRESIDIO: INVOKER e VOLATILE (il guard scrive il log)
--   2) un documento senza note: nessuna riga
--   3) ⭐ l'ordine del risultato: testata (HEADER, SEZIONE, FOOTER) prima delle
--      righe; per riga BEFORE poi AFTER, e dentro la posizione seq
--   4) una nota con in_stampa = false non esce
--   5) il risultato non porta un numero d'ordine (ordine_stampa tolto il
--      2026-12-09: non era l'ordine della carta); escono sette note
--   6) una nota con solo testo_md esce col Markdown, in_markdown e lo stile
--   7) una nota con testo esce col testo semplice, in_markdown falso
--   8) id nullo: E_VENDITE_CHIAMATA_NON_VALIDA
--   9) id non positivo: E_VENDITE_CHIAMATA_NON_VALIDA
--  10) ⭐ un tipo che non ha note di vendita: E_VENDITE_CHIAMATA_NON_VALIDA
--      (una lista vuota nasconderebbe il chiamante rotto)
--
-- ⛔ LA FIXTURE SI COSTRUISCE: il preventivo da dbops.fn_pgtap_crea_preventivo,
--   l'articolo da dbops.fn_pgtap_crea_articolo. Si legge solo il seed degli stili
--   di nota e delle aliquote.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-NDS-MERCE', false) AS articolo_id;

CREATE TEMP TABLE _iva AS
SELECT i.id AS iva_id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1;

CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP note da stampare', 'DRAFT') p;

-- Due righe: la prima nasce prima, e ha l'id piu' basso.
INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
SELECT p.preventivo_id, a.articolo_id, 'riga 1', 10.00, 1, i.iva_id FROM _prev p, _art a, _iva i;
INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
SELECT p.preventivo_id, a.articolo_id, 'riga 2', 10.00, 1, i.iva_id FROM _prev p, _art a, _iva i;

CREATE TEMP TABLE _riga AS
SELECT pr.descrizione AS tag, pr.id
  FROM _prev p JOIN vendite.preventivi_righe pr ON pr.preventivo_id = p.preventivo_id;

CREATE OR REPLACE FUNCTION pg_temp.riga(p_tag text) RETURNS bigint LANGUAGE sql AS $f$
    SELECT id FROM _riga WHERE tag = p_tag;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.stile(p_codice text) RETURNS bigint LANGUAGE sql AS $f$
    SELECT s.id FROM config.note_stili s WHERE s.codice_interno = p_codice;
$f$;

-- ============================================================
-- 1-2) La funzione, e il documento senza note
-- ============================================================
SELECT is(
    (SELECT p.prosecdef::text || '|' || p.provolatile::text
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'vendite.fn_note_da_stampare(character varying, bigint)'::regprocedure),
    'false|v',
    '1) la funzione e'' INVOKER e VOLATILE');

SELECT is(
    (SELECT count(*)::integer
       FROM vendite.fn_note_da_stampare('PREVENTIVO', (SELECT preventivo_id FROM _prev))),
    0,
    '2) un documento senza note: nessuna riga');

-- Le note, scritte in disordine: l'ordine lo deve dare la funzione.
INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq, testo, testo_md, in_stampa, id_stile)
SELECT 'PREVENTIVO', (SELECT preventivo_id FROM _prev), v.riga, v.anchor, v.pos, v.seq, v.testo, v.testo_md, v.in_stampa,
       pg_temp.stile(v.stile)
  FROM (VALUES
        (pg_temp.riga('riga 2'), 'RIGA',      'BEFORE',  10, 'r2 prima',     NULL,       true,  'NORMALE'),
        (NULL::bigint,           'DOCUMENTO', 'FOOTER',  10, 'piede',        NULL,       true,  'NORMALE'),
        (pg_temp.riga('riga 1'), 'RIGA',      'AFTER',   20, 'r1 dopo 20',   NULL,       true,  'NORMALE'),
        (NULL::bigint,           'DOCUMENTO', 'SEZIONE', 10, 'sezione',      NULL,       true,  'NORMALE'),
        (pg_temp.riga('riga 1'), 'RIGA',      'AFTER',    5, NULL,           '**r1 md**', true, 'GRASSETTO'),
        (NULL::bigint,           'DOCUMENTO', 'HEADER',  10, 'testa',        NULL,       true,  'AVVISO'),
        (NULL::bigint,           'DOCUMENTO', 'HEADER',   5, 'interna',      NULL,       false, 'NORMALE'),
        (pg_temp.riga('riga 1'), 'RIGA',      'BEFORE',  10, 'r1 prima',     NULL,       true,  'NORMALE')
       ) AS v(riga, anchor, pos, seq, testo, testo_md, in_stampa, stile);

-- n: l'ordine in cui la funzione restituisce le righe (WITH ORDINALITY).
CREATE TEMP TABLE _stampa AS
SELECT * FROM vendite.fn_note_da_stampare('PREVENTIVO', (SELECT preventivo_id FROM _prev))
       WITH ORDINALITY AS f(nota_id, target_riga_id, anchor_tipo, posizione, seq, testo, in_markdown, stile,
                               target_kit_key, n);

-- ============================================================
-- 3-7) Che cosa esce, e in che ordine
-- ============================================================
SELECT is(
    (SELECT string_agg(s.testo, ' | ' ORDER BY s.n) FROM _stampa s),
    'testa | sezione | piede | r1 prima | **r1 md** | r1 dopo 20 | r2 prima',
    '3) testata prima delle righe; HEADER, SEZIONE, FOOTER; BEFORE, AFTER; poi seq');

SELECT is(
    (SELECT count(*)::integer FROM _stampa s WHERE s.testo = 'interna'),
    0,
    '4) una nota con in_stampa = false non esce');

SELECT is(
    (SELECT (SELECT count(*) FROM _stampa)::text || '|'
            || (SELECT string_agg(a.attname, ',' ORDER BY a.attnum)
                  FROM pg_catalog.pg_proc p,
                       unnest(p.proargnames, p.proargmodes) WITH ORDINALITY AS a(attname, modo, attnum)
                 WHERE p.oid = 'vendite.fn_note_da_stampare(character varying, bigint)'::regprocedure
                   AND a.modo = 't')),
    '7|nota_id,target_riga_id,anchor_tipo,posizione,seq,testo,in_markdown,stile,target_kit_key',
    '5) sette note, e il risultato non porta un numero d''ordine');

SELECT is(
    (SELECT s.in_markdown::text || '|' || s.stile || '|' || s.anchor_tipo || '|' || s.posizione
            || '|' || (s.target_riga_id = pg_temp.riga('riga 1'))::text
       FROM _stampa s WHERE s.testo = '**r1 md**'),
    'true|GRASSETTO|RIGA|AFTER|true',
    '6) solo testo_md: esce il Markdown, con in_markdown e lo stile');

SELECT is(
    (SELECT s.in_markdown::text || '|' || s.stile || '|' || (s.target_riga_id IS NULL)::text
       FROM _stampa s WHERE s.testo = 'testa'),
    'false|AVVISO|true',
    '7) con testo: esce il testo semplice, in_markdown falso');

-- ============================================================
-- 8-10) Il guard
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT * FROM vendite.fn_note_da_stampare('PREVENTIVO', NULL)$$),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '8) id nullo: E_VENDITE_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT * FROM vendite.fn_note_da_stampare('PREVENTIVO', 0)$$),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '9) id non positivo: E_VENDITE_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$SELECT * FROM vendite.fn_note_da_stampare('PREVENTIVI', %s)$$,
        (SELECT preventivo_id FROM _prev))),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '10) un tipo che non ha note di vendita: E_VENDITE_CHIAMATA_NON_VALIDA');

SELECT * FROM finish();
ROLLBACK;
