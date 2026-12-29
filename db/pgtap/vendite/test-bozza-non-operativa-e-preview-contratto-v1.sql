-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- rev 2026-10-28 (brief-modello-documento-vendita §16, giro 12): le versioni di listino nascono senza stato (BOZZA); la PGTAP-MX-ATTIVA riceve la riga e poi si attiva dalla fixture dbops.fn_pgtap_porta_a_stato, non nasce piu' ATTIVA.
--
-- Test: Bug A (BOZZA non operativa) + Bug B (fn_contratto_righe_preview)
--       Migrations: 20260516-01..04
--
-- Indice test (1..8):
--   Struttura:
--   1)  Funzione fn_contratto_righe_preview presente
--   2)  RETURNS TABLE include colonna componenti (jsonb)
--
--   Bug A — resolver:
--   3)  Contratto con listino BOZZA-only: l'attivazione e' RIFIUTATA
--       (E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO). ⚠️ Rev 2026-10-07
--       (brief-db-offerta-emissione-ed-erogazione §C.1.2, decisione A-D2 di Tid):
--       fino a quel giorno il contratto si attivava con la versione NULL e qui si
--       provava che il resolver, poi, non usasse la BOZZA. Lo stato «ATTIVO su un
--       listino senza versione in vigore» non e' piu' costruibile: il Bug A e'
--       chiuso a monte, all'attivazione.
--   4)  Contratto ATTIVO con listino BOZZA+ATTIVA → freeze snapshot ATTIVA, resolver non raise
--
--   Bug A — guard AGGIUNTA:
--   5)  BOZZA presente nel listino → AGGIUNTA su contratto DRAFT non bloccata dal guard
--
--   Bug A — freeze trigger:
--   6)  Attivazione rifiutata con solo BOZZA → il contratto resta DRAFT, versione NULL
--       (la BOZZA non e' mai congelata)
--   7)  Attivazione con BOZZA+ATTIVA → listino_versione_id = id versione ATTIVA
--   ⚠️ Rev 2026-12-20: 4 e 7 su un contratto a PREZZI BLOCCATI. Dal 2026-12-17
--       (20261217-08, D-9 di brief-db-listino-versione-chiusa-dalle-date) il contratto
--       segue il listino e la versione resta vuota; la fissa solo chi blocca i prezzi.
--       Il caso del test (la BOZZA non e' operativa: si fissa la ATTIVA) c'e' solo li'.
--
--   Bug B — preview:
--   8)  fn_contratto_righe_preview con listino → almeno 1 riga restituita
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   cliente, articolo, listini, versioni e contratti nascono dai builder; prima si
--   copiava il primo listino del database, e da zero sei test su otto saltavano.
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

