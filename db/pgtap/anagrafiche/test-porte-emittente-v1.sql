-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file agisce da SUPER_ADMIN di fixture, da
--   operatore e da sessione vuota: il contesto lo imposta a mano, caso per caso.
-- pgTAP test per Zero ERP
--
-- Le porte delle aziende: l'indirizzo da cui il cliente entra nell'area clienti
-- della sua azienda.
--   script.fn_porta_indirizzo_canonico     la forma canonica (20261203-36)
--   anagrafiche.emittenti_fiscali_porte    la tabella (20261203-37), sola lettura
--                                          per l'app (20261203-42)
--   script.fn_porta_dell_indirizzo         il risolutore (20261204-25; prima
--                                          script.fn_azienda_della_porta, ritirata)
--   anagrafiche.fn_crea_porta_emittente,
--   anagrafiche.fn_modifica_porta_emittente  i verbi del SUPER_ADMIN (-39, -40)
--   script.fn_vesti_della_porta            le vesti di chi entra (20261203-41)
--   Brief: brief-db-accessi-area-clienti §5.13 (lotti C e G), A4, E-2, E-6; §5.14
--   (l'url e la principale li prova anagrafiche/test-porte-url-principale-v1).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): due aziende, un cliente su ciascuna,
--   un fornitore, una credenziale con una veste CLIENTE per azienda e una veste
--   FORNITORE_PORTALE. Gli indirizzi delle porte portano una chiave casuale:
--   il risolutore guarda tutte le porte, e quelle dei dati di sviluppo non
--   devono entrare nel caso.
--
-- Elenco test (plan 22):
--   La forma canonica
--    1) le forme buone: schema, www., porta TCP, maiuscole, query, frammento,
--       barre doppie e finale, punto finale dell'host si tolgono
--    2) le forme senza porta: vuoto, NULL, credenziali, trattino in testa,
--       segmenti . e .., caratteri non ASCII, spazi, trattino basso, oltre 255
--    3) la forma e' idempotente
--   La forma degli oggetti
--    4) la tabella: CHECK della forma canonica, indirizzo unico, nessuna RLS
--    5) ⛔ l'app la legge e basta: SELECT si', INSERT, UPDATE, DELETE no
--    6) i due verbi e le due letture sono SECURITY DEFINER, col search_path
--       fissato, e l'app li esegue; la forma canonica e' IMMUTABLE
--   I verbi del SUPER_ADMIN
--    7) ⛔ un operatore che non e' SUPER_ADMIN non crea una porta: E_PERMESSO_NEGATO
--    8) ⛔ senza utente in sessione: E_PERMESSO_NEGATO (fail-closed)
--    9) il SUPER_ADMIN la crea, e la porta nasce nella forma canonica, accesa
--   10) ⛔ un indirizzo senza forma: E_PORTA_INDIRIZZO_NON_VALIDO
--   11) ⛔ lo stesso indirizzo per un'altra azienda, scritto in un'altra forma:
--       E_PORTA_INDIRIZZO_OCCUPATO
--   12) ⛔ anche una porta spenta tiene il suo indirizzo
--   13) la modifica cambia l'indirizzo, nella forma canonica
--   14) ⛔ la modifica non prende l'indirizzo di un'altra porta
--   Il risolutore
--   15) l'indirizzo uguale, e il prefisso fino a una barra
--   16) la porta piu' lunga vince; un prefisso che non finisce a una barra no
--   17) spenta la piu' lunga, risponde la piu' corta; sconosciuta: NULL
--   Le vesti della porta
--   18) dalla porta di A: la veste CLIENTE su A e il fornitore
--   19) dalla porta di B: la veste CLIENTE su B e il fornitore
--   20) una veste spenta non entra; la credenziale di un operatore non ha
--       vesti della porta; una credenziale NULL nemmeno
--   21) ⛔ una porta sconosciuta: E_PORTA_NON_TROVATA
--   22) ⛔ una porta spenta: E_PORTA_NON_TROVATA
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

-- Due aziende col loro operatore (tecnico, non SUPER_ADMIN).
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Un cliente per azienda, ciascuno nato dal suo operatore (il conto prende
-- l'azienda di chi agisce); un fornitore.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _clienti AS
SELECT 'A' AS lato, c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Porte cliente A', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
INSERT INTO _clienti
SELECT 'B', c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Porte cliente B', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B')) c;
CREATE TEMP TABLE _fo AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('Porte fornitore pgTAP'), 'FO') AS sr;
SET CONSTRAINTS ALL IMMEDIATE;

-- La credenziale che entra: una veste CLIENTE per azienda, una FORNITORE_PORTALE;
-- una seconda credenziale con una veste CLIENTE spenta su A.
CREATE TEMP TABLE _cred (chi text, auth_user_id int);
DO $cred$
DECLARE
    v_au int;
