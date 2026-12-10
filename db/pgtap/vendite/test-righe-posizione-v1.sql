-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la posizione delle righe si cambia solo dal database — il guard della
--   posizione, lo scambio con la vicina, la rinumerazione dopo una cancellazione.
--   script.trgfn_righe_guard_posizione (a05), script.fn_righe_posizioni_applica
--   (INVOKER), script.trgfn_righe_rinumera_dopo_cancellazione (AFTER DELETE per
--   istruzione), vendite.fn_documento_riga_scambia (il verbo), e riga_nr fra le
--   colonne ammesse da script.trgfn_righe_guard_pending.
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2
--   (D-RD-7, D-RD-18, D-RD-25, D-RD-26; §11.2 K-1). ChangeSet 20261208-19 … -22,
--   20261208-75 (lo scambio). Il verbo per intero, coi suoi rifiuti e le altre
--   tabelle, sta in vendite/test-righe-scambio-vicina-v1.
--
-- Elenco test (plan 12):
--   1) ⭐ PRESIDIO: il guard e' montato sulle cinque righe con la posizione,
--      BEFORE UPDATE OF riga_nr FOR EACH ROW, fase a05, con la FK verso la testata
--   2) ⭐ PRESIDIO: la rinumerazione e' montata sulle stesse cinque, AFTER DELETE
--      FOR EACH STATEMENT, fase z10, con la tabella di transizione righe_tolte
--   3) verbo e rinumerazione SECURITY DEFINER col search_path fissato; il
--      building block INVOKER
--   4) un UPDATE diretto di riga_nr: E_RIGA_POSIZIONE_SOLO_DAL_DATABASE
--   5) ⭐ la sola GUC della porta, accesa dall'app, non apre:
--      E_RIGA_POSIZIONE_SOLO_DAL_DATABASE
--   6) un UPDATE che riscrive lo stesso numero passa
--   7) ⭐ il building block chiamato dall'app lo ferma il guard
--   8) il verbo dello scambio passa dalla porta: due righe si scambiano il
--      numero, le altre restano
--   9) ⭐ D-RD-25: una riga col prezzo in attesa di approvazione cambia
--      posizione quando un'altra le passa sotto
--  10) ...e la sua descrizione resta chiusa: E_RIGA_PREZZO_PENDENTE
--  11) ⭐ D-RD-18: tolta una riga, le successive scalano di uno
--  12) due righe tolte in un DELETE solo: chi resta scala di quante lo
--      precedevano
--
-- ⚠️ Non provato qui: i buchi che un documento scritto prima del giro 1 puo'
--   avere (D-RD-26: restano). Il database non sa piu' crearne uno (coda
--   all'INSERT, rinumerazione al DELETE), e il test gira come l'applicazione:
--   non apre la porta. La regola sta nel conteggio della rinumerazione («quante
--   righe tolte la precedevano»), non nel numero di partenza.
-- ⚠️ Gira come l'applicazione (zeroerp_app). Lanciato dal proprietario delle
--   tabelle (scripts/prova_changeset.py, zeroerp_owner) il 5 e il 7 sono rossi
--   per costruzione, perche' il proprietario E' la porta. L'8 e il 9 lo sono di
--   conseguenza: il 7 passa e scambia R1 con R2.
-- ⚠️ Non provato qui: due spostamenti CONCORRENTI sullo stesso documento (il
--   lucchetto della testata li mette in fila). pgTAP ha una sessione.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: il preventivo da dbops.fn_pgtap_crea_preventivo,
--   l'articolo da dbops.fn_pgtap_crea_articolo. Si legge solo il seed delle
--   aliquote.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- Il livello TUTTO sul preventivo lo da' il test: il verbo lo chiede, e
-- l'operatore del contesto non lo ha per forza. Prima l'area vendite, che fa da
-- tetto all'override dell'oggetto.
CREATE OR REPLACE FUNCTION pg_temp.dai_tutto(p_utente integer)
RETURNS void LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_scrivi_override(
               'config.user_override_aree', p_utente,
               jsonb_build_object('area_id', a.id),
               '{"livello": "TUTTO", "motivo": "pgTAP righe posizione"}'::jsonb)
      FROM config.aree_funzionali a
     WHERE a.schema_db = 'vendite';
    SELECT dbops.fn_pgtap_scrivi_override(
               'config.user_override_oggetti', p_utente,
               '{"app_label": "vendite", "model_name": "preventivo"}'::jsonb,
               '{"livello": "TUTTO", "motivo": "pgTAP righe posizione"}'::jsonb);
