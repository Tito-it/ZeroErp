-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file agisce da SUPER_ADMIN di fixture e da
--   operatore: il contesto lo imposta a mano, caso per caso.
-- pgTAP test per Zero ERP
--
-- La porta dice dov'e' e quale e' la principale; l'invito vuole una porta da
-- cui entrare.
--   script.fn_porta_url_canonico          la forma dell'url pubblico (20261204-23)
--   anagrafiche.emittenti_fiscali_porte   url e principale (20261204-24)
--   script.fn_porta_dell_indirizzo        la porta di un indirizzo (20261204-25;
--                                         il percorso dall'url, 20261204-35)
--   script.fn_azienda_della_porta         ritirata (20261204-27)
--   script.fn_url_porta_principale        il link dell'azienda (20261204-28)
--   anagrafiche.fn_crea_porta_emittente,
--   anagrafiche.fn_modifica_porta_emittente  url e principale (-29, -30)
--   anagrafiche.fn_invita_veste,
--   anagrafiche.fn_togli_revoca_veste     la porta principale per l'invito (-31, -32)
--   dbops.fn_pgtap_crea_porta             la fixture (20261204-33)
--   Brief: brief-db-accessi-area-clienti §5.14 (D-PO-1 … D-PO-4; V-PO-2 del §5.14.5).
--   Il confronto, i verbi di base e le vesti della porta li prova
--   anagrafiche/test-porte-emittente-v1.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): tre aziende col loro operatore; A
--   riceve le porte dai verbi, C non ne ha finche' la fixture non gliene apre
--   una. Gli indirizzi portano una chiave casuale sotto .test: la ricerca delle
--   porte guarda tutte le porte, e quelle dei dati di sviluppo non entrano nel
--   caso. Il passaggio delle righe gia' scritte (20261204-24, l'UPDATE dei dati
--   di sviluppo) non si prova qui: da zero la tabella e' vuota.
--
-- Elenco test (plan 22):
--   La forma dell'url
--    1) le forme buone: schema e host minuscoli, www. resta, la porta TCP
--       resta tranne quella dello schema, senza schema https, il percorso
--       tiene le maiuscole e perde barre, query e frammento
--    2) le forme senza porta: vuoto, NULL, schema non web, credenziali, porta
--       TCP fuori campo (anche di dodici cifre), segmenti .., non ASCII
--    3) idempotente, e la chiave e' la forma canonica dell'url
--   La forma degli oggetti
--    4) la tabella: url e principale NOT NULL, i tre CHECK nuovi, il vecchio
--       CHECK ritirato, una principale per azienda (indice unico parziale)
--    5) le funzioni: la ricerca e il link STABLE, INVOKER e dell'app; la forma
--       IMMUTABLE; il risolutore ritirato; una sola firma del verbo di modifica
--   La principale
--    6) la prima porta dell'azienda nasce principale, con url e chiave
--    7) la seconda no; il link dell'azienda e' l'url della prima
--    8) p_principale true sposta il titolo, e il link lo segue
--    9) spegnere la principale le toglie il titolo: il link manca,
--       E_AZIENDA_SENZA_PORTA
--   10) una porta nuova su un'azienda senza principale nasce principale
--   11) riaccendere una porta non le ridà il titolo; p_principale false lo toglie
--   12) ⛔ spenta e principale insieme: E_SCRIPT_CHIAMATA_NON_VALIDA
--   13) ⛔ un url con uno schema non web: E_PORTA_INDIRIZZO_NON_VALIDO
--   La porta di un indirizzo
--   14) host e percorso: la richiesta scrive /rossi, la porta /Rossi; si trova
--       la porta, col suo url e il percorso nella grafia dell'url (/Rossi)
--   15) la porta solo host: percorso vuoto; un indirizzo sconosciuto: nessuna riga
--   16) una porta spenta non si trova
--   Il link e l'invito
--   17) ⛔ un'azienda senza porte: E_AZIENDA_SENZA_PORTA; azienda NULL:
--       E_SCRIPT_CHIAMATA_NON_VALIDA
--   18) ⛔ l'invito di una veste CLIENTE su un'azienda senza porta principale:
--       E_AZIENDA_SENZA_PORTA, e la veste non nasce
--   19) la fixture apre la porta (principale) e rimette il contesto; poi
--       l'invito passa
--   20) ⛔ il nuovo invito su un'azienda che ha spento la principale:
--       E_AZIENDA_SENZA_PORTA
--   21) il fornitore, senza azienda, si invita anche senza porte
--   22) ⛔ chi non ha il permesso riceve il rifiuto del permesso, non quello
--       della porta (il permesso viene prima)
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- Esegue un'istruzione e ne restituisce il codice di dominio, lo SQLSTATE per
-- un altro errore, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome d'errore, nessuna colonna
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
-- La chiave casuale degli indirizzi.
CREATE TEMP TABLE _k AS
SELECT 'pgtap-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) || '.test' AS host;

