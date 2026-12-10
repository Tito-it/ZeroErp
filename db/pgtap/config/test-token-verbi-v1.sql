-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- I link dai verbi: il reset della password e l'invito di una veste.
--   config.fn_leggi_token                     il token vale, e di chi e' (20261210-01)
--   config.fn_spegni_token_pendenti           i link di prima non valgono (20261210-02)
--   config.fn_invito_pendente_della_veste     le date dell'invito (20261210-03)
--   script.fn_stato_veste                     l'invito dal building block (20261210-04)
--   anagrafiche.fn_revoca_veste               spegne gli inviti (20261210-07)
--   anagrafiche.fn_emetti_reset_password      il link di reset (20261210-08)
--   anagrafiche.fn_reset_del_token            il link vale? (20261210-09)
--   anagrafiche.fn_conferma_reset_password    la password nuova (20261210-10)
--   anagrafiche.fn_emetti_invito_veste        il link dell'invito (20261210-11)
--   anagrafiche.fn_invito_del_token           l'invito vale? (20261210-12)
--   90_end/20261210-16                        chi esegue che cosa
-- Brief: brief-db-accessi-area-clienti §5.15.16, F (Q-P26-2, Q-P26-3).
--
-- ⭐ Gira come l'applicazione (runner di default) e non nomina mai
--   config.token_monouso: emette, legge e consuma solo dai verbi. Il token
--   scaduto, che nessun verbo emette, lo prova config/test-token-sede-unica-v1
--   (stessa condizione, config.fn_consuma_token).
-- ⭐ Il caso si COSTRUISCE: credenziali nude per il reset, vesti CLIENTE e
--   FORNITORE_PORTALE dalla fixture, operatori dal percorso di produzione. Gli
--   hash portano una chiave casuale.
--
-- Elenco test (plan 26):
--   La forma
--    1) i sei verbi e letture: SECURITY DEFINER, search_path fissato, dell'app e
--       non di PUBLIC
--    2) i tre interni (lettura, spegnimento, accensione) non sono dell'app ne'
--       di PUBLIC
--    3) fn_stato_veste resta INVOKER e legge l'invito dal building block
--   Il reset
--    4) una credenziale accesa: true, e il link rende la credenziale
--    5) un secondo link spegne il primo
--    6) ⛔ credenziale spenta, o che non c'e': false, e il link non vale
--    7) argomenti mancanti o scadenza passata: E_SCRIPT_CHIAMATA_NON_VALIDA
--    8) la conferma: rende la credenziale, scrive la password, spegne l'obbligo
--       di cambiarla e azzera i tentativi
--    9) il link usato: E_TOKEN, dalla lettura e dalla conferma
--   10) password vuota: E_SCRIPT_CHIAMATA_NON_VALIDA, e il link vale ancora
--   11) ⛔ la credenziale spenta dopo l'emissione: E_TOKEN, la password resta;
--       riaccesa, il link vale ancora
--   L'invito
--   12) una veste spenta: il link rende credenziale, veste e tipo, e lo stato
--       e' NON_SPEDITO
--   13) un secondo invito spegne il primo
--   14) l'invito di una veste non spegne quello di un'altra della stessa
--       credenziale, ne' il suo reset; e il reset non spegne gli inviti
--   15) un invito non e' un reset, e un reset non e' un invito
--   16) ⛔ una veste cliente gia' accesa: E_INVITO_PORTALE
--   17) ⛔ un operatore gia' acceso: E_INVITO_OPERATORE
--   18) un operatore spento si invita, e il link lo accende
--   19) ⛔ senza permesso: E_PERMESSO_NEGATO, anche su una veste accesa (il
--       permesso viene prima dello stato)
--   20) ⛔ senza utente in sessione: E_PERMESSO_NEGATO
--   21) veste assente: E_VESTE_NON_TROVATA
--   22) argomenti mancanti, scadenza passata, i tipi degli altri flussi:
--       E_SCRIPT_CHIAMATA_NON_VALIDA
--   23) la lettura dell'invito: di un'altra porta zero righe; senza tipi
--       E_SCRIPT_CHIAMATA_NON_VALIDA
--   La revoca
--   24) ⭐ la revoca spegne l'invito pendente: il link risponde E_TOKEN
--   25) il nuovo invito toglie la revoca, e il suo link accende
--   I lucchetti
--   26) ogni verbo prende prima la veste o la credenziale, poi il token: due
--       gesti insieme si mettono in fila invece di bloccarsi a vicenda
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- ============================================================
-- Fixture
-- ============================================================
-- Chi agisce: il super admin, un operatore senza permessi; un operatore da
-- invitare.
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-link', true);
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-OP-link', false);
CREATE TEMP TABLE _bersaglio AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-OP2-link', false);

