-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: vendite.vw_dash_competenza_gruppi — il cruscotto dell'emissione annuncia
--       il cliente da verificare (emissione_blocco_reason SOGGETTO_DA_VERIFICARE,
--       emissione_blocco_soggetto_id).
-- Brief: brief-db-accessi-area-clienti §5.15.16, R-F-2 (Q-F-1 (b), Q-F-2 (a), Q-RF-1).
-- ChangeSet: 20261208-18-update-vw-dash-competenza-conto-fatturazione-e-soggetto-da-verificare,
--            20261208-52-update-vw-dash-competenza-gruppi-soggetto-da-verificare-dal-nucleo,
--            20261209-36-update-vw-dash-competenza-gruppi-soggetto-una-volta
-- ------------------------------------------------------------
-- Indice test (plan 12):
--  1) la colonna emissione_blocco_soggetto_id esiste
--  2) gruppo DA_EMETTERE di un cliente verificato: nessun motivo, nessun bersaglio
--  3) ⭐ il cliente segnato: SOGGETTO_DA_VERIFICARE, la chiave, il soggetto
--  4) ⭐ lo stesso cliente, gruppo DA_APPROVARE: nessun motivo (solo DA_EMETTERE)
--  5) ⭐ verificato col verbo: il motivo si spegne
--  6) ⭐ trattenuto da un lotto vivo e da verificare: vince TRATTENUTO_DA_LOTTO,
--     il bersaglio del soggetto resta
--  7) il lotto del 6 e' quello che trattiene
--  8) conto figlio: il motivo si legge attraverso il padre (ba_fatturazione_id)
--  9) ⭐ il gruppo fatturato prende il conto della FATTURA VERA, anche dopo che il
--     padre del conto e' cambiato; fatturato su due conti, esce su due righe
-- 10) ⭐ il gruppo non fatturato prende il conto del risolutore: tolto il padre, il
--     conto della riga
-- 11) ⛔ la vista chiama il nucleo INVOKER della regola, non la porta DEFINER
--     (pg_depend): una DEFINER sul cammino spegnerebbe la catena della RLS
-- 12) ⭐ il soggetto si cerca UNA volta per gruppo: nel piano c'e' un nodo che
--     calcola solo lui. Appiattita, la LATERAL ricopia la funzione nelle tre
--     colonne che la leggono, con le stesse risposte: solo il piano lo dice
-- ------------------------------------------------------------
-- ⚠️ LIMITE DICHIARATO, IL TEST 8. Il cancello della fattura
--   (script.fn_check_fattura_emettibile) legge il soggetto di
--   vendite.fatture.billing_account_id, cioe' il PADRE del conto della riga
--   quando c'e' (vendite.fn_resolve_registro_documento), e la vista lo legge
--   sullo stesso conto. Il caso che distingue padre e figlio vuole due
--   soggetti diversi, e il modello lo ammette solo con lo stesso identificativo
--   fiscale in due stati (anagrafiche.trgfn_billing_account_guard_normalize).
--   I builder di oggi non lo costruiscono: dbops.fn_pgtap_crea_soggetto_pg
--   fuori dall'Italia si ferma sulla forma giuridica, e
--   dbops.fn_pgtap_crea_soggetto_pf non ha un privato per gli altri stati
--   (provati il 2026-12-08). Il test 8 attraversa il ramo del padre sullo
--   stesso soggetto: prova che la vista legge il conto di fatturazione senza
--   perdere il segno, non che sceglie il padre invece del figlio.
-- ⭐ I TEST 9 e 10 sono il conto di fatturazione letto e non ricalcolato
--   (vendite.vw_dash_competenza_attivita.ba_fatturazione_id). Il gruppo
--   fatturato nomina il conto della fattura che c'e'; quello da emettere il
--   conto con cui la fattura nascera'. La vecchia vista ricalcolava il padre DI
--   ADESSO per tutti: sul gruppo fatturato avrebbe detto il conto della riga dopo
--   il cambio del padre, e una riga sola.
-- ⭐ IL TEST 4 e' la regola dello stadio: il motivo dice perche' un gruppo
--   DA_EMETTERE non si emette adesso. Un gruppo da approvare non e' ancora
--   emissione, e quello gia' emesso ha la fattura nel lotto e lo step dice il
--   suo errore (vendite/test-vw-dash-competenza-v1, 15-quinquies, lo stesso
--   principio per il trattenuto).
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: qui il COMMIT non arriva mai (ROLLBACK). IMMEDIATE li
--   fa scattare a fine istruzione invece di saltarli in silenzio.
SET CONSTRAINTS ALL IMMEDIATE;

