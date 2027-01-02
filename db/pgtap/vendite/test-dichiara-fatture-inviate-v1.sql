-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il verbo con cui l'operatore dichiara inviata una fattura numerata, e
--   la check che dice che cosa lo ferma.
--   vendite.fn_dichiara_fatture_inviate,
--   script.fn_check_fattura_dichiarabile_inviata.
-- ChangeSet: 20261230-31; CSV azioni_processo, codici_errore, messaggi_errore
-- Brief: brief-area-clienti-fatture-e-saldi §10.4 (D-F17 … D-F20)
--
-- Elenco test (plan 17):
--   1) forma: il verbo e' SECURITY DEFINER con search_path fissato, non di PUBLIC
--   2) forma: la check e' STABLE e SECURITY INVOKER
--   3) catalogo: l'azione dichiara_fatture_inviate, accesa, pericolosa
--   4) catalogo: i cinque codici, CONFLITTO_STATO, con la frase
--   5) senza l'azione: E_PERMESSO_NEGATO
--   6) elenco nullo, vuoto o di soli NULL: E_VENDITE_CHIAMATA_NON_VALIDA
--   7) fattura senza numero: E_DICHIARA_INVIATA_SENZA_NUMERO
--   8) ⭐ numerata, senza tentativi: nasce il tentativo 1 gia' inviato
--   9) ⭐ … con la traccia di chi l'ha dichiarata
--  10) ⭐ … e da li' e' partita, inviata, e il cliente la legge
--  11) ⭐ col tentativo da inviare: e' quello a diventare inviato, non uno nuovo
--  12) ⭐ una seconda dichiarazione: E_DICHIARA_INVIATA_GIA_INVIATA
--  13) tentativo in invio: E_DICHIARA_INVIATA_INVIO_IN_CORSO
--  14) ultimo tentativo scartato: E_DICHIARA_INVIATA_SCARTATA
--  15) correzione aperta: E_DICHIARA_INVIATA_IN_CORREZIONE
--  16) ⭐ tutte o nessuna: una fattura ferma, e l'altra dell'elenco non e' scritta
--  17) ⭐ l'altra azienda, con l'azione: E_FATTURA_NON_TROVATA, come l'id che non c'e'
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, prima del mondo: con un contesto aperto il builder del mondo
-- riusa l'azienda di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP dichiara inviata');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(17);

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

CREATE FUNCTION pg_temp.stato(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$
    SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = p_codice;
$f$;

-- SN senza numero; le altre numerate. Ognuna il suo caso.
CREATE TEMP TABLE t_f (k text PRIMARY KEY, fattura_id bigint);

INSERT INTO t_f
SELECT v.k, f.fattura_id
  FROM (VALUES ('SN', 'DRAFT'), ('NUDA', 'EMESSA'), ('DA_INV', 'EMESSA'), ('IN_INV', 'EMESSA'),
               ('SCART', 'EMESSA'), ('CORR', 'DRAFT'), ('BUONA', 'EMESSA')) v(k, stato)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'dichiara ' || v.k, v.stato, (SELECT billing_account_id FROM t_mondo)) f;

CREATE FUNCTION pg_temp.tentativi(p_k text) RETURNS text
LANGUAGE sql AS $f$
    SELECT string_agg(t.tentativo_num || '/' || s.codice_interno
                      || '/' || COALESCE(t.meta ->> 'dichiarata_a_mano', '-'),
                      ',' ORDER BY t.tentativo_num)
      FROM vendite.fatture_sdi t
      JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = (SELECT fattura_id FROM t_f WHERE k = p_k);
$f$;

