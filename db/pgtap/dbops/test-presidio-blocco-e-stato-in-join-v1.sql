-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: nessuna funzione blocca una riga e ne legge lo stato, in join, nella stessa frase
--
-- Dopo un'attesa PostgreSQL rilegge la riga bloccata, non la tabella in join: se lo stato e'
-- cambiato, il join non la trova piu' (o, con un LEFT JOIN, rende NULL). La riga si blocca
-- da sola, e lo stato si legge con un'istruzione dopo.
--
-- Elenco test (plan 4):
--   1) il riconoscitore vede la forma vietata, anche con LEFT JOIN e FOR NO KEY UPDATE
--   2) ...e lascia passare il blocco seguito dalla lettura
--   3) nessuna funzione la usa, tolte le eccezioni
--   4) le eccezioni la usano ancora: una che non serve piu' si toglie
--
-- ⚠️ Legge il testo delle funzioni: vede le tabelle di stato dal nome (stati_… o …_stati).
--   L'attesa fra due sessioni un pgTAP non la puo' provare.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

-- Una frase e' cio' che sta fra due punti e virgola, tolti i commenti di riga.
CREATE FUNCTION pg_temp.blocca_e_legge_stato(p_corpo text) RETURNS boolean LANGUAGE sql AS $f$
  SELECT EXISTS (
    SELECT 1
      FROM regexp_split_to_table(regexp_replace(p_corpo, '--[^\n]*', '', 'g'), ';') AS t(frase)
     WHERE t.frase ~* '\mJOIN\s+(\w+\.)?(stati_\w+|\w+_stati)\M.*\mFOR\s+(NO\s+KEY\s+)?(UPDATE|SHARE)\M')
$f$;

SELECT ok(
  pg_temp.blocca_e_legge_stato($c$ SELECT s.codice INTO v FROM a.doc d
      JOIN config.stati_doc s ON s.id = d.stato_id WHERE d.id = p FOR UPDATE OF d; $c$)
  AND pg_temp.blocca_e_legge_stato($c$ SELECT s.x INTO v FROM a.doc d
      LEFT JOIN a.doc_stati s ON s.id = d.stato_id WHERE d.id = p FOR NO KEY UPDATE OF d; $c$),
  '1) il riconoscitore vede la forma vietata, anche con LEFT JOIN e FOR NO KEY UPDATE');

SELECT ok(
  NOT pg_temp.blocca_e_legge_stato($c$ PERFORM 1 FROM a.doc d WHERE d.id = p FOR UPDATE;
      SELECT s.codice INTO v FROM a.doc d JOIN config.stati_doc s ON s.id = d.stato_id WHERE d.id = p; $c$),
  '2) il blocco seguito dalla lettura passa');

CREATE TEMP TABLE _eccezioni (funzione text, perche text);
INSERT INTO _eccezioni VALUES
  ('script.fn_subentro_cliente',
   'il filtro esclude i clienti annullati; se uno cambia stato nell''attesa, il cliente nuovo lo ferma ex_clienti_no_overlap_stesso_pdp');

CREATE TEMP TABLE _trovate AS
SELECT n.nspname || '.' || p.proname AS funzione
  FROM pg_catalog.pg_proc p
  JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
   AND n.nspname !~ '^pg_(temp|toast)'
   AND pg_temp.blocca_e_legge_stato(p.prosrc);

SELECT is(
  (SELECT array_agg(t.funzione ORDER BY t.funzione) FROM _trovate t
    WHERE t.funzione NOT IN (SELECT e.funzione FROM _eccezioni e)),
  NULL,
  '3) nessuna funzione blocca una riga e ne legge lo stato nella stessa frase');

SELECT is(
  (SELECT array_agg(e.funzione ORDER BY e.funzione) FROM _eccezioni e
    WHERE e.funzione NOT IN (SELECT t.funzione FROM _trovate t)),
  NULL,
  '4) ogni eccezione serve ancora');

SELECT * FROM finish();
ROLLBACK;
