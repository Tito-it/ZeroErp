-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: una stampa che non si spedisce per email per cio' che e' (superata, o di
--   una fattura non ancora inviata allo SDI), sulle tre strade per cui entra in
--   una mail: il gesto, l'allegato, la conferma di una bozza aperta prima.
--   documenti.fn_documento_generato_superato,
--   script.fn_motivo_stampa_non_spedibile,
--   script.fn_check_invia_email_documento, documenti.vw_documenti_generati_azioni,
--   config.fn_check_email_allegato_documento (dai suoi guard),
--   config.fn_email_bozza_da_documento, fn_email_bozza_allega_documento,
--   fn_email_bozza_conferma.
-- ChangeSet: 20261224-03, -04, -05, -06, -07; CSV codici_errore, messaggi_errore
-- Brief: brief-db-fattura-numerata-non-inviata §12 (passo 4: S-4, T-1, T-3)
--
-- Elenco test (plan 23):
--   1) forma: il building block e i due predicati sono INVOKER e STABLE; la check
--      dell'allegato resta DEFINER, senza EXECUTE a PUBLIC
--   2) catalogo: i due codici, CONFLITTO_STATO, con la frase
--   3) ⭐ la risalita: i due codici sono motivi di tutte e due le check
--   4) ⭐ T-1: la stampa di una fattura senza tentativi: FATTURA_NON_INVIATA_SDI
--   5) … la superficie porta motivo e chiave
--   6) … e il verbo del gesto rifiuta con E_EMAIL_FATTURA_NON_INVIATA_SDI
--   7) ⭐ T-1: da inviare, in invio, scartata: non e' inviata (uno per stato che
--      non vale)
--   8) ⭐ T-1: inviata: il gesto e' libero, la superficie non ha motivo
--   9) … e la bozza nasce, col file della stampa
--  10) la stampa di un documento che non e' una fattura non aspetta lo SDI
--  11) ⭐ T-3, l'allegato: la stampa di una fattura non inviata non entra in una
--      bozza
--  12) … e non resta niente nella bozza
--  13) il predicato: la stampa non e' superata
--  14) ⭐ S-4: con l'evento SUPERATO lo e'
--  15) ⭐ S-4: il gesto dice SUPERATO, e la superficie anche
--  16) ⭐ S-4: … e il verbo del gesto rifiuta con E_EMAIL_DOCUMENTO_SUPERATO
--  17) ⭐ il superato viene PRIMA dello SDI: stampa superata di una fattura non
--      inviata
--  18) ⭐ T-3, la conferma: la bozza aperta prima non si conferma
--  19) … e resta una bozza, senza riga nel registro
--  20) ⭐ T-3: tolto l'allegato, la bozza si conferma
--  21) ⭐ il superato viene PRIMA del file mancante
--  22) i bordi del building block: documento che non c'e' NULL, NULL rifiutato
--  23) ⭐ T-3, l'ordine nella check dell'allegato: azienda, controparte, poi la
--      stampa. Di una stampa superata che non e' di chi scrive non si dice che
--      e' superata, e il motivo non porta il titolo
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un'azienda col suo operatore (una persona, con
--    l'azione invia_email), due fatture numerate dello stesso cliente con la
--    loro stampa, un preventivo con la sua. Dal DB si leggono solo i cataloghi.
--  - ⚠️ L'evento SUPERATO lo scrive il test, non il recupero: qui si prova chi
--    lo LEGGE. Chi lo scrive e' in vendite/test-recupera-numeri-fatture-v1.
--  - ⚠️ La stampa senza file (21) vive solo dentro la transazione: nasce per
--    ULTIMA fra le fixture, col solo vincolo che la rifiuta lasciato differito.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo PRIMA del contesto.
CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true) m;

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'invia_email');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

-- Due fatture dello stesso cliente: F1 andra' allo SDI, F2 no.
CREATE TEMP TABLE _f (k text PRIMARY KEY, fattura_id bigint, billing_account_id bigint,
                      cliente_soggetto_ruolo_id bigint) ON COMMIT DROP;

INSERT INTO _f
SELECT 'F1', f.fattura_id, f.billing_account_id, f.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_fattura('stampa non spedibile F1', 'EMESSA') f;

INSERT INTO _f
SELECT 'F2', f.fattura_id, f.billing_account_id, f.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_fattura('stampa non spedibile F2', 'EMESSA',
                                   (SELECT billing_account_id FROM _f WHERE k = 'F1')) f;

