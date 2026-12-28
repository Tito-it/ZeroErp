-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file agisce da due operatori, dal SUPER_ADMIN e dalla
--   veste di un cliente: il contesto lo imposta a mano, caso per caso.
-- pgTAP test per Zero ERP
--
-- L'immagine del soggetto: chi la mette, chi la vede, che cosa rendono i verbi.
--   anagrafiche.soggetti_immagini, config.soggetti_immagini_formati  (20261227-68, -69)
--   script.fn_get_identita_soggetti_perimetro, fn_scope_soggetto_perimetro  (-70)
--   le due policy                                                     (-71)
--   anagrafiche.fn_check_immagine_soggetto_modificabile e i due verbi (-72)
--   script.fn_get_user_profile, le impronte                           (-73)
--   la postura e il lucchetto                                         (-76, -77)
--   Brief: brief-db-be-fe-immagine-del-soggetto §3.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due aziende col loro operatore, che e' una
--   persona, due clienti dell'azienda A, il primo con la sua veste, un soggetto senza ruoli.
--
-- Elenco test (plan 33):
--   La forma
--    1) i formati ammessi sono JPEG, PNG e WebP
--    2) all'applicazione solo SELECT sulle due tabelle
--    3) row level security accesa, FORCE spento, nessuno storico
--    4) il parametro del peso massimo c'e', in MB
--    5) il soggetto dell'immagine ha il suo lucchetto
--    6) l'immagine non lega l'accensione del soggetto, in nessun verso
--   La persona, senza permessi sui soggetti
--    7) mette la propria foto: nessuna chiave di prima
--    8) ⛔ non mette quella di un collega: E_PERMESSO_NEGATO
--    9) la check dice le stesse due cose
--   10) ⛔ senza la veste nella sessione non e' «la propria»: E_PERMESSO_NEGATO
--   I verbi
--   11) sostituire rende la chiave di prima
--   12) il tipo MIME si salva in minuscolo, e la riga resta una
--   13) ⛔ la stessa chiave di prima: E_SCRIPT_CHIAMATA_NON_VALIDA
--   14) ⛔ SVG non e' ammesso, e la frase dice file e formato
--   15) ⛔ un argomento mancante: E_SCRIPT_CHIAMATA_NON_VALIDA
--   L'azienda emittente
--   16) ⛔ senza livello, il logo della propria azienda: E_PERMESSO_NEGATO
--   17) col livello, il logo della propria azienda
--   18) ⛔ col livello, il logo di un'altra azienda: riservato all'amministratore
--   19) ... e il motivo non nomina l'altra azienda
--   20) il SUPER_ADMIN che lavora su A mette il logo di B
--   21) col livello, l'immagine di un cliente; lo stesso file su due soggetti e' ammesso
--   Il soggetto spento
--   22) un soggetto con l'immagine si spegne, e l'immagine si cambia ancora
--   Chi vede
--   23) l'operatore di A vede tutte le immagini
--   24) il cliente vede la propria e il logo della sua azienda, e nient'altro
--   25) ⛔ il cliente non scrive il logo dell'azienda
--   26) ⛔ ne' la propria immagine: la cambia da se' solo l'operatore
--   27) una veste spenta non vede niente
--   28) senza veste non si vede niente
--   Il profilo
--   29) porta l'impronta della persona e quella dell'azienda
--   30) senza immagine la chiave c'e' ed e' vuota
--   Togliere
--   31) rende la chiave tolta; la seconda volta NULL, senza errore
--   32) ⛔ un soggetto che non esiste: E_SOGGETTO_NOT_FOUND, dai due verbi
--   Il bersaglio
--   33) il rifiuto riservato all'amministratore porta il soggetto, dai due verbi
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(33);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
INSERT INTO _mondi
SELECT 'B', * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);

-- I due clienti dell'azienda A, dal suo operatore.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _clienti AS
SELECT 'C1' AS chi, c.soggetto_ruolo_id, c.soggetto_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Immagine uno', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
INSERT INTO _clienti
SELECT 'C2', c.soggetto_ruolo_id, c.soggetto_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Immagine due', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;

