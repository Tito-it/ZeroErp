-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Elenco test (plan 9):
-- 1) Fixture: il flusso A e' SOSPESO con una sospensione sua, aperta
-- 2) Sospesa la pratica, sono SOSPESI anche B e C
-- 3) Riattivata la pratica, la pratica e' APERTA
-- 4) B torna DA_ESEGUIRE
-- 5) C, la cui sospensione propria era gia' chiusa, torna DA_ESEGUIRE
-- 6) A resta SOSPESO: ha una sospensione sua ancora aperta
-- 7) La sospensione di A e' ancora aperta
-- 8) Chiusa la sospensione di A, A e' IN_CORSO
-- 9) Sulla pratica non resta nessuna sospensione aperta
--
-- Scopo:
--  - pratiche.trgfn_sospensioni_riattiva: la chiusura della sospensione di una
--    pratica riporta i flussi allo stato di prima, tranne quello che ha una
--    sospensione propria ancora aperta. Prima ripartiva anche lui, e la sua
--    sospensione restava senza fine.
--  - Le scritture seguono quelle del backend: lo stato del flusso o della
--    pratica, poi la riga di sospensione; alla riattivazione del flusso lo
--    stato, poi la chiusura della sospensione.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_srf_refs AS
SELECT
  script.fn_pgtap_emittente_operatore() AS emittente_id,
  (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'BOZZA') AS st_bozza,
  (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'APERTA') AS st_aperta,
  (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'SOSPESA') AS st_sospesa,
  (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'DA_ESEGUIRE') AS sf_da_eseguire,
  (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'IN_CORSO') AS sf_in_corso,
  (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'SOSPESO') AS sf_sospeso,
  (SELECT id FROM config.priorita_pratiche WHERE attivo ORDER BY sequenza, id LIMIT 1) AS priorita_id;

CREATE TEMP TABLE tmp_srf_tp AS
WITH ins AS (
  INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
  VALUES ('TEST_SRF', 'TEST_SRF', 'Tipo test riattivazione e flusso sospeso da solo', true)
  RETURNING id
)
SELECT id AS tp_id FROM ins;

-- Tre step, non obbligatori: il test non chiude flussi.
CREATE TEMP TABLE tmp_srf_tf AS
WITH ins AS (
  INSERT INTO pratiche.template_flussi (tipo_prestazione_id, codice, descrizione, sequenza, obbligatorio, attivo)
  SELECT (SELECT tp_id FROM tmp_srf_tp), 'TEST_SRF_' || s.lettera, 'Step ' || s.lettera, s.sequenza, false, true
    FROM (VALUES ('A', 10), ('B', 20), ('C', 30)) AS s(lettera, sequenza)
  RETURNING id, codice
)
SELECT right(codice, 1) AS lettera, id AS tf_id FROM ins;

-- Pratica interna: nasce in BOZZA e passa ad APERTA.
CREATE TEMP TABLE tmp_srf_pratica AS
WITH ins AS (
  INSERT INTO pratiche.pratiche (emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id)
  VALUES (
    (SELECT emittente_id FROM tmp_srf_refs),
    (SELECT tp_id FROM tmp_srf_tp),
    (SELECT st_bozza FROM tmp_srf_refs),
    (SELECT priorita_id FROM tmp_srf_refs)
  )
  RETURNING id
)
SELECT id AS pratica_id FROM ins;

UPDATE pratiche.pratiche
   SET stato_id = (SELECT st_aperta FROM tmp_srf_refs)
 WHERE id = (SELECT pratica_id FROM tmp_srf_pratica);

CREATE TEMP TABLE tmp_srf_flussi AS
WITH ins AS (
  INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id, sequenza)
  SELECT (SELECT pratica_id FROM tmp_srf_pratica),
         tf.tf_id,
         (SELECT sf_da_eseguire FROM tmp_srf_refs),
         row_number() OVER (ORDER BY tf.lettera) * 10
    FROM tmp_srf_tf tf
  RETURNING id, template_flusso_id
)
SELECT tf.lettera, ins.id AS flusso_id
  FROM ins JOIN tmp_srf_tf tf ON tf.tf_id = ins.template_flusso_id;

-- A: in lavorazione, poi sospeso da solo. La sua sospensione resta aperta.
UPDATE pratiche.flussi
   SET stato_id = (SELECT sf_in_corso FROM tmp_srf_refs)
 WHERE id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A');
UPDATE pratiche.flussi
   SET stato_id = (SELECT sf_sospeso FROM tmp_srf_refs)
 WHERE id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A');
