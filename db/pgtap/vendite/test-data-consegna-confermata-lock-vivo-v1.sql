-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il caso e' il lock vivo della data di consegna confermata, cioe' un trigger di lock montato su vendite.ordini_righe: e' DDL, che l'applicazione non fa
-- pgTAP test per Zero ERP
--
-- Test: la promessa di consegna ferma dal LOCK VIVO della colonna ferma il gesto, non
--   la riga. script.fn_check_ordine_data_consegna_confermata la chiede per origine
--   (dbops.fn_lucchetto_colonne_origine): il lock vivo e' COLONNA_FERMA col codice
--   del trigger che scatta, su ogni riga e sull'ordine intero; l'utility delle date
--   in blocco non salta le righe e il gesto lo rifiuta il trigger.
--   La regola condizionale di riga (RIGA_FERMA) sta in
--   test-data-consegna-confermata-riga-spedita-v1, sezione E (gira da applicazione).
-- ChangeSet: 20261207-08, -09, -10
-- Brief: brief-db-immutabilita-parla-per-prima §10.16.1, §10.17 (Q-IM-DC-1 (b), Q-IM-DC-2 (a))
-- ------------------------------------------------------------
-- Indice test (plan 7):
--   1) ⭐ il lock vivo sulla data: COLONNA_FERMA su tutte e due le righe, col codice
--      del trigger (non E_COLONNA_NON_MODIFICABILE scritto a mano)
--   2) i valori sono quanti ne chiede il messaggio del codice del trigger
--   3) l'ordine intero e la capability: COLONNA_FERMA, l'azione in blocco si spegne
--   4) l'UPDATE della riga lo rifiuta il trigger col codice che la check dichiara
--   5) ⭐ l'utility nella forma del BE (salta RIGA_SPEDITA e RIGA_FERMA) non salta
--      niente: il gesto intero e' rifiutato, nessuna riga scritta
--   6) lock vivo e regola sulla stessa riga: parla il lock vivo
--   7) in DRAFT il lock vivo parla prima dello stato
--
-- ⚠️ LE FIXTURE SI COSTRUISCONO: il cliente e gli ordini dai builder, il lock e la
--   regola dentro la transazione; il ROLLBACK porta via tutto.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(7);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cli_lv AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('pgtap_data_cons_lock_vivo');

CREATE TEMP TABLE tmp_fix_lv(chiave text PRIMARY KEY, id bigint);

-- Un ordine con due righe (data di consegna confermata 2026-11-20), nello stato
-- chiesto; gli id per chiave.
CREATE OR REPLACE FUNCTION pg_temp.lv_mk_ordine(p_chiave text, p_stato text)
RETURNS void AS $$
DECLARE v_ord vendite.ordini.id%TYPE;
BEGIN
  SELECT o.ordine_id INTO v_ord
    FROM dbops.fn_pgtap_crea_ordine_con_righe('pgtap_data_cons_lock_vivo', p_stato,
           (SELECT c.billing_account_id FROM tmp_cli_lv c),
           p_data_ordine => DATE '2026-10-01',
           p_righe       => jsonb_build_array(
               jsonb_build_object('quantita', 10, 'prezzo', 20, 'data_consegna_confermata', '2026-11-20'),
               jsonb_build_object('quantita', 5,  'prezzo', 20, 'data_consegna_confermata', '2026-11-20'))) o;
  INSERT INTO tmp_fix_lv
  SELECT p_chiave || '_ord', v_ord
  UNION ALL
  SELECT p_chiave || '_r' || r.riga_nr, r.id
    FROM vendite.ordini_righe r
   WHERE r.ordine_id = v_ord;
END $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION pg_temp.lv_fix(p_chiave text) RETURNS bigint
  AS $$ SELECT id FROM tmp_fix_lv WHERE chiave = p_chiave $$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION pg_temp.lv_set_data(p_riga vendite.ordini_righe.id%TYPE, p_data date) RETURNS text
  AS $$ SELECT COALESCE(dbops.fn_pgtap_codice_errore(format(
           'UPDATE vendite.ordini_righe SET data_consegna_confermata = %L WHERE id = %s', p_data, p_riga)), 'PASSA') $$
  LANGUAGE sql;

-- Il primo motivo della check di riga: codice|reason.
CREATE OR REPLACE FUNCTION pg_temp.lv_motivo(p_riga vendite.ordini_righe.id%TYPE) RETURNS text
  AS $$ SELECT (m ->> 'codice') || '|' || (m ->> 'reason')
          FROM (SELECT script.fn_check_ordine_riga_data_consegna_confermata(p_riga) -> 0 AS m) x $$
  LANGUAGE sql;

-- L'utility «Aggiorna date di consegna» nella forma del BE dopo Q-IM-DC-1 (b):
--   salta le righe coi motivi della riga (RIGA_SPEDITA, RIGA_FERMA); il resto va
--   all'UPDATE. Esito «aggiornate N | saltate M», o il codice del rifiuto.
CREATE OR REPLACE FUNCTION pg_temp.lv_utility(p_ordine vendite.ordini.id%TYPE, p_data date) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE v_agg bigint; v_salt bigint; v_s text; v_c text;
BEGIN
    WITH candidate AS (
        SELECT r.id,
               COALESCE(script.fn_check_ordine_riga_data_consegna_confermata(r.id) -> 0 ->> 'reason'
                        IN ('RIGA_SPEDITA', 'RIGA_FERMA'), false) AS saltata
          FROM vendite.ordini_righe r
         WHERE r.ordine_id = p_ordine AND r.attivo IS TRUE
    ), scritte AS (
        UPDATE vendite.ordini_righe t
           SET data_consegna_confermata = p_data
          FROM candidate c
         WHERE t.id = c.id
           AND NOT c.saltata
        RETURNING t.id
    )
    SELECT (SELECT count(*) FROM scritte), (SELECT count(*) FROM candidate WHERE saltata)
      INTO v_agg, v_salt;
    RETURN format('aggiornate %s | saltate %s', v_agg, v_salt);
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_s = RETURNED_SQLSTATE, v_c = CONSTRAINT_NAME;
    RETURN CASE WHEN v_s = 'P0001' AND coalesce(v_c, '') <> '' THEN v_c
                ELSE v_s || coalesce(' ' || nullif(v_c, ''), '') END;
