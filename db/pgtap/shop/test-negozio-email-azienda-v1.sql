-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti e l'indirizzo di posta dell'azienda.
--   Senza un'email fra i contatti predefiniti dell'azienda il negozio non si
--   apre; a negozio aperto quell'email non si toglie; le mail che il negozio
--   manda da solo sono dell'azienda (ambito AZIENDA) e portano l'indirizzo a
--   cui il cliente risponde.
-- Oggetti: script.fn_contatto_predefinito_con_email, anagrafiche.fn_email_azienda,
--   anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email,
--   anagrafiche.trgfn_contatti_guard_email_azienda_negozio,
--   config.fn_email_guard_ambito_azienda, config.fn_email_ambito_bozza,
--   config.fn_email_bozza_crea, config.fn_email_bozza_conferma,
--   script.fn_scope_email_ambito_perimetro, config.email_outbox.rispondi_a,
--   config.email_log.rispondi_a.
-- ChangeSet: 00_schema/config/20261230-18; 20_code 20261230-19 … -27, -39.
-- Brief: brief-negozio-area-clienti §9 (R-17), §20, §21.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio, gia' aperto: l'azienda nasce con l'email
-- sul contatto predefinito del suo soggetto.
-- ⭐ I contatti dell'azienda li scrive un SUPER_ADMIN di fixture: l'operatore
--   che lavora in una sola azienda non li vede (rls_contatti_ef_whitelist).
-- ⭐ Il guard dei contatti e' differito: coi vincoli IMMEDIATE giudica a fine
--   istruzione, e il rifiuto si legge li'. Il caso 20 lo prova DEFERRED.
-- ⭐ Il segno di predefinito passa da un contatto all'altro in due scritture
--   della stessa istruzione (il vecchio lo perde da un trigger, prima che il
--   nuovo sia scritto): coi vincoli IMMEDIATE il guard giudicherebbe a meta'.
--   I casi 36 e 37 girano DEFERRED e chiudono con IMMEDIATE, come al COMMIT.
--
-- Elenco test (plan 39):
--   La forma
--    1) il guard dell'apertura: BEFORE, di riga, con la condizione, DEFINER
--    2) il guard dei contatti: constraint trigger differito, DEFINER
--    3) i sei CHECK di ambito e di «rispondi a», su bozza e registro
--    4) anagrafiche.fn_email_azienda DEFINER e STABLE; la porta dell'ambito INVOKER
--    5) i tre codici nuovi hanno la frase
--   L'indirizzo dell'azienda
--    6) l'azienda del negozio ha l'indirizzo: quello del predefinito del soggetto
--    7) un ruolo che non e' di un'azienda: NULL
--    8) senza ruolo: E_PARAMETRO_INVALIDO
--    9) il predefinito del ruolo senza email non nasconde quello del soggetto
--   10) il predefinito del ruolo con l'email vince su quello del soggetto
--   11) la sede comune senza soggetto: E_CONTATTI_SOGGETTO_OBBLIGATORIO
--   Il guard dei contatti, a negozio aperto
--   12) cambiare l'indirizzo passa
--   13) togliere l'email del ruolo passa: resta quella del soggetto
--   14) togliere anche quella del soggetto: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO
--   15) e l'email e' rimasta
--   16) il contatto del soggetto passato a un altro soggetto: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO
--   17) un soggetto che non e' un'azienda perde l'email senza rifiuti
--   18) cancellare il contatto del ruolo, senza email, passa
--   19) un contatto non predefinito con l'email non basta: rifiutato
--   20) DEFERRED: tolta e rimessa nella stessa transazione, passa
--   L'apertura
--   21) a negozio chiuso l'email si toglie
--   22) e il negozio non riapre: E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA
--   23) nemmeno su un'altra utility, alla nascita della riga
--   24) la riga che nasce col negozio chiuso passa
--   25) la bozza d'azienda non nasce: E_EMAIL_AZIENDA_SENZA_INDIRIZZO
--   26) rimessa l'email, il negozio riapre
--   La mail d'azienda
--   27) il processo la prepara: AZIENDA, senza reparto, con l'indirizzo dell'azienda
--   28) l'indirizzo non lo passa chi chiama: E_CAMPO_NON_AMMESSO
--   29) una persona con invia_email no: E_EMAIL_BOZZA_AMBITO_NON_AMMESSO
--   30) la regola dell'ambito, chiesta da sola: al processo AZIENDA, alla persona il rifiuto
--   31) senza azienda: E_VALIDAZIONE
--   31-bis) l'azienda che non c'e': E_EMAIL_AZIENDA_INESISTENTE
--   32) la vede l'operatore dell'azienda, non quello di un'altra
--   33) AZIENDA senza «rispondi a» e «rispondi a» fuori da AZIENDA: i CHECK
--   34) la conferma porta l'indirizzo sul registro
--   35) chi la vede e ha invia_email ne corregge l'oggetto, e non ne cambia l'ambito
--   Il guard dei contatti: il segno di predefinito e la cancellazione
--   36) il segno passato a un contatto che ha l'email passa
--   37) il segno passato a un contatto senza email: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO
--   38) cancellato il contatto che porta l'unica email: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO
--   39) la forma: i due guard mettono in fila le scritture col lucchetto sul soggetto
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(40);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
-- Un'altra azienda col suo operatore: la controprova di chi vede.
CREATE TEMP TABLE t_altra AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true);
GRANT SELECT ON t_altra TO PUBLIC;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio email');
GRANT SELECT ON t_mondo TO PUBLIC;

