-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Chi emette un documento, per la sorgente polimorfa: la colonna dell'emittente
--   si DICHIARA nel catalogo (config.sorgenti.emittente_selector), non si legge
--   dalla presenza di una colonna.
--   script.fn_get_sorgente_emittente_sr_id, script.fn_sorgente_colonna_parte.
--   Brief: brief-db-revisione-script §4.4 (Q-S-5; D-SU-1, D-SU-2).
--   ChangeSet: 20261223-01 (la colonna), -02 (il verdetto EMITTENTE), -04.
--
-- I casi si COSTRUISCONO: una bolla nata da un ordine (emittente e conto), una
--   bolla senza conto, una commessa. Il catalogo incoerente si fabbrica su
--   sorgenti di prova (fn_pgtap_crea_sorgente) che puntano a vendite.ddt: le righe
--   vere del catalogo le asserisce config/test-grammatica-catalogo-sorgenti-entita-v1.
--
-- Elenco test (plan 10):
--   1) la FK ad anagrafiche.emittenti_fiscali.id: EMITTENTE; la colonna
--        emittente_soggetto_ruolo_id della commessa: RUOLO
--   2) la bolla, col tipo del catalogo: l'emittente della bolla, tradotto nel suo ruolo
--   3) la commessa, col tipo del catalogo: il ruolo, che e' quello di un emittente
--   4) il conto dichiarato come strada: l'emittente che fattura il conto
--   5) ⭐ dichiarata, non presente: la sorgente che dichiara il conto, su una bolla
--        che il conto non ce l'ha, NON ripiega sull'emittente_fiscale_id che la
--        tabella ha: E_SORG_EMITTENTE_NON_RISOLTO
--   6) il tipo che non dichiara l'emittente -> E_SORG_CONF, mai un NULL (D-SU-1)
--   7) colonna dichiarata che non esiste, o senza una FK di parte -> E_SORG_CONF
--   8) un ruolo che non e' di un emittente (il destinatario) -> E_SORG_EMITTENTE_NON_RISOLTO
--   9) documento che non esiste -> E_SORG_NOT_FOUND, anche per il tipo senza
--        emittente: tipo, chiave e documento li giudica il preambolo comune
--  10) la controparte non legge una colonna che porta un emittente -> E_SORG_CONF
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- Il mondo
-- ============================================================
-- Ogni builder in un'istruzione sua.
CREATE TEMP TABLE _d AS
SELECT * FROM dbops.fn_pgtap_crea_ddt_da_ordine('PGT-EMI-D', 'DRAFT');
-- Una bolla senza ordine, in bozza, a cui il test toglie il conto (caso 5): su una
-- bolla nata da un ordine il conto e' quello dell'ordine, e non si toglie.
CREATE TEMP TABLE _d2 AS
SELECT * FROM dbops.fn_pgtap_crea_ddt_senza_ordine('PGT-EMI-D2', 'DRAFT');
CREATE TEMP TABLE _c AS
SELECT * FROM dbops.fn_pgtap_crea_commessa('PGT-EMI-C');

UPDATE vendite.ddt SET billing_account_id = NULL
 WHERE id = (SELECT ddt_id FROM _d2);

CREATE TEMP TABLE _t AS
SELECT (SELECT id FROM config.sorgenti WHERE codice_interno = 'DDT_VENDITA') AS ddt,
       (SELECT id FROM config.sorgenti WHERE codice_interno = 'COMMESSA')    AS commessa;

-- Le righe come sono a database: il test confronta la funzione con la tabella.
CREATE TEMP TABLE _vivo AS
SELECT (SELECT ef.soggetto_ruolo_id
          FROM vendite.ddt d
          JOIN anagrafiche.emittenti_fiscali ef ON ef.id = d.emittente_fiscale_id
         WHERE d.id = (SELECT ddt_id FROM _d))                         AS ruolo_ddt,
       (SELECT c.emittente_soggetto_ruolo_id
          FROM vendite.commesse c
         WHERE c.id = (SELECT commessa_id FROM _c))                     AS ruolo_commessa,
       (SELECT anagrafiche.fn_get_emittente_fiscale_id(d.billing_account_id)
          FROM vendite.ddt d
         WHERE d.id = (SELECT ddt_id FROM _d))                         AS ruolo_dal_conto;

