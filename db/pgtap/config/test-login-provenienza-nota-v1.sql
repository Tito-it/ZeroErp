-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Da dove una credenziale e' gia' entrata, il login non aspetta:
--   config.credenziali_provenienze_note      (20261224-87, -88)
--   script.fn_provenienza_nota               (20261224-89)
--   script.fn_check_blocco_login             (20261224-90)
--   script.fn_registra_tentativo_login       (20261224-91)
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.9 (S-10, D-VS-5).
--   La scadenza della memoria sta in test-credenziale-login-tempo-v1.sql (owner:
--   retrodata); la porta della tabella in test-credenziali-porta-v1.sql.
--
-- ⭐ Il caso e' l'attacco: provenienze tutte diverse portano la credenziale oltre
--   il tetto, nessuna coppia arriva alla soglia, e il titolare prova dalla sua
--   macchina (CASA) e da una mai usata (NUOVA). I numeri si leggono da
--   script.fn_login_parametri().
--
-- Elenco test (plan 14):
--    1) prima di ogni accesso nessuna provenienza e' nota
--    2) un fallimento non rende nota una provenienza
--    3) un accesso riuscito di chi non ha mai sbagliato crea la memoria
--    4) la scadenza nasce dalla regola CLEANUP_AT
--    5) sotto attacco, da NUOVA: E_LOGIN_ATTESA
--    6) ⭐ sotto attacco, da CASA: il check passa
--    7) l'esenzione e' della coppia: un'altra credenziale da CASA aspetta
--    8) un errore da CASA conta come sempre, e risponde attesa 0
--    9) un errore da NUOVA risponde un'attesa maggiore di zero
--   10) ⭐ da CASA resta il freno: alla soglia E_UTENTE_BLOCCATO
--   11) il blocco dell'amministratore vale anche da una provenienza nota
--   12) il reset della password non dimentica le provenienze note
--   13) un nome inesistente da CASA aspetta come da ogni altra provenienza
--   14) successo su una credenziale inesistente -> E_CREDENZIALE_NON_TROVATA
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _par AS SELECT * FROM script.fn_login_parametri();

CREATE OR REPLACE FUNCTION pg_temp.mk_cred(p_etichetta text) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE v_id integer;
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_nota_' || p_etichetta || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_id;
    RETURN v_id;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.esito(p_uid integer, p_prov text, p_ok boolean) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT script.fn_registra_tentativo_login(p_uid, sha256('pgtap-nota'::bytea), p_prov::inet, p_ok);
$$;

