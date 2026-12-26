-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
-- ------------------------------------------------------------
-- Test pgTAP — dbops.coda_lavori / coda_lavori_tipi / fn_accoda_lavoro
-- Brief: brief-db-coda-lavori-generica (§1 tabella, §2 registry, §3 enqueue,
--        §4 seed, §6 verifica attesa).
--
-- Indice test (1..57):
--   A) Struttura coda_lavori_tipi ......... 1..9
--      1 has_table; 2-5 colonne; 6 PK; 7 unique codice; 8-9 SENZA marcatori
--      (tx_id, data_update, user_update e i due trigger: solo seed, §23)
--   B) Struttura coda_lavori .............. 10..39
--      10 has_table; 11-26 colonne; 27 PK; 28-31 indici (uid, claim, vivo, stato);
--      32 FK; 33 col_is_fk job_type; 34 has_check; 35-37 CHECK stato/run_as/origine;
--      38-39 trigger audit/tx_id
--   C) Seed FATTURAZIONE_GIRO presente e attivo .. 40
--   D) Esistenza fn_accoda_lavoro ......... 41
--   E) Enqueue base (default dal tipo) .... 42..46
--      42 id non NULL; 43 stato PENDING; 44 run_as OPERATORE (default tipo);
--      45 max_tentativi 5 (default tipo); 46 origine API (default)
--   F) Idempotenza job vivi ............... 47..48
--      47 2a chiamata stessa chiave -> stesso id; 48 un solo job vivo per chiave
--   G) Guard (raise P0001) ................ 49..52
--      49 job_type inesistente; 50 job_type inattivo; 51 OPERATORE senza scope;
--      52 job_type NULL
--   H) Enqueue SISTEMA (scope NULL ammesso) 53..54
--   I) CHECK run_as<->scope (raise 23514) . 55..56
--   J) Unique parziale vivo (raise 23505) . 57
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
-- ⭐ Rev 2026-11-07 (blocco 5b di brief-db-revisione-dbops, RLS accesa): un
--   lavoro SISTEMA lo vedono e lo scrivono solo il super admin e l'utente
--   tecnico del drenatore (policy rls_coda_lavori_ef_perimetro). I test 54 e 56
--   girano con quella veste, il resto da operatore.
-- ⛔ L'ORDINE CONTA. Prima si sceglie l'operatore, poi si costruisce il
--   drenatore SENZA contesto (come fa test-rls-email-ambito-reparto-operatore),
--   poi si rientra nell'operatore PER ID. Al contrario, su un database senza
--   operatori (CI) fn_pgtap_set_contesto_operatore() senza argomento potrebbe
--   scegliere proprio l'utente tecnico appena nato: un utente con un'azienda,
--   che per lei e' un operatore, e che vede i lavori SISTEMA.
CREATE TEMP TABLE tmp_veste AS
SELECT script.fn_pgtap_set_contesto_operatore() AS operatore_id;
SELECT set_config('app.current_user_id', '', false),
       set_config('app.ruolo_applicativo', '', false);
ALTER TABLE tmp_veste ADD COLUMN drenatore_id integer;
UPDATE tmp_veste
   SET drenatore_id = (SELECT r.auth_user_id
                         FROM dbops.fn_pgtap_crea_roster_processo('draina_coda_lavori') r);
DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_id FROM tmp_veste));
END $ctx$;

-- Cambia veste per il resto della transazione: 'OPERATORE' o 'DRENATORE'.
CREATE FUNCTION pg_temp.veste(p_veste text) RETURNS void
LANGUAGE sql AS $$
    SELECT set_config('app.current_user_id',
                      (SELECT CASE p_veste WHEN 'DRENATORE' THEN v.drenatore_id
                                           ELSE v.operatore_id END::text
                         FROM tmp_veste v),
                      true);
$$;

SELECT plan(57);

