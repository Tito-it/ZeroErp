-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i verbi della bozza di una mail e la capability «invia per email» di un
--   documento stampato.
--   config.fn_email_bozza_crea, fn_email_bozza_modifica, fn_email_bozza_annulla,
--   fn_email_bozza_allega_file, fn_email_bozza_allega_documento,
--   fn_email_bozza_togli_allegato, fn_email_bozza_conferma,
--   fn_email_bozza_da_documento, fn_email_destinatari_proposti,
--   script.fn_check_invia_email_documento, documenti.vw_documenti_generati_azioni,
--   config.vw_email_in_coda.
-- ChangeSet: 20261219-51, -54, -55, -56, -57, -58, -59, -60
-- Brief: brief-db-email-documenti-stampati lotto G (T7, T6-ter, T9, T12)
--
-- Elenco test (plan 35):
--   1) forma: i verbi sono INVOKER, senza EXECUTE a PUBLIC
--   2) catalogo: i codici nuovi, con la classe
--   3) registro: l'azione di riga INVIA_EMAIL_DOCUMENTO, con superficie, check e verbo
--   4) ⭐ T7: senza invia_email ogni verbo e' rifiutato
--   5) ⭐ T7: la bozza dal documento nasce
--   6) ⭐ T7: ha l'azienda, la controparte e l'autore; REPARTO senza reparto e' OPERATORE
--   7) ⭐ T7: il destinatario e' il contatto predefinito della controparte
--   8) ⭐ T7: allega il file principale della stampa, origine DOCUMENTO
--   9) i destinatari proposti: il predefinito marcato, la PEC fuori
--  10) un ambito di sistema e' rifiutato col suo codice (TECNICO); l'ambito che manca
--      resta E_VALIDAZIONE (rev 2026-12-20: la guardia spezzata, dal rubinetto della CI;
--      2026-12-21: il codice e' quello comune ai due verbi, 20261220-25 e -26)
--  11) il documento che non c'e': E_EMAIL_DOCUMENTO_NON_TROVATO
--  12) ⭐ T7: la stampa senza file: la check dice SENZA_FILE
--  13) ⭐ T7: … e il verbo rifiuta con E_EMAIL_DOCUMENTO_SENZA_FILE
--  14) la superficie: il motivo sulla stampa senza file, NULL su quella buona
--  15) ⭐ T12: il super admin senza azienda scelta: la check dice AZIENDA_NON_SCELTA
--  16) ⭐ T12: … e il verbo rifiuta con E_EMAIL_AZIENDA_NON_SCELTA
--  17) ⭐ T9: l'operatore di un'altra azienda non vede la bozza
--  18) la modifica: un campo fuori elenco e' rifiutato (l'ambito si cambia: lo prova
--      config/test-email-bozza-ambito-v1)
--  19) la modifica: scrive l'oggetto, e un destinatario vuoto diventa NULL
--  20) ⭐ T6-ter: la bozza senza destinatario non si conferma
--  21) ⭐ T6-ter: … ma si annulla
--  22) una mail annullata non e' piu' una bozza
--  23) allegare un file caricato
--  24) un file troppo grande e' rifiutato, col limite nella frase
--  25) oltre il numero massimo di allegati: E_EMAIL_ALLEGATI_LIMITE
--  26) lo stesso file di stampa due volte: una riga sola
--  27) il file di stampa che non c'e': E_EMAIL_FILE_STAMPA_NON_TROVATO
--  28) togliere un allegato caricato rende il percorso del file
--  29) ⭐ T12: la conferma: bozza READY legata alla riga, riga PENDING mai tentata
--  30) ⭐ T12: la riga appena confermata NON e' in coda
--  31) ⭐ T12: scaduto il termine si'
--  32) ⭐ T12: gli allegati sono copiati sulla riga, e quelli della bozza restano
--  33) ⭐ T12: una bozza in invio non si conferma, non si modifica, non si annulla
--  34) presidio: ogni verbo della bozza ha il permesso in prima riga
--  35) ⭐ invia_email non ha tetto d'area: chi spedisce non ha un livello sull'area
--      della configurazione, e l'azione gli vale lo stesso
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un'azienda col suo operatore (una persona, con
--    l'azione invia_email), un collega senza l'azione, un super admin, una seconda
--    azienda col suo operatore, un preventivo col contatto del cliente, le stampe.
--    Dal DB si leggono solo i cataloghi (parametri, tipi di contatto, account).
--  - ⚠️ Il caso 17 prova la row level security: da proprietario delle tabelle
--    (la prova sullo scratch) vale solo con le policy forzate.
--  - ⚠️ La stampa senza file (12..14) vive solo dentro la transazione: il vincolo
--    differito che la rifiuta scatta al commit. Si costruisce per ULTIMA, con quel
--    solo vincolo lasciato differito (gli altri scattano subito), e dopo non si
--    chiama piu' un costruttore.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo PRIMA del contesto.
CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true) m;

