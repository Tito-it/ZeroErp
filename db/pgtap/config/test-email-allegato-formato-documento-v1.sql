-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: gli allegati di una mail — il formato ammesso, e la stampa allegata che
--   dev'essere dell'azienda e della controparte della mail, nei due versi.
--   config.trgfn_email_allegato_guard_formato,
--   config.trgfn_email_allegato_guard_documento,
--   config.trgfn_email_outbox_guard_allegati_documento,
--   config.fn_check_email_allegato_documento.
-- ChangeSet: 20261219-46, -48, -50
-- Brief: brief-db-email-documenti-stampati lotto E (D-14, V14; T2, T3)
--
-- Elenco test (plan 18):
--   1) forma: i tre trigger montati, con le funzioni e gli eventi giusti
--   2) catalogo: i tre codici, con la classe
--   3) formato: un tipo MIME fuori lista e' rifiutato alla nascita
--   4) formato: la frase porta il nome del file e il formato
--   5) formato: le maiuscole non contano
--   6) formato: in modifica, il tipo MIME cambiato in uno fuori lista e' rifiutato
--   7) ⭐ T3: la stampa del documento della controparte della mail si allega
--   8) ⭐ T3: la stampa del documento di un'altra controparte e' rifiutata
--   9) ⭐ T3: la stampa di un documento SENZA controparte si allega
--  10) T3: la mail senza controparte non porta la stampa di un documento che ne ha una
--  11) ⭐ T2: la check, per un'altra azienda -> E_EMAIL_ALLEGATO_ALTRA_AZIENDA
--  12) ⭐ T2: la check, per una mail senza azienda (di sistema) -> lo stesso codice
--  13) l'azienda si giudica per prima: altra azienda E altra controparte -> un motivo solo
--  14) il file che non esiste non ha motivi: lo dice la chiave esterna
--  15) ⭐ l'altro verso: la bozza non cambia controparte lasciando indietro la stampa
--  16) ⭐ l'altro verso: la bozza non cambia azienda lasciando indietro la stampa
--  17) la bozza senza stampe allegate cambia controparte
--  18) presidio: ogni codice che la check nomina e' a catalogo
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un'azienda col suo operatore, due preventivi di due
--    clienti diversi, un inventario (un documento senza controparte), le loro
--    stampe. Dal DB si legge solo il catalogo.
--  - ⚠️ I due casi «altra azienda» (11, 12) si provano sulla CHECK e non con un
--    INSERT: la stampa di un'altra azienda e la mail di sistema l'operatore di
--    contesto non le scrive, e il rifiuto verrebbe dalla row level security prima
--    che dal guard. La check e' SECURITY DEFINER proprio per quello. Il caso 16
--    la prova dal trigger, sul verso della bozza.
-- ------------------------------------------------------------

BEGIN;

-- Il mondo PRIMA del contesto: l'azienda col suo operatore, e una seconda azienda.
CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

CREATE TEMP TABLE _altra ON COMMIT DROP AS
SELECT e.emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente() e;

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

-- Due documenti di due controparti, e uno senza controparte.
CREATE TEMP TABLE _doc ON COMMIT DROP AS
SELECT 'P1'::text AS nome, p.preventivo_uid, p.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_preventivo('email allegato P1', 'DRAFT') p
UNION ALL
SELECT 'P2', p.preventivo_uid, p.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_preventivo('email allegato P2', 'DRAFT') p;

-- ⚠️ La fixture deve dare due clienti DIVERSI, o i casi 8 e 15 sarebbero verdi a vuoto.
DO $due$ BEGIN
  IF (SELECT count(DISTINCT cliente_soggetto_ruolo_id) FROM _doc) <> 2 THEN
    RAISE EXCEPTION 'fixture: i due preventivi hanno la stessa controparte';
  END IF;
END $due$;

CREATE TEMP TABLE _inv ON COMMIT DROP AS
SELECT dbops.fn_pgtap_crea_inventario(
           dbops.fn_pgtap_crea_magazzino('PGT-EMAIL-ALL')) AS inventario_id;

CREATE TEMP TABLE _stampa (nome text PRIMARY KEY, file_id bigint) ON COMMIT DROP;
INSERT INTO _stampa
SELECT d.nome, s.file_id
  FROM _doc d
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL, d.preventivo_uid, (SELECT emittente_fiscale_id FROM _az)) s;
INSERT INTO _stampa
SELECT 'INV', s.file_id
  FROM dbops.fn_pgtap_crea_stampa(
         'INVENTARIO', (SELECT inventario_id FROM _inv), NULL,
         (SELECT emittente_fiscale_id FROM _az)) s;