-- ============================================================
-- A) Struttura dbops.coda_lavori_tipi
-- ============================================================
SELECT has_table('dbops', 'coda_lavori_tipi', '1) tabella dbops.coda_lavori_tipi esiste');
SELECT has_column('dbops', 'coda_lavori_tipi', 'codice', '2) colonna codice');
SELECT has_column('dbops', 'coda_lavori_tipi', 'handler_code', '3) colonna handler_code');
SELECT has_column('dbops', 'coda_lavori_tipi', 'run_as_default', '4) colonna run_as_default');
SELECT has_column('dbops', 'coda_lavori_tipi', 'attivo', '5) colonna attivo');
SELECT has_pk('dbops', 'coda_lavori_tipi', '6) PK pk_coda_lavori_tipi');
SELECT ok(
    EXISTS (SELECT 1 FROM pg_indexes
             WHERE schemaname = 'dbops' AND tablename = 'coda_lavori_tipi'
               AND indexname = 'uq_coda_lavori_tipi_codice'),
    '7) unique uq_coda_lavori_tipi_codice esiste');
-- ⭐ 8-9: il catalogo dei tipi lo scrive solo il migratore, dal CSV di 80_data:
--   niente tx_id, data_update, user_update, e niente i due trigger che li
--   scrivevano (criterio dello scrittore, brief-db-revisione-dbops §23,
--   20261108-90). La coda li tiene (38-39): la scrive il dominio.
SELECT hasnt_column('dbops', 'coda_lavori_tipi', 'tx_id',
    '8) catalogo scritto dal solo seed: niente tx_id (e niente il suo trigger)');
SELECT ok(
    NOT EXISTS (SELECT 1 FROM pg_trigger tg
                 WHERE tg.tgrelid = 'dbops.coda_lavori_tipi'::regclass
                   AND NOT tg.tgisinternal
                   AND tg.tgname IN ('trg_coda_lavori_tipi_audit_data_user_ins_upd',
                                     'trg_coda_lavori_tipi_gen_tx_id_ins_upd'))
    AND NOT EXISTS (SELECT 1 FROM pg_attribute a
                     WHERE a.attrelid = 'dbops.coda_lavori_tipi'::regclass
                       AND a.attname IN ('data_update', 'user_update')
                       AND NOT a.attisdropped),
    '9) catalogo scritto dal solo seed: niente data_update/user_update né i due trigger');

-- ============================================================
-- B) Struttura dbops.coda_lavori
-- ============================================================
SELECT has_table('dbops', 'coda_lavori', '10) tabella dbops.coda_lavori esiste');
SELECT has_column('dbops', 'coda_lavori', 'id', '11) colonna id');
SELECT has_column('dbops', 'coda_lavori', 'uid', '12) colonna uid');
SELECT has_column('dbops', 'coda_lavori', 'job_type', '13) colonna job_type');
SELECT has_column('dbops', 'coda_lavori', 'payload', '14) colonna payload');
SELECT has_column('dbops', 'coda_lavori', 'run_as', '15) colonna run_as');
SELECT has_column('dbops', 'coda_lavori', 'scope', '16) colonna scope');
SELECT has_column('dbops', 'coda_lavori', 'origine', '17) colonna origine');
SELECT has_column('dbops', 'coda_lavori', 'priorita', '18) colonna priorita');
SELECT has_column('dbops', 'coda_lavori', 'stato', '19) colonna stato');
SELECT has_column('dbops', 'coda_lavori', 'tentativi', '20) colonna tentativi');
SELECT has_column('dbops', 'coda_lavori', 'max_tentativi', '21) colonna max_tentativi');
SELECT has_column('dbops', 'coda_lavori', 'run_after', '22) colonna run_after');
SELECT has_column('dbops', 'coda_lavori', 'claimed_at', '23) colonna claimed_at');
SELECT has_column('dbops', 'coda_lavori', 'idempotency_key', '24) colonna idempotency_key');
SELECT has_column('dbops', 'coda_lavori', 'result', '25) colonna result');
SELECT has_column('dbops', 'coda_lavori', 'tx_id', '26) colonna tx_id');
SELECT has_pk('dbops', 'coda_lavori', '27) PK pk_coda_lavori');
SELECT ok(
    EXISTS (SELECT 1 FROM pg_indexes
             WHERE schemaname = 'dbops' AND tablename = 'coda_lavori'
               AND indexname = 'uq_coda_lavori_uid'),
    '28) unique uq_coda_lavori_uid esiste');
