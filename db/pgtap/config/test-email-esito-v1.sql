-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: l'esito di una mail d'azienda — chi lo scrive, che cosa lascia sulla
--   bozza e nella storia dei documenti allegati.
--   config.fn_email_chiudi_esito, config.fn_email_esito_propaga,
--   config.fn_email_log_scrivi_esito, config.fn_chiudi_email_sistema.
-- ChangeSet: 20261219-52, -53 (con -56 per la conferma)
-- Brief: brief-db-email-documenti-stampati lotto G (T8, T8-bis, T6-bis, T12)
--
-- Elenco test (plan 26):
--   1) forma: la porta e' INVOKER, la propagazione DEFINER, nessuna a PUBLIC
--   2) catalogo: E_EMAIL_LOG_DI_SISTEMA
--   3) ⭐ T12: un operatore senza invia_email non chiude un esito
--   4) ⭐ T12: il processo d'invio, senza l'azione, lo chiude
--   5) ⭐ T8: dopo un fallimento con tentativi residui la bozza resta in invio
--   6) ⭐ T8: … e sul documento non c'e' nessun evento
--   7) ⭐ T12: nel mezzo l'operatore non conferma di nuovo: riprova il processo
--   8) una riga fallita a tentativi finiti non cambia piu' esito
--   9) ⭐ T8: a tentativi finiti la bozza torna all'operatore
--  10) ⭐ T8: … e il documento ha UN evento KO, col testo dell'errore
--  11) ⭐ T6-bis: il nuovo invio e' una riga nuova, e quella fallita tiene i suoi allegati
--  12) chi ha confermato chiude l'esito del suo invio
--  13) ⭐ T8: partita: bozza SENT legata alla riga nuova, con la data
--  14) ⭐ T8: … e il documento ha i due eventi, KO poi OK
--  15) la propagazione si puo' rieseguire
--  16) … e non scrive un secondo evento
--  17) l'evento porta la riga del registro, l'autore della mail e il destinatario
--  18) l'esito «simulata» si scrive
--  19) ⭐ T8: simulata: bozza SIMULATA, senza data d'invio
--  20) ⭐ T8: … e sul documento un evento WARN, con «simulata» nel dettaglio
--  21) uno stato che non e' un esito: la frase delle due porte
--  22) la riga che non c'e': E_EMAIL_LOG_NOT_FOUND
--  23) ⭐ T8-bis: la porta di sistema rifiuta una mail d'azienda
--  24) una mail senza stampe allegate si chiude
--  25) … la bozza e' SENT, e nessun documento riceve un evento
--  26) ⭐ T8-bis: la porta delle aziende rifiuta una mail di sistema
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un'azienda con l'identita' tecnica del processo
--    send_pending_emails, una persona con l'azione invia_email, un collega
--    senza, un super admin, un preventivo con la sua stampa. Le mail nascono dai
--    verbi (bozza dal documento, conferma), non da INSERT.
--  - ⚠️ Il processo d'invio non vede le bozze: cio' che resta sulla bozza si
--    legge tornando nei panni dell'operatore.
--  - ⚠️ La propagazione e' SECURITY DEFINER e conta sul fatto che il proprietario
--    delle tabelle non e' sotto la row level security. Una prova da proprietario
--    con le policy FORZATE la ferma (casi 9, 13, 19, 25): li' il rosso e' della
--    prova, non del verbo.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo PRIMA del contesto: l'azienda nasce con l'identita' tecnica del
-- processo d'invio come suo operatore.
CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_processo_codice => 'send_pending_emails') m;

CREATE TEMP TABLE _op (lato text PRIMARY KEY, auth_user_id integer) ON COMMIT DROP;
INSERT INTO _op SELECT 'JOB', auth_user_id FROM _az;
INSERT INTO _op SELECT 'A', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email esito A');
INSERT INTO _op SELECT 'SENZA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email esito senza azione');
INSERT INTO _op SELECT 'SA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email esito super admin', true);

SELECT dbops.fn_pgtap_sposta_scope_operatore(o.auth_user_id, (SELECT emittente_fiscale_id FROM _az))
  FROM _op o WHERE o.lato IN ('A', 'SENZA');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _op WHERE lato = 'A'), 'invia_email');

-- ⚠️ La fixture deve dare un processo SENZA l'azione e CON l'identita', o i casi
--   3 e 4 non distinguono le due porte.
DO $fx$
DECLARE v_job integer := (SELECT auth_user_id FROM _op WHERE lato = 'JOB');
BEGIN
  IF script.fn_scope_identita_processo(v_job, 'send_pending_emails') IS NOT TRUE THEN
    RAISE EXCEPTION 'fixture: l''operatore tecnico non e'' l''identita'' viva di send_pending_emails';
  END IF;
  IF config.fn_resolve_email_account(NULL) IS NULL THEN
    RAISE EXCEPTION 'fixture: nessun account di posta acceso da cui spedire';
  END IF;
