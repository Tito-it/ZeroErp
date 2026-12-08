-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file costruisce due aziende da proprietario e
--   imposta il contesto operatore a mano, caso per caso, solo dove prova la
--   policy.
-- pgtap-runner: owner
-- pgtap-runner-motivo: la tabella la scrivono solo i verbi dell'iscrizione,
--   che arrivano col lotto L8: oggi l'unica strada per costruire una domanda e'
--   il proprietario. La policy si prova con ALTER TABLE … FORCE ROW LEVEL
--   SECURITY, locale alla transazione (come rls/test-rls-offerte-satelliti):
--   il proprietario non e' superuser e non puo' fare SET ROLE.
-- pgTAP test per Zero ERP
--
-- La domanda d'iscrizione: la tabella, i suoi vincoli, la lettura
-- dell'operatore, la scadenza.
--   script.fn_identificativo_fiscale_forma       il building block (20261206-11)
--   anagrafiche.trgfn_soggetti_normalize          lo usa (20261206-12)
--   anagrafiche.emittenti_fiscali_porte           la chiave con l'azienda (20261206-13)
--   anagrafiche.iscrizioni                        la tabella (20261206-14); il motivo
--                                                 anche in RICHIESTA (20261206-69); il
--                                                 codice in motivo, il testo in
--                                                 motivo_rifiuto (20261208-01)
--   anagrafiche.vw_iscrizioni_lista               la lista delle domande (20261208-05)
--   rls_iscrizioni_ef_whitelist                   la policy (20261206-15)
--   90_end/20261206-17                            l'app legge e non scrive
--   CSV automation_rules_tbl, id 30               la regola CLEANUP_AT
-- Brief: brief-db-accessi-area-clienti §5.6.5 punto 5, §5.15.10 (lotto L5);
--   D-IS-3 (b), D-P5, D-P7, B4, Q-IS-1; §5.15.18 (R-B6-1, Q-LI-1 a).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due aziende A e B, ciascuna con la
--   sua porta e un'utility gestita; le domande nascono qui. Gli indirizzi
--   delle porte portano una chiave casuale sotto .test.
--
-- Elenco test (plan 17):
--   La forma
--    1) il building block: maiuscole, senza spazi, vuoto -> NULL, IMMUTABLE
--    2) la tabella in RLS con una sola policy, FOR SELECT
--    3) l'app legge e non scrive
--    4) una domanda IN_ATTESA buona nasce
--   Le chiavi
--    5) ⛔ la porta di A con l'azienda B: fk_iscrizioni_porta_dell_azienda
--    6) ⛔ un'utility che l'azienda non gestisce: fk_iscrizioni_utility_dell_azienda
--   La forma dei dati dichiarati
--    7) ⛔ email non minuscola o con spazi; identificativo assente; non nella
--       forma del building block
--    8) ⛔ una seconda IN_ATTESA sulla stessa chiave (partita IVA NULL anche
--       qui: NULLS NOT DISTINCT); un'altra email o un'altra porta passano, e
--       la stessa chiave in RICHIESTA pure
--   Stato, esito, scadenza
--    9) ⛔ IN_ATTESA senza scadenza; RICHIESTA con la scadenza
--   10) ⛔ CONFERMATA senza data o senza soggetto; RIFIUTATA o RICHIESTA
--       senza motivo; IN_ATTESA con un motivo (chk_iscrizioni_motivo,
--       20261206-69, Q-L8-11)
--   11) CONFERMATA e RIFIUTATA complete nascono (la rifiutata dall'operatore:
--       il codice della richiesta e il testo)
--   La lettura dell'operatore
--   12) l'operatore di A vede le domande di A e non quelle di B; senza
--       ruolo OPERATORE nella sessione non vede niente
--   La pulizia (framework CLEANUP)
--   13) la regola della tabella: 30 giorni, base esito_at
--   14) il giro sul pregresso: la CONFERMATA senza scadenza la riceve
--       (esito + 30 giorni), la RICHIESTA no
--   15) il purge: cade la IN_ATTESA col token scaduto, resta la RICHIESTA
--   Il codice e il testo (20261208-01)
--   16) ⛔ un motivo fuori dal vocabolario; un testo vuoto o con spazi ai
--       bordi; il testo fuori da RIFIUTATA; la RIFIUTATA col solo codice
--       VESTE_REVOCATA nasce
--   La lista (20261208-05)
--   17) l'operatore di A vede dalla vista le sole domande di A, coi display
--       (porta, azienda, natura, nominativo, identificativo) e le chiavi
--       i18n; la chiave del motivo solo dove c'e' il codice
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