CREATE TEMP TABLE t_tecnico (auth_user_id integer);
GRANT SELECT ON t_tecnico TO PUBLIC;
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO t_tecnico
SELECT dbops.fn_pgtap_fixture_crea_utente_tecnico('invia_conferme_negozio', m.emittente_codice, NULL)
  FROM t_mondo m;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.processo() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_tecnico)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.super_admin() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM dbops.fn_pgtap_entra_come_super_admin('negozio-email'); END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- Il codice SQL di un'istruzione, 'ok' se passa: per i CHECK.
CREATE OR REPLACE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

-- L'indirizzo dell'azienda del negozio.
CREATE OR REPLACE FUNCTION pg_temp.indirizzo() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(anagrafiche.fn_email_azienda(m.emittente_soggetto_ruolo_id), '-') FROM t_mondo m
$$;

-- Una bozza di mail per l'azienda del negozio, da chi e' in sessione: l'istruzione.
CREATE OR REPLACE FUNCTION pg_temp.sql_bozza(p_ambito text, p_in_piu jsonb DEFAULT '{}') RETURNS text
LANGUAGE sql AS $$
    SELECT format($q$SELECT config.fn_email_bozza_crea(jsonb_build_object(
                        'ambito', %L, 'emittente_fiscale_id', %s,
                        'destinatario', 'cliente@example.test', 'oggetto', 'Negozio pgTAP',
                        'corpo_html', '<p>pgTAP</p>') || %L::jsonb)$q$, p_ambito, m.emittente_fiscale_id, p_in_piu)
      FROM t_mondo m
$$;

-- Apre o chiude il negozio dell'azienda: l'istruzione.
CREATE OR REPLACE FUNCTION pg_temp.sql_negozio(p_aperto boolean) RETURNS text
LANGUAGE sql AS $$
    SELECT format('UPDATE anagrafiche.emittenti_fiscali_utilities SET aperta_negozio = %L
                    WHERE emittente_soggetto_ruolo_id = %s AND utility_id = %s',
                  p_aperto, m.emittente_soggetto_ruolo_id, m.utility_id)
      FROM t_mondo m
$$;

SELECT pg_temp.super_admin();
CREATE TEMP TABLE t_az AS
SELECT sr.soggetto_id,
       (SELECT id FROM config.tipi_contatti WHERE codice_interno = 'PRINCIPALE') AS tipo_uno,
       (SELECT id FROM config.tipi_contatti WHERE codice_interno = 'REFERENTE')  AS tipo_altro,
       (SELECT e.utility_id FROM anagrafiche.emittenti_fiscali_utilities e
         WHERE e.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id AND e.utility_id <> m.utility_id
         ORDER BY e.utility_id LIMIT 1) AS altra_utility_id
  FROM t_mondo m JOIN anagrafiche.soggetti_ruoli sr ON sr.id = m.emittente_soggetto_ruolo_id;
GRANT SELECT ON t_az TO PUBLIC;