CREATE TEMP TABLE _altra ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true) m;

CREATE TEMP TABLE _op (lato text PRIMARY KEY, auth_user_id integer) ON COMMIT DROP;
INSERT INTO _op SELECT 'A', auth_user_id FROM _az;
INSERT INTO _op SELECT 'ALTRA', auth_user_id FROM _altra;
INSERT INTO _op SELECT 'SENZA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email senza azione');
INSERT INTO _op SELECT 'SA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email super admin', true);

SELECT dbops.fn_pgtap_sposta_scope_operatore(
           (SELECT auth_user_id FROM _op WHERE lato = 'SENZA'),
           (SELECT emittente_fiscale_id FROM _az));

SELECT dbops.fn_pgtap_concedi_azione(o.auth_user_id, 'invia_email')
  FROM _op o WHERE o.lato IN ('A', 'ALTRA');

CREATE FUNCTION pg_temp.sono(p_lato text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op WHERE lato = p_lato));
END $f$;

SELECT pg_temp.sono('A');

-- Il documento, la sua stampa, il contatto del cliente.
CREATE TEMP TABLE _prev ON COMMIT DROP AS
SELECT p.preventivo_uid, p.cliente_soggetto_ruolo_id, p.istanza_utility_id
  FROM dbops.fn_pgtap_crea_preventivo('email verbi bozza', 'DRAFT') p;

CREATE TEMP TABLE _stampa ON COMMIT DROP AS
SELECT s.documento_generato_id, s.file_id
  FROM dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL, (SELECT preventivo_uid FROM _prev),
         (SELECT emittente_fiscale_id FROM _az)) s;

-- Due contatti del cliente: il predefinito con la posta, e uno con la sola PEC.
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, pec, is_default)
SELECT t.id, sr.soggetto_id, sr.id, x.nominativo, x.email, x.pec, x.is_default
  FROM anagrafiche.soggetti_ruoli sr
  JOIN (VALUES ('PRINCIPALE', 'pgTAP predefinito', 'cliente.pgtap@example.invalid', NULL, true),
               ('REFERENTE',  'pgTAP solo pec',    NULL, 'cliente.pgtap@pec.example.invalid', false)
       ) AS x(tipo, nominativo, email, pec, is_default) ON true
  JOIN config.tipi_contatti t ON t.codice_interno = x.tipo
 WHERE sr.id = (SELECT cliente_soggetto_ruolo_id FROM _prev);

DO $fx$ BEGIN
  IF (SELECT count(*) FROM anagrafiche.contatti c
       WHERE c.soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM _prev)) <> 2 THEN
    RAISE EXCEPTION 'fixture: i due contatti del cliente non sono nati';
  END IF;
  IF config.fn_resolve_email_account(NULL) IS NULL THEN
    RAISE EXCEPTION 'fixture: nessun account di posta acceso da cui spedire';
  END IF;
END $fx$;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;
CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

CREATE FUNCTION pg_temp.doc() RETURNS bigint
LANGUAGE sql AS $f$ SELECT documento_generato_id FROM _stampa $f$;

