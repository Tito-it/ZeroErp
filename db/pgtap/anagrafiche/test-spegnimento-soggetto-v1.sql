-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Lo spegnimento del soggetto e il contatto obbligatorio.
-- Brief: brief-db-spegnimento-del-soggetto §5 (decisioni di Tid del
-- 2026-12-01/02). ChangeSet 20261201-16 … -29, e il mirror delle eccezioni
-- ATTIVO (20260925-49, colonna solo_blocco).
--
-- ⚠️ I casi dello spegnimento contano sui trigger GENERATI dall'automazione
--   ATTIVO dopo le eccezioni nuove (le parti del soggetto senza block, il
--   ruolo con il solo require). In CI li genera la passata ci_apply, prima
--   dei pgTAP; su sviluppo il giro dopo la migrazione. I test 1-2 lo
--   dicono per primi: se sono rossi, gli altri sono rossi per quello.
-- ⚠️ La concorrenza non si costruisce in una sessione sola: i due lucchetti
--   (il contatto che se ne va, il predefinito che nasce) si provano sulla
--   FORMA (test 5). Lo stesso per la sincronizzazione dell'accesso
--   (test 6): costruire una veste del portale su un fornitore e' fuori
--   dalle fabbriche di oggi.
-- ⛔ La fixture si costruisce: soggetti nuovi dai builder, nessuna riga
--   pescata.
--
-- Elenco test (plan 19):
--   La forma
--    1) il registro delle eccezioni: le quattro parti del soggetto piene,
--       il ruolo solo_blocco
--    2) sul soggetto restano i block di istanze, pratiche, risorse umane e
--       titoli IVA, e nessun altro di anagrafiche
--    3) soggetti.default_contatto_id non c'e' piu'
--    4) il contatto obbligatorio sul soggetto si giudica solo alla nascita
--    5) i due lucchetti: FOR NO KEY UPDATE sul soggetto
--    6) la sincronizzazione dell'accesso sul cambio di attivo del soggetto
--   Lo spegnimento (soggetto A con un vettore)
--    7) un ruolo acceso ferma lo spegnimento: E_SOGGETTO_RUOLI_ACCESI
--    8) ... la frase dice quanti e quali
--    9) spento il vettore, il soggetto si spegne coi suoi contatti,
--       indirizzi e dati societari
--   10) il vettore non si riaccende sul soggetto spento:
--       E_RUOLO_SOGGETTO_SPENTO
--   11) il contatto del soggetto spento resta modificabile
--   12) si riaccendono il soggetto, poi il vettore
--   13) un cliente (ruolo senza interruttore) ferma lo spegnimento
--   Il contatto obbligatorio (soggetto C, un contatto del soggetto e uno
--   del fornitore)
--   14) l'ultimo contatto del contesto del soggetto si cancella, se ce ne
--       sono altrove (prima: la FK del puntatore, 23503)
--   15) ... e la vista non da' piu' un predefinito del soggetto
--   16) l'ultimo contatto del soggetto non si cancella:
--       E_SOGGETTO_NO_CONTATTI
--   17) si sostituisce nella stessa transazione
--   Il predefinito che si sposta (soggetto D)
--   18) il predefinito del soggetto passa al suo ruolo: la vista non lo da'
--       piu' come predefinito del soggetto (prima il puntatore restava)
--   19) la vista da' il predefinito del soggetto, letto dal contatto
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(19);

-- L'esito di un'istruzione: 'ok'; per un errore di dominio il codice e il
-- campo; per ogni altro errore lo SQLSTATE e il vincolo.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_campo  text;
    v_stato  text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME, v_campo = COLUMN_NAME,
                            v_stato = RETURNED_SQLSTATE;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice || '/' || COALESCE(NULLIF(v_campo, ''), '-');
    END IF;
    RETURN v_stato || '/' || COALESCE(NULLIF(v_codice, ''), '-');
END;
$f$;

