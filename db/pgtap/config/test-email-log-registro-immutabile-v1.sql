-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il registro delle mail non si riscrive
--   (config.trgfn_email_log_guard_registro, script.fn_email_esito_finale).
-- ChangeSet: 20261219-45, -49, -50
-- Brief: brief-db-email-documenti-stampati lotto E (T6; W17, V7, V8)
--
-- Elenco test (plan 19):
--   1) forma: il guard e' montato una volta, in a03, su UPDATE e DELETE
--   2) catalogo: i tre codici, CONFLITTO_STATO
--   3) il predicato: la tabella di verita' di script.fn_email_esito_finale
--   4) ⭐ l'esito di una riga in attesa si scrive (PENDING -> SENT)
--   5) ⭐ il contenuto non si modifica (l'oggetto)
--   6) contenuto ed esito nella STESSA istruzione: rifiutata, parla il contenuto
--   7) il numero massimo dei tentativi e' contenuto, non esito
--   8) la riga non si cancella
--   9) ⭐ una mail consegnata non torna fallita (SENT -> FAILED)
--  10) ⭐ una fallita a tentativi esauriti non diventa consegnata
--  11) una simulata non diventa consegnata
--  12) un RETRY con tentativi residui si chiude (RETRY -> SENT)
--  13) una fallita con tentativi residui torna in attesa del prossimo tentativo
--  14) il legame con la bozza si scrive da vuoto, anche su una riga gia' consegnata
--  15) il legame con la bozza, una volta scritto, non cambia
--  16) gli id dell'utente non cambiano con un'istruzione diretta
--  17) ... e cambiano quando la scrittura arriva da dentro un altro trigger
--  18) il salvataggio che riscrive la riga uguale passa, anche su una riga chiusa
--  19) presidio: il guard non riscrive la regola dell'esito finale, la chiama
--
-- Scopo:
--  - ⭐ le righe sono COSTRUITE: un'azienda col suo operatore, righe OPERATORE
--    sue, ognuna nata nello stato del caso. La row level security non e' in
--    gioco: ogni riga e' dell'operatore di contesto.
--  - ⚠️ 17 non rinumera un utente (lo schema degli utenti non e' di questo
--    database): prova il meccanismo con cui il guard riconosce la cascata della
--    chiave esterna, cioe' il trovarsi annidato in un altro trigger. Il trigger
--    di prova sta su una tabella temporanea.
--  - I rifiuti si leggono con dbops.fn_pgtap_codice_errore.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo PRIMA del contesto: l'azienda col suo operatore, e un secondo utente.
CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

CREATE TEMP TABLE _altro ON COMMIT DROP AS
SELECT m.auth_user_id FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;

CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

-- Una riga del registro dell'operatore di contesto, nata nello stato del caso.
CREATE FUNCTION pg_temp.riga(p_nome text, p_stato text, p_tentativi int) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
  INSERT INTO config.email_log
      (destinatario, oggetto, stato, tentativi, max_tentativi, ambito,
       emittente_fiscale_id, creato_da_user_id, auth_user_id)
  VALUES ('pgtap@example.invalid', 'pgtap ' || p_nome, p_stato, p_tentativi, 3, 'OPERATORE',
          (SELECT emittente_fiscale_id FROM _az), (SELECT auth_user_id FROM _az),
          (SELECT auth_user_id FROM _az))
  RETURNING id INTO v_id;
  INSERT INTO _id VALUES (p_nome, v_id);
  RETURN v_id;
END $f$;