-- La chiamata «bozza dal documento», come testo.
CREATE FUNCTION pg_temp.da_documento(p_doc bigint, p_ambito text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format($q$SELECT config.fn_email_bozza_da_documento(%s, %L, 'pgtap oggetto', '<p>pgtap</p>')$q$,
                COALESCE(p_doc::text, 'NULL'), p_ambito)
$f$;

-- I limiti degli allegati che valgono per l'azienda: si leggono, non si presumono.
CREATE TEMP TABLE _lim ON COMMIT DROP AS
SELECT script.fn_get_parameter_full('email_allegati_max_numero', (SELECT emittente_fiscale_id FROM _az))::integer AS max_numero,
       script.fn_get_parameter_full('email_allegato_max_mb', (SELECT emittente_fiscale_id FROM _az))::integer AS max_mb;

-- Da qui i vincoli differiti scattano subito, come per ogni test. Resta differito UNO
-- solo, quello che rifiuta la stampa senza file principale: la stampa SENZA file nasce
-- per ultima e resta in piedi fino al ROLLBACK (vedi «Scopo»).
SET CONSTRAINTS ALL IMMEDIATE;
SET CONSTRAINTS documenti.trg_documenti_generati_a10_guard_file_principale_ins DEFERRED;

WITH nata AS (
    INSERT INTO documenti.documenti_generati (
        tipo_documento_output_id, template_documento_id, template_versione_id,
        sorgente_tipo_id, sorgente_id, sorgente_uid, progressivo_sorgente,
        titolo, nome_file, context_json, context_hash, template_hash, pdf_hash,
        emittente_fiscale_id)
    SELECT g.tipo_documento_output_id, g.template_documento_id, g.template_versione_id,
           g.sorgente_tipo_id, g.sorgente_id, g.sorgente_uid, g.progressivo_sorgente + 1,
           'Stampa pgTAP senza file', 'pgtap-senza-file.pdf', g.context_json,
           g.context_hash, g.template_hash, g.pdf_hash, g.emittente_fiscale_id
      FROM documenti.documenti_generati g
     WHERE g.id = pg_temp.doc()
    RETURNING id)
INSERT INTO _id SELECT 'DOC_SENZA_FILE', n.id FROM nata n;

SELECT plan(35);

-- ============================================================
-- 1..3. Forma, catalogo, registro
-- ============================================================
SELECT is(
  (SELECT string_agg(p.proname || ':' || p.prosecdef::text || ':'
                     || has_function_privilege('public', p.oid, 'EXECUTE')::text,
                     ' ' ORDER BY p.proname)
     FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'config'
      AND p.proname ~ '^fn_email_bozza_'),
  'fn_email_bozza_allega_documento:false:false fn_email_bozza_allega_file:false:false '
  || 'fn_email_bozza_annulla:false:false fn_email_bozza_conferma:false:false '
  || 'fn_email_bozza_crea:false:false fn_email_bozza_da_documento:false:false '
  || 'fn_email_bozza_guard_limiti_allegati:false:false fn_email_bozza_modifica:false:false '
  || 'fn_email_bozza_prendi:false:false fn_email_bozza_togli_allegato:false:false',
  '1) i verbi della bozza sono INVOKER e non sono eseguibili da PUBLIC');

SELECT is(
  (SELECT string_agg(c.codice || ':' || c.classe, ' ' ORDER BY c.codice)
     FROM config.codici_errore c
    WHERE c.codice IN ('E_EMAIL_BOZZA_SENZA_DESTINATARIO', 'E_EMAIL_ALLEGATO_TROPPO_GRANDE',
                       'E_EMAIL_FILE_STAMPA_NON_TROVATO', 'E_EMAIL_AZIENDA_NON_SCELTA',
                       'E_EMAIL_DOCUMENTO_SENZA_FILE', 'E_EMAIL_DOCUMENTO_NON_TROVATO')
      AND c.obsoleto_dal IS NULL),
  'E_EMAIL_ALLEGATO_TROPPO_GRANDE:DATO_ERRATO E_EMAIL_AZIENDA_NON_SCELTA:CONFLITTO_STATO '
  || 'E_EMAIL_BOZZA_SENZA_DESTINATARIO:DATO_ERRATO E_EMAIL_DOCUMENTO_NON_TROVATO:NON_TROVATO '
  || 'E_EMAIL_DOCUMENTO_SENZA_FILE:CONFLITTO_STATO E_EMAIL_FILE_STAMPA_NON_TROVATO:NON_TROVATO',
  '2) i codici dei verbi sono a catalogo, vivi, con la loro classe');

SELECT is(
  (SELECT r.superficie || '|' || r.colonna_motivo || '|' || r.colonna_motivo_chiave || '|'
          || r.fn_check || '|' || r.verbo
     FROM config.azioni_riga r
    WHERE r.codice_interno = 'INVIA_EMAIL_DOCUMENTO' AND r.attivo),
  'documenti.vw_documenti_generati_azioni|invia_email_blocco_reason|invia_email_blocco_reason_key|'
  || 'script.fn_check_invia_email_documento|config.fn_email_bozza_da_documento',
  '3) l''azione di riga INVIA_EMAIL_DOCUMENTO e'' a registro, con superficie, check e verbo');

-- ============================================================
-- 4. T7: senza il permesso
-- ============================================================
SELECT pg_temp.sono('SENZA');

SELECT is(
  (SELECT string_agg(DISTINCT COALESCE(dbops.fn_pgtap_codice_errore(x.q), 'PASSA'), ' ')
     FROM (VALUES
            ($q$SELECT config.fn_email_bozza_crea('{"ambito":"OPERATORE"}'::jsonb)$q$),
            (pg_temp.da_documento(pg_temp.doc(), 'OPERATORE')),
            ($q$SELECT config.fn_email_bozza_modifica(1, '{"oggetto":"x"}'::jsonb)$q$),
            ($q$SELECT config.fn_email_bozza_annulla(1)$q$),
            ($q$SELECT config.fn_email_bozza_conferma(1)$q$),
            ($q$SELECT config.fn_email_bozza_allega_file(1, 'a.pdf', 'application/pdf', 10, 'pgtap/a.pdf')$q$),
            ($q$SELECT config.fn_email_bozza_allega_documento(1, 1)$q$),
            ($q$SELECT config.fn_email_bozza_togli_allegato(1)$q$)
          ) AS x(q)),
  'E_PERMESSO_NEGATO',
  '4) T7: senza l''azione invia_email ogni verbo della bozza e'' rifiutato');

-- ============================================================
-- 5..9. T7: la bozza dal documento
-- ============================================================
SELECT pg_temp.sono('A');

SELECT lives_ok(
  $do$INSERT INTO _id SELECT 'B_DOC',
        config.fn_email_bozza_da_documento(pg_temp.doc(), 'REPARTO', 'pgtap oggetto', '<p>pgtap</p>')$do$,
  '5) T7: la bozza dal documento nasce');

SELECT is(
  (SELECT concat_ws('|', o.stato, o.ambito, o.emittente_fiscale_id = (SELECT emittente_fiscale_id FROM _az),
                    o.soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM _prev),
                    o.creato_da_user_id = (SELECT auth_user_id FROM _op WHERE lato = 'A'),
                    o.unita_organizzativa_id IS NULL, o.oggetto)
     FROM config.email_outbox o WHERE o.id = pg_temp.i('B_DOC')),
  'DRAFT|OPERATORE|t|t|t|t|pgtap oggetto',
  '6) T7: bozza con azienda e controparte del documento, di chi la crea; REPARTO senza reparto e'' OPERATORE');