END $fx$;

CREATE FUNCTION pg_temp.sono(p_lato text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op WHERE lato = p_lato));
END $f$;

SELECT pg_temp.sono('A');

CREATE TEMP TABLE _prev ON COMMIT DROP AS
SELECT p.preventivo_uid, p.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_preventivo('email esito', 'DRAFT') p;

CREATE TEMP TABLE _stampa ON COMMIT DROP AS
SELECT s.documento_generato_id, s.file_id
  FROM dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL, (SELECT preventivo_uid FROM _prev),
         (SELECT emittente_fiscale_id FROM _az)) s;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;
CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

CREATE FUNCTION pg_temp.doc() RETURNS bigint
LANGUAGE sql AS $f$ SELECT documento_generato_id FROM _stampa $f$;

-- Una mail dal documento, confermata: la bozza e la sua riga di registro.
CREATE FUNCTION pg_temp.mail(p_nome text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE v_bozza bigint; v_log bigint;
BEGIN
  v_bozza := config.fn_email_bozza_da_documento(pg_temp.doc(), 'OPERATORE', 'pgtap ' || p_nome, '<p>pgtap</p>');
  PERFORM config.fn_email_bozza_modifica(v_bozza, '{"destinatario":"esito.pgtap@example.invalid"}'::jsonb);
  v_log := config.fn_email_bozza_conferma(v_bozza);
  INSERT INTO _id VALUES ('B_' || p_nome, v_bozza), ('L_' || p_nome, v_log);
  RETURN v_log;
END $f$;

-- La chiamata dell'esito, come testo.
CREATE FUNCTION pg_temp.chiudi(p_log text, p_stato text, p_errore text DEFAULT NULL) RETURNS text
LANGUAGE sql AS $f$
  SELECT format($q$SELECT config.fn_email_chiudi_esito(%s, %L, %L, %s)$q$,
                pg_temp.i(p_log), p_stato, p_errore,
                CASE WHEN p_stato = 'SENT' THEN 'now()' ELSE 'NULL' END)
$f$;

-- Gli eventi «inviato per email» del documento, in ordine.
CREATE FUNCTION pg_temp.eventi() RETURNS text
LANGUAGE sql AS $f$
  SELECT COALESCE(string_agg(e.esito, ',' ORDER BY e.id), '')
    FROM documenti.documenti_generati_eventi e
   WHERE e.documento_generato_id = pg_temp.doc()
     AND e.evento_tipo = 'INVIATO_EMAIL'
$f$;

CREATE FUNCTION pg_temp.bozza(p_nome text) RETURNS text
LANGUAGE sql AS $f$
  SELECT concat_ws('|', o.stato, o.email_log_id, COALESCE(o.inviato_at IS NOT NULL, false))
    FROM config.email_outbox o WHERE o.id = pg_temp.i(p_nome)
$f$;

SELECT pg_temp.mail('M1');

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- ============================================================
-- 1..2. Forma e catalogo
-- ============================================================
SELECT is(
  (SELECT string_agg(p.proname || ':' || p.prosecdef::text || ':'
                     || has_function_privilege('public', p.oid, 'EXECUTE')::text,
                     ' ' ORDER BY p.proname)
     FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'config'
      AND p.proname IN ('fn_email_chiudi_esito', 'fn_email_esito_propaga', 'fn_email_log_scrivi_esito')),
  'fn_email_chiudi_esito:false:false fn_email_esito_propaga:true:false fn_email_log_scrivi_esito:false:false',
  '1) la porta dell''esito e la scrittura comune sono INVOKER, la propagazione DEFINER; nessuna a PUBLIC');

SELECT is(
  (SELECT c.classe::text FROM config.codici_errore c
    WHERE c.codice = 'E_EMAIL_LOG_DI_SISTEMA' AND c.obsoleto_dal IS NULL),
  'TECNICO',
  '2) E_EMAIL_LOG_DI_SISTEMA e'' a catalogo, TECNICO');

-- ============================================================
-- 3..7. Chi chiude, e il fallimento che il processo ritentera'
-- ============================================================
SELECT pg_temp.sono('SENZA');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M1', 'SENT')),
  'E_PERMESSO_NEGATO',
  '3) T12: un operatore senza l''azione invia_email non chiude un esito');

SELECT pg_temp.sono('JOB');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M1', 'FAILED', 'pgtap: smtp non risponde')),
  NULL,
  '4) T12: il processo d''invio chiude l''esito senza avere l''azione: gli basta la sua identita''');

SELECT pg_temp.sono('A');

