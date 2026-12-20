-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La controparte di un documento, per la sorgente polimorfa:
--   script.fn_sorgente_colonna_parte (che cosa porta una colonna di parte),
--   script.fn_get_sorgente_controparte_sr_id (di chi e' il documento, col conto)
--   e script.fn_get_sorgente_altre_parti (vettore, agente).
--   Brief: brief-db-email-documenti-stampati, lotto C (D-11, D-25; §2.7 W8, W9).
--   ChangeSet: 20261219-26 (le due colonne di config.sorgenti), -27, -28, -29.
--
-- I casi si COSTRUISCONO: una bolla nata da un ordine (ruolo diretto, col conto),
--   il suo ordine, un preventivo (chiave uid, conto tradotto nel ruolo), un reso.
--   Il catalogo incoerente si fabbrica su sorgenti di prova (fn_pgtap_crea_sorgente)
--   che puntano a vendite.ddt: le righe vere del catalogo le asserisce
--   config/test-grammatica-catalogo-sorgenti-entita-v1.
--
-- Elenco test (plan 22):
--  script.fn_sorgente_colonna_parte
--   1) il ruolo dell'ordine: RUOLO, anche se la colonna sta pure nella FK composta
--        verso il conto (W8)
--   2) il conto del preventivo: CONTO
--   3) il vettore della bolla: RUOLO, per la FK verso la specializzazione (W9)
--   4) una colonna senza FK di parte (numero) e una che non esiste: NULL
--   5) l'emittente della bolla non e' un conto
--  script.fn_get_sorgente_controparte_sr_id
--   6) ordine: il ruolo diretto e il conto per presenza
--   7) bolla: il destinatario e il conto
--   8) preventivo per uid: il conto, tradotto nel suo ruolo
--   9) reso: il destinatario
--  10) bolla col conto vuoto: il ruolo, e il conto NULL
--  11) la colonna dichiarata, non la presenza: una sorgente di prova sulla bolla
--        con controparte_selector = mittente risponde il mittente
--  12) tipo senza controparte (controparte_selector NULL): una riga, tutta NULL
--  13) documento con la colonna dichiarata vuota: una riga, tutta NULL
--  14) sempre una riga (ROWS 1 e conteggio)
--  15) colonna dichiarata che non esiste -> E_SORG_CONF
--  16) colonna dichiarata senza FK verso ruolo o conto -> E_SORG_CONF
--  17) documento che non esiste -> E_SORG_NOT_FOUND, anche per il tipo senza controparte:
--        tipo, chiave e documento li giudica il preambolo comune
--        (script.fn_sorgente_documento_richiesto) prima della colonna
--  18) nessuna chiave -> E_SORG_KEY_MISSING; nessun tipo -> E_SORG_CONF
--  script.fn_get_sorgente_altre_parti
--  19) ordine con l'agente: una riga, colonna e ruolo
--  20) ordine senza agente: nessuna riga; tipo senza altre parti: nessuna riga
--  21) colonna dichiarata che porta un conto, o che non esiste -> E_SORG_CONF
--  22) documento che non esiste -> E_SORG_NOT_FOUND
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- Il mondo
-- ============================================================
-- Una bolla in bozza nata da un ordine, un preventivo in bozza, un reso.
-- Ogni builder in un'istruzione sua.
CREATE TEMP TABLE _d AS
SELECT * FROM dbops.fn_pgtap_crea_ddt_da_ordine('PGT-CTP-D', 'DRAFT');
CREATE TEMP TABLE _p AS
SELECT * FROM dbops.fn_pgtap_crea_preventivo_con_righe('PGT-CTP-P', 'DRAFT');
CREATE TEMP TABLE _r AS
SELECT * FROM dbops.fn_pgtap_crea_reso('PGT-CTP-R');
-- Una bolla senza ordine, in bozza, a cui il test toglie il conto (caso 10): su una
-- bolla nata da un ordine il conto e' quello dell'ordine, e non si toglie.
CREATE TEMP TABLE _d2 AS
SELECT * FROM dbops.fn_pgtap_crea_ddt_senza_ordine('PGT-CTP-D2', 'DRAFT');
-- Un ordine in bozza, a cui il test da' l'agente (caso 19): l'ordine della bolla e'
-- evaso, e le sue condizioni non si cambiano piu'. Resta lui «senza agente» (caso 20).
CREATE TEMP TABLE _o2 AS
SELECT * FROM dbops.fn_pgtap_crea_ordine('PGT-CTP-O2');

