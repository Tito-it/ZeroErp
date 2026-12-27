-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Verifica guard DEFERRABLE: indirizzi obbligatori per soggetti_ruoli
-- (config.tipi_ruolo_tipi_indirizzo).
-- Catalogo assert (6/6)
--  1) Esiste almeno uno stato in config.stati
--  2) Esiste almeno un tipo_contatto in config.tipi_contatti
--  3) Il fornitore ammette la fatturazione: ogni caso rende obbligatoria quella riga
--  4) Inserimento soggetti_ruoli senza indirizzo obbligatorio: consentito prima del check deferred
--  5) Guard deferred su soggetti_ruoli: blocco a SET CONSTRAINTS ALL IMMEDIATE se manca indirizzo obbligatorio
--  6) Guard deferred su soggetti_ruoli: passa con indirizzo obbligatorio presente
--
-- ------------------------------------------------------------
-- Rev 2026-11-17: via la pulizia iniziale dei soggetti 'TST-RUOLO-IND-*'. I
--   soggetti li costruisce il builder, con un codice suo, e ogni caso chiude
--   in ROLLBACK: non c'e' residuo da cercare.

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
-- ⛔ 2026-09-23: LA RIGA DI CONTESTO NON STA PIU' IN AUTOCOMMIT, sta dentro
--   OGNI caso. Questo file e' multi-transazione per disegno (ogni caso e' un
--   BEGIN … ROLLBACK a se', perche' collauda guard DEFERRABLE), e la riga
--   fuori da una transazione, su un database ricostruito, COSTRUIVA e
--   COMMITTAVA azienda + operatore: un residuo per corsa e una maschera per
--   tutti i file che vengono dopo. Dentro il caso, il mondo si costruisce e il
--   ROLLBACK se lo porta via.
--   ⚠️ `tmp_run_sfx` invece resta fuori, ed e' giusto: e' una TEMP TABLE, non
--   tocca il database condiviso, e dentro un caso il ROLLBACK la cancellerebbe.

SELECT plan(6);
-- =========================================================
-- Precondizioni base
-- =========================================================
CREATE TEMP TABLE tmp_stato_test AS
SELECT id AS stato_id
FROM config.stati
ORDER BY id
LIMIT 1;
SELECT ok(
    (
      SELECT count(*)
      FROM tmp_stato_test
    ) = 1,
    'Esiste almeno uno stato in config.stati'
  );
CREATE TEMP TABLE tmp_tipo_contatto_test AS
SELECT id AS tipo_contatto_id
FROM config.tipi_contatti
ORDER BY id
LIMIT 1;
SELECT ok(
    (
      SELECT count(*)
      FROM tmp_tipo_contatto_test
    ) = 1,
    'Esiste almeno un tipo_contatto in config.tipi_contatti'
  );
CREATE TEMP TABLE tmp_regola_ruolo_required AS
SELECT m.tipo_ruolo_id,
  m.tipo_indirizzo_id
FROM config.tipi_ruolo_tipi_indirizzo m
-- Rev 2026-12-26 (20261226-17): il fornitore. Il guard e' lo stesso per ogni ruolo; un ruolo
--   cliente senza conto e' di nessuna azienda, e un operatore non ne scrive gli indirizzi.
WHERE m.tipo_ruolo_id = (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'FO')
  -- Rev 2026-12-27 (brief-db-fornitore-per-azienda §9.8): nessun tipo e' piu' obbligatorio per il
  --   fornitore. Che la riga sia obbligatoria lo costruisce ogni caso, nella sua transazione.
  AND m.tipo_indirizzo_id = (SELECT ti.id FROM config.tipi_indirizzi ti WHERE ti.codice_interno = 'FATT')
  AND m.attivo = TRUE
  AND (
    m.valido_dal IS NULL
    OR m.valido_dal <= script.fn_data_operativa()
  )
  AND (
    m.valido_al IS NULL
    OR m.valido_al >= script.fn_data_operativa()
  )
ORDER BY m.tipo_ruolo_id,
  m.tipo_indirizzo_id
LIMIT 1;
SELECT ok(
    (
      SELECT count(*)
      FROM tmp_regola_ruolo_required
    ) = 1,
    'Il fornitore ammette la fatturazione in config.tipi_ruolo_tipi_indirizzo'
  );
-- Rev 2026-11-18 (brief-db-fornitore-privato-indirizzi §15): via lo stradario
--   e l'upsert su anagrafiche.indirizzi_dettaglio che stavano qui. Erano fuori
--   da ogni transazione, quindi COMMITTAVANO: una riga del dettaglio creata, o
--   una esistente riscritta (ON CONFLICT DO UPDATE), a ogni corsa. L'indirizzo
--   del ruolo del caso 2 si scrive ora in forma libera, nella forma che lo
--   stato pretende (dbops.fn_pgtap_indirizzo_libero_forma), come gli altri pgTAP.
-- =========================================================
-- Caso 1: ruolo senza indirizzo obbligatorio -> blocco deferred
-- =========================================================
BEGIN;

