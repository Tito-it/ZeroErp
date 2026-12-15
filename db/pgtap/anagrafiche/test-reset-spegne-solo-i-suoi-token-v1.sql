-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: il soggetto del test e' un token di un tipo che nessun verbo emette (un tipo nuovo senza veste, con la sua riga di config.tipi_token_monouso); l'app non scrive ne' il token ne' il vocabolario e non lo puo' costruire
--
-- Test: il reset della password spegne solo i token che sono suoi da spegnere.
-- Oggetti: anagrafiche.fn_emetti_reset_password,
--   config.fn_spegni_token_pendenti, config.tipi_token_monouso.spento_dal_reset.
-- ChangeSet: 20_code/config/20261214-33 (la cura), 00_schema/config/20261214-29
--   (il vocabolario).
-- Brief: brief-db-revisione-anagrafiche-fix §2 F10, §5 D2 (Tid, 2026-12-13: i
--   tipi di token diventano un vocabolario, con la colonna «lo spegne il
--   reset» che legge fn_emetti_reset_password).
--
-- ⭐ Il difetto (F10): il reset spegneva TUTTI i token della credenziale che non
--   portano una veste. Era «i reset di prima» solo perche' gli unici token senza
--   veste con una credenziale erano i reset: un tipo nuovo senza veste (l'OTP del
--   collegamento del piano OAuth) sarebbe stato spento da ogni reset. Ora decide
--   il vocabolario (spento_dal_reset). Il caso si COSTRUISCE: una credenziale
--   accesa, un reset di prima e un token di un tipo nuovo senza veste, con la sua
--   riga nel vocabolario e spento_dal_reset falso.
--
-- Elenco test (plan 2):
--   1) controprova: il reset di prima si spegne
--   2) ⛔ il token di un altro tipo, senza veste, resta valido
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(2);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT 'pgtap-f10-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 12) AS k;

-- Una credenziale nuda, accesa.
CREATE TEMP TABLE _c AS
WITH u AS (
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ((SELECT '_pgtap_' || k FROM _k), '!', true, false, false, '', '', '', now())
    RETURNING id)
SELECT id AS auth_user_id FROM u;

-- Un tipo nuovo, che il reset non spegne.
INSERT INTO config.tipi_token_monouso (codice_interno, descrizione, invito, spento_dal_reset)
VALUES ('PGTAP_SENZA_VESTE', 'pgTAP: un tipo senza veste che il reset non spegne', false, false);

-- Il reset di prima, dal verbo; e un token del tipo nuovo, scritto a mano.
SELECT anagrafiche.fn_emetti_reset_password((SELECT auth_user_id FROM _c),
                                            (SELECT k FROM _k) || '-reset1',
                                            now() + interval '1 hour', '{}'::jsonb);
INSERT INTO config.token_monouso (token_hash, tipo, auth_user_id, scadenza)
VALUES ((SELECT k FROM _k) || '-altro', 'PGTAP_SENZA_VESTE', (SELECT auth_user_id FROM _c),
        now() + interval '1 hour');

-- Il reset nuovo.
SELECT anagrafiche.fn_emetti_reset_password((SELECT auth_user_id FROM _c),
                                            (SELECT k FROM _k) || '-reset2',
                                            now() + interval '1 hour', '{}'::jsonb);

-- ============================================================
-- 1-2
-- ============================================================
SELECT is(
    (SELECT t.utilizzato FROM config.token_monouso t WHERE t.token_hash = (SELECT k FROM _k) || '-reset1'),
    true,
    '1) controprova: il reset di prima si spegne');

SELECT is(
    (SELECT t.utilizzato FROM config.token_monouso t WHERE t.token_hash = (SELECT k FROM _k) || '-altro'),
    false,
    '2) il token di un altro tipo, senza veste, resta valido dopo il reset');

SELECT * FROM finish();
ROLLBACK;
