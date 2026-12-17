-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: l'OBBLIGO del secondo fattore — la risposta unica e le sue tre fonti.
--   Brief: brief-db-secondo-fattore-totp, sezione 2 (decisione di Tid del
--   2026-09-28: obbligo = flag sulla credenziale OPPURE profilo privilegiato;
--   D-T1: un segno sul profilo, sempre acceso sul SUPER_ADMIN).
--   ChangeSet: 00_schema/config/20260929-05, -06; 20_code/script/20260929-10
--   (fn_is_super_admin_account), -11 (fn_is_super_admin dal BB), -12
--   (fn_imposta_totp_obbligatorio), -13 (fn_totp_obbligatorio).
--   La terza fonte, il soggetto (brief-db-secondo-fattore-vesti-aziendali):
--   20261217-27 (anagrafiche.fn_natura_e_privato), -29 (fn_totp_obbligatorio).
--
-- ⭐ Il profilo privilegiato si COSTRUISCE: un profilo AD_HOC col segno,
--   legato all'identita' di un operatore umano. L'obbligo segue il binding.
-- ⭐ Anche i soggetti, le vesti e le nature si COSTRUISCONO: una credenziale per
--   caso, cosi' ogni risposta dipende da una cosa sola.
--
-- Elenco test (plan 35):
--   La credenziale
--    1) nessuna fonte: (false, NULL)
--    2) chi non e' SUPER_ADMIN non impone l'obbligo -> E_PERMESSO_NEGATO
--    3) un SUPER_ADMIN lo impone: (true, CREDENZIALE)
--    4) ...e lo toglie: (false, NULL), la riga resta con false
--    5) id non valido -> E_AUTH_CHIAMATA_NON_VALIDA
--    6) credenziale che non esiste: (false, NULL) — e' una lettura
--   Il profilo
--    7) un profilo AD_HOC col segno, legato all'identita': (true, PROFILO)
--    8) spento il binding, l'obbligo se ne va: (false, NULL)
--   Il SUPER_ADMIN
--    9) il SUPER_ADMIN ha l'obbligo: (true, PROFILO)
--   10) ...anche in veste CLIENTE: la credenziale vale per tutte le porte
--   11) ...mentre il bypass dei permessi in quella veste resta spento
--       (fn_is_super_admin: il cancello della veste non si e' perso)
--   12) fn_is_super_admin in veste OPERATORE: true, come prima dell'estrazione
--   13) fn_is_super_admin_account di un operatore senza SUPER_ADMIN: false
--   14) la credenziale prevale: SUPER_ADMIN con il flag sulla credenziale -> CREDENZIALE
--   Il vincolo
--   15) spegnere il segno sul profilo SUPER_ADMIN -> 23514
--   E' un privato? (anagrafiche.fn_natura_e_privato)
--   16) le nature di configurazione: il privato si', ditta individuale, societa' ed ente no
--   17) le nature costruite: una persona fisica senza partita IVA si', un ente senza no
--   18) natura NULL o inesistente: false, mai NULL
--   Il soggetto
--   19) cliente privato: nessun obbligo
--   20) cliente societa': (true, SOGGETTO)
--   21) cliente ditta individuale: (true, SOGGETTO)
--   22) fornitore societa': (true, SOGGETTO)
--   23) vesti miste, privato e societa': (true, SOGGETTO)
--   24) ...spenta quella della societa', l'obbligo se ne va
--   25) veste in invito (spenta) su una societa': nessun obbligo
--   26) veste scaduta, o che comincia domani: nessun obbligo
--   27) veste revocata: nessun obbligo
--   28) CREDENZIALE vince su SOGGETTO
--   29) stato estero: il privato no, la societa' con partita IVA si'
--   30) il privato che diventa ditta individuale prende l'obbligo
--   31) la credenziale di sistema: nessun obbligo
--   32) l'operatore con una veste CLIENTE sulla sua ditta individuale: (true, SOGGETTO)
--   33) PROFILO vince su SOGGETTO
--   34) un ente che non ammette la partita IVA: (true, SOGGETTO)
--   35) ⛔ un soggetto senza natura: (true, SOGGETTO), il dubbio chiude
--
-- ⚠️ Gira come l'APPLICAZIONE (il backend scrive oggi profili e binding
--   direttamente: e' la strada di scrittura del segno, brief §2.2). I test
--   che cambiano la veste stanno in fondo al loro blocco e la ripristinano.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(35);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _u  AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-TOTP-obbligo', false);
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-TOTP-obbligo-SA', true);

