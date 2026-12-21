-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture crea un tipo di ruolo e ne riscrive il flag e
--   la matrice nella transazione, e fa nascere un soggetto senza natura, che le
--   madri dell'applicazione rifiutano.
-- pgTAP test per Zero ERP
--
-- Test: un soggetto senza natura non riceve ruoli (D-R-36 di Tid, 2026-12-21).
--   Prima la natura, poi i ruoli, anche per un tipo di ruolo senza matrice. Fa
--   eccezione il tipo di ruolo che non chiede la natura
--   (config.tipi_ruoli.natura_richiesta = false, D-R-37 (a)): il processo
--   automatico, il cui soggetto non e' un'anagrafica.
-- Oggetti: config.tipi_ruoli.natura_richiesta,
--   anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa.
-- ChangeSet: 20261221-25, -26.
-- Brief: brief-db-reseller §6.6.10, §6.6.11.
--
-- Elenco test (plan 11):
--   La colonna e il seed
--    1) natura_richiesta: boolean, NOT NULL, default true
--    2) il seed: la natura non la chiede solo il processo automatico
--   Un tipo di ruolo appena creato, senza nominare il flag e senza matrice
--    3) il soggetto senza natura, da un INSERT diretto -> E_RUOLO_NATURA_TIPO_DET_NULL
--    4) ... con la frase che nomina il ruolo
--    5) da script.fn_get_or_create_soggetto_ruolo -> lo stesso
--    6) il soggetto con la natura passa: il ruolo resta libero
--   Lo stesso ruolo, col flag spento
--    7) senza matrice, il soggetto senza natura passa
--    8) con la matrice della persona giuridica, passa ancora: lo decide il solo flag
--    9) ... e la persona fisica no: chi ha una natura si giudica con la matrice
--   Lo stesso ruolo, col flag acceso e la matrice
--   10) il soggetto senza natura -> E_RUOLO_NATURA_TIPO_DET_NULL
--   Il ruolo dei processi, dal seed
--   11) PROC_AUTO nasce su un soggetto senza natura
--
-- Scopo:
--   ogni caso si COSTRUISCE su un tipo di ruolo creato qui: nessuno dipende dalle
--   righe di oggi, tranne il 2 e l'11, che leggono il seed (il contratto). La
--   nascita intera di un utente tecnico la prova script/test-fn-crea-utente-tecnico.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(11);

-- Esegue un'istruzione coi vincoli differiti e la annulla: 'ok' se passa, il
-- codice di dominio (o il vincolo, o lo SQLSTATE) se no.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_sqlstate text;  -- diagnostica, nessuna colonna
    v_vincolo  text;
BEGIN
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;
        EXECUTE p_sql;
        RAISE EXCEPTION 'prova: si annulla' USING ERRCODE = 'ZL801';
    EXCEPTION
        WHEN SQLSTATE 'ZL801' THEN
            SET CONSTRAINTS ALL IMMEDIATE;
            RETURN 'ok';
    END;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_sqlstate = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN COALESCE(script.fn_codice_dominio(v_sqlstate, v_vincolo), NULLIF(v_vincolo, ''), v_sqlstate);
END $$;

-- Il tipo di ruolo di prova: come lo crea il pannello, senza flag ne' matrice.
INSERT INTO config.tipi_ruoli (id, codice, descrizione, codice_interno)
SELECT max(id) + 1000, 'PGTAPNAT', 'Ruolo di prova pgTAP', 'PGTAPNAT' FROM config.tipi_ruoli;

-- I soggetti: una persona fisica dal builder, uno senza natura.
CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Naturichiesta', 'Privato') AS pf;

SET CONSTRAINTS ALL DEFERRED;
INSERT INTO anagrafiche.soggetti (ragione_sociale, stato_id)
VALUES ('pgTAP natura richiesta, senza natura', script.fn_stato_id_da_iso2('IT'));
ALTER TABLE _s ADD COLUMN nessuna uuid;
UPDATE _s SET nessuna = (SELECT s.id FROM anagrafiche.soggetti s
                          WHERE s.ragione_sociale = 'pgTAP natura richiesta, senza natura');
SELECT anagrafiche.fn_crea_contatto((SELECT nessuna FROM _s), NULL,
           jsonb_build_object('nominativo', 'pgTAP', 'email', 'pgtap.natura.richiesta@example.com',
                              'tipo_contatto_id', script.fn_tipo_contatto_proposto_id('pgtap')));