-- Il contatto predefinito del soggetto dell'azienda prende un nome e un indirizzo del test.
UPDATE anagrafiche.contatti SET nominativo = 'pgTAP az soggetto', email = 'soggetto-az@example.test'
 WHERE soggetto_id = (SELECT soggetto_id FROM t_az) AND soggetto_ruolo_id IS NULL AND is_default;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s', (t.tgtype & 2) = 2, (t.tgtype & 1) = 1, t.tgqual IS NOT NULL, p.prosecdef)
       FROM pg_trigger t JOIN pg_proc p ON p.oid = t.tgfoid
      WHERE t.tgrelid = 'anagrafiche.emittenti_fiscali_utilities'::regclass
        AND t.tgname = 'trg_emittenti_fiscali_utilities_a10_negozio_senza_email_iu'),
    't|t|t|t', '1) il guard dell''apertura: BEFORE, di riga, con la condizione, DEFINER');

SELECT is(
    (SELECT format('%s|%s|%s|%s', t.tgconstraint <> 0, t.tgdeferrable, t.tginitdeferred, p.prosecdef)
       FROM pg_trigger t JOIN pg_proc p ON p.oid = t.tgfoid
      WHERE t.tgrelid = 'anagrafiche.contatti'::regclass
        AND t.tgname = 'trg_contatti_def_guard_email_azienda_negozio_upd_dlt'),
    't|t|t|t', '2) il guard dei contatti: constraint trigger differito, DEFINER');

SELECT is(
    (SELECT count(*)::integer FROM pg_constraint c
      WHERE c.contype = 'c'
        AND (c.conrelid, c.conname) IN (
            ('config.email_outbox'::regclass, 'chk_email_outbox_ambito'),
            ('config.email_outbox'::regclass, 'chk_email_outbox_rispondi_a_non_vuoto'),
            ('config.email_outbox'::regclass, 'chk_email_outbox_azienda_rispondi_a'),
            ('config.email_log'::regclass,    'chk_email_log_ambito'),
            ('config.email_log'::regclass,    'chk_email_log_rispondi_a_non_vuoto'),
            ('config.email_log'::regclass,    'chk_email_log_azienda_rispondi_a'))),
    6, '3) i sei CHECK di ambito e di «rispondi a», su bozza e registro');

SELECT is(
    (SELECT string_agg(format('%s:%s:%s', p.proname, p.prosecdef, p.provolatile), ' ' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('anagrafiche.fn_email_azienda(bigint)'::regprocedure,
                      'config.fn_email_guard_ambito_azienda(integer, text, jsonb)'::regprocedure,
                      'script.fn_contatto_predefinito_con_email(uuid, bigint, bigint)'::regprocedure)),
    'fn_contatto_predefinito_con_email:f:s fn_email_azienda:t:s fn_email_guard_ambito_azienda:f:s',
    '4) l''indirizzo dell''azienda DEFINER; la sede comune e la porta dell''ambito INVOKER; tutte STABLE');

SELECT is(
    (SELECT count(*)::integer FROM config.messaggi_errore me
      WHERE me.lingua = 'it' AND btrim(me.messaggio) <> ''
        AND me.codice IN ('E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA', 'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO',
                          'E_EMAIL_AZIENDA_SENZA_INDIRIZZO')),
    3, '5) i tre codici nuovi hanno la frase');

-- ============================================================
-- L'indirizzo dell'azienda
-- ============================================================
SELECT pg_temp.operatore();
SELECT is(pg_temp.indirizzo(), 'soggetto-az@example.test',
          '6) l''azienda del negozio ha l''indirizzo: quello del predefinito del soggetto, anche per chi non vede i contatti');

SELECT is((SELECT anagrafiche.fn_email_azienda(m.cliente_soggetto_ruolo_id) FROM t_mondo m), NULL,
          '7) un ruolo che non e'' di un''azienda: NULL');

SELECT is(pg_temp.codice('SELECT anagrafiche.fn_email_azienda(NULL)'), 'E_PARAMETRO_INVALIDO',
          '8) senza ruolo: E_PARAMETRO_INVALIDO');

SELECT pg_temp.super_admin();
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
SELECT a.tipo_uno, a.soggetto_id, m.emittente_soggetto_ruolo_id, 'pgTAP az ruolo', NULL, true FROM t_mondo m, t_az a;

SELECT is(pg_temp.indirizzo(), 'soggetto-az@example.test',
          '9) il predefinito del ruolo senza email non nasconde quello del soggetto');

UPDATE anagrafiche.contatti SET email = 'ruolo-az@example.test'
 WHERE nominativo = 'pgTAP az ruolo' AND soggetto_id = (SELECT soggetto_id FROM t_az);

SELECT is(pg_temp.indirizzo(), 'ruolo-az@example.test',
          '10) il predefinito del ruolo con l''email vince su quello del soggetto');

SELECT is(pg_temp.codice('SELECT * FROM script.fn_contatto_predefinito_con_email(NULL, NULL, NULL)'),
          'E_CONTATTI_SOGGETTO_OBBLIGATORIO', '11) la sede comune senza soggetto: E_CONTATTI_SOGGETTO_OBBLIGATORIO');

-- ============================================================
-- Il guard dei contatti, a negozio aperto
-- ============================================================
SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = 'nuovo-az@example.test'
                             WHERE nominativo = 'pgTAP az ruolo' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az)))
    || '|' || pg_temp.indirizzo(),
    'ok|nuovo-az@example.test', '12) cambiare l''indirizzo passa');

SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = NULL
                             WHERE nominativo = 'pgTAP az ruolo' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az)))
    || '|' || pg_temp.indirizzo(),
    'ok|soggetto-az@example.test', '13) togliere l''email del ruolo passa: resta quella del soggetto');

SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = NULL
                             WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az))),
    'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO',
    '14) togliere anche quella del soggetto: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO');

SELECT is(pg_temp.indirizzo(), 'soggetto-az@example.test', '15) e l''email e'' rimasta');

-- Col tipo cambiato nella stessa istruzione: il soggetto che lo riceve ha gia' un contatto di
-- quel tipo, e a rifiutare sarebbe l'unicita' del tipo (uq_contatti_soggetto_tipo), non il guard.
SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET soggetto_id = %L, tipo_contatto_id = %s
                             WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = %L$$,
                          (SELECT cliente_soggetto_id FROM t_mondo), (SELECT tipo_altro FROM t_az),
                          (SELECT soggetto_id FROM t_az))),
    'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO',
    '16) il contatto del soggetto passato a un altro soggetto: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO');

SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = NULL WHERE soggetto_id = %L AND email IS NOT NULL$$,
                          (SELECT cliente_soggetto_id FROM t_mondo))),
    'ok', '17) un soggetto che non e'' un''azienda perde l''email senza rifiuti');

SELECT is(
    pg_temp.codice(format($$DELETE FROM anagrafiche.contatti
                             WHERE nominativo = 'pgTAP az ruolo' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az)))
    || '|' || pg_temp.indirizzo(),
    'ok|soggetto-az@example.test', '18) cancellare il contatto del ruolo, senza email, passa');

INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, nominativo, email, is_default)
SELECT a.tipo_altro, a.soggetto_id, 'pgTAP az non predefinito', 'altro-az@example.test', false FROM t_az a;

SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = NULL
                             WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az))),
    'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO',
    '19) un contatto non predefinito con l''email non basta: rifiutato');

-- DEFERRED: il giudizio e' a fine transazione, sullo stato finale.
CREATE TEMP TABLE t_differito (esito text);
GRANT SELECT, INSERT ON t_differito TO PUBLIC;
SET CONSTRAINTS ALL DEFERRED;
UPDATE anagrafiche.contatti SET email = NULL
 WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = (SELECT soggetto_id FROM t_az);
UPDATE anagrafiche.contatti SET email = 'soggetto-az@example.test'
 WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = (SELECT soggetto_id FROM t_az);
INSERT INTO t_differito SELECT pg_temp.codice('SET CONSTRAINTS ALL IMMEDIATE');
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is((SELECT esito FROM t_differito) || '|' || pg_temp.indirizzo(), 'ok|soggetto-az@example.test',
          '20) DEFERRED: tolta e rimessa nella stessa transazione, passa');

-- ============================================================
-- L'apertura
-- ============================================================
SELECT pg_temp.operatore();
DO $fx$ BEGIN EXECUTE pg_temp.sql_negozio(false); END $fx$;

SELECT pg_temp.super_admin();
SELECT is(
    pg_temp.codice(format($$UPDATE anagrafiche.contatti SET email = NULL
                             WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = %L$$, (SELECT soggetto_id FROM t_az)))
    || '|' || pg_temp.indirizzo(),
    'ok|-', '21) a negozio chiuso l''email si toglie');