CREATE OR REPLACE FUNCTION pg_temp.agisci(p_auth_user_id integer) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(p_auth_user_id);
END $$;

CREATE OR REPLACE FUNCTION pg_temp.obbligo(p_auth_user_id integer) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s', o.obbligatorio::text, COALESCE(o.motivo, 'NULL'))
      FROM script.fn_totp_obbligatorio(p_auth_user_id) o;
$$;

-- ============================================================
-- 1-6 La credenziale
-- ============================================================
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'false|NULL',
    '1) nessuna fonte: nessun obbligo');

SELECT pg_temp.agisci((SELECT auth_user_id FROM _u));
SELECT throws_like(
    $$ SELECT script.fn_imposta_totp_obbligatorio((SELECT auth_user_id FROM _u), true) $$,
    '%Non hai i permessi per questa operazione%',
    '2) chi non e'' SUPER_ADMIN non impone l''obbligo');

SELECT pg_temp.agisci((SELECT auth_user_id FROM _sa));
SELECT script.fn_imposta_totp_obbligatorio((SELECT auth_user_id FROM _u), true);
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'true|CREDENZIALE',
    '3) un SUPER_ADMIN lo impone sulla credenziale: CREDENZIALE');

SELECT script.fn_imposta_totp_obbligatorio((SELECT auth_user_id FROM _u), false);
SELECT is(
    (SELECT format('%s|%s', pg_temp.obbligo((SELECT auth_user_id FROM _u)), c.totp_obbligatorio::text)
       FROM config.credenziali c WHERE c.auth_user_id = (SELECT auth_user_id FROM _u)),
    'false|NULL|false',
    '4) ...e lo toglie: nessun obbligo, la riga resta con false');

SELECT throws_like(
    $$ SELECT * FROM script.fn_totp_obbligatorio(0) $$,
    '%Chiamata non valida a%',
    '5) id non valido: E_AUTH_CHIAMATA_NON_VALIDA');

SELECT is(pg_temp.obbligo((SELECT max(id) + 1000 FROM django.auth_user)), 'false|NULL',
    '6) credenziale che non esiste: nessun obbligo (e'' una lettura)');

-- ============================================================
-- 7-8 Il profilo
-- ============================================================
-- ⚠️ Il contesto qui e' il SUPER_ADMIN (pg_temp.agisci del test 3): il profilo, il
--   legame e il suo ritiro passano dai verbi, perche' dal giro 10-bis le tabelle dei
--   profili sono in sola lettura per l'app.
SELECT config.fn_scrivi_profilo_accesso('AD_HOC', '_PGTAP_TOTP_' || substring(md5(clock_timestamp()::text) from 1 for 8),
        'pgTAP: profilo privilegiato', NULL, NULL, '{"richiede_secondo_fattore": true}'::jsonb);
CREATE TEMP TABLE _p AS
SELECT max(id) AS profilo_id FROM config.profili_accesso WHERE codice LIKE '\_PGTAP\_TOTP\_%';

DO $lega$ BEGIN PERFORM config.fn_lega_profilo_identita((SELECT profilo_id FROM _p), (SELECT identita_id FROM _u)); END $lega$;

SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'true|PROFILO',
    '7) un profilo col segno legato all''identita'': PROFILO');

SELECT config.fn_slega_profilo_identita((SELECT profilo_id FROM _p), (SELECT identita_id FROM _u));
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'false|NULL',
    '8) tolto il binding, l''obbligo se ne va: segue i binding');

-- ============================================================
-- 9-14 Il SUPER_ADMIN
-- ============================================================
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _sa)), 'true|PROFILO',
    '9) il SUPER_ADMIN ha l''obbligo: PROFILO');

SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _sa)), 'true|PROFILO',
    '10) ...anche in veste CLIENTE: la credenziale vale per tutte le porte');

SELECT is(script.fn_is_super_admin((SELECT auth_user_id FROM _sa)), false,
    '11) ...mentre il bypass dei permessi in quella veste resta spento');
SELECT pg_temp.agisci((SELECT auth_user_id FROM _sa));