-- Il mondo: azienda, operatore, contesto aperto su di lui, cliente A.
CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP cruscotto soggetto da verificare');
-- Contesto applicativo: l'operatore del mondo (il builder lo apre da se', la
--   riga lo dichiara). La vista base e' fail-closed senza contesto.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(12);

-- ============================================================
-- Fixture
-- ============================================================
-- Commessa del cliente A con un'attivita' APPROVATA e NON_EMESSA: un gruppo
--   DA_EMETTERE.
CREATE TEMP TABLE t_cm AS
SELECT * FROM dbops.fn_pgtap_crea_commessa('cruscotto soggetto A', NULL,
                  (SELECT billing_account_id FROM t_mondo), true);

-- Un'attivita' da approvare sulla stessa commessa: un gruppo DA_APPROVARE
--   (la provenienza e' un consumo nuovo, quindi un gruppo suo).
CREATE TEMP TABLE t_bozza AS
SELECT * FROM dbops.fn_pgtap_crea_commessa_attivita(
    p_commessa_id        => (SELECT commessa_id FROM t_cm),
    p_stato_approvazione => 'BOZZA');

-- Il conto figlio: un cliente nuovo X, e un padre sulla sua stessa istanza con
--   un'altra utility (stesso soggetto: e' cio' che il guard dei conti ammette
--   senza due stati). Il padre si scrive in un'istruzione sua: la policy STABLE
--   non vede il padre scritto nella stessa istruzione del figlio.
CREATE TEMP TABLE t_x AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('cruscotto figlio');

CREATE TEMP TABLE t_p (id bigint);

DO $padre$
DECLARE
  v_utility config.utilities.id%TYPE;
BEGIN
  SELECT u.utility_id INTO v_utility
    FROM anagrafiche.fn_utilities_emittente(
           script.fn_get_ba_emittente_sr_id((SELECT billing_account_id FROM t_x))) u
   WHERE u.gestita
     AND u.utility_id <> (SELECT utility_id FROM t_x)
   ORDER BY u.utility_id
   LIMIT 1;
  IF v_utility IS NULL THEN
    RETURN;                       -- nessuna seconda utility: il test 8 skippa
  END IF;

  INSERT INTO t_p (id)
  SELECT b.billing_account_id
    FROM dbops.fn_pgtap_crea_cliente_ba('cruscotto padre', v_utility, NULL,
                                        (SELECT soggetto_ruolo_id FROM t_x)) b;

  UPDATE anagrafiche.billing_account
     SET parent_account_id = (SELECT id FROM t_p)
   WHERE id = (SELECT billing_account_id FROM t_x);
END
$padre$;

CREATE TEMP TABLE t_cmx AS
SELECT * FROM dbops.fn_pgtap_crea_commessa('cruscotto soggetto X', NULL,
                  (SELECT billing_account_id FROM t_x), true);

-- Le righe della vista che il test legge: (gruppo DA_EMETTERE di A, gruppo
--   DA_APPROVARE di A, gruppo DA_EMETTERE di X). Una funzione, non un'istantanea:
--   la vista si rilegge a ogni passo.
CREATE FUNCTION pg_temp.blocco(p_commessa_id bigint, p_stadio text)
RETURNS TABLE (reason text, reason_key text, lotto_id bigint, soggetto_id uuid)
LANGUAGE sql AS $$
    SELECT g.emissione_blocco_reason, g.emissione_blocco_reason_key,
           g.emissione_blocco_lotto_id, g.emissione_blocco_soggetto_id
      FROM vendite.vw_dash_competenza_gruppi g
     WHERE g.commessa_id = p_commessa_id
       AND g.stadio = p_stadio
$$;

-- ============================================================
-- 1) La forma
-- ============================================================
SELECT has_column('vendite', 'vw_dash_competenza_gruppi', 'emissione_blocco_soggetto_id',
  '1) la vista porta il bersaglio del soggetto da verificare');