-- Il numero dal MOTORE, poi anno e numero sulla fattura, da NULL.
CREATE FUNCTION pg_temp.numera(p_k text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_id     bigint := (SELECT fattura_id FROM _f WHERE k = p_k);
    v_numero bigint;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = v_id;
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = v_id;
    RETURN v_numero;
END;
$f$;

SELECT pg_temp.numera(k) FROM _f ORDER BY k;

-- Il contatto predefinito del cliente: senza destinatario una bozza non si conferma.
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
SELECT t.id, sr.soggetto_id, sr.id, 'pgTAP predefinito', 'cliente.pgtap@example.invalid', true
  FROM anagrafiche.soggetti_ruoli sr
  JOIN config.tipi_contatti t ON t.codice_interno = 'PRINCIPALE'
 WHERE sr.id = (SELECT cliente_soggetto_ruolo_id FROM _f WHERE k = 'F1');

-- Il preventivo dello stesso mondo, e le tre stampe.
CREATE TEMP TABLE _prev ON COMMIT DROP AS
SELECT p.preventivo_uid
  FROM dbops.fn_pgtap_crea_preventivo('stampa non spedibile', 'DRAFT') p;

CREATE TEMP TABLE _s (k text PRIMARY KEY, documento_generato_id bigint, file_id bigint) ON COMMIT DROP;

INSERT INTO _s
SELECT f.k, s.documento_generato_id, s.file_id
  FROM _f f
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_stampa(
           'FATTURA', f.fattura_id, NULL, (SELECT emittente_fiscale_id FROM _az)) s;

INSERT INTO _s
SELECT 'PREV', s.documento_generato_id, s.file_id
  FROM dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL, (SELECT preventivo_uid FROM _prev),
         (SELECT emittente_fiscale_id FROM _az)) s;

DO $fx$ BEGIN
  IF (SELECT count(*) FROM _s) <> 3 THEN
    RAISE EXCEPTION 'fixture: le tre stampe non sono nate';
  END IF;
  IF config.fn_resolve_email_account(NULL) IS NULL THEN
    RAISE EXCEPTION 'fixture: nessun account di posta acceso da cui spedire';
  END IF;
END $fx$;