CREATE FUNCTION pg_temp.bozza(p_nome text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
  INSERT INTO config.email_outbox
      (destinatario, oggetto, corpo_html, ambito, emittente_fiscale_id, creato_da_user_id)
  VALUES ('pgtap@example.invalid', 'pgtap ' || p_nome, '<p/>', 'OPERATORE',
          (SELECT emittente_fiscale_id FROM _az), (SELECT auth_user_id FROM _az))
  RETURNING id INTO v_id;
  INSERT INTO _id VALUES (p_nome, v_id);
  RETURN v_id;
END $f$;

-- L'UPDATE di una riga, col SET dato.
CREATE FUNCTION pg_temp.upd(p_nome text, p_set text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format('UPDATE config.email_log SET %s WHERE id = %s', p_set, pg_temp.i(p_nome))
$f$;

SELECT pg_temp.riga('ATTESA',    'PENDING',  0);
SELECT pg_temp.riga('CONTENUTO', 'PENDING',  0);
SELECT pg_temp.riga('CONSEGNATA','SENT',     1);
SELECT pg_temp.riga('ESAURITA',  'FAILED',   3);
SELECT pg_temp.riga('SIMULATA',  'SIMULATA', 1);
SELECT pg_temp.riga('RIPROVA',   'RETRY',    1);
SELECT pg_temp.riga('FALLITA',   'FAILED',   1);
SELECT pg_temp.riga('UTENTE',    'PENDING',  0);
SELECT pg_temp.bozza('B1');
SELECT pg_temp.bozza('B2');

-- Il trigger di prova del caso 17: scrive l'id dell'utente sul registro da dentro
-- un trigger, come fa la cascata di una chiave esterna.
CREATE TEMP TABLE _cascata (email_log_id bigint, auth_user_id integer) ON COMMIT DROP;

CREATE FUNCTION pg_temp.trgfn_cascata() RETURNS trigger
LANGUAGE plpgsql AS $f$
BEGIN
  UPDATE config.email_log SET auth_user_id = NEW.auth_user_id WHERE id = NEW.email_log_id;
  RETURN NEW;
END $f$;

CREATE TRIGGER trg_cascata BEFORE INSERT ON _cascata
  FOR EACH ROW EXECUTE FUNCTION pg_temp.trgfn_cascata();

SELECT plan(19);

-- ============================================================
-- 1..3. Forma, catalogo, predicato
-- ============================================================
SELECT is(
  (SELECT string_agg(t.tgname || ':' || (t.tgtype & 2 > 0)::text || ':'
                     || (t.tgtype & 16 > 0)::text || ':' || (t.tgtype & 8 > 0)::text
                     || ':' || (t.tgtype & 4 > 0)::text, ' ' ORDER BY t.tgname)
     FROM pg_trigger t
    WHERE NOT t.tgisinternal
      AND t.tgfoid = (SELECT p.oid FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                       WHERE n.nspname = 'config' AND p.proname = 'trgfn_email_log_guard_registro')),
  'trg_email_log_a03_guard_registro_upd_dlt:true:true:true:false',
  '1) il guard e'' montato una volta, in a03, BEFORE, su UPDATE e DELETE e non su INSERT');

SELECT is(
  (SELECT string_agg(c.codice || ':' || c.classe, ' ' ORDER BY c.codice)
     FROM config.codici_errore c
    WHERE c.codice IN ('E_EMAIL_LOG_IMMUTABILE', 'E_EMAIL_LOG_ESITO_CHIUSO',
                       'E_EMAIL_LOG_DELETE_VIETATA')
      AND c.obsoleto_dal IS NULL),
  'E_EMAIL_LOG_DELETE_VIETATA:CONFLITTO_STATO E_EMAIL_LOG_ESITO_CHIUSO:CONFLITTO_STATO '
  || 'E_EMAIL_LOG_IMMUTABILE:CONFLITTO_STATO',
  '2) i tre codici sono a catalogo, CONFLITTO_STATO, vivi');

SELECT is(
  (SELECT string_agg(v.stato || '/' || v.t || '=' || COALESCE(
                         script.fn_email_esito_finale(v.stato::varchar, v.t, 3)::text, 'NULL'),
                     ' ' ORDER BY v.n)
     FROM (VALUES (1, 'PENDING', 0), (2, 'PENDING', 3), (3, 'SENT', 1), (4, 'SIMULATA', 1),
                  (5, 'FAILED', 2), (6, 'FAILED', 3), (7, 'RETRY', 2), (8, 'RETRY', 3),
                  (9, 'FAILED', 4), (10, 'ALTRO', 1)) AS v(n, stato, t)),
  'PENDING/0=false PENDING/3=false SENT/1=true SIMULATA/1=true FAILED/2=false FAILED/3=true '
  || 'RETRY/2=false RETRY/3=true FAILED/4=true ALTRO/1=NULL',
  '3) esito finale: SENT e SIMULATA sempre, FAILED e RETRY a tentativi esauriti, PENDING mai');

-- ============================================================
-- 4..8. L'esito si scrive, il contenuto no, la riga resta
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('ATTESA',
      $s$stato = 'SENT', errore = NULL, inviato_at = now(), tentativi = tentativi + 1$s$)),
  NULL,
  '4) l''esito di una riga in attesa si scrive');

SELECT throws_like(
  pg_temp.upd('CONTENUTO', $s$oggetto = 'riscritto'$s$),
  'La mail «pgtap CONTENUTO» e'' nel registro degli invii: il suo contenuto non si modifica.',
  '5) il contenuto non si modifica, e la frase nomina la mail');

