-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: eliminazione di UNA fattura da un lotto pre-fiscale
--       (piano-db-ritorno-lotto-a-draft.md, Slice 6-B — RD-7)
-- ------------------------------------------------------------
-- Cosa presidia questo file
--   RD-7 (2026-08-04): togliere una fattura dal lotto vuol dire
--   CANCELLARLA. Il modello «reperto» — staccarla e portarla ad
--   ANNULLATA — e' caduto perche' era incoerente: riportare in bozza un
--   lotto INTERO cancella gia' le sue fatture EMESSA, e non aveva senso
--   che la stessa operazione su UNA riga lasciasse un documento vuoto.
--
--   Con quella decisione l'unico lavoro rimasto e' allargare il
--   perimetro del LOTTO da «DRAFT» a «pre-fiscale» e portare le quattro
--   precondizioni in una sede sola.
--
-- 🔴 I TEST CHE VALGONO DI PIU' SONO IL 10 E L'11.
--   Il 10 verifica l'unica cosa che conta davvero: dove la fn_check dice
--   no, la funzione di mutazione SOLLEVA. Senza, le due meta' della
--   stessa regola possono separarsi in silenzio.
--   L'11 verifica che l'allargamento sia reale, cioe' che su un lotto
--   EMESSA la fattura si possa togliere. E' il bug che questo lavoro
--   chiude: il drawer proponeva gia' la voce su quei lotti (gate sul
--   solo stato della fattura) e la chiamata falliva.
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   tre coppie lotto/fattura (in bozza, emessa, con una riga accreditata) e un lotto
--   definitivo, dai builder. Il 10 asserisce il codice; l'11b toglie davvero la fattura.
-- ------------------------------------------------------------
-- Indice test
-- 1) La funzione nuova esiste, col nome nuovo e i quattro contatori
-- 2) Il vecchio nome NON esiste piu (la rinomina e reale, niente doppione)
-- 3) La fn_check esiste
-- 4) I quattro codici errore sono a catalogo
-- 5) La fn_check rifiuta parametri invalidi
-- 6) Caso lecito: su lotto e fattura pre-fiscali il check non ha motivi
-- 7) Motivo: il lotto e oltre il pre-fiscale
-- 8) Motivo: la fattura non e collegata a quel lotto
-- 9) Motivo: la fattura ha gia un numero
-- 10) Equivalenza check <-> mutazione            <-- il test che vale
-- 11) Il perimetro allargato: da lotto EMESSA si puo togliere  <-- il bug chiuso
-- 11b) ...e la mutazione la toglie davvero
-- 12) ...ma NON se su una riga e gia stato registrato un accredito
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

SELECT plan(13);

-- ============================================================
-- Strutturali (girano sempre)
-- ============================================================

SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'vendite'
       AND p.proname = 'fn_elimina_fattura_da_lotto'
       AND pg_get_function_result(p.oid) ILIKE '%riemesse_attivita%'
       AND pg_get_function_result(p.oid) ILIKE '%deleted_fatture%'),
  '1) La funzione esiste col nome nuovo e restituisce i quattro contatori');

-- Niente alias di transizione: due nomi vivi per la stessa cosa sono
-- esattamente il modo in cui i chiamanti si sfilano senza accorgersene.
SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'vendite' AND p.proname = 'fn_elimina_fattura_da_lotto_draft'),
  '2) Il vecchio nome non esiste piu: la rinomina e reale');

SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'script' AND p.proname = 'fn_check_fattura_eliminabile_da_lotto'),
  '3) La funzione pura di check esiste');

-- Un codice sollevato ma non a catalogo produce «MESSAGGIO NON DEFINITO»
-- all'operatore: il presidio sta qui perche' e' un silenzio, non un errore.
SELECT is(
  (SELECT count(*)::integer FROM config.messaggi_errore m
    WHERE m.codice IN ('E_LOTTO_NON_PRE_FISCALE', 'E_FATTURA_NON_COLLEGATA_AL_LOTTO',
                       'E_FATTURA_GIA_FISCALE', 'E_FATTURA_GIA_NUMERATA')
      AND m.lingua = 'it'),
  4,
  '4) I quattro codici errore sono a catalogo in lingua it');