CREATE TEMP TABLE _t AS
SELECT (SELECT id FROM config.sorgenti WHERE codice_interno = 'DDT_VENDITA')    AS ddt,
       (SELECT id FROM config.sorgenti WHERE codice_interno = 'PREVENTIVO')     AS prev,
       (SELECT id FROM config.sorgenti WHERE codice_interno = 'ORDINE_VENDITA') AS ord,
       (SELECT id FROM config.sorgenti WHERE codice_interno = 'RESO_VENDITA')   AS reso,
       (SELECT id FROM config.sorgenti WHERE codice_interno = 'INVENTARIO')     AS inv;

-- Le righe come sono a database: il test confronta la funzione con la tabella.
CREATE TEMP TABLE _vivo AS
SELECT 'ord'  AS chi, o.soggetto_ruolo_id AS ruolo, o.billing_account_id AS conto
  FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _d)
UNION ALL
SELECT 'ddt', d.destinatario_soggetto_ruolo_id, d.billing_account_id
  FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _d)
UNION ALL
SELECT 'prev', ba.soggetto_ruolo_id, p.billing_account_id
  FROM vendite.preventivi p
  JOIN anagrafiche.billing_account ba ON ba.id = p.billing_account_id
 WHERE p.id = (SELECT preventivo_id FROM _p)
UNION ALL
SELECT 'reso', r.destinatario_soggetto_ruolo_id, r.billing_account_id
  FROM vendite.resi r WHERE r.id = (SELECT reso_id FROM _r);

-- Un ruolo qualunque che non e' la controparte: quello dell'azienda di chi agisce.
-- Serve da mittente (caso 11) e da agente (caso 19).
CREATE TEMP TABLE _altro AS
SELECT script.fn_pgtap_emittente_sr_operatore() AS ruolo;

-- Caso 10: la bolla senza conto. Caso 11: la bolla col mittente.
UPDATE vendite.ddt SET billing_account_id = NULL
 WHERE id = (SELECT ddt_id FROM _d2);
UPDATE vendite.ddt SET mittente_soggetto_ruolo_id = (SELECT ruolo FROM _altro)
 WHERE id = (SELECT ddt_id FROM _d);
-- Caso 19: l'ordine con l'agente.
UPDATE vendite.ordini SET agente_soggetto_ruolo_id = (SELECT ruolo FROM _altro)
 WHERE id = (SELECT ordine_id FROM _o2);