SELECT ok(
    EXISTS (SELECT 1 FROM pg_indexes
             WHERE schemaname = 'dbops' AND tablename = 'coda_lavori'
               AND indexname = 'ix_coda_lavori_da_lavorare'),
    '29) indice claim ix_coda_lavori_da_lavorare esiste');
SELECT ok(
    EXISTS (SELECT 1 FROM pg_indexes
             WHERE schemaname = 'dbops' AND tablename = 'coda_lavori'
               AND indexname = 'uq_coda_lavori_vivo_idem'),
    '30) unique parziale uq_coda_lavori_vivo_idem esiste');
SELECT ok(
    EXISTS (SELECT 1 FROM pg_indexes
             WHERE schemaname = 'dbops' AND tablename = 'coda_lavori'
               AND indexname = 'ix_coda_lavori_stato'),
    '31) indice monitoraggio ix_coda_lavori_stato esiste');
SELECT has_fk('dbops', 'coda_lavori', '32) FK presente su coda_lavori');
SELECT col_is_fk('dbops', 'coda_lavori', 'job_type', '33) job_type e'' FK');
SELECT has_check('dbops', 'coda_lavori', '34) CHECK presenti su coda_lavori');
SELECT col_has_check('dbops', 'coda_lavori', 'stato', '35) CHECK su stato');
SELECT col_has_check('dbops', 'coda_lavori', 'run_as', '36) CHECK su run_as');
SELECT col_has_check('dbops', 'coda_lavori', 'origine', '37) CHECK su origine');
SELECT has_trigger('dbops', 'coda_lavori',
    'trg_coda_lavori_audit_data_user_ins_upd', '38) trigger audit registrato');
SELECT has_trigger('dbops', 'coda_lavori',
    'trg_coda_lavori_gen_tx_id_ins_upd', '39) trigger tx_id registrato');

-- ============================================================
-- C) Seed FATTURAZIONE_GIRO
-- ============================================================
SELECT ok(
    EXISTS (SELECT 1 FROM dbops.coda_lavori_tipi
             WHERE codice = 'FATTURAZIONE_GIRO' AND attivo IS TRUE
               AND handler_code = 'fatturazione_giro_default'),
    '40) seed FATTURAZIONE_GIRO presente e attivo');

-- ============================================================
-- D) Esistenza funzione
-- ============================================================
SELECT ok(
    EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE n.nspname = 'dbops' AND p.proname = 'fn_accoda_lavoro'),
    '41) funzione dbops.fn_accoda_lavoro esiste');

-- ------------------------------------------------------------
-- Fixtures (rollback a fine test): un tipo SISTEMA e un tipo INATTIVO.
-- ------------------------------------------------------------
-- ⚠️ 2026-09-04: `dbops.coda_lavori_tipi.processo_codice` e' NOT NULL — ogni
--   tipo di coda dichiara di quale PROCESSO e', e da li' il guard di classe in
--   dbops.fn_accoda_lavoro legge se il lavoro e' di dominio. Un tipo senza
--   processo non avrebbe una classe, quindi niente da controllare.
--   ⇒ La fixture si fabbrica il proprio processo invece di appoggiarsi a uno
--     del catalogo: MANUTENZIONE, cosi' il guard di classe non entra in gioco e
--     questo file continua a collaudare cio' che collaudava.
-- ⚠️ rev 2026-12-25 (D-VS-9): i due registri li scrive la fixture, l'app li legge
--   soltanto (90_end/20261225-13). Il file resta come app: esamina la RLS della coda.
DO $reg$ BEGIN
    PERFORM dbops.fn_pgtap_scrivi_registro('dbops.processi', jsonb_build_object(
        'id', 9702, 'codice', 'PGTAP_PROC_CODA_LAVORI', 'descrizione', 'processo di prova per test-coda-lavori',
        'classe', 'MANUTENZIONE', 'canale', 'CODA', 'causa_fallimento', 'PROGRAMMA'));
    PERFORM dbops.fn_pgtap_scrivi_registro('dbops.coda_lavori_tipi', jsonb_build_object(
        'codice', 'PGTAP_CL_SISTEMA', 'handler_code', 'pgtap_noop',
        'run_as_default', 'SISTEMA', 'attivo', true, 'processo_codice', 'PGTAP_PROC_CODA_LAVORI'));
    PERFORM dbops.fn_pgtap_scrivi_registro('dbops.coda_lavori_tipi', jsonb_build_object(
        'codice', 'PGTAP_CL_INATTIVO', 'handler_code', 'pgtap_noop',
        'run_as_default', 'OPERATORE', 'attivo', false, 'processo_codice', 'PGTAP_PROC_CODA_LAVORI'));