CREATE FUNCTION pg_temp.ruolo(p_doc text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT cliente_soggetto_ruolo_id FROM _doc WHERE nome = p_doc $f$;

CREATE FUNCTION pg_temp.file(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT file_id FROM _stampa WHERE nome = p_nome $f$;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;

-- Una bozza OPERATORE dell'operatore di contesto, con la controparte data (o nessuna).
CREATE FUNCTION pg_temp.bozza(p_nome text, p_ruolo bigint) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE v_id bigint;
BEGIN
  INSERT INTO config.email_outbox
      (destinatario, oggetto, corpo_html, ambito, emittente_fiscale_id,
       creato_da_user_id, soggetto_ruolo_id)
  VALUES ('pgtap@example.invalid', 'pgtap ' || p_nome, '<p/>', 'OPERATORE',
          (SELECT emittente_fiscale_id FROM _az), (SELECT auth_user_id FROM _az), p_ruolo)
  RETURNING id INTO v_id;
  INSERT INTO _id VALUES (p_nome, v_id);
  RETURN v_id;
END $f$;

CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

-- L'INSERT di un file caricato, col tipo MIME dato.
CREATE FUNCTION pg_temp.caricato(p_bozza text, p_nome_file text, p_mime text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format(
    $i$INSERT INTO config.email_allegato
           (email_outbox_id, nome_file, mime_type, dimensione_bytes, origine, file_path)
       VALUES (%s, %L, %L, 1024, 'UPLOAD', %L)$i$,
    pg_temp.i(p_bozza), p_nome_file, p_mime, 'pgtap/' || p_nome_file)
$f$;

-- L'INSERT di un allegato che cita il file di una stampa.
CREATE FUNCTION pg_temp.stampa(p_bozza text, p_stampa text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format(
    $i$INSERT INTO config.email_allegato
           (email_outbox_id, nome_file, mime_type, dimensione_bytes, origine,
            documento_generato_file_id)
       VALUES (%s, %L, 'application/pdf', 1024, 'DOCUMENTO', %s)$i$,
    pg_temp.i(p_bozza), 'stampa ' || p_stampa || '.pdf', pg_temp.file(p_stampa))
$f$;

SELECT pg_temp.bozza('B_P1', pg_temp.ruolo('P1'));
SELECT pg_temp.bozza('B_SENZA', NULL);
SELECT pg_temp.bozza('B_LIBERA', pg_temp.ruolo('P1'));

SELECT plan(18);

-- ============================================================
-- 1..2. Forma e catalogo
-- ============================================================
-- I trigger si cercano per FUNZIONE: il nome dice la fase, e si asserisce.
SELECT is(
  (SELECT string_agg(c.relname || ':' || t.tgname || ':' || p.proname, ' ' ORDER BY t.tgname)
     FROM pg_trigger t
     JOIN pg_class c ON c.oid = t.tgrelid
     JOIN pg_namespace nc ON nc.oid = c.relnamespace
     JOIN pg_proc p ON p.oid = t.tgfoid
     JOIN pg_namespace np ON np.oid = p.pronamespace
    WHERE NOT t.tgisinternal
      AND nc.nspname = 'config' AND np.nspname = 'config'
      AND p.proname IN ('trgfn_email_allegato_guard_formato',
                        'trgfn_email_allegato_guard_documento',
                        'trgfn_email_outbox_guard_allegati_documento')),
  'email_allegato:trg_email_allegato_a10_guard_documento_ins_upd:trgfn_email_allegato_guard_documento '
  || 'email_allegato:trg_email_allegato_a10_guard_formato_ins_upd:trgfn_email_allegato_guard_formato '
  || 'email_outbox:trg_email_outbox_a10_guard_allegati_documento_upd:trgfn_email_outbox_guard_allegati_documento',
  '1) i tre guard sono montati una volta, in a10, sulle tabelle giuste');

SELECT is(
  (SELECT string_agg(c.codice || ':' || c.classe, ' ' ORDER BY c.codice)
     FROM config.codici_errore c
    WHERE c.codice IN ('E_EMAIL_FORMATO_NON_AMMESSO', 'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
                       'E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE')
      AND c.obsoleto_dal IS NULL),
  'E_EMAIL_ALLEGATO_ALTRA_AZIENDA:DATO_ERRATO E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE:DATO_ERRATO '
  || 'E_EMAIL_FORMATO_NON_AMMESSO:DATO_ERRATO',
  '2) i tre codici sono a catalogo, DATO_ERRATO, vivi');

-- ============================================================
-- 3..6. Il formato
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.caricato('B_P1', 'programma.exe', 'application/x-msdownload')),
  'E_EMAIL_FORMATO_NON_AMMESSO',
  '3) un tipo MIME fuori dalla lista e'' rifiutato alla nascita');

SELECT throws_like(
  pg_temp.caricato('B_P1', 'programma.exe', 'application/x-msdownload'),
  'Il file programma.exe non si allega: il formato application/x-msdownload%',
  '4) la frase porta il nome del file e il formato');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.caricato('B_P1', 'maiuscolo.pdf', 'APPLICATION/PDF')),
  NULL,
  '5) il tipo MIME si confronta senza distinguere le maiuscole');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $u$UPDATE config.email_allegato SET mime_type = 'application/x-msdownload'
        WHERE email_outbox_id = %s AND nome_file = 'maiuscolo.pdf'$u$, pg_temp.i('B_P1'))),
  'E_EMAIL_FORMATO_NON_AMMESSO',
  '6) in modifica, il solo tipo MIME cambiato in uno fuori lista e'' rifiutato');

