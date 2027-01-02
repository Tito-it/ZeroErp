-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: «dichiara inviate» sul lotto di fatturazione. Il lotto dichiara le
--   fatture che si possono ancora dichiarare, salta quelle gia' inviate e si
--   ferma per ogni altro motivo; il pulsante e il verbo leggono la stessa check.
--   vendite.fn_dichiara_lotto_inviato,
--   script.fn_check_lotto_dichiarabile_inviato,
--   script.fn_available_actions_lotto (l'azione dichiara_inviate).
-- ChangeSet: 20261230-41, -42, -43; CSV codici_errore, messaggi_errore
-- Brief: brief-area-clienti-fatture-e-saldi §10.8 (R-F5, D-F23)
--
-- Elenco test (plan 19):
--   1) forma: il verbo e' SECURITY DEFINER con search_path fissato, non di PUBLIC
--   2) forma: la check e' STABLE e SECURITY INVOKER
--   3) catalogo: E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO, CONFLITTO_STATO, con la frase
--   4) senza l'azione: il verbo risponde E_PERMESSO_NEGATO
--   5) senza l'azione: la capability non porta dichiara_inviate (permesso => nascondi)
--   6) lotto nullo o zero: E_VENDITE_CHIAMATA_NON_VALIDA, dal verbo e dalla check
--   7) lotto che non c'e': E_LOTTO_NON_TROVATO, dal verbo e dalla check
--   8) una fattura senza numero ferma il lotto, col motivo della fattura
--   9) ⭐ una fattura con l'invio in corso ferma il lotto, e l'altra non e' scritta
--  10) … e la capability porta l'azione spenta, con lo stesso motivo
--  11) lotto con fatture da dichiarare e una gia' inviata: nessun motivo, azione accesa,
--      e can_change_state resta falso (non e' un passaggio)
--  12) ⭐ il verbo dichiara le due dichiarabili e non rende la gia' inviata
--  13) ⭐ le due dichiarate hanno il tentativo inviato, con la traccia
--  14) ⭐ la gia' inviata non e' stata toccata
--  15) ⭐ dichiarato il lotto, non resta niente: la check e il verbo lo dicono
--  16) il lotto di sole inviate e il lotto vuoto: niente da dichiarare
--  17) … e la capability porta l'azione spenta, con la chiave del motivo del lotto
--  18) ⭐ l'altra azienda, con l'azione: E_LOTTO_NON_TROVATO, come il lotto che non c'e'
--  19) presidio: verbo e capability chiamano la check del lotto; il verbo non scrive i tentativi
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, prima del mondo: con un contesto aperto il builder del mondo
-- riusa l'azienda di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP dichiara lotto');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(19);

CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- L'esito, poi una lettura: in un'istruzione sola la lettura non vedrebbe
-- cio' che il verbo ha appena scritto.
CREATE FUNCTION pg_temp.esito_poi(p_sql text, p_lettura text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_esito text := pg_temp.esito(p_sql);
    v_letto text;
BEGIN
    EXECUTE 'SELECT (' || p_lettura || ')::text' INTO v_letto;
    RETURN v_esito || ':' || COALESCE(v_letto, 'NULL');
END;
$f$;

-- ============================================================
-- Il mondo: cinque lotti, ognuno il suo caso
--   OK     A (numerata), B (tentativo da inviare), C (gia' inviata)
--   FERMO  D (numerata), E (invio in corso)
--   TUTTE  F (gia' inviata)
--   VUOTO  nessuna fattura
--   SN     S (senza numero), il lotto resta in bozza
-- ============================================================
CREATE TEMP TABLE t_l (k text PRIMARY KEY, lotto_id bigint);

INSERT INTO t_l
SELECT v.k, l.lotto_id
  FROM (VALUES ('OK'), ('FERMO'), ('TUTTE'), ('VUOTO'), ('SN')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto(
           'dichiara lotto ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) l;

CREATE TEMP TABLE t_f (k text PRIMARY KEY, lotto text, fattura_id bigint);

INSERT INTO t_f
SELECT v.k, v.lotto, f.fattura_id
  FROM (VALUES ('A', 'OK'), ('B', 'OK'), ('C', 'OK'), ('D', 'FERMO'), ('E', 'FERMO'),
               ('F', 'TUTTE'), ('S', 'SN')) v(k, lotto)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'dichiara lotto ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

CREATE FUNCTION pg_temp.l(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT lotto_id FROM t_l WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.f(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT fattura_id FROM t_f WHERE k = p_k $f$;

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT pg_temp.l(t.lotto), f.id, f.stato_doc_fiscale_id
  FROM t_f t
  JOIN vendite.fatture f ON f.id = t.fattura_id;

DO $snap$
DECLARE
    r record;
BEGIN
    FOR r IN SELECT t.fattura_id FROM t_f t ORDER BY t.fattura_id LOOP
        PERFORM vendite.fn_snapshot_indirizzi_fattura(r.fattura_id);
        PERFORM vendite.fn_snapshot_intestazione_fattura(r.fattura_id);
    END LOOP;
END
$snap$;

-- Il lotto avanza col suo stato e con quello delle sue fatture, come fa la
-- pipeline: emesso, poi le fatture prendono il numero, poi definitivo.
CREATE FUNCTION pg_temp.porta_lotti(p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    r record;
    v_stato bigint := (SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice);
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    FOR r IN SELECT t.lotto_id FROM t_l t WHERE t.k IN ('OK', 'FERMO', 'TUTTE') ORDER BY t.lotto_id LOOP
        PERFORM vendite.fn_lotto_proietta_stato_step(r.lotto_id, v_stato);
        PERFORM vendite.fn_sync_lotto_fatture_stato(r.lotto_id, v_stato);
    END LOOP;
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

DO $emessa$ BEGIN PERFORM pg_temp.porta_lotti('EMESSA'); END $emessa$;

DO $numera$
DECLARE
    r record;
    v_numero bigint;
BEGIN
    FOR r IN SELECT t.fattura_id FROM t_f t WHERE t.k <> 'S' ORDER BY t.fattura_id LOOP
        SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
          INTO v_numero
          FROM vendite.fatture f
         WHERE f.id = r.fattura_id;
        UPDATE vendite.fatture f
           SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
         WHERE f.id = r.fattura_id;
    END LOOP;
END
$numera$;

DO $definitiva$ BEGIN PERFORM pg_temp.porta_lotti('DEFINITIVA'); END $definitiva$;

INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
SELECT pg_temp.f(v.k), 1, s.id
  FROM (VALUES ('B', 'DA_INVIARE'), ('E', 'IN_INVIO')) v(k, stato)
  JOIN config.stati_sdi s ON s.codice_interno = v.stato;

DO $inviate$
BEGIN
    PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.f('C'));
    PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.f('F'));
END
$inviate$;

-- I tentativi di una fattura: numero/stato/dichiarata a mano.
CREATE FUNCTION pg_temp.tentativi(p_k text) RETURNS text
LANGUAGE sql AS $f$
    SELECT string_agg(t.tentativo_num || '/' || s.codice_interno
                      || '/' || COALESCE(t.meta ->> 'dichiarata_a_mano', '-'),
                      ',' ORDER BY t.tentativo_num)
      FROM vendite.fatture_sdi t
      JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = pg_temp.f(p_k);
$f$;

CREATE FUNCTION pg_temp.dichiara(p_k text) RETURNS text
LANGUAGE sql AS $f$
    SELECT format('SELECT * FROM vendite.fn_dichiara_lotto_inviato(%s)', pg_temp.l(p_k));
$f$;

-- Il primo motivo della check del lotto: il suo reason, o 'nessuno'.
CREATE FUNCTION pg_temp.motivo(p_k text) RETURNS text
LANGUAGE sql AS $f$
    SELECT COALESCE(script.fn_check_lotto_dichiarabile_inviato(pg_temp.l(p_k)) -> 0 ->> 'reason', 'nessuno');
$f$;

-- L'azione dichiara_inviate nella capability del lotto: NULL se non c'e'.
CREATE FUNCTION pg_temp.azione(p_k text) RETURNS jsonb
LANGUAGE sql AS $f$
    SELECT a
      FROM jsonb_array_elements(
               script.fn_available_actions_lotto(pg_temp.l(p_k)) -> 'available_actions') a
     WHERE a ->> 'key' = 'dichiara_inviate';
$f$;

-- La gia' inviata del lotto OK, prima del gesto: serve al 14.
CREATE TEMP TABLE t_c_prima AS
SELECT jsonb_agg(to_jsonb(t) ORDER BY t.tentativo_num) AS j
  FROM vendite.fatture_sdi t
 WHERE t.fattura_id = pg_temp.f('C');

-- Un lotto che non esiste: oltre l'ultimo.
CREATE TEMP TABLE t_assente AS
SELECT COALESCE(max(l.id), 0) + 1000000 AS lotto_id FROM vendite.fatturazione_lotti l;

-- ============================================================
-- 1-3) Forma e catalogo
-- ============================================================
SELECT ok(
    (SELECT p.prosecdef
            AND p.proconfig @> ARRAY['search_path=pg_catalog, public, pg_temp']
            AND NOT has_function_privilege('public', p.oid, 'EXECUTE')
       FROM pg_proc p
      WHERE p.oid = 'vendite.fn_dichiara_lotto_inviato(bigint)'::regprocedure),
    '1) il verbo e'' SECURITY DEFINER con search_path fissato, non eseguibile da PUBLIC');

SELECT ok(
    (SELECT NOT p.prosecdef AND p.provolatile = 's'
       FROM pg_proc p
      WHERE p.oid = 'script.fn_check_lotto_dichiarabile_inviato(bigint)'::regprocedure),
    '2) la check e'' STABLE e SECURITY INVOKER');

SELECT is(
    (SELECT count(*)
       FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice = 'E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO'
        AND c.classe = 'CONFLITTO_STATO'
        AND c.obsoleto_dal IS NULL
        AND btrim(m.messaggio) <> ''),
    1::bigint,
    '3) E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO e'' a catalogo, CONFLITTO_STATO, con la frase');

-- ============================================================
-- 4-5) Senza l'azione
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.dichiara('OK')), 'E_PERMESSO_NEGATO',
    '4) senza l''azione dichiara_fatture_inviate: E_PERMESSO_NEGATO');

SELECT ok(
    pg_temp.azione('OK') IS NULL
    AND script.fn_available_actions_lotto(pg_temp.l('OK')) IS NOT NULL,
    '5) senza l''azione la capability del lotto non porta dichiara_inviate');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'dichiara_fatture_inviate');

-- ============================================================
-- 6-7) Il lotto che manca
-- ============================================================
SELECT is(
    ARRAY[pg_temp.esito('SELECT * FROM vendite.fn_dichiara_lotto_inviato(NULL)'),
          pg_temp.esito('SELECT * FROM vendite.fn_dichiara_lotto_inviato(0)'),
          pg_temp.esito('SELECT script.fn_check_lotto_dichiarabile_inviato(NULL)')],
    ARRAY['E_VENDITE_CHIAMATA_NON_VALIDA', 'E_VENDITE_CHIAMATA_NON_VALIDA', 'E_VENDITE_CHIAMATA_NON_VALIDA'],
    '6) lotto nullo o zero: E_VENDITE_CHIAMATA_NON_VALIDA, dal verbo e dalla check');

