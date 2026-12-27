-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- La coda di lavoro propone solo gli step che chi guarda puo' prendere
--   20261227-42, -59. Brief: brief-db-richiesta-all-amministratore §7.6.
--
--   Tipo di pratica NON riservato, sei step: per ognuno dei tre livelli da
--   prendere (competenza, reparto, libero) uno normale e uno che chiede
--   SUPER_ADMIN. Due pratiche, una in carico a un operatore e una a un
--   SUPER_ADMIN: stesso reparto, stesse competenze.
--
--   1  l'operatore vede i tre livelli, e nessuno step riservato
--   2  il SUPER_ADMIN vede i tre livelli, coi normali e coi riservati
--   3  la coda e la presa in carico dicono la stessa cosa: cio' che la coda
--      propone all'operatore si prende, e il riservato che non propone no
--   4  uno step riservato gia' assegnato resta nella coda di chi ce l'ha,
--      anche se perde il profilo
--   5  e gli altri riservati spariscono dalla sua coda
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(5);

-- ⛔ Cio' che il builder scrive si legge in un'istruzione separata.
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('coda operatore', false);
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('coda amministratore', true);
CREATE TEMP TABLE _chi AS
SELECT 'op'::text AS chi, risorsa_umana_id, identita_id FROM _op
UNION ALL SELECT 'sa', risorsa_umana_id, identita_id FROM _sa;

CREATE TEMP TABLE _uo AS
WITH ins AS (
    INSERT INTO config.unita_organizzative (codice, codice_interno, descrizione, attivo)
    VALUES ('TEST_CPR', 'TEST_CPR', 'Reparto test profilo richiesto', true) RETURNING id)
SELECT id FROM ins;
UPDATE anagrafiche.risorse_umane SET unita_organizzativa_id = (SELECT id FROM _uo)
 WHERE id IN (SELECT risorsa_umana_id FROM _chi);

CREATE TEMP TABLE _tp AS
WITH ins AS (
    INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
    VALUES ('TEST_CPR', 'TEST_CPR', 'Tipo test profilo richiesto', true) RETURNING id)
SELECT id FROM ins;

CREATE TEMP TABLE _step AS
WITH ins AS (
    INSERT INTO pratiche.template_flussi
           (tipo_prestazione_id, codice, descrizione, sequenza, obbligatorio, attivo, profilo_richiesto)
    SELECT (SELECT id FROM _tp), l.livello || CASE WHEN r.riservato THEN '_RIS' ELSE '_NOR' END,
           'Step ' || l.livello, 10, false, true,
           CASE WHEN r.riservato THEN 'SUPER_ADMIN'::config.tipo_profilo_accesso END
      FROM (VALUES ('COMPETENZA'), ('REPARTO'), ('LIBERO')) l(livello),
           (VALUES (true), (false)) r(riservato)
    RETURNING id, codice, profilo_richiesto)
SELECT id, split_part(codice, '_', 1) AS livello, profilo_richiesto IS NOT NULL AS riservato FROM ins;

INSERT INTO pratiche.competenze_flussi (template_flusso_id, unita_organizzativa_id, risorsa_umana_id, attivo)
SELECT s.id, (SELECT id FROM _uo), c.risorsa_umana_id, true
  FROM _step s, _chi c WHERE s.livello = 'COMPETENZA';

CREATE TEMP TABLE _pratica AS
SELECT c.chi, pratiche.fn_crea_pratica(script.fn_pgtap_emittente_operatore(), (SELECT id FROM _tp)) AS id
  FROM _chi c;
UPDATE pratiche.pratiche p SET risorsa_umana_id = c.risorsa_umana_id
  FROM _pratica t JOIN _chi c USING (chi) WHERE p.id = t.id;

INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id, unita_organizzativa_id)
SELECT p.id, s.id, sf.id, CASE WHEN s.livello = 'REPARTO' THEN (SELECT id FROM _uo) END
  FROM _pratica p, _step s, config.stati_flussi_pratiche sf
 WHERE sf.codice_interno = 'DA_ESEGUIRE';