CREATE FUNCTION pg_temp.f(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT fattura_id FROM t_f WHERE k = p_k $f$;

-- CORR sta in un lotto, che la porta a definitiva: la correzione si apre solo
-- su una fattura che il lotto governa.
CREATE TEMP TABLE t_lotto AS
SELECT l.lotto_id
  FROM dbops.fn_pgtap_crea_lotto('dichiara corr', 'DRAFT', (SELECT billing_account_id FROM t_mondo)) l;

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT (SELECT lotto_id FROM t_lotto), f.id, f.stato_doc_fiscale_id
  FROM vendite.fatture f WHERE f.id = pg_temp.f('CORR');

SELECT vendite.fn_snapshot_indirizzi_fattura(pg_temp.f('CORR')),
       vendite.fn_snapshot_intestazione_fattura(pg_temp.f('CORR'));

CREATE FUNCTION pg_temp.porta_lotto(p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_lotto bigint := (SELECT lotto_id FROM t_lotto);
    v_stato bigint := (SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice);
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    PERFORM vendite.fn_lotto_proietta_stato_step(v_lotto, v_stato);
    PERFORM vendite.fn_sync_lotto_fatture_stato(v_lotto, v_stato);
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

SELECT pg_temp.porta_lotto('EMESSA');

DO $numera$
DECLARE
    r record;
    v_numero bigint;
BEGIN
    FOR r IN SELECT t.fattura_id FROM t_f t WHERE t.k <> 'SN' ORDER BY (t.k = 'CORR'), t.k LOOP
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

SELECT pg_temp.porta_lotto('DEFINITIVA');

INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
VALUES (pg_temp.f('DA_INV'), 1, pg_temp.stato('DA_INVIARE')),
       (pg_temp.f('IN_INV'), 1, pg_temp.stato('IN_INVIO')),
       (pg_temp.f('SCART'),  1, pg_temp.stato('SCARTATA'));

CREATE FUNCTION pg_temp.dichiara(VARIADIC p_k text[]) RETURNS text
LANGUAGE sql AS $f$
    SELECT format('SELECT * FROM vendite.fn_dichiara_fatture_inviate(ARRAY[%s]::bigint[])',
                  (SELECT string_agg(COALESCE(pg_temp.f(k)::text, k), ',') FROM unnest(p_k) k));
$f$;

-- ============================================================
-- 1-4) Forma e catalogo
-- ============================================================
SELECT ok(
    (SELECT p.prosecdef
            AND p.proconfig @> ARRAY['search_path=pg_catalog, public, pg_temp']
            AND NOT has_function_privilege('public', p.oid, 'EXECUTE')
       FROM pg_proc p
      WHERE p.oid = 'vendite.fn_dichiara_fatture_inviate(bigint[])'::regprocedure),
    '1) il verbo e'' SECURITY DEFINER con search_path fissato, non eseguibile da PUBLIC');

SELECT ok(
    (SELECT NOT p.prosecdef AND p.provolatile = 's'
       FROM pg_proc p
      WHERE p.oid = 'script.fn_check_fattura_dichiarabile_inviata(bigint)'::regprocedure),
    '2) la check e'' STABLE e SECURITY INVOKER');

SELECT is(
    (SELECT count(*)
       FROM config.azioni_processo a
      WHERE a.permission_codename = 'dichiara_fatture_inviate'
        AND a.attivo AND a.pericolosa
        AND a.livello_minimo_area = 'TUTTO'),
    1::bigint,
    '3) l''azione dichiara_fatture_inviate c''e'', accesa, pericolosa, a livello TUTTO');

SELECT is(
    (SELECT count(*)
       FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice IN ('E_DICHIARA_INVIATA_SENZA_NUMERO', 'E_DICHIARA_INVIATA_IN_CORREZIONE',
                         'E_DICHIARA_INVIATA_GIA_INVIATA', 'E_DICHIARA_INVIATA_SCARTATA',
                         'E_DICHIARA_INVIATA_INVIO_IN_CORSO')
        AND c.classe = 'CONFLITTO_STATO'
        AND c.obsoleto_dal IS NULL
        AND btrim(m.messaggio) <> ''),
    5::bigint,
    '4) i cinque codici sono a catalogo, CONFLITTO_STATO, con la frase');

-- ============================================================
-- 5-7) I rifiuti prima di guardare i tentativi
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.dichiara('NUDA')), 'E_PERMESSO_NEGATO',
    '5) senza l''azione dichiara_fatture_inviate: E_PERMESSO_NEGATO');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'dichiara_fatture_inviate');

SELECT is(
    ARRAY[pg_temp.esito('SELECT * FROM vendite.fn_dichiara_fatture_inviate(NULL)'),
          pg_temp.esito('SELECT * FROM vendite.fn_dichiara_fatture_inviate(ARRAY[]::bigint[])'),
          pg_temp.esito('SELECT * FROM vendite.fn_dichiara_fatture_inviate(ARRAY[NULL]::bigint[])')],
    ARRAY['E_VENDITE_CHIAMATA_NON_VALIDA', 'E_VENDITE_CHIAMATA_NON_VALIDA', 'E_VENDITE_CHIAMATA_NON_VALIDA'],
    '6) elenco nullo, vuoto o di soli NULL: E_VENDITE_CHIAMATA_NON_VALIDA');