SELECT is(
  (SELECT o.destinatario::text FROM config.email_outbox o WHERE o.id = pg_temp.i('B_DOC')),
  'cliente.pgtap@example.invalid',
  '7) T7: il destinatario e'' il contatto predefinito della controparte');

SELECT is(
  (SELECT string_agg(concat_ws('|', a.origine, a.documento_generato_file_id = (SELECT file_id FROM _stampa),
                               a.file_path IS NULL, a.email_log_id IS NULL), ' ')
     FROM config.email_allegato a WHERE a.email_outbox_id = pg_temp.i('B_DOC')),
  'DOCUMENTO|t|t|t',
  '8) T7: allega il file principale della stampa, indicandolo (origine DOCUMENTO)');

SELECT is(
  (SELECT string_agg(concat_ws('|', p.parte, p.nominativo, p.email, p.predefinito), ' ' ORDER BY p.contatto_id)
     FROM config.fn_email_destinatari_proposti(pg_temp.doc()) p),
  'CONTROPARTE|pgTAP predefinito|cliente.pgtap@example.invalid|t',
  '9) i destinatari proposti: il contatto di posta, predefinito; quello con la sola PEC non si propone');

-- ============================================================
-- 10..14. I rifiuti del verbo e la capability
-- ============================================================
SELECT is(
  concat_ws('|',
            dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.doc(), 'SISTEMA')),
            dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.doc(), NULL))),
  'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO|E_VALIDAZIONE',
  '10) la mail di un documento non e'' di sistema; senza ambito, E_VALIDAZIONE');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.da_documento(-1, 'OPERATORE')),
  'E_EMAIL_DOCUMENTO_NON_TROVATO',
  '11) il documento che non c''e'': E_EMAIL_DOCUMENTO_NON_TROVATO');

