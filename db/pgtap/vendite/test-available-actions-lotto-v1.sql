-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: capability del lotto di fatturazione e sorgente unica delle
--       precondizioni (risposta-db-azioni-lista-lotto.md §3)
-- ------------------------------------------------------------
-- Cosa presidia questo file
--   Che il pulsante e la funzione dicano la STESSA cosa. E' il difetto
--   che il 2026-07-31 ha prodotto in-app il vicolo cieco di «Annulla
--   lotto» — visibile da EMESSA in poi, dove fn_annulla_lotto_da_draft
--   rifiuta — e che allora fu tappato ricopiando la precondizione in
--   Vue. Da qui in avanti la precondizione e' UNA:
--
--     script.fn_check_lotto_annullabile          -> la solleva fn_annulla_lotto_da_draft
--                                                -> la espone  fn_available_actions_lotto
--     script.fn_check_lotto_riportabile_a_draft  -> idem per fn_riporta_lotto_a_draft
--
-- 🔴 I TEST CHE VALGONO DI PIU' SONO L'11 E IL 12.
--   Gli altri verificano che le capability abbiano la FORMA giusta. Gli
--   ultimi due verificano l'unica cosa che conta davvero: che dove il
--   check dice NO, la funzione di mutazione SOLLEVI — cioe' che i due
--   consumatori della stessa regola non possano divergere. Un file che
--   testasse solo il jsonb sarebbe verde anche il giorno in cui qualcuno
--   rimettesse una precondizione a mano dentro la fn di mutazione.
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   un lotto per stato, dal builder. L'11 e il 12 asseriscono il codice, lo stesso
--   dalla check e dalla mutazione; il 7b aggiunge il verso negativo (azione spenta).
-- ------------------------------------------------------------
-- Indice test
-- 1) Seed: i tre verbi di stato del lotto hanno action_key/label_key in matrice
-- 2) Seed: DRAFT -> EMESSA (l avanzamento pipeline) NON e un azione manuale
-- 3) Le quattro funzioni nuove esistono
-- 4) Capability su lotto inesistente: NULL (contratto delle sorelle)
-- 5) Le fn_check rifiutano un lotto_id invalido
-- 6) Lotto DRAFT: la capability espone annulla e non numera
-- 7) Lotto DRAFT: enabled di annulla coincide col verdetto della fn_check
-- 7b) Lotto DRAFT con una riga gia' accreditata: annulla c'e' ma e' spenta, col motivo
-- 8) Lotto EMESSA: la capability espone numera e riporta_a_draft
-- 9) Lotto EMESSA: enabled di riporta_a_draft coincide col verdetto della fn_check
-- 10) Lotto DEFINITIVA: solo ristampa, can_change_state falso
-- 11) Equivalenza check <-> mutazione (annulla)   <-- il test che vale
-- 12) Equivalenza check <-> mutazione (riporta)   <-- il test che vale
-- 13) Gli stati in cui un lotto si ristampa: numerati e non annullati
-- 14) Uno stato assente o NULL non si ristampa
-- 15) Lotto INVIATA (costruito): solo ristampa, can_change_state falso
-- 16) Lotto ANNULLATA (costruito): nessuna ristampa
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

SELECT plan(17);

-- ============================================================
-- Strutturali (girano sempre)
-- ============================================================

-- I verbi nascono dalla matrice, non dal codice: se il `meta` non porta
-- action_key + label_key la funzione non li espone affatto e la barra
-- azioni resta vuota senza che nulla fallisca. E' un silenzio, quindi
-- va presidiato qui.
SELECT is(
  (SELECT count(*)::integer
     FROM config.stati_doc_fiscale_transizioni t
    WHERE t.ammesso IS TRUE
      AND t.solo_fattura IS FALSE
      AND (t.meta->>'action_key') IN ('annulla', 'numera', 'riporta_a_draft')
      AND (t.meta->>'label_key') IS NOT NULL
      AND COALESCE((t.meta->>'manuale')::boolean, false) IS TRUE),
  3,
  '1) Seed: i tre verbi di stato del lotto hanno action_key e label_key in matrice');

-- 🔴 L'avanzamento della pipeline NON e' un pulsante che nasce dalla
-- matrice: il suo gate (step successivo + criticita' + rilancio dello
-- stesso step, D-Q p.1) vive nel runner Python. Seedare `manuale` su
-- questa riga esporrebbe un verbo che il DB non sa valutare — cioe'
-- ricreerebbe esattamente il difetto che questo lavoro chiude.
SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM config.stati_doc_fiscale_transizioni t
      JOIN config.stati_doc_fiscale sf ON sf.id = t.stato_from_id
      JOIN config.stati_doc_fiscale st ON st.id = t.stato_to_id
     WHERE sf.codice_interno = 'DRAFT' AND st.codice_interno = 'EMESSA'
       AND t.solo_fattura IS FALSE
       AND (t.meta->>'action_key') IS NOT NULL),
  '2) Seed: DRAFT -> EMESSA (avanzamento pipeline) non e esposta come azione');