-- Un cliente, con la porta principale della sua azienda; un fornitore.
CREATE TEMP TABLE _sr AS
SELECT (SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('link') c) AS cli,
       dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('pgTAP link fornitore'), 'FO') AS fo;
SET CONSTRAINTS ALL IMMEDIATE;
SELECT dbops.fn_pgtap_crea_porta(script.fn_get_ba_emittente_sr_id_installazione(ba.id))
  FROM anagrafiche.billing_account ba
 WHERE ba.soggetto_ruolo_id = (SELECT cli FROM _sr);

CREATE TEMP TABLE _k AS
SELECT 'pgtap-link-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 12) AS k;

-- Un hash per nome, unico nella corsa.
CREATE OR REPLACE FUNCTION pg_temp.h(p_nome text) RETURNS text
LANGUAGE sql AS $$ SELECT (SELECT k FROM _k) || '-' || p_nome $$;

-- Una credenziale nuda, accesa, con un nome che non collide.
CREATE TEMP TABLE _c (nome text PRIMARY KEY, auth_user_id integer);  -- ⚠️ niente %TYPE su django.*
DO $$
DECLARE v_nome text;  -- un'etichetta del test, nessuna colonna
BEGIN
    FOREACH v_nome IN ARRAY ARRAY['reset', 'spenta', 'inviti', 'accesa', 'revoca'] LOOP
        WITH u AS (
            INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                          first_name, last_name, email, date_joined)
            VALUES ('_pgtap_link_' || v_nome || '_' || substring(md5(clock_timestamp()::text) FROM 1 FOR 8),
                    '!', true, false, false, '', '', '', now())
            RETURNING id)
        INSERT INTO _c SELECT v_nome, u.id FROM u;
    END LOOP;
END $$;
CREATE OR REPLACE FUNCTION pg_temp.u(p_nome text) RETURNS anagrafiche.identita_digitali.auth_user_id%TYPE
LANGUAGE sql AS $$ SELECT auth_user_id FROM _c WHERE nome = p_nome $$;

-- Le vesti: due spente della stessa credenziale, una accesa, una da revocare.
CREATE TEMP TABLE _v AS
SELECT 'cli'::text AS nome, dbops.fn_pgtap_crea_veste(pg_temp.u('inviti'), (SELECT cli FROM _sr), 'CLIENTE', NULL, false) AS id
UNION ALL
SELECT 'fo', dbops.fn_pgtap_crea_veste(pg_temp.u('inviti'), (SELECT fo FROM _sr), 'FORNITORE_PORTALE', NULL, false)
UNION ALL
SELECT 'accesa', dbops.fn_pgtap_crea_veste(pg_temp.u('accesa'), (SELECT cli FROM _sr), 'CLIENTE', NULL, true)
UNION ALL
SELECT 'revoca', dbops.fn_pgtap_crea_veste(pg_temp.u('revoca'), (SELECT cli FROM _sr), 'CLIENTE', NULL, false);
SET CONSTRAINTS ALL IMMEDIATE;
CREATE OR REPLACE FUNCTION pg_temp.v(p_nome text) RETURNS anagrafiche.identita_digitali.id%TYPE
LANGUAGE sql AS $$ SELECT id FROM _v WHERE nome = p_nome $$;

-- Esegue un'istruzione e ne restituisce il codice di dominio (campo
-- CONSTRAINT di un P0001), lo SQLSTATE per un altro errore, 'ok' se passa.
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

