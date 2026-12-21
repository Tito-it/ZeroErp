-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: l'ambito della bozza di una mail — chi lo sceglie, chi lo cambia, che cosa lo segue.
--   config.fn_email_ambito_bozza, config.fn_email_bozza_modifica,
--   config.fn_email_bozza_da_documento.
-- ChangeSet: 20261220-25, -26, -27
-- Brief: brief-db-email-documenti-stampati §7-ter (D-36 … D-39)
--
-- Elenco test (plan 15):
--   1) forma: la regola dell'ambito e' INVOKER, senza EXECUTE a PUBLIC, una riga
--   2) catalogo: i due codici nuovi vivi, quello di prima ritirato
--   3) la bozza di reparto nasce col reparto e l'account dell'autore
--   4) l'autore la passa a personale: via il reparto, account di sistema
--   5) ... e il collega di reparto non la vede piu'
--   6) ... e la riporta al reparto: tornano reparto e account
--   7) il collega corregge l'oggetto rimandando lo stesso ambito: passa, e l'ambito resta
--   8) il collega non cambia l'ambito: E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE
--   9) ... e la bozza resta com'era
--  10) SISTEMA non si sceglie; l'ambito nullo e' E_VALIDAZIONE
--  11) reparto e account non si passano da fuori: E_CAMPO_NON_AMMESSO
--  12) chi non ha un reparto e lo chiede resta OPERATORE
--  13) ... e l'account non si muove
--  14) una bozza di sistema non cambia ambito
--  15) il super admin, dentro l'azienda della bozza, la vede e la corregge, ma non ne cambia l'ambito
--
-- Scopo:
--  - i casi sono COSTRUITI: un reparto col suo account di posta, due operatori umani
--    dello stesso reparto e della stessa azienda, un terzo senza reparto, un super admin.
--  - ⚠️ Il caso 5 prova la row level security: da proprietario delle tabelle (la prova
--    sullo scratch) vale solo con le policy forzate.
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE _az ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true) m;

CREATE TEMP TABLE _op (lato text PRIMARY KEY, auth_user_id integer) ON COMMIT DROP;
INSERT INTO _op SELECT 'AUTORE', auth_user_id FROM _az;
INSERT INTO _op SELECT 'COLLEGA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email ambito collega');
INSERT INTO _op SELECT 'SENZA_REPARTO', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email ambito senza reparto');
INSERT INTO _op SELECT 'SA', auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email ambito super admin', true);

SELECT dbops.fn_pgtap_sposta_scope_operatore(o.auth_user_id, (SELECT emittente_fiscale_id FROM _az))
  FROM _op o WHERE o.lato IN ('COLLEGA', 'SENZA_REPARTO');

SELECT dbops.fn_pgtap_concedi_azione(o.auth_user_id, 'invia_email')
  FROM _op o WHERE o.lato <> 'SA';

CREATE FUNCTION pg_temp.sono(p_lato text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op WHERE lato = p_lato));
END $f$;

-- Il reparto, il suo account di posta, e i due che ci lavorano.
CREATE TEMP TABLE _rep ON COMMIT DROP AS
WITH uo AS (
  INSERT INTO config.unita_organizzative (codice, codice_interno, descrizione)
  SELECT '_PGTAP_EBA_' || x.s, '_PGTAP_EBA_' || x.s, 'pgTAP ambito della bozza, reparto'
    FROM (SELECT upper(substr(md5(clock_timestamp()::text), 1, 12)) AS s) x
  RETURNING id)
SELECT id AS uo_id FROM uo;

CREATE TEMP TABLE _acc ON COMMIT DROP AS
WITH a AS (
  INSERT INTO config.email_account (codice, codice_interno, descrizione, unita_organizzativa_id,
                                    smtp_host, smtp_username, smtp_password_encrypted, email_from)
  SELECT '_PGTAP_EBA', '_PGTAP_EBA', 'pgTAP account del reparto', uo_id,
         'smtp.example.invalid', 'pgtap', 'pgtap', 'reparto.pgtap@example.invalid'
    FROM _rep
  RETURNING id)
SELECT id AS reparto_id,
       (config.fn_resolve_email_account(NULL) ->> 'id')::integer AS sistema_id
  FROM a;

UPDATE anagrafiche.risorse_umane ru
   SET unita_organizzativa_id = (SELECT uo_id FROM _rep)
  FROM anagrafiche.identita_digitali i
  JOIN _op o ON o.auth_user_id = i.auth_user_id AND o.lato IN ('AUTORE', 'COLLEGA')
 WHERE i.ruolo_applicativo = 'OPERATORE' AND ru.soggetto_ruolo_id = i.soggetto_ruolo_id;

