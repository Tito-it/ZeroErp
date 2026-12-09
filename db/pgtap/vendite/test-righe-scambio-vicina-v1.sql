-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: scambiare una riga con la vicina, sopra o sotto, nella sua sezione —
--   il verbo vendite.fn_documento_riga_scambia, la check della capability
--   script.fn_check_documento_riga_scambiabile, il building block della vicina
--   script.fn_documento_riga_vicina, la sezione script.fn_riga_sezione_documento
--   e le colonne sale_blocco_* / scende_blocco_* delle quattro viste di dettaglio.
--   Richiesta BE del 2026-12-09 (D-SP-1 (a)); decisioni di Tid del 2026-12-09
--   (il preventivo ha la sezione degli oneri; la vicina fra tutte le righe,
--   attive o no). ChangeSet 20261208-72 … -80.
--
-- Elenco test (plan 24):
--   1) ⭐ PRESIDIO: la sezione SQL, la vicina e la check INVOKER STABLE, il verbo
--      DEFINER col search_path fissato
--   2) ⭐ PRESIDIO (regola del 2): ogni vista di vendite con sezione_documento
--      la legge da script.fn_riga_sezione_documento
--   3) ⭐ PRESIDIO: le otto azioni di riga iscritte nel registro config.azioni_riga
--   4) preventivo: la sezione dalla vista; ⭐ il servizio che non e' un onere
--      resta con gli articoli (la natura «non merce» non e' la regola)
--   5) preventivo: i motivi delle frecce dalla vista, riga per riga
--   6) preventivo: le reason_key dell'onere solo nella sua sezione
--   7) ⭐ preventivo: la capability risponde come il verbo, su ogni riga e verso
--   8) ⭐ «giu'» sul servizio salta l'onere: si scambia con l'articolo dopo
--   9) il verbo restituisce il riga_nr finale
--  10) ⭐ bordo della sezione: «giu'» sull'unico onere, che ha righe dopo di se'
--      ma in un'altra sezione: E_RIGA_SPOSTAMENTO_AL_BORDO
--  11) bordo del documento: «su» sulla prima riga: E_RIGA_SPOSTAMENTO_AL_BORDO
--  12) ⭐ una riga spenta (attivo = false) e' una vicina come le altre
--  13) ⭐ ordine, il caso del BE: articolo 1, onere 2, articolo 3; «su»
--      sull'articolo 3 lo scambia con l'articolo 1
--  14) ordine: sezione e motivi dalla vista dopo lo scambio
--  15) ⭐ ordine: la capability risponde come il verbo, su ogni riga e verso
--  16) ordine confermato: lo ferma il lucchetto fuori bozza, E_RIGA_DOC_NON_BOZZA
--  17) DDT e reso di una riga sola: le due frecce spente, dalle loro viste
--  18) reso: il verbo al bordo, E_RIGA_SPOSTAMENTO_AL_BORDO
--  19) una direzione fuori dominio: E_VALIDAZIONE
--  20) la fattura non e' nell'elenco: E_VALIDAZIONE
--  21) riga inesistente: E_PREVENTIVO_RIGA_NON_TROVATA
--  22) oggetto preventivo a LETTURA: E_PERMESSO_NEGATO
--  23) ⭐ la riga di un'altra azienda: E_PREVENTIVO_RIGA_NON_TROVATA (il verbo
--      gira fuori dalla row security, il perimetro lo applica lui)
--  24) nessuna posizione e' cambiata dai rifiuti 19 … 23
--
-- ⚠️ I buchi della numerazione (1, 5, 6) li prova
--   vendite/test-righe-scambio-buchi-v1, che gira dal proprietario: costruirli
--   chiede la porta della posizione, che l'applicazione non ha.
-- ⚠️ Gira come l'applicazione (zeroerp_app). Non provato qui: due scambi
--   CONCORRENTI sullo stesso documento (il lucchetto della testata li mette in
--   fila). pgTAP ha una sessione.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: preventivo, ordini, reso e articoli dai builder
--   dbops.fn_pgtap_*, la causale onere scritta qui. Si leggono solo i seed delle
--   aliquote e delle nature di vendita.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(24);

