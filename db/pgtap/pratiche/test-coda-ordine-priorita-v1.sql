-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Elenco test (plan 4):
-- 1) La fixture distingue: l'ordine per nome delle priorita' non e' l'ordine
--    per sequenza
-- 2) Ogni flusso della fixture e' in coda, livello ASSEGNATO
-- 3) Dentro il livello la coda ordina per sequenza della priorita', la piu'
--    alta prima
-- 4) A parita' di priorita' viene prima chi ha una scadenza
--
-- Scopo:
--  - pratiche.fn_coda_lavoro_operatore ordina la priorita' con
--    config.priorita_pratiche.sequenza, non col nome del codice (che dava
--    URGENTE, NORMALE, BASSA, ALTA). Una pratica per ogni priorita' attiva del
--    catalogo, ognuna col suo flusso assegnato all'operatore costruito.
--  - Le priorita' si leggono dal catalogo di seed e non si nominano: la regola
--    si prova sulla sequenza. L'asserzione 1 dice se il catalogo sa ancora
--    produrre il caso: se un giorno nome e sequenza concordassero, diventa
--    rossa invece di lasciare le altre verdi a vuoto.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

-- ============================================================
-- Fixture
-- ============================================================
-- L'operatore della coda: una persona con la sua risorsa umana, costruita.
-- ⛔ Cio' che il builder scrive si legge in un'istruzione separata.
CREATE TEMP TABLE tmp_cop_op AS
SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('coda priorita', false);

CREATE TEMP TABLE tmp_cop_refs AS
SELECT
  script.fn_pgtap_emittente_operatore() AS emittente_id,
  (SELECT risorsa_umana_id FROM tmp_cop_op) AS risorsa_id,
  (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'BOZZA') AS st_bozza,
  (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'APERTA') AS st_aperta,
  (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'DA_ESEGUIRE') AS sf_da_eseguire,
  (SELECT max(sequenza) FROM config.priorita_pratiche WHERE attivo) AS sequenza_massima;

CREATE TEMP TABLE tmp_cop_tp AS
WITH ins AS (
  INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
  VALUES ('TEST_COP', 'TEST_COP', 'Tipo test ordine della coda', true)
  RETURNING id
)
SELECT id AS tp_id FROM ins;

-- Non obbligatorio: il test non chiude flussi, e cosi' non dipende
-- dall'auto-chiusura della pratica.
CREATE TEMP TABLE tmp_cop_tf AS
WITH ins AS (
  INSERT INTO pratiche.template_flussi (tipo_prestazione_id, codice, descrizione, sequenza, obbligatorio, attivo)
  VALUES ((SELECT tp_id FROM tmp_cop_tp), 'TEST_COP_STEP', 'Step test ordine della coda', 10, false, true)
  RETURNING id
)
SELECT id AS tf_id FROM ins;

-- Una pratica interna (senza soggetto) per ogni priorita' attiva, senza
-- scadenza. Nascono in BOZZA e passano ad APERTA, come dal percorso vero.
CREATE TEMP TABLE tmp_cop_pratiche AS
WITH ins AS (
  INSERT INTO pratiche.pratiche (emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id)
  SELECT (SELECT emittente_id FROM tmp_cop_refs),
         (SELECT tp_id FROM tmp_cop_tp),
         (SELECT st_bozza FROM tmp_cop_refs),
         pp.id
    FROM config.priorita_pratiche pp
   WHERE pp.attivo
  RETURNING id, priorita_id
)
SELECT id AS pratica_id, priorita_id, false AS con_scadenza FROM ins;

-- In piu', una pratica della priorita' piu' alta CON una scadenza: a parita'
-- di priorita' deve precedere quella senza data.
WITH ins AS (
  INSERT INTO pratiche.pratiche (emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id, data_scadenza)
  SELECT (SELECT emittente_id FROM tmp_cop_refs),
         (SELECT tp_id FROM tmp_cop_tp),
         (SELECT st_bozza FROM tmp_cop_refs),
         pp.id,
         script.fn_data_operativa() + 30
    FROM config.priorita_pratiche pp
   WHERE pp.attivo
     AND pp.sequenza = (SELECT sequenza_massima FROM tmp_cop_refs)
   ORDER BY pp.id
   LIMIT 1
  RETURNING id, priorita_id
)
INSERT INTO tmp_cop_pratiche (pratica_id, priorita_id, con_scadenza)
SELECT id, priorita_id, true FROM ins;

UPDATE pratiche.pratiche
   SET stato_id = (SELECT st_aperta FROM tmp_cop_refs)
 WHERE id IN (SELECT pratica_id FROM tmp_cop_pratiche);

-- I flussi dopo le pratiche, in un'istruzione separata.
CREATE TEMP TABLE tmp_cop_flussi AS
WITH ins AS (
  INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id, risorsa_umana_id, sequenza)
  SELECT p.pratica_id,
         (SELECT tf_id FROM tmp_cop_tf),
         (SELECT sf_da_eseguire FROM tmp_cop_refs),
         (SELECT risorsa_id FROM tmp_cop_refs),
         10
    FROM tmp_cop_pratiche p
  RETURNING id, pratica_id
)
SELECT id AS flusso_id, pratica_id FROM ins;

-- La coda, letta una volta, con la posizione di ogni riga.
CREATE TEMP TABLE tmp_cop_coda AS
SELECT c.ordinality AS posizione,
       c.livello,
       c.flusso_id,
       c.data_scadenza,
       pp.sequenza AS priorita_sequenza
  FROM pratiche.fn_coda_lavoro_operatore(
           (SELECT risorsa_id FROM tmp_cop_refs),
           (SELECT emittente_id FROM tmp_cop_refs)) WITH ORDINALITY c
  JOIN tmp_cop_flussi f ON f.flusso_id = c.flusso_id
  JOIN tmp_cop_pratiche p ON p.pratica_id = f.pratica_id
  JOIN config.priorita_pratiche pp ON pp.id = p.priorita_id;

-- ============================================================
-- Asserzioni
-- ============================================================
SELECT isnt(
  ARRAY(SELECT pp.id FROM config.priorita_pratiche pp WHERE pp.attivo
         ORDER BY pp.codice_interno DESC, pp.id),
  ARRAY(SELECT pp.id FROM config.priorita_pratiche pp WHERE pp.attivo
         ORDER BY pp.sequenza DESC, pp.id),
  '1. Fixture: l''ordine per nome delle priorita'' non e'' quello per sequenza'
);

SELECT is(
  (SELECT count(*) FROM tmp_cop_coda WHERE livello = 'ASSEGNATO'),
  (SELECT count(*) FROM tmp_cop_flussi),
  '2. Ogni flusso della fixture e'' in coda, livello ASSEGNATO'
);

SELECT is(
  ARRAY(SELECT priorita_sequenza FROM tmp_cop_coda ORDER BY posizione),
  ARRAY(SELECT priorita_sequenza FROM tmp_cop_coda ORDER BY priorita_sequenza DESC),
  '3. La coda ordina per sequenza della priorita'', la piu'' alta prima'
);

SELECT ok(
  (SELECT min(posizione) FILTER (WHERE data_scadenza IS NOT NULL)
        < min(posizione) FILTER (WHERE data_scadenza IS NULL)
     FROM tmp_cop_coda
    WHERE priorita_sequenza = (SELECT sequenza_massima FROM tmp_cop_refs)),
  '4. A parita'' di priorita'' viene prima chi ha una scadenza'
);

-- ============================================================
-- Chiusura
-- ============================================================
SELECT * FROM finish();
ROLLBACK;