-- Tre aziende col loro operatore; l'operatore di C ha il livello TUTTO su
-- anagrafiche (invita).
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'C' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'C'), 'anagrafiche', 'TUTTO');

-- Un cliente col conto su C, nato dall'operatore di C; un fornitore.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'C')); END $ctx$;
CREATE TEMP TABLE _cliente AS
SELECT c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Porte url cliente C', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')) c;
CREATE TEMP TABLE _fo AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('Porte url fornitore pgTAP'), 'FO') AS sr;
SET CONSTRAINTS ALL IMMEDIATE;

-- Le credenziali invitate.
CREATE TEMP TABLE _cred (chi text, auth_user_id int);
DO $cred$
DECLARE
    v_chi text;
    v_au  int;
BEGIN
    FOREACH v_chi IN ARRAY ARRAY['cliente', 'fornitore'] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_porte_url_' || v_chi || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (v_chi, v_au);
    END LOOP;
END
$cred$;

-- Lo stato delle porte di A: chi=attivo/principale, nell'ordine del nome.
-- plpgsql: un corpo SQL si valida alla creazione, prima che _porte esista.
CREATE OR REPLACE FUNCTION pg_temp.stato_porte() RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_esito text;
BEGIN
    SELECT string_agg(format('%s=%s/%s', x.chi, p.attivo, p.principale), ',' ORDER BY x.chi)
      INTO v_esito
      FROM _porte x JOIN anagrafiche.emittenti_fiscali_porte p ON p.id = x.id;
    RETURN v_esito;
END $$;

-- ============================================================
-- 1-3 La forma dell'url
-- ============================================================
SELECT is(
    (SELECT string_agg(coalesce(script.fn_porta_url_canonico(c.dato), 'NULL'), ' | ' ORDER BY c.n)
       FROM (VALUES (1, 'HTTPS://WWW.Pgtap.Example.IT:443/Rossi/?q=1#x'),
                    (2, 'clienti.rossi.it'),
                    (3, 'http://localhost:5173/'),
                    (4, '  http://X.it:80//a//B/  '),
                    (5, 'https://x.it:08443'),
                    (6, 'http://x.it:443')) c(n, dato)),
    'https://www.pgtap.example.it/Rossi | https://clienti.rossi.it | http://localhost:5173 | http://x.it/a/B'
    || ' | https://x.it:8443 | http://x.it:443',
    '1. l''url: schema e host minuscoli, www. resta, porta TCP tranne quella dello schema, https di default, percorso con le maiuscole');

SELECT is(
    (SELECT string_agg(coalesce(script.fn_porta_url_canonico(c.dato), 'NULL'), ' | ' ORDER BY c.n)
       FROM (VALUES (1, ''), (2, '   '), (3, NULL), (4, 'ftp://x.it'), (5, 'https://u@x.it'),
                    (6, 'https://x.it:70000'), (7, 'https://x.it:123456789012'), (8, 'https://x.it/a/../b'),
                    (9, 'https://caffè.it'), (10, 'https://x.it:0')) c(n, dato)),
    'NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL',
    '2. senza forma: vuoto, NULL, schema non web, credenziali, porta TCP fuori campo, .., non ASCII');