-- Esegue un'istruzione e ne restituisce il nome del vincolo violato, lo
-- SQLSTATE per un altro errore, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome di vincolo, nessuna colonna
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT 'pgtap-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) || '.test' AS host;

CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Due utility senza PDP: la prima gestita da A e da B, la seconda da nessuno dei due.
CREATE TEMP TABLE _u AS
SELECT u.id, row_number() OVER (ORDER BY u.id) AS n
  FROM config.utilities u
 WHERE NOT u.richiede_pdp
 ORDER BY u.id
 LIMIT 2;
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
SELECT m.soggetto_ruolo_id, (SELECT id FROM _u WHERE n = 1)
  FROM _mondi m
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO NOTHING;
DELETE FROM anagrafiche.emittenti_fiscali_utilities
 WHERE utility_id = (SELECT id FROM _u WHERE n = 2)
   AND emittente_soggetto_ruolo_id IN (SELECT soggetto_ruolo_id FROM _mondi);

-- Una porta per azienda.
CREATE TEMP TABLE _porte AS
SELECT m.lato, m.soggetto_ruolo_id AS azienda, dbops.fn_pgtap_crea_porta(m.soggetto_ruolo_id) AS porta
  FROM _mondi m;

-- Il resto della chiave: la natura del privato, lo stato IT, un soggetto per l'esito.
CREATE TEMP TABLE _c AS
SELECT (SELECT id FROM config.tipi_soggetto_dettaglio WHERE codice_interno = 'PR') AS natura,
       script.fn_stato_id_da_iso2('IT') AS stato,
       (SELECT id FROM _u WHERE n = 1) AS utility,
       (SELECT sr.soggetto_id FROM anagrafiche.soggetti_ruoli sr
         WHERE sr.id = (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) AS soggetto;

-- Una domanda: lato, email, codice fiscale, stato, scadenza, e le colonne
-- dell'esito quando servono. Restituisce l'istruzione, per pg_temp.codice.
CREATE OR REPLACE FUNCTION pg_temp.domanda(
    p_lato text, p_email text, p_cf text,
    p_stato text DEFAULT 'IN_ATTESA',
    p_cleanup text DEFAULT 'now() + interval ''1 day''',
    p_esito text DEFAULT 'NULL', p_soggetto boolean DEFAULT false, p_motivo text DEFAULT NULL,
    p_azienda_di text DEFAULT NULL, p_utility integer DEFAULT NULL, p_motivo_rifiuto text DEFAULT NULL)
RETURNS text LANGUAGE sql AS $$
    SELECT format(
        'INSERT INTO anagrafiche.iscrizioni (porta_id, emittente_soggetto_ruolo_id, utility_id, email, '
        'tipo_soggetto_dettaglio_id, stato_id, codice_fiscale, cognome, nome, stato, cleanup_at, esito_at, '
        'soggetto_id, motivo, motivo_rifiuto) VALUES (%s, %s, %s, %L, %s, %s, %L, ''Rossi'', ''Mario'', %L, %s, %s, '
        '%s, %L, %L)',
        (SELECT porta FROM _porte WHERE lato = p_lato),
        (SELECT azienda FROM _porte WHERE lato = COALESCE(p_azienda_di, p_lato)),
        COALESCE(p_utility, (SELECT utility FROM _c)),
        p_email, (SELECT natura FROM _c), (SELECT stato FROM _c), p_cf,
        p_stato, p_cleanup, p_esito,
        CASE WHEN p_soggetto THEN quote_literal((SELECT soggetto FROM _c)) ELSE 'NULL' END,
        p_motivo, p_motivo_rifiuto)
$$;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    concat_ws('|',
        script.fn_identificativo_fiscale_forma(' rss mra 80a01 h501u '),
        coalesce(script.fn_identificativo_fiscale_forma('   '), 'NULL'),
        coalesce(script.fn_identificativo_fiscale_forma(NULL), 'NULL'),
        (SELECT p.provolatile FROM pg_proc p
          WHERE p.oid = 'script.fn_identificativo_fiscale_forma(text)'::regprocedure)),
    'RSSMRA80A01H501U|NULL|NULL|i',
    '1. il building block: maiuscole, senza spazi, vuoto -> NULL, IMMUTABLE');