-- Il cliente e' nuovo (nessun contratto che si sovrapponga) e i listini sono della sua
--   utility e dell'azienda di chi agisce, come li vuole il guard del documento. La
--   utility e' BASE: la tipologia dei suoi listini ammette UNA_TANTUM, l'erogazione
--   della riga AGGIUNTA del test 5 (l'articolo prende la tipologia del listino).
CREATE TEMP TABLE tmp_bozza_cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba(
    'bozza non operativa',
    (SELECT u.id FROM config.utilities u WHERE u.codice = 'BASE'));

CREATE TEMP TABLE tmp_bozza_art AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-BOZZA-ART', false) AS id;

-- -------------------------------------------------------
-- Listino BOZZA-only: ha solo una versione BOZZA (test 3, 5 e 6)
-- -------------------------------------------------------
CREATE TEMP TABLE tmp_lst_bozza_only AS
SELECT l.listino_id AS id, l.listino_versione_id AS versione_id
  FROM tmp_bozza_cli c,
       dbops.fn_pgtap_crea_listino(c.utility_id, 'solo bozza', '2070-01-01'::date, NULL, p_in_bozza => true) l;

-- -------------------------------------------------------
-- Listino BOZZA+ATTIVA (test 4, 7 e 8): due versioni che coprono oggi, il giorno in cui
-- il trigger cerca la versione da fissare. Il vincolo di non sovrapposizione non guarda
-- la BOZZA.
-- -------------------------------------------------------
CREATE TEMP TABLE tmp_lst_mixed AS
SELECT l.listino_id AS id, l.listino_versione_id AS versione_bozza_id
  FROM tmp_bozza_cli c,
       dbops.fn_pgtap_crea_listino(c.utility_id, 'bozza e attiva', script.fn_data_operativa(), NULL, p_in_bozza => true) l;

CREATE TEMP TABLE tmp_ver_mixed_attiva AS
WITH ins AS (
    INSERT INTO vendite.listini_versioni(listino_id, codice_versione, valido_dal)
    SELECT id, 'PGTAP-MX-ATTIVA', script.fn_data_operativa()
      FROM tmp_lst_mixed
    RETURNING id
)
SELECT id FROM ins;

-- Tre prezzi diversi per lo stesso articolo, scritti finche' le versioni sono in bozza.
SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           (SELECT versione_id FROM tmp_lst_bozza_only), ARRAY[(SELECT id FROM tmp_bozza_art)], 55.00);
SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           (SELECT versione_bozza_id FROM tmp_lst_mixed), ARRAY[(SELECT id FROM tmp_bozza_art)], 99.99);
SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           (SELECT id FROM tmp_ver_mixed_attiva), ARRAY[(SELECT id FROM tmp_bozza_art)], 44.00);

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass, v.id, 'ATTIVA')
  FROM tmp_ver_mixed_attiva v;

-- -------------------------------------------------------
-- I tre contratti, in bozza, su anni che non si sovrappongono:
--   BO  listino BOZZA-only: la sua attivazione e' il test 3, che la vede rifiutata;
--   MX  listino BOZZA+ATTIVA, a prezzi bloccati, l'unico che fissa la versione
--       all'attivazione (20261217-08);
--   GA  listino BOZZA-only, riceve la riga AGGIUNTA del test 5.
-- -------------------------------------------------------
CREATE TEMP TABLE tmp_cnt AS
SELECT 'BO'::text AS caso, k.contratto_id AS id
  FROM tmp_bozza_cli c, tmp_lst_bozza_only l,
       dbops.fn_pgtap_crea_contratto('bozza BO', 'DRAFT', c.billing_account_id, NULL,
           '2070-01-01'::date, '2070-12-31'::date, NULL, l.id) k;
INSERT INTO tmp_cnt
SELECT 'MX', k.contratto_id
  FROM tmp_bozza_cli c, tmp_lst_mixed l,
       dbops.fn_pgtap_crea_contratto('bozza MX', 'DRAFT', c.billing_account_id, NULL,
           '2071-01-01'::date, '2071-12-31'::date, NULL, l.id) k;
INSERT INTO tmp_cnt
SELECT 'GA', k.contratto_id
  FROM tmp_bozza_cli c, tmp_lst_bozza_only l,
       dbops.fn_pgtap_crea_contratto('bozza GA', 'DRAFT', c.billing_account_id, NULL,
           '2072-01-01'::date, '2072-12-31'::date, NULL, l.id) k;

UPDATE vendite.contratti SET listino_versione_bloccata = true
 WHERE id = (SELECT id FROM tmp_cnt WHERE caso = 'MX');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, id, 'ATTIVO')
  FROM tmp_cnt WHERE caso = 'MX';

-- ============================================================
SELECT plan(8);
-- ============================================================

-- ============================================================
-- 1) fn_contratto_righe_preview presente
-- ============================================================
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname = 'vendite'
           AND p.proname = 'fn_contratto_righe_preview'
    ),
    '1) Funzione vendite.fn_contratto_righe_preview presente'
);

-- ============================================================
-- 2) RETURNS TABLE include colonna componenti
-- ============================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname = 'vendite'
           AND p.proname = 'fn_contratto_righe_preview'
           AND 'componenti' = ANY(SELECT unnest(p.proargnames))
    ),
    '2) RETURNS TABLE contiene colonna componenti'
);