-- Contesto applicativo, dentro il caso (vedi la nota in testa).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- Il requisito del caso: la fatturazione obbligatoria per il fornitore.
UPDATE config.tipi_ruolo_tipi_indirizzo m
   SET obbligatorio = true
  FROM tmp_regola_ruolo_required r
 WHERE m.tipo_ruolo_id = r.tipo_ruolo_id AND m.tipo_indirizzo_id = r.tipo_indirizzo_id;
-- ⚠️ E LA FINESTRA DIFFERITA SI RIAPRE, DICHIARANDOLO. La riga di contesto,
--   quando COSTRUISCE il mondo (database ricostruito), esce con i vincoli
--   IMMEDIATE come ogni helper: questo caso invece si regge sulla finestra
--   differita — inserisce l'incompleto e forza IMMEDIATE dentro throws_ok.
--   Contare sulla finestra «di default» e' verde su dev e rosso in CI.
-- Il privato, gia' completo dei suoi indirizzi e del contatto, dal builder
--   (rev 2026-11-17, brief-db-fornitore-privato-indirizzi §10.3): il caso
--   isola il guard del RUOLO, e il soggetto e' il veicolo, non l'oggetto.
--   Prima lo costruiva un INSERT diretto su anagrafiche.soggetti, accanto
--   alla madre. Il builder richiude la finestra differita uscendo: il caso
--   la riapre subito dopo, perche' si regge su di essa.
CREATE TEMP TABLE tmp_soggetto_ruolo_err AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Test', 'Ruolo ERR') AS id;
SET CONSTRAINTS ALL DEFERRED;

SELECT lives_ok(
    $$
    INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id)
    SELECT s.id,
      r.tipo_ruolo_id
    FROM tmp_soggetto_ruolo_err s
      JOIN tmp_regola_ruolo_required r ON TRUE;
$$,
'Insert soggetti_ruoli senza indirizzo: passa prima del check deferred'
);
SELECT throws_ok(
    $$
    SET CONSTRAINTS ALL IMMEDIATE;
$$,
NULL,
NULL,
'Senza indirizzo obbligatorio, il guard su soggetti_ruoli blocca a SET CONSTRAINTS'
);
ROLLBACK;
-- =========================================================
-- Caso 2: ruolo con indirizzo obbligatorio -> ok
-- =========================================================
BEGIN;

-- Contesto applicativo, dentro il caso (vedi la nota in testa).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- Il requisito del caso: la fatturazione obbligatoria per il fornitore.
UPDATE config.tipi_ruolo_tipi_indirizzo m
   SET obbligatorio = true
  FROM tmp_regola_ruolo_required r
 WHERE m.tipo_ruolo_id = r.tipo_ruolo_id AND m.tipo_indirizzo_id = r.tipo_indirizzo_id;
-- ⚠️ E LA FINESTRA DIFFERITA SI RIAPRE, DICHIARANDOLO. La riga di contesto,
--   quando COSTRUISCE il mondo (database ricostruito), esce con i vincoli
--   IMMEDIATE come ogni helper: questo caso invece si regge sulla finestra
--   differita — inserisce l'incompleto e forza IMMEDIATE dentro throws_ok.
--   Contare sulla finestra «di default» e' verde su dev e rosso in CI.
-- Il privato, gia' completo dei suoi indirizzi e del contatto, dal builder
--   (rev 2026-11-17, brief-db-fornitore-privato-indirizzi §10.3): il caso
--   isola il guard del RUOLO, e il soggetto e' il veicolo, non l'oggetto.
--   Prima lo costruiva un INSERT diretto su anagrafiche.soggetti, accanto
--   alla madre. Il builder richiude la finestra differita uscendo: il caso
--   la riapre subito dopo, perche' si regge su di essa.
CREATE TEMP TABLE tmp_soggetto_ruolo_ok AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Test', 'Ruolo OK') AS id;
SET CONSTRAINTS ALL DEFERRED;

WITH ins_role AS (
  INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id)
  SELECT s.id,
    r.tipo_ruolo_id
  FROM tmp_soggetto_ruolo_ok s
    JOIN tmp_regola_ruolo_required r ON TRUE
  RETURNING id
)
SELECT * INTO TEMP TABLE tmp_ruolo_ok
FROM ins_role;
INSERT INTO anagrafiche.indirizzi (
    soggetto_ruolo_id,
    tipo_indirizzo_id,
    indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code)
SELECT r.id,
  rr.tipo_indirizzo_id,
  'Via pgTAP ruolo required 1', sg.stato_id, f.comune_id, f.codice_postale_id, f.locality, f.postal_code
FROM tmp_ruolo_ok r
  JOIN tmp_regola_ruolo_required rr ON TRUE
  JOIN tmp_soggetto_ruolo_ok so ON TRUE
  JOIN anagrafiche.soggetti sg ON sg.id = so.id
  CROSS JOIN LATERAL dbops.fn_pgtap_indirizzo_libero_forma(sg.stato_id) f;
SELECT lives_ok(
    $$
    SET CONSTRAINTS ALL IMMEDIATE;
$$,
'Con indirizzo obbligatorio presente, il guard su soggetti_ruoli passa'
);
ROLLBACK;
SELECT *
FROM finish();