SELECT is(
  (SELECT count(*)::integer FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'script'
      -- dal 20261222-11 la sede dei motivi sulle fatture e' fn_check_lotto_fatture_demolibili
      AND p.proname IN ('fn_check_lotto_fatture_demolibili',
                        'fn_check_lotto_annullabile',
                        'fn_check_lotto_riportabile_a_draft',
                        'fn_available_actions_lotto')),
  4,
  '3) Le quattro funzioni nuove esistono nello schema script');

-- Contratto delle sette sorelle: lotto inesistente -> NULL, non un jsonb
-- vuoto. Il FE distingue «non c'e'» da «non ha azioni».
SELECT ok(
  script.fn_available_actions_lotto(
    (SELECT COALESCE(max(id), 0) + 1000 FROM vendite.fatturazione_lotti)
  ) IS NULL,
  '4) Capability su lotto inesistente: NULL');

-- Un id assente o <= 0 e' un errore di programmazione, non una
-- condizione di dominio: la fn_check deve rifiutarlo, non rispondere [].
SELECT throws_ok(
  $$ SELECT script.fn_check_lotto_annullabile(0) $$,
  'P0001',
  NULL,
  '5) Le fn_check rifiutano un lotto_id invalido');

-- ============================================================
-- Fixture: un lotto per ciascuno dei tre stati che espongono azioni
-- ============================================================
-- rev 2026-10-27 (brief-modello-documento-vendita §15, 20261027-19): permesso => nascondi.
--   numera e riporta_a_draft hanno numera_fatture_lotti sulla loro riga della matrice, e
--   fn_available_actions_lotto li NASCONDE a chi non ce l'ha: senza, l'8 vedrebbe {} e il 9
--   un enabled NULL. Concessa all'operatore del test prima dei test di stato: le capability
--   si misurano su chi PUO' agire. Attese invariate.
SELECT dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'numera_fatture_lotti');

CREATE TEMP TABLE tmp_lotto_aal AS
SELECT v.stato, l.lotto_id
  FROM (VALUES ('DRAFT'), ('EMESSA'), ('DEFINITIVA')) AS v(stato)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto('capability ' || v.stato, v.stato) l;

-- Un lotto in bozza che NON si puo' annullare: la riga della sua fattura e' gia'
-- rettificata da una nota di credito. Serve al 7b.
CREATE TEMP TABLE tmp_aal_com AS
SELECT c.attivita_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_commessa('capability rettifica', p_con_attivita => true) c;
CREATE TEMP TABLE tmp_aal_fat AS
SELECT x.* FROM tmp_aal_com c,
       dbops.fn_pgtap_fattura_attivita('capability rettifica', ARRAY[c.attivita_id]) x;
CREATE TEMP TABLE tmp_aal_nc AS
SELECT x.fattura_id FROM tmp_aal_com c,
       dbops.fn_pgtap_crea_fattura('capability nota', 'DRAFT', c.billing_account_id) x;
CREATE TEMP TABLE tmp_aal_fermo AS
SELECT x.lotto_id FROM tmp_aal_com c,
       dbops.fn_pgtap_crea_lotto('capability fermo', 'DRAFT', c.billing_account_id) x;

INSERT INTO vendite.fatture_righe (
    fattura_id, riga_nr, articolo_id, descrizione, uom_id, qta, prezzo_unitario, iva_id,
    imponibile_riga, competenza_dal, competenza_al, riga_rettificata_id)
SELECT n.fattura_id, 1, r.articolo_id, 'Fixture pgTAP: nota', r.uom_id, -1, r.prezzo_unitario, r.iva_id,
       -r.prezzo_unitario, r.competenza_dal, r.competenza_al, r.id
  FROM tmp_aal_nc n, vendite.fatture_righe r
 WHERE r.id = (SELECT fattura_riga_id FROM tmp_aal_fat);

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id)
SELECT l.lotto_id, x.fattura_id FROM tmp_aal_fermo l, tmp_aal_fat x;

