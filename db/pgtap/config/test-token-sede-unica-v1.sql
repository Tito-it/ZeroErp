-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il token di una domanda d'iscrizione vuole una domanda,
--   e la tabella delle domande la scrivono solo i verbi dell'iscrizione, che
--   arrivano col lotto L8: oggi l'unica strada per costruirne una e' il
--   proprietario. Il consumo del token e' riservato ai verbi, e la postura
--   dell'app si legge dal catalogo (has_function_privilege).
-- pgTAP test per Zero ERP
--
-- Il token in una sede sola: chi lo possiede, la veste nella sua colonna, il
-- consumo, il link dell'invito, la scadenza. I verbi che emettono e leggono i
-- link li prova config/test-token-verbi-v1.
--   anagrafiche.identita_digitali                 la chiave con la credenziale (20261206-18)
--   config.token_monouso                          credenziale o domanda, la veste, cleanup_at (20261206-19)
--   il ponte col JSON (a01, CHECK)                ritirato (20261210-14)
--   trg_token_monouso_m50_cleanup_at_ins          la scadenza alla nascita (20261206-21)
--   script.fn_stato_veste                         l'invito pendente dalla colonna (20261206-22)
--   config.fn_consuma_token                       il consumo (20261206-23)
--   anagrafiche.fn_accetta_invito_veste           il link dell'invito (20261206-24)
--   config.fn_cleanup_token_scaduti               ritirata (20261206-25)
--   90_end/20261206-26                            il consumo riservato ai verbi
--   CSV automation_rules_tbl, id 31               la regola CLEANUP_AT
-- Brief: brief-db-accessi-area-clienti §5.6.5 punto 6, §5.15.11 (lotto L6);
--   D-P4, E-4, Q-TK-1 … Q-TK-3. Il tipo dal vocabolario (19): 00_schema/config/20261214-29,
--   80_data/20261214-31; brief-db-revisione-anagrafiche-fix, D2.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due credenziali con una veste
--   CLIENTE spenta ciascuna, sotto un cliente costruito qui; una porta e
--   un'utility dell'azienda del suo conto per la domanda. Gli hash portano una
--   chiave casuale.
--
-- Elenco test (plan 19):
--   La forma
--    1) le colonne nuove; auth_user_id facoltativo
--    2) la postura: il consumo senza EXECUTE per l'app e per PUBLIC; il link
--       dell'invito eseguibile dall'app, DEFINER col search_path fissato; la
--       pulizia vecchia ritirata
--   Chi possiede il token
--    3) ⛔ ne' credenziale ne' domanda, e tutte e due: chk_token_monouso_di_chi
--    4) ⛔ la veste di un'altra credenziale: la FK composita; la veste sul
--       token di una domanda: chk_token_monouso_veste_con_credenziale
--    5) il token di una domanda nasce senza credenziale
--    6) e cade con la domanda
--   La veste sta nella colonna
--    7) il ponte e' ritirato: trigger, funzione e CHECK non ci sono, e nessuna
--       riga porta la veste nel JSON
--    8) il token col solo meta.identita_id non e' l'invito di nessuna veste: il
--       link risponde E_TOKEN
--   Lo stato della veste
--    9) fn_stato_veste trova l'invito pendente dalla colonna, senza JSON
--   Il consumo
--   10) il token buono si consuma una volta: la riga, poi zero righe; usato,
--       con l'ora e l'indirizzo
--   11) zero righe per il token scaduto, di un altro tipo, inesistente
--   12) tipi mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA
--   Il link dell'invito
--   13) accende la veste del token e rende credenziale, veste e tipo
--   14) di nuovo: E_TOKEN
--   15) il token senza veste, o la veste fuori dalle vesti della porta:
--       E_TOKEN, e il token resta da usare e la veste spenta
--   La scadenza
--   16) la regola della tabella: 30 giorni, base scadenza
--   17) alla nascita cleanup_at = scadenza + 30 giorni
--   La veste revocata
--   18) la veste revocata: E_VESTE_REVOCATA dal guard della tabella, e il
--       token resta da usare (aggiunto dalla verifica del 2026-12-06)
--   Il tipo
--   19) ⛔ un tipo che il vocabolario non ha: E_PADRE_INESISTENTE (l'automazione
--       PADRI_ESISTENTI sulla FK verso config.tipi_token_monouso)
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(19);