BEGIN
    FOREACH v_au IN ARRAY ARRAY[1, 2] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_porte_' || v_au || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (CASE WHEN (SELECT count(*) FROM _cred) = 0 THEN 'entra' ELSE 'spenta' END, v_au);
    END LOOP;
END
$cred$;

CREATE TEMP TABLE _vesti AS
SELECT 'CLIENTE_A' AS chi,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'entra'),
                                 (SELECT soggetto_ruolo_id FROM _clienti WHERE lato = 'A'),
                                 'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true) AS id
UNION ALL
SELECT 'CLIENTE_B',
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'entra'),
                                 (SELECT soggetto_ruolo_id FROM _clienti WHERE lato = 'B'),
                                 'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'), true)
UNION ALL
SELECT 'FORNITORE',
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'entra'),
                                 (SELECT sr FROM _fo), 'FORNITORE_PORTALE', NULL, true)
UNION ALL
SELECT 'SPENTA',
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred WHERE chi = 'spenta'),
                                 (SELECT soggetto_ruolo_id FROM _clienti WHERE lato = 'A'),
                                 'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), false);

-- Le vesti della porta in una riga: tipo@azienda (A, B o -), in ordine di nome
--   (l'ordine dell'enum mette CLIENTE, aggiunto dopo, in fondo).
-- ⚠️ format('%s') scrive un booleano t/f, non true/false.
CREATE OR REPLACE FUNCTION pg_temp.vesti(p_auth_user_id integer, p_indirizzo text) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(
               v.ruolo_applicativo::text || '@' ||
               coalesce((SELECT m.lato FROM _mondi m WHERE m.soggetto_ruolo_id = v.emittente_soggetto_ruolo_id), '-'),
               ',' ORDER BY v.ruolo_applicativo::text, v.emittente_soggetto_ruolo_id), '')
      FROM script.fn_vesti_della_porta(p_auth_user_id, p_indirizzo) v
$$;

-- L'azienda della porta come lato (A, B o NULL).
CREATE OR REPLACE FUNCTION pg_temp.lato(p_indirizzo text) RETURNS text
LANGUAGE sql AS $$
    SELECT (SELECT m.lato FROM _mondi m
             WHERE m.soggetto_ruolo_id = (SELECT pd.emittente_soggetto_ruolo_id
                                            FROM script.fn_porta_dell_indirizzo(p_indirizzo) pd))
$$;

-- ============================================================
-- 1-3 La forma canonica
-- ============================================================
SELECT is(
    (SELECT string_agg(coalesce(script.fn_porta_indirizzo_canonico(c.dato), 'NULL'), ' | ' ORDER BY c.n)
       FROM (VALUES (1, 'HTTPS://WWW.Pgtap.Example.IT:8443/Rossi/?q=1#x'),
                    (2, 'x.it/'),
                    (3, '  x.it//a//b/  '),
                    (4, 'x.it.'),
                    (5, 'xn--caff-dma.it/area-clienti'),
                    (6, 'http://localhost:8000')) c(n, dato)),
    'pgtap.example.it/rossi | x.it | x.it/a/b | x.it | xn--caff-dma.it/area-clienti | localhost',
    '1. la forma canonica toglie schema, www., porta TCP, maiuscole, query, frammento, barre in piu'' e il punto finale');

SELECT is(
    (SELECT string_agg(coalesce(script.fn_porta_indirizzo_canonico(c.dato), 'NULL'), ' | ' ORDER BY c.n)
       FROM (VALUES (1, ''), (2, '   '), (3, NULL), (4, 'utente@x.it'), (5, '-x.it'),
                    (6, 'x.it/a/../b'), (7, 'x.it/./a'), (8, 'caffè.it'), (9, 'x.it/a b'),
                    (10, 'x_y.it'), (11, repeat('a', 250) || '.it/abcd')) c(n, dato)),
    'NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL | NULL',
    '2. senza forma: vuoto, NULL, credenziali, trattino in testa, . e .., non ASCII, spazi, trattino basso, oltre 255');

SELECT is(
    (SELECT count(*)::int
       FROM (VALUES ('HTTPS://WWW.Pgtap.Example.IT:8443/Rossi/?q=1#x'), ('x.it//a//b/'), ('x.it.')) c(dato)
      WHERE script.fn_porta_indirizzo_canonico(script.fn_porta_indirizzo_canonico(c.dato))
            IS DISTINCT FROM script.fn_porta_indirizzo_canonico(c.dato)),
    0,
    '3. la forma canonica e'' idempotente');