-- Il link di reset vale? La credenziale, o il codice del rifiuto.
CREATE OR REPLACE FUNCTION pg_temp.reset_di(p_nome text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_esito text;  -- un esito da confrontare, nessuna colonna
BEGIN
    v_esito := pg_temp.codice(format('SELECT anagrafiche.fn_reset_del_token(%L)', pg_temp.h(p_nome)));
    IF v_esito = 'ok' THEN
        SELECT c.nome INTO v_esito FROM _c c
         WHERE c.auth_user_id = anagrafiche.fn_reset_del_token(pg_temp.h(p_nome));
    END IF;
    RETURN v_esito;
END $$;

-- Il link dell'invito vale? Veste e tipo, o «niente».
CREATE OR REPLACE FUNCTION pg_temp.invito_di(p_nome text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    RETURN COALESCE(
        (SELECT v.nome || ':' || i.tipo
           FROM anagrafiche.fn_invito_del_token(pg_temp.h(p_nome), ARRAY['INVITO_PORTALE', 'INVITO_OPERATORE']) i
           JOIN _v v ON v.id = i.identita_id), 'niente');
END $$;

-- L'istruzione che emette un invito, per pg_temp.codice.
CREATE OR REPLACE FUNCTION pg_temp.invita(p_veste anagrafiche.identita_digitali.id%TYPE, p_nome text, p_tipo text DEFAULT 'INVITO_PORTALE',
                                          p_scadenza text DEFAULT 'now() + interval ''1 day''')
RETURNS text LANGUAGE sql AS $$
    SELECT format('SELECT anagrafiche.fn_emetti_invito_veste(%s, %L, %L, %s)',
                  COALESCE(p_veste::text, 'NULL'), pg_temp.h(p_nome), p_tipo, p_scadenza);
$$;

-- ============================================================
-- 1-3 La forma
-- ============================================================
-- Per OID e coi nomi composti dal catalogo: il testo di un regprocedure dipende
-- dal search_path.
CREATE TEMP TABLE _fn AS
SELECT n.nspname || '.' || p.proname AS nome, p.prosecdef, p.oid,
       'search_path=pg_catalog, public, pg_temp' = ANY (p.proconfig) AS path_fisso,
       has_function_privilege('zeroerp_app', p.oid, 'EXECUTE') AS di_app,
       has_function_privilege('public', p.oid, 'EXECUTE') AS di_public
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE (n.nspname, p.proname) IN (
        ('config', 'fn_invito_pendente_della_veste'), ('anagrafiche', 'fn_emetti_reset_password'),
        ('anagrafiche', 'fn_reset_del_token'), ('anagrafiche', 'fn_conferma_reset_password'),
        ('anagrafiche', 'fn_emetti_invito_veste'), ('anagrafiche', 'fn_invito_del_token'),
        ('config', 'fn_leggi_token'), ('config', 'fn_spegni_token_pendenti'),
        ('anagrafiche', 'fn_accendi_veste'));

SELECT is(
    (SELECT count(*) || '|' || COALESCE(string_agg(nome, ', ' ORDER BY nome)
                                         FILTER (WHERE NOT prosecdef OR NOT path_fisso OR NOT di_app OR di_public), '')
       FROM _fn
      WHERE nome NOT IN ('config.fn_leggi_token', 'config.fn_spegni_token_pendenti', 'anagrafiche.fn_accendi_veste')),
    '6|',
    '1) i sei verbi e letture: SECURITY DEFINER, search_path fissato, dell''app e non di PUBLIC');

SELECT is(
    (SELECT count(*) || '|' || COALESCE(string_agg(nome, ', ' ORDER BY nome) FILTER (WHERE di_app OR di_public), '')
       FROM _fn
      WHERE nome IN ('config.fn_leggi_token', 'config.fn_spegni_token_pendenti', 'anagrafiche.fn_accendi_veste')),
    '3|',
    '2) lettura, spegnimento e accensione non li eseguono ne'' l''app ne'' PUBLIC');

-- La dipendenza di un corpo BEGIN ATOMIC sta in pg_depend.
SELECT is(
    (SELECT format('%s|%s', p.prosecdef,
                   EXISTS (SELECT 1 FROM pg_depend d
                            WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid
                              AND d.refclassid = 'pg_proc'::regclass
                              AND d.refobjid = (SELECT oid FROM _fn WHERE nome = 'config.fn_invito_pendente_della_veste')))
       FROM pg_proc p WHERE p.oid = 'script.fn_stato_veste(bigint)'::regprocedure),
    'f|t',
    '3) fn_stato_veste resta INVOKER, e legge l''invito dal building block');

-- ============================================================
-- 4-11 Il reset
-- ============================================================
-- La richiesta e la conferma sono anonime: nessun utente in sessione.
SELECT set_config('app.current_user_id', '', true);

CREATE TEMP TABLE _r1 AS
SELECT anagrafiche.fn_emetti_reset_password(pg_temp.u('reset'), pg_temp.h('r1'), now() + interval '1 hour') AS emesso;
SELECT is(
    (SELECT emesso::text FROM _r1) || '|' || pg_temp.reset_di('r1'),
    'true|reset',
    '4) una credenziale accesa riceve il link, e il link rende la credenziale');

SELECT anagrafiche.fn_emetti_reset_password(pg_temp.u('reset'), pg_temp.h('r2'), now() + interval '1 hour');
SELECT is(
    pg_temp.reset_di('r1') || '|' || pg_temp.reset_di('r2'),
    'E_TOKEN|reset',
    '5) un secondo link spegne il primo');

UPDATE django.auth_user SET is_active = false WHERE id = pg_temp.u('spenta');
CREATE TEMP TABLE _r3 AS
SELECT anagrafiche.fn_emetti_reset_password(pg_temp.u('spenta'), pg_temp.h('r3'), now() + interval '1 hour') AS spenta,
       anagrafiche.fn_emetti_reset_password((SELECT max(id) + 100000 FROM django.auth_user), pg_temp.h('r4'),
                                            now() + interval '1 hour') AS assente;
UPDATE django.auth_user SET is_active = true WHERE id = pg_temp.u('spenta');
-- La lettura a credenziale riaccesa: il rifiuto e' del token che non c'e'.
SELECT is(
    (SELECT format('%s|%s', spenta, assente) FROM _r3) || '|' || pg_temp.reset_di('r3') || '|' || pg_temp.reset_di('r4'),
    'f|f|E_TOKEN|E_TOKEN',
    '6) credenziale spenta, o che non c''e'': nessun link');

SELECT is(
    (SELECT string_agg(pg_temp.codice(format('SELECT anagrafiche.fn_emetti_reset_password(%s, %s, %s)', x.u, x.h, x.s)),
                       '|' ORDER BY x.n)
       FROM (VALUES (1, 'NULL', '''x''', 'now() + interval ''1 hour'''),
                    (2, '0', '''x''', 'now() + interval ''1 hour'''),
                    (3, '1', ''' ''', 'now() + interval ''1 hour'''),
                    (4, '1', '''x''', 'NULL'),
                    (5, '1', '''x''', 'now() - interval ''1 hour''')) x(n, u, h, s)),
    'E_SCRIPT_CHIAMATA_NON_VALIDA|E_SCRIPT_CHIAMATA_NON_VALIDA|E_SCRIPT_CHIAMATA_NON_VALIDA'
    '|E_SCRIPT_CHIAMATA_NON_VALIDA|E_SCRIPT_CHIAMATA_NON_VALIDA',
    '7) argomenti mancanti o scadenza passata: E_SCRIPT_CHIAMATA_NON_VALIDA');

-- L'obbligo di cambiare la password e un tentativo fallito, dalle loro porte.
SELECT script.fn_imposta_deve_cambiare_password(pg_temp.u('reset'), true);
SELECT script.fn_registra_tentativo_login(pg_temp.u('reset'), sha256('pgtap'::bytea), '192.0.2.9'::inet, false);
CREATE TEMP TABLE _prima AS
SELECT c.deve_cambiare_password, c.fallimenti_consecutivi FROM config.credenziali c
 WHERE c.auth_user_id = pg_temp.u('reset');
CREATE TEMP TABLE _conf AS
SELECT anagrafiche.fn_conferma_reset_password(pg_temp.h('r2'), 'hash-nuovo-pgtap', '192.0.2.9'::inet) AS auth_user_id;
SELECT is(
    (SELECT format('%s|%s', deve_cambiare_password, fallimenti_consecutivi) FROM _prima) || ' -> ' ||
    (SELECT format('%s|%s|%s|%s|%s', f.auth_user_id = pg_temp.u('reset'), au.password,
                   c.deve_cambiare_password, c.fallimenti_consecutivi,
                   (SELECT count(*) FROM config.credenziali_provenienze p WHERE p.credenziale_id = c.id))
       FROM _conf f, django.auth_user au, config.credenziali c
      WHERE au.id = pg_temp.u('reset') AND c.auth_user_id = au.id),
    't|1 -> t|hash-nuovo-pgtap|f|0|0',
    '8) la conferma scrive la password, spegne l''obbligo di cambiarla e azzera i tentativi');

SELECT is(
    pg_temp.reset_di('r2') || '|' ||
    pg_temp.codice(format('SELECT anagrafiche.fn_conferma_reset_password(%L, ''altra'', NULL)', pg_temp.h('r2'))),
    'E_TOKEN|E_TOKEN',
    '9) il link usato non vale piu''');

SELECT anagrafiche.fn_emetti_reset_password(pg_temp.u('reset'), pg_temp.h('r5'), now() + interval '1 hour');
SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_conferma_reset_password(%L, '' '', NULL)', pg_temp.h('r5')))
      || '|' || pg_temp.reset_di('r5'),
    'E_SCRIPT_CHIAMATA_NON_VALIDA|reset',
    '10) password vuota: rifiutata, e il link vale ancora');

UPDATE django.auth_user SET is_active = false WHERE id = pg_temp.u('reset');
CREATE TEMP TABLE _r6 AS
SELECT pg_temp.reset_di('r5') AS lettura,
       pg_temp.codice(format('SELECT anagrafiche.fn_conferma_reset_password(%L, ''altra'', NULL)', pg_temp.h('r5'))) AS conferma;
UPDATE django.auth_user SET is_active = true WHERE id = pg_temp.u('reset');
SELECT is(
    (SELECT lettura || '|' || conferma FROM _r6) || '|' ||
    (SELECT au.password FROM django.auth_user au WHERE au.id = pg_temp.u('reset')) || '|' || pg_temp.reset_di('r5'),
    'E_TOKEN|E_TOKEN|hash-nuovo-pgtap|reset',
    '11) credenziale spenta dopo l''emissione: E_TOKEN e password invariata; riaccesa, il link vale');

-- ============================================================
-- 12-23 L'invito
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _sa)); END $ctx$;

