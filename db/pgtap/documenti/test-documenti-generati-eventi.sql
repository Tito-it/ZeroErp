-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: documenti.documenti_generati_eventi
--   - INSERT eventi ammessi (GENERATO/SCARICATO/RISTAMPA_FEDELE); STORAGE_ORPHAN ritirato
--   - CHECK evento_tipo (set chiuso v1: ANTEPRIMA, RENDER_KO rifiutati)
--   - CHECK esito (OK/KO/WARN)
--   - CHECK messaggio non-vuoto / detail jsonb object
--   - un evento non si modifica e non si cancella (i due codici)
--   - FK documento_generato_id (asserita dal CATALOGO: la chiave inesistente la
--     dice prima la a09 PADRI_ESISTENTI — vedi test 12 e 16)
--   - storico OFF (no provisioning automatico)
--   - default audit popolati su INSERT minimo
-- ------------------------------------------------------------
-- Indice test (1..17):
--  1) Setup: documento generato di riferimento creato
--  2) INSERT evento GENERATO esito=OK passa
--  3) INSERT evento SCARICATO con messaggio passa
--  4) CHECK evento_tipo: STORAGE_ORPHAN non e' piu' un evento (il file orfano sta nel log)
--  5) CHECK evento_tipo: ANTEPRIMA non ammesso in v1 (Decisione 30)
--  6) CHECK evento_tipo: RENDER_KO non ammesso (set chiuso)
--  7) CHECK esito: valore non in (OK,KO,WARN) rifiutato
--  8) CHECK messaggio: stringa solo whitespace rifiutata
--  9) CHECK detail: jsonb non-object (array) rifiutato
-- 10) Un evento non si modifica: E_EVENTO_DOCUMENTO_UPDATE_VIETATA
-- 11) Un evento non si cancella: E_EVENTO_DOCUMENTO_DELETE_VIETATA
-- 12) FK: documento_generato_id dichiarata a catalogo verso documenti_generati
-- 13) Storico OFF: storico.documenti_generati_eventi NON esiste
-- 14) Default audit: data_insert e user_insert popolati su INSERT minimo
-- 15) CHECK evento_tipo: RISTAMPA_FEDELE ammesso, con esito WARN
-- 16) un documento che non esiste: E_PADRE_INESISTENTE, prima della RLS e della FK
-- 17) CHECK evento_tipo: INVIATO_EMAIL ammesso, con esito KO
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⭐ La stampa e' di un preventivo VERO, del mondo dell'operatore in sessione: dal
--   lotto D di brief-db-sorgente-documento-e-riga il guard unico verifica che il
--   documento stampato esista, e la chiave di un preventivo e' il suo uid.
CREATE TEMP TABLE _dg_src AS
SELECT p.preventivo_uid, p.emittente_fiscale_id
  FROM dbops.fn_pgtap_crea_preventivo('dg eventi', 'DRAFT') p;


SELECT plan(17);

-- ============================================================
-- Setup contesto: emittente + template + versione + documento generato
-- ============================================================
CREATE TEMP TABLE tmp_dge_ctx AS
SELECT
  (SELECT emittente_fiscale_id FROM _dg_src)                     AS emittente_id;

-- ⭐ La stampa la costruisce la fixture dbops.fn_pgtap_crea_stampa: il modello
--   dell'azienda col suo verbo di pubblicazione (concede a chi chiama
--   documenti_template_manage) e la stampa col suo PDF principale. Qui la stampa
--   e' la premessa, non l'oggetto del test.
CREATE TEMP TABLE tmp_dge_doc AS
SELECT s.documento_generato_id AS id
  FROM dbops.fn_pgtap_crea_stampa('PREVENTIVO', NULL,
         (SELECT preventivo_uid FROM _dg_src), (SELECT emittente_id FROM tmp_dge_ctx)) s;

-- 1) Pre-condizione setup
SELECT ok(
  (SELECT COUNT(*) FROM tmp_dge_doc) = 1,
  'Setup: documento generato di riferimento creato'
);

-- ============================================================
-- 2) INSERT evento GENERATO esito=OK
-- ============================================================
INSERT INTO documenti.documenti_generati_eventi (
  documento_generato_id, evento_tipo, esito, detail
)
SELECT (SELECT id FROM tmp_dge_doc), 'GENERATO', 'OK',
       jsonb_build_object('size_bytes', 1024);

SELECT is(
  (SELECT COUNT(*)::int FROM documenti.documenti_generati_eventi
    WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
      AND evento_tipo = 'GENERATO'),
  1,
  'INSERT evento GENERATO esito=OK passa'
);

-- ============================================================
-- 3) INSERT evento SCARICATO con messaggio
-- ============================================================
INSERT INTO documenti.documenti_generati_eventi (
  documento_generato_id, evento_tipo, esito, messaggio
)
SELECT (SELECT id FROM tmp_dge_doc), 'SCARICATO', 'OK',
       'Download da utente API';