CREATE OR REPLACE FUNCTION pg_temp.nota(p_uid integer, p_prov text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT coalesce((SELECT script.fn_provenienza_nota(c.id, p_prov::inet)
                       FROM config.credenziali c WHERE c.auth_user_id = p_uid), false);
$$;

-- L'attacco: tanti errori quanti il tetto, ognuno da una provenienza diversa.
CREATE OR REPLACE FUNCTION pg_temp.attacco(p_uid integer) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    FOR i IN 1 .. (SELECT tetto_credenziale FROM _par) LOOP
        PERFORM pg_temp.esito(p_uid, '198.51.100.' || i, false);
    END LOOP;
END $$;

CREATE TEMP TABLE _c AS
SELECT dbops_op.auth_user_id AS titolare, pg_temp.mk_cred('altra') AS altra
  FROM dbops.fn_pgtap_crea_emittente_operatore() dbops_op;

CREATE TEMP TABLE _sa AS
SELECT o.auth_user_id AS sa FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP SA nota', true) o;

-- ============================================================
-- 1-4 La memoria
-- ============================================================
SELECT is(pg_temp.nota((SELECT titolare FROM _c), '192.0.2.10'), false,
    '1) prima di ogni accesso la provenienza non e'' nota');

SELECT pg_temp.esito((SELECT altra FROM _c), '192.0.2.10', false);
SELECT is(pg_temp.nota((SELECT altra FROM _c), '192.0.2.10'), false,
    '2) un fallimento non rende nota la provenienza');

SELECT pg_temp.esito((SELECT titolare FROM _c), '192.0.2.10', true);
SELECT is(pg_temp.nota((SELECT titolare FROM _c), '192.0.2.10'), true,
    '3) un accesso riuscito di chi non ha mai sbagliato crea la memoria');

SELECT is(
    (SELECT n.cleanup_at - n.ultimo_accesso_at
       FROM config.credenziali_provenienze_note n
       JOIN config.credenziali c ON c.id = n.credenziale_id
      WHERE c.auth_user_id = (SELECT titolare FROM _c)),
    (SELECT make_interval(days => r.ttl_days)
       FROM dbops.fn_cleanup_at_regola('config', 'credenziali_provenienze_note') r
      WHERE r.motivo_salto IS NULL),
    '4) la scadenza nasce dalla regola CLEANUP_AT');

-- ============================================================
-- 5-7 L'attacco
-- ============================================================
SELECT pg_temp.attacco((SELECT titolare FROM _c));
SELECT pg_temp.attacco((SELECT altra FROM _c));

SELECT throws_like(
    $$ SELECT script.fn_check_blocco_login((SELECT titolare FROM _c), sha256('pgtap-nota'::bytea), '192.0.2.99'::inet) $$,
    '%riprovare fra %secondi%',
    '5) sotto attacco, da una provenienza mai usata: E_LOGIN_ATTESA');

SELECT lives_ok(
    $$ SELECT script.fn_check_blocco_login((SELECT titolare FROM _c), sha256('pgtap-nota'::bytea), '192.0.2.10'::inet) $$,
    '6) sotto attacco, da dove e'' gia'' entrato: il titolare non aspetta');

SELECT throws_like(
    $$ SELECT script.fn_check_blocco_login((SELECT altra FROM _c), sha256('pgtap-nota'::bytea), '192.0.2.10'::inet) $$,
    '%riprovare fra %secondi%',
    '7) l''esenzione e'' della coppia: un''altra credenziale dalla stessa macchina aspetta');

-- ============================================================
-- 8-11 Da una provenienza nota resta tutto il resto
-- ============================================================
CREATE TEMP TABLE _e AS
SELECT c.fallimenti_consecutivi AS prima FROM config.credenziali c WHERE c.auth_user_id = (SELECT titolare FROM _c);
CREATE TEMP TABLE _r AS SELECT pg_temp.esito((SELECT titolare FROM _c), '192.0.2.10', false) AS r;

SELECT is(
    (SELECT format('%s|%s|%s', r.r ->> 'tentativi', r.r ->> 'attesa_secondi',
                   (SELECT c.fallimenti_consecutivi FROM config.credenziali c
                     WHERE c.auth_user_id = (SELECT titolare FROM _c)) - e.prima)
       FROM _r r, _e e),
    '1|0|1',
    '8) un errore dalla provenienza nota conta su coppia e credenziale, e risponde attesa 0');

SELECT ok(
    (pg_temp.esito((SELECT titolare FROM _c), '192.0.2.98', false) ->> 'attesa_secondi')::integer > 0,
    '9) lo stesso errore da una provenienza non nota risponde un''attesa');

DO $$
BEGIN
    FOR i IN 2 .. (SELECT max_tentativi FROM _par) LOOP
        PERFORM pg_temp.esito((SELECT titolare FROM _c), '192.0.2.10', false);
    END LOOP;
END $$;

SELECT throws_matching(
    $$ SELECT script.fn_check_blocco_login((SELECT titolare FROM _c), sha256('pgtap-nota'::bytea), '192.0.2.10'::inet) $$,
    'da questa postazione: riprovare fra [0-9]+ minuti',
    '10) da una provenienza nota resta il freno: alla soglia E_UTENTE_BLOCCATO');

-- Il blocco dell'amministratore, su una credenziale con la provenienza nota.
SELECT pg_temp.esito((SELECT altra FROM _c), '192.0.2.20', true);
DO $sa$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT sa FROM _sa)); END $sa$;
SELECT script.fn_blocca_credenziale((SELECT altra FROM _c), 'pgTAP provenienza nota');

SELECT throws_ok(
    $$ SELECT script.fn_check_blocco_login((SELECT altra FROM _c), sha256('pgtap-nota'::bytea), '192.0.2.20'::inet) $$,
    'P0001', NULL,
    '11) il blocco dell''amministratore vale anche da una provenienza nota');

-- ============================================================
-- 12 Il reset
-- ============================================================
CREATE TEMP TABLE _link AS SELECT 'pgtap-nota-' || md5(clock_timestamp()::text || random()::text) AS h;
SELECT anagrafiche.fn_emetti_reset_password((SELECT titolare FROM _c), (SELECT h FROM _link), now() + interval '1 hour');
SELECT anagrafiche.fn_conferma_reset_password((SELECT h FROM _link), '!', NULL);

SELECT is(
    (SELECT format('%s|%s|%s', c.fallimenti_consecutivi,
                   (SELECT count(*) FROM config.credenziali_provenienze p WHERE p.credenziale_id = c.id),
                   script.fn_provenienza_nota(c.id, '192.0.2.10'::inet)::text)
       FROM config.credenziali c WHERE c.auth_user_id = (SELECT titolare FROM _c)),
    '0|0|true',
    '12) il reset azzera errori e freni, ma non dimentica da dove il titolare entra');

-- ============================================================
-- 13-14 Chi non esiste
-- ============================================================
SELECT pg_temp.attacco(NULL);
SELECT throws_like(
    $$ SELECT script.fn_check_blocco_login(NULL, sha256('pgtap-nota'::bytea), '192.0.2.10'::inet) $$,
    '%riprovare fra %secondi%',
    '13) un nome inesistente aspetta anche da una provenienza nota ad altri');

SELECT throws_ok(
    $$ SELECT pg_temp.esito(2147483600, '192.0.2.10', true) $$,
    'P0001', NULL,
    '14) successo su una credenziale inesistente: E_CREDENZIALE_NON_TROVATA, nessuna riga orfana');

SELECT * FROM finish();
ROLLBACK;