END $reg$;

-- Side-effect: enqueue base (OPERATORE, scope obbligatorio) + 2a chiamata
-- idempotente stessa chiave + enqueue SISTEMA. Id catturati in tmp_enq.
-- ⭐ Rev 2026-11-07 (giro 5 di brief-db-revisione-dbops): lo scope e' quello di
--   chi e' in sessione, con un'azienda del suo perimetro
--   (dbops.fn_pgtap_scope_operatore). Uno scope di fantasia ({"auth_user_id":1})
--   la porta lo respinge da una sessione dell'applicazione, e un lavoro
--   OPERATORE senza azienda non nasce piu'.
CREATE TEMP TABLE tmp_enq AS
SELECT dbops.fn_accoda_lavoro(
           'FATTURAZIONE_GIRO', '{}'::jsonb, NULL,
           dbops.fn_pgtap_scope_operatore(), 'pgtap-key-1'
       ) AS id1;
ALTER TABLE tmp_enq ADD COLUMN id2 bigint;
ALTER TABLE tmp_enq ADD COLUMN id3 bigint;
UPDATE tmp_enq SET id2 = dbops.fn_accoda_lavoro(
           'FATTURAZIONE_GIRO', '{}'::jsonb, NULL,
           dbops.fn_pgtap_scope_operatore(), 'pgtap-key-1');
UPDATE tmp_enq SET id3 = dbops.fn_accoda_lavoro('PGTAP_CL_SISTEMA');

-- ============================================================
-- E) Enqueue base — default risolti dal tipo
-- ============================================================
SELECT isnt((SELECT id1 FROM tmp_enq), NULL::bigint, '42) enqueue base ritorna un id');
SELECT is(
    (SELECT stato FROM dbops.coda_lavori WHERE id = (SELECT id1 FROM tmp_enq)),
    'PENDING', '43) job accodato in stato PENDING');
SELECT is(
    (SELECT run_as FROM dbops.coda_lavori WHERE id = (SELECT id1 FROM tmp_enq)),
    'OPERATORE', '44) run_as risolto dal default del tipo (OPERATORE)');
SELECT is(
    (SELECT max_tentativi FROM dbops.coda_lavori WHERE id = (SELECT id1 FROM tmp_enq)),
    5, '45) max_tentativi risolto dal default del tipo (5)');
SELECT is(
    (SELECT origine FROM dbops.coda_lavori WHERE id = (SELECT id1 FROM tmp_enq)),
    'API', '46) origine default API');

-- ============================================================
-- F) Idempotenza sui job vivi
-- ============================================================
SELECT is((SELECT id2 FROM tmp_enq), (SELECT id1 FROM tmp_enq),
    '47) 2a chiamata stessa idempotency_key viva -> stesso id');
SELECT is(
    (SELECT COUNT(*)::int FROM dbops.coda_lavori
      WHERE job_type = 'FATTURAZIONE_GIRO' AND idempotency_key = 'pgtap-key-1'
        AND stato IN ('PENDING', 'IN_CORSO')),
    1, '48) un solo job vivo per (job_type, idempotency_key)');

-- ============================================================
-- G) Guard — sollevano P0001 (script.fn_log_and_raise_error)
-- ============================================================
SELECT throws_ok(
    $$ SELECT dbops.fn_accoda_lavoro('PGTAP_JOB_INESISTENTE') $$,
    'P0001', NULL, '49) job_type inesistente -> E_JOB_TYPE_NON_TROVATO');