CREATE TEMP TABLE _i1 AS
SELECT anagrafiche.fn_emetti_invito_veste(pg_temp.v('cli'), pg_temp.h('i1'), 'INVITO_PORTALE',
                                          now() + interval '3 days') AS id;
SELECT is(
    (SELECT (id IS NOT NULL)::text FROM _i1) || '|' || pg_temp.invito_di('i1') || '|' ||
    (SELECT (i.auth_user_id = pg_temp.u('inviti'))::text
       FROM anagrafiche.fn_invito_del_token(pg_temp.h('i1'), ARRAY['INVITO_PORTALE']) i) || '|' ||
    (SELECT s.stato || ':' || (s.token_scade_at = now() + interval '3 days')::text
       FROM script.fn_stato_veste(pg_temp.v('cli')) s),
    'true|cli:INVITO_PORTALE|true|NON_SPEDITO:true',
    '12) il link dell''invito rende credenziale, veste e tipo; lo stato e'' NON_SPEDITO con la sua scadenza');

SELECT anagrafiche.fn_emetti_invito_veste(pg_temp.v('cli'), pg_temp.h('i2'), 'INVITO_PORTALE', now() + interval '1 day');
SELECT is(
    pg_temp.invito_di('i1') || '|' || pg_temp.invito_di('i2'),
    'niente|cli:INVITO_PORTALE',
    '13) un secondo invito spegne il primo');