SELECT is(pg_temp.esito(pg_temp.dichiara('SN')), 'E_DICHIARA_INVIATA_SENZA_NUMERO',
    '7) la fattura senza numero: E_DICHIARA_INVIATA_SENZA_NUMERO');

-- ============================================================
-- 8-12) La dichiarazione
-- ============================================================
SELECT is(
    pg_temp.esito_poi(pg_temp.dichiara('NUDA'), $$pg_temp.tentativi('NUDA')$$),
    'ok:1/INVIATA/true',
    '8) numerata e senza tentativi: nasce il tentativo 1, gia'' inviato');

SELECT ok(
    (SELECT (t.meta ->> 'dichiarata_a_mano')::boolean
            AND (t.meta ->> 'dichiarata_da_auth_user_id')::integer = (SELECT auth_user_id FROM t_mondo)
            AND t.meta ? 'dichiarata_il'
            AND t.data_invio IS NOT NULL
       FROM vendite.fatture_sdi t
      WHERE t.fattura_id = pg_temp.f('NUDA')),
    '9) il tentativo porta la traccia: dichiarata a mano, da chi e quando');

SELECT is(
    ARRAY[vendite.fn_fattura_partita_sdi(pg_temp.f('NUDA')),
          vendite.fn_fattura_inviata_sdi(pg_temp.f('NUDA')),
          script.fn_scope_fattura_letta_dal_cliente(pg_temp.f('NUDA')),
          script.fn_scope_fattura_letta_dal_cliente(pg_temp.f('DA_INV'))],
    ARRAY[true, true, true, false],
    '10) dichiarata, la fattura e'' partita, inviata, e il cliente la legge; quella da inviare no');

SELECT is(
    pg_temp.esito_poi(pg_temp.dichiara('DA_INV'), $$pg_temp.tentativi('DA_INV')$$),
    'ok:1/INVIATA/true',
    '11) col tentativo da inviare: e'' quello a diventare inviato, non ne nasce un altro');

SELECT is(pg_temp.esito(pg_temp.dichiara('NUDA')), 'E_DICHIARA_INVIATA_GIA_INVIATA',
    '12) una seconda dichiarazione: E_DICHIARA_INVIATA_GIA_INVIATA');

-- ============================================================
-- 13-15) I tentativi e la correzione che fermano
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.dichiara('IN_INV')), 'E_DICHIARA_INVIATA_INVIO_IN_CORSO',
    '13) tentativo in invio: E_DICHIARA_INVIATA_INVIO_IN_CORSO');

SELECT is(pg_temp.esito(pg_temp.dichiara('SCART')), 'E_DICHIARA_INVIATA_SCARTATA',
    '14) ultimo tentativo scartato: E_DICHIARA_INVIATA_SCARTATA');

-- La correzione aperta, dal suo verbo: l'applicazione non scrive la traccia a
-- mano. CORR ha l'ultimo numero del registro, perche' si corregge solo l'ultima.
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'correggi_fattura_numerata');
DO $corr$ BEGIN PERFORM vendite.fn_apri_correzione_fattura(pg_temp.f('CORR'), 'pgTAP'); END $corr$;

SELECT is(pg_temp.esito(pg_temp.dichiara('CORR')), 'E_DICHIARA_INVIATA_IN_CORREZIONE',
    '15) con una correzione aperta: E_DICHIARA_INVIATA_IN_CORREZIONE');

-- ============================================================
-- 16-17) Tutte o nessuna, e il perimetro
-- ============================================================
SELECT is(
    pg_temp.esito_poi(pg_temp.dichiara('BUONA', 'NUDA'), $$COALESCE(pg_temp.tentativi('BUONA'), 'nessuno')$$),
    'E_DICHIARA_INVIATA_GIA_INVIATA:nessuno',
    '16) una fattura dell''elenco ferma il giro: l''altra non riceve il tentativo');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_altro), 'dichiara_fatture_inviate');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;

SELECT is(
    ARRAY[pg_temp.esito(pg_temp.dichiara('BUONA')),
          pg_temp.esito(pg_temp.dichiara('-1'))],
    ARRAY['E_FATTURA_NON_TROVATA', 'E_FATTURA_NON_TROVATA'],
    '17) l''altra azienda, con l''azione: E_FATTURA_NON_TROVATA, come per l''id che non esiste');

SELECT * FROM finish();
ROLLBACK;