SELECT throws_ok(
    $$ SELECT dbops.fn_accoda_lavoro('PGTAP_CL_INATTIVO', '{}'::jsonb, NULL, '{"x":1}'::jsonb) $$,
    'P0001', NULL, '50) job_type inattivo -> E_JOB_TYPE_NON_ATTIVO');
SELECT throws_ok(
    $$ SELECT dbops.fn_accoda_lavoro('FATTURAZIONE_GIRO') $$,
    'P0001', NULL, '51) run_as OPERATORE senza scope -> E_PARAMETRO_INVALIDO');
SELECT throws_ok(
    $$ SELECT dbops.fn_accoda_lavoro(NULL) $$,
    'P0001', NULL, '52) job_type NULL -> E_PARAMETRO_INVALIDO');

-- ============================================================
-- H) Enqueue SISTEMA — scope NULL ammesso
-- ============================================================
SELECT isnt((SELECT id3 FROM tmp_enq), NULL::bigint, '53) enqueue SISTEMA ritorna un id');
-- ⚠️ Un lavoro SISTEMA l'operatore non lo vede (RLS): lo si legge da drenatore.
SELECT pg_temp.veste('DRENATORE');
SELECT is(
    (SELECT run_as || '/' || coalesce(scope::text, 'NULL')
       FROM dbops.coda_lavori WHERE id = (SELECT id3 FROM tmp_enq)),
    'SISTEMA/NULL', '54) run_as SISTEMA con scope NULL (letto dal drenatore: l''operatore non lo vede)');
SELECT pg_temp.veste('OPERATORE');

-- ============================================================
-- I) CHECK di coerenza run_as<->scope (raw INSERT -> 23514)
-- ============================================================
-- ⚠️ Con la RLS accesa la WITH CHECK della policy parla PRIMA dei CHECK: una
--   riga che la policy respinge da' 42501 e il CHECK non si vede. Le due righe
--   sono quindi ammesse dalla policy per chi le scrive, e sbagliate solo nel
--   vincolo: l'OPERATORE nella propria azienda, il SISTEMA dal drenatore.
SELECT throws_ok(
    format($$ INSERT INTO dbops.coda_lavori (job_type, run_as, scope, emittente_fiscale_id)
       VALUES ('FATTURAZIONE_GIRO', 'OPERATORE', NULL, %s) $$,
       dbops.fn_pgtap_scope_operatore() ->> 'emittente_attivo_id'),
    '23514', NULL, '55) OPERATORE con scope NULL viola chk_coda_lavori_run_as_scope');
SELECT pg_temp.veste('DRENATORE');
SELECT throws_ok(
    $$ INSERT INTO dbops.coda_lavori (job_type, run_as, scope)
       VALUES ('FATTURAZIONE_GIRO', 'SISTEMA', '{"x":1}'::jsonb) $$,
    '23514', NULL, '56) SISTEMA con scope NOT NULL viola chk_coda_lavori_run_as_scope');
SELECT pg_temp.veste('OPERATORE');

-- ============================================================
-- J) Unique parziale vivo (raw INSERT doppione vivo -> 23505)
-- ============================================================
-- ⚠️ La riga e' valida in tutto il resto (scope e azienda coerenti): il CHECK
--   si valuta prima dell'indice unico, e una riga senza azienda darebbe 23514.
SELECT throws_ok(
    format($$ INSERT INTO dbops.coda_lavori (job_type, run_as, scope, emittente_fiscale_id, idempotency_key)
       VALUES ('FATTURAZIONE_GIRO', 'OPERATORE', %L::jsonb, %s, 'pgtap-key-1') $$,
       dbops.fn_pgtap_scope_operatore()::text,
       dbops.fn_pgtap_scope_operatore() ->> 'emittente_attivo_id'),
    '23505', NULL, '57) doppione vivo (job_type, idempotency_key) viola uq_coda_lavori_vivo_idem');

SELECT * FROM finish();
ROLLBACK;