-- Il livello TUTTO sui quattro documenti lo da' il test: il verbo lo chiede, e
-- l'operatore del contesto non lo ha per forza. Prima l'area vendite, che fa da
-- tetto all'override dell'oggetto.
CREATE OR REPLACE FUNCTION pg_temp.dai_tutto(p_utente integer)
RETURNS void LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_scrivi_override(
               'config.user_override_aree', p_utente,
               jsonb_build_object('area_id', a.id),
               '{"livello": "TUTTO", "motivo": "pgTAP righe scambio"}'::jsonb)
      FROM config.aree_funzionali a
     WHERE a.schema_db = 'vendite';
    SELECT dbops.fn_pgtap_scrivi_override(
               'config.user_override_oggetti', p_utente,
               jsonb_build_object('app_label', 'vendite', 'model_name', o.oggetto),
               '{"livello": "TUTTO", "motivo": "pgTAP righe scambio"}'::jsonb)
      FROM (VALUES ('preventivo'), ('ordine'), ('ddt'), ('reso')) AS o(oggetto);
$f$;

SELECT pg_temp.dai_tutto(NULLIF(current_setting('app.current_user_id', true), '')::integer);

-- Lo scambio provato e annullato: 'OK' se passa, altrimenti il codice che lo
-- ferma. Serve al confronto fra capability e verbo, che non deve muovere niente.
CREATE OR REPLACE FUNCTION pg_temp.prova(p_documento text, p_riga bigint, p_direzione text)
RETURNS text LANGUAGE plpgsql AS $f$
DECLARE
    v_sqlstate text;
    v_vincolo  text;
BEGIN
    PERFORM vendite.fn_documento_riga_scambia(p_documento, p_riga, p_direzione);
    RAISE EXCEPTION USING ERRCODE = 'ZPG01', MESSAGE = 'pgTAP: scambio riuscito, si annulla';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_sqlstate = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME;
    IF v_sqlstate = 'ZPG01' THEN
        RETURN 'OK';
    END IF;
    RETURN COALESCE(script.fn_codice_dominio(v_sqlstate, v_vincolo), NULLIF(v_vincolo, ''), v_sqlstate);
END
$f$;