-- Esegue un'istruzione e ne restituisce il nome del vincolo violato o il
-- codice di dominio (campo CONSTRAINT), lo SQLSTATE per un altro errore, 'ok'
-- se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome di vincolo o d'errore, nessuna colonna
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- Esegue un'istruzione di fixture: deve passare (un errore ferma il file).
-- Non rende niente, cosi' l'uscita non porta righe che sembrano TAP.
CREATE OR REPLACE FUNCTION pg_temp.scrivi(p_sql text) RETURNS void
LANGUAGE plpgsql AS $$ BEGIN EXECUTE p_sql; END $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT 'pgtap-l6-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 12) AS k;

-- Un hash per nome, unico nella corsa.
CREATE OR REPLACE FUNCTION pg_temp.h(p_nome text) RETURNS text
LANGUAGE sql AS $$ SELECT (SELECT k FROM _k) || '-' || p_nome $$;

-- Il cliente, e l'azienda del suo conto.
CREATE TEMP TABLE _cli AS
SELECT c.soggetto_ruolo_id AS sr_id, c.utility_id FROM dbops.fn_pgtap_crea_cliente_ba('token-l6') c;
CREATE TEMP TABLE _az AS
SELECT script.fn_get_ba_emittente_sr_id_installazione(ba.id) AS sr_id
  FROM anagrafiche.billing_account ba
 WHERE ba.soggetto_ruolo_id = (SELECT sr_id FROM _cli);
SET CONSTRAINTS ALL IMMEDIATE;

-- Una credenziale nuda, con un nome che non collide.
CREATE OR REPLACE FUNCTION pg_temp.credenziale(p_nome text) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE v_id integer;  -- ⚠️ niente %TYPE su django.*
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_l6_' || p_nome || '_' || substring(md5(clock_timestamp()::text) FROM 1 FOR 8),
            '!', false, false, false, '', '', '', now())
    RETURNING id INTO v_id;
    RETURN v_id;
END $$;

-- Tre credenziali, ciascuna con una veste CLIENTE spenta: la veste dell'invito.
-- Quella di c3 la revoca il test 18.
CREATE TEMP TABLE _c (nome text PRIMARY KEY, auth_user_id integer, identita_id bigint);
INSERT INTO _c (nome, auth_user_id)
SELECT n, pg_temp.credenziale(n) FROM unnest(ARRAY['c1','c2','c3']) n;
UPDATE _c SET identita_id = dbops.fn_pgtap_crea_veste(_c.auth_user_id, (SELECT sr_id FROM _cli),
                                                      'CLIENTE'::config.ruolo_applicativo, NULL, false);
SET CONSTRAINTS ALL IMMEDIATE;

CREATE OR REPLACE FUNCTION pg_temp.u(p_nome text) RETURNS integer
LANGUAGE sql AS $$ SELECT auth_user_id FROM _c WHERE nome = p_nome $$;
CREATE OR REPLACE FUNCTION pg_temp.v(p_nome text) RETURNS bigint
LANGUAGE sql AS $$ SELECT identita_id FROM _c WHERE nome = p_nome $$;

-- Un token: l'istruzione, per pg_temp.codice. Le colonne che non servono NULL.
CREATE OR REPLACE FUNCTION pg_temp.token(
    p_nome text, p_tipo text, p_auth_user_id integer, p_identita_id bigint,
    p_iscrizione_id bigint DEFAULT NULL, p_meta jsonb DEFAULT '{}'::jsonb,
    p_scadenza text DEFAULT 'now() + interval ''1 day''')
