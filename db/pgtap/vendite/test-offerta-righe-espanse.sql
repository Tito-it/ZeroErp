-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- rev 2026-10-28 (brief-modello-documento-vendita §16, giro 12): la versione nasce in bozza (senza
--   stato), prende la riga e si attiva dal verbo (dbops.fn_pgtap_porta_a_stato).
--
-- Test: core fn_espandi_listino_versione + fn_offerta_righe_espanse
--       + regressione fn_contratto_righe_preview (rifattorizzata sul core).
--       Migrations: 20260604-02..04 (db-brief-offerta-righe-espanse).
--
-- Indice test (1..9):
--   Struttura:
--   1) fn_espandi_listino_versione presente
--   2) fn_offerta_righe_espanse presente
--   3) fn_offerta_righe_espanse: output ordine-ready include iva_id
--   4) fn_offerta_righe_espanse: output include componenti (jsonb)
--   5) fn_contratto_righe_preview ancora presente (regressione)
--   Core (fixture listino, articolo standalone, prezzo 100):
--   6) variazione PERCENTUALE 10 -> prezzo_da_listino = 110
--   7) variazione VALORE_FISSO 5 -> prezzo_da_listino = 105
--   8) nessuna variazione -> prezzo_da_listino = 100
--   Comportamentale offerta (rev 2026-12-29: costruita, prima la prima offerta trovata):
--   9) l'articolo escluso dall'offerta esce dalle righe espanse, l'altro resta
--   Core, la riga di listino del prezzo (brief-db-provenienza-prezzo-segue-il-prezzo §8.16):
--  10) la riga semplice cita la sua riga di listino
--
-- rev 2026-11-21 (giro 5 della provenienza del prezzo): la fixture si costruisce il
--   suo mondo. Prendeva «il primo listino attivo» e «il primo articolo» del
--   database: sullo scratch vuoto non c'erano, e 6-8 erano rossi (NULL) per i dati,
--   non per il codice che provano. Ora listino, versione e articolo li fanno le
--   fixture comuni (dbops.fn_pgtap_crea_listino in bozza, fn_pgtap_crea_articolo).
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
-- Setup fixture: listino + versione + 1 riga standalone prezzo 100
-- ============================================================
CREATE TEMP TABLE tmp_ole_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('offerta righe espanse');

CREATE TEMP TABLE tmp_ole_lis AS
SELECT * FROM dbops.fn_pgtap_crea_listino(
    (SELECT utility_id FROM tmp_ole_mondo),
    'offerta righe espanse', p_in_bozza => true);

CREATE TEMP TABLE tmp_ole_ver AS
SELECT listino_versione_id AS id FROM tmp_ole_lis;

CREATE TEMP TABLE tmp_ole_art AS
SELECT dbops.fn_pgtap_crea_articolo(
           ('PGT-OLE-' || substr(md5(clock_timestamp()::text), 1, 10))::varchar, false,
           p_listino_tipologia_id => (SELECT tipologia_id FROM tmp_ole_lis)) AS id;

-- Il secondo articolo a listino e' quello che l'offerta esclude (test 9).
CREATE TEMP TABLE tmp_ole_escluso AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-OLE-ESCLUSO', false,
           p_listino_tipologia_id => (SELECT tipologia_id FROM tmp_ole_lis)) AS id;

SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
    (SELECT id FROM tmp_ole_ver),
    ARRAY[(SELECT id FROM tmp_ole_art), (SELECT id FROM tmp_ole_escluso)], 100);

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', v.id, 'ATTIVA')
  FROM tmp_ole_ver v;

-- ============================================================
SELECT plan(10);
-- ============================================================

-- 1) core presente
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'vendite' AND p.proname = 'fn_espandi_listino_versione'),
    '1) fn_espandi_listino_versione presente'
);

-- 2) fn offerta presente
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'vendite' AND p.proname = 'fn_offerta_righe_espanse'),
    '2) fn_offerta_righe_espanse presente'
);

-- 3) output ordine-ready: iva_id
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'vendite' AND p.proname = 'fn_offerta_righe_espanse'
               AND 'iva_id' = ANY(SELECT unnest(p.proargnames))),
    '3) fn_offerta_righe_espanse: output include iva_id (ordine-ready)'
);