SELECT is(
  (SELECT messaggio FROM documenti.documenti_generati_eventi
    WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
      AND evento_tipo = 'SCARICATO'),
  'Download da utente API',
  'INSERT evento SCARICATO con messaggio passa'
);

-- ============================================================
-- 4) CHECK evento_tipo: STORAGE_ORPHAN ritirato. Il file orfano nasce quando la
--    stampa non esiste, e documento_generato_id e' NOT NULL: nessuno poteva
--    scriverlo. Il BE lo registra nel log.
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito, user_id, messaggio
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'STORAGE_ORPHAN', 'KO',
           NULL, 'File orfano post-fail commit'$$,
  '23514',
  NULL,
  'CHECK evento_tipo: STORAGE_ORPHAN non e'' piu'' un evento'
);

-- ============================================================
-- 5) CHECK evento_tipo: ANTEPRIMA non ammesso (Decisione 30)
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'ANTEPRIMA', 'OK'$$,
  '23514',
  NULL,
  'CHECK evento_tipo: ANTEPRIMA non ammesso in v1'
);

-- ============================================================
-- 6) CHECK evento_tipo: RENDER_KO non ammesso
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'RENDER_KO', 'KO'$$,
  '23514',
  NULL,
  'CHECK evento_tipo: RENDER_KO non ammesso (set chiuso v1)'
);

-- ============================================================
-- 7) CHECK esito: valore non in (OK,KO,WARN)
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'GENERATO', 'INVALID'$$,
  '23514',
  NULL,
  'CHECK esito: valore non in (OK,KO,WARN) rifiutato'
);

-- ============================================================
-- 8) CHECK messaggio: stringa solo whitespace
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito, messaggio
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'GENERATO', 'OK', '   '$$,
  '23514',
  NULL,
  'CHECK messaggio: stringa solo whitespace rifiutata'
);

-- ============================================================
-- 9) CHECK detail: jsonb non-object (array)
-- ============================================================
SELECT throws_ok(
  $$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito, detail
    )
    SELECT (SELECT id FROM tmp_dge_doc), 'GENERATO', 'OK', '[]'::jsonb$$,
  '23514',
  NULL,
  'CHECK detail: jsonb non-object (array) rifiutato'
);

-- ============================================================
-- 10) Un evento non si modifica: E_EVENTO_DOCUMENTO_UPDATE_VIETATA
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore($$UPDATE documenti.documenti_generati_eventi
       SET messaggio = 'modificato'
     WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
       AND evento_tipo = 'SCARICATO'$$),
  'E_EVENTO_DOCUMENTO_UPDATE_VIETATA',
  '10) un evento non si modifica: E_EVENTO_DOCUMENTO_UPDATE_VIETATA'
);

-- ============================================================
-- 11) Un evento non si cancella: E_EVENTO_DOCUMENTO_DELETE_VIETATA
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore($$DELETE FROM documenti.documenti_generati_eventi
     WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
       AND evento_tipo = 'GENERATO'$$),
  'E_EVENTO_DOCUMENTO_DELETE_VIETATA',
  '11) un evento non si cancella: E_EVENTO_DOCUMENTO_DELETE_VIETATA'
);

-- ============================================================
-- 12) FK documento_generato_id -> documenti_generati
--
-- ⛔ SI ASSERISCE DAL CATALOGO, e non provando a violarla. Fino al
--   2026-09-10 questo test faceva un INSERT con `documento_generato_id =
--   999999999` e pretendeva `23503`. Da quando la tabella e' in RLS
--   (slice 20260910-31..34) quell'INSERT prende **42501**: la `WITH CHECK`
--   risale a un documento che non esiste, l'adattatore risponde `false`, e
--   il perimetro parla PRIMA che la foreign key possa dire la sua.
--
-- ⭐ E' la forma nota del guard che oscura il vincolo, in versione row level
--   security — e non e' riparabile costruendo il caso: **un id inesistente e'
--   fuori dal perimetro di chiunque**, per definizione. Non esiste un contesto
--   in cui la FK torni a parlare, salvo girare come owner, che vorrebbe dire
--   non esercitare nessuna policy.
--
-- ⇒ La copertura si spezza in due: qui la FK si asserisce dove e' **scritta**
--   (il catalogo, che non dipende dal ruolo di chi guarda), e il comportamento
--   che l'applicazione vede davvero diventa il test 16.
--
-- ⭐ Dal 2026-12-03 (brief-db-padre-inesistente-prima-della-fk) a un id
--   inesistente non risponde piu' il perimetro: la a09 PADRI_ESISTENTI (BEFORE)
--   legge il padre fuori dalla RLS, come la FK, e parla prima della WITH CHECK.
--   Inesistente e fuori perimetro hanno due risposte diverse per scelta
--   (Q-PI-4 (a)). Il documento di un'altra azienda, che esiste, resta al
--   perimetro: lo prova rls/test-rls-documenti-satelliti.
-- ============================================================
SELECT is(
  (SELECT c.confrelid::regclass::text
     FROM pg_constraint c
    WHERE c.conrelid = 'documenti.documenti_generati_eventi'::regclass
      AND c.contype  = 'f'
      AND c.conkey   = ARRAY[(SELECT a.attnum FROM pg_attribute a
                               WHERE a.attrelid = 'documenti.documenti_generati_eventi'::regclass
                                 AND a.attname  = 'documento_generato_id')]::smallint[]),
  'documenti.documenti_generati',
  'FK: documento_generato_id dichiarata a catalogo verso documenti_generati'
);