UPDATE anagrafiche.risorse_umane ru
   SET unita_organizzativa_id = NULL
  FROM anagrafiche.identita_digitali i
  JOIN _op o ON o.auth_user_id = i.auth_user_id AND o.lato = 'SENZA_REPARTO'
 WHERE i.ruolo_applicativo = 'OPERATORE' AND ru.soggetto_ruolo_id = i.soggetto_ruolo_id;

DO $fx$ BEGIN
  IF (SELECT string_agg(o.lato, ',' ORDER BY o.lato) FROM _op o
       WHERE script.fn_get_uo_id_for_user(o.auth_user_id) = (SELECT uo_id FROM _rep))
     IS DISTINCT FROM 'AUTORE,COLLEGA'
     OR (SELECT script.fn_get_uo_id_for_user(o.auth_user_id) FROM _op o WHERE o.lato = 'SENZA_REPARTO') IS NOT NULL THEN
    RAISE EXCEPTION 'fixture: i reparti dei tre operatori non sono quelli voluti';
  END IF;
  IF (SELECT sistema_id IS NULL OR sistema_id = reparto_id FROM _acc) THEN
    RAISE EXCEPTION 'fixture: servono due account distinti, del reparto e di sistema';
  END IF;
END $fx$;

SELECT pg_temp.sono('AUTORE');

CREATE TEMP TABLE _stampa ON COMMIT DROP AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa(
         'PREVENTIVO', NULL,
         (SELECT p.preventivo_uid FROM dbops.fn_pgtap_crea_preventivo('email ambito bozza', 'DRAFT') p),
         (SELECT emittente_fiscale_id FROM _az)) s;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _id (nome text PRIMARY KEY, id bigint) ON COMMIT DROP;
CREATE FUNCTION pg_temp.i(p_nome text) RETURNS bigint
LANGUAGE sql AS $f$ SELECT id FROM _id WHERE nome = p_nome $f$;

-- La bozza com'e': ambito, reparto (R = quello del test), account (R o S), oggetto.
CREATE FUNCTION pg_temp.bozza(p_nome text) RETURNS text
LANGUAGE sql AS $f$
  SELECT concat_ws('|', o.ambito,
                   CASE WHEN o.unita_organizzativa_id IS NULL THEN 'nessuno'
                        WHEN o.unita_organizzativa_id = (SELECT uo_id FROM _rep) THEN 'R' ELSE '?' END,
                   CASE o.email_account_id WHEN (SELECT reparto_id FROM _acc) THEN 'R'
                                           WHEN (SELECT sistema_id FROM _acc) THEN 'S' ELSE '?' END,
                   o.oggetto)
    FROM config.email_outbox o WHERE o.id = pg_temp.i(p_nome)
$f$;

CREATE FUNCTION pg_temp.modifica(p_nome text, p_dati text) RETURNS text
LANGUAGE sql AS $f$
  SELECT format('SELECT config.fn_email_bozza_modifica(%s, %L::jsonb)', pg_temp.i(p_nome), p_dati)
$f$;

SELECT plan(15);

-- ============================================================
-- 1..2. Forma e catalogo
-- ============================================================
SELECT is(
  (SELECT p.prosecdef::text || '|' || has_function_privilege('public', p.oid, 'EXECUTE')::text
          || '|' || p.prorows::text
     FROM pg_proc p
    WHERE p.pronamespace = 'config'::regnamespace AND p.proname = 'fn_email_ambito_bozza'),
  'false|false|1',
  '1) la regola dell''ambito e'' INVOKER, non eseguibile da PUBLIC, e risponde una riga');

SELECT is(
  (SELECT string_agg(c.codice || ':' || c.classe || ':' || (c.obsoleto_dal IS NULL)::text
                     || ':' || (EXISTS (SELECT 1 FROM config.messaggi_errore m
                                         WHERE m.codice = c.codice AND m.lingua = 'it'))::text,
                     ' ' ORDER BY c.codice)
     FROM config.codici_errore c
    WHERE c.codice IN ('E_EMAIL_BOZZA_AMBITO_NON_AMMESSO', 'E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE',
                       'E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO')),
  'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO:TECNICO:true:true '
  || 'E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE:NON_PERMESSO:true:true '
  || 'E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO:TECNICO:false:true',
  '2) i due codici dell''ambito vivi, col messaggio; quello del solo documento ritirato');

-- ============================================================
-- 3..6. L'autore
-- ============================================================
INSERT INTO _id SELECT 'B',
  config.fn_email_bozza_da_documento((SELECT documento_generato_id FROM _stampa), 'REPARTO',
                                     'pgtap ambito', '<p>pgtap</p>');

SELECT is(pg_temp.bozza('B'), 'REPARTO|R|R|pgtap ambito',
  '3) la bozza di reparto nasce col reparto dell''autore e col suo account');

SELECT config.fn_email_bozza_modifica(pg_temp.i('B'), '{"ambito":"OPERATORE"}'::jsonb);