SET CONSTRAINTS ALL IMMEDIATE;

-- La nascita di un ruolo, da un INSERT diretto.
CREATE OR REPLACE FUNCTION pg_temp.nasce(p_soggetto uuid, p_codice_interno text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format(
        'INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
        p_soggetto, (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = p_codice_interno)))
$$;

-- ============================================================
-- 1-2. La colonna e il seed
-- ============================================================
SELECT is(
    (SELECT concat_ws('|', format_type(a.atttypid, a.atttypmod), a.attnotnull,
                      pg_get_expr(d.adbin, d.adrelid))
       FROM pg_attribute a
       LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
      WHERE a.attrelid = 'config.tipi_ruoli'::regclass
        AND a.attname = 'natura_richiesta' AND NOT a.attisdropped),
    'boolean|t|true',
    '1) natura_richiesta: boolean, NOT NULL, default true');

SELECT is(
    (SELECT string_agg(tr.codice_interno, ',' ORDER BY tr.codice_interno)
       FROM config.tipi_ruoli tr WHERE NOT tr.natura_richiesta),
    'PROC_AUTO',
    '2) il seed: solo il processo automatico non chiede la natura');

-- ============================================================
-- 3-6. Il tipo di ruolo appena creato
-- ============================================================
SELECT is(pg_temp.nasce((SELECT nessuna FROM _s), 'PGTAPNAT'), 'E_RUOLO_NATURA_TIPO_DET_NULL',
    '3) un ruolo senza matrice su un soggetto senza natura: rifiutato');

SELECT throws_like(
    format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
           (SELECT nessuna FROM _s),
           (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'PGTAPNAT')),
    '%Ruolo di prova pgTAP%',
    '4) la frase nomina il ruolo');

SELECT is(
    pg_temp.codice(format($q$SELECT script.fn_get_or_create_soggetto_ruolo(%L, 'PGTAPNAT')$q$,
                          (SELECT nessuna FROM _s))),
    'E_RUOLO_NATURA_TIPO_DET_NULL',
    '5) da script.fn_get_or_create_soggetto_ruolo: rifiutato');

SELECT is(pg_temp.nasce((SELECT pf FROM _s), 'PGTAPNAT'), 'ok',
    '6) lo stesso ruolo su un soggetto con la natura passa: il ruolo e'' libero');

-- ============================================================
-- 7-9. Il flag spento
-- ============================================================
UPDATE config.tipi_ruoli SET natura_richiesta = false WHERE codice_interno = 'PGTAPNAT';
SELECT is(pg_temp.nasce((SELECT nessuna FROM _s), 'PGTAPNAT'), 'ok',
    '7) flag spento, nessuna matrice: il soggetto senza natura riceve il ruolo');

INSERT INTO config.tipi_ruoli_nature_ammesse (id, tipo_ruolo_id, tipo_soggetto_id, attivo)
SELECT (SELECT max(id) + 1000 FROM config.tipi_ruoli_nature_ammesse), tr.id, 'PG', true
  FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'PGTAPNAT';
SELECT is(pg_temp.nasce((SELECT nessuna FROM _s), 'PGTAPNAT'), 'ok',
    '8) flag spento e matrice della persona giuridica: il soggetto senza natura passa ancora');

SELECT is(pg_temp.nasce((SELECT pf FROM _s), 'PGTAPNAT'), 'E_RUOLO_NATURA_NON_AMMESSA',
    '9) ... e la persona fisica no: chi ha una natura si giudica con la matrice');

-- ============================================================
-- 10-11. Il flag riacceso, e il ruolo dei processi
-- ============================================================
UPDATE config.tipi_ruoli SET natura_richiesta = true WHERE codice_interno = 'PGTAPNAT';
SELECT is(pg_temp.nasce((SELECT nessuna FROM _s), 'PGTAPNAT'), 'E_RUOLO_NATURA_TIPO_DET_NULL',
    '10) flag acceso e matrice: il soggetto senza natura e'' rifiutato');

SELECT is(pg_temp.nasce((SELECT nessuna FROM _s), 'PROC_AUTO'), 'ok',
    '11) il ruolo dei processi automatici nasce su un soggetto senza natura');

SELECT * FROM finish();
ROLLBACK;