-- ⚠️ La credenziale degli inviti ha solo vesti spente: si accende per il reset.
UPDATE django.auth_user SET is_active = true WHERE id = pg_temp.u('inviti');
SELECT anagrafiche.fn_emetti_reset_password(pg_temp.u('inviti'), pg_temp.h('r7'), now() + interval '1 hour');
SELECT anagrafiche.fn_emetti_invito_veste(pg_temp.v('fo'), pg_temp.h('i3'), 'INVITO_PORTALE', now() + interval '1 day');
SELECT is(
    pg_temp.invito_di('i2') || '|' || pg_temp.invito_di('i3') || '|' || pg_temp.reset_di('r7'),
    'cli:INVITO_PORTALE|fo:INVITO_PORTALE|inviti',
    '14) due vesti e un reset della stessa credenziale: nessuno spegne l''altro');

SELECT is(
    pg_temp.reset_di('i2') || '|' || pg_temp.invito_di('r7') || '|' ||
    pg_temp.codice(format('SELECT anagrafiche.fn_conferma_reset_password(%L, ''altra'', NULL)', pg_temp.h('i2'))) || '|' ||
    (SELECT count(*) FROM anagrafiche.fn_invito_del_token(pg_temp.h('r7'), ARRAY['RESET_PASSWORD'])),
    'E_TOKEN|niente|E_TOKEN|0',
    '15) un invito non e'' un reset, e un reset non e'' un invito');

