-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il verbo dell'invito emette solo i tipi di token che sono un invito.
-- Oggetti: anagrafiche.fn_emetti_invito_veste, config.tipi_token_monouso.invito.
-- ChangeSet: 20_code/anagrafiche/20261214-32 (la cura), 00_schema/config/20261214-29
--   (il vocabolario).
-- Brief: brief-db-revisione-anagrafiche-fix §2 F9, §5 D2 (Tid, 2026-12-13: i
--   tipi di token diventano un vocabolario, con la colonna «e' un invito» che
--   legge fn_emetti_invito_veste).
--
-- ⭐ Il difetto (F9): il verbo rifiutava solo RESET_PASSWORD e ISCRIZIONE,
--   scritti nel corpo, e un tipo qualunque passava e diventava il link
--   dell'invito di una veste. Ora il tipo e' una riga del vocabolario con
--   invito. Il caso si COSTRUISCE: una veste CLIENTE spenta, il super admin, un
--   tipo inventato, che il verbo rifiuta prima di scrivere il token (la FK, e
--   l'automazione dei padri, parlerebbero dopo).
-- ⭐ Il codice atteso e' quello che il verbo da' ai tipi degli altri flussi
--   (config/test-token-verbi-v1, 22): E_SCRIPT_CHIAMATA_NON_VALIDA.
--
-- Elenco test (plan 2):
--   1) ⛔ un tipo che non e' un invito: E_SCRIPT_CHIAMATA_NON_VALIDA
--   2) controprova: INVITO_PORTALE sulla stessa veste si emette
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(2);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-F9', true);
CREATE TEMP TABLE _p  AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-persona-F9', false);

-- Un cliente, con la porta principale della sua azienda.
CREATE TEMP TABLE _sr AS
SELECT (SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('invito F9') c) AS cli;
SET CONSTRAINTS ALL IMMEDIATE;
SELECT dbops.fn_pgtap_crea_porta(script.fn_get_ba_emittente_sr_id_installazione(ba.id))
  FROM anagrafiche.billing_account ba
 WHERE ba.soggetto_ruolo_id = (SELECT cli FROM _sr);

-- La veste CLIENTE spenta della persona.
CREATE TEMP TABLE _v AS
SELECT dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _p), (SELECT cli FROM _sr), 'CLIENTE', NULL, false) AS id;
SET CONSTRAINTS ALL IMMEDIATE;

-- Un hash unico nella corsa.
CREATE TEMP TABLE _k AS
SELECT 'pgtap-f9-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 12) AS k;

-- L'istruzione dell'invito, con un tipo.
CREATE OR REPLACE FUNCTION pg_temp.invita(p_tipo text, p_nome text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('SELECT anagrafiche.fn_emetti_invito_veste(%s, %L, %L, now() + interval ''1 day'', ''{}''::jsonb)',
                  (SELECT id FROM _v), (SELECT k FROM _k) || '-' || p_nome, p_tipo)
$$;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _sa)); END $ctx$;

-- ============================================================
-- 1-2
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(pg_temp.invita('PGTAP_NON_INVITO', 'i1')),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '1) un tipo che non e'' un invito non diventa il link dell''invito');

SELECT is(
    dbops.fn_pgtap_codice_errore(pg_temp.invita('INVITO_PORTALE', 'i2')),
    NULL,
    '2) controprova: INVITO_PORTALE sulla stessa veste si emette');

SELECT * FROM finish();
ROLLBACK;