SELECT is(
  (SELECT concat_ws('|', pg_temp.bozza('B_M1') = 'READY|' || pg_temp.i('L_M1') || '|f',
                    l.stato, l.tentativi, l.tentativi < l.max_tentativi)
     FROM config.email_log l WHERE l.id = pg_temp.i('L_M1')),
  't|FAILED|1|t',
  '5) T8: fallita con tentativi residui: la riga lo dice, e la bozza resta in invio');

SELECT is(
  pg_temp.eventi(),
  '',
  '6) T8: un fallimento che il processo ritentera'' non scrive niente sul documento');

SELECT is(
  dbops.fn_pgtap_codice_errore(format($q$SELECT config.fn_email_bozza_conferma(%s)$q$, pg_temp.i('B_M1'))),
  'E_EMAIL_NON_BOZZA',
  '7) T12: nel mezzo l''operatore non conferma di nuovo: la mail non parte due volte');

-- ============================================================
-- 8..10. I tentativi finiscono
-- ============================================================
SELECT pg_temp.sono('JOB');

-- Il processo ritenta fino al massimo della riga.
DO $ritenta$
DECLARE v_log bigint := pg_temp.i('L_M1'); v_n integer;
BEGIN
  SELECT l.max_tentativi - l.tentativi INTO v_n FROM config.email_log l WHERE l.id = v_log;
  IF v_n IS NULL OR v_n < 1 THEN
    RAISE EXCEPTION 'fixture: il processo non vede la riga, o non ha tentativi residui (%)', v_n;
  END IF;
  FOR n IN 1 .. v_n LOOP
    PERFORM config.fn_email_chiudi_esito(v_log, 'FAILED', 'pgtap: casella inesistente');
  END LOOP;
END $ritenta$;

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M1', 'SENT')),
  'E_EMAIL_LOG_ESITO_CHIUSO',
  '8) una riga fallita a tentativi finiti ha un esito finale: non diventa «partita»');

SELECT pg_temp.sono('A');

SELECT is(
  pg_temp.bozza('B_M1'),
  'DRAFT|' || pg_temp.i('L_M1') || '|f',
  '9) T8: a tentativi finiti la bozza torna DRAFT, all''operatore');

SELECT is(
  (SELECT string_agg(concat_ws('|', e.esito, e.messaggio, e.detail ->> 'stato', e.detail ->> 'simulata'), ' ')
     FROM documenti.documenti_generati_eventi e
    WHERE e.documento_generato_id = pg_temp.doc() AND e.evento_tipo = 'INVIATO_EMAIL'),
  'KO|pgtap: casella inesistente|FAILED|false',
  '10) T8: il documento ha UN evento KO, col testo dell''ultimo errore');

-- ============================================================
-- 11..17. Il nuovo invio, che riesce
-- ============================================================
INSERT INTO _id SELECT 'L_M1BIS', config.fn_email_bozza_conferma(pg_temp.i('B_M1'));

SELECT is(
  (SELECT concat_ws('|', pg_temp.i('L_M1BIS') <> pg_temp.i('L_M1'),
            (SELECT count(*) FROM config.email_allegato a WHERE a.email_log_id = pg_temp.i('L_M1')),
            (SELECT count(*) FROM config.email_allegato a WHERE a.email_log_id = pg_temp.i('L_M1BIS')),
            (SELECT count(*) FROM config.email_allegato a
              WHERE a.email_outbox_id = pg_temp.i('B_M1') AND a.email_log_id IS NULL))),
  't|1|1|1',
  '11) T6-bis: il nuovo invio e'' una riga nuova coi suoi allegati; quella fallita tiene i suoi, la bozza i suoi');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M1BIS', 'SENT')),
  NULL,
  '12) chi ha confermato chiude l''esito del suo invio');

SELECT is(
  pg_temp.bozza('B_M1'),
  'SENT|' || pg_temp.i('L_M1BIS') || '|t',
  '13) T8: partita: la bozza e'' SENT, legata alla riga nuova, con la data d''invio');

SELECT is(
  pg_temp.eventi(),
  'KO,OK',
  '14) T8: sul documento restano i due esiti finali, KO poi OK');

SELECT is(
  (SELECT concat_ws('|', dbops.fn_pgtap_codice_errore(format(
              $q$SELECT config.fn_email_esito_propaga(%s)$q$, pg_temp.i('L_M1BIS'))) IS NULL,
            dbops.fn_pgtap_codice_errore(format(
              $q$SELECT config.fn_email_esito_propaga(%s)$q$, pg_temp.i('L_M1'))) IS NULL)),
  't|t',
  '15) la propagazione si puo'' rieseguire');

SELECT is(
  pg_temp.eventi(),
  'KO,OK',
  '16) … e non scrive un secondo evento: uno per documento e per riga di registro');