-- ============================================================
-- 2) Il cliente verificato: niente
-- ============================================================
SELECT results_eq(
  $$ SELECT count(*)::int, count(reason)::int, count(soggetto_id)::int
       FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_EMETTERE') $$,
  $$ VALUES (1, 0, 0) $$,
  '2) gruppo DA_EMETTERE di un cliente verificato: una riga, nessun motivo, nessun bersaglio');

-- ============================================================
-- 3) Il cliente segnato
-- ============================================================
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT cliente_soggetto_id FROM t_mondo));

SELECT results_eq(
  $$ SELECT reason, reason_key, lotto_id, soggetto_id
       FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_EMETTERE') $$,
  $$ SELECT 'SOGGETTO_DA_VERIFICARE'::text,
            'vendite.emissione.blocco_reason.soggetto_da_verificare'::text,
            NULL::bigint,
            (SELECT cliente_soggetto_id FROM t_mondo) $$,
  '3) il cliente da verificare: il motivo, la sua chiave e il soggetto come bersaglio');

-- ============================================================
-- 4) Fuori da DA_EMETTERE: niente
-- ============================================================
SELECT results_eq(
  $$ SELECT count(*)::int, count(reason)::int, count(soggetto_id)::int
       FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_APPROVARE') $$,
  $$ VALUES (1, 0, 0) $$,
  '4) lo stesso cliente, gruppo DA_APPROVARE: nessun motivo e nessun bersaglio');

-- ============================================================
-- 5) Verificato col verbo: il motivo si spegne
-- ============================================================
-- Il verbo vuole il livello TUTTO sul cliente: l'operatore costruito non ha aree.
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_mondo), 'anagrafiche', 'TUTTO');

-- ⚠️ La chiamata e la lettura in due istruzioni: dentro una sola, la lettura
--   vede la fotografia di prima del verbo.
CREATE TEMP TABLE t_v AS
SELECT anagrafiche.fn_verifica_soggetto((SELECT cliente_soggetto_id FROM t_mondo)) AS era;

SELECT results_eq(
  $$ SELECT (SELECT era FROM t_v), count(reason)::int, count(soggetto_id)::int
       FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_EMETTERE') $$,
  $$ VALUES (true, 0, 0) $$,
  '5) verificato dal verbo: il gruppo non ha piu'' motivo ne'' bersaglio');

-- ============================================================
-- 6-7) Trattenuto e da verificare
-- ============================================================
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT cliente_soggetto_id FROM t_mondo));

CREATE TEMP TABLE t_lotto AS
SELECT * FROM dbops.fn_pgtap_crea_lotto(
    p_etichetta              => 'cruscotto soggetto trattenuto',
    p_stato_codice_interno   => 'DRAFT',
    p_billing_account_id     => (SELECT billing_account_id FROM t_mondo),
    p_competenza_mese        => (SELECT g.competenza_mese
                                   FROM vendite.vw_dash_competenza_gruppi g
                                  WHERE g.commessa_id = (SELECT commessa_id FROM t_cm)
                                    AND g.stadio = 'DA_EMETTERE'),
    p_gruppo_key_trattenuto  => (SELECT g.gruppo_key
                                   FROM vendite.vw_dash_competenza_gruppi g
                                  WHERE g.commessa_id = (SELECT commessa_id FROM t_cm)
                                    AND g.stadio = 'DA_EMETTERE'));

SELECT results_eq(
  $$ SELECT reason, reason_key, soggetto_id
       FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_EMETTERE') $$,
  $$ SELECT 'TRATTENUTO_DA_LOTTO'::text,
            'vendite.emissione.blocco_reason.trattenuto_da_lotto'::text,
            (SELECT cliente_soggetto_id FROM t_mondo) $$,
  '6) trattenuto e da verificare: vince TRATTENUTO_DA_LOTTO, il bersaglio del soggetto resta');

SELECT is(
  (SELECT lotto_id FROM pg_temp.blocco((SELECT commessa_id FROM t_cm), 'DA_EMETTERE')),
  (SELECT lotto_id FROM t_lotto),
  '7) il lotto che trattiene e'' quello costruito');

-- ============================================================
-- 8) Il conto figlio: il motivo attraverso il padre
-- ============================================================
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT soggetto_id FROM t_x));

