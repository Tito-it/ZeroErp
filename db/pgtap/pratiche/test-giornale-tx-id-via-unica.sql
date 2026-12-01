-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il tx_id del giornale pratiche lo assegna una via sola,
--       dbops.trgfn_tx_id_managed sul giornale
--
-- Elenco test (plan 9):
-- 1) PRATICA_CREATA porta il tx_id della transazione in cui nasce la pratica
-- 2) STATO_CAMBIATO in una seconda transazione porta il tx_id di quella, non
--    quello con cui la pratica e' nata. Dal 20261128-33 anche la pratica
--    aggiornata porta l'id della seconda: il presidio della via unica e' il 9
-- 3) PRIORITA_CAMBIATA nella seconda transazione: idem
-- 4) la sospensione registrata con un tx_id fuori registro lo tiene su di se'...
-- 5) ...e SOSPENSIONE_REGISTRATA non lo eredita: porta l'id della transazione
-- 6) SOSPENSIONE_CHIUSA in una terza transazione porta il tx_id di quella
-- 7) ogni riga di giornale della pratica di prova ha un tx_id del registro
-- 8) [forma] il presidio vede gli scrittori del giornale (non elenca a vuoto)
-- 9) [forma] nessuna funzione che scrive nel giornale nomina tx_id nella
--    lista colonne del suo INSERT
--
-- Scopo:
--  - presidiare la regola «il tx_id del giornale non lo passa chi scrive»:
--    ogni riga prende l'id della transazione in cui l'evento accade, dalla
--    regola di tutte le tabelle tracciate (id di sessione registrato);
--  - le «transazioni» del test sono tre id registrati in dbops.transaction_ids
--    e pubblicati a turno nella GUC dbops.tx_id: e' cio' che il trigger legge.
--    Il canale di log non serve, e il test gira uguale in CI.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

-- ============================================================
-- Fixture
-- ============================================================

-- Il bypass della timbratura spento: il trigger deve passare dal registro.
SET LOCAL myapp.bypass_tx_id_check = 'false';

-- Tre transazioni registrate, e un id che nel registro non c'e'.
CREATE TEMP TABLE tmp_gtx_tx (
  ordine smallint PRIMARY KEY,
  tx_id  uuid NOT NULL
);
WITH ins AS (
  INSERT INTO dbops.transaction_ids (generating_function, session_info)
  SELECT 'pgtap:test-giornale-tx-id-via-unica', jsonb_build_object('ordine', g)
    FROM generate_series(1, 3) g
  RETURNING id, (session_info ->> 'ordine')::smallint AS ordine
)
INSERT INTO tmp_gtx_tx (ordine, tx_id)
SELECT ordine, id FROM ins;

CREATE TEMP TABLE tmp_gtx_fuori_registro AS
SELECT gen_random_uuid() AS tx_id;

CREATE TEMP TABLE tmp_gtx_refs AS
SELECT
  script.fn_pgtap_emittente_operatore() AS emittente_id,
  (SELECT id FROM config.stati_pratiche   WHERE codice_interno = 'BOZZA')   AS stato_bozza_id,
  (SELECT id FROM config.stati_pratiche   WHERE codice_interno = 'APERTA')  AS stato_aperta_id,
  (SELECT id FROM config.priorita_pratiche WHERE codice_interno = 'NORMALE') AS priorita_normale_id,
  (SELECT id FROM config.priorita_pratiche WHERE codice_interno = 'ALTA')    AS priorita_alta_id;

-- Tipo prestazione di prova: senza template, la pratica nasce senza flussi.
CREATE TEMP TABLE tmp_gtx_tp AS
WITH ins AS (
  INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
  VALUES ('TEST_GIORNALE_TXID', 'TEST_GIORNALE_TXID', 'Tipo di prova: tx_id del giornale', true)
  ON CONFLICT (codice_interno) DO UPDATE SET descrizione = EXCLUDED.descrizione
  RETURNING id
)
SELECT id AS tp_id FROM ins;

-- ── Transazione 1: nasce la pratica ─────────────────────────
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_gtx_tx WHERE ordine = 1), true);

CREATE TEMP TABLE tmp_gtx_pratica AS
WITH ins AS (
  INSERT INTO pratiche.pratiche (
    emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id
  ) VALUES (
    (SELECT emittente_id FROM tmp_gtx_refs),
    (SELECT tp_id FROM tmp_gtx_tp),
    (SELECT stato_bozza_id FROM tmp_gtx_refs),
    (SELECT priorita_normale_id FROM tmp_gtx_refs)
  )
  RETURNING id, tx_id
)
SELECT id AS pratica_id, tx_id AS pratica_tx_id FROM ins;

-- ============================================================
-- Asserzioni
-- ============================================================

SELECT is(
  (SELECT g.tx_id FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND g.azione = 'PRATICA_CREATA'),
  (SELECT tx_id FROM tmp_gtx_tx WHERE ordine = 1),
  '1. PRATICA_CREATA porta il tx_id della transazione in cui nasce la pratica'
);

-- ── Transazione 2: lo stato e la priorita' cambiano ─────────
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_gtx_tx WHERE ordine = 2), true);

UPDATE pratiche.pratiche
   SET stato_id = (SELECT stato_aperta_id FROM tmp_gtx_refs)
 WHERE id = (SELECT pratica_id FROM tmp_gtx_pratica);