RETURNS text LANGUAGE sql AS $$
    SELECT format(
        'INSERT INTO config.token_monouso (token_hash, tipo, auth_user_id, identita_id, iscrizione_id, scadenza, meta) '
        'VALUES (%L, %L, %s, %s, %s, %s, %L)',
        pg_temp.h(p_nome), p_tipo,
        COALESCE(p_auth_user_id::text, 'NULL'), COALESCE(p_identita_id::text, 'NULL'),
        COALESCE(p_iscrizione_id::text, 'NULL'), p_scadenza, p_meta);
$$;

-- La domanda d'iscrizione: una porta e un'utility gestita dell'azienda.
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
VALUES ((SELECT sr_id FROM _az), (SELECT utility_id FROM _cli))
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO NOTHING;
CREATE TEMP TABLE _dom (id bigint);
WITH p AS (SELECT dbops.fn_pgtap_crea_porta((SELECT sr_id FROM _az)) AS porta_id),
     d AS (
INSERT INTO anagrafiche.iscrizioni (porta_id, emittente_soggetto_ruolo_id, utility_id, email,
                                    tipo_soggetto_dettaglio_id, stato_id, codice_fiscale, cognome, nome,
                                    stato, cleanup_at)
SELECT p.porta_id, (SELECT sr_id FROM _az), (SELECT utility_id FROM _cli),
       (SELECT k FROM _k) || '@esempio.test',
       (SELECT id FROM config.tipi_soggetto_dettaglio WHERE codice_interno = 'PR'),
       script.fn_stato_id_da_iso2('IT'), 'RSSMRA80A01H501U', 'Rossi', 'Mario',
       'IN_ATTESA', now() + interval '1 day'
  FROM p
RETURNING id)
INSERT INTO _dom (id) SELECT id FROM d;
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 1-2 La forma
-- ============================================================
SELECT is(
    (SELECT string_agg(a.attname || ':' || (NOT a.attnotnull)::text, ',' ORDER BY a.attname)
       FROM pg_attribute a
      WHERE a.attrelid = 'config.token_monouso'::regclass
        AND a.attname IN ('auth_user_id', 'iscrizione_id', 'identita_id', 'cleanup_at')
        AND NOT a.attisdropped),
    'auth_user_id:true,cleanup_at:true,identita_id:true,iscrizione_id:true',
    '1) le colonne nuove ci sono, e auth_user_id e'' facoltativo');

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s',
        has_function_privilege('zeroerp_app', 'config.fn_consuma_token(character varying, text[], inet)', 'EXECUTE'),
        (SELECT p.proacl IS NOT NULL
                AND NOT EXISTS (SELECT 1 FROM aclexplode(p.proacl) a
                                 WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE')
           FROM pg_proc p WHERE p.oid = 'config.fn_consuma_token(character varying, text[], inet)'::regprocedure),
        has_function_privilege('zeroerp_app',
            'anagrafiche.fn_accetta_invito_veste(character varying, text[], config.ruolo_applicativo[], inet)', 'EXECUTE'),
        (SELECT p.prosecdef AND p.proconfig IS NOT NULL
           FROM pg_proc p
          WHERE p.oid = 'anagrafiche.fn_accetta_invito_veste(character varying, text[], config.ruolo_applicativo[], inet)'::regprocedure),
        to_regprocedure('config.fn_cleanup_token_scaduti(integer)') IS NULL)),
    'f|t|t|t|t',
    '2) il consumo non lo eseguono app e PUBLIC; il link si''');

-- ============================================================
-- 3-6 Chi possiede il token
-- ============================================================
SELECT is(
    pg_temp.codice(pg_temp.token('nessuno', 'INVITO_PORTALE', NULL, NULL))
      || '|' ||
    pg_temp.codice(pg_temp.token('tutti', 'INVITO_PORTALE', pg_temp.u('c1'), NULL, (SELECT id FROM _dom))),
    'chk_token_monouso_di_chi|chk_token_monouso_di_chi',
    '3) un token e'' di una credenziale o di una domanda, esattamente uno dei due');