SELECT is(
    (SELECT string_agg(
                (script.fn_porta_url_canonico(script.fn_porta_url_canonico(c.dato))
                    = script.fn_porta_url_canonico(c.dato))::text
                || '/' || script.fn_porta_indirizzo_canonico(script.fn_porta_url_canonico(c.dato)),
                ' | ' ORDER BY c.n)
       FROM (VALUES (1, 'HTTPS://WWW.Pgtap.Example.IT:8443/Rossi/'), (2, 'http://localhost:5173/')) c(n, dato)),
    'true/pgtap.example.it/rossi | true/localhost',
    '3. l''url e'' idempotente, e la chiave e'' la sua forma canonica');

-- ============================================================
-- 4-5 La forma degli oggetti
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s',
                   (SELECT string_agg(a.attname || '=' || a.attnotnull::text, ',' ORDER BY a.attname)
                      FROM pg_attribute a
                     WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                       AND a.attname IN ('url', 'principale')),
                   (SELECT string_agg(k.conname, ',' ORDER BY k.conname)
                      FROM pg_constraint k
                     WHERE k.conrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                       AND k.contype = 'c'),
                   (SELECT count(*) FROM pg_index i
                     WHERE i.indrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                       AND i.indisunique
                       AND pg_get_expr(i.indpred, i.indrelid) = 'principale'
                       AND i.indkey::text = (SELECT a.attnum::text FROM pg_attribute a
                                              WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                                                AND a.attname = 'emittente_soggetto_ruolo_id')),
                   (SELECT pg_get_constraintdef(k.oid) LIKE '%fn_porta_indirizzo_canonico((url)::text)%'
                      FROM pg_constraint k
                     WHERE k.conname = 'chk_emittenti_fiscali_porte_indirizzo_dall_url'))),
    'principale=true,url=true|chk_emittenti_fiscali_porte_indirizzo_dall_url,'
    || 'chk_emittenti_fiscali_porte_principale_accesa,chk_emittenti_fiscali_porte_url_canonico|1|t',
    '4. la tabella: url e principale NOT NULL, i tre CHECK (la chiave deriva dall''url), una principale per azienda');

SELECT is(
    (SELECT string_agg(format('%s=%s/%s/%s', p.proname, p.provolatile, p.prosecdef,
                              has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')), ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('script.fn_porta_dell_indirizzo(text)'::regprocedure,
                      'script.fn_url_porta_principale(bigint)'::regprocedure,
                      'script.fn_porta_url_canonico(text)'::regprocedure))
    || '|' || (SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'script' AND p.proname = 'fn_azienda_della_porta')
    || '|' || (SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'anagrafiche' AND p.proname = 'fn_modifica_porta_emittente'),
    'fn_porta_dell_indirizzo=s/f/t,fn_porta_url_canonico=i/f/t,fn_url_porta_principale=s/f/t|0|1',
    '5. ricerca e link STABLE e INVOKER, la forma IMMUTABLE, dell''app; il risolutore ritirato; una firma della modifica');

-- ============================================================
-- 6-13 La principale (dal SUPER_ADMIN di fixture)
-- ============================================================
CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('Porte url pgTAP') AS ctx;

CREATE TEMP TABLE _porte AS
SELECT 'p1' AS chi,
       anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                           'WWW.' || (SELECT host FROM _k) || ':8443/Rossi/') AS id;

SELECT is(
    (SELECT format('%s|%s|%s|%s', p.url, p.indirizzo, p.attivo, p.principale)
       FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _porte WHERE chi = 'p1')),
    format('https://www.%s:8443/Rossi|%s/rossi|t|t', (SELECT host FROM _k), (SELECT host FROM _k)),
    '6. la prima porta dell''azienda nasce principale, con l''url e la chiave che ne deriva');