SELECT throws_ok(
  $$ SELECT script.fn_check_fattura_eliminabile_da_lotto(0, 0) $$,
  'P0001',
  NULL,
  '5) La fn_check rifiuta un lotto_id invalido');

-- ============================================================
-- Fixture
-- ============================================================
-- Il verbo chiede il permesso prima dei motivi: senza, il 10 vedrebbe «permesso negato»
--   e l'equivalenza sarebbe verde per l'errore sbagliato.
SELECT dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'reset_lotto_fattura_draft');

-- Il caso lecito: una fattura in bozza, non numerata, nel suo lotto in bozza.
CREATE TEMP TABLE tmp_efl_fat AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('elimina da lotto');
CREATE TEMP TABLE tmp_efl AS
SELECT l.lotto_id, f.fattura_id
  FROM tmp_efl_fat f,
       dbops.fn_pgtap_crea_lotto('elimina da lotto', 'DRAFT', f.billing_account_id) l;

-- Un lotto oltre il pre-fiscale, che non contiene quella fattura (motivi 7 e 8).
CREATE TEMP TABLE tmp_efl_oltre AS
SELECT l.lotto_id
  FROM tmp_efl_fat f,
       dbops.fn_pgtap_crea_lotto('elimina oltre', 'DEFINITIVA', f.billing_account_id) l;

-- Lotto e fattura EMESSA: il perimetro allargato (11 e 11b).
CREATE TEMP TABLE tmp_efl_emessa AS
SELECT l.lotto_id, e.fattura_id
  FROM tmp_efl_fat f,
       dbops.fn_pgtap_crea_fattura('elimina emessa', 'EMESSA', f.billing_account_id) e,
       dbops.fn_pgtap_crea_lotto('elimina emessa', 'EMESSA', f.billing_account_id) l;

-- Una fattura con una riga gia' rettificata da una nota di credito (12).
CREATE TEMP TABLE tmp_efl_com AS
SELECT c.attivita_id
  FROM tmp_efl_fat f,
       dbops.fn_pgtap_crea_commessa('elimina rettificata', NULL, f.billing_account_id, p_con_attivita => true) c;
CREATE TEMP TABLE tmp_efl_rett_fat AS
SELECT x.fattura_id, x.fattura_riga_id
  FROM tmp_efl_com c,
       dbops.fn_pgtap_fattura_attivita('elimina rettificata', ARRAY[c.attivita_id]) x;
CREATE TEMP TABLE tmp_efl_rett AS
SELECT l.lotto_id, x.fattura_id
  FROM tmp_efl_fat f, tmp_efl_rett_fat x,
       dbops.fn_pgtap_crea_lotto('elimina rettificata', 'DRAFT', f.billing_account_id) l;
CREATE TEMP TABLE tmp_efl_nc AS
SELECT n.fattura_id
  FROM tmp_efl_fat f,
       dbops.fn_pgtap_crea_fattura('elimina nota', 'DRAFT', f.billing_account_id) n;

INSERT INTO vendite.fatture_righe (
    fattura_id, riga_nr, articolo_id, descrizione, uom_id, qta, prezzo_unitario, iva_id,
    imponibile_riga, competenza_dal, competenza_al, riga_rettificata_id)
SELECT n.fattura_id, 1, r.articolo_id, 'Fixture pgTAP: nota', r.uom_id, -1, r.prezzo_unitario, r.iva_id,
       -r.prezzo_unitario, r.competenza_dal, r.competenza_al, r.id
  FROM tmp_efl_nc n, vendite.fatture_righe r
 WHERE r.id = (SELECT fattura_riga_id FROM tmp_efl_rett_fat);

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT x.lotto_id, x.fattura_id, f.stato_doc_fiscale_id
  FROM (SELECT * FROM tmp_efl UNION ALL SELECT * FROM tmp_efl_emessa UNION ALL SELECT * FROM tmp_efl_rett) x
  JOIN vendite.fatture f ON f.id = x.fattura_id;

