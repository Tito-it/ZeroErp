-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: vendite.fn_contratto_righe_preview — 4 nuove colonne output
--       Migration: 20260519-07
--       (quantita, qta_operativa, tipo_erogazione, fonte_quantita_attesa)
--
-- Indice test (1..8):
--   1) RETURNS TABLE contiene la colonna fonte_quantita_attesa
--   2) una riga per articolo, con la sua origine (DA_LISTINO, OVERRIDE, AGGIUNTA, AGGIUNTA)
--   3) DA_LISTINO senza eccezione: quantita e qta_operativa vuote
--   4) DA_LISTINO senza eccezione: tipo_erogazione e fonte vuoti
--   5) OVERRIDE UNA_TANTUM/FISSA: quantita, qta_operativa e fonte della riga
--   6) OVERRIDE: tipo_erogazione della riga
--   7) AGGIUNTA CONSUMO/MANUALE: erogazione e fonte, senza quantita'
--   8) AGGIUNTA UNA_TANTUM/MANUALE: erogazione e fonte, senza quantita'
--
-- rev 2026-12-29: listino, articoli e contratto si costruiscono; nessuno skip. Prima si
--   pescava una tipologia dal primo listino attivo: senza listini il file era rosso.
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

-- ============================================================
-- Setup fixture
-- ============================================================

-- rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»).
--   Il cliente e il listino nascono sulla utility BASE del seed: la tipologia che il builder
--   del listino sceglie per lei ammette UNA_TANTUM/FISSA, l'erogazione della riga OVERRIDE.
CREATE TEMP TABLE tmp_prv_cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba(
    'preview nuovi campi',
    (SELECT u.id FROM config.utilities u WHERE u.codice = 'BASE'));

-- La versione del builder nasce in bozza: le righe si scrivono li', poi si attiva.
CREATE TEMP TABLE tmp_prv_lis AS
SELECT * FROM dbops.fn_pgtap_crea_listino(
    (SELECT utility_id FROM tmp_prv_cli), 'preview nuovi campi',
    script.fn_data_operativa() - 30, NULL, p_in_bozza => true);

-- Quattro articoli semplici. 1 e 2 stanno nel listino; 3 e 4 sono AGGIUNTE, senza tipologia:
--   decide la natura di vendita, e la 3 e' di una natura che ammette CONSUMO/MANUALE.
CREATE TEMP TABLE tmp_prv_arts AS
SELECT v.seq,
       dbops.fn_pgtap_crea_articolo('PGT-PRV-NC-' || v.seq, false,
           p_natura_vendita_id => CASE WHEN v.seq = 3 THEN
               (SELECT ne.natura_vendita_id FROM config.nature_vendita_erogazioni ne
                 WHERE ne.tipo_erogazione = 'CONSUMO' AND ne.fonte_quantita_attesa = 'MANUALE'
                 ORDER BY ne.natura_vendita_id LIMIT 1) END) AS articolo_id
  FROM generate_series(1, 4) AS v(seq);

SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           l.listino_versione_id,
           (SELECT array_agg(a.articolo_id) FROM tmp_prv_arts a WHERE a.seq IN (1, 2)))
  FROM tmp_prv_lis l;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', l.listino_versione_id, 'ATTIVA')
  FROM tmp_prv_lis l;

CREATE TEMP TABLE tmp_prv_contratto AS
SELECT d.contratto_id AS id
  FROM tmp_prv_cli c, tmp_prv_lis l,
       dbops.fn_pgtap_crea_contratto('preview nuovi campi', 'DRAFT', c.billing_account_id,
                                     p_listino_id => l.listino_id) d;

-- Le tre eccezioni. Solo la fonte FISSA porta la quantita'; con la MANUALE arriva a valle e la
--   riga nasce senza (chk_*_quantita_per_fonte).
INSERT INTO vendite.contratti_righe (
    contratto_id, articolo_id, tipo_eccezione, prezzo_unitario,
    tipo_erogazione, fonte_quantita_attesa, qta_operativa, uom_operativa_id)
SELECT c.id, a.articolo_id, v.tipo::vendite.tipo_eccezione_contratto, v.prezzo,
       v.erogazione, v.fonte, v.qta, catalogo.fn_get_uom_base(a.articolo_id)
  FROM tmp_prv_contratto c,
       (VALUES (2, 'OVERRIDE',  80, 'UNA_TANTUM', 'FISSA',   3),
               (3, 'AGGIUNTA',  50, 'CONSUMO',    'MANUALE', NULL),
               (4, 'AGGIUNTA', 100, 'UNA_TANTUM', 'MANUALE', NULL))
           AS v(seq, tipo, prezzo, erogazione, fonte, qta)
  JOIN tmp_prv_arts a ON a.seq = v.seq;