-- ============================================================
-- 6-7) Lotto in DRAFT
-- ============================================================
-- Da DRAFT l'unica uscita manuale e' l'annullamento. «Rendi definitive»
-- non deve comparire: il gate fiscale I-7 vuole EMESSA, e la matrice lo
-- dice gia' — se comparisse, vorrebbe dire che il filtro sullo stato di
-- partenza non sta funzionando.
SELECT ok(
  EXISTS (
    SELECT 1 FROM jsonb_array_elements(
      script.fn_available_actions_lotto(
        (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DRAFT')
      ) -> 'available_actions') a
     WHERE a->>'key' = 'annulla')
  AND NOT EXISTS (
    SELECT 1 FROM jsonb_array_elements(
      script.fn_available_actions_lotto(
        (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DRAFT')
      ) -> 'available_actions') a
     WHERE a->>'key' IN ('numera', 'riporta_a_draft')),
  '6) Lotto DRAFT: la capability espone annulla e non numera');

-- L'equivalenza fra i due consumatori della stessa regola, lato UI:
-- enabled DEVE essere il negato di «ci sono motivi». Se qualcuno domani
-- ricalcolasse enabled con una condizione propria, qui si vede.
SELECT is(
  (SELECT (a->>'enabled')::boolean
     FROM jsonb_array_elements(
       script.fn_available_actions_lotto(
         (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DRAFT')
       ) -> 'available_actions') a
    WHERE a->>'key' = 'annulla'),
  (jsonb_array_length(
     script.fn_check_lotto_annullabile(
       (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DRAFT'))) = 0),
  '7) Lotto DRAFT: enabled di annulla coincide col verdetto della fn_check');

-- Il lotto del 7 e' vuoto, quindi li' il verdetto e' «si puo'». Qui e' «non si puo'»:
-- l'azione resta visibile, spenta, e la check dice perche'.
SELECT is(
  (SELECT format('%s|%s', a->>'enabled',
                 script.fn_check_lotto_annullabile(l.lotto_id) -> 0 ->> 'codice')
     FROM tmp_aal_fermo l,
          jsonb_array_elements(script.fn_available_actions_lotto(l.lotto_id) -> 'available_actions') a
    WHERE a->>'key' = 'annulla'),
  'false|E_FATTURE_RIGHE_RETTIFICATE',
  '7b) Lotto DRAFT con una riga accreditata: annulla e'' spenta, e la check dice il motivo');

-- ============================================================
-- 8-9) Lotto in EMESSA
-- ============================================================
-- Da EMESSA le uscite manuali sono due e opposte: avanti (numera) e
-- indietro (riporta_a_draft). L'annullamento NON c'e' — e' il vicolo
-- cieco del 2026-07-31, che ora non si puo' piu' ripresentare perche'
-- la riga DRAFT->ANNULLATA parte da DRAFT e da nessun altro stato.
SELECT is(
  (SELECT array_agg(a->>'key' ORDER BY a->>'key')
     FROM jsonb_array_elements(
       script.fn_available_actions_lotto(
         (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'EMESSA')
       ) -> 'available_actions') a),
  ARRAY['numera', 'riporta_a_draft'],
  '8) Lotto EMESSA: la capability espone numera e riporta_a_draft, e solo quelli');

SELECT is(
  (SELECT (a->>'enabled')::boolean
     FROM jsonb_array_elements(
       script.fn_available_actions_lotto(
         (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'EMESSA')
       ) -> 'available_actions') a
    WHERE a->>'key' = 'riporta_a_draft'),
  (jsonb_array_length(
     script.fn_check_lotto_riportabile_a_draft(
       (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'EMESSA'))) = 0),
  '9) Lotto EMESSA: enabled di riporta_a_draft coincide col verdetto della fn_check');

-- ============================================================
-- 10) Lotto DEFINITIVA
-- ============================================================
-- Da DEFINITIVA non ci sono piu' uscite manuali di stato: resta la
-- ristampa, che non e' una transizione perche' stampare e' leggere
-- (I-4). can_change_state deve dire FALSO anche se un'azione c'e': e'
-- il motivo per cui si calcola sulle sole transizioni abilitate e non
-- sulla lunghezza dell'array.
SELECT ok(
  (SELECT array_agg(a->>'key')
     FROM jsonb_array_elements(
       script.fn_available_actions_lotto(
         (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DEFINITIVA')
       ) -> 'available_actions') a) = ARRAY['ristampa']
  AND (script.fn_available_actions_lotto(
         (SELECT lotto_id FROM tmp_lotto_aal WHERE stato = 'DEFINITIVA')
       ) ->> 'can_change_state')::boolean IS FALSE,
  '10) Lotto DEFINITIVA: solo ristampa, can_change_state falso');

-- ============================================================
-- 11-12) 🔴 Equivalenza check <-> funzione di mutazione
-- ============================================================
-- Il cuore del file. Si prende un lotto su cui il verbo NON e' lecito e
-- si verifica che le due strade diano lo stesso verdetto: la fn_check
-- elenca almeno un motivo E la fn di mutazione solleva. Se domani
-- qualcuno rimettesse una precondizione a mano dentro la mutazione (o
-- ne togliesse una), le due meta' si separerebbero e questo test
-- diventerebbe rosso — cosa che nessun test sul solo jsonb farebbe.
--
-- Si confronta il CODICE: «ha sollevato qualcosa» era verde anche col permesso negato, che
-- i due verbi chiedono PRIMA dei motivi. I permessi sono quelli di
-- vendite.fn_guard_passaggio_lotto: l'azione della riga del passaggio, letta dalla matrice,
-- o il livello TUTTO sull'area vendite dove la riga non c'e' (l'annullo da DEFINITIVA).
SELECT dbops.fn_pgtap_concedi_livello_area(current_setting('app.current_user_id')::integer, 'vendite', 'TUTTO');
SELECT dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, p.azione_processo_codename)
  FROM script.fn_doc_passaggio('vendite.fatturazione_lotti'::regclass,
           script.fn_doc_stato_id('vendite.fatturazione_lotti'::regclass, 'DEFINITIVA'),
           script.fn_doc_stato_iniziale_id('vendite.fatturazione_lotti'::regclass)) p
 WHERE p.azione_processo_codename IS NOT NULL;

SELECT is(
  (SELECT format('%s|%s',
                 script.fn_check_lotto_annullabile(l.lotto_id) -> 0 ->> 'codice',
                 dbops.fn_pgtap_codice_errore(
                     format('SELECT * FROM vendite.fn_annulla_lotto_da_draft(%s)', l.lotto_id)))
     FROM tmp_lotto_aal l WHERE l.stato = 'DEFINITIVA'),
  'E_LOTTO_NON_ANNULLABILE|E_LOTTO_NON_ANNULLABILE',
  '11) Equivalenza (annulla): la check e la mutazione dicono lo stesso motivo');

SELECT is(
  (SELECT format('%s|%s',
                 script.fn_check_lotto_riportabile_a_draft(l.lotto_id) -> 0 ->> 'codice',
                 dbops.fn_pgtap_codice_errore(
                     format('SELECT * FROM vendite.fn_riporta_lotto_a_draft(%s)', l.lotto_id)))
     FROM tmp_lotto_aal l WHERE l.stato = 'DEFINITIVA'),
  'E_LOTTO_NON_RIPORTABILE_A_DRAFT|E_LOTTO_NON_RIPORTABILE_A_DRAFT',
  '12) Equivalenza (riporta): la check e la mutazione dicono lo stesso motivo');

-- ============================================================
-- 13-16) La ristampa si legge dal vocabolario
-- ============================================================
-- Il lotto inviato ha le stesse fatture numerate del definitivo. L'annullato
-- congela il fiscale anche lui, ma i numeri non li ha mai avuti: e' il caso per
-- cui congela_fiscale da sola non basta. I due lotti si COSTRUISCONO.
SELECT is(
    (SELECT array_agg(s.codice_interno::text ORDER BY s.codice_interno)
       FROM config.stati_doc_fiscale s
      WHERE script.fn_lotto_ristampabile(s.id)),
    ARRAY['DEFINITIVA', 'INVIATA'],
    '13) Si ristampa un lotto numerato e non annullato: DEFINITIVA e INVIATA');

SELECT ok(
    script.fn_lotto_ristampabile(NULL) IS FALSE
    AND script.fn_lotto_ristampabile(
            (SELECT max(s.id) + 1000 FROM config.stati_doc_fiscale s)) IS FALSE,
    '14) Uno stato NULL o assente: false, mai NULL');

CREATE TEMP TABLE tmp_lotto_costruito AS
SELECT v.stato, l.lotto_id
  FROM (VALUES ('INVIATA'), ('ANNULLATA')) AS v(stato)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto('ristampa ' || v.stato, v.stato) l;

SELECT is(
    (SELECT jsonb_build_object(
                'azioni', jsonb_path_query_array(c.cap, '$.available_actions[*].key'),
                'cambia', c.cap -> 'can_change_state',
                'stato',  c.cap -> 'stato_codice')
       FROM (SELECT script.fn_available_actions_lotto(lotto_id) AS cap
               FROM tmp_lotto_costruito WHERE stato = 'INVIATA') c),
    '{"azioni": ["ristampa"], "cambia": false, "stato": "INVIATA"}'::jsonb,
    '15) Lotto INVIATA: la ristampa c''e'', e non conta come cambio di stato');

SELECT is(
    (SELECT jsonb_build_object(
                'azioni', jsonb_path_query_array(c.cap, '$.available_actions[*].key'),
                'stato',  c.cap -> 'stato_codice')
       FROM (SELECT script.fn_available_actions_lotto(lotto_id) AS cap
               FROM tmp_lotto_costruito WHERE stato = 'ANNULLATA') c),
    '{"azioni": [], "stato": "ANNULLATA"}'::jsonb,
    '16) Lotto ANNULLATA: nessuna azione, nemmeno la ristampa');

SELECT * FROM finish();

ROLLBACK;