-- ============================================================
-- 7..10. T3 — la controparte
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.stampa('B_P1', 'P1')),
  NULL,
  '7) la stampa del documento della controparte della mail si allega');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.stampa('B_P1', 'P2')),
  'E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE',
  '8) la stampa del documento di un''altra controparte e'' rifiutata');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.stampa('B_P1', 'INV')),
  NULL,
  '9) la stampa di un documento senza controparte si allega');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.stampa('B_SENZA', 'P1')),
  'E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE',
  '10) la mail senza controparte non porta la stampa di un documento che ne ha una');

-- ============================================================
-- 11..14. T2 — l'azienda, sulla check
-- ============================================================
SELECT is(
  config.fn_check_email_allegato_documento(
      pg_temp.file('P1'), (SELECT emittente_fiscale_id FROM _altra), pg_temp.ruolo('P1'))
    -> 0 ->> 'codice',
  'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
  '11) la stampa di un''altra azienda non si allega, anche con la controparte giusta');

-- ⭐ NULL contro un valore: con <> il confronto lascerebbe passare.
SELECT is(
  config.fn_check_email_allegato_documento(pg_temp.file('P1'), NULL, pg_temp.ruolo('P1'))
    -> 0 ->> 'codice',
  'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
  '12) una mail senza azienda, come quelle di sistema, non porta la stampa di nessuno');

SELECT is(
  config.fn_check_email_allegato_documento(
      pg_temp.file('P1'), (SELECT emittente_fiscale_id FROM _altra), pg_temp.ruolo('P2')),
  jsonb_build_array(jsonb_build_object('codice', 'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
                                       'valori', '[]'::jsonb)),
  '13) altra azienda e altra controparte insieme: un motivo solo, l''azienda, e nessun valore del documento');

SELECT is(
  config.fn_check_email_allegato_documento(
      -1, (SELECT emittente_fiscale_id FROM _az), pg_temp.ruolo('P1')),
  '[]'::jsonb,
  '14) il file che non esiste non ha motivi: lo dice la chiave esterna');

-- ============================================================
-- 15..17. L'altro verso: la bozza che cambia
-- ============================================================
-- B_P1 porta la stampa di P1 (caso 7) e quella dell'inventario (caso 9).
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $u$UPDATE config.email_outbox SET soggetto_ruolo_id = %s WHERE id = %s$u$,
    pg_temp.ruolo('P2'), pg_temp.i('B_P1'))),
  'E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE',
  '15) la bozza non cambia controparte lasciando indietro la stampa di quella di prima');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $u$UPDATE config.email_outbox SET emittente_fiscale_id = %s WHERE id = %s$u$,
    (SELECT emittente_fiscale_id FROM _altra), pg_temp.i('B_P1'))),
  'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
  '16) la bozza non cambia azienda lasciando indietro le stampe dell''azienda di prima');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $u$UPDATE config.email_outbox SET soggetto_ruolo_id = %s WHERE id = %s$u$,
    pg_temp.ruolo('P2'), pg_temp.i('B_LIBERA'))),
  NULL,
  '17) la bozza senza stampe allegate cambia controparte');

-- ============================================================
-- 18. Presidio: i codici della check
-- ============================================================
SELECT is_empty(
  $q$SELECT m[1] AS codice
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      CROSS JOIN LATERAL regexp_matches(p.prosrc, '''(E_[A-Z_]+)''', 'g') AS m
      WHERE n.nspname = 'config' AND p.proname = 'fn_check_email_allegato_documento'
        AND NOT EXISTS (SELECT 1 FROM config.codici_errore c
                         WHERE c.codice = m[1] AND c.obsoleto_dal IS NULL)$q$,
  '18) ogni codice che la check nomina e'' a catalogo');

SELECT * FROM finish();

ROLLBACK;