-- Cattura i risultati della preview per i test comportamentali.
CREATE TEMP TABLE tmp_prv_rows AS
SELECT *
  FROM vendite.fn_contratto_righe_preview(
      (SELECT id FROM tmp_prv_contratto LIMIT 1)
  );

-- ============================================================
SELECT plan(8);
-- ============================================================

-- ============================================================
-- 1) Struttura: la migrazione 07 ha aggiunto fonte_quantita_attesa al RETURNS TABLE
-- ============================================================
SELECT ok(
    EXISTS(
        SELECT 1
          FROM pg_catalog.pg_proc p
          JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname = 'vendite'
           AND p.proname = 'fn_contratto_righe_preview'
           AND pg_get_function_result(p.oid) LIKE '%fonte_quantita_attesa%'
    ),
    '1) RETURNS TABLE contiene fonte_quantita_attesa (migration 20260519-07)'
);

-- La riga della preview di un articolo: origine|quantita|qta_operativa|erogazione|fonte.
--   Una riga sola per articolo: due farebbero fallire la funzione, nessuna darebbe NULL.
CREATE FUNCTION pg_temp.riga(p_seq int) RETURNS text LANGUAGE plpgsql AS $f$
DECLARE v text;
BEGIN
    SELECT concat_ws('|', pr.origine,
                     coalesce(trim_scale(pr.quantita)::text, '-'),
                     coalesce(trim_scale(pr.qta_operativa)::text, '-'),
                     coalesce(pr.tipo_erogazione, '-'), coalesce(pr.fonte_quantita_attesa, '-'))
      INTO STRICT v
      FROM tmp_prv_rows pr
      JOIN tmp_prv_arts a ON a.articolo_id = pr.articolo_id
     WHERE a.seq = p_seq;
    RETURN v;
END $f$;

-- ============================================================
-- 2) La preview porta i quattro articoli, ognuno con la sua origine
-- ============================================================
SELECT is(
    (SELECT string_agg(a.seq || ':' || pr.origine, ' ' ORDER BY a.seq)
       FROM tmp_prv_rows pr JOIN tmp_prv_arts a ON a.articolo_id = pr.articolo_id),
    '1:DA_LISTINO 2:OVERRIDE 3:AGGIUNTA 4:AGGIUNTA',
    '2) una riga per articolo, con la sua origine'
);

-- ============================================================
-- 3-4) DA_LISTINO, nessuna eccezione: i campi della riga di contratto sono vuoti
-- ============================================================
SELECT is(split_part(pg_temp.riga(1), '|', 2) || split_part(pg_temp.riga(1), '|', 3), '--',
    '3) DA_LISTINO: quantita e qta_operativa vuote');
SELECT is(split_part(pg_temp.riga(1), '|', 4) || split_part(pg_temp.riga(1), '|', 5), '--',
    '4) DA_LISTINO: tipo_erogazione e fonte vuoti');

-- ============================================================
-- 5-6) OVERRIDE: i valori della riga di contratto
-- ============================================================
SELECT is(split_part(pg_temp.riga(2), '|', 2) || '|' || split_part(pg_temp.riga(2), '|', 3)
              || '|' || split_part(pg_temp.riga(2), '|', 5), '3|3|FISSA',
    '5) OVERRIDE: quantita 3, qta_operativa 3, fonte FISSA');
SELECT is(split_part(pg_temp.riga(2), '|', 4), 'UNA_TANTUM',
    '6) OVERRIDE: tipo_erogazione UNA_TANTUM');

-- ============================================================
-- 7-8) AGGIUNTA con la fonte MANUALE: erogazione e fonte arrivano, la quantita' no
-- ============================================================
SELECT is(pg_temp.riga(3), 'AGGIUNTA|-|-|CONSUMO|MANUALE',
    '7) AGGIUNTA CONSUMO/MANUALE: fonte ed erogazione, senza quantita''');
SELECT is(pg_temp.riga(4), 'AGGIUNTA|-|-|UNA_TANTUM|MANUALE',
    '8) AGGIUNTA UNA_TANTUM/MANUALE: fonte ed erogazione, senza quantita''');

-- ============================================================
SELECT * FROM finish();
ROLLBACK;