SELECT is(
    ARRAY[pg_temp.esito(format('SELECT * FROM vendite.fn_dichiara_lotto_inviato(%s)',
                               (SELECT lotto_id FROM t_assente))),
          pg_temp.esito(format('SELECT script.fn_check_lotto_dichiarabile_inviato(%s)',
                               (SELECT lotto_id FROM t_assente)))],
    ARRAY['E_LOTTO_NON_TROVATO', 'E_LOTTO_NON_TROVATO'],
    '7) il lotto che non c''e'': E_LOTTO_NON_TROVATO, dal verbo e dalla check');

-- ============================================================
-- 8-10) I motivi di una fattura fermano il lotto
-- ============================================================
SELECT is(
    ARRAY[pg_temp.motivo('SN'), pg_temp.esito(pg_temp.dichiara('SN'))],
    ARRAY['FATTURA_SENZA_NUMERO', 'E_DICHIARA_INVIATA_SENZA_NUMERO'],
    '8) una fattura senza numero ferma il lotto, col motivo della fattura');

SELECT is(
    pg_temp.esito_poi(pg_temp.dichiara('FERMO'), $$COALESCE(pg_temp.tentativi('D'), 'nessuno')$$),
    'E_DICHIARA_INVIATA_INVIO_IN_CORSO:nessuno',
    '9) una fattura con l''invio in corso ferma il lotto: l''altra non riceve il tentativo');

SELECT is(
    ARRAY[pg_temp.azione('FERMO') ->> 'enabled',
          pg_temp.azione('FERMO') -> 'reasons' -> 0 ->> 'reason',
          pg_temp.azione('FERMO') -> 'reasons' -> 0 ->> 'codice',
          pg_temp.motivo('FERMO')],
    ARRAY['false', 'INVIO_IN_CORSO', 'E_DICHIARA_INVIATA_INVIO_IN_CORSO', 'INVIO_IN_CORSO'],
    '10) la capability porta l''azione spenta, con lo stesso motivo che solleva il verbo');

-- ============================================================
-- 11-15) Il lotto che si dichiara
-- ============================================================
SELECT is(
    ARRAY[pg_temp.motivo('OK'),
          pg_temp.azione('OK') ->> 'enabled',
          (pg_temp.azione('OK') -> 'reasons')::text,
          pg_temp.azione('OK') ->> 'label_key',
          -- il lotto definitivo non ha passaggi manuali: l'azione accesa non e' un passaggio
          script.fn_available_actions_lotto(pg_temp.l('OK')) ->> 'can_change_state'],
    ARRAY['nessuno', 'true', '[]', 'vendite.lotti.azione_dichiara_inviate', 'false'],
    '11) due fatture da dichiarare e una gia'' inviata: nessun motivo, azione accesa, can_change_state falso');