-- ============================================================
-- 4-6 La forma degli oggetti
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s',
                   EXISTS (SELECT 1 FROM pg_constraint k
                            WHERE k.conrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                              AND k.contype = 'c'
                              AND pg_get_constraintdef(k.oid) LIKE '%fn_porta_indirizzo_canonico%'),
                   EXISTS (SELECT 1 FROM pg_index i
                            WHERE i.indrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                              AND i.indisunique AND NOT i.indisprimary
                              AND i.indkey::text = (SELECT a.attnum::text FROM pg_attribute a
                                                     WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_porte'::regclass
                                                       AND a.attname = 'indirizzo')),
                   c.relrowsecurity)
       FROM pg_class c WHERE c.oid = 'anagrafiche.emittenti_fiscali_porte'::regclass),
    't|t|f',
    '4. la tabella: CHECK della forma canonica, indirizzo unico, nessuna RLS');

SELECT is(
    format('%s|%s|%s|%s',
           has_table_privilege('zeroerp_app', 'anagrafiche.emittenti_fiscali_porte', 'SELECT'),
           has_table_privilege('zeroerp_app', 'anagrafiche.emittenti_fiscali_porte', 'INSERT'),
           has_table_privilege('zeroerp_app', 'anagrafiche.emittenti_fiscali_porte', 'UPDATE'),
           has_table_privilege('zeroerp_app', 'anagrafiche.emittenti_fiscali_porte', 'DELETE')),
    't|f|f|f',
    '5. l''app legge le porte e basta: le scrivono solo i verbi');

SELECT is(
    (SELECT string_agg(format('%s=%s/%s/%s', p.proname, p.prosecdef, p.proconfig IS NOT NULL,
                              has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')), ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('anagrafiche.fn_crea_porta_emittente(bigint, text)'::regprocedure,
                      'anagrafiche.fn_modifica_porta_emittente(bigint, text, boolean, boolean)'::regprocedure,
                      'script.fn_vesti_della_porta(integer, text)'::regprocedure))
    || ';' ||
    (SELECT p.provolatile::text FROM pg_proc p
      WHERE p.oid = 'script.fn_porta_indirizzo_canonico(text)'::regprocedure),
    'fn_crea_porta_emittente=t/t/t,fn_modifica_porta_emittente=t/t/t,fn_vesti_della_porta=t/t/t;i',
    '6. i verbi e le vesti della porta sono SECURITY DEFINER col search_path fissato, dell''app; la forma e'' IMMUTABLE');

-- ============================================================
-- 7-14 I verbi del SUPER_ADMIN
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, %L) $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), (SELECT host FROM _k))),
    'E_PERMESSO_NEGATO',
    '7. un operatore che non e'' SUPER_ADMIN non crea una porta');

SELECT set_config('app.current_user_id', '', true);
SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, %L) $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), (SELECT host FROM _k))),
    'E_PERMESSO_NEGATO',
    '8. senza utente in sessione: E_PERMESSO_NEGATO');

-- Da qui il SUPER_ADMIN di fixture.
CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('Porte pgTAP') AS ctx;

-- Le porte: A sull'host, B sull'host col percorso /rossi, A sull'host /spenta.
CREATE TEMP TABLE _porte AS
SELECT 'A' AS chi,
       anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                           'https://WWW.' || (SELECT host FROM _k) || ':8443/') AS id
UNION ALL
SELECT 'B',
       anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
                                           (SELECT host FROM _k) || '/rossi');

SELECT is(
    (SELECT format('%s|%s', p.indirizzo, p.attivo)
       FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _porte WHERE chi = 'A')),
    (SELECT host FROM _k) || '|t',
    '9. il SUPER_ADMIN crea la porta: nella forma canonica, accesa');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, 'utente@x.it') $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'))),
    'E_PORTA_INDIRIZZO_NON_VALIDO',
    '10. un indirizzo senza forma: E_PORTA_INDIRIZZO_NON_VALIDO');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, %L) $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
                          'HTTP://' || upper((SELECT host FROM _k)))),
    'E_PORTA_INDIRIZZO_OCCUPATO',
    '11. lo stesso indirizzo per un''altra azienda, in un''altra forma: E_PORTA_INDIRIZZO_OCCUPATO');

INSERT INTO _porte
SELECT 'SPENTA',
       anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                           (SELECT host FROM _k) || '/spenta');
SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'SPENTA'),
                                               (SELECT host FROM _k) || '/spenta', false);
SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_crea_porta_emittente(%s, %L) $q$,
                          (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
                          (SELECT host FROM _k) || '/spenta')),
    'E_PORTA_INDIRIZZO_OCCUPATO',
    '12. una porta spenta tiene il suo indirizzo');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'SPENTA'),
                                               'https://' || (SELECT host FROM _k) || '/Spenta-Due/', false);
