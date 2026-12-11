-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file agisce da due operatori, da un operatore
--   senza livello e da SUPER_ADMIN con e senza azienda di lavoro: il contesto
--   lo imposta a mano, caso per caso.
-- pgTAP test per Zero ERP
--
-- Il permesso sulla veste guarda l'azienda, e la revoca e' per quaterna.
--   anagrafiche.fn_guard_gestione_veste(utente, tipo, azienda)  (20261203-43)
--   anagrafiche.fn_revoca_veste, fn_segna_invito_inviato         (-44, -46)
--   anagrafiche.fn_togli_revoca_veste: per credenziale, ruolo,
--     tipo e azienda; l'app ci arriva dal nuovo invito             (-45)
--   Brief: brief-db-accessi-area-clienti §5.10.2 (D-VC-5), §5.13 (lotti D e G);
--   §5.14 (le due aziende hanno la loro porta principale, D-PO-3).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due aziende col loro operatore, un
--   cliente con un conto su ciascuna (dbops.fn_pgtap_crea_cliente_ba col
--   quarto parametro, 20261204-05), una credenziale con una veste CLIENTE per
--   azienda sullo stesso cliente, un fornitore con la sua veste.
-- ⭐ La quaterna: fino al 20261203-45 il segno della revoca si toglieva per
--   credenziale, ruolo e tipo, e il nuovo invito su A toglieva la revoca anche
--   su B (GR-4, trovato costruendo). Il test 7 e' quel caso.
--
-- Elenco test (plan 12):
--   L'azienda della veste
--    1) ⛔ l'operatore di A non revoca la veste su B: E_SCOPE_EMITTENTE
--    2) l'operatore di A revoca la veste su A, e solo quella
--    3) ⛔ l'operatore di B non segna l'invito della veste su A: E_SCOPE_EMITTENTE
--    4) l'operatore di B segna l'invito della veste su B
--    5) ⛔ l'operatore di B non toglie la revoca della veste su A: E_SCOPE_EMITTENTE
--   La quaterna
--    6) l'operatore di B revoca la veste su B: revocate tutte e due
--    7) ⭐ l'operatore di A toglie la revoca su A: quella su B resta
--   Il SUPER_ADMIN e l'azienda di lavoro
--    8) ⛔ il SUPER_ADMIN che lavora su B non tocca la veste su A: E_SCOPE_EMITTENTE
--    9) il SUPER_ADMIN senza azienda di lavoro toglie la revoca su B
--   Il livello
--   10) ⛔ un operatore di A senza il livello: E_PERMESSO_NEGATO
--   11) il fornitore non ha azienda: lo gestisce chi ha il livello, l'operatore
--       di B come quello di A
--   12) ⛔ senza utente in sessione: E_PERMESSO_NEGATO (fail-closed)
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
--   Con IMMEDIATE il controllo del conto con l'azienda (D-VC-8) scatta a ogni
--   istruzione: la veste su B nasce dopo il conto su B.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- Esegue un'istruzione e ne restituisce il codice di dominio, lo SQLSTATE per
-- un altro errore, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome d'errore, nessuna colonna
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- Il verbo p_verbo sulla veste p_chi, come l'utente p_utente.
CREATE OR REPLACE FUNCTION pg_temp.verbo(p_utente integer, p_verbo text, p_chi text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(p_utente);
    RETURN pg_temp.codice(format('SELECT anagrafiche.%I(%s)', p_verbo,
                                 (SELECT v.id FROM _vesti v WHERE v.chi = p_chi)));
END $$;

-- Il nuovo invito della veste p_chi, come istruzione: e' la porta da cui l'app
-- toglie la revoca (fn_togli_revoca_veste e' riservata, 90_end/20261210-60).
CREATE OR REPLACE FUNCTION pg_temp.invita(p_chi text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    RETURN pg_temp.codice(format(
        'SELECT anagrafiche.fn_emetti_invito_veste(%s, %L, ''INVITO_PORTALE'', now() + interval ''1 day'')',
        (SELECT v.id FROM _vesti v WHERE v.chi = p_chi),
        'pgtap-guard-' || p_chi || md5(clock_timestamp()::text || random()::text)));
END $$;
CREATE OR REPLACE FUNCTION pg_temp.invita(p_utente integer, p_chi text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(p_utente);
    RETURN pg_temp.invita(p_chi);
END $$;

-- La revoca delle due vesti del cliente: A e B, t = revocata.
-- ⚠️ La lettura si fa dal SUPER_ADMIN di fixture, senza azienda di lavoro: come
--   app le vesti CLIENTE sono sotto la RLS dello scope emittente (20261203-55),
--   e l'operatore di A non vede la veste su B. Il contesto torna com'era.
-- plpgsql: un corpo SQL si valida alla creazione, prima che _vesti esista.
CREATE OR REPLACE FUNCTION pg_temp.revocate() RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_prima   jsonb;
    v_azienda text := current_setting('app.current_emittente_id', true);
    v_esito   text;
BEGIN
    v_prima := dbops.fn_pgtap_entra_come_super_admin('Guard veste per azienda');
    PERFORM set_config('app.current_emittente_id', '', true);
    SELECT string_agg(v.chi || '=' || (idg.revocata_at IS NOT NULL)::text, ',' ORDER BY v.chi)
      INTO v_esito
      FROM _vesti v JOIN anagrafiche.identita_digitali idg ON idg.id = v.id
     WHERE v.chi IN ('A', 'B');
    PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);
    PERFORM set_config('app.current_emittente_id', coalesce(v_azienda, ''), true);
    RETURN v_esito;
END $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Il livello TUTTO su anagrafiche ai due operatori; un terzo operatore,
-- persona, su A e senza livello.
SELECT dbops.fn_pgtap_concedi_livello_area(m.auth_user_id, 'anagrafiche', 'TUTTO') FROM _mondi m;
-- Il nuovo invito di una veste CLIENTE vuole la porta principale dell'azienda
--   (20261204-32): la fixture ne apre una per azienda.
SELECT dbops.fn_pgtap_crea_porta(m.soggetto_ruolo_id) FROM _mondi m;
CREATE TEMP TABLE _senza AS
SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Guard veste senza livello', false) o;
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT auth_user_id FROM _senza),
                                             (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'A'));

-- Il cliente: il conto su A dall'operatore di A, il conto su B dall'operatore
-- di B (il conto prende l'azienda di chi agisce). Un fornitore.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _cliente AS
SELECT c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Guard veste per azienda', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('Guard veste per azienda', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
           (SELECT soggetto_ruolo_id FROM _cliente)) c;
CREATE TEMP TABLE _fo AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('Guard veste fornitore pgTAP'), 'FO') AS sr;
SET CONSTRAINTS ALL IMMEDIATE;