SELECT is(
    pg_temp.codice(pg_temp.token('altrui', 'INVITO_PORTALE', pg_temp.u('c1'), pg_temp.v('c2')))
      || '|' ||
    pg_temp.codice(pg_temp.token('dom-veste', 'ISCRIZIONE', NULL, pg_temp.v('c1'), (SELECT id FROM _dom))),
    'fk_token_monouso_veste_della_credenziale|chk_token_monouso_veste_con_credenziale',
    '4) la veste e'' della credenziale del token, e solo sul token di una credenziale');

SELECT pg_temp.scrivi(pg_temp.token('dom', 'ISCRIZIONE', NULL, NULL, (SELECT id FROM _dom)));
SELECT is(
    (SELECT format('%s|%s', t.auth_user_id IS NULL, t.iscrizione_id = (SELECT id FROM _dom))
       FROM config.token_monouso t WHERE t.token_hash = pg_temp.h('dom')),
    't|t',
    '5) il token di una domanda nasce senza credenziale');
DELETE FROM anagrafiche.iscrizioni WHERE id = (SELECT id FROM _dom);
SELECT is(
    (SELECT count(*)::int FROM config.token_monouso WHERE token_hash = pg_temp.h('dom')),
    0,
    '6) e cade con la domanda (ON DELETE CASCADE)');

-- ============================================================
-- 7-8 La veste sta nella colonna
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s',
        EXISTS (SELECT 1 FROM pg_trigger t
                 WHERE t.tgrelid = 'config.token_monouso'::regclass
                   AND t.tgname = 'trg_token_monouso_a01_veste_dal_meta_ins_upd'),
        to_regprocedure('config.trgfn_token_monouso_veste_dal_meta()') IS NOT NULL,
        EXISTS (SELECT 1 FROM pg_constraint c
                 WHERE c.conrelid = 'config.token_monouso'::regclass
                   AND c.conname = 'chk_token_monouso_veste_come_meta'),
        EXISTS (SELECT 1 FROM config.token_monouso t WHERE t.meta -> 'identita_id' IS NOT NULL))),
    'f|f|f|f',
    '7) il ponte col JSON e'' ritirato, e nessuna riga porta la veste nel JSON');

SELECT pg_temp.scrivi(pg_temp.token('meta', 'INVITO_PORTALE', pg_temp.u('c1'), NULL, NULL,
                                    jsonb_build_object('identita_id', pg_temp.v('c1'))));
SELECT is(
    (SELECT (t.identita_id IS NULL)::text FROM config.token_monouso t WHERE t.token_hash = pg_temp.h('meta'))
      || '|' ||
    pg_temp.codice(format(
        'SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''INVITO_PORTALE''], NULL, NULL)',
        pg_temp.h('meta'))),
    'true|E_TOKEN',
    '8) il token con la veste solo nel JSON non e'' l''invito di nessuna veste: E_TOKEN');

-- ============================================================
-- 9 Lo stato della veste
-- ============================================================
SELECT pg_temp.scrivi(pg_temp.token('stato', 'INVITO_PORTALE', pg_temp.u('c2'), pg_temp.v('c2'), NULL,
                                    '{}'::jsonb, 'now() + interval ''3 days'''));
SELECT is(
    (SELECT s.stato || '|' || (s.token_scade_at = (SELECT scadenza FROM config.token_monouso
                                                    WHERE token_hash = pg_temp.h('stato')))::text
       FROM script.fn_stato_veste(pg_temp.v('c2')) s),
    'NON_SPEDITO|true',
    '9) l''invito pendente si trova dalla colonna, senza la veste nel JSON');