SELECT CASE
  WHEN NOT EXISTS (SELECT 1 FROM t_p)
  THEN skip('nessuna seconda utility per l''azienda: il padre non si costruisce', 1)
  ELSE results_eq(
    $$ SELECT g.ba_fatturazione_id, g.emissione_blocco_reason, g.emissione_blocco_soggetto_id
         FROM vendite.vw_dash_competenza_gruppi g
        WHERE g.commessa_id = (SELECT commessa_id FROM t_cmx)
          AND g.stadio = 'DA_EMETTERE' $$,
    $$ SELECT (SELECT id FROM t_p), 'SOGGETTO_DA_VERIFICARE'::text, (SELECT soggetto_id FROM t_x) $$,
    '8) conto figlio: il conto di fatturazione e'' il padre, e il motivo e il bersaglio ci sono')
END;

-- ============================================================
-- 9-10) Il conto della fattura: quella che c'e', o quella che nascera'
-- ============================================================
-- Un'attivita' EMESSA di X, agganciata alla riga di una fattura sul conto
--   p_ba: la riga entra nello stadio FATTURATA.
CREATE FUNCTION pg_temp.fattura_su(p_attivita_id bigint, p_ba bigint, p_etichetta text)
RETURNS bigint
LANGUAGE plpgsql AS $$
DECLARE
  v_fattura vendite.fatture.id%TYPE;
  v_riga    vendite.fatture_righe.id%TYPE;
BEGIN
  SELECT f.fattura_id INTO v_fattura
    FROM dbops.fn_pgtap_crea_fattura(p_etichetta, 'DRAFT', p_ba) f;

  INSERT INTO vendite.fatture_righe (
      fattura_id, riga_nr, descrizione, qta, prezzo_unitario, imponibile_riga, competenza_dal, competenza_al)
  VALUES (v_fattura, 1, 'pgTAP ' || p_etichetta, 1, 10.00, 10.00,
          script.fn_data_operativa(), script.fn_data_operativa())
  RETURNING id INTO v_riga;

  INSERT INTO vendite.attivita_fatturabili (
      articolo_id, istanza_utility_id, data_attivita, quantita,
      competenza_mese, competenza_dal, competenza_al,
      uom_id, valuta_id, prezzo_unitario, tipo_doc_fiscale_id,
      commessa_id, commessa_attivita_id, fattura_riga_id, billing_account_id)
  SELECT ca.articolo_id, ca.istanza_utility_id, ca.data_attivita, ca.quantita,
         ca.competenza_mese, ca.competenza_dal, ca.competenza_al,
         ca.uom_id, ca.valuta_id, 10.00, ca.tipo_doc_fiscale_id,
         ca.commessa_id, ca.id, v_riga, co.billing_account_id
    FROM vendite.commesse_attivita ca
    JOIN vendite.commesse co ON co.id = ca.commessa_id
   WHERE ca.id = p_attivita_id;

  SET CONSTRAINTS ALL IMMEDIATE;
  RETURN v_fattura;
END
$$;

-- Due attivita' EMESSE dello stesso documento (la stessa provenienza): un gruppo.
CREATE TEMP TABLE t_f1 AS
SELECT * FROM dbops.fn_pgtap_crea_commessa_attivita(
    p_commessa_id       => (SELECT commessa_id FROM t_cmx),
    p_stato_emissione   => 'EMESSA',
    p_chiave_etichetta  => 'f1');

CREATE TEMP TABLE t_f2 AS
SELECT * FROM dbops.fn_pgtap_crea_commessa_attivita(
    p_commessa_id       => (SELECT commessa_id FROM t_cmx),
    p_sorgente_codice   => (SELECT s.codice_interno FROM config.sorgenti s
                             JOIN vendite.commesse_attivita ca ON ca.sorgente_tipo_id = s.id
                            WHERE ca.id = (SELECT attivita_id FROM t_f1)),
    p_sorgente_chiave   => (SELECT ca.sorgente_id::text FROM vendite.commesse_attivita ca
                            WHERE ca.id = (SELECT attivita_id FROM t_f1)),
    p_stato_emissione   => 'EMESSA',
    p_chiave_etichetta  => 'f2');

-- La prima fattura va al padre P, com'era quando e' nata; poi il padre si
--   toglie e la seconda va al conto X.
CREATE TEMP TABLE t_fatt AS
SELECT 'f1'::text AS chi,
       CASE WHEN EXISTS (SELECT 1 FROM t_p)
            THEN pg_temp.fattura_su((SELECT attivita_id FROM t_f1), (SELECT id FROM t_p), 'cruscotto f1')
       END AS fattura_id;