INSERT INTO pratiche.sospensioni (pratica_id, flusso_id, motivo)
VALUES (
  (SELECT pratica_id FROM tmp_srf_pratica),
  (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A'),
  'Test: il flusso A aspetta un documento'
);

-- C: ha avuto una sospensione sua, gia' chiusa. Non deve trattenerlo.
-- clock_timestamp(): il CHECK vuole data_fine > data_inizio, e dentro una
-- transazione now() non avanza.
INSERT INTO pratiche.sospensioni (pratica_id, flusso_id, motivo)
VALUES (
  (SELECT pratica_id FROM tmp_srf_pratica),
  (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'C'),
  'Test: una sospensione del flusso C gia'' finita'
);
UPDATE pratiche.sospensioni
   SET data_fine = clock_timestamp()
 WHERE flusso_id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'C')
   AND data_fine IS NULL;

-- Lo stato di un flusso, per lettera e per codice interno.
CREATE FUNCTION pg_temp.stato_flusso(p_lettera text) RETURNS text
LANGUAGE sql STABLE AS $f$
  SELECT sf.codice_interno::text
    FROM pratiche.flussi f
    JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
   WHERE f.id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = p_lettera)
$f$;

-- ============================================================
-- Asserzioni
-- ============================================================
SELECT ok(
  pg_temp.stato_flusso('A') = 'SOSPESO'
  AND EXISTS (SELECT 1 FROM pratiche.sospensioni s
               WHERE s.flusso_id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A')
                 AND s.data_fine IS NULL),
  '1. Fixture: il flusso A e'' SOSPESO con una sospensione sua, aperta'
);

-- La pratica si sospende: lo stato, poi la riga di sospensione.
UPDATE pratiche.pratiche
   SET stato_id = (SELECT st_sospesa FROM tmp_srf_refs)
 WHERE id = (SELECT pratica_id FROM tmp_srf_pratica);
INSERT INTO pratiche.sospensioni (pratica_id, flusso_id, motivo)
VALUES ((SELECT pratica_id FROM tmp_srf_pratica), NULL, 'Test: la pratica si ferma');

SELECT is(
  ARRAY[pg_temp.stato_flusso('A'), pg_temp.stato_flusso('B'), pg_temp.stato_flusso('C')],
  ARRAY['SOSPESO', 'SOSPESO', 'SOSPESO'],
  '2. Sospesa la pratica, sono SOSPESI anche B e C'
);

-- La pratica si riattiva: si chiude la sua sospensione.
UPDATE pratiche.sospensioni
   SET data_fine = clock_timestamp()
 WHERE pratica_id = (SELECT pratica_id FROM tmp_srf_pratica)
   AND flusso_id IS NULL
   AND data_fine IS NULL;

SELECT is(
  (SELECT sp.codice_interno::text
     FROM pratiche.pratiche p
     JOIN config.stati_pratiche sp ON sp.id = p.stato_id
    WHERE p.id = (SELECT pratica_id FROM tmp_srf_pratica)),
  'APERTA',
  '3. Riattivata la pratica, la pratica e'' APERTA'
);

SELECT is(pg_temp.stato_flusso('B'), 'DA_ESEGUIRE',
  '4. B torna DA_ESEGUIRE');

SELECT is(pg_temp.stato_flusso('C'), 'DA_ESEGUIRE',
  '5. C, la cui sospensione propria era gia'' chiusa, torna DA_ESEGUIRE');

SELECT is(pg_temp.stato_flusso('A'), 'SOSPESO',
  '6. A resta SOSPESO: ha una sospensione sua ancora aperta');

SELECT is(
  (SELECT count(*) FROM pratiche.sospensioni s
    WHERE s.flusso_id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A')
      AND s.data_fine IS NULL),
  1::bigint,
  '7. La sospensione di A e'' ancora aperta'
);

-- Il flusso A si riattiva: lo stato, poi la chiusura della sua sospensione.
UPDATE pratiche.flussi
   SET stato_id = (SELECT sf_in_corso FROM tmp_srf_refs)
 WHERE id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A');
UPDATE pratiche.sospensioni
   SET data_fine = clock_timestamp()
 WHERE flusso_id = (SELECT flusso_id FROM tmp_srf_flussi WHERE lettera = 'A')
   AND data_fine IS NULL;

SELECT is(pg_temp.stato_flusso('A'), 'IN_CORSO',
  '8. Chiusa la sospensione di A, A e'' IN_CORSO');

SELECT is(
  (SELECT count(*) FROM pratiche.sospensioni s
    WHERE s.pratica_id = (SELECT pratica_id FROM tmp_srf_pratica)
      AND s.data_fine IS NULL),
  0::bigint,
  '9. Sulla pratica non resta nessuna sospensione aperta'
);

-- ============================================================
-- Chiusura
-- ============================================================
SELECT * FROM finish();
ROLLBACK;
