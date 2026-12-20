-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la forma delle colonne della posta che servono a spedire una stampa.
--   L'allegato che indica un file di una stampa, il destinatario che puo'
--   aspettare finche' la mail e' una bozza, la controparte sulla mail, la bozza
--   con un tentativo che non si cancella, il testo per tipo di documento.
-- Oggetti:
--   config.email_allegato, config.email_outbox, config.email_log,
--   config.email_template; vendite.trgfn_doc_guard_delete_solo_bozza (ramo
--   della mail); dbops.fn_pgtap_crea_stampa.
--
-- Elenco test (plan 21):
--   L'allegato: una sede sola, e l'origine la dice
--   1) un file caricato, col suo percorso: nasce
--   2) ne' percorso ne' file della stampa: rifiutato
--   3) percorso e file della stampa insieme: rifiutato
--   4) origine DOCUMENTO senza il file della stampa: rifiutato
--   5) origine UPLOAD col file della stampa: rifiutato
--   6) origine DOCUMENTO col file della stampa, senza percorso: nasce
--   7) un nome di file di 300 caratteri: nasce
--   8) il file della stampa e' una FK RESTRICT, col suo indice
--   Il destinatario
--   9) una bozza nasce senza destinatario
--  10) senza destinatario non diventa READY
--  11) ... ne' SENT, ne' SIMULATA
--  12) senza destinatario si annulla
--  13) un destinatario vuoto non e' un destinatario, nemmeno in bozza
--  14) sul registro il destinatario resta obbligatorio
--   La controparte
--  15) la bozza e il registro portano la controparte, FK RESTRICT verso i ruoli
--  16) lo storico per controparte ha il suo indice
--   La bozza che ha gia' un tentativo
--  17) non si elimina: E_DELETE_EMAIL_CON_TENTATIVI
--  18) ... e la frase dice la mail e quanti tentativi
--  19) la FK del registro verso la bozza e' RESTRICT, col suo indice
--  20) una bozza senza tentativi si elimina
--   Il testo per tipo di documento
--  21) lo stesso codice ha un testo per tipo, e uno solo per ciascuno
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un'azienda nuova col suo operatore, un suo
--    preventivo, la stampa del preventivo col PDF. Dal DB si legge solo il
--    catalogo.
--  - La mail che porta la stampa e' dell'azienda del preventivo e ha la sua
--    controparte: cosi' il caso 6 prova la forma, e resta vero quando il
--    controllo sull'allegato chiedera' azienda e controparte uguali.
--  - ⚠️ 17 costruisce la bozza tornata DRAFT dopo un invio fallito: e' il caso
--    in cui la sola regola di stato lasciava cancellare una mail con una storia.
--  - I rifiuti si leggono con dbops.fn_pgtap_codice_errore: per un CHECK rende
--    il nome del vincolo, cosi' si asserisce CHI ha rifiutato.
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

-- Il documento, la sua controparte, la sua stampa.
CREATE TEMP TABLE _prev ON COMMIT DROP AS
SELECT p.preventivo_uid, p.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_preventivo('email colonne forma', 'DRAFT') p;

CREATE TEMP TABLE _stampa ON COMMIT DROP AS
SELECT s.documento_generato_id, s.file_id
  FROM dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL, (SELECT preventivo_uid FROM _prev),
         (SELECT emittente_fiscale_id FROM _az)) s;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;

