-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- I contatori dei registri non arretrano: vendite.registri_fatturazione_progressivi.
--   Brief: brief-db-contatori-non-arretrano (Q-1 … Q-6, accolte da Tid il 2026-12-22).
--   Q-1  last_numero e ultima_data non scendono (guard a10, scritto a mano)
--   Q-2  un contatore non si cancella, nemmeno per cascata dal registro (DELETE_BLOCK)
--   Q-3  la chiave (registro_id, anno, serie) non si cambia (LOCK_COLUMNS)
--   Q-4  attivo resta libero
--   Q-5  un INSERT diretto parte almeno dal seme, che il motore e il guard leggono
--        dalla stessa funzione (vendite.fn_seme_secchio_progressivo)
--   Q-6  la porta di manutenzione e' del solo migratore
--
-- Gira come l'applicazione (runner di default). E' il punto: le cinque scritture
-- pericolose arrivano da un UPDATE, un DELETE o un INSERT diretti, e la porta si
-- prova accesa dall'app (test 12, 13), che non deve aprire niente. Il lato del
-- migratore, che con la GUC accesa passa e lascia la traccia, e' il contratto di
-- script.fn_porta_manutenzione_aperta e si prova li': da qui la sessione non e'
-- del migratore.
--
-- Il registro si FABBRICA (regola zero): emittente dal builder, registri dal
-- provisioning che il builder attraversa, contatore dal motore. Anni fissi e
-- lontani (2103 …) per non toccare i secchi dei documenti veri.
--
-- Elenco test (plan 22):
--    1) fixture: il motore ha numerato tre volte, contatore a 3
--    2) UPDATE che abbassa last_numero: E_CONTATORE_NON_ARRETRA
--    3) UPDATE che abbassa ultima_data: E_CONTATORE_NON_ARRETRA
--    4) UPDATE che mette ultima_data a NULL: E_CONTATORE_NON_ARRETRA
--    5) abbassare insieme a un cambio lecito, in un'istruzione sola: rifiutato
--    6) DELETE del contatore: E_DELETE_NOT_ALLOWED
--    7) DELETE del registro, cioe' la cascata: E_DELETE_NOT_ALLOWED
--    8) UPDATE dell'anno: E_CONTATORE_CHIAVE_IMMUTABILE
--    9) UPDATE della serie: E_CONTATORE_CHIAVE_IMMUTABILE
--   10) UPDATE del registro: E_CONTATORE_CHIAVE_IMMUTABILE (parla prima del padre)
--   11) salvataggio identico: passa
--   12) l'app accende la porta e abbassa: rifiutato lo stesso
--   13) l'app accende la porta e cancella: rifiutato lo stesso
--   14) last_numero sale: passa
--   15) attivo si spegne e si riaccende: passa
--   16) INSERT di un secchio d'anno nuovo, senza secchio continuo: parte da 0
--   17) ultima_data da NULL a una data: passa
--   18) INSERT del secchio continuo sotto il seme: E_CONTATORE_SOTTO_IL_SEME
--   19) INSERT del secchio continuo al seme: passa
--   20) il motore crea il secchio nuovo dal seme, e prosegue attraverso il guard
--   21) seme e lock hanno una sede sola: il motore e il guard li chiamano, non li ricalcolano
--   22) i tre codici sono vivi, CONFLITTO_STATO, con la frase italiana
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- I builder aprono e richiudono da se' la finestra dei differiti.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- L'esito di un'istruzione: 'ok', oppure il codice di dominio (canale
-- CONSTRAINT di script.fn_log_and_raise_error), oppure lo SQLSTATE e il
-- messaggio per un errore che non e' di dominio. Un rifiuto per la ragione
-- sbagliata (una FK, una UNIQUE) esce col suo SQLSTATE e fa rosso.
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

-- ============================================================
-- 1) Fixture
-- ============================================================
CREATE TEMP TABLE _ef AS SELECT * FROM dbops.fn_pgtap_crea_emittente('PGTCNA');

-- Il registro DDT generale dell'emittente, nato dal provisioning; e un secondo
-- registro dello stesso emittente, per lo spostamento del test 10.
CREATE TEMP TABLE _reg AS
SELECT (SELECT r.id FROM vendite.registri_fatturazione r
         WHERE r.emittente_soggetto_ruolo_id = e.soggetto_ruolo_id
           AND r.famiglia_documento = 'DDT_VENDITA'
           AND r.utility_id IS NULL AND r.attivo
         ORDER BY r.id LIMIT 1) AS registro_id,
       (SELECT r.id FROM vendite.registri_fatturazione r
         WHERE r.emittente_soggetto_ruolo_id = e.soggetto_ruolo_id
           AND r.famiglia_documento <> 'DDT_VENDITA'
         ORDER BY r.id LIMIT 1) AS altro_registro_id
  FROM _ef e;

SELECT vendite.fn_get_next_progressivo(g.registro_id, d.giorno, NULL, '', NULL, 'DDT_VENDITA')
  FROM _reg g
 CROSS JOIN (VALUES (DATE '2103-03-10'), (DATE '2103-03-11'), (DATE '2103-03-12')) AS d(giorno);