-- 4) output include componenti
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'vendite' AND p.proname = 'fn_offerta_righe_espanse'
               AND 'componenti' = ANY(SELECT unnest(p.proargnames))),
    '4) fn_offerta_righe_espanse: output include componenti (jsonb)'
);

-- 5) regressione: preview contratti ancora presente
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'vendite' AND p.proname = 'fn_contratto_righe_preview'),
    '5) fn_contratto_righe_preview ancora presente (regressione)'
);

-- 6) core PERCENTUALE 10 -> 110
SELECT is(
    (SELECT prezzo_da_listino
       FROM vendite.fn_espandi_listino_versione(
                (SELECT id FROM tmp_ole_ver), 'PERCENTUALE', 10)
      WHERE articolo_id = (SELECT id FROM tmp_ole_art)),
    110.00::numeric,
    '6) core: variazione PERCENTUALE 10% su prezzo 100 -> 110'
);

-- 7) core VALORE_FISSO 5 -> 105
SELECT is(
    (SELECT prezzo_da_listino
       FROM vendite.fn_espandi_listino_versione(
                (SELECT id FROM tmp_ole_ver), 'VALORE_FISSO', 5)
      WHERE articolo_id = (SELECT id FROM tmp_ole_art)),
    105.00::numeric,
    '7) core: variazione VALORE_FISSO +5 su prezzo 100 -> 105'
);

-- 8) core nessuna variazione -> 100
SELECT is(
    (SELECT prezzo_da_listino
       FROM vendite.fn_espandi_listino_versione(
                (SELECT id FROM tmp_ole_ver), NULL, 0)
      WHERE articolo_id = (SELECT id FROM tmp_ole_art)),
    100.00::numeric,
    '8) core: nessuna variazione -> prezzo invariato 100'
);

-- 9) l'articolo escluso dall'offerta non esce fra le righe espanse, l'altro si'
CREATE TEMP TABLE tmp_ole_off AS
SELECT o.offerta_id
  FROM tmp_ole_mondo m, tmp_ole_lis l,
       dbops.fn_pgtap_crea_offerta('offerta righe espanse', 'BOZZA', m.billing_account_id, l.listino_id) o;
CREATE FUNCTION pg_temp.espanse() RETURNS text LANGUAGE sql AS $f$
    SELECT coalesce(string_agg(CASE e.articolo_id WHEN (SELECT id FROM tmp_ole_art) THEN 'RESTA'
                                                  WHEN (SELECT id FROM tmp_ole_escluso) THEN 'ESCLUSO' END
                               || ' ' || e.origine, ', ' ORDER BY e.articolo_codice), '-')
      FROM vendite.fn_offerta_righe_espanse((SELECT offerta_id FROM tmp_ole_off)) e
     WHERE e.articolo_id IN ((SELECT id FROM tmp_ole_art), (SELECT id FROM tmp_ole_escluso))
$f$;
CREATE TEMP TABLE tmp_ole_prima AS SELECT pg_temp.espanse() AS righe;
INSERT INTO vendite.offerte_commerciali_eccezioni (offerta_id, articolo_id, tipo_eccezione)
SELECT o.offerta_id, e.id, 'ESCLUSIONE' FROM tmp_ole_off o, tmp_ole_escluso e;

SELECT is(
    (SELECT array_length(string_to_array(righe, ', '), 1) FROM tmp_ole_prima) || ' -> ' || pg_temp.espanse(),
    '2 -> RESTA DA_LISTINO',
    '9) fn_offerta_righe_espanse: l''articolo escluso esce dalle righe, l''altro resta'
);

-- 10) la riga semplice cita la sua riga di listino
SELECT is(
    (SELECT e.listino_riga_id
       FROM vendite.fn_espandi_listino_versione((SELECT id FROM tmp_ole_ver), NULL, 0) e
      WHERE e.articolo_id = (SELECT id FROM tmp_ole_art)),
    (SELECT lr.id FROM vendite.listini_righe lr
      WHERE lr.listino_versione_id = (SELECT id FROM tmp_ole_ver)
        AND lr.articolo_id = (SELECT id FROM tmp_ole_art)),
    '10) core: la riga semplice cita la sua riga di listino (listino_riga_id)'
);

SELECT * FROM finish();
ROLLBACK;
