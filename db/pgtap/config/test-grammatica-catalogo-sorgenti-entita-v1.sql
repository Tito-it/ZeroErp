-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Una grammatica sola per i tipi di documento — lotto 0: il catalogo.
--   config.sorgenti e' il catalogo dei tipi di documento (G-1), e
--   config.tipi_entita porta lo stesso codice per vincolo.
--   Brief: brief-db-grammatica-unica-documenti (G-1, G-2, G-7 di Tid,
--   2026-10-18). ChangeSet: 20261019-14 (scope CATALOGO), -15 (is_sorgente,
--   colonna generata e FK), i due CSV di 80_data.
--
-- Elenco test (plan 22):
--  1) ogni sorgente ha la sua entita', dichiarata is_sorgente: il verso che
--       una FK non sa dire (le entita' comprendono anche cio' che non e' una
--       sorgente). ⭐ E' il presidio contro il secondo nome dello stesso tipo
--  2) ogni entita' is_sorgente ha sorgente_codice_interno = codice
--  3) la FK fk_tipi_entita_sorgenti punta a config.sorgenti(codice_interno)
--  4) un'entita' che si dichiara sorgente senza esserlo: 23503
--  5) la colonna generata non si scrive: 428C9
--  6) le sette sorgenti nuove di G-2, con la loro tabella, DOCUMENTO e
--       scope CATALOGO
--  7) ogni sorgente nuova punta a una tabella che esiste (target_table e'
--       regclass: il seed la risolve, qui si rilegge dal catalogo)
--  8) le tre entita' di G-7 che non sono sorgenti: is_sorgente falso
--  9) le entita' dei documenti di prima (lotti, giro, flusso...) che non
--       sono sorgenti restano fuori: is_sorgente falso
--  le colonne che il catalogo DICHIARA per nome (brief-db-email-documenti-stampati,
--  lotto A; changeSet 20261219-26, -27)
--  10) label_selector: la colonna dichiarata esiste nella tabella del tipo
--  11) controparte_selector: la colonna dichiarata esiste e porta un ruolo o
--       un conto (la sua FK a una colonna sola)
--  12) altre_parti_selector: ogni colonna dichiarata esiste e porta un ruolo
--  13) la controparte di ogni tipo di documento, e le altre parti: i valori
--       del seed, tipo per tipo
--  la data del documento (brief-db-email-documenti-stampati §7-ter; 20261220-22)
--  14) data_selector: la colonna dichiarata esiste nella tabella del tipo ed e'
--       un date (un istante non e' la data del documento)
--  15) i valori del seed, tipo per tipo, assenza dichiarata compresa
--  16) un nome che non e' un identificatore: chk_sorgenti_data_selector_identificatore
--  17) una data senza la tabella del documento: chk_sorgenti_data_sotto_documento
--  chi emette il documento (brief-db-revisione-script §4.4, Q-S-5; 20261223-01, -02, -04)
--  18) emittente_selector: la colonna dichiarata esiste e la sua FK dice un
--       emittente, il ruolo di un emittente o un conto
--  19) i valori del seed, tipo per tipo, assenza dichiarata compresa
--  20) ⭐ dichiarato, non indovinato: ogni tipo la cui tabella ha una FK ad
--       anagrafiche.emittenti_fiscali dichiara l'emittente. E' il presidio del
--       tipo nuovo: prima la colonna bastava averla
--  21) un nome che non e' un identificatore: chk_sorgenti_emittente_selector_identificatore
--  22) un emittente senza la tabella del documento: chk_sorgenti_emittente_sotto_documento
--
-- ⭐ Legge il SEED, non una popolazione: le righe le portano i due CSV di
--   80_data, presenti anche sul database ricostruito da zero.
-- ⚠️ Test 6: la tabella si legge da pg_class/pg_namespace, mai con
--   target_table::text — un regclass si stampa SENZA schema quando lo schema
--   e' nel search_path di chi legge (come app: «email_outbox», come owner:
--   «config.email_outbox»). Rosso della prima corsa di Tid, 2026-10-19.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- 1) ogni sorgente ha la sua entita'
SELECT is_empty(
    $$SELECT s.codice_interno
        FROM config.sorgenti s
        LEFT JOIN config.tipi_entita te
               ON te.codice = s.codice_interno AND te.is_sorgente
       WHERE te.codice IS NULL
       ORDER BY 1$$,
    '1) ogni sorgente ha la sua entita'' con lo stesso codice, dichiarata is_sorgente');