-- I soggetti del test, per nome: OP_x la persona, AZ_x l'azienda, C1 e C2 i clienti,
-- S un soggetto senza ruoli.
CREATE TEMP TABLE _sogg (chi text PRIMARY KEY, id uuid);
INSERT INTO _sogg
SELECT 'OP_' || m.lato, sr.soggetto_id
  FROM _mondi m
  JOIN anagrafiche.identita_digitali i ON i.id = m.identita_id
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = i.soggetto_ruolo_id
UNION ALL
SELECT 'AZ_' || m.lato, sr.soggetto_id
  FROM _mondi m JOIN anagrafiche.soggetti_ruoli sr ON sr.id = m.soggetto_ruolo_id
UNION ALL
SELECT chi, soggetto_id FROM _clienti;
INSERT INTO _sogg SELECT 'S', dbops.fn_pgtap_crea_soggetto_pf('ImmagineSenzaRuoli');

-- La credenziale del primo cliente, con la veste sull'azienda A.
CREATE TEMP TABLE _cred AS SELECT NULL::int AS auth_user_id, NULL::bigint AS identita_id;
DO $cred$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined)
    VALUES ('_pgtap_immagine_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    UPDATE _cred SET auth_user_id = v_au,
           identita_id = dbops.fn_pgtap_crea_veste(
               v_au, (SELECT soggetto_ruolo_id FROM _clienti WHERE chi = 'C1'), 'CLIENTE',
               (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true);
END
$cred$;

-- Entra nella sessione di un operatore, con la sua veste, come fa il backend.
CREATE OR REPLACE FUNCTION pg_temp.entra(p_lato text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'OPERATORE', true);
    PERFORM set_config('app.current_user_id', (SELECT m.auth_user_id FROM _mondi m WHERE m.lato = p_lato)::text, true);
    PERFORM set_config('app.current_identita_id', (SELECT m.identita_id FROM _mondi m WHERE m.lato = p_lato)::text, true);
    PERFORM set_config('app.current_emittente_id', '', true);
END $$;

CREATE OR REPLACE FUNCTION pg_temp.entra_cliente() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_user_id', (SELECT c.auth_user_id FROM _cred c)::text, true);
    PERFORM set_config('app.current_identita_id', (SELECT c.identita_id FROM _cred c)::text, true);
    PERFORM set_config('app.current_emittente_id', '', true);
END $$;

-- L'impronta di prova: 64 cifre esadecimali, la stessa per la stessa etichetta.
CREATE OR REPLACE FUNCTION pg_temp.impronta(p_etichetta text) RETURNS text
LANGUAGE sql AS $$ SELECT md5(p_etichetta) || md5(p_etichetta || '#') $$;

-- Mette l'immagine: 'ok:<chiave di prima>' oppure il codice d'errore.
CREATE OR REPLACE FUNCTION pg_temp.metti(
    p_chi text, p_chiave text, p_mime text DEFAULT 'image/png', p_etichetta text DEFAULT NULL
) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_prima  text;
    v_codice text;  -- un nome d'errore, nessuna colonna
BEGIN
    v_prima := anagrafiche.fn_imposta_immagine_soggetto(
        (SELECT s.id FROM _sogg s WHERE s.chi = p_chi), p_mime, 'prova.img', 1000,
        p_chiave, pg_temp.impronta(coalesce(p_etichetta, p_chiave)));
    RETURN 'ok:' || coalesce(v_prima, '-');
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN coalesce(nullif(v_codice, ''), SQLSTATE);
END $$;

-- Le immagini che la sessione vede, per nome del soggetto.
CREATE OR REPLACE FUNCTION pg_temp.viste() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(s.chi, ',' ORDER BY s.chi), '')
      FROM anagrafiche.soggetti_immagini si JOIN _sogg s ON s.id = si.soggetto_id $$;

-- ============================================================
-- 1-6 La forma
-- ============================================================
SELECT is(
  (SELECT string_agg(f.codice_interno || '=' || f.mime_type, ' ' ORDER BY f.codice_interno)
     FROM config.soggetti_immagini_formati a JOIN config.formati_file f ON f.id = a.formato_file_id),
  'JPEG=image/jpeg PNG=image/png WEBP=image/webp',
  '1) i formati ammessi sono JPEG, PNG e WebP: niente SVG');

SELECT is(
  (SELECT string_agg(t || ' ' || p, ', ' ORDER BY t, p)
     FROM unnest(ARRAY['anagrafiche.soggetti_immagini', 'config.soggetti_immagini_formati']) t,
          unnest(ARRAY['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p
    WHERE has_table_privilege('zeroerp_app', t, p) IS DISTINCT FROM (p = 'SELECT')),
  NULL,
  '2) all''applicazione solo SELECT sull''immagine e sui formati');

SELECT is(
  (SELECT concat_ws(' ', c.relrowsecurity, c.relforcerowsecurity,
                    to_regclass('storico.soggetti_immagini') IS NULL)
     FROM pg_catalog.pg_class c WHERE c.oid = 'anagrafiche.soggetti_immagini'::regclass),
  't f t',
  '3) row level security accesa, FORCE spento, nessuno storico');

SELECT is(
  (SELECT p.default_value || ' ' || p.tipo_valore
     FROM config.parameters p WHERE p.code = 'soggetto_immagine_upload_max_mb'),
  '5 INTERO_POSITIVO',
  '4) il peso massimo del file caricato e'' un parametro, in MB');

SELECT is(
  (SELECT count(*)::int
     FROM pg_catalog.pg_trigger t
    WHERE t.tgrelid = 'anagrafiche.soggetti_immagini'::regclass
      AND t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
      AND pg_catalog.encode(t.tgargs, 'escape') LIKE 'soggetto\_id%E\_COLONNA\_NON\_MODIFICABILE%'),
  1,
  '5) il soggetto dell''immagine non cambia: il lucchetto e'' montato');

SELECT is(
  (SELECT string_agg(t.tgname, ', ' ORDER BY t.tgname)
     FROM pg_catalog.pg_trigger t
     JOIN pg_catalog.pg_proc p ON p.oid = t.tgfoid
    WHERE (t.tgrelid = 'anagrafiche.soggetti_immagini'::regclass
           AND p.proname = 'trgfn_child_requires_active_parent')
       OR (t.tgrelid = 'anagrafiche.soggetti'::regclass
           AND p.proname = 'trgfn_prevent_deactivate_if_children'
           AND pg_catalog.encode(t.tgargs, 'escape') LIKE '%soggetti\_immagini%')),
  NULL,
  '6) l''immagine non ferma lo spegnimento del soggetto, e non ne chiede l''accensione');

-- ============================================================
-- 7-10 La persona, senza permessi sui soggetti
-- ============================================================
SELECT pg_temp.entra('A');

SELECT is(pg_temp.metti('OP_A', 'k/op-a-1'), 'ok:-',
  '7) la persona mette la propria foto senza permessi sui soggetti');

SELECT is(pg_temp.metti('OP_B', 'k/op-b-1'), 'E_PERMESSO_NEGATO',
  '8) con la stessa sessione e'' rifiutata su un collega');

SELECT is(
  (SELECT string_agg(s.chi || '=' || coalesce(
              anagrafiche.fn_check_immagine_soggetto_modificabile(s.id) -> 0 ->> 'codice', 'puo'),
          ' ' ORDER BY s.chi)
     FROM _sogg s WHERE s.chi IN ('OP_A', 'OP_B')),
  'OP_A=puo OP_B=E_PERMESSO_NEGATO',
  '9) la check risponde come il verbo');

SELECT set_config('app.current_identita_id', '', true);
SELECT is(pg_temp.metti('OP_A', 'k/op-a-x'), 'E_PERMESSO_NEGATO',
  '10) senza la veste nella sessione non e'' la propria: decide il livello');
SELECT pg_temp.entra('A');

-- ============================================================
-- 11-15 I verbi
-- ============================================================
SELECT is(pg_temp.metti('OP_A', 'k/op-a-2', 'IMAGE/JPEG'), 'ok:k/op-a-1',
  '11) sostituire rende la chiave di prima');

SELECT is(
  (SELECT string_agg(si.mime_type || ' ' || si.storage_key, ',')
     FROM anagrafiche.soggetti_immagini si WHERE si.soggetto_id = (SELECT id FROM _sogg WHERE chi = 'OP_A')),
  'image/jpeg k/op-a-2',
  '12) una riga sola, col tipo MIME in minuscolo e la chiave nuova');

SELECT is(pg_temp.metti('OP_A', 'k/op-a-2'), 'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '13) la stessa chiave dell''immagine da sostituire e'' rifiutata');

SELECT throws_like(
  format($$SELECT anagrafiche.fn_imposta_immagine_soggetto(%L, 'image/svg+xml', 'logo.svg', 10, 'k/svg', %L)$$,
         (SELECT id FROM _sogg WHERE chi = 'OP_A'), pg_temp.impronta('svg')),
  '%logo.svg%image/svg+xml%',
  '14) SVG e'' rifiutato, e la frase dice il file e il formato');

SELECT is(pg_temp.metti('OP_A', NULL, 'image/png', 'x'), 'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '15) senza la chiave dello storage il verbo rifiuta la chiamata');

-- ============================================================
-- 16-21 L'azienda emittente
-- ============================================================
SELECT is(pg_temp.metti('AZ_A', 'k/az-a-1'), 'E_PERMESSO_NEGATO',
  '16) senza il livello sui soggetti il logo della propria azienda non si cambia');

SELECT dbops.fn_pgtap_concedi_livello_area(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A'), 'anagrafiche', 'TUTTO');
SELECT pg_temp.entra('A');

SELECT is(pg_temp.metti('AZ_A', 'k/az-a-1', 'image/webp'), 'ok:-',
  '17) col livello, il logo della propria azienda si mette');

SELECT is(pg_temp.metti('AZ_B', 'k/az-b-1'), 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
  '18) col livello, il logo di un''altra azienda e'' riservato all''amministratore');

SELECT ok(
  (SELECT m <> '[]'::jsonb
          AND position((SELECT emittente_codice FROM _mondi WHERE lato = 'B') IN m::text) = 0
          AND m::text !~* 'azienda|emittente'
     FROM (SELECT anagrafiche.fn_check_immagine_soggetto_modificabile(
                      (SELECT id FROM _sogg WHERE chi = 'AZ_B')) AS m) x),
  '19) il motivo non dice che c''entra un''altra azienda, ne'' quale');

CREATE TEMP TABLE _ctx AS SELECT dbops.fn_pgtap_entra_come_super_admin('immagine soggetto') AS prima;
SELECT set_config('app.current_identita_id', '', true);
SELECT set_config('app.current_emittente_id', (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'A')::text, true);
SELECT is(pg_temp.metti('AZ_B', 'k/az-b-1'), 'ok:-',
  '20) il SUPER_ADMIN mette il logo di B anche mentre lavora su A');
SELECT pg_temp.entra('A');

SELECT is(
  pg_temp.metti('C1', 'k/c1-1', 'image/png', 'stesso-file') || ' '
    || pg_temp.metti('C2', 'k/c2-1', 'image/png', 'stesso-file'),
  'ok:- ok:-',
  '21) col livello si mette l''immagine di un cliente, e lo stesso file su due soggetti e'' ammesso');

-- ============================================================
-- 22 Il soggetto spento
-- ============================================================
-- In un blocco: la risposta «ok:…», stampata, pg_prove la conterebbe come un caso.
DO $spento$ BEGIN PERFORM pg_temp.metti('S', 'k/s-1'); END $spento$;
UPDATE anagrafiche.soggetti SET attivo = false WHERE id = (SELECT id FROM _sogg WHERE chi = 'S');
SELECT is(
  (SELECT s.attivo::text FROM anagrafiche.soggetti s WHERE s.id = (SELECT id FROM _sogg WHERE chi = 'S'))
    || ' ' || pg_temp.metti('S', 'k/s-2'),
  'false ok:k/s-1',
  '22) un soggetto con l''immagine si spegne, e da spento l''immagine si cambia');

-- ============================================================
-- 23-28 Chi vede
-- ============================================================
SELECT is(pg_temp.viste(), 'AZ_A,AZ_B,C1,C2,OP_A,S',
  '23) l''operatore di A vede tutte le immagini, come vede tutti i soggetti');

SELECT pg_temp.entra_cliente();
SELECT is(pg_temp.viste(), 'AZ_A,C1',
  '24) il cliente vede la propria immagine e il logo della sua azienda, e nient''altro');

SELECT is(pg_temp.metti('AZ_A', 'k/az-a-9'), 'E_PERMESSO_NEGATO',
  '25) il cliente non scrive il logo dell''azienda');
SELECT is(pg_temp.metti('C1', 'k/c1-9'), 'E_PERMESSO_NEGATO',
  '26) ne'' la propria immagine: da se'' la cambia solo l''operatore');

SELECT dbops.fn_pgtap_imposta_veste((SELECT identita_id FROM _cred), jsonb_build_object('attivo', false));
SELECT pg_temp.entra_cliente();
SELECT is(pg_temp.viste(), '', '27) una veste spenta non vede nessuna immagine');

SELECT set_config('app.ruolo_applicativo', '', true);
SELECT set_config('app.current_user_id', '', true);
SELECT set_config('app.current_identita_id', '', true);
SELECT is(pg_temp.viste(), '', '28) senza una veste nella sessione non se ne vede nessuna');

-- ============================================================
-- 29-30 Il profilo
-- ============================================================
SELECT pg_temp.entra('A');
SELECT is(
  (SELECT concat_ws(' ', p #>> '{soggetto,immagine_sha256}', p #>> '{emittente,immagine_sha256}')
     FROM (SELECT script.fn_get_user_profile((SELECT auth_user_id FROM _mondi WHERE lato = 'A')) AS p) x),
  pg_temp.impronta('k/op-a-2') || ' ' || pg_temp.impronta('k/az-a-1'),
  '29) il profilo porta l''impronta della persona e quella della sua azienda');

SELECT pg_temp.entra('B');
SELECT is(
  (SELECT concat_ws(' ', jsonb_typeof(p #> '{soggetto,immagine_sha256}'), p #>> '{emittente,immagine_sha256}')
     FROM (SELECT script.fn_get_user_profile((SELECT auth_user_id FROM _mondi WHERE lato = 'B')) AS p) x),
  'null ' || pg_temp.impronta('k/az-b-1'),
  '30) chi non ha l''immagine ha la chiave, vuota');

-- ============================================================
-- 31-32 Togliere
-- ============================================================
SELECT pg_temp.entra('A');
CREATE TEMP TABLE _tolte (giro int, chiave text);
INSERT INTO _tolte SELECT 1, anagrafiche.fn_togli_immagine_soggetto((SELECT id FROM _sogg WHERE chi = 'OP_A'));
INSERT INTO _tolte SELECT 2, anagrafiche.fn_togli_immagine_soggetto((SELECT id FROM _sogg WHERE chi = 'OP_A'));
SELECT is(
  (SELECT string_agg(coalesce(chiave, '-'), ' ' ORDER BY giro) FROM _tolte) || ' ' || pg_temp.viste(),
  'k/op-a-2 - AZ_A,AZ_B,C1,C2,S',
  '31) togliere rende la chiave tolta; la seconda volta NULL, senza errore');

INSERT INTO _sogg VALUES ('NESSUNO', uuidv7());
SELECT is(
  pg_temp.metti('NESSUNO', 'k/nessuno') || ' '
    || dbops.fn_pgtap_codice_errore(format('SELECT anagrafiche.fn_togli_immagine_soggetto(%L)',
                                           (SELECT id FROM _sogg WHERE chi = 'NESSUNO'))),
  'E_SOGGETTO_NOT_FOUND E_SOGGETTO_NOT_FOUND',
  '32) un soggetto che non esiste: lo dicono tutti e due i verbi');

-- ============================================================
-- 33 Il bersaglio
-- ============================================================
CREATE TEMP TABLE _bersagli (verbo text, bersaglio text);
DO $bersagli$
DECLARE
    v_az        uuid := (SELECT id FROM _sogg WHERE chi = 'AZ_B');
    v_bersaglio text;  -- PG_DATATYPE_NAME, nessuna colonna
BEGIN
    BEGIN
        PERFORM anagrafiche.fn_imposta_immagine_soggetto(
            v_az, 'image/png', 'x.png', 1, 'k/az-b-9', pg_temp.impronta('x'));
        INSERT INTO _bersagli VALUES ('imposta', 'PASSATA');
    EXCEPTION WHEN raise_exception THEN
        GET STACKED DIAGNOSTICS v_bersaglio = PG_DATATYPE_NAME;
        INSERT INTO _bersagli VALUES ('imposta', v_bersaglio);
    END;
    BEGIN
        PERFORM anagrafiche.fn_togli_immagine_soggetto(v_az);
        INSERT INTO _bersagli VALUES ('togli', 'PASSATA');
    EXCEPTION WHEN raise_exception THEN
        GET STACKED DIAGNOSTICS v_bersaglio = PG_DATATYPE_NAME;
        INSERT INTO _bersagli VALUES ('togli', v_bersaglio);
    END;
END
$bersagli$;
SELECT is(
  (SELECT string_agg(verbo || '=' || bersaglio, ' ' ORDER BY verbo) FROM _bersagli),
  (SELECT format('imposta=SOGGETTO:%s togli=SOGGETTO:%s', id, id) FROM _sogg WHERE chi = 'AZ_B'),
  '33) il rifiuto riservato all''amministratore porta il soggetto come bersaglio, dai due verbi');

SELECT * FROM finish();
ROLLBACK;