CREATE FUNCTION pg_temp.doc(p_k text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT documento_generato_id FROM _s WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.fat(p_k text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT fattura_id FROM _f WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.stato(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$
    SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = p_codice;
$f$;

-- Il primo motivo del gesto, «reason» o '-' se non c'e'.
CREATE FUNCTION pg_temp.gesto(p_doc bigint) RETURNS text
LANGUAGE sql AS $f$
    SELECT COALESCE(script.fn_check_invia_email_documento(p_doc) -> 0 ->> 'reason', '-');
$f$;

-- La superficie: «reason:reason_key», o 'NULL:NULL'.
CREATE FUNCTION pg_temp.superficie(p_doc bigint) RETURNS text
LANGUAGE sql AS $f$
    SELECT COALESCE(v.invia_email_blocco_reason, 'NULL') || ':' || COALESCE(v.invia_email_blocco_reason_key, 'NULL')
      FROM documenti.vw_documenti_generati_azioni v
     WHERE v.documento_generato_id = p_doc;
$f$;

-- La chiamata «bozza dal documento», come testo.
CREATE FUNCTION pg_temp.da_documento(p_doc bigint) RETURNS text
LANGUAGE sql AS $f$
  SELECT format($q$SELECT config.fn_email_bozza_da_documento(%s, 'OPERATORE', 'pgtap oggetto', '<p>pgtap</p>')$q$, p_doc)
$f$;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;
CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

-- ⚠️ La stampa SENZA file, per ultima: clone della stampa di F1. Resta differito
--   il solo vincolo che la rifiuta, fino al ROLLBACK.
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
     WHERE g.id = pg_temp.doc('F1')
    RETURNING id)
INSERT INTO _s SELECT 'F1_SENZA_FILE', n.id, NULL FROM nata n;

SELECT plan(23);

-- ============================================================
-- 1..3. Forma, catalogo, risalita
-- ============================================================
SELECT is(
  (SELECT string_agg(p.proname || ':' || p.prosecdef::text || ':' || p.provolatile::text
                     || ':' || has_function_privilege('public', p.oid, 'EXECUTE')::text,
                     ' ' ORDER BY p.proname)
     FROM pg_proc p
    WHERE p.oid IN ('documenti.fn_documento_generato_superato(bigint)'::regprocedure,
                    'vendite.fn_fattura_inviata_sdi(bigint)'::regprocedure,
                    'script.fn_motivo_stampa_non_spedibile(bigint)'::regprocedure,
                    'script.fn_check_invia_email_documento(bigint)'::regprocedure,
                    'config.fn_check_email_allegato_documento(bigint, bigint, bigint)'::regprocedure)),
  'fn_check_email_allegato_documento:true:s:false fn_check_invia_email_documento:false:s:false '
  || 'fn_documento_generato_superato:false:s:true fn_fattura_inviata_sdi:false:s:true '
  || 'fn_motivo_stampa_non_spedibile:false:s:true',
  '1) predicati e building block INVOKER e STABLE; la check dell''allegato resta DEFINER, chiusa a PUBLIC');

SELECT is(
  (SELECT array_agg(c.codice || ':' || c.classe ORDER BY c.codice)
     FROM config.codici_errore c
     JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
    WHERE c.codice IN ('E_EMAIL_DOCUMENTO_SUPERATO', 'E_EMAIL_FATTURA_NON_INVIATA_SDI')
      AND c.obsoleto_dal IS NULL),
  ARRAY['E_EMAIL_DOCUMENTO_SUPERATO:CONFLITTO_STATO', 'E_EMAIL_FATTURA_NON_INVIATA_SDI:CONFLITTO_STATO'],
  '2) i due codici sono nel catalogo, CONFLITTO_STATO, con la frase');

SELECT is(
  (SELECT array_agg(DISTINCT v.check_funzione || ':' || v.codice ORDER BY v.check_funzione || ':' || v.codice)
     FROM dbops.vw_funzioni_check_codici v
    WHERE v.check_funzione IN ('fn_check_invia_email_documento', 'fn_check_email_allegato_documento')
      AND v.codice IN ('E_EMAIL_DOCUMENTO_SUPERATO', 'E_EMAIL_FATTURA_NON_INVIATA_SDI')),
  ARRAY['fn_check_email_allegato_documento:E_EMAIL_DOCUMENTO_SUPERATO',
        'fn_check_email_allegato_documento:E_EMAIL_FATTURA_NON_INVIATA_SDI',
        'fn_check_invia_email_documento:E_EMAIL_DOCUMENTO_SUPERATO',
        'fn_check_invia_email_documento:E_EMAIL_FATTURA_NON_INVIATA_SDI'],
  '3) i due codici del building block risalgono come motivi di tutte e due le check');

-- ============================================================
-- 4..10. T-1: la fattura non ancora inviata allo SDI
-- ============================================================
SELECT is(
  (SELECT concat_ws('|', m ->> 'codice', m ->> 'reason', m ->> 'reason_key',
                    m -> 'valori' ->> 0 = (SELECT g.titolo FROM documenti.documenti_generati g
                                            WHERE g.id = pg_temp.doc('F1')),
                    (m -> 'dettaglio' ->> 'fattura_id')::bigint = pg_temp.fat('F1'))
     FROM script.fn_motivo_stampa_non_spedibile(pg_temp.doc('F1')) m),
  'E_EMAIL_FATTURA_NON_INVIATA_SDI|FATTURA_NON_INVIATA_SDI|'
  || 'documenti.generati.invia_email_reason.fattura_non_inviata_sdi|t|t',
  '4) T-1: la stampa di una fattura senza tentativi SDI: il motivo, col titolo e la fattura');

SELECT is(
  pg_temp.superficie(pg_temp.doc('F1')),
  'FATTURA_NON_INVIATA_SDI:documenti.generati.invia_email_reason.fattura_non_inviata_sdi',
  '5) la superficie porta il motivo e la sua chiave');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.doc('F1'))),
  'E_EMAIL_FATTURA_NON_INVIATA_SDI',
  '6) il verbo del gesto rifiuta con lo stesso motivo');

-- ⭐ Uno per stato che non vale: il tentativo nasce da inviare e passa per gli
--   stati che NON sono un invio. Una riga per passo, la rilettura dopo.
INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
VALUES (pg_temp.fat('F1'), 1, pg_temp.stato('DA_INVIARE'));
INSERT INTO _id SELECT 'N_DA_INVIARE', (pg_temp.gesto(pg_temp.doc('F1')) = 'FATTURA_NON_INVIATA_SDI')::int;