CREATE TEMP TABLE _cnt AS
SELECT p.id, p.registro_id
  FROM vendite.registri_fatturazione_progressivi p
  JOIN _reg g ON g.registro_id = p.registro_id
 WHERE p.anno = 2103 AND p.serie = '';

SELECT is(
    (SELECT p.last_numero || '|' || p.ultima_data || '|' || (g.altro_registro_id IS NOT NULL)
       FROM vendite.registri_fatturazione_progressivi p
       JOIN _cnt c ON c.id = p.id
      CROSS JOIN _reg g),
    '3|2103-03-12|true',
    '1) fixture: il motore ha numerato tre volte, e c''e'' un secondo registro');

-- ============================================================
-- 2-5) Q-1: non scende
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET last_numero = 2 WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_NON_ARRETRA',
    '2) UPDATE che abbassa last_numero: E_CONTATORE_NON_ARRETRA');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET ultima_data = DATE ''2103-03-01'' WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_NON_ARRETRA',
    '3) UPDATE che abbassa ultima_data: E_CONTATORE_NON_ARRETRA');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET ultima_data = NULL WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_NON_ARRETRA',
    '4) UPDATE che toglie ultima_data: E_CONTATORE_NON_ARRETRA');

-- Un'istruzione sola, come chiedono le linee guida trigger: due UPDATE separati
-- sarebbero verdi anche con un guard che guarda una colonna alla volta.
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi
            SET attivo = false, last_numero = 1, ultima_data = DATE ''2103-04-01''
          WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_NON_ARRETRA',
    '5) abbassare insieme a cambi leciti, in un''istruzione sola: rifiutato');

-- ============================================================
-- 6-7) Q-2: non si cancella
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'DELETE FROM vendite.registri_fatturazione_progressivi WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_DELETE_NOT_ALLOWED',
    '6) DELETE del contatore: E_DELETE_NOT_ALLOWED');

-- La cascata di fk_registri_progressivi_registro attraversa il BEFORE DELETE
-- del contatore: cancellare il registro e' cancellare i suoi contatori.
SELECT is(
    pg_temp.esito(format(
        'DELETE FROM vendite.registri_fatturazione WHERE id = %s',
        (SELECT registro_id FROM _reg))),
    'E_DELETE_NOT_ALLOWED',
    '7) DELETE del registro che ha numerato, cioe'' la cascata: E_DELETE_NOT_ALLOWED');

-- ============================================================
-- 8-10) Q-3: la chiave non si cambia
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET anno = 2109 WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_CHIAVE_IMMUTABILE',
    '8) UPDATE dell''anno: E_CONTATORE_CHIAVE_IMMUTABILE');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET serie = ''PGT'' WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_CHIAVE_IMMUTABILE',
    '9) UPDATE della serie: E_CONTATORE_CHIAVE_IMMUTABILE');

-- Il lucchetto sta in a03 e parla prima di ogni guard del valore: l'operatore
-- legge «non si cambia», non un giudizio sul registro nuovo.
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET registro_id = %s WHERE id = %s',
        (SELECT altro_registro_id FROM _reg), (SELECT id FROM _cnt))),
    'E_CONTATORE_CHIAVE_IMMUTABILE',
    '10) UPDATE del registro: E_CONTATORE_CHIAVE_IMMUTABILE');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi
            SET last_numero = last_numero, ultima_data = ultima_data, anno = anno
          WHERE id = %s',
        (SELECT id FROM _cnt))),
    'ok',
    '11) salvataggio identico: passa');

-- ============================================================
-- 12-13) Q-6: la porta accesa dall'app non apre niente
-- ============================================================
SELECT set_config('zeroerp.maintenance_progressivi', 'on', true);

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET last_numero = 2 WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_CONTATORE_NON_ARRETRA',
    '12) l''app accende la porta e abbassa: rifiutato lo stesso');

SELECT is(
    pg_temp.esito(format(
        'DELETE FROM vendite.registri_fatturazione_progressivi WHERE id = %s',
        (SELECT id FROM _cnt))),
    'E_DELETE_NOT_ALLOWED',
    '13) l''app accende la porta e cancella: rifiutato lo stesso');

SELECT set_config('zeroerp.maintenance_progressivi', '', true);

-- ============================================================
-- 14-17) I gemelli che passano
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET last_numero = 10 WHERE id = %s',
        (SELECT id FROM _cnt))),
    'ok',
    '14) last_numero sale: passa (resta un buco, che la guida accetta)');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET attivo = false WHERE id = %s',
        (SELECT id FROM _cnt)))
    || '|' ||
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET attivo = true WHERE id = %s',
        (SELECT id FROM _cnt))),
    'ok|ok',
    '15) attivo si spegne e si riaccende: passa');