-- ============================================================
-- 1-3) Gli oggetti, la sede unica, il registro
-- ============================================================
SELECT is(
    (SELECT string_agg(n.nspname || '.' || p.proname || ':' || l.lanname || ':'
                       || CASE WHEN p.prosecdef THEN 'DEFINER' ELSE 'INVOKER' END || ':'
                       || p.provolatile::text || ':' || (p.proconfig IS NOT NULL)::text,
                       ' ' ORDER BY n.nspname, p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
       JOIN pg_catalog.pg_language l ON l.oid = p.prolang
      WHERE (n.nspname, p.proname) IN (('script', 'fn_riga_sezione_documento'),
                                       ('script', 'fn_documento_riga_vicina'),
                                       ('script', 'fn_check_documento_riga_scambiabile'),
                                       ('vendite', 'fn_documento_riga_scambia'))),
    'script.fn_check_documento_riga_scambiabile:plpgsql:INVOKER:s:false '
    'script.fn_documento_riga_vicina:plpgsql:INVOKER:s:false '
    'script.fn_riga_sezione_documento:sql:INVOKER:s:false '
    'vendite.fn_documento_riga_scambia:plpgsql:DEFINER:v:true',
    '1) PRESIDIO: sezione, vicina e check INVOKER STABLE; il verbo DEFINER col search_path');

SELECT is(
    (SELECT string_agg(c.relname, ',' ORDER BY c.relname)
       FROM pg_catalog.pg_class c
       JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
       JOIN pg_catalog.pg_attribute a ON a.attrelid = c.oid
      WHERE n.nspname = 'vendite' AND c.relkind = 'v'
        AND a.attname = 'sezione_documento' AND NOT a.attisdropped
        AND NOT EXISTS (
              SELECT 1
                FROM pg_catalog.pg_rewrite w
                JOIN pg_catalog.pg_depend d
                  ON d.objid = w.oid AND d.classid = 'pg_catalog.pg_rewrite'::regclass
               WHERE w.ev_class = c.oid
                 AND d.refclassid = 'pg_catalog.pg_proc'::regclass
                 AND d.refobjid = 'script.fn_riga_sezione_documento(uuid)'::regprocedure)),
    NULL,
    '2) PRESIDIO: ogni vista di vendite con sezione_documento la legge dalla sede unica');

SELECT is(
    (SELECT string_agg(r.codice_interno || ':' || r.superficie || ':' || r.colonna_motivo,
                       ' ' ORDER BY r.codice_interno)
       FROM config.azioni_riga r
      WHERE r.attivo
        AND r.fn_check = 'script.fn_check_documento_riga_scambiabile'
        AND r.verbo = 'vendite.fn_documento_riga_scambia'),
    'SALI_RIGA_DDT:vendite.vw_ddt_righe_dettaglio:sale_blocco_reason '
    'SALI_RIGA_ORDINE:vendite.vw_ordini_righe_dettaglio:sale_blocco_reason '
    'SALI_RIGA_PREVENTIVO:vendite.vw_preventivi_righe_dettaglio:sale_blocco_reason '
    'SALI_RIGA_RESO:vendite.vw_resi_righe_dettaglio:sale_blocco_reason '
    'SCENDI_RIGA_DDT:vendite.vw_ddt_righe_dettaglio:scende_blocco_reason '
    'SCENDI_RIGA_ORDINE:vendite.vw_ordini_righe_dettaglio:scende_blocco_reason '
    'SCENDI_RIGA_PREVENTIVO:vendite.vw_preventivi_righe_dettaglio:scende_blocco_reason '
    'SCENDI_RIGA_RESO:vendite.vw_resi_righe_dettaglio:scende_blocco_reason',
    '3) PRESIDIO: le otto azioni di riga nel registro, sulle quattro viste');

-- ============================================================
-- La fixture: tre articoli (merce, un servizio che non e' un onere, un onere)
-- e un preventivo in bozza con quattro righe: merce, servizio, onere, merce.
-- ============================================================
CREATE TEMP TABLE _caus AS
WITH ins AS (
    INSERT INTO config.causali_onere (codice_interno, codice, descrizione)
    VALUES ('PGT_RSV_1', 'PGT_RSV_1', 'Fixture pgTAP: righe scambio')
    RETURNING id)
SELECT id FROM ins;

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RSV-MERCE', false) AS merce,
       dbops.fn_pgtap_crea_articolo('PGT-RSV-SERV', false,
           p_natura_vendita_id => (SELECT nv.id FROM config.nature_vendita nv
                                    WHERE nv.codice_interno = 'SERVIZIO_UNA_TANTUM')) AS servizio,
       dbops.fn_pgtap_crea_articolo('PGT-RSV-ONERE', false,
           p_natura_vendita_id => (SELECT nv.id FROM config.nature_vendita nv
                                    WHERE nv.codice_interno = 'SERVIZIO_UNA_TANTUM'),
           p_causale_onere_id  => (SELECT id FROM _caus)) AS onere;

CREATE TEMP TABLE _iva AS
SELECT i.id AS iva_id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1;

CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id, p.billing_account_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP righe scambio', 'DRAFT') p;

-- Un INSERT per riga: la coda le numera 1 … 4 nell'ordine.
DO $righe$
DECLARE
    v_r record;
BEGIN
    FOR v_r IN SELECT x.nome, x.articolo_id
                 FROM _art a,
                      LATERAL (VALUES (1, 'P-M1', a.merce), (2, 'P-S1', a.servizio),
                                      (3, 'P-O1', a.onere), (4, 'P-M2', a.merce)) AS x(k, nome, articolo_id)
                ORDER BY x.k
    LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
        SELECT p.preventivo_id, v_r.articolo_id, v_r.nome, 10.00, 1, i.iva_id
          FROM _prev p, _iva i;
    END LOOP;
END
$righe$;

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
-- 4-7) Il preventivo: la sezione e le frecce dalla vista
-- ============================================================
SELECT is(
    (SELECT string_agg(v.descrizione || '=' || v.sezione_documento, ',' ORDER BY v.riga_nr)
       FROM vendite.vw_preventivi_righe_dettaglio v
      WHERE v.preventivo_id = (SELECT preventivo_id FROM _prev)),
    'P-M1=1,P-S1=1,P-O1=2,P-M2=1',
    '4) preventivo: il servizio resta con gli articoli, l''onere ha la sua sezione');

SELECT is(
    (SELECT string_agg(v.descrizione || ':' || COALESCE(v.sale_blocco_reason, '-') || '/'
                       || COALESCE(v.scende_blocco_reason, '-'), ',' ORDER BY v.riga_nr)
       FROM vendite.vw_preventivi_righe_dettaglio v
      WHERE v.preventivo_id = (SELECT preventivo_id FROM _prev)),
    'P-M1:GIA_IN_CIMA/-,P-S1:-/-,P-O1:GIA_IN_CIMA/GIA_IN_FONDO,P-M2:-/GIA_IN_FONDO',
    '5) preventivo: i motivi delle frecce, riga per riga (l''onere e'' solo nella sua sezione)');

SELECT is(
    (SELECT v.sale_blocco_reason_key || ' ' || v.scende_blocco_reason_key
       FROM vendite.vw_preventivi_righe_dettaglio v
      WHERE v.id = pg_temp.id_di('P-O1')),
    'vendite.righe.sposta_reason.gia_in_cima vendite.righe.sposta_reason.gia_in_fondo',
    '6) preventivo: le reason_key dei due motivi');

SELECT is(
    (SELECT count(*) FILTER (WHERE (x.motivo IS NULL AND x.esito = 'OK')
                                OR (x.motivo IS NOT NULL AND x.esito = 'E_RIGA_SPOSTAMENTO_AL_BORDO'))
            || '/' || count(*)
       FROM (SELECT d.motivo, pg_temp.prova('PREVENTIVO', v.id, d.direzione) AS esito
               FROM vendite.vw_preventivi_righe_dettaglio v
              CROSS JOIN LATERAL (VALUES ('SU', v.sale_blocco_reason),
                                         ('GIU', v.scende_blocco_reason)) AS d(direzione, motivo)
              WHERE v.preventivo_id = (SELECT preventivo_id FROM _prev)) x),
    '8/8',
    '7) preventivo: la capability risponde come il verbo, su ogni riga e verso');

-- ============================================================
-- 8-12) Il verbo sul preventivo
-- ============================================================
CREATE TEMP TABLE _esito AS
SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('P-S1'), 'GIU') AS riga_nr;