-- 2) colonna generata = codice
SELECT is_empty(
    $$SELECT codice FROM config.tipi_entita
       WHERE is_sorgente AND sorgente_codice_interno IS DISTINCT FROM codice
      UNION ALL
      SELECT codice FROM config.tipi_entita
       WHERE NOT is_sorgente AND sorgente_codice_interno IS NOT NULL$$,
    '2) sorgente_codice_interno vale il codice solo per le entita'' is_sorgente');

-- 3) la FK
SELECT fk_ok('config', 'tipi_entita', 'sorgente_codice_interno',
             'config', 'sorgenti', 'codice_interno',
             '3) fk_tipi_entita_sorgenti: tipi_entita.sorgente_codice_interno -> sorgenti.codice_interno');

-- 4) un'entita' che non e' una sorgente non si dichiara tale
SAVEPOINT t4;
SELECT throws_ok(
    $$UPDATE config.tipi_entita SET is_sorgente = true WHERE codice = 'TASK_RUN'$$,
    '23503', NULL,
    '4) TASK_RUN dichiarato sorgente: la FK lo rifiuta (TASK_RUN e non LOTTO: LOTTO dichiara una tabella, e il CHECK chk_tipi_entita_tabella_non_sorgente rifiuterebbe prima della FK)');
ROLLBACK TO SAVEPOINT t4;

-- 5) la colonna generata non si scrive
SAVEPOINT t5;
SELECT throws_ok(
    $$UPDATE config.tipi_entita SET sorgente_codice_interno = 'DDT_VENDITA' WHERE codice = 'LOTTO'$$,
    '428C9', NULL,
    '5) sorgente_codice_interno e'' generata: non si scrive');
ROLLBACK TO SAVEPOINT t5;

-- 6) le sette sorgenti nuove
-- rev 2026-11-09 (brief-db-sorgente-documento-e-riga §7.3, G-2; 20261110-19): le sette
--   si scelgono per CODICE, non per scope. Lo scope CATALOGO non e' «le sorgenti di G-2»:
--   dice solo che nessun meccanismo legge il tipo per scope, e dal ritiro di MAGAZZINO ci
--   sta anche EVENTO_ASSET (categoria EVENTO). Col filtro sullo scope ogni tipo nuovo a
--   catalogo avrebbe fatto diventare rosso un test che parla d'altro.
SELECT results_eq(
    $$SELECT s.codice_interno::text, (n.nspname::text || '.' || c.relname::text) COLLATE "default",
             s.categoria::text, s.scope::text, s.key_selector
        FROM config.sorgenti s
        JOIN pg_class c     ON c.oid = s.target_table
        JOIN pg_namespace n ON n.oid = c.relnamespace
       WHERE s.codice_interno IN ('DDT_ACQUISTO', 'DISTINTA_INCASSO', 'EMAIL', 'INVENTARIO',
                                  'ORDINE_ACQUISTO', 'RETTIFICA', 'TRASFERIMENTO')
       ORDER BY s.codice_interno$$,
    $$VALUES ('DDT_ACQUISTO',     'acquisti.ddt',                'DOCUMENTO', 'CATALOGO', 'id'),
             ('DISTINTA_INCASSO', 'pagamenti.vendite_contabili', 'DOCUMENTO', 'CATALOGO', 'id'),
             ('EMAIL',            'config.email_outbox',         'DOCUMENTO', 'CATALOGO', 'id'),
             ('INVENTARIO',       'magazzino.inventari',         'DOCUMENTO', 'CATALOGO', 'id'),
             ('ORDINE_ACQUISTO',  'acquisti.ordini',             'DOCUMENTO', 'CATALOGO', 'id'),
             ('RETTIFICA',        'magazzino.rettifiche',        'DOCUMENTO', 'CATALOGO', 'id'),
             ('TRASFERIMENTO',    'magazzino.trasferimenti',     'DOCUMENTO', 'CATALOGO', 'id')$$,
    '6) le sorgenti di G-2: tabella, categoria DOCUMENTO, scope CATALOGO, chiave id');