-- ============================================================
-- 10-12 Il consumo
-- ============================================================
SELECT pg_temp.scrivi(pg_temp.token('buono', 'INVITO_PORTALE', pg_temp.u('c2'), pg_temp.v('c2')));
-- Il consumo in un'istruzione sua: le letture che seguono vedono il suo effetto.
CREATE TEMP TABLE _consumo AS
SELECT c.* FROM config.fn_consuma_token(pg_temp.h('buono'), ARRAY['INVITO_PORTALE'], '192.0.2.7'::inet) c;
CREATE TEMP TABLE _consumo2 AS
SELECT c.* FROM config.fn_consuma_token(pg_temp.h('buono'), ARRAY['INVITO_PORTALE'], NULL) c;
SELECT is(
    (SELECT format('%s|%s|%s|%s',
        (SELECT string_agg(format('%s:%s:%s', c.tipo, c.auth_user_id = pg_temp.u('c2'),
                                  c.identita_id = pg_temp.v('c2')), ',')
           FROM _consumo c),
        (SELECT count(*) FROM _consumo2),
        (SELECT t.utilizzato AND t.utilizzato_at IS NOT NULL FROM config.token_monouso t
          WHERE t.token_hash = pg_temp.h('buono')),
        (SELECT host(t.ip_utilizzo) FROM config.token_monouso t WHERE t.token_hash = pg_temp.h('buono')))),
    'INVITO_PORTALE:t:t|0|t|192.0.2.7',
    '10) il token buono si consuma una volta: la riga, poi niente; usato, con ora e indirizzo');

SELECT pg_temp.scrivi(pg_temp.token('scaduto', 'INVITO_PORTALE', pg_temp.u('c2'), pg_temp.v('c2'), NULL,
                                    '{}'::jsonb, 'now() - interval ''1 minute'''));
SELECT pg_temp.scrivi(pg_temp.token('reset', 'RESET_PASSWORD', pg_temp.u('c1'), NULL));
SELECT is(
    (SELECT format('%s|%s|%s',
        (SELECT count(*) FROM config.fn_consuma_token(pg_temp.h('scaduto'), ARRAY['INVITO_PORTALE'], NULL)),
        (SELECT count(*) FROM config.fn_consuma_token(pg_temp.h('reset'), ARRAY['INVITO_PORTALE'], NULL)),
        (SELECT count(*) FROM config.fn_consuma_token(pg_temp.h('inesistente'), ARRAY['INVITO_PORTALE'], NULL)))),
    '0|0|0',
    '11) zero righe per il token scaduto, di un altro tipo, inesistente');

