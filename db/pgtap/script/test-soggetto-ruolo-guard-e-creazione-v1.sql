-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il guard e la creazione del legame soggetto-ruolo
--   script.fn_guard_soggetto_ruolo (20261221-03),
--   script.fn_get_or_create_soggetto_ruolo (20261221-12).
--   Brief: brief-db-revisione-script §4.2 (A1-3, F-2).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - il guard restituisce l'id quando il legame e' del ruolo e del soggetto
--     attesi, e altrimenti dice nella frase i valori che ha guardato: id del
--     legame, soggetto, id del ruolo;
--   - un codice di ruolo che il catalogo non ha si legge nella frase;
--   - la creazione restituisce il tipo dell'id della tabella (bigint), e
--     chiamata due volte restituisce lo stesso legame.
--
-- Elenco test (plan 8):
--   1) guard: il legame giusto, col soggetto e senza
--   2) codice di ruolo inesistente: la frase dice il codice
--   3) id assente: la frase dice NULL, il soggetto, l'id del ruolo
--   4) legame di un altro ruolo: rifiutato, coi tre valori
--   5) legame di un altro soggetto: rifiutato
--   6) la creazione restituisce bigint, il tipo di soggetti_ruoli.id
--   7) la seconda chiamata riusa il legame
--   8) creazione su un codice di ruolo inesistente: la frase dice il codice
--
-- Fixture: un operatore umano costruito (il suo legame e' una risorsa umana).
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('guard ruolo');
CREATE TEMP TABLE _r AS
SELECT sr.id AS legame, sr.soggetto_id, tr.id AS ruolo_id, tr.codice_interno AS ruolo,
       cl.id AS altro_ruolo_id, cl.codice_interno AS altro_ruolo
  FROM _op o
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = o.soggetto_ruolo_id
  JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
  JOIN config.tipi_ruoli cl ON cl.codice_interno = 'CL';

SELECT is(
    (SELECT (script.fn_guard_soggetto_ruolo(soggetto_id, legame, ruolo) = legame)::text
         || '|' || (script.fn_guard_soggetto_ruolo(NULL, legame, ruolo) = legame)::text FROM _r),
    'true|true',
    '1) il legame giusto torna com''e'', col soggetto e senza');

SELECT throws_ok(
    format('SELECT script.fn_guard_soggetto_ruolo(NULL, %s, %L)', (SELECT legame FROM _r), 'PGTAP_NO'),
    'P0001', 'Ruolo con cd_int_ruolo = PGTAP_NO non trovato in config.tipi_ruoli',
    '2) un codice di ruolo che il catalogo non ha si legge nella frase');

SELECT throws_like(
    format('SELECT script.fn_guard_soggetto_ruolo(%L, NULL, %L)',
           (SELECT soggetto_id FROM _r), (SELECT ruolo FROM _r)),
    (SELECT format('%%(id=NULL, soggetto_id=%s, ruolo_id=%s)%%', soggetto_id, ruolo_id) FROM _r),
    '3) id assente: la frase dice il soggetto e l''id del ruolo atteso');

SELECT throws_like(
    format('SELECT script.fn_guard_soggetto_ruolo(NULL, %s, %L)',
           (SELECT legame FROM _r), (SELECT altro_ruolo FROM _r)),
    (SELECT format('%%(id=%s, soggetto_id=NULL, ruolo_id=%s)%%', legame, altro_ruolo_id) FROM _r),
    '4) il legame di un altro ruolo si rifiuta, coi tre valori');

SELECT throws_like(
    format('SELECT script.fn_guard_soggetto_ruolo(%L, %s, %L)',
           '00000000-0000-4000-8000-0000000000aa', (SELECT legame FROM _r), (SELECT ruolo FROM _r)),
    '%soggetto_id=00000000-0000-4000-8000-0000000000aa%',
    '5) il legame di un altro soggetto si rifiuta');

SELECT is(
    (SELECT format_type(p.prorettype, NULL)
       FROM pg_proc p
      WHERE p.oid = 'script.fn_get_or_create_soggetto_ruolo(uuid, character varying)'::regprocedure),
    (SELECT format_type(a.atttypid, NULL)
       FROM pg_attribute a
      WHERE a.attrelid = 'anagrafiche.soggetti_ruoli'::regclass AND a.attname = 'id'),
    '6) la creazione restituisce il tipo dell''id della tabella');

SELECT is(
    (SELECT script.fn_get_or_create_soggetto_ruolo(soggetto_id, ruolo) FROM _r),
    (SELECT legame FROM _r),
    '7) il legame che c''e'' gia'' si riusa');

SELECT throws_ok(
    format('SELECT script.fn_get_or_create_soggetto_ruolo(%L, %L)', (SELECT soggetto_id FROM _r), 'PGTAP_NO'),
    'P0001', 'Ruolo con cd_int_ruolo = PGTAP_NO non trovato in config.tipi_ruoli',
    '8) anche la creazione dice il codice di ruolo che non c''e''');

SELECT * FROM finish();
ROLLBACK;