SELECT is(
  script.fn_check_invia_email_documento(pg_temp.i('DOC_SENZA_FILE')) -> 0 ->> 'reason',
  'SENZA_FILE',
  '12) T7: la stampa senza file principale: la check dice SENZA_FILE');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.i('DOC_SENZA_FILE'), 'OPERATORE')),
  'E_EMAIL_DOCUMENTO_SENZA_FILE',
  '13) T7: … e il verbo rifiuta con lo stesso motivo');

SELECT is(
  (SELECT string_agg(COALESCE(v.invia_email_blocco_reason, 'NULL') || ':'
                     || COALESCE(v.invia_email_blocco_reason_key, 'NULL'), ' '
                     ORDER BY v.documento_generato_id)
     FROM documenti.vw_documenti_generati_azioni v
    WHERE v.documento_generato_id IN (pg_temp.doc(), pg_temp.i('DOC_SENZA_FILE'))),
  'NULL:NULL SENZA_FILE:documenti.generati.invia_email_reason.senza_file',
  '14) la superficie: nessun motivo sulla stampa buona, SENZA_FILE con la sua chiave sull''altra');

-- ============================================================
-- 15..17. Chi guarda: il super admin senza azienda, l'altra azienda
-- ============================================================
SELECT pg_temp.sono('SA');

SELECT is(
  script.fn_check_invia_email_documento(pg_temp.doc()) -> 0 ->> 'reason',
  'AZIENDA_NON_SCELTA',
  '15) T12: il super admin senza un''azienda scelta vede il documento ma non ne spedisce la mail');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.doc(), 'OPERATORE')),
  'E_EMAIL_AZIENDA_NON_SCELTA',
  '16) T12: … e il verbo rifiuta con lo stesso motivo');

SELECT pg_temp.sono('ALTRA');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_modifica(%s, '{"oggetto":"di un altro"}'::jsonb)$q$, pg_temp.i('B_DOC'))),
  'E_EMAIL_BOZZA_NOT_FOUND',
  '17) T9: l''operatore di un''altra azienda, col permesso, non trova la bozza');

-- ============================================================
-- 18..22. La modifica, la conferma senza destinatario, l'annullo
-- ============================================================
SELECT pg_temp.sono('A');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_modifica(%s, '{"soggetto_ruolo_id":1}'::jsonb)$q$, pg_temp.i('B_DOC'))),
  'E_CAMPO_NON_AMMESSO',
  '18) la modifica non tocca un campo fuori elenco (la controparte)');

-- ⚠️ L'esito della modifica si legge in un'istruzione successiva (caso 22): nella
--   stessa istruzione la SELECT vedrebbe la riga di prima.
SELECT is(
  config.fn_email_bozza_modifica(pg_temp.i('B_DOC'),
      '{"oggetto":"pgtap corretto","destinatario":"  "}'::jsonb),
  pg_temp.i('B_DOC'),
  '19) la modifica dell''oggetto e del destinatario passa, e risponde l''id della bozza');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_conferma(%s)$q$, pg_temp.i('B_DOC'))),
  'E_EMAIL_BOZZA_SENZA_DESTINATARIO',
  '20) T6-ter: la bozza col destinatario svuotato non si conferma');

SELECT is(
  config.fn_email_bozza_annulla(pg_temp.i('B_DOC'))::text,
  '{}',
  '21) T6-ter: … ma si annulla; nessun file caricato da cancellare');

SELECT is(
  (SELECT concat_ws('|', o.stato, o.oggetto, o.destinatario IS NULL,
                    (SELECT count(*) FROM config.email_allegato a WHERE a.email_outbox_id = o.id),
                    dbops.fn_pgtap_codice_errore(format($q$SELECT config.fn_email_bozza_annulla(%s)$q$, o.id)))
     FROM config.email_outbox o WHERE o.id = pg_temp.i('B_DOC')),
  'CANCELLED|pgtap corretto|t|0|E_EMAIL_NON_BOZZA',
  '22) la mail annullata: senza allegati, con l''oggetto corretto e il destinatario vuoto scritti, e non e'' piu'' una bozza');

-- ============================================================
-- 23..28. Gli allegati
-- ============================================================
INSERT INTO _id SELECT 'B2',
  config.fn_email_bozza_da_documento(pg_temp.doc(), 'OPERATORE', 'pgtap seconda', '<p>pgtap</p>');

SELECT lives_ok(
  $do$INSERT INTO _id SELECT 'ALL_UP',
        config.fn_email_bozza_allega_file(pg_temp.i('B2'), 'nota.pdf', 'application/pdf', 2048, 'pgtap/nota.pdf')$do$,
  '23) un file caricato si allega alla bozza');

