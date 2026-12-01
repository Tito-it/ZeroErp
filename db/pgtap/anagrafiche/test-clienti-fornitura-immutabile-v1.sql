-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Il cliente appartiene per sempre alla sua fornitura: billing account,
-- istanza, ruolo e utility non cambiano dopo la nascita (D-7 di
-- brief-db-esecutivi-ba-coppia, Tid, 2026-10-09; per un'altra fornitura si
-- crea un cliente nuovo, per un nuovo intestatario si usa il subentro). Lo
-- dice un lock di colonna del registro (dbops.automation_lock_columns) su
-- anagrafiche.clienti, montato dal runner come trg_clienti_a10_lock_columns_upd
-- con E_CLIENTE_FORNITURA_IMMUTABILE sulle quattro colonne.
-- Il lucchetto era senza pgTAP proprio (brief-db-revisione-anagrafiche §12.3 e
-- §32, 2026-12-01): questo file lo prova prima che T11 rinomini i trigger
-- della tabella.
--
-- Elenco test (plan 6):
--   1) i quattro lock del cliente sono vivi, col loro codice (dbops.vw_non_editable_fields)
--   2) UPDATE del billing account verso quello di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE
--   3) UPDATE dell'istanza verso quella di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE
--   4) UPDATE del ruolo verso quello di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE
--   5) UPDATE dell'utility verso un'altra utility: E_CLIENTE_FORNITURA_IMMUTABILE
--   6) riscrivere le quattro colonne coi valori che hanno passa (un salvataggio
--      che riscrive la riga)
--
-- Scopo: i clienti si COSTRUISCONO col builder (regola zero): il test non legge
-- le righe di oggi. Si asserisce il CODICE, non un errore qualsiasi, perche'
-- senza il lock ogni caso cadrebbe altrove o non cadrebbe affatto:
--   * il billing account di un altro cliente urterebbe uq_clienti_billing_account;
--   * l'istanza, il ruolo e l'utility di un altro BA urterebbero le FK composte
--     verso il BA (fk_clienti_billing_account, fk_clienti_ba_cliente), con un
--     23503 grezzo;
--   * l'utility la riscrive dal BA trgfn_clienti_sync_utility_from_ba (BEFORE,
--     dopo a10): senza il lock l'UPDATE passerebbe in silenzio.
-- Il lock e' a10 e parla per primo: le quattro asserzioni lo distinguono.
-- ------------------------------------------------------------

BEGIN;

-- I builder aprono e richiudono da se' la finestra dei differiti.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come l'applicazione (ruolo OPERATORE e
-- RLS attiva). Per l'applicazione la porta di manutenzione del lucchetto
-- (zeroerp.allow_lock_columns_override) resta chiusa.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(6);

-- ============================================================
-- Fixture: due clienti, ciascuno col suo soggetto, ruolo, istanza e BA.
-- ⚠️ BASE e non GAS: le utility con richiede_pdp pretendono un punto di
--   prelievo, estraneo a cio' che questo file verifica.
-- ============================================================
CREATE TEMP TABLE _a AS
SELECT * FROM dbops.fn_pgtap_crea_cliente(
    'fornitura immutabile A',
    (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'BASE'));

CREATE TEMP TABLE _b AS
SELECT * FROM dbops.fn_pgtap_crea_cliente(
    'fornitura immutabile B',
    (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'BASE'));

-- ============================================================
-- 1) I lock sono vivi
-- ============================================================
SELECT is(
    (SELECT array_agg(v.column_name || '=' || v.error_code ORDER BY v.column_name COLLATE "C")
       FROM dbops.vw_non_editable_fields v
      WHERE v.target_schema = 'anagrafiche'
        AND v.target_table = 'clienti'
        AND v.column_name IN ('billing_account_id', 'istanza_utility_id',
                              'soggetto_ruolo_id', 'utility_id')),
    ARRAY['billing_account_id=E_CLIENTE_FORNITURA_IMMUTABILE',
          'istanza_utility_id=E_CLIENTE_FORNITURA_IMMUTABILE',
          'soggetto_ruolo_id=E_CLIENTE_FORNITURA_IMMUTABILE',
          'utility_id=E_CLIENTE_FORNITURA_IMMUTABILE'],
    '1) i quattro lock del cliente sono vivi, col loro codice');

-- ============================================================
-- 2-5) Le quattro colonne, una per volta
-- ============================================================
SELECT is(
    (SELECT dbops.fn_pgtap_codice_errore(format(
         'UPDATE anagrafiche.clienti SET billing_account_id = %s WHERE id = %s',
         b.billing_account_id, a.cliente_id))
       FROM _a a, _b b),
    'E_CLIENTE_FORNITURA_IMMUTABILE',
    '2) UPDATE del billing account verso quello di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE');

SELECT is(
    (SELECT dbops.fn_pgtap_codice_errore(format(
         'UPDATE anagrafiche.clienti SET istanza_utility_id = %s WHERE id = %s',
         b.istanza_utility_id, a.cliente_id))
       FROM _a a, _b b),
    'E_CLIENTE_FORNITURA_IMMUTABILE',
    '3) UPDATE dell''istanza verso quella di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE');

SELECT is(
    (SELECT dbops.fn_pgtap_codice_errore(format(
         'UPDATE anagrafiche.clienti SET soggetto_ruolo_id = %s WHERE id = %s',
         b.soggetto_ruolo_id, a.cliente_id))
       FROM _a a, _b b),
    'E_CLIENTE_FORNITURA_IMMUTABILE',
    '4) UPDATE del ruolo verso quello di un altro cliente: E_CLIENTE_FORNITURA_IMMUTABILE');

-- Un'altra utility del catalogo, qualunque: il lock la rifiuta prima di
-- chiedersi se esiste un BA per lei.
SELECT is(
    (SELECT dbops.fn_pgtap_codice_errore(format(
         'UPDATE anagrafiche.clienti SET utility_id = %s WHERE id = %s',
         (SELECT min(u.id) FROM config.utilities u WHERE u.id <> a.utility_id),
         a.cliente_id))
       FROM _a a),
    'E_CLIENTE_FORNITURA_IMMUTABILE',
    '5) UPDATE dell''utility verso un''altra utility: E_CLIENTE_FORNITURA_IMMUTABILE');

-- ============================================================
-- 6) Riscrivere gli stessi valori passa
-- ============================================================
SELECT is(
    (SELECT dbops.fn_pgtap_codice_errore(format(
         'UPDATE anagrafiche.clienti
             SET billing_account_id = %s, istanza_utility_id = %s,
                 soggetto_ruolo_id = %s, utility_id = %s
           WHERE id = %s',
         a.billing_account_id, a.istanza_utility_id,
         a.soggetto_ruolo_id, a.utility_id, a.cliente_id))
       FROM _a a),
    NULL,
    '6) riscrivere le quattro colonne coi valori che hanno passa');

SELECT * FROM finish();
ROLLBACK;