-- ============================================================
-- 13) Storico OFF: storico.documenti_generati_eventi NON esiste
-- ============================================================
SELECT is(
  to_regclass('storico.documenti_generati_eventi'),
  NULL,
  'Storico OFF: storico.documenti_generati_eventi non provisionato'
);

-- ============================================================
-- 14) Default audit popolati su INSERT minimo
-- ============================================================
SELECT ok(
  (SELECT data_insert IS NOT NULL AND user_insert IS NOT NULL
     FROM documenti.documenti_generati_eventi
    WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
      AND evento_tipo = 'GENERATO'),
  'Default audit: data_insert e user_insert popolati su INSERT minimo'
);

-- ============================================================
-- 15) RISTAMPA_FEDELE ammesso, con esito WARN
--
-- La ristampa fedele ri-produce un documento dallo snapshot congelato e NON
-- crea righe in `documenti_generati`: l'evento e' la sua UNICA scrittura
-- (20260803-04). Va presidiato che il valore sia ammesso, altrimenti il CHECK
-- lo rifiuta e il servizio si limita a loggare — un rosso che si vede solo nei
-- log, cioe' uno che si smette di guardare.
--
-- `WARN` e' il caso normale, non l'eccezione: significa «fedele nel contenuto,
-- non nei byte» (decisione Tid, brief ristampa fedele §8.2) e capita ogni volta
-- che il motore di render cambia fra l'emissione e la ristampa.
-- ============================================================
INSERT INTO documenti.documenti_generati_eventi (
  documento_generato_id, evento_tipo, esito, messaggio, detail
)
SELECT (SELECT id FROM tmp_dge_doc), 'RISTAMPA_FEDELE', 'WARN',
       'Ristampa fedele: contenuto identico, byte diversi',
       jsonb_build_object('pdf_hash_match', false);

SELECT is(
  (SELECT COUNT(*)::int FROM documenti.documenti_generati_eventi
    WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
      AND evento_tipo = 'RISTAMPA_FEDELE'
      AND esito = 'WARN'
      AND (detail->>'pdf_hash_match')::boolean IS FALSE),
  1,
  'CHECK evento_tipo: RISTAMPA_FEDELE ammesso, con esito WARN'
);

-- ============================================================
-- 16) Un documento che non esiste: E_PADRE_INESISTENTE
--
-- ⭐ Fino al 2026-12-03 qui si asseriva 42501: la WITH CHECK risaliva a un
--   documento che non esiste e il perimetro parlava prima della FK. Ora parla
--   prima la a09 PADRI_ESISTENTI, che legge il padre fuori dalla RLS come la FK
--   (brief-db-padre-inesistente-prima-della-fk; Q-PI-4 (a): inesistente e
--   fuori perimetro sono due risposte, per scelta). Il documento di un'altra
--   azienda resta al perimetro: rls/test-rls-documenti-satelliti.
--
-- ⛔ Il verso positivo che lo tiene onesto e' gia' nel file: i test 2, 3 e 4
--   inseriscono sul documento del setup e PASSANO.
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore($$INSERT INTO documenti.documenti_generati_eventi (
      documento_generato_id, evento_tipo, esito
    )
    VALUES ((SELECT COALESCE(max(d.id), 0) + 1000000 FROM documenti.documenti_generati d), 'GENERATO', 'OK')$$),
  'E_PADRE_INESISTENTE',
  '16) un documento che non esiste: E_PADRE_INESISTENTE, prima della RLS e della FK'
);

-- ============================================================
-- 17) INVIATO_EMAIL ammesso, con esito KO
--
-- L'invio per posta di una stampa entra nella sua storia quando arriva al suo
-- esito, e anche l'invio fallito e' un fatto della stampa: KO e' il caso che
-- un vocabolario pensato sul solo «spedito» lascerebbe fuori.
-- ============================================================
INSERT INTO documenti.documenti_generati_eventi (
  documento_generato_id, evento_tipo, esito, messaggio
)
SELECT (SELECT id FROM tmp_dge_doc), 'INVIATO_EMAIL', 'KO',
       'Invio per posta fallito';

SELECT is(
  (SELECT COUNT(*)::int FROM documenti.documenti_generati_eventi
    WHERE documento_generato_id = (SELECT id FROM tmp_dge_doc)
      AND evento_tipo = 'INVIATO_EMAIL'
      AND esito = 'KO'),
  1,
  'CHECK evento_tipo: INVIATO_EMAIL ammesso, con esito KO'
);

SELECT * FROM finish();
ROLLBACK;