-- Le sorgenti di prova, tutte sulla tabella delle bolle.
CREATE TEMP TABLE _s (nome text PRIMARY KEY, id bigint);
INSERT INTO _s SELECT 'mittente',   dbops.fn_pgtap_crea_sorgente('PGT_CTP_MITT',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'inesistente', dbops.fn_pgtap_crea_sorgente('PGT_CTP_NOCOL', 'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'senza_fk',   dbops.fn_pgtap_crea_sorgente('PGT_CTP_NOFK',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'vettore',    dbops.fn_pgtap_crea_sorgente('PGT_CTP_VETT',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'altre_conto', dbops.fn_pgtap_crea_sorgente('PGT_CTP_ACNT',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'altre_nocol', dbops.fn_pgtap_crea_sorgente('PGT_CTP_ANOC',  'vendite.ddt'::regclass);
-- Caso 12: una sorgente sulla bolla che non dichiara una controparte.
INSERT INTO _s SELECT 'senza_ctp',  dbops.fn_pgtap_crea_sorgente('PGT_CTP_SENZA', 'vendite.ddt'::regclass);

UPDATE config.sorgenti SET controparte_selector = 'mittente_soggetto_ruolo_id'
 WHERE id = (SELECT id FROM _s WHERE nome = 'mittente');
UPDATE config.sorgenti SET controparte_selector = 'colonna_che_non_esiste'
 WHERE id = (SELECT id FROM _s WHERE nome = 'inesistente');
UPDATE config.sorgenti SET controparte_selector = 'numero'
 WHERE id = (SELECT id FROM _s WHERE nome = 'senza_fk');
-- Il vettore come controparte: sulla bolla del test e' vuoto (caso 13).
UPDATE config.sorgenti SET controparte_selector = 'vettore_soggetto_ruolo_id'
 WHERE id = (SELECT id FROM _s WHERE nome = 'vettore');
UPDATE config.sorgenti SET altre_parti_selector = ARRAY['billing_account_id']
 WHERE id = (SELECT id FROM _s WHERE nome = 'altre_conto');
UPDATE config.sorgenti SET altre_parti_selector = ARRAY['colonna_che_non_esiste']
 WHERE id = (SELECT id FROM _s WHERE nome = 'altre_nocol');

-- ============================================================
-- 1..5. Che cosa porta una colonna di parte
-- ============================================================
SELECT is(script.fn_sorgente_colonna_parte('vendite.ordini'::regclass, 'soggetto_ruolo_id'),
          'RUOLO',
          '1) il ruolo dell''ordine e'' un RUOLO: la FK composta verso il conto non conta');

SELECT is(script.fn_sorgente_colonna_parte('vendite.preventivi'::regclass, 'billing_account_id'),
          'CONTO',
          '2) il conto del preventivo e'' un CONTO');

SELECT is(script.fn_sorgente_colonna_parte('vendite.ddt'::regclass, 'vettore_soggetto_ruolo_id'),
          'RUOLO',
          '3) il vettore della bolla e'' un RUOLO: la FK punta alla specializzazione del ruolo');

SELECT ok(script.fn_sorgente_colonna_parte('vendite.ddt'::regclass, 'numero') IS NULL
          AND script.fn_sorgente_colonna_parte('vendite.ddt'::regclass, 'colonna_che_non_esiste') IS NULL,
          '4) una colonna senza FK di parte, o che non esiste: NULL');

SELECT isnt(script.fn_sorgente_colonna_parte('vendite.ddt'::regclass, 'emittente_fiscale_id'),
            'CONTO',
            '5) l''emittente della bolla non e'' un conto');

-- ============================================================
-- 6..14. La controparte
-- ============================================================
SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT ord FROM _t), (SELECT ordine_id FROM _d), NULL) c$$,
    $$SELECT ruolo, conto FROM _vivo WHERE chi = 'ord' AND ruolo IS NOT NULL AND conto IS NOT NULL$$,
    '6) ordine: il ruolo dell''ordine e il suo conto');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT ddt FROM _t), (SELECT ddt_id FROM _d), NULL) c$$,
    $$SELECT ruolo, conto FROM _vivo WHERE chi = 'ddt' AND ruolo IS NOT NULL AND conto IS NOT NULL$$,
    '7) bolla: il destinatario e il conto');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT prev FROM _t), NULL, (SELECT preventivo_uid FROM _p)) c$$,
    $$SELECT ruolo, conto FROM _vivo WHERE chi = 'prev' AND ruolo IS NOT NULL AND conto IS NOT NULL$$,
    '8) preventivo per uid: il conto, e il ruolo del conto');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT reso FROM _t), (SELECT reso_id FROM _r), NULL) c$$,
    $$SELECT ruolo FROM _vivo WHERE chi = 'reso' AND ruolo IS NOT NULL$$,
    '9) reso: il destinatario');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id IS NOT NULL, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT ddt FROM _t), (SELECT ddt_id FROM _d2), NULL) c$$,
    $$VALUES (true, NULL::bigint)$$,
    '10) bolla senza conto: il ruolo c''e'', il conto e'' NULL');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT id FROM _s WHERE nome = 'mittente'), (SELECT ddt_id FROM _d), NULL) c$$,
    $$SELECT ruolo FROM _altro WHERE ruolo <> (SELECT ruolo FROM _vivo WHERE chi = 'ddt')$$,
    '11) la colonna dichiarata, non la presenza: col selettore sul mittente risponde il mittente, non il destinatario');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT id FROM _s WHERE nome = 'senza_ctp'), (SELECT ddt_id FROM _d), NULL) c$$,
    $$VALUES (NULL::bigint, NULL::bigint)$$,
    '12) tipo senza controparte: una riga tutta NULL');

