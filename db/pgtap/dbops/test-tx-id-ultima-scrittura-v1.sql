-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il tx_id di una riga e' la transazione della sua ULTIMA scrittura
--       (dbops.trgfn_tx_id_managed)
-- Brief: brief-db-tx-id-segue-ultima-modifica.md §6
--
-- Elenco test (plan 12):
--  1) INSERT nella transazione 1: la riga porta l'id della 1
--  2) UPDATE nella transazione 2 che non scrive tx_id: la riga porta l'id della 2
--  3) ⭐ la proprieta' del modello: nella transazione 2 un INSERT su una tabella e
--     l'UPDATE di una riga nata nella 1 su un'altra tabella portano lo stesso id
--  4) UPDATE che scrive un tx_id DIVERSO dal vecchio: lo tiene
--  5) UPDATE che scrive tx_id = NULL: riceve l'id della transazione in corso
--  6) UPDATE che riscrive lo STESSO tx_id che la riga ha: non si distingue da
--     uno che non lo scrive, e riceve l'id della transazione in corso (il limite
--     dichiarato del modello)
--  7) UPDATE con tx_id diverso e GUC avvelenata: lo tiene (uscita in testa)
--  8) UPDATE senza bypass e con la GUC su un id NON registrato: la sentinella,
--     come un INSERT
--  9) UPDATE col bypass acceso e senza id di sessione: la sentinella, come un
--     INSERT
-- 10) INSERT con tx_id esplicito: lo tiene (invariato)
-- 11) [forma] l'uscita in testa e' quella nuova, e precede la lettura di
--     config.parameters
-- 12) [forma] su ogni tabella con storico e tx_id, il trigger del tx_id scatta
--     prima di quello dello storico, che fotografa NEW (BEFORE UPDATE)
--
-- Scopo:
--  - le «transazioni» del test sono id registrati in dbops.transaction_ids e
--    pubblicati a turno nella GUC dbops.tx_id: e' cio' che il trigger legge.
--    Il canale di log non serve, e il test gira uguale in CI;
--  - i veicoli sono due tabelle temporanee col trigger montato come lo monta il
--    framework (BEFORE INSERT OR UPDATE, FOR EACH ROW): il test collauda il
--    trigger, non una tabella, e si fabbrica i soggetti da se'.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che finisce in ROLLBACK scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- Come l'applicazione: ruolo OPERATORE, RLS attiva.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(12);

-- ============================================================
-- Fixture
-- ============================================================

-- Il bypass spento: il trigger deve passare dal registro.
SET LOCAL myapp.bypass_tx_id_check = 'false';
-- Niente canale di log: nessun ramo del test deve arrivare a crearne uno.
SET LOCAL myapp.dblink_log_connection = '';

-- Tre transazioni registrate.
CREATE TEMP TABLE tmp_tus_tx (
  ordine smallint PRIMARY KEY,
  tx_id  uuid NOT NULL
);
WITH ins AS (
  INSERT INTO dbops.transaction_ids (generating_function, session_info)
  SELECT 'pgtap:test-tx-id-ultima-scrittura', jsonb_build_object('ordine', g)
    FROM generate_series(1, 3) g
  RETURNING id, (session_info ->> 'ordine')::smallint AS ordine
)
INSERT INTO tmp_tus_tx (ordine, tx_id)
SELECT ordine, id FROM ins;

-- Un id esplicito del chiamante, e uno che nel registro non c'e'.
CREATE TEMP TABLE tmp_tus_id AS
SELECT '00000000-0000-4000-8000-0000000000e2'::uuid AS esplicito,
       '00000000-0000-4000-8000-00000000dead'::uuid AS fuori_registro;

-- I due veicoli.
CREATE TEMP TABLE tmp_tus_a (
  codice text PRIMARY KEY,
  valore int  NOT NULL DEFAULT 0,
  tx_id  uuid NULL
);
CREATE TRIGGER trg_tmp_tus_a_gen_tx_id_ins_upd
  BEFORE INSERT OR UPDATE ON pg_temp.tmp_tus_a
  FOR EACH ROW EXECUTE FUNCTION dbops.trgfn_tx_id_managed();

CREATE TEMP TABLE tmp_tus_b (
  codice text PRIMARY KEY,
  tx_id  uuid NULL
);
CREATE TRIGGER trg_tmp_tus_b_gen_tx_id_ins_upd
  BEFORE INSERT OR UPDATE ON pg_temp.tmp_tus_b
  FOR EACH ROW EXECUTE FUNCTION dbops.trgfn_tx_id_managed();

-- ============================================================
-- Transazione 1: nascono le righe
-- ============================================================
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_tus_tx WHERE ordine = 1), true);

INSERT INTO pg_temp.tmp_tus_a (codice)
VALUES ('R1'), ('R_ESPL'), ('R_AVV'), ('R_NULL'), ('R_STESSO'), ('R_NONREG'), ('R_BYPASS');

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R1'),
  (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 1),
  '1) INSERT nella transazione 1: la riga porta l''id della 1'
);

-- ============================================================
-- Transazione 2: la riga cambia, un'altra tabella riceve una riga nuova
-- ============================================================
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_tus_tx WHERE ordine = 2), true);

UPDATE pg_temp.tmp_tus_a SET valore = 1 WHERE codice = 'R1';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R1'),
  (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 2),
  '2) UPDATE nella transazione 2 che non scrive tx_id: la riga porta l''id della 2, non quello della nascita'
);

INSERT INTO pg_temp.tmp_tus_b (codice) VALUES ('B1');