SELECT is(
    (SELECT c.relrowsecurity::text FROM pg_class c WHERE c.oid = 'anagrafiche.iscrizioni'::regclass)
    || '|' || (SELECT string_agg(p.policyname || ':' || p.cmd, ',') FROM pg_policies p
                WHERE p.schemaname = 'anagrafiche' AND p.tablename = 'iscrizioni'),
    'true|rls_iscrizioni_ef_whitelist:SELECT',
    '2. la tabella e'' in RLS, con una sola policy, FOR SELECT');

SELECT is(
    concat_ws('|',
        has_table_privilege('zeroerp_app', 'anagrafiche.iscrizioni', 'SELECT'),
        has_table_privilege('zeroerp_app', 'anagrafiche.iscrizioni', 'INSERT'),
        has_table_privilege('zeroerp_app', 'anagrafiche.iscrizioni', 'UPDATE'),
        has_table_privilege('zeroerp_app', 'anagrafiche.iscrizioni', 'DELETE')),
    't|f|f|f',
    '3. l''app legge le domande e non le scrive');

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', 'mario@esempio.test', 'RSSMRA80A01H501U')),
    'ok',
    '4. una domanda IN_ATTESA buona nasce');

-- ============================================================
-- Le chiavi
-- ============================================================
SELECT is(
    pg_temp.codice(pg_temp.domanda('A', 'altro@esempio.test', 'RSSMRA80A01H501U', p_azienda_di := 'B')),
    'fk_iscrizioni_porta_dell_azienda',
    '5. la porta di A con l''azienda B non entra');

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', 'altro@esempio.test', 'RSSMRA80A01H501U',
                                   p_utility := (SELECT id FROM _u WHERE n = 2))),
    'fk_iscrizioni_utility_dell_azienda',
    '6. un''utility che l''azienda non gestisce non entra');

-- ============================================================
-- La forma dei dati dichiarati
-- ============================================================
SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('A', 'Mario@Esempio.test', 'VRDLGU80A01H501X')),
        pg_temp.codice(pg_temp.domanda('A', ' luigi@esempio.test', 'VRDLGU80A01H501X')),
        pg_temp.codice(pg_temp.domanda('A', 'luigi@esempio.test', NULL)),
        pg_temp.codice(pg_temp.domanda('A', 'luigi@esempio.test', 'vrdlgu80a01h501x'))),
    'chk_iscrizioni_email_forma|chk_iscrizioni_email_forma|chk_iscrizioni_identificativo_presente|chk_iscrizioni_identificativo_forma',
    '7. email minuscola e senza spazi; identificativo presente e nella forma del building block');

SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('A', 'mario@esempio.test', 'RSSMRA80A01H501U')),
        pg_temp.codice(pg_temp.domanda('A', 'mario2@esempio.test', 'RSSMRA80A01H501U')),
        pg_temp.codice(pg_temp.domanda('B', 'mario@esempio.test', 'RSSMRA80A01H501U')),
        pg_temp.codice(pg_temp.domanda('A', 'mario@esempio.test', 'RSSMRA80A01H501U', 'RICHIESTA', 'NULL',
                                       p_motivo := 'DA_VERIFICARE'))),
    'uq_iscrizioni_in_attesa|ok|ok|ok',
    '8. una IN_ATTESA per porta, email e identificativo (NULL uguale a NULL); fuori dalla chiave o in RICHIESTA passa');