-- Fino al 20261128-33 la pratica aggiornata nella transazione 2 teneva il
-- tx_id della nascita, e il giornale che lo copiava correlava l'evento alla
-- transazione sbagliata. Ora la pratica porta la 2, e copiarlo darebbe lo
-- stesso risultato: che il giornale non lo copi lo presidia il test 9.
SELECT is(
  (SELECT g.tx_id FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND g.azione = 'STATO_CAMBIATO'),
  (SELECT tx_id FROM tmp_gtx_tx WHERE ordine = 2),
  '2. STATO_CAMBIATO porta il tx_id della sua transazione, non quello della pratica'
);

UPDATE pratiche.pratiche
   SET priorita_id = (SELECT priorita_alta_id FROM tmp_gtx_refs)
 WHERE id = (SELECT pratica_id FROM tmp_gtx_pratica);

SELECT is(
  (SELECT g.tx_id FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND g.azione = 'PRIORITA_CAMBIATA'),
  (SELECT tx_id FROM tmp_gtx_tx WHERE ordine = 2),
  '3. PRIORITA_CAMBIATA porta il tx_id della sua transazione'
);

-- La sospensione arriva con un tx_id suo, che nel registro non c'e': il
-- trigger della sospensione lo tiene (uscita anticipata). Il giornale no.
-- Parte da ieri: in una transazione sola now() non cambia, e una chiusura a
-- now() su un inizio a now() e' un periodo vuoto (chk_sospensioni_data_fine).
CREATE TEMP TABLE tmp_gtx_sosp AS
WITH ins AS (
  INSERT INTO pratiche.sospensioni (pratica_id, flusso_id, data_inizio, motivo, tx_id)
  VALUES (
    (SELECT pratica_id FROM tmp_gtx_pratica),
    NULL,
    now() - interval '1 day',
    'Prova tx_id del giornale',
    (SELECT tx_id FROM tmp_gtx_fuori_registro)
  )
  RETURNING id, tx_id
)
SELECT id AS sosp_id, tx_id AS sosp_tx_id FROM ins;

SELECT is(
  (SELECT sosp_tx_id FROM tmp_gtx_sosp),
  (SELECT tx_id FROM tmp_gtx_fuori_registro),
  '4. La sospensione tiene il tx_id con cui e'' stata scritta (fixture del caso)'
);

SELECT is(
  (SELECT g.tx_id FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND g.azione = 'SOSPENSIONE_REGISTRATA'),
  (SELECT tx_id FROM tmp_gtx_tx WHERE ordine = 2),
  '5. SOSPENSIONE_REGISTRATA porta il tx_id della transazione, non quello fuori registro della sospensione'
);

-- ── Transazione 3: la sospensione si chiude ─────────────────
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_gtx_tx WHERE ordine = 3), true);

UPDATE pratiche.sospensioni
   SET data_fine = now()
 WHERE id = (SELECT sosp_id FROM tmp_gtx_sosp);

SELECT is(
  (SELECT g.tx_id FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND g.azione = 'SOSPENSIONE_CHIUSA'),
  (SELECT tx_id FROM tmp_gtx_tx WHERE ordine = 3),
  '6. SOSPENSIONE_CHIUSA porta il tx_id della transazione in cui si chiude'
);

-- Tutte le righe della pratica di prova, comprese quelle che scrivono gli
-- effetti della sospensione (cambi di stato propagati): nessuna fuori registro.
SELECT is(
  (SELECT array_agg(g.azione::text ORDER BY g.id)
     FROM pratiche.giornale g
    WHERE g.pratica_id = (SELECT pratica_id FROM tmp_gtx_pratica)
      AND NOT EXISTS (SELECT 1 FROM dbops.transaction_ids t WHERE t.id = g.tx_id)),
  NULL::text[],
  '7. Ogni riga di giornale della pratica di prova ha un tx_id del registro'
);

-- ── La forma: chi scrive nel giornale non passa il tx_id ─────
-- Sul testo sorgente (prosrc), che non dipende dal search_path. Si leggono
-- tutti gli schemi: chi scrive nel giornale puo' stare ovunque.
CREATE TEMP TABLE tmp_gtx_scrittori AS
SELECT n.nspname || '.' || p.proname AS funzione,
       p.prosrc ~* 'INSERT\s+INTO\s+pratiche\.giornale\s*\([^)]*\mtx_id\M' AS passa_tx_id
  FROM pg_catalog.pg_proc p
  JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
 WHERE p.prosrc ~* 'INSERT\s+INTO\s+pratiche\.giornale\M';

-- Un presidio che non trova nessuno scrittore e' verde per sottrazione.
SELECT ok(
  (SELECT bool_or(funzione = 'pratiche.trgfn_sospensioni_giornale_ins')
      AND bool_or(funzione = 'pratiche.fn_log_evento_dominio')
     FROM tmp_gtx_scrittori),
  '8. Il presidio di forma vede gli scrittori del giornale'
);

SELECT is(
  (SELECT array_agg(funzione ORDER BY funzione) FROM tmp_gtx_scrittori WHERE passa_tx_id),
  NULL::text[],
  '9. Nessuna funzione che scrive nel giornale nomina tx_id nella lista colonne del suo INSERT'
);

SELECT * FROM finish();
ROLLBACK;