SELECT is(
  (SELECT array_agg(DISTINCT x.tx_id)
     FROM (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R1'
           UNION ALL
           SELECT tx_id FROM pg_temp.tmp_tus_b WHERE codice = 'B1') x),
  ARRAY[(SELECT tx_id FROM tmp_tus_tx WHERE ordine = 2)],
  '3) Nella stessa transazione la riga inserita e la riga aggiornata, su due tabelle, portano lo stesso id'
);

UPDATE pg_temp.tmp_tus_a
   SET valore = 1, tx_id = (SELECT esplicito FROM tmp_tus_id)
 WHERE codice = 'R_ESPL';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_ESPL'),
  (SELECT esplicito FROM tmp_tus_id),
  '4) UPDATE che scrive un tx_id diverso dal vecchio: lo tiene'
);

UPDATE pg_temp.tmp_tus_a SET valore = 1, tx_id = NULL WHERE codice = 'R_NULL';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_NULL'),
  (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 2),
  '5) UPDATE che scrive tx_id = NULL: riceve l''id della transazione in corso'
);

UPDATE pg_temp.tmp_tus_a SET valore = 1, tx_id = tx_id WHERE codice = 'R_STESSO';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_STESSO'),
  (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 2),
  '6) UPDATE che riscrive lo stesso tx_id: non si distingue da uno che non lo scrive, prende la transazione in corso'
);

-- ============================================================
-- La GUC su un id fuori registro
-- ============================================================
SELECT set_config('dbops.tx_id', (SELECT fuori_registro::text FROM tmp_tus_id), true);

UPDATE pg_temp.tmp_tus_a
   SET valore = 1, tx_id = (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 3)
 WHERE codice = 'R_AVV';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_AVV'),
  (SELECT tx_id FROM tmp_tus_tx WHERE ordine = 3),
  '7) UPDATE con tx_id diverso e GUC avvelenata: il valore scritto non viene contaminato'
);

UPDATE pg_temp.tmp_tus_a SET valore = 1 WHERE codice = 'R_NONREG';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_NONREG'),
  script.uuid_nil(),
  '8) UPDATE con la GUC su un id non registrato: la sentinella, come un INSERT'
);

-- ============================================================
-- Il bypass acceso, senza id di sessione
-- ============================================================
SET LOCAL myapp.bypass_tx_id_check = 'true';
SET LOCAL dbops.tx_id = '';

UPDATE pg_temp.tmp_tus_a SET valore = 1 WHERE codice = 'R_BYPASS';

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_a WHERE codice = 'R_BYPASS'),
  script.uuid_nil(),
  '9) UPDATE col bypass acceso e senza id di sessione: la sentinella, come un INSERT'
);

SET LOCAL myapp.bypass_tx_id_check = 'false';

-- ============================================================
-- L'INSERT con un tx_id esplicito non cambia
-- ============================================================
SELECT set_config('dbops.tx_id', (SELECT tx_id::text FROM tmp_tus_tx WHERE ordine = 3), true);

INSERT INTO pg_temp.tmp_tus_b (codice, tx_id)
SELECT 'B_ESPL', esplicito FROM tmp_tus_id;

SELECT is(
  (SELECT tx_id FROM pg_temp.tmp_tus_b WHERE codice = 'B_ESPL'),
  (SELECT esplicito FROM tmp_tus_id),
  '10) INSERT con tx_id esplicito: lo tiene'
);

-- ============================================================
-- La forma
-- ============================================================

-- L'uscita in testa e' quella che distingue l'UPDATE, e viene prima del
-- lavoro: e' il solo modo di vedere che il lavoro si salta, perche'
-- dall'esterno il risultato e' lo stesso.
SELECT ok(
  strpos(pg_get_functiondef('dbops.trgfn_tx_id_managed()'::regprocedure),
         'NEW.tx_id IS DISTINCT FROM OLD.tx_id') > 0
  AND
  strpos(pg_get_functiondef('dbops.trgfn_tx_id_managed()'::regprocedure),
         'NEW.tx_id IS DISTINCT FROM OLD.tx_id')
  <
  strpos(pg_get_functiondef('dbops.trgfn_tx_id_managed()'::regprocedure),
         'FROM config.parameters'),
  '11) L''uscita in testa distingue l''UPDATE e precede la lettura di config.parameters'
);

-- Lo storico e' BEFORE UPDATE e fotografa NEW: se scattasse prima del trigger
-- del tx_id, la versione nuova porterebbe il tx_id di ieri. I trigger dello
-- stesso momento scattano in ordine di nome, in collazione "C".
-- Un presidio che non trova tabelle e' verde per sottrazione: lo si chiede.
CREATE TEMP TABLE tmp_tus_ordine AS
SELECT s.tgrelid::regclass::text AS tabella,
       (x.tgname COLLATE "C") < (s.tgname COLLATE "C") AS tx_prima
  FROM pg_catalog.pg_trigger s
  JOIN pg_catalog.pg_trigger x
    ON x.tgrelid = s.tgrelid
   AND x.tgfoid  = 'dbops.trgfn_tx_id_managed()'::regprocedure
   AND NOT x.tgisinternal
 WHERE s.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
   AND NOT s.tgisinternal;

SELECT CASE
  WHEN (SELECT count(*) FROM tmp_tus_ordine) = 0
    THEN skip('12) nessuna tabella con storico e tx_id: le automazioni non sono ancora passate (ci_apply)')
  ELSE is(
    (SELECT array_agg(tabella ORDER BY tabella) FROM tmp_tus_ordine WHERE NOT tx_prima),
    NULL::text[],
    '12) Su ogni tabella con storico e tx_id il trigger del tx_id scatta prima di quello dello storico'
  )
END;

SELECT * FROM finish();
ROLLBACK;