-- 7) target_table risolta su una tabella vera
SELECT is_empty(
    $$SELECT s.codice_interno
        FROM config.sorgenti s
        LEFT JOIN pg_class c ON c.oid = s.target_table AND c.relkind IN ('r', 'p')
       WHERE s.scope = 'CATALOGO' AND c.oid IS NULL$$,
    '7) ogni sorgente CATALOGO punta a una tabella che esiste');

-- 8) G-7: entita' con note che non sono sorgenti
SELECT results_eq(
    $$SELECT codice, is_sorgente FROM config.tipi_entita
       WHERE codice IN ('ARTICOLO_COMPONENTE', 'ASSET', 'MOVIMENTO')
       ORDER BY codice$$,
    $$VALUES ('ARTICOLO_COMPONENTE', false), ('ASSET', false), ('MOVIMENTO', false)$$,
    '8) ARTICOLO_COMPONENTE, ASSET, MOVIMENTO: a catalogo, non sorgenti');

-- 9) cio' che non e' una sorgente resta fuori
SELECT is_empty(
    $$SELECT codice FROM config.tipi_entita
       WHERE is_sorgente
         AND codice IN ('LOTTO', 'TASK_RUN', 'FLUSSO', 'DEFINIZIONE_WORKFLOW',
                        'LISTINO_VERSIONE', 'ARTICOLO', 'PROMO_ARTICOLO')$$,
    '9) le entita'' che non sono documenti non si dichiarano sorgenti');

-- 10) label_selector punta a una colonna che esiste
-- ⭐ Un nome di colonna in un catalogo non ha FK che lo tenga: una rinomina della
--   colonna lo lascerebbe morto, e script.fn_sorgente_documento risponderebbe una
--   riga tutta NULL. Si rilegge dal catalogo di sistema, per ogni riga attiva.
SELECT is_empty(
    $$SELECT s.codice_interno
        FROM config.sorgenti s
       WHERE s.label_selector IS NOT NULL
         AND NOT EXISTS (SELECT 1 FROM pg_attribute a
                          WHERE a.attrelid = s.target_table
                            AND a.attname  = s.label_selector::name
                            AND a.attnum > 0 AND NOT a.attisdropped)$$,
    '10) label_selector: ogni colonna dichiarata esiste nella tabella del tipo');

-- 11) controparte_selector punta a una colonna che porta un ruolo o un conto
SELECT is_empty(
    $$SELECT s.codice_interno, s.controparte_selector
        FROM config.sorgenti s
       WHERE s.controparte_selector IS NOT NULL
         AND script.fn_sorgente_colonna_parte(s.target_table, s.controparte_selector::name)
             IS DISTINCT FROM 'RUOLO'
         AND script.fn_sorgente_colonna_parte(s.target_table, s.controparte_selector::name)
             IS DISTINCT FROM 'CONTO'$$,
    '11) controparte_selector: ogni colonna dichiarata esiste e porta un ruolo o un conto');

-- 12) altre_parti_selector: ogni voce porta un ruolo
SELECT is_empty(
    $$SELECT s.codice_interno, v.colonna
        FROM config.sorgenti s
       CROSS JOIN LATERAL unnest(s.altre_parti_selector) AS v(colonna)
       WHERE script.fn_sorgente_colonna_parte(s.target_table, v.colonna::name)
             IS DISTINCT FROM 'RUOLO'$$,
    '12) altre_parti_selector: ogni colonna dichiarata esiste e porta un ruolo');