SELECT is(script.fn_is_super_admin((SELECT auth_user_id FROM _sa)), true,
    '12) fn_is_super_admin in veste OPERATORE: true, come prima dell''estrazione');

SELECT is(script.fn_is_super_admin_account((SELECT auth_user_id FROM _u)), false,
    '13) fn_is_super_admin_account di un operatore senza SUPER_ADMIN: false');

SELECT script.fn_imposta_totp_obbligatorio((SELECT auth_user_id FROM _sa), true);
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _sa)), 'true|CREDENZIALE',
    '14) la credenziale prevale: il motivo e'' CREDENZIALE anche per un SUPER_ADMIN');

-- ============================================================
-- 15 Il vincolo
-- ============================================================
-- ⚠️ Dal verbo, da SUPER_ADMIN (pg_temp.agisci del test 12): l'app non scrive piu' la
--   tabella, e il vincolo parla dalla primitiva.
SELECT throws_ok(
    $$ SELECT config.fn_scrivi_profilo_accesso(
           'SUPER_ADMIN', pa.codice, pa.descrizione, NULL, NULL,
           '{"richiede_secondo_fattore": false}'::jsonb)
         FROM config.profili_accesso pa
        WHERE pa.tipo = 'SUPER_ADMIN' AND pa.attivo $$,
    '23514', NULL,
    '15) il segno sul profilo SUPER_ADMIN non si spegne (CHECK), nemmeno dal verbo');

-- ============================================================
-- 16-18 E' un privato?
-- ============================================================
SELECT is(
    (SELECT string_agg(d.codice_interno || '=' || anagrafiche.fn_natura_e_privato(d.id)::text, ',' ORDER BY d.codice_interno)
       FROM config.tipi_soggetto_dettaglio d
      WHERE d.codice_interno IN ('PR', 'DI', 'SC', 'SP', 'ENC')),
    'DI=false,ENC=false,PR=true,SC=false,SP=false',
    '16) di configurazione solo PR e'' un privato: la ditta individuale e'' una persona fisica e non lo e''');

-- Due nature che la configurazione di partenza non ha, e il modello ammette.
INSERT INTO config.tipi_soggetto_dettaglio
       (id, tipo_soggetto_id, stato_iso2, stato_id, codice_interno, descrizione, formato_cf, formato_piva,
        dati_societari_policy, piva_obbligatoria, cf_obbligatorio, sesso_policy)
SELECT (SELECT max(id) FROM config.tipi_soggetto_dettaglio) + 100000 + n.k,
       n.tipo, d.stato_iso2, d.stato_id, n.codice, 'pgTAP: ' || n.codice, n.formato_cf, 'NON_APPLICABILE',
       'NONE', false, false, n.sesso::config.presenza_policy_enum
  FROM config.tipi_soggetto_dettaglio d,
       (VALUES (1, 'PF',  'PGTAPTPF', 'ALFANUM_16', 'OPTIONAL'),
               (2, 'ENC', 'PGTAPTEN', 'NUM_11',     'NONE')) n(k, tipo, codice, formato_cf, sesso)
 WHERE d.codice_interno = 'PR';

CREATE OR REPLACE FUNCTION pg_temp.natura(p_codice text) RETURNS bigint LANGUAGE sql STABLE AS $$
    SELECT d.id FROM config.tipi_soggetto_dettaglio d WHERE d.codice_interno = p_codice
$$;

SELECT is(
    format('%s|%s', anagrafiche.fn_natura_e_privato(pg_temp.natura('PGTAPTPF')),
                    anagrafiche.fn_natura_e_privato(pg_temp.natura('PGTAPTEN'))),
    't|f',
    '17) conta la natura, non il codice PR: persona fisica senza partita IVA si'', ente senza no');

SELECT is(
    format('%s|%s', COALESCE(anagrafiche.fn_natura_e_privato(NULL)::text, 'NULL'),
                    COALESCE(anagrafiche.fn_natura_e_privato(-1)::text, 'NULL')),
    'false|false',
    '18) natura NULL o inesistente: false, mai NULL');

-- ============================================================
-- 19-35 Il soggetto
-- ============================================================
-- L'azienda dei clienti, e il suo operatore in contesto: i conti nascono li'.
CREATE TEMP TABLE _em AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
SELECT pg_temp.agisci((SELECT auth_user_id FROM _em));

