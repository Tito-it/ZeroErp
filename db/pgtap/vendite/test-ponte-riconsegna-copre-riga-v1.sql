-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: l'ASSUNZIONE del ponte di ri-consegna — §23.3 di
--       brief-design-partita-merce-generalizzata.md
--
-- Elenco test (plan 2):
--   1) le due ri-consegne costruite (tutto il reso, una parte) hanno il loro
--      ponte, lungo quanto la riga della bolla
--   2) ⭐ L'INVARIANTE: nessun ponte copre MENO della quantita' della sua
--      riga di DDT
--
-- ── PERCHE' ESISTE ──────────────────────────────────────────────────────
--
--   `vw_partite_merce` marca `e_riconsegna` con un EXISTS: basta UN legame in
--   `resi_righe_riconsegne` perche' l'INTERA riga di DDT sia dichiarata
--   ri-consegna, e quindi esclusa dal conto (`differenza` NULL) — giusto,
--   perche' quei pezzi sono gia' contati sulla partita d'origine.
--
--   ⚠️ Regge finche' il ponte copre TUTTA la riga. Se un domani
--   `fn_genera_ddt_riconsegna` (o una riga costruita a mano) mettesse sullo
--   stesso rigo un po' di merce resa e un po' di merce NUOVA, la parte nuova
--   sparirebbe dal conto senza che nessuno se ne accorga: non a zero,
--   proprio esclusa.
--
--   Il §19.4 lo aveva dichiarato come assunzione, verificata sui 6 ponti
--   esistenti al 2026-08-17. ⭐ Ma una dichiarazione invecchia da sola e
--   nessuno se ne accorge; un invariante fallisce il giorno in cui
--   l'assunzione cade. E' la stessa scelta fatta per la soglia degli stati
--   in test-vw-situazione-merce-ordine-v1 (test 15).
--
-- ⚠️ NON e' un guard e non vuole diventarlo: il caso misto non e' vietato dal
--   modello, e' solo non gestito dal conto. Se comparira', la decisione
--   (vietarlo, oppure spezzare la riga, oppure contare per quantita' invece
--   che per riga) va presa allora — con il caso vero davanti.
--
-- rev 2026-12-29: le ri-consegne si costruiscono (guida pgTAP, «Il mondo si
--   costruisce»). Prima il file misurava i soli ponti gia' presenti, e su un
--   database vuoto non provava niente.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE. Senza, un fallimento a meta' lascia i dati di prova nel
--   database e rompe la corsa successiva, che vede un rosso non suo.
BEGIN;

-- ⚠️ 2. VINCOLI DIFFERITI. Scattano al COMMIT, e qui il COMMIT non arriva mai:
--   senza questa riga il file sarebbe verde per sottrazione.
SET CONSTRAINTS ALL IMMEDIATE;

-- ⚠️ 3. CONTESTO APPLICATIVO. Il ponte si legge attraverso `ddt`, che ha RLS.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(2);

-- Due resi per ri-consegna di 3 pezzi: il primo torna intero, del secondo 2 pezzi.
CREATE TEMP TABLE tmp_resi AS
SELECT 'TUTTO'::text AS caso, r.* FROM dbops.fn_pgtap_crea_reso('ponte, tutto il reso', NULL, 3, 'RESO_PER_RICONSEGNA') r;
INSERT INTO tmp_resi
SELECT 'PARTE', r.* FROM dbops.fn_pgtap_crea_reso('ponte, una parte', NULL, 3, 'RESO_PER_RICONSEGNA') r;

CREATE TEMP TABLE tmp_bolle AS
SELECT x.caso, d.* FROM tmp_resi x, dbops.fn_pgtap_crea_ddt_riconsegna(x.reso_id) d WHERE x.caso = 'TUTTO';
INSERT INTO tmp_bolle
SELECT x.caso, d.* FROM tmp_resi x,
       dbops.fn_pgtap_crea_ddt_riconsegna(x.reso_id, p_resi_riga_id => x.resi_riga_id, p_quantita => 2) d
 WHERE x.caso = 'PARTE';

-- I ponti visibili, con la quantita' coperta e quella della riga che li porta.
-- La grana e' la riga di DDT NUOVA (quella di ri-consegna): e' lei che
-- `e_riconsegna` esclude in blocco.
CREATE TEMP TABLE tmp_ponti AS
SELECT rc.ddt_riga_id            AS ddt_riga_nuova,
       SUM(rc.qta)               AS coperta,
       MIN(dr.quantita)          AS quantita_riga
  FROM vendite.resi_righe_riconsegne rc
  JOIN vendite.ddt_righe dr ON dr.id = rc.ddt_riga_id
  JOIN vendite.ddt d        ON d.id  = dr.ddt_id
 WHERE dr.attivo IS TRUE
 GROUP BY rc.ddt_riga_id;

-- ============================================================
-- 1) I due ponti costruiti ci sono, e coprono la loro riga
-- ============================================================
SELECT is(
  (SELECT string_agg(b.caso || ' ' || trim_scale(p.coperta) || ' su ' || trim_scale(p.quantita_riga), ', ' ORDER BY b.caso)
     FROM tmp_bolle b JOIN tmp_ponti p ON p.ddt_riga_nuova = b.ddt_riga_id),
  'PARTE 2 su 2, TUTTO 3 su 3',
  '1) il ponte di ogni ri-consegna e'' lungo quanto la riga della sua bolla'
);

-- ============================================================
-- 2) ⭐ L'INVARIANTE
--    Un ponte che copre MENO della riga significa merce nuova sullo stesso
--    rigo di merce ri-consegnata — e quella nuova sparisce dal conto.
-- ============================================================
SELECT is(
  (SELECT COUNT(*)::int FROM tmp_ponti WHERE coperta < quantita_riga),
  0,
  '2) ogni ponte copre TUTTA la sua riga di DDT: nessuna merce nuova sul rigo di una ri-consegna'
);

SELECT * FROM finish();
ROLLBACK;