SELECT is(
    pg_temp.codice(format('SELECT * FROM config.fn_consuma_token(%L, ARRAY[]::text[], NULL)', pg_temp.h('reset')))
      || '|' ||
    pg_temp.codice(format('SELECT * FROM config.fn_consuma_token(%L, NULL, NULL)', pg_temp.h('reset'))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA|E_SCRIPT_CHIAMATA_NON_VALIDA',
    '12) tipi mancanti: un errore di chi chiama');

-- ============================================================
-- 13-15 Il link dell'invito
-- ============================================================
SELECT pg_temp.scrivi(pg_temp.token('invito', 'INVITO_PORTALE', pg_temp.u('c1'), pg_temp.v('c1')));
CREATE TEMP TABLE _invito AS
SELECT a.* FROM anagrafiche.fn_accetta_invito_veste(pg_temp.h('invito'), ARRAY['INVITO_PORTALE', 'ATTIVAZIONE_PORTALE_CROSS'],
                                                    ARRAY['CLIENTE']::config.ruolo_applicativo[], NULL) a;
SELECT is(
    (SELECT format('%s|%s|%s|%s',
        (SELECT format('%s:%s:%s', a.auth_user_id = pg_temp.u('c1'), a.identita_id = pg_temp.v('c1'), a.tipo)
           FROM _invito a),
        (SELECT attivo FROM anagrafiche.identita_digitali WHERE id = pg_temp.v('c1')),
        (SELECT utilizzato FROM config.token_monouso WHERE token_hash = pg_temp.h('invito')),
        (SELECT stato FROM script.fn_stato_veste(pg_temp.v('c1'))))),
    't:t:INVITO_PORTALE|t|t|ATTIVO',
    '13) il link accende la veste del token e rende credenziale, veste e tipo');

SELECT is(
    pg_temp.codice(format(
        'SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''INVITO_PORTALE''], NULL, NULL)',
        pg_temp.h('invito'))),
    'E_TOKEN',
    '14) lo stesso link di nuovo: E_TOKEN');

SELECT pg_temp.scrivi(pg_temp.token('fuori', 'INVITO_PORTALE', pg_temp.u('c2'), pg_temp.v('c2')));
SELECT is(
    (SELECT format('%s|%s|%s|%s|%s',
        pg_temp.codice(format(
            'SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''RESET_PASSWORD''], NULL, NULL)',
            pg_temp.h('reset'))),
        pg_temp.codice(format(
            'SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''INVITO_PORTALE''], '
            'ARRAY[''FORNITORE_PORTALE'']::config.ruolo_applicativo[], NULL)',
            pg_temp.h('fuori'))),
        (SELECT utilizzato FROM config.token_monouso WHERE token_hash = pg_temp.h('reset')),
        (SELECT utilizzato FROM config.token_monouso WHERE token_hash = pg_temp.h('fuori')),
        (SELECT attivo FROM anagrafiche.identita_digitali WHERE id = pg_temp.v('c2')))),
    'E_TOKEN|E_TOKEN|f|f|f',
    '15) il token senza veste, o la veste fuori dalla porta: E_TOKEN, e niente cambia');

-- ============================================================
-- 16-17 La scadenza
-- ============================================================
SELECT is(
    (SELECT r.ttl_days || '|' || r.base_ts_column || '|' || COALESCE(r.motivo_salto, 'NULL')
       FROM dbops.fn_cleanup_at_regola('config', 'token_monouso') r),
    '30|scadenza|NULL',
    '16) la regola della tabella: 30 giorni dalla scadenza del token');

SELECT is(
    (SELECT bool_and(t.cleanup_at = t.scadenza + interval '30 days')
       FROM config.token_monouso t
      WHERE t.token_hash LIKE (SELECT k FROM _k) || '-%'),
    true,
    '17) alla nascita la scadenza della riga e'' la scadenza del token + 30 giorni');

-- ============================================================
-- 18 La veste revocata
-- ============================================================
-- La revoca la scrive il proprietario: il segno, dai verbi, lo esige
-- (trgfn_identita_digitali_guard_revoca), e il test gira da proprietario.
UPDATE anagrafiche.identita_digitali
   SET attivo = false, revocata_at = now(), revocata_da_user_id = pg_temp.u('c1')
 WHERE id = pg_temp.v('c3');
SELECT pg_temp.scrivi(pg_temp.token('revocata', 'INVITO_PORTALE', pg_temp.u('c3'), pg_temp.v('c3')));
SELECT is(
    (SELECT format('%s|%s|%s',
        pg_temp.codice(format(
            'SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''INVITO_PORTALE''], NULL, NULL)',
            pg_temp.h('revocata'))),
        (SELECT utilizzato FROM config.token_monouso WHERE token_hash = pg_temp.h('revocata')),
        (SELECT attivo FROM anagrafiche.identita_digitali WHERE id = pg_temp.v('c3')))),
    'E_VESTE_REVOCATA|f|f',
    '18) la veste revocata: E_VESTE_REVOCATA, il token resta da usare e la veste spenta');

-- ============================================================
-- 19 Il tipo e' una riga del vocabolario
-- ============================================================
SELECT is(
    pg_temp.codice(pg_temp.token('inventato', 'PGTAP_TIPO_INVENTATO', pg_temp.u('c1'), NULL)),
    'E_PADRE_INESISTENTE',
    '19) un tipo che config.tipi_token_monouso non ha: E_PADRE_INESISTENTE');

SELECT * FROM finish();
ROLLBACK;