-- ⭐ Una sola istruzione: due UPDATE separati sarebbero verdi anche con un guard
--   che giudica solo l'esito.
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('CONTENUTO',
      $s$destinatario = 'altro@example.invalid', stato = 'SENT', tentativi = 1$s$)),
  'E_EMAIL_LOG_IMMUTABILE',
  '6) contenuto ed esito nella stessa istruzione: rifiutata, e parla il contenuto');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('CONTENUTO', 'max_tentativi = 10')),
  'E_EMAIL_LOG_IMMUTABILE',
  '7) il numero massimo dei tentativi non e'' esito: non si cambia');

SELECT is(
  dbops.fn_pgtap_codice_errore(format('DELETE FROM config.email_log WHERE id = %s',
                                      pg_temp.i('CONTENUTO'))),
  'E_EMAIL_LOG_DELETE_VIETATA',
  '8) la riga non si cancella, nemmeno se non e'' mai partita');

-- ============================================================
-- 9..13. Le transizioni dell'esito
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('CONSEGNATA', $s$stato = 'FAILED', errore = 'tardi'$s$)),
  'E_EMAIL_LOG_ESITO_CHIUSO',
  '9) una mail consegnata non torna fallita');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('ESAURITA', $s$stato = 'SENT', inviato_at = now()$s$)),
  'E_EMAIL_LOG_ESITO_CHIUSO',
  '10) una fallita a tentativi esauriti non diventa consegnata');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('SIMULATA', $s$stato = 'SENT', inviato_at = now()$s$)),
  'E_EMAIL_LOG_ESITO_CHIUSO',
  '11) una simulata non diventa consegnata');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('RIPROVA',
      $s$stato = 'SENT', inviato_at = now(), tentativi = tentativi + 1$s$)),
  NULL,
  '12) un RETRY con tentativi residui si chiude');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('FALLITA',
      $s$stato = 'RETRY', prossimo_tentativo = now() + interval '10 minutes', tentativi = tentativi + 1$s$)),
  NULL,
  '13) una fallita con tentativi residui torna in attesa del prossimo tentativo');

-- ============================================================
-- 14..15. Il legame con la bozza
-- ============================================================
-- ⭐ Su una riga gia' consegnata: chi spedisce scrive il legame dopo l'invio.
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('CONSEGNATA', 'email_outbox_id = ' || pg_temp.i('B1'))),
  NULL,
  '14) il legame con la bozza si scrive da vuoto, anche su una riga gia'' consegnata');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('CONSEGNATA', 'email_outbox_id = ' || pg_temp.i('B2'))),
  'E_EMAIL_LOG_IMMUTABILE',
  '15) il legame con la bozza, una volta scritto, non cambia');

-- ============================================================
-- 16..17. Gli id dell'utente
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('UTENTE',
      'auth_user_id = ' || (SELECT auth_user_id FROM _altro))),
  'E_EMAIL_LOG_IMMUTABILE',
  '16) l''id dell''utente non cambia con un''istruzione diretta');

-- ⚠️ In due istruzioni: la rilettura nella stessa istruzione vedrebbe il registro
--   com'era prima che la funzione scrivesse.
CREATE TEMP TABLE _esito_17 ON COMMIT DROP AS
SELECT dbops.fn_pgtap_codice_errore(format(
           'INSERT INTO _cascata VALUES (%s, %s)',
           pg_temp.i('UTENTE'), (SELECT auth_user_id FROM _altro))) AS codice;

SELECT is(
  COALESCE((SELECT codice FROM _esito_17), 'passa')
  || '/' || (SELECT (l.auth_user_id = (SELECT auth_user_id FROM _altro))::text
               FROM config.email_log l WHERE l.id = pg_temp.i('UTENTE')),
  'passa/true',
  '17) ... e cambia quando la scrittura arriva da dentro un altro trigger, come la cascata della chiave esterna');

-- ============================================================
-- 18..19. Il salvataggio identico, e il presidio
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.upd('ESAURITA', 'oggetto = oggetto, stato = stato')),
  NULL,
  '18) il salvataggio che riscrive la riga uguale passa, anche su una riga chiusa');

SELECT ok(
  (SELECT p.prosrc LIKE '%script.fn_email_esito_finale(OLD.stato, OLD.tentativi, OLD.max_tentativi)%'
          AND p.prosrc NOT LIKE '%>= OLD.max_tentativi%'
          AND p.prosrc NOT LIKE '%''SIMULATA''%'
     FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'config' AND p.proname = 'trgfn_email_log_guard_registro'),
  '19) il guard chiama il predicato dell''esito finale, sulla riga di prima, e non ne riscrive la regola');

SELECT * FROM finish();

ROLLBACK;