UPDATE vendite.fatture_sdi SET stato_sdi_id = pg_temp.stato('IN_INVIO') WHERE fattura_id = pg_temp.fat('F1');
INSERT INTO _id SELECT 'N_IN_INVIO', (pg_temp.gesto(pg_temp.doc('F1')) = 'FATTURA_NON_INVIATA_SDI')::int;

UPDATE vendite.fatture_sdi SET stato_sdi_id = pg_temp.stato('SCARTATA') WHERE fattura_id = pg_temp.fat('F1');
INSERT INTO _id SELECT 'N_SCARTATA', (pg_temp.gesto(pg_temp.doc('F1')) = 'FATTURA_NON_INVIATA_SDI')::int;

SELECT is(
  (SELECT string_agg(i.nome || ':' || i.id, ' ' ORDER BY i.nome) FROM _id i WHERE i.nome LIKE 'N\_%'),
  'N_DA_INVIARE:1 N_IN_INVIO:1 N_SCARTATA:1',
  '7) T-1: da inviare, in invio, scartata: la fattura non e'' inviata e la stampa non si spedisce');

UPDATE vendite.fatture_sdi SET stato_sdi_id = pg_temp.stato('INVIATA') WHERE fattura_id = pg_temp.fat('F1');

SELECT is(
  pg_temp.gesto(pg_temp.doc('F1')) || '|' || pg_temp.superficie(pg_temp.doc('F1')),
  '-|NULL:NULL',
  '8) T-1: inviata: il gesto e'' libero e la superficie non ha motivo');

SELECT lives_ok(
  format($do$INSERT INTO _id SELECT 'B1', config.fn_email_bozza_da_documento(%s, 'OPERATORE', 'pgtap oggetto', '<p>pgtap</p>')$do$,
         pg_temp.doc('F1')),
  '9) la bozza della fattura inviata nasce');

SELECT is(
  pg_temp.gesto(pg_temp.doc('PREV')),
  '-',
  '10) la stampa di un preventivo non aspetta lo SDI');

-- ============================================================
-- 11..12. T-3, l'allegato
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT config.fn_email_bozza_allega_documento(%s, %s)$q$,
    pg_temp.i('B1'), (SELECT file_id FROM _s WHERE k = 'F2'))),
  'E_EMAIL_FATTURA_NON_INVIATA_SDI',
  '11) T-3: la stampa di una fattura non inviata non entra come allegato in una bozza');

SELECT is(
  (SELECT string_agg((a.documento_generato_file_id = (SELECT file_id FROM _s WHERE k = 'F1'))::text, ' ')
     FROM config.email_allegato a
    WHERE a.email_outbox_id = pg_temp.i('B1') AND a.origine = 'DOCUMENTO'),
  'true',
  '12) nella bozza resta il solo file della fattura inviata');

-- ============================================================
-- 13..21. S-4: la stampa superata
-- ============================================================
SELECT is(
  documenti.fn_documento_generato_superato(pg_temp.doc('F1')),
  false,
  '13) la stampa non e'' superata');

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
SELECT s.documento_generato_id, 'SUPERATO', 'OK', '{"pgtap": true}'::jsonb
  FROM _s s
 WHERE s.k IN ('F1', 'F2');

SELECT is(
  ARRAY[documenti.fn_documento_generato_superato(pg_temp.doc('F1')),
        documenti.fn_documento_generato_superato(pg_temp.doc('PREV')),
        documenti.fn_documento_generato_superato(NULL)],
  ARRAY[true, false, false],
  '14) S-4: con l''evento SUPERATO la stampa e'' superata; le altre, e NULL, no');

SELECT is(
  pg_temp.gesto(pg_temp.doc('F1')) || '|' || pg_temp.superficie(pg_temp.doc('F1')),
  'SUPERATO|SUPERATO:documenti.generati.invia_email_reason.superato',
  '15) S-4: il gesto dice SUPERATO, e la superficie anche, con la sua chiave');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.da_documento(pg_temp.doc('F1'))),
  'E_EMAIL_DOCUMENTO_SUPERATO',
  '16) S-4: il verbo del gesto rifiuta con E_EMAIL_DOCUMENTO_SUPERATO');

SELECT is(
  pg_temp.gesto(pg_temp.doc('F2')),
  'SUPERATO',
  '17) il superato viene prima dello SDI: la stampa superata di una fattura non inviata dice SUPERATO');