SELECT throws_like(
  format($q$SELECT config.fn_email_bozza_allega_file(%s, 'enorme.pdf', 'application/pdf', %s, 'pgtap/enorme.pdf')$q$,
         pg_temp.i('B2'), ((SELECT max_mb FROM _lim)::bigint * 1024 * 1024 + 1)),
  format('Il file enorme.pdf e'' troppo grande: un allegato puo'' pesare al massimo %s MB.',
         (SELECT max_mb FROM _lim)),
  '24) un file oltre il limite di peso e'' rifiutato, col nome e il limite nella frase');

-- Si riempie la bozza fino al massimo, poi uno in piu'.
DO $pieno$
DECLARE
  v_ora integer := (SELECT count(*) FROM config.email_allegato a WHERE a.email_outbox_id = pg_temp.i('B2'));
BEGIN
  FOR n IN v_ora + 1 .. (SELECT max_numero FROM _lim) LOOP
    PERFORM config.fn_email_bozza_allega_file(
              pg_temp.i('B2'), 'riempitivo-' || n || '.pdf', 'application/pdf', 1024,
              'pgtap/riempitivo-' || n || '.pdf');
  END LOOP;
END $pieno$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_allega_file(%s, 'uno-in-piu.pdf', 'application/pdf', 1024, 'pgtap/uno-in-piu.pdf')$q$,
    pg_temp.i('B2'))),
  'E_EMAIL_ALLEGATI_LIMITE',
  '25) la bozza col numero massimo di allegati non ne riceve un altro');

SELECT is(
  (SELECT concat_ws('|',
            config.fn_email_bozza_allega_documento(pg_temp.i('B2'), (SELECT file_id FROM _stampa))
              = (SELECT a.id FROM config.email_allegato a
                  WHERE a.email_outbox_id = pg_temp.i('B2') AND a.origine = 'DOCUMENTO'),
            (SELECT count(*) FROM config.email_allegato a
              WHERE a.email_outbox_id = pg_temp.i('B2') AND a.origine = 'DOCUMENTO'))),
  't|1',
  '26) lo stesso file di stampa allegato di nuovo: risponde la riga che c''e'', anche a bozza piena');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_allega_documento(%s, -1)$q$, pg_temp.i('B2'))),
  'E_EMAIL_FILE_STAMPA_NON_TROVATO',
  '27) il file di stampa che non c''e'': E_EMAIL_FILE_STAMPA_NON_TROVATO');

SELECT is(
  config.fn_email_bozza_togli_allegato(pg_temp.i('ALL_UP'))::text,
  'pgtap/nota.pdf',
  '28) togliere un allegato caricato rende il percorso del file, che nessuna riga cita piu''');

-- ============================================================
-- 29..33. T12: la conferma
-- ============================================================
INSERT INTO _id SELECT 'N_BOZZA', count(*) FROM config.email_allegato a WHERE a.email_outbox_id = pg_temp.i('B2');
INSERT INTO _id SELECT 'LOG', config.fn_email_bozza_conferma(pg_temp.i('B2'));

SELECT is(
  (SELECT concat_ws('|', o.stato, o.email_log_id = l.id, l.stato, l.tentativi,
                    l.prossimo_tentativo > now(), l.email_outbox_id = o.id,
                    l.soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM _prev),
                    l.creato_da_user_id = (SELECT auth_user_id FROM _op WHERE lato = 'A'),
                    l.ambito, l.email_account_id IS NOT NULL, l.destinatario)
     FROM config.email_outbox o
     JOIN config.email_log l ON l.id = pg_temp.i('LOG')
    WHERE o.id = pg_temp.i('B2')),
  'READY|t|PENDING|0|t|t|t|t|OPERATORE|t|cliente.pgtap@example.invalid',
  '29) T12: la conferma: bozza in invio legata alla sua riga; riga in attesa, mai tentata, con controparte, autore e account');

SELECT is(
  (SELECT count(*)::integer FROM config.vw_email_in_coda c WHERE c.id = pg_temp.i('LOG')),
  0,
  '30) T12: la riga appena confermata non e'' in coda: e'' di chi l''ha confermata');

-- Il termine scade: il prossimo tentativo e' un campo dell'esito, e finche' la
-- riga non ha un esito finale il registro lo lascia scrivere.
UPDATE config.email_log SET prossimo_tentativo = now() - interval '1 minute'
 WHERE id = pg_temp.i('LOG');