SELECT is(
    pg_temp.codice(pg_temp.invita(pg_temp.v('accesa'), 'i4')) || '|' || pg_temp.invito_di('i4'),
    'E_INVITO_PORTALE|niente',
    '16) una veste cliente gia'' accesa non si invita');

SELECT is(
    pg_temp.codice(pg_temp.invita((SELECT identita_id FROM _bersaglio), 'i5', 'INVITO_OPERATORE')),
    'E_INVITO_OPERATORE',
    '17) un operatore gia'' acceso non si invita');

SELECT dbops.fn_pgtap_imposta_veste((SELECT identita_id FROM _bersaglio), '{"attivo": false}'::jsonb);
SELECT anagrafiche.fn_emetti_invito_veste((SELECT identita_id FROM _bersaglio), pg_temp.h('i6'), 'INVITO_OPERATORE',
                                          now() + interval '1 day');
CREATE TEMP TABLE _a6 AS
SELECT a.identita_id FROM anagrafiche.fn_accetta_invito_veste(
           pg_temp.h('i6'), ARRAY['INVITO_OPERATORE'], ARRAY['OPERATORE']::config.ruolo_applicativo[], NULL) a;
SELECT is(
    (SELECT format('%s|%s', a.identita_id = b.identita_id, idg.attivo)
       FROM _a6 a, _bersaglio b JOIN anagrafiche.identita_digitali idg ON idg.id = b.identita_id),
    't|t',
    '18) un operatore spento si invita, e il link lo accende');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op)); END $ctx$;
SELECT is(
    pg_temp.codice(pg_temp.invita(pg_temp.v('fo'), 'i7')) || '|' ||
    pg_temp.codice(pg_temp.invita((SELECT identita_id FROM _bersaglio), 'i7', 'INVITO_OPERATORE')) || '|' ||
    pg_temp.codice(pg_temp.invita(pg_temp.v('accesa'), 'i7')),
    'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO|E_PERMESSO_NEGATO',
    '19) senza permesso non si invita, e il rifiuto non dice se la veste e'' accesa');

SELECT set_config('app.current_user_id', '', true);
SELECT is(
    pg_temp.codice(pg_temp.invita(pg_temp.v('fo'), 'i8')),
    'E_PERMESSO_NEGATO',
    '20) senza utente in sessione non si invita');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _sa)); END $ctx$;
SELECT is(
    pg_temp.codice(pg_temp.invita(999999999999, 'i9')),
    'E_VESTE_NON_TROVATA',
    '21) una veste assente: E_VESTE_NON_TROVATA');

SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.codice(x.istr), ',') || '|' || count(*)
       FROM (VALUES (pg_temp.invita(NULL, 'i10')),
                    (pg_temp.invita(pg_temp.v('cli'), 'i10', 'RESET_PASSWORD')),
                    (pg_temp.invita(pg_temp.v('cli'), 'i10', 'ISCRIZIONE')),
                    (pg_temp.invita(pg_temp.v('cli'), 'i10', ' ')),
                    (pg_temp.invita(pg_temp.v('cli'), 'i10', 'INVITO_PORTALE', 'now() - interval ''1 minute''')),
                    (pg_temp.invita(pg_temp.v('cli'), 'i10', 'INVITO_PORTALE', 'NULL'))) x(istr))
      || '|' || pg_temp.invito_di('i2'),
    'E_SCRIPT_CHIAMATA_NON_VALIDA|6|cli:INVITO_PORTALE',
    '22) argomenti mancanti, scadenza passata, tipi di altri flussi: rifiutati, e l''invito di prima resta');