-- 13) i valori del seed, tipo per tipo
-- ⭐ La controparte non si deduce dalla presenza di una colonna: sulla bolla di
--   vendita e' il destinatario, su quella d'acquisto il mittente. Un tipo nuovo che
--   stampa entra qui col suo valore, o con la sua assenza dichiarata.
SELECT results_eq(
    $$SELECT s.codice_interno::text, s.controparte_selector::text, s.altre_parti_selector
        FROM config.sorgenti s
       WHERE s.controparte_selector IS NOT NULL OR s.altre_parti_selector IS NOT NULL
       ORDER BY s.codice_interno$$,
    $$VALUES ('ATTIVITA_CONSUMI',    'billing_account_id',             NULL::text[]),
             ('COMMESSA',            'billing_account_id',             NULL),
             ('CONTRATTO',           'billing_account_id',             NULL),
             ('DDT_ACQUISTO',        'mittente_soggetto_ruolo_id',     NULL),
             ('DDT_VENDITA',         'destinatario_soggetto_ruolo_id', ARRAY['vettore_soggetto_ruolo_id']),
             ('FATTURA',             'billing_account_id',             NULL),
             ('OFFERTA_COMMERCIALE', 'billing_account_id',             NULL),
             ('ORDINE_ACQUISTO',     'soggetto_ruolo_id',              NULL),
             ('ORDINE_VENDITA',      'soggetto_ruolo_id',              ARRAY['agente_soggetto_ruolo_id']),
             ('PREVENTIVO',          'billing_account_id',             NULL),
             ('RESO_VENDITA',        'destinatario_soggetto_ruolo_id', NULL),
             ('RICEVUTA',            'soggetto_ruolo_id',              NULL)$$,
    '13) la controparte e le altre parti di ogni tipo di documento sono quelle del seed');

-- 14) data_selector punta a una colonna date
SELECT is_empty(
    $$SELECT s.codice_interno, s.data_selector
        FROM config.sorgenti s
       WHERE s.data_selector IS NOT NULL
         AND NOT EXISTS (SELECT 1 FROM pg_attribute a
                          WHERE a.attrelid = s.target_table
                            AND a.attname  = s.data_selector::name
                            AND a.atttypid = 'date'::regtype
                            AND a.attnum > 0 AND NOT a.attisdropped)$$,
    '14) data_selector: ogni colonna dichiarata esiste nella tabella del tipo ed e'' un date');

-- 15) i valori del seed, tipo per tipo: un tipo nuovo entra qui con la sua data, o
--   con la sua assenza dichiarata
SELECT results_eq(
    $$SELECT s.codice_interno::text, s.data_selector::text
        FROM config.sorgenti s
       ORDER BY s.codice_interno$$,
    $$VALUES ('ATTIVITA_CONSUMI',    NULL::text),
             -- 2027-01-01: il carrello del negozio non e' un documento che si stampa:
             --   ne' data ne' emittente dichiarati (qui e al 19).
             ('CARRELLO_NEGOZIO',    NULL),
             ('COMMESSA',            'data_apertura'),
             ('CONTRATTO',           'data'),
             ('DDT_ACQUISTO',        'data'),
             ('DDT_VENDITA',         'data'),
             ('DISTINTA_INCASSO',    'data_contabile'),
             ('EMAIL',               NULL),
             ('EVENTO_ASSET',        NULL),
             ('FATTURA',             'data'),
             ('INVENTARIO',          'data'),
             ('OFFERTA_COMMERCIALE', 'data'),
             ('ORDINE_ACQUISTO',     'data'),
             ('ORDINE_VENDITA',      'data'),
             ('PREVENTIVO',          'data'),
             ('RESO_VENDITA',        'data'),
             ('RETTIFICA',           'data'),
             ('RICEVUTA',            'data_emissione'),
             ('TRASFERIMENTO',       'data')$$,
    '15) la data del documento di ogni tipo e'' quella del seed');

-- 16, 17) i CHECK di forma
SELECT throws_ok(
    $$UPDATE config.sorgenti SET data_selector = 'Data documento' WHERE codice_interno = 'PREVENTIVO'$$,
    '23514', NULL,
    '16) data_selector e'' il nome di una colonna, non un testo libero');

SELECT throws_like(
    $$UPDATE config.sorgenti
         SET target_table = NULL, controparte_selector = NULL, altre_parti_selector = NULL,
             righe_table = NULL, righe_fk_column = NULL, emittente_selector = NULL
       WHERE codice_interno = 'PREVENTIVO'$$,
    '%chk_sorgenti_data_sotto_documento%',
    '17) una data del documento senza la tabella del documento non si dichiara');

