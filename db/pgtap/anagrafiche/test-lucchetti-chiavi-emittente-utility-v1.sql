-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Sei colonne che non sono codici rispondono col codice del loro significato,
-- non con E_CODICE_NON_MODIFICABILE (Tid, 2026-12-13, F6 di
-- brief-db-revisione-anagrafiche-fix). Le colonne restavano ferme anche prima:
-- cambia il codice del rifiuto. Le dichiara il registro
-- (dbops.automation_lock_columns), le monta il runner.
--   ChangeSet 90_end/20261213-01; righe nei CSV di 80_data.
--
-- Elenco test (plan 3):
--   1) i sei lock sono vivi, coi loro codici (dbops.vw_non_editable_fields)
--   2) i quattro codici sono CONFLITTO_STATO e hanno la frase italiana
--   3) UPDATE dell'azienda di una utility gestita: E_UTILITY_GESTITA_IMMUTABILE
--
-- Scopo: il test 1 legge i trigger VIVI attraverso la vista, quindi prova il
-- lock montato, non la riga del registro. Il test 3 costruisce le due aziende
-- col builder (regola zero): le utility gestite le scrive il builder, una per
-- utility ammessa per EF. Si asserisce il CODICE (canale CONSTRAINT), non un
-- P0001 qualsiasi: senza il lock l'UPDATE morirebbe sulla chiave della riga
-- (23505), cioe' per la ragione sbagliata.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- I builder aprono e richiudono da se' la finestra dei differiti.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(3);

-- L'esito di un'istruzione: 'ok', oppure il codice di dominio (canale
-- CONSTRAINT di script.fn_log_and_raise_error), oppure lo SQLSTATE e il
-- messaggio per un errore che non e' di dominio.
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
-- 1) I lock sono vivi, coi codici nuovi
-- ============================================================
SELECT is(
    (SELECT array_agg(v.target_schema || '.' || v.target_table || '.' || v.column_name
                      || '=' || v.error_code
                      ORDER BY v.target_schema, v.target_table, v.column_name COLLATE "C")
       FROM dbops.vw_non_editable_fields v
      WHERE (v.target_schema, v.target_table) IN (
                ('anagrafiche', 'emittenti_fiscali_porte'),
                ('anagrafiche', 'emittenti_fiscali_utilities'),
                ('anagrafiche', 'emittenti_fiscali_billing_account'),
                ('config', 'utilities_tipi_ruolo'))
        AND v.column_name IN ('emittente_soggetto_ruolo_id', 'utility_id', 'tipo_ruolo_id')),
    ARRAY['anagrafiche.emittenti_fiscali_billing_account.utility_id=E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE',
          'anagrafiche.emittenti_fiscali_porte.emittente_soggetto_ruolo_id=E_PORTA_AZIENDA_IMMUTABILE',
          'anagrafiche.emittenti_fiscali_utilities.emittente_soggetto_ruolo_id=E_UTILITY_GESTITA_IMMUTABILE',
          'anagrafiche.emittenti_fiscali_utilities.utility_id=E_UTILITY_GESTITA_IMMUTABILE',
          'config.utilities_tipi_ruolo.tipo_ruolo_id=E_UTILITY_TIPO_RUOLO_IMMUTABILE',
          'config.utilities_tipi_ruolo.utility_id=E_UTILITY_TIPO_RUOLO_IMMUTABILE'],
    '1) i sei lock sono vivi, ognuno col codice del suo significato');

-- ============================================================
-- 2) I codici sono vivi, della classe dei lock, con la frase
-- ============================================================
SELECT is(
    (SELECT array_agg(c.codice || '=' || c.classe ORDER BY c.codice COLLATE "C")
       FROM config.codici_errore c
      WHERE c.codice IN ('E_PORTA_AZIENDA_IMMUTABILE', 'E_UTILITY_GESTITA_IMMUTABILE',
                         'E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE', 'E_UTILITY_TIPO_RUOLO_IMMUTABILE')
        AND c.obsoleto_dal IS NULL
        AND EXISTS (SELECT 1 FROM config.messaggi_errore m
                     WHERE m.codice = c.codice AND m.lingua = 'it')),
    ARRAY['E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE=CONFLITTO_STATO',
          'E_PORTA_AZIENDA_IMMUTABILE=CONFLITTO_STATO',
          'E_UTILITY_GESTITA_IMMUTABILE=CONFLITTO_STATO',
          'E_UTILITY_TIPO_RUOLO_IMMUTABILE=CONFLITTO_STATO'],
    '2) i quattro codici sono CONFLITTO_STATO e hanno la frase italiana');

-- ============================================================
-- 3) Il lock parla col suo codice
-- ============================================================
CREATE TEMP TABLE _a AS SELECT * FROM dbops.fn_pgtap_crea_emittente('LCEUA');
CREATE TEMP TABLE _b AS SELECT * FROM dbops.fn_pgtap_crea_emittente('LCEUB');

-- Una utility gestita dell'azienda A passa all'azienda B: la riga di B con la
-- stessa utility esiste (la scrive il builder), quindi senza il lock parlerebbe
-- la chiave. Se il builder non scrivesse righe l'UPDATE non toccherebbe niente
-- e l'esito sarebbe 'ok': rosso, non verde a vuoto.
SELECT is(
    (SELECT pg_temp.esito(format(
         'UPDATE anagrafiche.emittenti_fiscali_utilities SET emittente_soggetto_ruolo_id = %s
           WHERE emittente_soggetto_ruolo_id = %s',
         b.soggetto_ruolo_id, a.soggetto_ruolo_id))
       FROM _a a, _b b),
    'E_UTILITY_GESTITA_IMMUTABILE',
    '3) UPDATE dell''azienda di una utility gestita: E_UTILITY_GESTITA_IMMUTABILE');

SELECT * FROM finish();
ROLLBACK;