$f$;

SELECT pg_temp.dai_tutto(NULLIF(current_setting('app.current_user_id', true), '')::integer);

-- ============================================================
-- 1-3) Gli oggetti e i montaggi
-- ============================================================
SELECT is(
    (SELECT string_agg(c.relname || ':' || t.tgname || ':'
                       || dbops.fn_trigger_argomenti(t.tgargs)::text || ':'
                       || (SELECT string_agg(a.attname, ',')
                             FROM pg_catalog.pg_attribute a
                            WHERE a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr)),
                       ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE t.tgfoid = 'script.trgfn_righe_guard_posizione()'::regprocedure
        AND NOT t.tgisinternal
        -- ROW (1) BEFORE (2) UPDATE (16), e nessun altro evento
        AND t.tgtype::integer = 19),
    'ddt_righe:trg_ddt_righe_a05_guard_posizione_upd:{ddt_id}:riga_nr '
    'fatture_righe:trg_fatture_righe_a05_guard_posizione_upd:{fattura_id}:riga_nr '
    'ordini_righe:trg_ordini_righe_a05_guard_posizione_upd:{ordine_id}:riga_nr '
    'preventivi_righe:trg_preventivi_righe_a05_guard_posizione_upd:{preventivo_id}:riga_nr '
    'resi_righe:trg_resi_righe_a05_guard_posizione_upd:{reso_id}:riga_nr',
    '1) PRESIDIO: il guard della posizione, BEFORE UPDATE OF riga_nr, a05, sulle cinque righe');

SELECT is(
    (SELECT string_agg(c.relname || ':' || t.tgname || ':'
                       || dbops.fn_trigger_argomenti(t.tgargs)::text || ':' || t.tgoldtable,
                       ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE t.tgfoid = 'script.trgfn_righe_rinumera_dopo_cancellazione()'::regprocedure
        AND NOT t.tgisinternal
        -- STATEMENT, AFTER, DELETE (8), e nessun altro evento
        AND t.tgtype::integer = 8),
    'ddt_righe:trg_ddt_righe_z10_rinumera_dopo_cancellazione_dlt:{ddt_id}:righe_tolte '
    'fatture_righe:trg_fatture_righe_z10_rinumera_dopo_cancellazione_dlt:{fattura_id}:righe_tolte '
    'ordini_righe:trg_ordini_righe_z10_rinumera_dopo_cancellazione_dlt:{ordine_id}:righe_tolte '
    'preventivi_righe:trg_preventivi_righe_z10_rinumera_dopo_cancellazione_dlt:{preventivo_id}:righe_tolte '
    'resi_righe:trg_resi_righe_z10_rinumera_dopo_cancellazione_dlt:{reso_id}:righe_tolte',
    '2) PRESIDIO: la rinumerazione, AFTER DELETE per istruzione, z10, sulle cinque righe');

-- rev 2026-12-08 (/verifica-db): il nome si compone da pg_namespace e proname, non
--   dal testo di regprocedure, che per l'app (script nel search_path) perde
--   «script.» (guardrail_pgtap_testo_catalogo).
SELECT is(
    (SELECT string_agg(n.nspname || '.' || p.proname || ':'
                       || CASE WHEN p.prosecdef THEN 'DEFINER' ELSE 'INVOKER' END || ':'
                       || (p.proconfig IS NOT NULL)::text,
                       ' ' ORDER BY n.nspname, p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE p.oid IN ('vendite.fn_documento_riga_scambia'::regproc,
                      'script.trgfn_righe_rinumera_dopo_cancellazione'::regproc,
                      'script.fn_righe_posizioni_applica'::regproc)),
    'script.fn_righe_posizioni_applica:INVOKER:false '
    'script.trgfn_righe_rinumera_dopo_cancellazione:DEFINER:true '
    'vendite.fn_documento_riga_scambia:DEFINER:true',
    '3) verbo e rinumerazione DEFINER col search_path fissato, il building block INVOKER');

-- ============================================================
-- La fixture: un preventivo in bozza con cinque righe, la terza in attesa
-- di approvazione del prezzo.
-- ============================================================
CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id, p.billing_account_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP righe posizione', 'DRAFT') p;

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RPOS-MERCE', false) AS articolo_id;

CREATE TEMP TABLE _iva AS
SELECT i.id AS iva_id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1;

-- Un INSERT per riga: la coda le numera 1 … 5 nell'ordine.
DO $righe$
DECLARE
    v_k integer;
BEGIN
    FOR v_k IN 1 .. 5 LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id,
             stato_approvazione_prezzo)
        SELECT p.preventivo_id, a.articolo_id, 'R' || v_k, 10.00, 1, i.iva_id,
               CASE WHEN v_k = 3 THEN 'PENDING'::config.stato_approvazione_prezzo END
          FROM _prev p, _art a, _iva i;
    END LOOP;
END
$righe$;

-- Le righe per nome (R1 … R5), e la loro posizione letta nell'ordine dei nomi.
CREATE OR REPLACE FUNCTION pg_temp.id_di(p_nome text)
RETURNS bigint LANGUAGE sql AS $f$
    SELECT pr.id FROM vendite.preventivi_righe pr
     WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev) AND pr.descrizione = p_nome;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.posizioni()
RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(pr.descrizione || '=' || pr.riga_nr, ',' ORDER BY pr.riga_nr)
      FROM vendite.preventivi_righe pr
     WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev);
$f$;

-- ============================================================
-- 4-7) Il guard e la porta
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.preventivi_righe SET riga_nr = 9 WHERE id = %s', pg_temp.id_di('R1'))),
    'E_RIGA_POSIZIONE_SOLO_DAL_DATABASE',
    '4) un UPDATE diretto di riga_nr: E_RIGA_POSIZIONE_SOLO_DAL_DATABASE');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$SELECT set_config('zeroerp.righe_posizione', %L, true);
          UPDATE vendite.preventivi_righe SET riga_nr = 9 WHERE id = %s$$,
        'vendite.preventivi_righe'::regclass::oid::text || ':' || (SELECT preventivo_id FROM _prev),
        pg_temp.id_di('R1'))),
    'E_RIGA_POSIZIONE_SOLO_DAL_DATABASE',
    '5) la sola GUC della porta, accesa dall''app, non apre');

DO $gucvuota$ BEGIN PERFORM set_config('zeroerp.righe_posizione', '', true); END $gucvuota$;

SELECT lives_ok(
    format('UPDATE vendite.preventivi_righe SET riga_nr = riga_nr, descrizione = descrizione WHERE id = %s',
           pg_temp.id_di('R1')),
    '6) un UPDATE che riscrive lo stesso numero passa');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT script.fn_righe_posizioni_applica(%L, %s, ARRAY[%s, %s]::bigint[], ARRAY[2, 1])',
        'vendite.preventivi_righe', (SELECT preventivo_id FROM _prev),
        pg_temp.id_di('R1'), pg_temp.id_di('R2'))),
    'E_RIGA_POSIZIONE_SOLO_DAL_DATABASE',
    '7) il building block chiamato dall''app: lo ferma il guard (non e'' il proprietario)');

-- ============================================================
-- 8-10) Lo scambio, e la riga in attesa di approvazione (D-RD-25)
-- ============================================================
SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('R5'), 'SU');

SELECT is(pg_temp.posizioni(), 'R1=1,R2=2,R3=3,R5=4,R4=5',
    '8) il verbo passa dalla porta: la 5 e la 4 si scambiano il numero, le altre restano');

-- La R3 ha il prezzo in attesa di approvazione: il suo riga_nr cambia lo stesso.
SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('R2'), 'GIU');

SELECT is(pg_temp.posizioni(), 'R1=1,R3=2,R2=3,R5=4,R4=5',
    '9) D-RD-25: la riga in attesa (R3) cambia posizione quando la R2 le passa sotto');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.preventivi_righe SET descrizione = %L WHERE id = %s', 'R3 cambiata', pg_temp.id_di('R3'))),
    'E_RIGA_PREZZO_PENDENTE',
    '10) ...e la sua descrizione resta chiusa: E_RIGA_PREZZO_PENDENTE');

-- ============================================================
-- 11-12) La rinumerazione dopo una cancellazione (D-RD-18)
-- ============================================================
DELETE FROM vendite.preventivi_righe WHERE id = pg_temp.id_di('R2');

SELECT is(pg_temp.posizioni(), 'R1=1,R3=2,R5=3,R4=4',
    '11) D-RD-18: tolta la riga 3, le successive scalano di uno');

DELETE FROM vendite.preventivi_righe WHERE id IN (pg_temp.id_di('R1'), pg_temp.id_di('R5'));

SELECT is(pg_temp.posizioni(), 'R3=1,R4=2',
    '12) tolte la 1 e la 3 in un DELETE solo: la 2 va a 1, la 4 a 2');

SELECT * FROM finish();
ROLLBACK;