SELECT is(pg_temp.posizioni(), 'P-M1=1,P-M2=2,P-O1=3,P-S1=4',
    '8) «giu''» sul servizio salta l''onere: si scambia con l''articolo dopo');

SELECT is((SELECT riga_nr FROM _esito), 4,
    '9) il verbo restituisce il riga_nr finale');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'PREVENTIVO', pg_temp.id_di('P-O1'), 'GIU')),
    'E_RIGA_SPOSTAMENTO_AL_BORDO',
    '10) bordo della sezione: l''unico onere non scende, anche con una riga dopo di se''');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'PREVENTIVO', pg_temp.id_di('P-M1'), 'SU')),
    'E_RIGA_SPOSTAMENTO_AL_BORDO',
    '11) bordo del documento: la prima riga non sale');

-- Q3 (Tid, 2026-12-09): la vicina si cerca fra tutte le righe, attive o no.
UPDATE vendite.preventivi_righe SET attivo = false WHERE id = pg_temp.id_di('P-M2');

SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('P-S1'), 'SU');

SELECT is(pg_temp.posizioni(), 'P-M1=1,P-S1=2,P-O1=3,P-M2=4',
    '12) una riga spenta e'' una vicina come le altre');

-- ============================================================
-- 13-16) L'ordine: il caso del BE
-- ============================================================
CREATE TEMP TABLE _ord AS
SELECT DISTINCT o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pgTAP righe scambio bozza', 'DRAFT',
           p_billing_account_id => (SELECT billing_account_id FROM _prev),
           p_righe => jsonb_build_array(
               jsonb_build_object('articolo_id', (SELECT merce FROM _art), 'quantita', 1, 'prezzo', 10),
               jsonb_build_object('articolo_id', (SELECT onere FROM _art), 'quantita', 2, 'prezzo', 10),
               jsonb_build_object('articolo_id', (SELECT merce FROM _art), 'quantita', 3, 'prezzo', 10))) o;