CREATE OR REPLACE FUNCTION pg_temp.credenziale(p_nome text) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE v_id integer;  -- niente %TYPE su django.*
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_totp_' || p_nome || '_' || substring(md5(clock_timestamp()::text) FROM 1 FOR 8),
            '!', false, false, false, '', '', '', now())
    RETURNING id INTO v_id;
    RETURN v_id;
END $$;

-- La veste CLIENTE di una credenziale su un soggetto: ruolo, conto con l'azienda, veste.
CREATE OR REPLACE FUNCTION pg_temp.veste_cliente(p_auth integer, p_soggetto uuid, p_attivo boolean DEFAULT true)
RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE
    v_sr      anagrafiche.soggetti_ruoli.id%TYPE;
    v_azienda anagrafiche.soggetti_ruoli.id%TYPE := (SELECT soggetto_ruolo_id FROM _em);
BEGIN
    v_sr := dbops.fn_pgtap_crea_soggetto_ruolo(p_soggetto, 'CL');
    -- Il conto con l'azienda una volta sola: piu' credenziali entrano per lo stesso cliente.
    IF NOT EXISTS (SELECT 1 FROM anagrafiche.billing_account ba WHERE ba.soggetto_ruolo_id = v_sr) THEN
        PERFORM * FROM dbops.fn_pgtap_crea_cliente('TOTP', NULL, v_azienda, p_soggetto_ruolo_id := v_sr);
    END IF;
    RETURN dbops.fn_pgtap_crea_veste(p_auth, v_sr, 'CLIENTE', v_azienda, p_attivo);
END $$;

CREATE TEMP TABLE _c AS
SELECT n AS nome, pg_temp.credenziale(n) AS auth_user_id
  FROM unnest(ARRAY['privato', 'societa', 'ditta', 'fornitore', 'miste', 'invito', 'scaduta', 'futura',
                    'revocata', 'estero_pr', 'estero_pg', 'cambio', 'ente', 'nessuna']) n;
CREATE OR REPLACE FUNCTION pg_temp.u(p_nome text) RETURNS integer
LANGUAGE sql STABLE AS $$ SELECT auth_user_id FROM _c WHERE nome = p_nome $$;

CREATE TEMP TABLE _s AS
SELECT 'privato' AS chi, dbops.fn_pgtap_crea_soggetto_pf('Totp privato') AS id
UNION ALL SELECT 'societa', dbops.fn_pgtap_crea_soggetto_pg('pgTAP TOTP societa')
UNION ALL SELECT 'ditta',   dbops.fn_pgtap_crea_soggetto_pf('Totp ditta', p_tipo_soggetto_dettaglio_id := pg_temp.natura('DI'))
UNION ALL SELECT 'cambio',  dbops.fn_pgtap_crea_soggetto_pf('Totp cambio')
UNION ALL SELECT 'estero_pr', dbops.fn_pgtap_crea_soggetto_pf('Totp estero', p_stato_id := script.fn_stato_id_da_iso2('DE'))
UNION ALL SELECT 'estero_pg', dbops.fn_pgtap_crea_soggetto_pg('pgTAP TOTP GmbH', pg_temp.natura('SP')::int, script.fn_stato_id_da_iso2('DE'));
CREATE OR REPLACE FUNCTION pg_temp.s(p_chi text) RETURNS uuid
LANGUAGE sql STABLE AS $$ SELECT id FROM _s WHERE chi = p_chi $$;

CREATE TEMP TABLE _v AS
SELECT x.nome, x.soggetto, pg_temp.veste_cliente(pg_temp.u(x.nome), pg_temp.s(x.soggetto), x.attivo) AS id
  FROM (VALUES ('privato', 'privato', true), ('societa', 'societa', true), ('ditta', 'ditta', true),
               ('miste', 'privato', true), ('miste', 'societa', true),
               ('invito', 'societa', false), ('scaduta', 'societa', true), ('futura', 'societa', true),
               ('revocata', 'societa', true), ('cambio', 'cambio', true),
               ('estero_pr', 'estero_pr', true), ('estero_pg', 'estero_pg', true)) x(nome, soggetto, attivo);

SELECT is(pg_temp.obbligo(pg_temp.u('privato')), 'false|NULL', '19) cliente privato: nessun obbligo');
SELECT is(pg_temp.obbligo(pg_temp.u('societa')), 'true|SOGGETTO', '20) cliente societa'': SOGGETTO');
SELECT is(pg_temp.obbligo(pg_temp.u('ditta')), 'true|SOGGETTO', '21) cliente ditta individuale: SOGGETTO');

