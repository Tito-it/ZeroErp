-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- indirizzi_dettaglio.indirizzo_normalizzato ha UNA formula: quella di
-- anagrafiche.fn_build_indirizzo_normalizzato, scritta sulla riga dal normalize.
-- Il controllo dei doppioni (script.fn_check_indirizzo_duplicato) cerca la
-- stringa di fn_build dentro quella salvata: se le due formule divergono, un
-- indirizzo non trova il suo doppione.
-- Brief: brief-db-revisione-anagrafiche (§37, la formula unica).
--
-- Elenco test (plan 5):
--   0) PRECONDIZIONE: una via viva che si risolve, e l'indirizzo col piano creato
--   1) * la stringa sulla riga e' quella di fn_build, col piano
--   2) * il controllo dei doppioni trova l'indirizzo col piano, uguale
--   3) il controllo dei doppioni trova l'indirizzo senza piano (controllo)
--   4) cambiato il piano, la stringa sulla riga lo segue (la scrive il normalize)
--   (* = rosso prima della correzione: la colonna generata scriveva il piano
--    «P3», fn_build «Piano 3»)
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli
--   (il COMMIT non arriva mai, si chiude in ROLLBACK).
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come l'applicazione, non come owner.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(5);

CREATE TEMP TABLE tmp_ctx (
    stradario_id  integer,
    con_piano_id  bigint,
    senza_piano_id bigint
);

-- Una via viva che si risolve nello stradario completo: senza, fn_build non
-- scrive la via e il normalize non ha niente da comporre.
INSERT INTO tmp_ctx (stradario_id)
SELECT s.id
  FROM config.stradario s
 WHERE s.obsoleto_dal IS NULL
   AND EXISTS (SELECT 1 FROM script.vw_indirizzo_completo v WHERE v.id_stradario = s.id)
 ORDER BY s.id
 LIMIT 1;

UPDATE tmp_ctx SET
    con_piano_id = anagrafiche.fn_get_or_create_indirizzo_dettaglio(
        p_stradario_id      => stradario_id,
        p_civico            => 99997,
        p_estensione_civico => 'b',
        p_palazzina         => 'a',
        p_scala             => '2',
        p_piano             => '3',
        p_interno           => 'pgtap-fu'),
    senza_piano_id = anagrafiche.fn_get_or_create_indirizzo_dettaglio(
        p_stradario_id      => stradario_id,
        p_civico            => 99997,
        p_interno           => 'pgtap-fu');

-- 0) precondizione
SELECT ok(
    (SELECT stradario_id IS NOT NULL AND con_piano_id IS NOT NULL AND senza_piano_id IS NOT NULL
       AND con_piano_id <> senza_piano_id FROM tmp_ctx),
    '0. Precondizione: via viva risolta, due indirizzi creati (col piano e senza)');

-- 1) una formula sola
SELECT is(
    (SELECT d.indirizzo_normalizzato FROM anagrafiche.indirizzi_dettaglio d
      WHERE d.id = (SELECT con_piano_id FROM tmp_ctx)),
    (SELECT (anagrafiche.fn_build_indirizzo_normalizzato(
                t.stradario_id, 99997, 'b', 'a', '2', '3', 'pgtap-fu')).o_indirizzo_normalizzato
       FROM tmp_ctx t),
    '1. La stringa sulla riga col piano e'' quella di fn_build_indirizzo_normalizzato');

-- 2) il doppione col piano si trova
SELECT is(
    (SELECT r.exact_match
       FROM tmp_ctx t
      CROSS JOIN LATERAL script.fn_check_indirizzo_duplicato(
                p_stradario_id      => t.stradario_id,
                p_civico            => 99997,
                p_estensione_civico => 'b',
                p_palazzina         => 'a',
                p_scala             => '2',
                p_piano             => '3',
                p_interno           => 'pgtap-fu') r
      WHERE r.indirizzo_dettaglio_id = t.con_piano_id),
    true,
    '2. fn_check_indirizzo_duplicato trova uguale l''indirizzo col piano');

-- 3) controllo: senza piano si trovava gia'
SELECT is(
    (SELECT r.exact_match
       FROM tmp_ctx t
      CROSS JOIN LATERAL script.fn_check_indirizzo_duplicato(
                p_stradario_id => t.stradario_id,
                p_civico       => 99997,
                p_interno      => 'pgtap-fu') r
      WHERE r.indirizzo_dettaglio_id = t.senza_piano_id),
    true,
    '3. fn_check_indirizzo_duplicato trova uguale l''indirizzo senza piano');

-- 4) la stringa segue il piano: la scrive il normalize a ogni scrittura
UPDATE anagrafiche.indirizzi_dettaglio
   SET piano = '4'
 WHERE id = (SELECT con_piano_id FROM tmp_ctx);

SELECT is(
    (SELECT d.indirizzo_normalizzato FROM anagrafiche.indirizzi_dettaglio d
      WHERE d.id = (SELECT con_piano_id FROM tmp_ctx)),
    (SELECT (anagrafiche.fn_build_indirizzo_normalizzato(
                t.stradario_id, 99997, 'b', 'a', '2', '4', 'pgtap-fu')).o_indirizzo_normalizzato
       FROM tmp_ctx t),
    '4. Cambiato il piano, la stringa sulla riga e'' quella di fn_build col piano nuovo');

SELECT * FROM finish();
ROLLBACK;