-- Sotto ANNUALE, senza secchio continuo, un anno nuovo riparte da 0: e'
-- l'azzeramento di Capodanno, e il seme lo dice.
SELECT is(
    pg_temp.esito(format(
        'INSERT INTO vendite.registri_fatturazione_progressivi
                (registro_id, anno, serie, last_numero, attivo)
         VALUES (%s, 2104, '''', 0, true)',
        (SELECT registro_id FROM _reg))),
    'ok',
    '16) INSERT di un secchio d''anno nuovo, senza secchio continuo: parte da 0');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.registri_fatturazione_progressivi SET ultima_data = DATE ''2104-01-05''
          WHERE registro_id = %s AND anno = 2104 AND serie = ''''',
        (SELECT registro_id FROM _reg))),
    'ok',
    '17) ultima_data da NULL a una data: passa');

-- ============================================================
-- 18-20) Q-5: l'INSERT diretto e il seme
-- ============================================================
-- Il secchio continuo (anno 0) attraversa tutti gli anni: il suo seme e' il
-- massimo di tutti i secchi del registro e della serie, cioe' 10.
SELECT is(
    pg_temp.esito(format(
        'INSERT INTO vendite.registri_fatturazione_progressivi
                (registro_id, anno, serie, last_numero, attivo)
         VALUES (%s, 0, '''', 9, true)',
        (SELECT registro_id FROM _reg))),
    'E_CONTATORE_SOTTO_IL_SEME',
    '18) INSERT del secchio continuo sotto il seme: E_CONTATORE_SOTTO_IL_SEME');

SELECT is(
    pg_temp.esito(format(
        'INSERT INTO vendite.registri_fatturazione_progressivi
                (registro_id, anno, serie, last_numero, attivo)
         VALUES (%s, 0, '''', 10, true)',
        (SELECT registro_id FROM _reg))),
    'ok',
    '19) INSERT del secchio continuo al seme: passa');

-- Il secchio 2105 non c'e': il motore lo crea dal seme, e col secchio continuo a
-- 10 parte da 10 e consegna 11; la chiamata dopo prosegue a 12, attraverso il
-- guard. ⚠️ Le date stanno sopra il pavimento della sequenza, che dal test 17 e'
-- il 2104-01-05: il cancello delle date guarda TUTTI i secchi della serie.
SELECT is(
    (SELECT vendite.fn_get_next_progressivo(g.registro_id, DATE '2105-02-01', NULL, '', NULL, 'DDT_VENDITA')
       FROM _reg g)
    || '|' ||
    (SELECT vendite.fn_get_next_progressivo(g.registro_id, DATE '2105-02-02', NULL, '', NULL, 'DDT_VENDITA')
       FROM _reg g),
    '11|12',
    '20) il motore crea il secchio nuovo dal seme, e prosegue attraverso il guard');

-- ============================================================
-- 21-22) Le sedi
-- ============================================================
-- Regola del 2: il criterio «quali secchi possono collidere» e la chiave del
-- lock stanno in una funzione sola ciascuno. Il motore e il guard le chiamano, e
-- nessuno dei due ricalcola il massimo o riscrive l'advisory lock: una chiave
-- copiata in due posti e' un lock che prima o poi non serializza piu' niente.
-- (prosrc di plpgsql e' il testo scritto: non dipende dal search_path.)
SELECT is(
    (SELECT string_agg(
                (p.prosrc LIKE '%vendite.fn_seme_secchio_progressivo(%')
                || '/' || (p.prosrc LIKE '%vendite.fn_blocca_sequenza_progressivo(%')
                || '/' || (p.prosrc ILIKE '%max(rp.last_numero)%')
                || '/' || (p.prosrc ILIKE '%pg_advisory%'),
                '|' ORDER BY p.proname COLLATE "C")
       FROM pg_proc p
      WHERE p.oid IN ('vendite.fn_get_next_progressivo(bigint, date, date, text, bigint, character varying)'::regprocedure,
                      'vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra()'::regprocedure)),
    'true/true/false/false|true/true/false/false',
    '21) seme e lock hanno una sede sola: il motore e il guard le chiamano, e non li ricalcolano');

SELECT is(
    (SELECT array_agg(c.codice || '=' || c.classe ORDER BY c.codice COLLATE "C")
       FROM config.codici_errore c
      WHERE c.codice IN ('E_CONTATORE_NON_ARRETRA', 'E_CONTATORE_SOTTO_IL_SEME',
                         'E_CONTATORE_CHIAVE_IMMUTABILE')
        AND c.obsoleto_dal IS NULL
        AND EXISTS (SELECT 1 FROM config.messaggi_errore m
                     WHERE m.codice = c.codice AND m.lingua = 'it')),
    ARRAY['E_CONTATORE_CHIAVE_IMMUTABILE=CONFLITTO_STATO',
          'E_CONTATORE_NON_ARRETRA=CONFLITTO_STATO',
          'E_CONTATORE_SOTTO_IL_SEME=CONFLITTO_STATO'],
    '22) i tre codici sono vivi, CONFLITTO_STATO, con la frase italiana');

SELECT * FROM finish();
ROLLBACK;