SELECT dbops.fn_pgtap_crea_veste(pg_temp.u('fornitore'), dbops.fn_pgtap_crea_soggetto_ruolo(pg_temp.s('societa'), 'FO'),
                                 'FORNITORE_PORTALE', NULL, true);
SELECT is(pg_temp.obbligo(pg_temp.u('fornitore')), 'true|SOGGETTO', '22) fornitore societa'': SOGGETTO');

SELECT is(pg_temp.obbligo(pg_temp.u('miste')), 'true|SOGGETTO', '23) un privato e una societa'' sulla stessa credenziale: SOGGETTO');
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _v WHERE nome = 'miste' AND soggetto = 'societa'), '{"attivo": false}');
SELECT is(pg_temp.obbligo(pg_temp.u('miste')), 'false|NULL', '24) ...spenta quella della societa'', l''obbligo se ne va');

SELECT is(pg_temp.obbligo(pg_temp.u('invito')), 'false|NULL', '25) veste in invito, ancora spenta: nessun obbligo');

-- ⚠️ Il testimone prima: accese e valide l'obbligo l'avevano, e lo tolgono le date.
CREATE TEMP TABLE _prima AS
SELECT pg_temp.obbligo(pg_temp.u('scaduta')) || '/' || pg_temp.obbligo(pg_temp.u('futura')) || '/'
       || pg_temp.obbligo(pg_temp.u('revocata')) AS o;
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _v WHERE nome = 'scaduta'),
           jsonb_build_object('valido_dal', script.fn_data_operativa() - 10, 'valido_al', script.fn_data_operativa() - 1));
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _v WHERE nome = 'futura'),
           jsonb_build_object('valido_dal', script.fn_data_operativa() + 1));
SELECT is(
    (SELECT o FROM _prima) || ' -> ' || pg_temp.obbligo(pg_temp.u('scaduta')) || '/' || pg_temp.obbligo(pg_temp.u('futura')),
    'true|SOGGETTO/true|SOGGETTO/true|SOGGETTO -> false|NULL/false|NULL',
    '26) veste scaduta o che comincia domani: nessun obbligo, e prima c''era');

SELECT pg_temp.agisci((SELECT auth_user_id FROM _sa));
SELECT anagrafiche.fn_revoca_veste((SELECT id FROM _v WHERE nome = 'revocata'));
SELECT is(pg_temp.obbligo(pg_temp.u('revocata')), 'false|NULL', '27) veste revocata: nessun obbligo');

SELECT script.fn_imposta_totp_obbligatorio(pg_temp.u('societa'), true);
SELECT is(pg_temp.obbligo(pg_temp.u('societa')), 'true|CREDENZIALE', '28) CREDENZIALE vince su SOGGETTO');

SELECT is(
    pg_temp.obbligo(pg_temp.u('estero_pr')) || '/' || pg_temp.obbligo(pg_temp.u('estero_pg')),
    'false|NULL/true|SOGGETTO',
    '29) stato estero: il privato no, la societa'' con partita IVA si''');

CREATE TEMP TABLE _cambio AS SELECT pg_temp.obbligo(pg_temp.u('cambio')) AS prima;
UPDATE anagrafiche.soggetti
   SET tipo_soggetto_dettaglio_id = pg_temp.natura('DI'), partita_iva = dbops.fn_pgtap_piva_libera()
 WHERE id = pg_temp.s('cambio');
SELECT is((SELECT prima FROM _cambio) || ' -> ' || pg_temp.obbligo(pg_temp.u('cambio')), 'false|NULL -> true|SOGGETTO',
    '30) il privato che diventa ditta individuale prende l''obbligo');

SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _em)), 'false|NULL', '31) la credenziale di sistema: nessun obbligo');

-- La ditta individuale dell'operatore: stesso codice fiscale, stessa persona.
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO _s
SELECT 'mia_ditta', anagrafiche.fn_crea_soggetto_pf(
           p_cognome := s.cognome, p_nome := s.nome, p_codice_fiscale := s.codice_fiscale,
           p_email := 'pgtap.totp.ditta@example.com', p_sesso := s.sesso, p_stato_iso2 := 'IT',
           p_tipo_soggetto_dettaglio_id := pg_temp.natura('DI'), p_partita_iva := dbops.fn_pgtap_piva_libera())
  FROM anagrafiche.soggetti s WHERE s.id = (SELECT soggetto_id FROM _u);