-- Una bozza OPERATORE dell'operatore di contesto, rivolta al cliente del
--   preventivo. p_destinatario NULL: la bozza senza indirizzo.
CREATE FUNCTION pg_temp.bozza(p_nome text, p_destinatario text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
  INSERT INTO config.email_outbox
      (destinatario, oggetto, corpo_html, ambito, emittente_fiscale_id,
       creato_da_user_id, soggetto_ruolo_id)
  VALUES (p_destinatario, 'pgtap ' || p_nome, '<p/>', 'OPERATORE',
          (SELECT emittente_fiscale_id FROM _az), (SELECT auth_user_id FROM _az),
          (SELECT cliente_soggetto_ruolo_id FROM _prev))
  RETURNING id INTO v_id;
  INSERT INTO _id VALUES (p_nome, v_id);
  RETURN v_id;
END $f$;

CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

-- L'INSERT di un allegato sulla bozza B, con le tre colonne della forma.
CREATE FUNCTION pg_temp.allegato(p_origine text, p_percorso text, p_file bigint, p_nome_file text)
RETURNS text LANGUAGE sql AS $f$
  SELECT format(
    $i$INSERT INTO config.email_allegato
           (email_outbox_id, nome_file, mime_type, dimensione_bytes,
            origine, file_path, documento_generato_file_id)
       VALUES (%s, %L, 'application/pdf', 1024, %L, %L, %L)$i$,
    pg_temp.i('B'), p_nome_file, p_origine, p_percorso, p_file)
$f$;

SELECT pg_temp.bozza('B', 'pgtap@example.invalid');
SELECT pg_temp.bozza('B_SENZA', NULL);
SELECT pg_temp.bozza('B_FALLITA', 'pgtap@example.invalid');
SELECT pg_temp.bozza('B_PULITA', 'pgtap@example.invalid');

-- La bozza tornata DRAFT dopo un invio fallito: ha una riga nel registro.
INSERT INTO config.email_log
    (destinatario, oggetto, stato, tentativi, ambito, emittente_fiscale_id,
     creato_da_user_id, email_outbox_id, soggetto_ruolo_id)
VALUES ('pgtap@example.invalid', 'pgtap B_FALLITA', 'FAILED', 3, 'OPERATORE',
        (SELECT emittente_fiscale_id FROM _az), (SELECT auth_user_id FROM _az),
        pg_temp.i('B_FALLITA'), (SELECT cliente_soggetto_ruolo_id FROM _prev));

SELECT plan(21);

-- ============================================================
-- L'allegato: una sede sola, e l'origine la dice
-- ============================================================
-- 1
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato('UPLOAD', 'pgtap/caricato.pdf', NULL, 'caricato.pdf')),
  NULL,
  '1) un file caricato, col suo percorso, nasce');

-- 2
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato('UPLOAD', NULL, NULL, 'niente.pdf')),
  'chk_email_allegato_file_uno_solo',
  '2) ne'' percorso ne'' file della stampa: rifiutato');

-- 3
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato(
      'DOCUMENTO', 'pgtap/doppio.pdf', (SELECT file_id FROM _stampa), 'doppio.pdf')),
  'chk_email_allegato_file_uno_solo',
  '3) percorso e file della stampa insieme: rifiutato');

-- 4
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato('DOCUMENTO', 'pgtap/finto.pdf', NULL, 'finto.pdf')),
  'chk_email_allegato_origine_file',
  '4) origine DOCUMENTO senza il file della stampa: rifiutato');

-- 5
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato(
      'UPLOAD', NULL, (SELECT file_id FROM _stampa), 'travestito.pdf')),
  'chk_email_allegato_origine_file',
  '5) origine UPLOAD col file della stampa: rifiutato');

-- 6
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato(
      'DOCUMENTO', NULL, (SELECT file_id FROM _stampa), 'preventivo.pdf')),
  NULL,
  '6) origine DOCUMENTO col file della stampa, senza percorso: nasce');

-- 7
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.allegato(
      'UPLOAD', 'pgtap/lungo.pdf', NULL, repeat('n', 296) || '.pdf')),
  NULL,
  '7) un nome di file di 300 caratteri nasce');

-- 8
SELECT is(
  (SELECT c.confrelid = 'documenti.documenti_generati_file'::regclass
          AND c.confdeltype = 'r'
          AND EXISTS (SELECT 1 FROM pg_catalog.pg_index x
                       WHERE x.indrelid = c.conrelid
                         AND x.indkey[0] = c.conkey[1])
     FROM pg_catalog.pg_constraint c
    WHERE c.conrelid = 'config.email_allegato'::regclass
      AND c.conname = 'fk_email_allegato_documento_generato_file'),
  true,
  '8) il file della stampa e'' una FK RESTRICT, col suo indice');

-- ============================================================
-- Il destinatario
-- ============================================================
-- 9
SELECT is(
  (SELECT o.stato || '/' || COALESCE(o.destinatario, '<nessuno>')
     FROM config.email_outbox o WHERE o.id = pg_temp.i('B_SENZA')),
  'DRAFT/<nessuno>',
  '9) una bozza nasce senza destinatario');

-- 10
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.email_outbox SET stato = 'READY' WHERE id = %s$$, pg_temp.i('B_SENZA'))),
  'chk_email_outbox_destinatario_per_stato',
  '10) senza destinatario non diventa READY');

-- 11
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.email_outbox SET stato = 'SENT' WHERE id = %s$$, pg_temp.i('B_SENZA')))
  || ' | ' ||
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.email_outbox SET stato = 'SIMULATA' WHERE id = %s$$, pg_temp.i('B_SENZA'))),
  'chk_email_outbox_destinatario_per_stato | chk_email_outbox_destinatario_per_stato',
  '11) ... ne'' SENT, ne'' SIMULATA');

-- 12
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.email_outbox SET stato = 'CANCELLED' WHERE id = %s$$, pg_temp.i('B_SENZA'))),
  NULL,
  '12) senza destinatario si annulla');