SELECT results_eq(
    $$SELECT c.soggetto_ruolo_id, c.billing_account_id
        FROM script.fn_get_sorgente_controparte_sr_id(
                 (SELECT id FROM _s WHERE nome = 'vettore'), (SELECT ddt_id FROM _d), NULL) c$$,
    $$VALUES (NULL::bigint, NULL::bigint)$$,
    '13) documento con la colonna dichiarata vuota: una riga tutta NULL');

SELECT is(
    (SELECT p.prorows::integer FROM pg_proc p
      WHERE p.oid = 'script.fn_get_sorgente_controparte_sr_id(bigint,bigint,uuid)'::regprocedure),
    1,
    '14) la controparte risponde una riga (ROWS 1)');

-- ============================================================
-- 15..18. Fail-closed
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, %s, NULL)',
        (SELECT id FROM _s WHERE nome = 'inesistente'), (SELECT ddt_id FROM _d))),
    'E_SORG_CONF',
    '15) colonna dichiarata che non esiste: E_SORG_CONF');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, %s, NULL)',
        (SELECT id FROM _s WHERE nome = 'senza_fk'), (SELECT ddt_id FROM _d))),
    'E_SORG_CONF',
    '16) colonna dichiarata senza FK verso ruolo o conto: E_SORG_CONF');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(format(
              'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, -1, NULL)',
              (SELECT ddt FROM _t))),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, -1, NULL)',
              (SELECT inv FROM _t)))],
    ARRAY['E_SORG_NOT_FOUND', 'E_SORG_NOT_FOUND'],
    '17) documento che non esiste: E_SORG_NOT_FOUND, anche per il tipo che non ha una controparte');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(format(
              'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, NULL, NULL)',
              (SELECT ddt FROM _t))),
          dbops.fn_pgtap_codice_errore('SELECT * FROM script.fn_get_sorgente_controparte_sr_id(NULL, 1, NULL)')],
    ARRAY['E_SORG_KEY_MISSING', 'E_SORG_CONF'],
    '18) nessuna chiave: E_SORG_KEY_MISSING; nessun tipo: E_SORG_CONF');

-- ============================================================
-- 19..22. Le altre parti
-- ============================================================
SELECT results_eq(
    $$SELECT (a.colonna::text) COLLATE "default", a.soggetto_ruolo_id
        FROM script.fn_get_sorgente_altre_parti(
                 (SELECT ord FROM _t), (SELECT ordine_id FROM _o2), NULL) a$$,
    $$SELECT 'agente_soggetto_ruolo_id'::text, ruolo FROM _altro$$,
    '19) ordine con l''agente: la colonna e il suo ruolo');

SELECT is(
    (SELECT count(*)::integer
       FROM script.fn_get_sorgente_altre_parti(
                (SELECT ord FROM _t),
                (SELECT o.id FROM vendite.ordini o
                  WHERE o.id = (SELECT ordine_id FROM _d) AND o.agente_soggetto_ruolo_id IS NULL),
                NULL))
    + (SELECT count(*)::integer
         FROM script.fn_get_sorgente_altre_parti(
                  (SELECT prev FROM _t), NULL, (SELECT preventivo_uid FROM _p))),
    0,
    '20) ordine senza agente e tipo senza altre parti: nessuna riga');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(format(
              'SELECT * FROM script.fn_get_sorgente_altre_parti(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'altre_conto'), (SELECT ddt_id FROM _d))),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT * FROM script.fn_get_sorgente_altre_parti(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'altre_nocol'), (SELECT ddt_id FROM _d)))],
    ARRAY['E_SORG_CONF', 'E_SORG_CONF'],
    '21) un''«altra parte» che porta un conto, o che non esiste: E_SORG_CONF');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT * FROM script.fn_get_sorgente_altre_parti(%s, -1, NULL)',
        (SELECT ord FROM _t))),
    'E_SORG_NOT_FOUND',
    '22) altre parti di un documento che non esiste: E_SORG_NOT_FOUND');

SELECT * FROM finish();

ROLLBACK;