SELECT anagrafiche.fn_crea_indirizzi_soggetto(pg_temp.s('mia_ditta'), jsonb_build_array(jsonb_build_object(
           'tipo_indirizzo_id', m.tipo_indirizzo_id,
           'indirizzo_dettaglio_id', dbops.fn_pgtap_crea_indirizzo_dettaglio('TOTP ditta'))), true)
  FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
 WHERE m.tipo_soggetto_dettaglio_id = pg_temp.natura('DI')
   AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
           m.tipo_soggetto_dettaglio_id, m.tipo_indirizzo_id, script.fn_data_operativa())
 ORDER BY m.tipo_indirizzo_id LIMIT 1;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT pg_temp.agisci((SELECT auth_user_id FROM _em));
SELECT pg_temp.veste_cliente((SELECT auth_user_id FROM _u), pg_temp.s('mia_ditta'));
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'true|SOGGETTO',
    '32) l''operatore cliente con la sua ditta individuale: l''obbligo vale su tutte le porte');

SELECT pg_temp.agisci((SELECT auth_user_id FROM _sa));
DO $lega$ BEGIN PERFORM config.fn_lega_profilo_identita((SELECT profilo_id FROM _p), (SELECT identita_id FROM _u)); END $lega$;
SELECT is(pg_temp.obbligo((SELECT auth_user_id FROM _u)), 'true|PROFILO', '33) PROFILO vince su SOGGETTO');

-- In fondo: il ruolo cliente senza matrice delle nature, che il modello ammette
-- («matrice assente = libero»), accetta anche un soggetto senza natura.
DELETE FROM config.tipi_ruoli_nature_ammesse
 WHERE tipo_ruolo_id = (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'CL');
SELECT pg_temp.agisci((SELECT auth_user_id FROM _em));

-- L'ente senza partita IVA: la natura costruita sopra, senza indirizzi ne' dati societari pretesi.
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO _s
SELECT 'ente', anagrafiche.fn_crea_soggetto_pg(
           p_ragione_sociale := 'pgTAP TOTP ente', p_tipo_soggetto_dettaglio_id := pg_temp.natura('PGTAPTEN'),
           p_email := 'pgtap.totp.ente@example.com', p_codice_fiscale := dbops.fn_pgtap_piva_libera(),
           p_stato_iso2 := 'IT');
SET CONSTRAINTS ALL IMMEDIATE;
SELECT pg_temp.veste_cliente(pg_temp.u('ente'), pg_temp.s('ente'));
SELECT is(pg_temp.obbligo(pg_temp.u('ente')), 'true|SOGGETTO', '34) un ente che non ammette la partita IVA non e'' un privato: SOGGETTO');

SET CONSTRAINTS ALL DEFERRED;
INSERT INTO anagrafiche.soggetti (ragione_sociale, stato_id)
VALUES ('pgTAP TOTP senza natura', script.fn_stato_id_da_iso2('IT'));
INSERT INTO _s SELECT 'nessuna', s.id FROM anagrafiche.soggetti s WHERE s.ragione_sociale = 'pgTAP TOTP senza natura';
SELECT anagrafiche.fn_crea_contatto(pg_temp.s('nessuna'), NULL,
           jsonb_build_object('nominativo', 'pgTAP', 'email', 'pgtap.totp.nessuna@example.com',
                              'tipo_contatto_id', script.fn_tipo_contatto_proposto_id('pgtap')));
SET CONSTRAINTS ALL IMMEDIATE;
SELECT pg_temp.veste_cliente(pg_temp.u('nessuna'), pg_temp.s('nessuna'));
SELECT is(
    (SELECT (s.tipo_soggetto_dettaglio_id IS NULL)::text FROM anagrafiche.soggetti s WHERE s.id = pg_temp.s('nessuna'))
    || '/' || pg_temp.obbligo(pg_temp.u('nessuna')),
    'true/true|SOGGETTO',
    '35) un soggetto senza natura: SOGGETTO, il dubbio chiude');

SELECT * FROM finish();
ROLLBACK;