SELECT is(
    (SELECT format('%s|%s', p.indirizzo, p.attivo)
       FROM anagrafiche.emittenti_fiscali_porte p WHERE p.id = (SELECT id FROM _porte WHERE chi = 'SPENTA')),
    (SELECT host FROM _k) || '/spenta-due|f',
    '13. la modifica cambia l''indirizzo, nella forma canonica');

SELECT is(
    pg_temp.codice(format($q$ SELECT anagrafiche.fn_modifica_porta_emittente(%s, %L, false) $q$,
                          (SELECT id FROM _porte WHERE chi = 'SPENTA'),
                          (SELECT host FROM _k) || '/rossi')),
    'E_PORTA_INDIRIZZO_OCCUPATO',
    '14. la modifica non prende l''indirizzo di un''altra porta');

-- ============================================================
-- 15-17 Il risolutore
-- ============================================================
SELECT is(
    concat_ws(',', pg_temp.lato((SELECT host FROM _k)),
                   pg_temp.lato('https://www.' || (SELECT host FROM _k) || '/ordini/12?x=1')),
    'A,A',
    '15. l''indirizzo uguale, e il prefisso fino a una barra');

SELECT is(
    concat_ws(',', pg_temp.lato((SELECT host FROM _k) || '/rossi'),
                   pg_temp.lato((SELECT host FROM _k) || '/rossi/ordini'),
                   pg_temp.lato((SELECT host FROM _k) || '/rossini')),
    'B,B,A',
    '16. la porta piu'' lunga vince; /rossini non e'' /rossi');

SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'B'),
                                               (SELECT host FROM _k) || '/rossi', false);
SELECT is(
    coalesce(pg_temp.lato((SELECT host FROM _k) || '/rossi/ordini'), 'NULL') || ',' ||
    coalesce(pg_temp.lato('sconosciuta.' || (SELECT host FROM _k)), 'NULL'),
    'A,NULL',
    '17. spenta la piu'' lunga risponde la piu'' corta; una porta sconosciuta: NULL');
SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'B'),
                                               (SELECT host FROM _k) || '/rossi', true);

-- ============================================================
-- 18-22 Le vesti della porta
-- ============================================================
SELECT is(pg_temp.vesti((SELECT auth_user_id FROM _cred WHERE chi = 'entra'), (SELECT host FROM _k)),
    'CLIENTE@A,FORNITORE_PORTALE@-',
    '18. dalla porta di A: la veste CLIENTE su A e il fornitore');

SELECT is(pg_temp.vesti((SELECT auth_user_id FROM _cred WHERE chi = 'entra'), (SELECT host FROM _k) || '/rossi/'),
    'CLIENTE@B,FORNITORE_PORTALE@-',
    '19. dalla porta di B: la veste CLIENTE su B e il fornitore');

SELECT is(
    concat_ws('/', pg_temp.vesti((SELECT auth_user_id FROM _cred WHERE chi = 'spenta'), (SELECT host FROM _k)),
                   pg_temp.vesti((SELECT auth_user_id FROM _mondi WHERE lato = 'A'), (SELECT host FROM _k)),
                   pg_temp.vesti(NULL, (SELECT host FROM _k))),
    '//',
    '20. la veste spenta non entra; la credenziale dell''operatore e quella NULL non hanno vesti della porta');

SELECT is(
    pg_temp.codice(format($q$ SELECT * FROM script.fn_vesti_della_porta(%s, %L) $q$,
                          (SELECT auth_user_id FROM _cred WHERE chi = 'entra'), 'sconosciuta.' || (SELECT host FROM _k))),
    'E_PORTA_NON_TROVATA',
    '21. una porta sconosciuta: E_PORTA_NON_TROVATA');

-- La porta spenta e' l'unica sul suo indirizzo: un host a se'.
INSERT INTO _porte
SELECT 'SOLA',
       anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
                                           'sola.' || (SELECT host FROM _k));
SELECT anagrafiche.fn_modifica_porta_emittente((SELECT id FROM _porte WHERE chi = 'SOLA'),
                                               'sola.' || (SELECT host FROM _k), false);
SELECT is(
    pg_temp.codice(format($q$ SELECT * FROM script.fn_vesti_della_porta(%s, %L) $q$,
                          (SELECT auth_user_id FROM _cred WHERE chi = 'entra'), 'sola.' || (SELECT host FROM _k))),
    'E_PORTA_NON_TROVATA',
    '22. una porta spenta: E_PORTA_NON_TROVATA');

SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima));

SELECT * FROM finish();
ROLLBACK;