-- 13
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE config.email_outbox SET destinatario = '   ' WHERE id = %s$$, pg_temp.i('B'))),
  'chk_email_outbox_destinatario_non_vuoto',
  '13) un destinatario vuoto non e'' un destinatario, nemmeno in bozza');

-- 14
SELECT is(
  (SELECT a.attnotnull FROM pg_catalog.pg_attribute a
    WHERE a.attrelid = 'config.email_log'::regclass AND a.attname = 'destinatario'),
  true,
  '14) sul registro il destinatario resta obbligatorio');

-- ============================================================
-- La controparte
-- ============================================================
-- 15
SELECT is(
  (SELECT string_agg(c.conname, ' ' ORDER BY c.conname)
     FROM pg_catalog.pg_constraint c
    WHERE c.conname IN ('fk_email_outbox_soggetto_ruolo', 'fk_email_log_soggetto_ruolo')
      AND c.conrelid IN ('config.email_outbox'::regclass, 'config.email_log'::regclass)
      AND c.confrelid = 'anagrafiche.soggetti_ruoli'::regclass
      AND c.confdeltype = 'r')
  || ' | ' ||
  (SELECT (o.soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM _prev))::text
     FROM config.email_outbox o WHERE o.id = pg_temp.i('B')),
  'fk_email_log_soggetto_ruolo fk_email_outbox_soggetto_ruolo | true',
  '15) la bozza e il registro portano la controparte, FK RESTRICT verso i ruoli');

-- 16
SELECT matches(
  (SELECT pg_catalog.pg_get_indexdef(x.indexrelid)
     FROM pg_catalog.pg_index x
     JOIN pg_catalog.pg_class c ON c.oid = x.indexrelid
    WHERE x.indrelid = 'config.email_log'::regclass
      AND c.relname = 'ix_email_log_soggetto_ruolo_inviato'),
  '\(soggetto_ruolo_id, inviato_at DESC\)$',
  '16) lo storico per controparte ha il suo indice');

-- ============================================================
-- La bozza che ha gia' un tentativo
-- ============================================================
-- 17
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$DELETE FROM config.email_outbox WHERE id = %s$$, pg_temp.i('B_FALLITA'))),
  'E_DELETE_EMAIL_CON_TENTATIVI',
  '17) una bozza con un tentativo nel registro non si elimina');

-- 18
SELECT throws_like(
  format($$DELETE FROM config.email_outbox WHERE id = %s$$, pg_temp.i('B_FALLITA')),
  '%La mail «pgtap B_FALLITA» ha già una storia di invio (tentativi: 1): non si può eliminare.%',
  '18) ... e la frase dice la mail e quanti tentativi');

-- 19
SELECT is(
  (SELECT c.confdeltype = 'r'
          AND EXISTS (SELECT 1 FROM pg_catalog.pg_index x
                       WHERE x.indrelid = c.conrelid
                         AND x.indkey[0] = c.conkey[1])
     FROM pg_catalog.pg_constraint c
    WHERE c.conrelid = 'config.email_log'::regclass
      AND c.conname = 'fk_email_log_outbox'),
  true,
  '19) la FK del registro verso la bozza e'' RESTRICT, col suo indice');

-- 20
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$DELETE FROM config.email_outbox WHERE id = %s$$, pg_temp.i('B_PULITA'))),
  NULL,
  '20) una bozza senza tentativi si elimina');

-- ============================================================
-- Il testo per tipo di documento
-- ============================================================
-- Tre righe con lo stesso codice: senza tipo, per il preventivo, per l'ordine.
--   La quarta ripete il preventivo.
CREATE FUNCTION pg_temp.testo(p_sorgente text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format(
    $i$INSERT INTO config.email_template (codice, sorgente_tipo_id, lingua, oggetto, corpo_html)
       VALUES ('PGTAP_COLONNE_FORMA', %L, 'it', 'pgtap', '<p/>')$i$,
    (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = p_sorgente))
$f$;

-- 21
SELECT is(
  concat_ws(' | ',
    COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.testo(NULL)), 'nasce'),
    COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.testo('PREVENTIVO')), 'nasce'),
    COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.testo('ORDINE_VENDITA')), 'nasce'),
    COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.testo('PREVENTIVO')), 'nasce'),
    COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.testo(NULL)), 'nasce')),
  'nasce | nasce | nasce | uq_email_template_codice_sorgente_uo_tp_lingua'
  ' | uq_email_template_codice_sorgente_uo_tp_lingua',
  '21) lo stesso codice ha un testo per tipo di documento, e uno solo per ciascuno');

SELECT * FROM finish();
ROLLBACK;