SELECT pg_temp.operatore();
SELECT is(pg_temp.codice(pg_temp.sql_negozio(true)), 'E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA',
          '22) e il negozio non riapre: E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA');

-- La riga di un'altra utility dell'azienda si toglie, per farla rinascere.
DELETE FROM anagrafiche.emittenti_fiscali_utilities
 WHERE emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
   AND utility_id = (SELECT altra_utility_id FROM t_az);

SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.emittenti_fiscali_utilities
                               (emittente_soggetto_ruolo_id, utility_id, aperta_negozio) VALUES (%s, %s, true)',
                          (SELECT emittente_soggetto_ruolo_id FROM t_mondo), (SELECT altra_utility_id FROM t_az))),
    'E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA', '23) nemmeno su un''altra utility, alla nascita della riga');

SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.emittenti_fiscali_utilities
                               (emittente_soggetto_ruolo_id, utility_id, aperta_negozio) VALUES (%s, %s, false)',
                          (SELECT emittente_soggetto_ruolo_id FROM t_mondo), (SELECT altra_utility_id FROM t_az))),
    'ok', '24) la riga che nasce col negozio chiuso passa');

SELECT pg_temp.processo();
SELECT is(pg_temp.codice(pg_temp.sql_bozza('AZIENDA')), 'E_EMAIL_AZIENDA_SENZA_INDIRIZZO',
          '25) la bozza d''azienda non nasce: E_EMAIL_AZIENDA_SENZA_INDIRIZZO');

SELECT pg_temp.super_admin();
UPDATE anagrafiche.contatti SET email = 'soggetto-az@example.test'
 WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = (SELECT soggetto_id FROM t_az);

SELECT pg_temp.operatore();
CREATE TEMP TABLE t_riapre AS SELECT pg_temp.codice(pg_temp.sql_negozio(true)) AS esito;
SELECT is(
    (SELECT esito FROM t_riapre) || '|'
    || (SELECT e.aperta_negozio::text FROM anagrafiche.emittenti_fiscali_utilities e, t_mondo m
         WHERE e.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id AND e.utility_id = m.utility_id),
    'ok|true', '26) rimessa l''email, il negozio riapre');

-- ============================================================
-- La mail d'azienda
-- ============================================================
SELECT pg_temp.processo();
CREATE TEMP TABLE t_bozza (giro integer PRIMARY KEY, email_id bigint);
GRANT SELECT ON t_bozza TO PUBLIC;
DO $fx$
DECLARE
    v_id bigint;
BEGIN
    EXECUTE pg_temp.sql_bozza('AZIENDA') INTO v_id;
    INSERT INTO t_bozza VALUES (1, v_id);
    EXECUTE pg_temp.sql_bozza('AZIENDA') INTO v_id;
    INSERT INTO t_bozza VALUES (2, v_id);
END
$fx$;

SELECT is(
    (SELECT format('%s|%s|%s|%s', o.stato, o.ambito, o.unita_organizzativa_id IS NULL, o.rispondi_a)
       FROM config.email_outbox o WHERE o.id = (SELECT email_id FROM t_bozza WHERE giro = 1)),
    'DRAFT|AZIENDA|t|soggetto-az@example.test',
    '27) il processo la prepara: AZIENDA, senza reparto, con l''indirizzo dell''azienda');

SELECT is(pg_temp.codice(pg_temp.sql_bozza('AZIENDA', '{"rispondi_a": "intruso@example.test"}')),
          'E_CAMPO_NON_AMMESSO', '28) l''indirizzo non lo passa chi chiama: E_CAMPO_NON_AMMESSO');

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'invia_email');
END $fx$;
SELECT is(pg_temp.codice(pg_temp.sql_bozza('AZIENDA')), 'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO',
          '29) una persona con invia_email no: E_EMAIL_BOZZA_AMBITO_NON_AMMESSO');

CREATE TEMP TABLE t_regola (chi text, esito text);
GRANT SELECT, INSERT ON t_regola TO PUBLIC;
INSERT INTO t_regola
SELECT 'persona', pg_temp.codice(format($$SELECT * FROM config.fn_email_ambito_bozza(%s, 'AZIENDA', 'pgtap')$$,
                                        (SELECT operatore_auth_user_id FROM t_mondo)));