-- ============================================================
-- Stato, esito, scadenza
-- ============================================================
SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'IN_ATTESA', 'NULL')),
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'RICHIESTA',
                                       p_motivo := 'DA_VERIFICARE'))),
    'chk_iscrizioni_scadenza|chk_iscrizioni_scadenza',
    '9. la IN_ATTESA scade sempre; la RICHIESTA non scade');

SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'CONFERMATA', 'NULL',
                                       'NULL', true)),
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'CONFERMATA', 'NULL',
                                       'now()', false)),
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()')),
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'RICHIESTA', 'NULL')),
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X',
                                       p_motivo := 'DA_VERIFICARE'))),
    'chk_iscrizioni_esito_decisa|chk_iscrizioni_confermata_soggetto|chk_iscrizioni_motivo|chk_iscrizioni_motivo'
    || '|chk_iscrizioni_motivo',
    '10. la CONFERMATA vuole la data e il soggetto; la RIFIUTATA e la RICHIESTA il motivo, la IN_ATTESA nessuno');

SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('A', 'anna@esempio.test', 'BNCNNA80A41H501X', 'CONFERMATA', 'NULL',
                                       'now() - interval ''10 days''', true)),
        pg_temp.codice(pg_temp.domanda('B', 'anna@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()', false, 'DA_VERIFICARE', p_motivo_rifiuto := 'Dati non veri'))),
    'ok|ok',
    '11. la CONFERMATA e la RIFIUTATA complete nascono');

-- ============================================================
-- La lettura dell'operatore
-- ============================================================
ALTER TABLE anagrafiche.iscrizioni FORCE ROW LEVEL SECURITY;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _vista_a AS
SELECT count(*) FILTER (WHERE i.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A')) AS di_a,
       count(*) FILTER (WHERE i.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'B')) AS di_b
  FROM anagrafiche.iscrizioni i;
SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);
CREATE TEMP TABLE _vista_cliente AS
SELECT count(*) AS n FROM anagrafiche.iscrizioni i
 WHERE i.emittente_soggetto_ruolo_id IN (SELECT azienda FROM _porte);

ALTER TABLE anagrafiche.iscrizioni NO FORCE ROW LEVEL SECURITY;

SELECT is(
    (SELECT di_a || '|' || di_b FROM _vista_a) || '|' || (SELECT n FROM _vista_cliente),
    '4|0|0',
    '12. l''operatore di A vede le quattro domande di A e nessuna di B; una sessione non OPERATORE nessuna');

-- ============================================================
-- La pulizia (framework CLEANUP)
-- ============================================================
SELECT is(
    (SELECT r.ttl_days || '|' || r.base_ts_column || '|' || coalesce(r.motivo_salto, 'NULL')
       FROM dbops.fn_cleanup_at_regola('anagrafiche', 'iscrizioni') r),
    '30|esito_at|NULL',
    '13. la regola della tabella: 30 giorni dall''esito');

-- La CONFERMATA del test 11 senza scadenza: la scrive il giro, come sul pregresso.
UPDATE anagrafiche.iscrizioni SET cleanup_at = NULL
 WHERE stato = 'CONFERMATA' AND emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A');
SELECT dbops.fn_apply_cleanup_at('anagrafiche', 'iscrizioni', 'esito_at', 30);
SELECT is(
    (SELECT string_agg(i.stato || ':' || coalesce((i.cleanup_at = i.esito_at + interval '30 days')::text, 'NULL'),
                       ',' ORDER BY i.stato)
       FROM anagrafiche.iscrizioni i
      WHERE i.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A')
        AND i.stato IN ('CONFERMATA', 'RICHIESTA')),
    'CONFERMATA:true,RICHIESTA:NULL',
    '14. il giro sul pregresso: la CONFERMATA scade 30 giorni dopo l''esito, la RICHIESTA no');