SELECT is(
  (SELECT string_agg(concat_ws('|', (e.detail ->> 'email_log_id')::bigint = pg_temp.i('L_M1BIS'),
                               e.user_id = (SELECT auth_user_id FROM _op WHERE lato = 'A'),
                               e.detail ->> 'destinatario', e.messaggio IS NULL), ' ')
     FROM documenti.documenti_generati_eventi e
    WHERE e.documento_generato_id = pg_temp.doc()
      AND e.evento_tipo = 'INVIATO_EMAIL' AND e.esito = 'OK'),
  't|t|esito.pgtap@example.invalid|t',
  '17) l''evento porta la riga del registro, l''autore della mail e il destinatario');

-- ============================================================
-- 18..20. Simulata
-- ============================================================
SELECT pg_temp.mail('M2');

SELECT is(
  (SELECT concat_ws('|', dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M2', 'SIMULATA')) IS NULL)),
  't',
  '18) l''esito «simulata» si scrive');

SELECT is(
  pg_temp.bozza('B_M2'),
  'SIMULATA|' || pg_temp.i('L_M2') || '|f',
  '19) T8: simulata: la bozza e'' SIMULATA, senza una data d''invio');

SELECT is(
  (SELECT string_agg(concat_ws('|', e.esito, e.detail ->> 'simulata', e.messaggio IS NULL), ' ')
     FROM documenti.documenti_generati_eventi e
    WHERE e.documento_generato_id = pg_temp.doc()
      AND e.evento_tipo = 'INVIATO_EMAIL'
      AND (e.detail ->> 'email_log_id')::bigint = pg_temp.i('L_M2')),
  'WARN|true|t',
  '20) T8: sul documento un evento WARN, con «simulata» nel dettaglio: la traccia resta, senza dire che e'' partita');

-- ============================================================
-- 21..26. I rifiuti, le due porte, la mail senza stampe
-- ============================================================
SELECT pg_temp.mail('M3');

SELECT throws_like(
  pg_temp.chiudi('L_M3', 'PENDING'),
  'Validazione fallita: stato ammesso solo fra SENT, FAILED, RETRY e SIMULATA',
  '21) PENDING non e'' un esito: la stessa frase della porta di sistema');

SELECT is(
  dbops.fn_pgtap_codice_errore($q$SELECT config.fn_email_chiudi_esito(-1, 'SENT')$q$),
  'E_EMAIL_LOG_NOT_FOUND',
  '22) la riga che non c''e'', o che chi chiama non vede: E_EMAIL_LOG_NOT_FOUND');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_chiudi_email_sistema(%s, 'SENT')$q$, pg_temp.i('L_M3'))),
  'E_EMAIL_LOG_NON_DI_SISTEMA',
  '23) T8-bis: la porta di sistema rifiuta ancora una mail d''azienda');

-- Una mail senza stampe: la bozza a mano, confermata e chiusa.
INSERT INTO _id SELECT 'B_M4', config.fn_email_bozza_crea(jsonb_build_object(
    'ambito', 'OPERATORE',
    'emittente_fiscale_id', (SELECT emittente_fiscale_id FROM _az),
    'destinatario', 'libera.pgtap@example.invalid',
    'oggetto', 'pgtap senza stampe', 'corpo_html', '<p/>'));
INSERT INTO _id SELECT 'L_M4', config.fn_email_bozza_conferma(pg_temp.i('B_M4'));
INSERT INTO _id SELECT 'N_EVENTI', count(*) FROM documenti.documenti_generati_eventi;

SELECT is(
  (SELECT concat_ws('|', dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_M4', 'SENT')) IS NULL,
            (SELECT count(*) FROM documenti.documenti_generati_eventi) = pg_temp.i('N_EVENTI'))),
  't|t',
  '24) una mail senza stampe allegate si chiude');

SELECT is(
  (SELECT concat_ws('|', pg_temp.bozza('B_M4') = 'SENT|' || pg_temp.i('L_M4') || '|t',
            (SELECT count(*) FROM documenti.documenti_generati_eventi) = pg_temp.i('N_EVENTI'))),
  't|t',
  '25) … la bozza e'' SENT, e nessun documento riceve un evento');

-- Una mail di sistema, vista dal super admin.
SELECT pg_temp.sono('SA');

INSERT INTO _id SELECT 'L_SIS', config.fn_accoda_email_sistema(
    'sistema.pgtap@example.invalid', 'pgTAP mail di sistema', '<p/>');

SELECT is(
  (SELECT concat_ws('|', (SELECT count(*) FROM config.email_log l WHERE l.id = pg_temp.i('L_SIS')),
            dbops.fn_pgtap_codice_errore(pg_temp.chiudi('L_SIS', 'SENT')))),
  '1|E_EMAIL_LOG_DI_SISTEMA',
  '26) T8-bis: la porta delle aziende rifiuta una mail di sistema, a chi la vede');

SELECT * FROM finish();
ROLLBACK;
