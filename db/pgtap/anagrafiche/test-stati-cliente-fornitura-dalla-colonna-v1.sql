-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- «E' o e' stato una fornitura» e' una colonna del catalogo degli stati.
--   config.stati_cliente.fornitura                              (20261214-39)
--   anagrafiche.fn_stati_cliente_fornitura, dalla colonna       (20261214-40)
--   config.trgfn_stati_cliente_guard_fornitura_in_uso            (20261214-46)
--   Brief: brief-db-revisione-anagrafiche-fix §4 M2, §5 D4 e D7.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): uno stato nuovo nasce nel test, uno
--   di fornitura e uno no. Prima della cura la funzione rispondeva un elenco
--   scritto nel corpo, e lo stato nuovo non ci entrava: 4 era rosso.
-- ⚠️ Lo stato nuovo lo scrive il test direttamente: l'applicazione ha il DML
--   sulla tabella (la scrive anche il pannello di configurazione).
--
-- Elenco test (plan 9):
--   La forma
--    1) la colonna: NOT NULL, default false
--    2) la funzione: STABLE, non piu' IMMUTABLE
--    3) il seed: fornitura vera esattamente su AT, CF, CH, CM, CW, RS, SC, SF fra
--       gli stati del catalogo
--   Lo stato nuovo
--    4) uno stato nuovo di fornitura entra nell'elenco da se'
--    5) uno stato nuovo che non e' fornitura resta fuori
--   Si cambia finche' nessun cliente e' nello stato
--    6) sullo stato nuovo, che non ha clienti, si cambia
--    7) ⛔ su uno stato che ha un cliente: E_STATO_CLIENTE_FORNITURA_IN_USO, anche
--       per l'operatore di un'altra azienda, che quel cliente non lo vede
--    8) riscriverla com'era passa, anche con i clienti
--    9) il guard e' SECURITY DEFINER: la forma che fa vedere a 7 i clienti delle
--       altre aziende anche da owner, dove la row level security non c'e'
--
-- ⭐ La controprova del 7: il cliente e' dell'azienda A, e a scrivere e' l'operatore
--   di B, che sotto la row level security non lo vede. Un guard che legge i
--   clienti da invocante tace, e 7 e' rosso: come app, cioe' come Tid lancia i
--   pgTAP. Da owner la row level security non c'e', e 7 e' verde anche col
--   mutante: lo copre 9.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il catalogo degli stati non ha perimetro; il
--   contesto lo apre il builder del mondo, e il test lo passa all'operatore di B.

SELECT plan(9);

-- ============================================================
-- La forma
-- ============================================================
SELECT ok(
  (SELECT a.attnotnull AND pg_get_expr(d.adbin, d.adrelid) = 'false'
     FROM pg_attribute a
     JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE a.attrelid = 'config.stati_cliente'::regclass
      AND a.attname = 'fornitura'
      AND NOT a.attisdropped),
  '1) config.stati_cliente.fornitura: NOT NULL, default false');

SELECT is(
  (SELECT p.provolatile::text FROM pg_proc p
    WHERE p.oid = 'anagrafiche.fn_stati_cliente_fornitura()'::regprocedure),
  's',
  '2) anagrafiche.fn_stati_cliente_fornitura e'' STABLE: legge una tabella');

-- Il contratto del seed: fra gli stati del catalogo, quali sono di fornitura.
SELECT is(
  (SELECT array_agg(sc.codice_interno::text ORDER BY sc.codice_interno)
     FROM config.stati_cliente sc
    WHERE sc.codice_interno IN ('AT', 'RS', 'SF', 'SC', 'CH', 'CM', 'CW', 'CF', 'AN', 'PR', 'AG')
      AND sc.fornitura),
  ARRAY['AT', 'CF', 'CH', 'CM', 'CW', 'RS', 'SC', 'SF'],
  '3) il seed: fornitura sugli stati attivi, sospesi e chiusi; non su AN, PR, AG');

-- ============================================================
-- Lo stato nuovo
-- ============================================================
INSERT INTO config.stati_cliente (codice_interno, descrizione, descrizione_breve, codice, fornitura)
VALUES ('PGTAPFORN', 'pgTAP fornitura', 'PGTAP FORN', 'AT', true),
       ('PGTAPNOFORN', 'pgTAP non fornitura', 'PGTAP NOFORN', 'AN', false);

SELECT ok(
  'PGTAPFORN' = ANY (anagrafiche.fn_stati_cliente_fornitura()),
  '4) uno stato nuovo di fornitura entra nell''elenco da se''');

SELECT ok(
  NOT ('PGTAPNOFORN' = ANY (anagrafiche.fn_stati_cliente_fornitura())),
  '5) uno stato nuovo che non e'' una fornitura resta fuori');

-- ============================================================
-- Si cambia finche' nessun cliente e' nello stato
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(
    $$UPDATE config.stati_cliente SET fornitura = true WHERE codice_interno = 'PGTAPNOFORN'$$),
  NULL,
  '6) sullo stato nuovo, senza clienti, fornitura si cambia');

-- Il cliente dell'azienda A, nello stato AT (il mondo apre il contesto sul suo
-- operatore, e il cliente nasce li'); poi scrive l'operatore di B.
CREATE TEMP TABLE t_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('fornitura in uso');

CREATE TEMP TABLE t_c AS
SELECT * FROM dbops.fn_pgtap_crea_cliente(
  'fornitura in uso', NULL, (SELECT emittente_soggetto_ruolo_id FROM t_m), 'AT');

CREATE TEMP TABLE t_stato AS
SELECT c.stato_cliente_id
  FROM anagrafiche.clienti c
 WHERE c.id = (SELECT cliente_id FROM t_c);

CREATE TEMP TABLE t_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$
BEGIN
  IF (SELECT count(*) FROM t_stato) <> 1 THEN
    RAISE EXCEPTION 'fixture: il cliente di A non e'' stato creato';
  END IF;
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_b));
END $ctx$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.stati_cliente SET fornitura = NOT fornitura WHERE id = %s$$,
    (SELECT stato_cliente_id FROM t_stato))),
  'E_STATO_CLIENTE_FORNITURA_IN_USO',
  '7) su uno stato con un cliente di A, l''operatore di B non cambia fornitura');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.stati_cliente SET fornitura = fornitura WHERE id = %s$$,
    (SELECT stato_cliente_id FROM t_stato))),
  NULL,
  '8) riscriverla com''era passa: il salvataggio del pannello che non la cambia');

SELECT ok(
  (SELECT p.prosecdef FROM pg_proc p
    WHERE p.oid = 'config.trgfn_stati_cliente_guard_fornitura_in_uso()'::regprocedure),
  '9) il guard legge i clienti da SECURITY DEFINER: non tace su quelli delle altre aziende');

SELECT * FROM finish();
ROLLBACK;