-- La IN_ATTESA di A: il suo token e' scaduto ieri.
UPDATE anagrafiche.iscrizioni SET cleanup_at = now() - interval '1 day'
 WHERE stato = 'IN_ATTESA' AND emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A');
SELECT dbops.fn_purge_cleanup_expired('anagrafiche', 'iscrizioni');
SELECT is(
    (SELECT string_agg(i.stato, ',' ORDER BY i.stato)
       FROM anagrafiche.iscrizioni i
      WHERE i.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A')),
    'CONFERMATA,RICHIESTA',
    '15. il purge toglie le IN_ATTESA scadute e lascia la RICHIESTA e la CONFERMATA non scaduta');

-- ============================================================
-- Il codice e il testo (20261208-01)
-- ============================================================
SELECT is(
    concat_ws('|',
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()', false, 'Dati non veri')),
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()', false, 'DA_VERIFICARE', p_motivo_rifiuto := ' Dati non veri')),
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()', false, 'DA_VERIFICARE', p_motivo_rifiuto := '')),
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'RICHIESTA', 'NULL',
                                       p_motivo := 'DA_VERIFICARE', p_motivo_rifiuto := 'Dati non veri')),
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'CONFERMATA', 'NULL',
                                       'now()', true, 'DA_VERIFICARE', p_motivo_rifiuto := 'Dati non veri')),
        pg_temp.codice(pg_temp.domanda('B', 'eva@esempio.test', 'BNCNNA80A41H501X', 'RIFIUTATA', 'NULL',
                                       'now()', false, 'VESTE_REVOCATA'))),
    'chk_iscrizioni_motivo_codice|chk_iscrizioni_motivo_rifiuto_testo|chk_iscrizioni_motivo_rifiuto_testo'
    || '|chk_iscrizioni_motivo|chk_iscrizioni_motivo|ok',
    '16. motivo e'' solo un codice; il testo dell''operatore non e'' vuoto, e c''e'' solo in RIFIUTATA');

-- ============================================================
-- La lista (20261208-05)
-- ============================================================
ALTER TABLE anagrafiche.iscrizioni FORCE ROW LEVEL SECURITY;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _lista_a AS
SELECT v.* FROM anagrafiche.vw_iscrizioni_lista v
 WHERE v.emittente_soggetto_ruolo_id IN (SELECT azienda FROM _porte);
ALTER TABLE anagrafiche.iscrizioni NO FORCE ROW LEVEL SECURITY;

SELECT is(
    (SELECT string_agg(concat_ws(':',
                l.stato, l.stato_key,
                coalesce(l.motivo_key, 'NULL'),
                l.ragione_sociale_completa,
                l.id_fiscale_univoco_cf_piva,
                l.natura_codice_interno,
                (l.porta_url = p.url)::text,
                (l.emittente_ragione_sociale = s_ef.ragione_sociale_completa)::text,
                (l.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A'))::text),
            ',' ORDER BY l.stato)
       FROM _lista_a l
       JOIN anagrafiche.emittenti_fiscali_porte p ON p.id = l.porta_id
       JOIN anagrafiche.soggetti_ruoli sr ON sr.id = l.emittente_soggetto_ruolo_id
       JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr.soggetto_id),
    'CONFERMATA:anagrafiche.iscrizioni.stato.confermata:NULL:Rossi Mario:BNCNNA80A41H501X:PR:true:true:true,'
    || 'RICHIESTA:anagrafiche.iscrizioni.stato.richiesta:anagrafiche.iscrizioni.motivo.da_verificare:Rossi Mario:'
    || 'RSSMRA80A01H501U:PR:true:true:true',
    '17. dalla vista l''operatore di A vede solo le domande di A, coi display e le chiavi i18n');

SELECT * FROM finish();
ROLLBACK;