CREATE FUNCTION pg_temp.frase(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_msg text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    RETURN v_msg;
END;
$f$;

-- Un contatto nuovo dal verbo, col suo id; il tipo e' uno che il soggetto
-- non usa ancora.
CREATE FUNCTION pg_temp.contatto(p_soggetto uuid, p_sr bigint, p_nome text) RETURNS bigint
LANGUAGE sql AS $f$
    SELECT (anagrafiche.fn_crea_contatto(
                p_soggetto, p_sr,
                jsonb_build_object(
                    'nominativo', p_nome,
                    'tipo_contatto_id',
                    (SELECT t.id FROM config.tipi_contatti t
                      WHERE t.id NOT IN (SELECT c.tipo_contatto_id FROM anagrafiche.contatti c
                                          WHERE c.soggetto_id = p_soggetto
                                            AND c.tipo_contatto_id IS NOT NULL)
                      ORDER BY t.id LIMIT 1))) ->> 'id')::bigint
$f$;

-- I trigger ATTIVO, con gli argomenti decodificati (come
-- dbops/test-automazione-attivo-eccezioni-v1).
CREATE TEMP TABLE _trg AS
SELECT cn.nspname || '.' || c.relname AS rel,
       p.proname,
       string_to_array(rtrim(encode(t.tgargs, 'escape'), '\000'), '\000') AS a
  FROM pg_trigger t
  JOIN pg_class c      ON c.oid = t.tgrelid
  JOIN pg_namespace cn ON cn.oid = c.relnamespace
  JOIN pg_proc p       ON p.oid = t.tgfoid
  JOIN pg_namespace n  ON n.oid = p.pronamespace
 WHERE NOT t.tgisinternal
   AND n.nspname = 'dbops'
   AND p.proname IN ('trgfn_child_requires_active_parent', 'trgfn_prevent_deactivate_if_children');

-- ============================================================
-- Fixture
-- ============================================================
-- A: un vettore acceso. B: un cliente. C: un contatto del soggetto e uno del
-- fornitore. D: il solo contatto del soggetto, e un ruolo fornitore senza.
CREATE TEMP TABLE _f AS
SELECT a.id AS a_id, b.id AS b_id, c.id AS c_id, d.id AS d_id
  FROM (SELECT dbops.fn_pgtap_crea_soggetto_pg('Spegnimento A pgTAP') AS id) a,
       (SELECT dbops.fn_pgtap_crea_soggetto_pg('Spegnimento B pgTAP') AS id) b,
       (SELECT dbops.fn_pgtap_crea_soggetto_pg('Spegnimento C pgTAP') AS id) c,
       (SELECT dbops.fn_pgtap_crea_soggetto_pg('Spegnimento D pgTAP') AS id) d;

ALTER TABLE _f
  ADD COLUMN a_vt bigint, ADD COLUMN c_fo bigint, ADD COLUMN d_fo bigint,
  ADD COLUMN a_c_sogg bigint, ADD COLUMN c_c_sogg bigint, ADD COLUMN c_c_fo bigint,
  ADD COLUMN d_c_sogg bigint;

UPDATE _f SET a_vt = dbops.fn_pgtap_crea_soggetto_ruolo(a_id, 'VT'),
              c_fo = dbops.fn_pgtap_crea_soggetto_ruolo(c_id, 'FO'),
              d_fo = dbops.fn_pgtap_crea_soggetto_ruolo(d_id, 'FO');
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(b_id, 'CL') FROM _f;

-- i builder rimettono IMMEDIATE: si ridice
SET CONSTRAINTS ALL IMMEDIATE;

INSERT INTO anagrafiche.vettori (soggetto_ruolo_id, descrizione)
SELECT a_vt, 'Vettore spegnimento pgTAP' FROM _f;

UPDATE _f SET
    a_c_sogg = (SELECT k.id FROM anagrafiche.contatti k WHERE k.soggetto_id = a_id
                   AND k.soggetto_ruolo_id IS NULL AND k.is_default),
    c_c_sogg = (SELECT k.id FROM anagrafiche.contatti k WHERE k.soggetto_id = c_id
                   AND k.soggetto_ruolo_id IS NULL AND k.is_default),
    d_c_sogg = (SELECT k.id FROM anagrafiche.contatti k WHERE k.soggetto_id = d_id
                   AND k.soggetto_ruolo_id IS NULL AND k.is_default);
UPDATE _f SET c_c_fo = pg_temp.contatto(c_id, c_fo, 'Contatto fornitore C pgTAP');

-- ============================================================
-- 1-6) La forma
-- ============================================================
SELECT is(
    (SELECT array_agg(e.tabella_figlia || ':' || e.solo_blocco::text ORDER BY e.tabella_figlia)
       FROM dbops.automazione_attivo_eccezioni e
      WHERE e.schema_figlia = 'anagrafiche'
        AND e.colonna_fk = 'soggetto_id'
        AND e.tabella_figlia IN ('contatti', 'dati_societari', 'indirizzi_soggetti',
                                 'soggetti_conti_bancari', 'soggetti_ruoli', 'soggetti_titoli_iva')),
    ARRAY['contatti:false', 'dati_societari:false', 'indirizzi_soggetti:false',
          'soggetti_conti_bancari:false', 'soggetti_ruoli:true'],
    '1) eccezioni ATTIVO: le quattro parti del soggetto piene, il ruolo solo_blocco, i titoli IVA no');