CREATE TEMP TABLE t_dichiarate AS
SELECT d.fattura_id, d.tentativo_num
  FROM vendite.fn_dichiara_lotto_inviato(pg_temp.l('OK')) d;

SELECT is(
    (SELECT array_agg(t.k ORDER BY t.k)
       FROM t_dichiarate d
       JOIN t_f t ON t.fattura_id = d.fattura_id),
    ARRAY['A', 'B'],
    '12) il verbo dichiara le due dichiarabili e non rende la gia'' inviata');

SELECT is(
    ARRAY[pg_temp.tentativi('A'), pg_temp.tentativi('B')],
    ARRAY['1/INVIATA/true', '1/INVIATA/true'],
    '13) le due dichiarate hanno il tentativo inviato, con la traccia della dichiarazione');

SELECT is(
    (SELECT jsonb_agg(to_jsonb(t) ORDER BY t.tentativo_num)
       FROM vendite.fatture_sdi t
      WHERE t.fattura_id = pg_temp.f('C')),
    (SELECT j FROM t_c_prima),
    '14) la fattura gia'' inviata non e'' stata toccata');

SELECT is(
    ARRAY[pg_temp.motivo('OK'), pg_temp.esito(pg_temp.dichiara('OK'))],
    ARRAY['NIENTE_DA_DICHIARARE', 'E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO'],
    '15) dichiarato il lotto non resta niente: lo dicono la check e il verbo');

-- ============================================================
-- 16-17) Niente da dichiarare
-- ============================================================
SELECT is(
    ARRAY[pg_temp.motivo('TUTTE'), pg_temp.motivo('VUOTO'),
          pg_temp.esito(pg_temp.dichiara('TUTTE')), pg_temp.esito(pg_temp.dichiara('VUOTO'))],
    ARRAY['NIENTE_DA_DICHIARARE', 'NIENTE_DA_DICHIARARE',
          'E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO', 'E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO'],
    '16) il lotto di sole inviate e il lotto vuoto: niente da dichiarare');

SELECT is(
    ARRAY[pg_temp.azione('TUTTE') ->> 'enabled',
          pg_temp.azione('TUTTE') -> 'reasons' -> 0 ->> 'reason_key',
          pg_temp.azione('VUOTO') ->> 'enabled'],
    ARRAY['false', 'vendite.lotti.azione_reason.niente_da_dichiarare_inviato', 'false'],
    '17) la capability porta l''azione spenta, con la chiave del motivo del lotto');

-- ============================================================
-- 18) Il perimetro
-- ============================================================
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_altro), 'dichiara_fatture_inviate');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;

SELECT is(
    ARRAY[pg_temp.esito_poi(pg_temp.dichiara('FERMO'), $$COALESCE(pg_temp.tentativi('D'), 'nessuno')$$),
          pg_temp.esito(format('SELECT * FROM vendite.fn_dichiara_lotto_inviato(%s)',
                               (SELECT lotto_id FROM t_assente)))],
    ARRAY['E_LOTTO_NON_TROVATO:nessuno', 'E_LOTTO_NON_TROVATO'],
    '18) l''altra azienda, con l''azione: E_LOTTO_NON_TROVATO, come per il lotto che non esiste');

-- ============================================================
-- 19) Una sede: chi legge la check, e chi scrive
-- ============================================================
-- Sul sorgente senza i commenti, e con la parentesi: una chiamata, non una menzione.
SELECT is(
    (SELECT array_agg(
                (regexp_replace(p.prosrc, '--[^\n]*', '', 'g') ~ 'fn_check_lotto_dichiarabile_inviato\s*\(')
                ORDER BY n.nspname)
            || (SELECT regexp_replace(v.prosrc, '--[^\n]*', '', 'g') ~ 'fn_dichiara_fatture_inviate\s*\('
                       AND regexp_replace(v.prosrc, '--[^\n]*', '', 'g') !~* '(INSERT\s+INTO|UPDATE)\s+vendite\.fatture_sdi'
                  FROM pg_proc v
                 WHERE v.oid = 'vendite.fn_dichiara_lotto_inviato(bigint)'::regprocedure)
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE p.oid IN ('vendite.fn_dichiara_lotto_inviato(bigint)'::regprocedure,
                      'script.fn_available_actions_lotto(bigint)'::regprocedure)),
    ARRAY[true, true, true],
    '19) verbo e capability chiamano la check del lotto; il verbo scrive col verbo delle fatture, non da se''');

SELECT * FROM finish();
ROLLBACK;