END
$f$;

SELECT pg_temp.lv_mk_ordine('c', 'CONFERMATO');
SELECT pg_temp.lv_mk_ordine('d', 'DRAFT');

-- Il lock vivo sulla data, col codice di un lock vero diverso da quello della
-- regola condizionale: se la check scrivesse il codice a mano, il test 1 lo vede.
CREATE TRIGGER trg_ordini_righe_a03_lock_columns_pgtap_upd
    BEFORE UPDATE OF data_consegna_confermata ON vendite.ordini_righe
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_lock_columns('data_consegna_confermata', 'E_CODICE_NON_MODIFICABILE');

-- ============================================================
-- I casi
-- ============================================================
SELECT is(
  pg_temp.lv_motivo(pg_temp.lv_fix('c_r1')) || ' ; ' || pg_temp.lv_motivo(pg_temp.lv_fix('c_r2')),
  'E_CODICE_NON_MODIFICABILE|COLONNA_FERMA ; E_CODICE_NON_MODIFICABILE|COLONNA_FERMA',
  '1) il lock vivo ferma la data su tutte e due le righe: COLONNA_FERMA col codice del trigger');

SELECT is(
  jsonb_array_length(script.fn_check_ordine_riga_data_consegna_confermata(pg_temp.lv_fix('c_r1')) -> 0 -> 'valori'),
  (SELECT (length(me.messaggio) - length(replace(me.messaggio, '%s', ''))) / 2
     FROM config.messaggi_errore me
    WHERE me.codice = 'E_CODICE_NON_MODIFICABILE' AND me.lingua = 'it'),
  '2) i valori di COLONNA_FERMA sono quanti ne chiede il messaggio del codice del trigger');

SELECT is(
  (script.fn_check_ordine_data_consegna_confermata(pg_temp.lv_fix('c_ord')) -> 0 ->> 'reason')
  || ' | ' || (SELECT (a ->> 'can_edit_data_consegna_confermata') || '/'
                      || (a ->> 'can_edit_data_consegna_confermata_reason') || '/'
                      || (a ->> 'can_edit_data_consegna_confermata_reason_key')
                 FROM script.fn_available_actions_ordine(pg_temp.lv_fix('c_ord')) AS a),
  'COLONNA_FERMA | false/COLONNA_FERMA/vendite.ordini.data_consegna_confermata_reason.colonna_ferma',
  '3) l''ordine intero: COLONNA_FERMA, e la capability spegne l''azione in blocco col motivo');

SELECT is(
  pg_temp.lv_set_data(pg_temp.lv_fix('c_r1'), DATE '2026-12-10'),
  'E_CODICE_NON_MODIFICABILE',
  '4) l''UPDATE della riga lo rifiuta il trigger, col codice che la check dichiara');

-- ⭐ Il contratto col BE: il lock vivo non e' un motivo della riga. Se la check lo
--   desse come RIGA_FERMA, l'utility salterebbe tutte le righe e direbbe
--   «aggiornate 0»: e' il caso che Q-IM-DC-1 (b) chiude.
CREATE TEMP TABLE tmp_lv_utility AS
SELECT pg_temp.lv_utility(pg_temp.lv_fix('c_ord'), DATE '2026-12-10') AS esito;

SELECT is(
  (SELECT u.esito FROM tmp_lv_utility u)
  || ' | ' || (SELECT string_agg(r.data_consegna_confermata::text, ',' ORDER BY r.riga_nr)
                 FROM vendite.ordini_righe r WHERE r.ordine_id = pg_temp.lv_fix('c_ord')),
  'E_CODICE_NON_MODIFICABILE | 2026-11-20,2026-11-20',
  '5) l''utility non salta le righe del lock vivo: il gesto intero e'' rifiutato, nessuna riga scritta');

INSERT INTO dbops.lock_columns_conditional (schema_name, table_name, column_name, condition_expr, descrizione, enabled)
VALUES ('vendite', 'ordini_righe', 'data_consegna_confermata',
        format('$1::bigint = %s', pg_temp.lv_fix('c_r1')),
        'pgTAP: la data ferma anche per regola sulla riga 1', true);

SELECT is(
  pg_temp.lv_motivo(pg_temp.lv_fix('c_r1')),
  'E_CODICE_NON_MODIFICABILE|COLONNA_FERMA',
  '6) lock vivo e regola sulla stessa riga: parla il lock vivo, che ferma il gesto');

SELECT is(
  pg_temp.lv_motivo(pg_temp.lv_fix('d_r2'))
  || ' ; ' || (script.fn_check_ordine_data_consegna_confermata(pg_temp.lv_fix('d_ord')) -> 0 ->> 'reason'),
  'E_CODICE_NON_MODIFICABILE|COLONNA_FERMA ; COLONNA_FERMA',
  '7) in DRAFT il lock vivo parla prima dello stato, sulla riga e sull''ordine');

SELECT * FROM finish();
ROLLBACK;