SELECT is(
  (SELECT count(*)::integer FROM config.vw_email_in_coda c WHERE c.id = pg_temp.i('LOG')),
  1,
  '31) T12: scaduto il termine la riga e'' in coda, per il processo d''invio');

SELECT is(
  (SELECT concat_ws('|',
            (SELECT count(*) FROM config.email_allegato a
              WHERE a.email_log_id = pg_temp.i('LOG') AND a.email_outbox_id IS NULL),
            (SELECT count(*) FROM config.email_allegato a
              WHERE a.email_outbox_id = pg_temp.i('B2') AND a.email_log_id IS NULL),
            (SELECT count(*) FROM config.email_allegato a
              WHERE a.email_log_id = pg_temp.i('LOG') AND a.origine = 'DOCUMENTO'
                AND a.documento_generato_file_id = (SELECT file_id FROM _stampa)))),
  pg_temp.i('N_BOZZA') || '|' || pg_temp.i('N_BOZZA') || '|1',
  '32) T12: gli allegati sono copiati sulla riga del registro, e quelli della bozza restano suoi');

SELECT is(
  (SELECT string_agg(COALESCE(dbops.fn_pgtap_codice_errore(format(x.q, pg_temp.i('B2'))), 'PASSA'), ' ' ORDER BY x.n)
     FROM (VALUES
            (1, $q$SELECT config.fn_email_bozza_conferma(%s)$q$),
            (2, $q$SELECT config.fn_email_bozza_modifica(%s, '{"oggetto":"x"}'::jsonb)$q$),
            (3, $q$SELECT config.fn_email_bozza_annulla(%s)$q$),
            (4, $q$SELECT config.fn_email_bozza_allega_file(%s, 'b.pdf', 'application/pdf', 10, 'pgtap/b.pdf')$q$)
          ) AS x(n, q)),
  'E_EMAIL_NON_BOZZA E_EMAIL_NON_BOZZA E_EMAIL_NON_BOZZA E_EMAIL_NON_BOZZA',
  '33) T12: una bozza in invio non si conferma di nuovo, non si modifica, non si annulla, non riceve allegati');

-- ============================================================
-- 34. Presidio: il permesso in ogni verbo
-- ============================================================
-- I verbi della bozza sono le funzioni fn_email_bozza_* che non sono i due
-- mattoni interni: ognuna chiama il guard dell'azione, da se' oppure dalla
-- porta config.fn_email_guard_autore, che lo chiama per chi non e' il processo
-- delle mail del negozio (i quattro verbi che preparano e confermano, 20261229-31).
SELECT is(
  (SELECT string_agg(p.proname, ' ' ORDER BY p.proname)
     FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'config'
      AND p.proname ~ '^fn_email_bozza_'
      AND p.proname NOT IN ('fn_email_bozza_prendi', 'fn_email_bozza_guard_limiti_allegati')
      AND regexp_replace(p.prosrc, '--[^\n]*', '', 'g')
          !~ '(fn_guard_azione\s*\(\s*v_utente\s*,\s*''invia_email''\s*\)|config\.fn_email_guard_autore\s*\(\s*v_utente\s*\))'),
  NULL,
  '34) ogni verbo della bozza chiede l''azione invia_email');

-- ============================================================
-- 35. invia_email non ha tetto d'area
-- ============================================================
-- La posta sta nell'area della configurazione, ma la spedisce chi lavora sui
-- documenti: l'operatore A non ha nessun livello su quell'area (BLOCCATO, il
-- default) e ha spedito lo stesso tutte le mail di questo test. Con un tetto
-- sull'azione il suo permesso sarebbe dormiente («limitata dall'area»).
SELECT is(
  (SELECT script.fn_resolve_livello_area(o.auth_user_id, 'config')::text
          || '/' || e.livello_minimo_area::text
          || '/' || e.abilitata::text || '/' || e.limitata_da_area::text
     FROM _op o
    CROSS JOIN LATERAL script.fn_get_permessi_effettivi_azioni(o.auth_user_id, 'invia_email') e
    WHERE o.lato = 'A'),
  'BLOCCATO/BLOCCATO/true/false',
  '35) invia_email non ha tetto d''area: vale per chi ce l''ha, anche senza un livello sull''area della configurazione');

SELECT * FROM finish();
ROLLBACK;