SELECT pg_temp.processo();
INSERT INTO t_regola
SELECT 'processo', format('%s|%s', a.ambito, a.unita_organizzativa_id IS NULL)
  FROM t_tecnico t, LATERAL config.fn_email_ambito_bozza(t.auth_user_id, 'AZIENDA', 'pgtap') a;

SELECT is((SELECT string_agg(chi || '=' || esito, ' ' ORDER BY chi) FROM t_regola),
          'persona=E_EMAIL_BOZZA_AMBITO_NON_AMMESSO processo=AZIENDA|t',
          '30) la regola dell''ambito, chiesta da sola: al processo AZIENDA senza reparto, alla persona il rifiuto');

SELECT is(
    pg_temp.codice($q$SELECT config.fn_email_bozza_crea(jsonb_build_object(
                        'ambito', 'AZIENDA', 'destinatario', 'cliente@example.test', 'oggetto', 'Negozio pgTAP',
                        'corpo_html', '<p>pgTAP</p>'))$q$),
    'E_VALIDAZIONE', '31) senza azienda: E_VALIDAZIONE');

SELECT is(pg_temp.codice(pg_temp.sql_bozza('AZIENDA', '{"emittente_fiscale_id": -1}')),
          'E_EMAIL_AZIENDA_INESISTENTE',
          '31-bis) l''azienda che non c''e'': E_EMAIL_AZIENDA_INESISTENTE');

CREATE TEMP TABLE t_vede (chi text, n integer);
GRANT SELECT, INSERT ON t_vede TO PUBLIC;
SELECT pg_temp.operatore();
INSERT INTO t_vede SELECT 'sua', count(*) FROM config.email_outbox o WHERE o.id IN (SELECT email_id FROM t_bozza);
SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altra));
INSERT INTO t_vede SELECT 'altra', count(*) FROM config.email_outbox o WHERE o.id IN (SELECT email_id FROM t_bozza);

SELECT is((SELECT string_agg(chi || '=' || n, ' ' ORDER BY chi) FROM t_vede), 'altra=0 sua=2',
          '32) la vede l''operatore dell''azienda, non quello di un''altra');

SELECT pg_temp.processo();
SELECT is(
    ARRAY[
        (SELECT pg_temp.sqlstate(format('UPDATE config.email_outbox SET rispondi_a = NULL WHERE id = %s',
                                        (SELECT email_id FROM t_bozza WHERE giro = 2)))),
        (SELECT pg_temp.sqlstate(format($$UPDATE config.email_outbox SET rispondi_a = '  ' WHERE id = %s$$,
                                        (SELECT email_id FROM t_bozza WHERE giro = 2)))),
        (SELECT pg_temp.sqlstate(format($$UPDATE config.email_outbox SET ambito = 'OPERATORE' WHERE id = %s$$,
                                        (SELECT email_id FROM t_bozza WHERE giro = 2))))],
    ARRAY['23514', '23514', '23514'],
    '33) AZIENDA senza «rispondi a», «rispondi a» vuoto e «rispondi a» fuori da AZIENDA: i CHECK');

DO $fx$ BEGIN
    PERFORM config.fn_email_bozza_conferma((SELECT email_id FROM t_bozza WHERE giro = 1));
END $fx$;

SELECT pg_temp.operatore();
SELECT is(
    (SELECT format('%s|%s', l.ambito, l.rispondi_a)
       FROM config.email_log l WHERE l.email_outbox_id = (SELECT email_id FROM t_bozza WHERE giro = 1)),
    'AZIENDA|soggetto-az@example.test', '34) la conferma porta l''indirizzo sul registro');

-- Chi vede la bozza d'azienda e ha invia_email la corregge; l'ambito lo cambia solo l'autore, che
-- e' il processo: una bozza d'azienda non cambia ambito.
CREATE TEMP TABLE t_corregge (passo integer, esito text);
GRANT SELECT, INSERT ON t_corregge TO PUBLIC;
INSERT INTO t_corregge
SELECT 1, pg_temp.codice(format($$SELECT config.fn_email_bozza_modifica(%s, '{"oggetto": "Negozio pgTAP, corretto"}')$$,
                                (SELECT email_id FROM t_bozza WHERE giro = 2)));
INSERT INTO t_corregge
SELECT 2, pg_temp.codice(format($$SELECT config.fn_email_bozza_modifica(%s, '{"ambito": "OPERATORE"}')$$,
                                (SELECT email_id FROM t_bozza WHERE giro = 2)));