-- Le credenziali: una con le due vesti del cliente, una col fornitore.
CREATE TEMP TABLE _cred (chi text, auth_user_id int);
DO $cred$
DECLARE
    v_chi text;
    v_au  int;
BEGIN
    FOREACH v_chi IN ARRAY ARRAY['cliente', 'fornitore'] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_guard_' || v_chi || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (v_chi, v_au);
    END LOOP;
END
$cred$;

CREATE TEMP TABLE _vesti AS
SELECT m.lato AS chi,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'cliente'),
                                 (SELECT soggetto_ruolo_id FROM _cliente),
                                 'CLIENTE', m.soggetto_ruolo_id, true) AS id
  FROM _mondi m
UNION ALL
SELECT 'FO',
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'fornitore'),
                                 (SELECT sr FROM _fo), 'FORNITORE_PORTALE', NULL, true);

-- ============================================================
-- 1-5 L'azienda della veste
-- ============================================================
SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'fn_revoca_veste', 'B'),
    'E_SCOPE_EMITTENTE',
    '1. l''operatore di A non revoca la veste su B');

SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'fn_revoca_veste', 'A')
          || '|' || pg_temp.revocate(),
    'ok|A=true,B=false',
    '2. l''operatore di A revoca la veste su A, e solo quella');

SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'fn_segna_invito_inviato', 'A'),
    'E_SCOPE_EMITTENTE',
    '3. l''operatore di B non segna l''invito della veste su A');

SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'fn_segna_invito_inviato', 'B'),
    'ok',
    '4. l''operatore di B segna l''invito della veste su B');

SELECT is(pg_temp.invita((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'A'),
    'E_SCOPE_EMITTENTE',
    '5. l''operatore di B non toglie la revoca della veste su A');

-- ============================================================
-- 6-7 La quaterna
-- ============================================================
SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'fn_revoca_veste', 'B')
          || '|' || pg_temp.revocate(),
    'ok|A=true,B=true',
    '6. l''operatore di B revoca la veste su B: revocate tutte e due');

SELECT is(pg_temp.invita((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'A')
          || '|' || pg_temp.revocate(),
    'ok|A=false,B=true',
    '7. l''operatore di A toglie la revoca su A: quella su B resta (la quaterna)');

-- ============================================================
-- 8-9 Il SUPER_ADMIN e l'azienda di lavoro
-- ============================================================
CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('Guard veste per azienda') AS ctx;
SELECT set_config('app.current_emittente_id', (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'B')::text, true);
SELECT is(pg_temp.codice(format('SELECT anagrafiche.fn_revoca_veste(%s)', (SELECT id FROM _vesti WHERE chi = 'A'))),
    'E_SCOPE_EMITTENTE',
    '8. il SUPER_ADMIN che lavora su B non tocca la veste su A');

SELECT set_config('app.current_emittente_id', '', true);
SELECT is(pg_temp.invita('B')
          || '|' || pg_temp.revocate(),
    'ok|A=false,B=false',
    '9. il SUPER_ADMIN senza azienda di lavoro toglie la revoca su B');
SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima));

-- ============================================================
-- 10-12 Il livello
-- ============================================================
SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _senza), 'fn_revoca_veste', 'A'),
    'E_PERMESSO_NEGATO',
    '10. un operatore di A senza il livello: E_PERMESSO_NEGATO');

SELECT is(pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'B'), 'fn_segna_invito_inviato', 'FO')
          || '|' ||
          pg_temp.verbo((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'fn_segna_invito_inviato', 'FO')
          || '|' ||
          pg_temp.verbo((SELECT auth_user_id FROM _senza), 'fn_segna_invito_inviato', 'FO'),
    'ok|ok|E_PERMESSO_NEGATO',
    '11. il fornitore non ha azienda: lo gestisce chi ha il livello, da A come da B');

SELECT set_config('app.current_user_id', '', true);
SELECT is(pg_temp.codice(format('SELECT anagrafiche.fn_revoca_veste(%s)', (SELECT id FROM _vesti WHERE chi = 'A'))),
    'E_PERMESSO_NEGATO',
    '12. senza utente in sessione: E_PERMESSO_NEGATO');

SELECT * FROM finish();
ROLLBACK;