-- Le righe d'ordine per quantita' (1 articolo, 2 onere, 3 articolo), e la loro
-- posizione.
CREATE OR REPLACE FUNCTION pg_temp.ord_posizioni()
RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(r.qta_operativa::integer || '=' || r.riga_nr, ',' ORDER BY r.riga_nr)
      FROM vendite.ordini_righe r
     WHERE r.ordine_id = (SELECT ordine_id FROM _ord);
$f$;

SELECT vendite.fn_documento_riga_scambia(
    'ORDINE_VENDITA',
    (SELECT r.id FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT ordine_id FROM _ord) AND r.qta_operativa = 3),
    'SU');

SELECT is(pg_temp.ord_posizioni(), '3=1,2=2,1=3',
    '13) ordine: «su» sull''articolo 3 salta l''onere e lo scambia con l''articolo 1');

SELECT is(
    (SELECT string_agg(v.qta_operativa::integer || ':' || v.sezione_documento || ':'
                       || COALESCE(v.sale_blocco_reason, '-') || '/' || COALESCE(v.scende_blocco_reason, '-'),
                       ',' ORDER BY v.sezione_documento, v.riga_nr)
       FROM vendite.vw_ordini_righe_dettaglio v
      WHERE v.ordine_id = (SELECT ordine_id FROM _ord)),
    '3:1:GIA_IN_CIMA/-,1:1:-/GIA_IN_FONDO,2:2:GIA_IN_CIMA/GIA_IN_FONDO',
    '14) ordine: sezione e motivi dalla vista, nell''ordine del documento');

SELECT is(
    (SELECT count(*) FILTER (WHERE (x.motivo IS NULL AND x.esito = 'OK')
                                OR (x.motivo IS NOT NULL AND x.esito = 'E_RIGA_SPOSTAMENTO_AL_BORDO'))
            || '/' || count(*)
       FROM (SELECT d.motivo, pg_temp.prova('ORDINE_VENDITA', v.id, d.direzione) AS esito
               FROM vendite.vw_ordini_righe_dettaglio v
              CROSS JOIN LATERAL (VALUES ('SU', v.sale_blocco_reason),
                                         ('GIU', v.scende_blocco_reason)) AS d(direzione, motivo)
              WHERE v.ordine_id = (SELECT ordine_id FROM _ord)) x),
    '6/6',
    '15) ordine: la capability risponde come il verbo, su ogni riga e verso');

CREATE TEMP TABLE _ord_conf AS
SELECT DISTINCT o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pgTAP righe scambio confermato', 'CONFERMATO',
           p_billing_account_id => (SELECT billing_account_id FROM _prev),
           p_righe => jsonb_build_array(jsonb_build_object('quantita', 1, 'prezzo', 10),
                                        jsonb_build_object('quantita', 2, 'prezzo', 10))) o;

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'ORDINE_VENDITA',
        (SELECT r.id FROM vendite.ordini_righe r
          WHERE r.ordine_id = (SELECT ordine_id FROM _ord_conf) AND r.riga_nr = 1), 'GIU')),
    'E_RIGA_DOC_NON_BOZZA',
    '16) ordine confermato: lo ferma il lucchetto fuori bozza');