-- ============================================================
-- 6-9) I quattro verdetti della fn_check
-- ============================================================

SELECT is(
  script.fn_check_fattura_eliminabile_da_lotto(
    (SELECT lotto_id FROM tmp_efl), (SELECT fattura_id FROM tmp_efl)),
  '[]'::jsonb,
  '6) Caso lecito: lotto e fattura pre-fiscali, nessun motivo ostativo');

SELECT ok(
  EXISTS (
    SELECT 1 FROM jsonb_array_elements(
      script.fn_check_fattura_eliminabile_da_lotto(
        (SELECT lotto_id FROM tmp_efl_oltre), (SELECT fattura_id FROM tmp_efl))) m
     WHERE m->>'reason' = 'STATO_LOTTO_NON_PRE_FISCALE'),
  '7) Motivo: il lotto oltre il pre-fiscale e rifiutato');

-- La fattura della fixture esiste, ma non e' collegata al lotto scelto
-- qui: il motivo deve nominare il legame, non lo stato.
SELECT ok(
  EXISTS (
    SELECT 1 FROM jsonb_array_elements(
      script.fn_check_fattura_eliminabile_da_lotto(
        (SELECT lotto_id FROM tmp_efl_oltre), (SELECT fattura_id FROM tmp_efl))) m
     WHERE m->>'reason' = 'FATTURA_NON_COLLEGATA'),
  '8) Motivo: la fattura non collegata a quel lotto e rifiutata');

-- ⚠️ Il numero si mette DENTRO UNA SOTTOTRANSAZIONE che si annulla da sola:
--   check e mutazione si interrogano sulla fattura numerata, gli esiti si
--   salvano in variabili, poi il blocco esce con un errore proprio (PGT01) e
--   tutto cio' che ha scritto — il numero, e una cancellazione se la mutazione
--   per errore riuscisse — torna indietro. La fixture torna com'era e i test
--   successivi lavorano sulla coppia intatta.
-- ⚠️ Rev 2026-10-05: prima il numero si TOGLIEVA con un UPDATE (numero =
--   NULL). Dal 20261004-80 (vendite.trgfn_fatture_guard_numero_fiscale, Q-4 di
--   brief-db-esclusioni-implicite) una fattura numerata non cambia identita'
--   fiscale, e il file moriva li'. Il rollback di una sottotransazione non e'
--   una modifica della fattura: e' una numerazione che non e' mai avvenuta.
CREATE TEMP TABLE tmp_efl_numerata (motivi jsonb, esito_mutazione text);
DO $num$
DECLARE
  v_motivi jsonb;
  v_esito  text;
BEGIN
  BEGIN
    UPDATE vendite.fatture SET numero = 999999
     WHERE id = (SELECT fattura_id FROM tmp_efl);
    v_motivi := script.fn_check_fattura_eliminabile_da_lotto(
                  (SELECT lotto_id FROM tmp_efl), (SELECT fattura_id FROM tmp_efl));
    v_esito := dbops.fn_pgtap_codice_errore(
      format('SELECT * FROM vendite.fn_elimina_fattura_da_lotto(%s, %s)',
             (SELECT lotto_id FROM tmp_efl), (SELECT fattura_id FROM tmp_efl)));
    RAISE EXCEPTION USING ERRCODE = 'PGT01';   -- annulla il numero
  EXCEPTION WHEN SQLSTATE 'PGT01' THEN
    NULL;
  END;
  INSERT INTO tmp_efl_numerata VALUES (v_motivi, v_esito);
END $num$;