-- ============================================================
-- 3) Contratto con listino BOZZA-only: l'attivazione e' rifiutata
--    (rev 2026-10-07, A-D2). Prima passava con la versione NULL.
--    rev 2026-10-27 (§11, debito del giro 8): dal verbo vendite.fn_cambia_stato_contratto,
--    con emetti_contratto concessa (senza, il rifiuto sarebbe il permesso e non il listino).
--    Stessa attesa: il rifiuto lo dà il guard di transizione, che il verbo attraversa.
-- ============================================================
SELECT dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'emetti_contratto');

SELECT throws_like(
    format(
        $q$SELECT * FROM vendite.fn_cambia_stato_contratto(%s, 'ATTIVO')$q$,
        (SELECT id FROM tmp_cnt WHERE caso = 'BO')),
    '%Impossibile attivare il contratto%',
    '3) Listino BOZZA-only: attivazione rifiutata (E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO)'
);

-- ============================================================
-- 4) Contratto ATTIVO con BOZZA+ATTIVA → freeze ha snapshot ATTIVA
--    listino_versione_id = id versione ATTIVA (non id versione BOZZA)
-- ============================================================
SELECT ok(
    (SELECT c.listino_versione_id = (SELECT id FROM tmp_ver_mixed_attiva LIMIT 1)
       FROM vendite.contratti c WHERE c.id = (SELECT id FROM tmp_cnt WHERE caso = 'MX')),
    '4) Freeze BOZZA+ATTIVA: snapshot = versione ATTIVA, non BOZZA'
);

-- ============================================================
-- 5) Guard AGGIUNTA con BOZZA presente → LIVES_OK
--    La BOZZA ha l'articolo nel listino ma non è operativa: AGGIUNTA ammessa
-- ============================================================
SELECT lives_ok(
    -- tipo_erogazione: obbligatoria su OVERRIDE/AGGIUNTA dal 2026-10-04 (brief-db-erogazione-obbligatoria-righe-fatturate).
    format(
        $$INSERT INTO vendite.contratti_righe(
            contratto_id, articolo_id, tipo_eccezione, prezzo_unitario, qta_operativa,
            tipo_erogazione)
          VALUES (%s, %L::uuid, 'AGGIUNTA', 111.00, 1.00, 'UNA_TANTUM')$$,
        (SELECT id FROM tmp_cnt WHERE caso = 'GA'),
        (SELECT id FROM tmp_bozza_art)
    ),
    '5) Guard AGGIUNTA non bloccata da BOZZA (BOZZA non operativa)'
);

-- ============================================================
-- 6) Attivazione rifiutata con BOZZA-only → resta DRAFT, versione NULL
-- ============================================================
SELECT ok(
    (SELECT c.listino_versione_id IS NULL
            AND c.stato_doc_contratto_id = (SELECT s.id FROM config.stati_doc_contratti s WHERE s.codice_interno = 'DRAFT')
       FROM vendite.contratti c WHERE c.id = (SELECT id FROM tmp_cnt WHERE caso = 'BO')),
    '6) BOZZA-only: il contratto resta DRAFT e la BOZZA non e'' congelata'
);

-- ============================================================
-- 7) Freeze con BOZZA+ATTIVA → listino_versione_id = id ATTIVA
-- ============================================================
SELECT ok(
    (SELECT c.listino_versione_id = (SELECT id FROM tmp_ver_mixed_attiva LIMIT 1)
       FROM vendite.contratti c WHERE c.id = (SELECT id FROM tmp_cnt WHERE caso = 'MX')),
    '7) Freeze BOZZA+ATTIVA: listino_versione_id = versione ATTIVA'
);

-- ============================================================
-- 8) fn_contratto_righe_preview → almeno 1 riga per contratto con listino
-- ============================================================
SELECT ok(
    (SELECT COUNT(*) > 0
       FROM vendite.fn_contratto_righe_preview(
           (SELECT id FROM tmp_cnt WHERE caso = 'MX')
       )),
    '8) fn_contratto_righe_preview su contratto ATTIVO restituisce almeno 1 riga'
);

SELECT * FROM finish();
ROLLBACK;