-- ⭐ La terza strada: B1 e' nata quando la stampa era buona.
SELECT is(
  dbops.fn_pgtap_codice_errore(format($q$SELECT config.fn_email_bozza_conferma(%s)$q$, pg_temp.i('B1'))),
  'E_EMAIL_DOCUMENTO_SUPERATO',
  '18) T-3: la bozza aperta prima che la stampa fosse superata non si conferma');

SELECT is(
  (SELECT concat_ws('|', o.stato, o.email_log_id IS NULL,
                    (SELECT count(*) FROM config.email_log l WHERE l.email_outbox_id = o.id))
     FROM config.email_outbox o WHERE o.id = pg_temp.i('B1')),
  'DRAFT|t|0',
  '19) … e resta una bozza, senza riga nel registro');

SELECT config.fn_email_bozza_togli_allegato(a.id)
  FROM config.email_allegato a
 WHERE a.email_outbox_id = pg_temp.i('B1') AND a.origine = 'DOCUMENTO';

SELECT lives_ok(
  format($do$INSERT INTO _id SELECT 'LOG1', config.fn_email_bozza_conferma(%s)$do$, pg_temp.i('B1')),
  '20) T-3: tolto l''allegato superato, la bozza si conferma');

-- La stampa senza file di F1 (inviata): prima dice SENZA_FILE, superata dice SUPERATO.
INSERT INTO _id SELECT 'PRIMA_SENZA_FILE', (pg_temp.gesto(pg_temp.doc('F1_SENZA_FILE')) = 'SENZA_FILE')::int;

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
VALUES (pg_temp.doc('F1_SENZA_FILE'), 'SUPERATO', 'OK', '{"pgtap": true}'::jsonb);

SELECT is(
  pg_temp.i('PRIMA_SENZA_FILE') || '|' || pg_temp.gesto(pg_temp.doc('F1_SENZA_FILE')),
  '1|SUPERATO',
  '21) il superato viene prima del file mancante: la stampa senza file diceva SENZA_FILE, superata dice SUPERATO');

-- ============================================================
-- 22. I bordi del building block
-- ============================================================
SELECT is(
  concat_ws('|',
    script.fn_motivo_stampa_non_spedibile(-1) IS NULL,
    script.fn_motivo_stampa_non_spedibile(pg_temp.doc('PREV')) IS NULL,
    dbops.fn_pgtap_codice_errore($q$SELECT script.fn_motivo_stampa_non_spedibile(NULL)$q$)),
  't|t|E_SCRIPT_CHIAMATA_NON_VALIDA',
  '22) documento che non c''e'' e stampa buona: nessun motivo; documento NULL: chiamata non valida');

-- ============================================================
-- 23. T-3: l'ordine dei motivi nella check dell'allegato
-- ============================================================
-- La stampa di F2 e' superata (14) e la sua fattura non e' inviata. Azienda e
-- controparte giuste sono quelle della bozza B1, nata dalla stampa di F1: stessa
-- azienda, stesso cliente. La check prende i valori della mail come parametri,
-- come glieli passano i due guard.
SELECT is(
  (SELECT concat_ws('|',
            giusta -> 0 ->> 'codice',
            altra_controparte -> 0 ->> 'codice', jsonb_array_length(altra_controparte -> 0 -> 'valori'),
            altra_azienda -> 0 ->> 'codice',     jsonb_array_length(altra_azienda -> 0 -> 'valori'))
     FROM (SELECT config.fn_check_email_allegato_documento(s.file_id, o.emittente_fiscale_id, o.soggetto_ruolo_id) AS giusta,
                  config.fn_check_email_allegato_documento(s.file_id, o.emittente_fiscale_id, -1)                  AS altra_controparte,
                  config.fn_check_email_allegato_documento(s.file_id, NULL, o.soggetto_ruolo_id)                   AS altra_azienda
             FROM config.email_outbox o
            CROSS JOIN _s s
            WHERE o.id = pg_temp.i('B1') AND s.k = 'F2') c),
  'E_EMAIL_DOCUMENTO_SUPERATO|E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE|0|E_EMAIL_ALLEGATO_ALTRA_AZIENDA|0',
  '23) T-3: nella check dell''allegato parla prima l''azienda, poi la controparte, poi la stampa; a chi non e'' della stampa non arriva che e'' superata');

SELECT * FROM finish();
ROLLBACK;