UPDATE anagrafiche.billing_account
   SET parent_account_id = NULL
 WHERE id = (SELECT billing_account_id FROM t_x)
   AND EXISTS (SELECT 1 FROM t_p);

INSERT INTO t_fatt
SELECT 'f2', CASE WHEN EXISTS (SELECT 1 FROM t_p)
                  THEN pg_temp.fattura_su((SELECT attivita_id FROM t_f2), (SELECT billing_account_id FROM t_x), 'cruscotto f2')
             END;

SELECT CASE
  WHEN NOT EXISTS (SELECT 1 FROM t_p)
  THEN skip('nessuna seconda utility per l''azienda: il padre non si costruisce', 1)
  ELSE results_eq(
    $$ SELECT g.ba_fatturazione_id, g.n_attivita::int
         FROM vendite.vw_dash_competenza_gruppi g
        WHERE g.commessa_id = (SELECT commessa_id FROM t_cmx)
          AND g.stadio = 'FATTURATA'
        ORDER BY g.ba_fatturazione_id $$,
    $$ SELECT b, 1 FROM unnest(ARRAY[(SELECT id FROM t_p), (SELECT billing_account_id FROM t_x)]) b ORDER BY b $$,
    '9) gruppo fatturato: il conto della fattura vera (il padre di allora per la prima), due conti su due righe')
END;

SELECT CASE
  WHEN NOT EXISTS (SELECT 1 FROM t_p)
  THEN skip('nessuna seconda utility per l''azienda: il padre non si costruisce', 1)
  ELSE is(
    (SELECT g.ba_fatturazione_id
       FROM vendite.vw_dash_competenza_gruppi g
      WHERE g.commessa_id = (SELECT commessa_id FROM t_cmx)
        AND g.stadio = 'DA_EMETTERE'),
    (SELECT billing_account_id FROM t_x),
    '10) gruppo da emettere: il conto del risolutore, che senza padre e'' il conto della riga')
END;

-- ============================================================
-- La forma
-- ============================================================
-- Il criterio generale e' rls/test-rls-viste-security-invoker (2, 7): qui il
--   caso preciso, perche' la porta e il nucleo hanno lo stesso corpo e la
--   stessa risposta da proprietario, e nessun test di comportamento come owner
--   li distingue.
SELECT is(
  (SELECT array_agg(DISTINCT d.refobjid ORDER BY d.refobjid)
     FROM pg_rewrite rw
     JOIN pg_depend d ON d.classid = 'pg_rewrite'::regclass AND d.objid = rw.oid
    WHERE rw.ev_class = 'vendite.vw_dash_competenza_gruppi'::regclass
      AND d.refclassid = 'pg_proc'::regclass
      AND d.refobjid IN ('anagrafiche.fn_soggetto_da_verificare_del_billing_account(bigint)'::regprocedure,
                         'anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(bigint)'::regprocedure)),
  ARRAY['anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(bigint)'::regprocedure::oid],
  '11) la vista chiama il nucleo INVOKER, non la porta DEFINER');

-- Il nodo si riconosce dal suo Output: una colonna sola, ed e' la funzione. I
--   nodi sopra la riportano fra le altre, quindi contare le occorrenze nel
--   testo del piano non distinguerebbe le due forme.
CREATE TEMP TABLE t_piano (piano jsonb);
DO $piano$
DECLARE
  v_piano json;
BEGIN
  EXECUTE 'EXPLAIN (VERBOSE, FORMAT JSON) SELECT * FROM vendite.vw_dash_competenza_gruppi' INTO v_piano;
  INSERT INTO t_piano VALUES (v_piano::jsonb);
END
$piano$;

SELECT is(
  (SELECT count(*)::int
     FROM t_piano,
          jsonb_path_query(piano, 'strict $.**.Output') AS o(output)
    WHERE jsonb_array_length(o.output) = 1
      AND o.output ->> 0 LIKE '%fn_soggetto_da_verificare_del_billing_account_visibile(%'),
  1,
  '12) il soggetto da verificare si cerca in un nodo solo, una volta per gruppo');

SELECT * FROM finish();
ROLLBACK;