SELECT is(
    (SELECT count(*)::text FROM anagrafiche.fn_invito_del_token(pg_temp.h('i2'), ARRAY['INVITO_OPERATORE'])) || '|' ||
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_invito_del_token(%L, NULL)', pg_temp.h('i2'))),
    '0|E_SCRIPT_CHIAMATA_NON_VALIDA',
    '23) la lettura dell''invito: i tipi sono quelli della porta, e sono obbligatori');

-- ============================================================
-- 24-25 La revoca
-- ============================================================
SELECT anagrafiche.fn_emetti_invito_veste(pg_temp.v('revoca'), pg_temp.h('i11'), 'INVITO_PORTALE', now() + interval '1 day');
CREATE TEMP TABLE _prima_revoca AS SELECT pg_temp.invito_di('i11') AS esito;
SELECT anagrafiche.fn_revoca_veste(pg_temp.v('revoca'));
SELECT is(
    (SELECT esito FROM _prima_revoca) || ' -> ' || pg_temp.invito_di('i11') || '|' ||
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_accetta_invito_veste(%L, ARRAY[''INVITO_PORTALE''], NULL, NULL)',
                          pg_temp.h('i11'))),
    'revoca:INVITO_PORTALE -> niente|E_TOKEN',
    '24) la revoca spegne l''invito pendente: il link non vale piu''');

SELECT anagrafiche.fn_emetti_invito_veste(pg_temp.v('revoca'), pg_temp.h('i12'), 'INVITO_PORTALE', now() + interval '1 day');
CREATE TEMP TABLE _a12 AS
SELECT a.identita_id FROM anagrafiche.fn_accetta_invito_veste(pg_temp.h('i12'), ARRAY['INVITO_PORTALE'],
                                                              ARRAY['CLIENTE']::config.ruolo_applicativo[], NULL) a;
SELECT is(
    (SELECT format('%s|%s|%s', a.identita_id = idg.id, idg.attivo, idg.revocata_at IS NULL)
       FROM _a12 a, anagrafiche.identita_digitali idg WHERE idg.id = pg_temp.v('revoca')),
    't|t|t',
    '25) il nuovo invito toglie la revoca, e il suo link accende la veste');

-- ============================================================
-- 26 L'ordine dei lucchetti
-- ============================================================
-- Due gesti insieme vogliono due sessioni, che un pgTAP non ha: qui si presidia
-- la forma da cui l'ordine dipende.
SELECT is(
    (SELECT string_agg(a.verbo, ', ' ORDER BY a.verbo)
       FROM (VALUES ('fn_accetta_invito_veste',    'FROM config\.fn_consuma_token\('),
                    ('fn_conferma_reset_password', 'FROM config\.fn_consuma_token\('),
                    ('fn_emetti_invito_veste',     'PERFORM config\.fn_spegni_token_pendenti\('),
                    ('fn_emetti_reset_password',   'PERFORM config\.fn_spegni_token_pendenti\('),
                    ('fn_revoca_veste',            'PERFORM config\.fn_spegni_token_pendenti\(')) a(verbo, token)
       LEFT JOIN pg_proc p ON p.proname = a.verbo AND p.pronamespace = 'anagrafiche'::regnamespace
       CROSS JOIN LATERAL (SELECT regexp_instr(p.prosrc, '^\s*FOR (NO KEY )?UPDATE', 1, 1, 0, 'n') AS chi,
                                  regexp_instr(p.prosrc, a.token)                                 AS token) pos
      WHERE (pos.chi BETWEEN 1 AND pos.token - 1) IS NOT TRUE),
    NULL,
    '26) ogni verbo prende prima il lucchetto di chi possiede il token, poi tocca il token');

SELECT * FROM finish();
ROLLBACK;