-- Le sorgenti di prova, tutte sulla tabella delle bolle. Nascono senza
-- emittente_selector.
CREATE TEMP TABLE _s (nome text PRIMARY KEY, id bigint);
INSERT INTO _s SELECT 'conto',     dbops.fn_pgtap_crea_sorgente('PGT_EMI_CONTO', 'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'nessuno',   dbops.fn_pgtap_crea_sorgente('PGT_EMI_SENZA', 'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'nocol',     dbops.fn_pgtap_crea_sorgente('PGT_EMI_NOCOL', 'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'nofk',      dbops.fn_pgtap_crea_sorgente('PGT_EMI_NOFK',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'altrui',    dbops.fn_pgtap_crea_sorgente('PGT_EMI_DEST',  'vendite.ddt'::regclass);
INSERT INTO _s SELECT 'ctp_emitt', dbops.fn_pgtap_crea_sorgente('PGT_EMI_CTP',   'vendite.ddt'::regclass);

UPDATE config.sorgenti SET emittente_selector = 'billing_account_id'
 WHERE id = (SELECT id FROM _s WHERE nome = 'conto');
UPDATE config.sorgenti SET emittente_selector = 'colonna_che_non_esiste'
 WHERE id = (SELECT id FROM _s WHERE nome = 'nocol');
UPDATE config.sorgenti SET emittente_selector = 'numero'
 WHERE id = (SELECT id FROM _s WHERE nome = 'nofk');
UPDATE config.sorgenti SET emittente_selector = 'destinatario_soggetto_ruolo_id'
 WHERE id = (SELECT id FROM _s WHERE nome = 'altrui');
-- Caso 10: una controparte dichiarata su una colonna che porta un emittente.
UPDATE config.sorgenti SET controparte_selector = 'emittente_fiscale_id'
 WHERE id = (SELECT id FROM _s WHERE nome = 'ctp_emitt');

-- ============================================================
-- 1. Che cosa porta la colonna
-- ============================================================
SELECT is(
    ARRAY[script.fn_sorgente_colonna_parte('vendite.ddt'::regclass, 'emittente_fiscale_id'),
          script.fn_sorgente_colonna_parte('vendite.commesse'::regclass, 'emittente_soggetto_ruolo_id')],
    ARRAY['EMITTENTE', 'RUOLO'],
    '1) la FK ad emittenti_fiscali.id dice EMITTENTE; quella al ruolo dell''emittente dice RUOLO');

-- ============================================================
-- 2..5. L'emittente, dalla colonna dichiarata
-- ============================================================
SELECT ok(
    (SELECT ruolo_ddt FROM _vivo) IS NOT NULL
    AND script.fn_get_sorgente_emittente_sr_id(
            (SELECT ddt FROM _t), (SELECT ddt_id FROM _d), NULL)
        = (SELECT ruolo_ddt FROM _vivo),
    '2) la bolla: l''emittente fiscale della bolla, tradotto nel suo ruolo');

SELECT ok(
    (SELECT ruolo_commessa FROM _vivo) IS NOT NULL
    AND script.fn_get_sorgente_emittente_sr_id(
            (SELECT commessa FROM _t), (SELECT commessa_id FROM _c), NULL)
        = (SELECT ruolo_commessa FROM _vivo),
    '3) la commessa: il ruolo dichiarato, che e'' quello di un emittente');

SELECT ok(
    (SELECT ruolo_dal_conto FROM _vivo) IS NOT NULL
    AND script.fn_get_sorgente_emittente_sr_id(
            (SELECT id FROM _s WHERE nome = 'conto'), (SELECT ddt_id FROM _d), NULL)
        = (SELECT ruolo_dal_conto FROM _vivo),
    '4) il conto dichiarato: l''emittente che fattura il conto');

SELECT is(
    ARRAY[(SELECT (d.emittente_fiscale_id IS NOT NULL AND d.billing_account_id IS NULL)::text
             FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _d2)),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'conto'), (SELECT ddt_id FROM _d2)))],
    ARRAY['true', 'E_SORG_EMITTENTE_NON_RISOLTO'],
    '5) dichiarata, non presente: senza il conto dichiarato non si ripiega sull''emittente che la tabella ha');

-- ============================================================
-- 6..10. Fail-closed
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT script.fn_get_sorgente_emittente_sr_id(%s, %s, NULL)',
        (SELECT id FROM _s WHERE nome = 'nessuno'), (SELECT ddt_id FROM _d))),
    'E_SORG_CONF',
    '6) il tipo che non dichiara l''emittente: E_SORG_CONF, mai un NULL');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'nocol'), (SELECT ddt_id FROM _d))),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'nofk'), (SELECT ddt_id FROM _d)))],
    ARRAY['E_SORG_CONF', 'E_SORG_CONF'],
    '7) colonna dichiarata che non esiste, o senza una FK di parte: E_SORG_CONF');

SELECT is(
    ARRAY[(SELECT (d.destinatario_soggetto_ruolo_id IS NOT NULL
                   AND NOT EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali ef
                                    WHERE ef.soggetto_ruolo_id = d.destinatario_soggetto_ruolo_id))::text
             FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _d)),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, %s, NULL)',
              (SELECT id FROM _s WHERE nome = 'altrui'), (SELECT ddt_id FROM _d)))],
    ARRAY['true', 'E_SORG_EMITTENTE_NON_RISOLTO'],
    '8) un ruolo che non e'' di un emittente non e'' una risposta: E_SORG_EMITTENTE_NON_RISOLTO');

SELECT is(
    ARRAY[dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, -1, NULL)', (SELECT ddt FROM _t))),
          dbops.fn_pgtap_codice_errore(format(
              'SELECT script.fn_get_sorgente_emittente_sr_id(%s, -1, NULL)',
              (SELECT id FROM _s WHERE nome = 'nessuno')))],
    ARRAY['E_SORG_NOT_FOUND', 'E_SORG_NOT_FOUND'],
    '9) documento che non esiste: E_SORG_NOT_FOUND, anche per il tipo che non dichiara l''emittente');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT * FROM script.fn_get_sorgente_controparte_sr_id(%s, %s, NULL)',
        (SELECT id FROM _s WHERE nome = 'ctp_emitt'), (SELECT ddt_id FROM _d))),
    'E_SORG_CONF',
    '10) la controparte non legge una colonna che porta un emittente: E_SORG_CONF');

SELECT * FROM finish();
ROLLBACK;