SELECT is(pg_temp.bozza('B'), 'OPERATORE|nessuno|S|pgtap ambito',
  '4) l''autore la passa a personale: senza reparto, e l''account e'' quello di sistema');

SELECT pg_temp.sono('COLLEGA');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"oggetto":"non la vedo"}')),
  'E_EMAIL_BOZZA_NOT_FOUND',
  '5) la bozza personale non e'' piu'' del reparto: il collega non la trova');

SELECT pg_temp.sono('AUTORE');
SELECT config.fn_email_bozza_modifica(pg_temp.i('B'), '{"ambito":"REPARTO"}'::jsonb);

SELECT is(pg_temp.bozza('B'), 'REPARTO|R|R|pgtap ambito',
  '6) l''autore la riporta al reparto: tornano il reparto e il suo account');

-- ============================================================
-- 7..9. Il collega di reparto
-- ============================================================
SELECT pg_temp.sono('COLLEGA');
SELECT config.fn_email_bozza_modifica(
         pg_temp.i('B'), '{"oggetto":"corretto dal collega","ambito":"REPARTO"}'::jsonb);

SELECT is(pg_temp.bozza('B'), 'REPARTO|R|R|corretto dal collega',
  '7) il collega corregge l''oggetto; lo stesso ambito rimandato non e'' un cambio');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"oggetto":"non passa","ambito":"OPERATORE"}')),
  'E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE',
  '8) il collega non cambia l''ambito di una bozza che non ha scritto');

SELECT is(pg_temp.bozza('B'), 'REPARTO|R|R|corretto dal collega',
  '9) ... e il rifiuto non lascia scritto niente');

-- ============================================================
-- 10..11. I valori
-- ============================================================
SELECT pg_temp.sono('AUTORE');

SELECT is(
  concat_ws('|', dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"ambito":"SISTEMA"}')),
                 dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"ambito":null}'))),
  'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO|E_VALIDAZIONE',
  '10) SISTEMA non si sceglie; un ambito nullo e'' un ambito che manca');

SELECT is(
  concat_ws('|', dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"ambito":"OPERATORE","email_account_id":1}')),
                 dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"ambito":"REPARTO","unita_organizzativa_id":1}'))),
  'E_CAMPO_NON_AMMESSO|E_CAMPO_NON_AMMESSO',
  '11) il reparto e l''account seguono l''ambito: da fuori non si passano');

-- ============================================================
-- 12..13. Chi non ha un reparto
-- ============================================================
SELECT pg_temp.sono('SENZA_REPARTO');

-- L'account e' quello del reparto di un altro: se il verbo lo ricalcolasse, cambierebbe.
INSERT INTO _id SELECT 'P', config.fn_email_bozza_crea(jsonb_build_object(
  'ambito', 'OPERATORE', 'emittente_fiscale_id', (SELECT emittente_fiscale_id FROM _az),
  'oggetto', 'pgtap personale', 'corpo_html', '<p>pgtap</p>',
  'email_account_id', (SELECT reparto_id FROM _acc)));

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.modifica('P', '{"ambito":"REPARTO"}')),
  NULL,
  '12) chi non ha un reparto e lo chiede non e'' rifiutato');

SELECT config.fn_email_bozza_modifica(pg_temp.i('P'), '{"ambito":"REPARTO"}'::jsonb);

SELECT is(pg_temp.bozza('P'), 'OPERATORE|nessuno|R|pgtap personale',
  '13) ... la bozza resta personale, e l''account non si muove');

-- ============================================================
-- 14. La bozza di sistema
-- ============================================================
SELECT pg_temp.sono('SA');

INSERT INTO _id SELECT 'S', config.fn_email_bozza_crea(jsonb_build_object(
  'ambito', 'SISTEMA', 'oggetto', 'pgtap sistema', 'corpo_html', '<p>pgtap</p>',
  'email_account_id', (SELECT sistema_id FROM _acc)));

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.modifica('S', '{"ambito":"OPERATORE"}')),
  'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO',
  '14) una bozza di sistema non diventa la bozza di una persona');

-- ============================================================
-- 15. Il super admin non e' l'autore
-- ============================================================
-- La posta d'azienda si guarda dentro un'azienda scelta, anche da super admin.
SELECT set_config('app.current_emittente_id', (SELECT emittente_fiscale_id::text FROM _az), true);

SELECT is(
  concat_ws('|',
            COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"oggetto":"dal super admin"}')), 'PASSA'),
            dbops.fn_pgtap_codice_errore(pg_temp.modifica('B', '{"ambito":"OPERATORE"}'))),
  'PASSA|E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE',
  '15) il super admin corregge la bozza di un altro, ma l''ambito lo cambia solo l''autore');

SELECT * FROM finish();
ROLLBACK;