INSERT INTO _porte
SELECT 'p2', anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                                 'http://due.' || (SELECT host FROM _k));
SELECT is(
    pg_temp.stato_porte() || '|' ||
    script.fn_url_porta_principale((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')),
    format('p1=t/t,p2=t/f|https://www.%s:8443/Rossi', (SELECT host FROM _k)),
    '7. la seconda porta non e'' principale; il link dell''azienda e'' l''url della prima');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'p2'),
                                               'http://due.' || (SELECT host FROM _k), true, true);
SELECT is(
    pg_temp.stato_porte() || '|' ||
    script.fn_url_porta_principale((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')),
    format('p1=t/f,p2=t/t|http://due.%s', (SELECT host FROM _k)),
    '8. p_principale true sposta il titolo, e il link lo segue');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'p2'),
                                               'http://due.' || (SELECT host FROM _k), false);
SELECT is(
    pg_temp.stato_porte() || '|' ||
    pg_temp.codice(format('SELECT script.fn_url_porta_principale(%s)',
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'))),
    'p1=t/f,p2=f/f|E_AZIENDA_SENZA_PORTA',
    '9. spegnere la principale le toglie il titolo: l''azienda resta senza link');

INSERT INTO _porte
SELECT 'p3', anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                                 'tre.' || (SELECT host FROM _k));
SELECT is(
    pg_temp.stato_porte(),
    'p1=t/f,p2=f/f,p3=t/t',
    '10. una porta nuova su un''azienda senza principale nasce principale');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'p2'),
                                               'http://due.' || (SELECT host FROM _k), true);
SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'p3'),
                                               'tre.' || (SELECT host FROM _k), true, false);
SELECT is(
    pg_temp.stato_porte(),
    'p1=t/f,p2=t/f,p3=t/f',
    '11. riaccendere una porta non le ridà il titolo; p_principale false lo toglie');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_modifica_porta_emittente(%s, %L, false, true) $q$,
                          (SELECT id FROM _porte WHERE chi = 'p1'), 'WWW.' || (SELECT host FROM _k) || ':8443/Rossi')),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '12. spenta e principale insieme: E_SCRIPT_CHIAMATA_NON_VALIDA');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, %L) $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                          'ftp://quattro.' || (SELECT host FROM _k))),
    'E_PORTA_INDIRIZZO_NON_VALIDO',
    '13. un url con uno schema non web: E_PORTA_INDIRIZZO_NON_VALIDO');

-- ============================================================
-- 14-16 La porta di un indirizzo
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s', pd.porta_id = (SELECT id FROM _porte WHERE chi = 'p1'), pd.url, pd.percorso)
       FROM script.fn_porta_dell_indirizzo('https://www.' || (SELECT host FROM _k) || '/rossi/ordini/3?x=1') pd),
    format('t|https://www.%s:8443/Rossi|/Rossi', (SELECT host FROM _k)),
    '14. la richiesta in minuscolo trova la porta /Rossi, e il percorso ha la grafia dell''url');

SELECT is(
    (SELECT format('%s|%s', pd.porta_id = (SELECT id FROM _porte WHERE chi = 'p3'), pd.percorso = '')
       FROM script.fn_porta_dell_indirizzo('tre.' || (SELECT host FROM _k) || '/login') pd)
    || '|' || (SELECT count(*) FROM script.fn_porta_dell_indirizzo('ignota.' || (SELECT host FROM _k))),
    't|t|0',
    '15. la porta solo host ha il percorso vuoto; un indirizzo sconosciuto non ha porta');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'p2'),
                                               'http://due.' || (SELECT host FROM _k), false);
SELECT is(
    (SELECT count(*) FROM script.fn_porta_dell_indirizzo('due.' || (SELECT host FROM _k)))::int,
    0,
    '16. una porta spenta non si trova');

SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima));

-- ============================================================
-- 17-22 Il link e l'invito
-- ============================================================
SELECT is(
    pg_temp.codice(format('SELECT script.fn_url_porta_principale(%s)',
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')))
    || '|' || pg_temp.codice('SELECT script.fn_url_porta_principale(NULL)'),
    'E_AZIENDA_SENZA_PORTA|E_SCRIPT_CHIAMATA_NON_VALIDA',
    '17. un''azienda senza porte non ha link; azienda NULL: E_SCRIPT_CHIAMATA_NON_VALIDA');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'C')); END $ctx$;
SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_invita_veste(%s, %s, 'CLIENTE', %s) $q$,
                          (SELECT auth_user_id FROM _cred WHERE chi = 'cliente'),
                          (SELECT soggetto_ruolo_id FROM _cliente),
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')))
    || '|' || (SELECT count(*) FROM anagrafiche.identita_digitali idg
                WHERE idg.auth_user_id = (SELECT auth_user_id FROM _cred WHERE chi = 'cliente')),
    'E_AZIENDA_SENZA_PORTA|0',
    '18. l''invito su un''azienda senza porta principale non parte, e la veste non nasce');

CREATE TEMP TABLE _porta_c AS
SELECT dbops.fn_pgtap_crea_porta((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')) AS id;
CREATE TEMP TABLE _invito AS
SELECT anagrafiche.fn_invita_veste((SELECT auth_user_id FROM _cred WHERE chi = 'cliente'),
                                   (SELECT soggetto_ruolo_id FROM _cliente), 'CLIENTE',
                                   (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')) AS id;
SELECT is(
    (SELECT format('%s|%s|%s', p.principale, p.url LIKE 'https://pgtap-%.test',
                   current_setting('app.current_user_id') = (SELECT auth_user_id FROM _mondi WHERE lato = 'C')::text)
       FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _porta_c))
    || '|' || (SELECT count(*) FROM _invito WHERE id IS NOT NULL),
    't|t|t|1',
    '19. la fixture apre la porta principale e rimette il contesto; poi l''invito passa');

-- Il nuovo invito dopo la revoca, con la principale di C spenta.
SELECT anagrafiche.fn_revoca_veste((SELECT id FROM _invito));
DELETE FROM _prima;
INSERT INTO _prima SELECT dbops.fn_pgtap_entra_come_super_admin('Porte url pgTAP');
SELECT anagrafiche.fn_modifica_porta_emittente(
           (SELECT id FROM _porta_c),
           (SELECT p.url FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _porta_c)),
           false);
SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima));
SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_togli_revoca_veste(%s)', (SELECT id FROM _invito))),
    'E_AZIENDA_SENZA_PORTA',
    '20. il nuovo invito su un''azienda che ha spento la principale: E_AZIENDA_SENZA_PORTA');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_invita_veste(%s, %s, 'FORNITORE_PORTALE', NULL) $q$,
                          (SELECT auth_user_id FROM _cred WHERE chi = 'fornitore'), (SELECT sr FROM _fo))),
    'ok',
    '21. il fornitore, senza azienda, si invita anche senza porte');

-- L'operatore di B non ha il livello: il rifiuto e' del permesso, prima della porta.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
-- Senza livello e fuori perimetro: rifiuta il guard, con l'uno o l'altro codice.
SELECT ok(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_invita_veste(%s, %s, 'CLIENTE', %s) $q$,
                          (SELECT auth_user_id FROM _cred WHERE chi = 'cliente'),
                          (SELECT soggetto_ruolo_id FROM _cliente),
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'C')))
        IN ('E_PERMESSO_NEGATO', 'E_SCOPE_EMITTENTE'),
    '22. chi non ha il permesso riceve il rifiuto del permesso, non quello della porta');

SELECT * FROM finish();
ROLLBACK;