SELECT is(
    (SELECT array_agg(t.a[1] || '.' || t.a[2] ORDER BY t.a[1], t.a[2])
       FROM _trg t
      WHERE t.proname = 'trgfn_prevent_deactivate_if_children'
        AND t.rel = 'anagrafiche.soggetti'
        AND t.a[1] IN ('anagrafiche', 'pratiche')),
    ARRAY['anagrafiche.istanze_utilities', 'anagrafiche.risorse_umane',
          'anagrafiche.soggetti_titoli_iva', 'pratiche.pratiche'],
    '2) sul soggetto restano i block di istanze, risorse umane, titoli IVA e pratiche');

SELECT hasnt_column('anagrafiche', 'soggetti', 'default_contatto_id',
    '3) soggetti.default_contatto_id non c''e'' piu''');

SELECT is(
    (SELECT string_agg(t.tgname || ':' || (t.tgtype & 28)::text, ',' ORDER BY t.tgname)
       FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.soggetti'::regclass
        AND t.tgfoid = 'anagrafiche.trgfn_soggetti_guard_soggetto_contatti'::regproc),
    -- 4 = INSERT; 8 = DELETE e 16 = UPDATE assenti
    'trg_soggetti_def_guard_soggetto_contatti_ins:4',
    '4) il contatto obbligatorio sul soggetto si giudica solo alla nascita');

SELECT is(
    (SELECT array_agg(p.proname::text ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti'::regproc,
                      'anagrafiche.trgfn_contatti_set_default_contatto'::regproc)
        AND pg_get_functiondef(p.oid) ~ 'FROM anagrafiche\.soggetti s\s+WHERE s\.id = (OLD|NEW)\.soggetto_id\s+FOR NO KEY UPDATE'),
    ARRAY['trgfn_contatti_guard_soggetto_senza_contatti', 'trgfn_contatti_set_default_contatto'],
    '5) i due lucchetti: la riga del soggetto FOR NO KEY UPDATE');

SELECT ok(
    (SELECT pg_get_triggerdef(t.oid) LIKE '%AFTER UPDATE ON anagrafiche.soggetti%WHEN ((old.attivo IS DISTINCT FROM new.attivo))%'
       FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.soggetti'::regclass
        AND t.tgfoid = 'anagrafiche.trgfn_soggetti_sync_auth_user_active'::regproc),
    '6) la sincronizzazione dell''accesso scatta sul cambio di attivo del soggetto');

-- ============================================================
-- 7-13) Lo spegnimento
-- ============================================================
SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT a_id FROM _f))),
    'E_SOGGETTO_RUOLI_ACCESI/attivo',
    '7) un vettore acceso ferma lo spegnimento del soggetto');

SELECT matches(
    pg_temp.frase(format('UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT a_id FROM _f))),
    '1 ruoli accesi \(Vettore\)',
    '8) ... la frase dice quanti e quali');

UPDATE anagrafiche.vettori SET attivo = false WHERE soggetto_ruolo_id = (SELECT a_vt FROM _f);

SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT a_id FROM _f))),
    'ok',
    '9) spento il vettore, il soggetto si spegne coi suoi contatti, indirizzi e dati societari');

SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.vettori SET attivo = true WHERE soggetto_ruolo_id = %s', (SELECT a_vt FROM _f))),
    'E_RUOLO_SOGGETTO_SPENTO/attivo',
    '10) il vettore non si riaccende sul soggetto spento');

SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.contatti SET nominativo = %L WHERE id = %s',
                         'Contatto A corretto pgTAP', (SELECT a_c_sogg FROM _f))),
    'ok',
    '11) il contatto del soggetto spento resta modificabile');

SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.soggetti SET attivo = true WHERE id = %L', (SELECT a_id FROM _f)))
    || '|' ||
    pg_temp.esito(format('UPDATE anagrafiche.vettori SET attivo = true WHERE soggetto_ruolo_id = %s', (SELECT a_vt FROM _f))),
    'ok|ok',
    '12) si riaccendono il soggetto, poi il vettore');

SELECT is(
    pg_temp.esito(format('UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT b_id FROM _f))),
    'E_SOGGETTO_RUOLI_ACCESI/attivo',
    '13) un cliente, che non ha interruttore, ferma lo spegnimento');

-- ============================================================
-- 14-17) Il contatto obbligatorio
-- ============================================================
SELECT is(
    pg_temp.esito(format('DELETE FROM anagrafiche.contatti WHERE id = %s', (SELECT c_c_sogg FROM _f))),
    'ok',
    '14) l''ultimo contatto del contesto del soggetto si cancella, se il soggetto ne ha altrove');

SELECT is(
    (SELECT v.default_contatto_id FROM anagrafiche.vw_soggetti_ruoli_dettaglio v
      WHERE v.soggetto_ruolo_id = (SELECT c_fo FROM _f)),
    NULL::bigint,
    '15) ... e la vista non da'' piu'' un predefinito del soggetto');

SELECT is(
    pg_temp.esito(format('DELETE FROM anagrafiche.contatti WHERE id = %s', (SELECT c_c_fo FROM _f))),
    'E_SOGGETTO_NO_CONTATTI/-',
    '16) l''ultimo contatto del soggetto non si cancella');

SET CONSTRAINTS ALL DEFERRED;
DELETE FROM anagrafiche.contatti WHERE id = (SELECT c_c_fo FROM _f);
SELECT pg_temp.contatto(c_id, NULL, 'Contatto sostituto C pgTAP') FROM _f;
SELECT is(
    pg_temp.esito('SET CONSTRAINTS ALL IMMEDIATE'),
    'ok',
    '17) l''ultimo contatto si sostituisce nella stessa transazione');
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 18-19) Il predefinito che si sposta, e la lettura dalla vista
-- ============================================================
-- ⚠️ Lo spostamento sta in un'istruzione sua: una sottoquery nella stessa
--   istruzione di pg_temp.esito legge con lo snapshot di partenza e non lo
--   vedrebbe. Se lo spostamento fosse rifiutato, il test si fermerebbe qui.
UPDATE anagrafiche.contatti SET soggetto_ruolo_id = (SELECT d_fo FROM _f)
 WHERE id = (SELECT d_c_sogg FROM _f);

SELECT is(
    format('%s|%s',
           (SELECT k.default_context FROM anagrafiche.contatti k WHERE k.id = (SELECT d_c_sogg FROM _f)),
           COALESCE((SELECT v.default_contatto_id::text FROM anagrafiche.vw_soggetti_ruoli_dettaglio v
                      WHERE v.soggetto_ruolo_id = (SELECT d_fo FROM _f)), 'nessuno')),
    'ruolo|nessuno',
    '18) il predefinito del soggetto passa al suo ruolo: non e'' piu'' il predefinito del soggetto');

SELECT is(
    (SELECT v.default_contatto_id FROM anagrafiche.vw_soggetti_ruoli_dettaglio v
      WHERE v.soggetto_ruolo_id = (SELECT a_vt FROM _f)),
    (SELECT a_c_sogg FROM _f),
    '19) la vista da'' il predefinito del soggetto, letto dal contatto');

SELECT * FROM finish();
ROLLBACK;