SELECT ok(
  EXISTS (
    SELECT 1 FROM tmp_efl_numerata n, jsonb_array_elements(n.motivi) m
     WHERE m->>'reason' = 'FATTURA_NUMERATA'),
  '9) Motivo: la fattura gia numerata e rifiutata (si guarda il numero)');

-- ============================================================
-- 10) 🔴 Equivalenza check <-> mutazione
-- ============================================================
-- Il cuore del file. Sulla fattura numerata (nella sottotransazione qui
-- sopra) il check elenca almeno un motivo, e la mutazione deve sollevare.
-- Se domani qualcuno rimettesse una precondizione a mano dentro la
-- mutazione — o ne togliesse una — le due meta' si separerebbero e qui si
-- vedrebbe.
SELECT is(
  (SELECT format('%s|%s', n.motivi -> 0 ->> 'codice', n.esito_mutazione) FROM tmp_efl_numerata n),
  'E_FATTURA_GIA_NUMERATA|E_FATTURA_GIA_NUMERATA',
  '10) Equivalenza: la check e la mutazione dicono lo stesso motivo');

-- La fattura non e' numerata: la sottotransazione e' stata annullata.

-- ============================================================
-- 11) 🔴 Il perimetro allargato
-- ============================================================
-- Il bug che questo lavoro chiude: prima la funzione pretendeva il LOTTO
-- in DRAFT, mentre il drawer proponeva la voce su qualunque lotto con
-- fattura pre-fiscale. Su un lotto EMESSA la voce c'era e falliva.
-- Qui si asserisce il caso specifico — lotto EMESSA — e non il generico
-- «pre-fiscale»: con DRAFT il test sarebbe passato anche prima
-- dell'allargamento, cioe' non avrebbe misurato niente.
SELECT is(
  script.fn_check_fattura_eliminabile_da_lotto(
    (SELECT lotto_id FROM tmp_efl_emessa), (SELECT fattura_id FROM tmp_efl_emessa)),
  '[]'::jsonb,
  '11) Perimetro allargato: da un lotto EMESSA la fattura si puo togliere');

-- La check dice «si puo'»: la mutazione lo fa. Il verbo in un'istruzione a parte.
CREATE TEMP TABLE tmp_efl_tolta AS
SELECT d.* FROM tmp_efl_emessa e, vendite.fn_elimina_fattura_da_lotto(e.lotto_id, e.fattura_id) d;

SELECT is(
  (SELECT format('%s|%s',
                 EXISTS (SELECT 1 FROM vendite.fatture f WHERE f.id = e.fattura_id),
                 EXISTS (SELECT 1 FROM vendite.fatturazione_lotti l WHERE l.id = e.lotto_id))
     FROM tmp_efl_emessa e),
  'f|t',
  '11b) la mutazione cancella la fattura, e il lotto resta');


-- ============================================================
-- 12) ⭐ Il confine del perimetro allargato
-- ============================================================
-- Il motivo 5, nato il 2026-08-22 (changeSet 20260822-51). ⚠️ Questa e' la
-- porta piu' ESPOSTA delle tre: lavora su UNA fattura e la ammette anche a
-- lotto EMESSA — cioe' proprio lo stato in cui vive un accredito registrato
-- prima della numerazione. Il motivo 4 non lo copre: l'accredito e' ancorato
-- alla coda dei resi, non al numero.
-- ⚠️ Si asserisce il CODICE e non «l'array non e' vuoto»: qualunque altro
-- motivo renderebbe l'array non vuoto e il test passerebbe misurando altro.
SELECT ok(
  EXISTS (
    SELECT 1
      FROM jsonb_array_elements(
             script.fn_check_fattura_eliminabile_da_lotto(
               (SELECT lotto_id FROM tmp_efl_rett),
               (SELECT fattura_id FROM tmp_efl_rett))) m
     WHERE m ->> 'codice' = 'E_FATTURE_RIGHE_RETTIFICATE'),
  '12) ...ma una fattura con righe gia accreditate NON si toglie, e il motivo lo dice');

SELECT * FROM finish();

ROLLBACK;