-- La coda di uno dei due, sui soli flussi della prova.
CREATE FUNCTION pg_temp.coda(p_chi text)
RETURNS TABLE (livello text, riservato boolean, flusso_id bigint) LANGUAGE sql AS $$
    SELECT q.livello, s.riservato, q.flusso_id
      FROM pratiche.fn_coda_lavoro_operatore(
               (SELECT risorsa_umana_id FROM _chi WHERE chi = p_chi), script.fn_pgtap_emittente_operatore()) q
      JOIN pratiche.flussi f ON f.id = q.flusso_id
      JOIN _step s ON s.id = f.template_flusso_id $$;

SELECT results_eq(
    $$SELECT livello, riservato, count(*)::int FROM pg_temp.coda('op') GROUP BY 1, 2 ORDER BY 1, 2$$,
    $$VALUES ('COMPETENZA', false, 2), ('LIBERO', false, 1), ('REPARTO', false, 2)$$,
    '1. l''operatore vede i tre livelli, senza gli step riservati');
SELECT results_eq(
    $$SELECT livello, riservato, count(*)::int FROM pg_temp.coda('sa') GROUP BY 1, 2 ORDER BY 1, 2$$,
    $$VALUES ('COMPETENZA', false, 2), ('COMPETENZA', true, 2), ('LIBERO', false, 1), ('LIBERO', true, 1),
             ('REPARTO', false, 2), ('REPARTO', true, 2)$$,
    '2. il SUPER_ADMIN vede anche i riservati');

-- Prova a prendere ogni flusso delle due pratiche come l'operatore. La presa di
--   un flusso senza reparto ne' competenze e' libera anche fuori dalla propria
--   pratica: la coda lo tace per non fare rumore, quindi qui non si confronta.
CREATE TEMP TABLE _presa (flusso_id bigint, preso boolean);
CREATE TEMP TABLE _coda_op AS SELECT flusso_id FROM pg_temp.coda('op');
DO $presa$
DECLARE r record;
BEGIN
    FOR r IN SELECT f.id FROM pratiche.flussi f WHERE f.pratica_id IN (SELECT id FROM _pratica) LOOP
        BEGIN
            PERFORM pratiche.fn_prendi_in_carico_flusso(r.id, (SELECT risorsa_umana_id FROM _chi WHERE chi = 'op'));
            INSERT INTO _presa VALUES (r.id, true);
        EXCEPTION WHEN raise_exception THEN
            INSERT INTO _presa VALUES (r.id, false);
        END;
    END LOOP;
END
$presa$;
SELECT is_empty(
    $$SELECT s.livello, s.riservato, x.preso, c.flusso_id IS NOT NULL AS in_coda
        FROM _presa x
        JOIN pratiche.flussi f ON f.id = x.flusso_id
        JOIN _step s ON s.id = f.template_flusso_id
        LEFT JOIN _coda_op c ON c.flusso_id = x.flusso_id
       WHERE x.preso <> NOT s.riservato
          OR (c.flusso_id IS NOT NULL AND NOT x.preso)$$,
    '3. cio'' che la coda propone si prende, e un riservato no');

-- Il SUPER_ADMIN ne prende uno, poi perde il profilo.
CREATE TEMP TABLE _suo AS
SELECT min(flusso_id) AS flusso_id FROM pg_temp.coda('sa') WHERE livello = 'COMPETENZA' AND riservato;
DO $perde$
DECLARE v_prima jsonb;
BEGIN
    PERFORM pratiche.fn_prendi_in_carico_flusso(
        (SELECT flusso_id FROM _suo), (SELECT risorsa_umana_id FROM _chi WHERE chi = 'sa'));
    v_prima := dbops.fn_pgtap_entra_come_super_admin('coda');
    PERFORM config.fn_slega_profilo_identita(b.profilo_accesso_id, b.identita_digitale_id)
       FROM config.profili_accesso_bindings b
      WHERE b.identita_digitale_id = (SELECT identita_id FROM _chi WHERE chi = 'sa');
    PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);
END $perde$;
SELECT is(
    (SELECT livello FROM pg_temp.coda('sa') WHERE flusso_id = (SELECT flusso_id FROM _suo)),
    'ASSEGNATO', '4. cio'' che ha gia'' in carico resta nella sua coda');
SELECT is(
    (SELECT count(*)::int FROM pg_temp.coda('sa') WHERE riservato AND livello <> 'ASSEGNATO'),
    0, '5. e gli altri riservati non gli si propongono piu''');

SELECT * FROM finish();

ROLLBACK;