-- ============================================================
-- 17-18) DDT e reso di una riga sola
-- ============================================================
CREATE TEMP TABLE _reso AS
SELECT r.reso_id, r.resi_riga_id, r.ddt_id, r.ddt_riga_id
  FROM dbops.fn_pgtap_crea_reso('pgTAP righe scambio reso') r;

SELECT is(
    (SELECT 'ddt:' || COALESCE(d.sale_blocco_reason, '-') || '/' || COALESCE(d.scende_blocco_reason, '-')
            || ' reso:' || COALESCE(s.sale_blocco_reason, '-') || '/' || COALESCE(s.scende_blocco_reason, '-')
       FROM vendite.vw_ddt_righe_dettaglio d, vendite.vw_resi_righe_dettaglio s
      WHERE d.id = (SELECT ddt_riga_id FROM _reso) AND s.id = (SELECT resi_riga_id FROM _reso)),
    'ddt:GIA_IN_CIMA/GIA_IN_FONDO reso:GIA_IN_CIMA/GIA_IN_FONDO',
    '17) DDT e reso di una riga sola: le due frecce spente');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'RESO_VENDITA',
        (SELECT resi_riga_id FROM _reso), 'GIU')),
    'E_RIGA_SPOSTAMENTO_AL_BORDO',
    '18) reso: il verbo al bordo');

-- ============================================================
-- 19-24) I rifiuti del verbo
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'PREVENTIVO', pg_temp.id_di('P-S1'), 'SINISTRA')),
    'E_VALIDAZIONE',
    '19) una direzione fuori dominio: E_VALIDAZIONE');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'FATTURA', pg_temp.id_di('P-S1'), 'SU')),
    'E_VALIDAZIONE',
    '20) la fattura non e'' nell''elenco: E_VALIDAZIONE');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        'SELECT vendite.fn_documento_riga_scambia(''PREVENTIVO'', 999999999, ''SU'')'),
    'E_PREVENTIVO_RIGA_NON_TROVATA',
    '21) riga inesistente: E_PREVENTIVO_RIGA_NON_TROVATA');

SELECT dbops.fn_pgtap_scrivi_override(
           'config.user_override_oggetti',
           NULLIF(current_setting('app.current_user_id', true), '')::integer,
           '{"app_label": "vendite", "model_name": "preventivo"}'::jsonb,
           '{"livello": "LETTURA", "motivo": "pgTAP righe scambio: oggetto in sola lettura"}'::jsonb);

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'PREVENTIVO', pg_temp.id_di('P-S1'), 'SU')),
    'E_PERMESSO_NEGATO',
    '22) oggetto preventivo a LETTURA: E_PERMESSO_NEGATO');

SELECT dbops.fn_pgtap_scrivi_override(
           'config.user_override_oggetti',
           NULLIF(current_setting('app.current_user_id', true), '')::integer,
           '{"app_label": "vendite", "model_name": "preventivo"}'::jsonb,
           '{"livello": "TUTTO", "motivo": "pgTAP righe scambio"}'::jsonb);

-- La riga, letta prima di cambiare operatore: l'altro non la vede.
CREATE TEMP TABLE _id_s1 AS SELECT pg_temp.id_di('P-S1') AS id;

-- L'operatore di un'altra azienda.
CREATE TEMP TABLE _op_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

SELECT pg_temp.dai_tutto((SELECT auth_user_id FROM _op_b));

DO $ctxb$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _op_b)); END $ctxb$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_documento_riga_scambia(%L, %s, %L)', 'PREVENTIVO', (SELECT id FROM _id_s1), 'SU')),
    'E_PREVENTIVO_RIGA_NON_TROVATA',
    '23) la riga di un''altra azienda: E_PREVENTIVO_RIGA_NON_TROVATA');

DO $ctxa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctxa$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(pg_temp.posizioni(), 'P-M1=1,P-S1=2,P-O1=3,P-M2=4',
    '24) i rifiuti 19 … 23 non hanno cambiato nessuna posizione');

SELECT * FROM finish();
ROLLBACK;