-- 18) emittente_selector punta a una colonna che dice un emittente
-- ⭐ Il ruolo conta solo se e' quello di un emittente: la FK deve puntare ad
--   anagrafiche.emittenti_fiscali. Un ruolo qualunque (il cliente, il fornitore)
--   per il BB e' RUOLO lo stesso, e a runtime darebbe E_SORG_EMITTENTE_NON_RISOLTO.
SELECT is_empty(
    $$SELECT s.codice_interno, s.emittente_selector
        FROM config.sorgenti s
       WHERE s.emittente_selector IS NOT NULL
         AND NOT (   script.fn_sorgente_colonna_parte(s.target_table, s.emittente_selector::name)
                         IN ('EMITTENTE', 'CONTO')
                  OR (    script.fn_sorgente_colonna_parte(s.target_table, s.emittente_selector::name) = 'RUOLO'
                      AND EXISTS (SELECT 1
                                    FROM pg_constraint c
                                    JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
                                   WHERE c.conrelid = s.target_table
                                     AND c.contype = 'f'
                                     AND cardinality(c.conkey) = 1
                                     AND a.attname = s.emittente_selector::name
                                     AND c.confrelid = 'anagrafiche.emittenti_fiscali'::regclass)))$$,
    '18) emittente_selector: ogni colonna dichiarata esiste e dice un emittente, il ruolo di un emittente o un conto');

-- 19) i valori del seed, tipo per tipo: un tipo nuovo entra qui col suo emittente, o
--   con la sua assenza dichiarata
SELECT results_eq(
    $$SELECT s.codice_interno::text, s.emittente_selector::text
        FROM config.sorgenti s
       ORDER BY s.codice_interno$$,
    $$VALUES ('ATTIVITA_CONSUMI',    'billing_account_id'),
             ('CARRELLO_NEGOZIO',    NULL),
             ('COMMESSA',            'emittente_soggetto_ruolo_id'),
             ('CONTRATTO',           'emittente_fiscale_id'),
             ('DDT_ACQUISTO',        NULL),
             ('DDT_VENDITA',         'emittente_fiscale_id'),
             ('DISTINTA_INCASSO',    'emittente_soggetto_ruolo_id'),
             ('EMAIL',               'emittente_fiscale_id'),
             ('EVENTO_ASSET',        NULL),
             ('FATTURA',             'emittente_soggetto_ruolo_id'),
             ('INVENTARIO',          NULL),
             ('OFFERTA_COMMERCIALE', 'emittente_fiscale_id'),
             ('ORDINE_ACQUISTO',     NULL),
             ('ORDINE_VENDITA',      'emittente_fiscale_id'),
             ('PREVENTIVO',          'emittente_fiscale_id'),
             ('RESO_VENDITA',        'emittente_fiscale_id'),
             ('RETTIFICA',           NULL),
             ('RICEVUTA',            'billing_account_id'),
             ('TRASFERIMENTO',       NULL)$$,
    '19) chi emette il documento di ogni tipo e'' quello del seed');

-- 20) dichiarato, non indovinato
SELECT is_empty(
    $$SELECT s.codice_interno
        FROM config.sorgenti s
       WHERE s.emittente_selector IS NULL
         AND EXISTS (SELECT 1
                       FROM pg_constraint c
                      WHERE c.conrelid = s.target_table
                        AND c.contype = 'f'
                        AND cardinality(c.conkey) = 1
                        AND c.confrelid = 'anagrafiche.emittenti_fiscali'::regclass)$$,
    '20) ogni tipo la cui tabella ha una FK ad anagrafiche.emittenti_fiscali dichiara emittente_selector');

-- 21, 22) i CHECK di forma
SELECT throws_like(
    $$UPDATE config.sorgenti SET emittente_selector = 'Chi emette' WHERE codice_interno = 'PREVENTIVO'$$,
    '%chk_sorgenti_emittente_selector_identificatore%',
    '21) emittente_selector e'' il nome di una colonna, non un testo libero');

SELECT throws_like(
    $$UPDATE config.sorgenti
         SET target_table = NULL, controparte_selector = NULL, altre_parti_selector = NULL,
             righe_table = NULL, righe_fk_column = NULL, data_selector = NULL
       WHERE codice_interno = 'PREVENTIVO'$$,
    '%chk_sorgenti_emittente_sotto_documento%',
    '22) chi emette il documento non si dichiara senza la tabella del documento');

SELECT * FROM finish();
ROLLBACK;