SELECT is(
    (SELECT string_agg(c.esito, ' ' ORDER BY c.passo) FROM t_corregge c) || '|'
    || (SELECT format('%s|%s', o.oggetto, o.ambito)
          FROM config.email_outbox o WHERE o.id = (SELECT email_id FROM t_bozza WHERE giro = 2)),
    'ok E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE|Negozio pgTAP, corretto|AZIENDA',
    '35) chi la vede e ha invia_email ne corregge l''oggetto, e non ne cambia l''ambito');

-- ============================================================
-- Il guard dei contatti: il segno di predefinito e la cancellazione
-- Qui il soggetto dell'azienda ha due contatti: «pgTAP az soggetto», predefinito, e «pgTAP az non
-- predefinito», tutti e due con l'email. Il negozio e' aperto.
-- ============================================================
SELECT pg_temp.super_admin();

-- Il segno si passa marcando l'altro contatto. DEFERRED, chiuso da IMMEDIATE nella stessa
-- istruzione di prova: se il guard rifiuta, la scrittura si ritira con lei.
CREATE OR REPLACE FUNCTION pg_temp.sql_segno(p_nominativo text) RETURNS text
LANGUAGE sql AS $$
    SELECT format($q$SET CONSTRAINTS ALL DEFERRED;
                     UPDATE anagrafiche.contatti SET is_default = true WHERE nominativo = %L AND soggetto_id = %L;
                     SET CONSTRAINTS ALL IMMEDIATE$q$, p_nominativo, a.soggetto_id)
      FROM t_az a
$$;

CREATE TEMP TABLE t_segno (passo integer, esito text);
GRANT SELECT, INSERT ON t_segno TO PUBLIC;
INSERT INTO t_segno SELECT 1, pg_temp.codice(pg_temp.sql_segno('pgTAP az non predefinito'));
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is((SELECT esito FROM t_segno WHERE passo = 1) || '|' || pg_temp.indirizzo(),
          'ok|altro-az@example.test', '36) il segno passato a un contatto che ha l''email passa');

-- Chi non e' predefinito perde l'email senza rifiuti; riprendersi il segno senza email no.
UPDATE anagrafiche.contatti SET email = NULL
 WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = (SELECT soggetto_id FROM t_az);

INSERT INTO t_segno SELECT 2, pg_temp.codice(pg_temp.sql_segno('pgTAP az soggetto'));
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is((SELECT esito FROM t_segno WHERE passo = 2) || '|' || pg_temp.indirizzo(),
          'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO|altro-az@example.test',
          '37) il segno passato a un contatto senza email: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO');

-- La cancellazione. Il predefinito si cancella quando e' l'ultimo del suo contesto e il soggetto ha
-- contatti altrove: resta solo lui nel contesto del soggetto, e nasce un contatto del ruolo, senza email.
DELETE FROM anagrafiche.contatti
 WHERE nominativo = 'pgTAP az soggetto' AND soggetto_id = (SELECT soggetto_id FROM t_az);
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
SELECT a.tipo_uno, a.soggetto_id, m.emittente_soggetto_ruolo_id, 'pgTAP az ruolo due', NULL, true FROM t_mondo m, t_az a;

SELECT is(
    pg_temp.codice(format($$DELETE FROM anagrafiche.contatti
                             WHERE nominativo = 'pgTAP az non predefinito' AND soggetto_id = %L$$,
                          (SELECT soggetto_id FROM t_az)))
    || '|' || pg_temp.indirizzo(),
    'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO|altro-az@example.test',
    '38) cancellato il contatto che porta l''unica email: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO');

-- La forma. Due transazioni insieme (una accende il negozio, l'altra toglie l'email) si vedono solo
-- se si mettono in fila sulla stessa riga: il lucchetto sul soggetto dell'azienda, in tutti e due i
-- guard. Qui non c'e' una seconda sessione: si asserisce che il lucchetto e' nel corpo.
SELECT is(
    (SELECT count(*)::integer
       FROM pg_proc p
      WHERE p.oid IN ('anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email()'::regprocedure,
                      'anagrafiche.trgfn_contatti_guard_email_azienda_negozio()'::regprocedure)
        AND p.prosrc ~ 'FOR NO KEY UPDATE'),
    2,
    '39) la forma: i due guard mettono in fila le scritture col lucchetto sul soggetto');

SELECT * FROM finish();
ROLLBACK;
