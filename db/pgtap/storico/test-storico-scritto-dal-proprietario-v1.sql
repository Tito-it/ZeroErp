-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test — lo STORICO lo scrive il proprietario, l'applicazione lo legge
--   script.trgfn_storico_generic · dbops.fn_storico_arma_scope ·
--   script.fn_nome_utente_di_sessione · la postura di zeroerp_app su storico
--
-- Brief: brief-db-storico-scrivibile-dall-app (D-S-6, D-S-7, D-S-8, R-4; giro 1)
-- ChangeSet: 20_code 20261128-39 · -41 · -42 · -44 · 90_end 20261128-51 ·
--            90_end/ci_apply/20260205-41 (v_schemi_sola_lettura_app; il trigger lo chiude la
--            specie delle funzioni trigger DEFINER, 90_end/20261223-76) ·
--            scripts/sql/provision_zeroerp.sql (fase post)
--
-- ⭐ UN ARCHIVIO CHE CHI LO PRODUCE PUO' RISCRIVERE NON PROVA NIENTE. Il trigger
--   dello storico e' SECURITY DEFINER del proprietario: la shadow la scrive solo
--   lui, l'applicazione la legge. Il limite resta quello del modello: si protegge
--   da un backend che SBAGLIA (un ORM che scrive nello storico, un UPDATE su una
--   versione vecchia), non da uno manomesso — il nome dell'operatore lo dichiara
--   il backend con la GUC app.jwt_user.
--
-- ⚠️ PERCHE' GIRA COME L'APPLICAZIONE (runner di default). Il soggetto e'
--   zeroerp_app: ciò che puo' e non puo' fare sullo storico. Le asserzioni di
--   postura usano has_*_privilege(ruolo, …), che non dipende dal ruolo connesso;
--   quelle di comportamento (42501) hanno senso solo come app.
--   Da app session_user = zeroerp_app: e' proprio cio' che ruolo_sessione deve
--   dire, mentre current_user DENTRO il trigger e' il proprietario.
--
-- ⚠️ PERCHE' E' UN PRESIDIO. Le TRE sedi della postura (forward, loop ci_apply,
--   provisioning fase post) e la convergenza shadow per shadow possono perdere
--   la regola ciascuna per conto suo: questo file e' il rosso che lo dice
--   (linee-guida-sql §11.8). Su dev i test 5-10 dipendono dal provisioning da
--   superuser per le shadow che il migratore non possiede.
--
-- ⚠️ NON PROVATO QUI: il guard in testa al trigger (madre di un altro ruolo →
--   E_SCRIPT_CHIAMATA_NON_VALIDA). Dall'app non si raggiunge, ed e' il punto:
--   senza EXECUTE l'app non monta il trigger (test 20). Da owner ogni tabella
--   creata e' del proprietario, e un'altra non si costruisce senza SET ROLE. Il
--   guard e' difesa in profondita' per un EXECUTE riconcesso per sbaglio.
--
-- La madre di prova: anagrafiche.catasto_unita_immobiliari, storicizzata e
--   registrata (memoria continua), scrivibile dall'app, senza RLS e senza
--   colonne obbligatorie da riempire. La riga la costruisce il test; il
--   ROLLBACK la toglie con le sue versioni.
--
-- Elenco test (plan 21):
--   IL TRIGGER
--    1  : SECURITY DEFINER
--    2  : search_path fissato (pg_catalog, pg_temp)
--    3  : niente EXECUTE a zeroerp_app
--    4  : niente EXECUTE a PUBLIC
--   LA POSTURA DELLE SHADOW
--    5  : gemello «esiste»: ci sono madri col trigger, e hanno la shadow
--    6  : zeroerp_app non ha INSERT, UPDATE ne' DELETE su nessuna tabella di storico
--    7  : zeroerp_app legge ogni shadow (SELECT)
--    8  : nessuna policy di scrittura sulle tabelle di storico (R-4)
--    9  : nessuna shadow ha FORCE ROW LEVEL SECURITY (il proprietario scrive senza policy)
--   10  : ogni shadow ha ruolo_sessione, e user_insert col default del BB
--   11  : dbops.fn_grant_storico_shadows non esiste piu'
--   IL COMPORTAMENTO
--   12  : INSERT diretto su una shadow → 42501
--   13  : UPDATE diretto su una shadow → 42501
--   14  : gemello: la madre di prova ha il trigger e la shadow
--   15  : l'UPDATE della madre lascia la versione nuova
--   16  : ⭐ la versione porta user_insert = l'operatore della GUC
--   17  : ⭐ e ruolo_sessione = l'utente di connessione (zeroerp_app)
--   18  : la versione iniziale (lo stato di prima) porta lo stesso autore
--   19  : senza GUC, user_insert = l'utente di connessione
--   20  : ⛔ l'app non puo' montare il trigger su una tabella sua → 42501
--   21  : il BB: senza GUC risponde l'utente di connessione
--
-- Read-only: tutto dentro BEGIN;/ROLLBACK;.
-- ------------------------------------------------------------

BEGIN;

-- Contesto applicativo: la madre di prova non e' in RLS, ma la riga sta qui
-- perche' il preambolo e' un contratto (guardrail_pgtap_preambolo) e perche' il
-- trigger del tx_id legge la sessione.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

-- Canale dblink spento: gli audit e le versioni di prova muoiono col ROLLBACK.
SET LOCAL myapp.log_with_dblink = 'off';

-- ============================================================
-- 1-4. Il trigger
-- ============================================================
SELECT ok((SELECT p.prosecdef FROM pg_proc p WHERE p.oid = 'script.trgfn_storico_generic()'::regprocedure),
          '1. il trigger dello storico e'' SECURITY DEFINER: la shadow la scrive il proprietario');

SELECT ok((SELECT 'search_path=pg_catalog, pg_temp' = ANY (p.proconfig)
             FROM pg_proc p WHERE p.oid = 'script.trgfn_storico_generic()'::regprocedure),
          '2. search_path fissato a pg_catalog, pg_temp: una DEFINER non legge il percorso di chi la fa scattare');

SELECT is(has_function_privilege('zeroerp_app', 'script.trgfn_storico_generic()', 'EXECUTE'), false,
          '3. niente EXECUTE a zeroerp_app: non puo'' montarlo su una tabella sua');

SELECT ok(NOT EXISTS (SELECT 1 FROM pg_proc p, aclexplode(p.proacl) a
                       WHERE p.oid = 'script.trgfn_storico_generic()'::regprocedure
                         AND a.grantee = 0 AND a.privilege_type = 'EXECUTE')
          AND (SELECT p.proacl IS NOT NULL FROM pg_proc p WHERE p.oid = 'script.trgfn_storico_generic()'::regprocedure),
          '4. niente EXECUTE a PUBLIC (e un ACL esplicito: NULL vorrebbe dire i default, cioe'' PUBLIC)');

-- ============================================================
-- 5-11. La postura delle shadow
-- ============================================================
CREATE TEMP TABLE _sto ON COMMIT DROP AS
SELECT DISTINCT pg_catalog.to_regclass(format('storico.%I', c.relname)) AS sto_oid
  FROM pg_trigger t
  JOIN pg_class c ON c.oid = t.tgrelid
 WHERE t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure AND NOT t.tgisinternal;

SELECT ok((SELECT count(*) FROM _sto) > 0 AND (SELECT count(*) FROM _sto WHERE sto_oid IS NULL) = 0,
          '5. gemello «esiste»: ci sono madri col trigger, e ognuna ha la sua shadow');

-- Su TUTTE le tabelle dello schema, registri delle fusioni compresi: li scrivono
-- gli strumenti del proprietario. has_table_privilege con piu' privilegi
-- risponde vero se ce n'e' UNO.
SELECT is((SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'storico' AND c.relkind IN ('r', 'p')
              AND has_table_privilege('zeroerp_app', c.oid, 'INSERT, UPDATE, DELETE')),
          0::bigint,
          '6. zeroerp_app non ha INSERT, UPDATE ne'' DELETE su nessuna tabella di storico');

SELECT is((SELECT count(*) FROM _sto WHERE NOT has_table_privilege('zeroerp_app', sto_oid, 'SELECT')),
          0::bigint,
          '7. zeroerp_app legge ogni shadow: la sola lettura non e'' un divieto di leggere');

SELECT is((SELECT count(*) FROM pg_policy pol
             JOIN pg_class c ON c.oid = pol.polrelid
             JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'storico' AND pol.polcmd <> 'r'),
          0::bigint,
          '8. nessuna policy di scrittura su storico: il proprietario non passa dalla RLS');

SELECT is((SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'storico' AND c.relforcerowsecurity),
          0::bigint,
          '9. nessuna tabella di storico ha FORCE ROW LEVEL SECURITY: senza policy di scrittura fermerebbe il trigger');

-- Il default di user_insert si riconosce dalla dipendenza dal BB, non dal testo
-- (pg_get_expr toglie lo schema che sta nel search_path di chi legge).
SELECT is((SELECT count(*) FROM _sto s
            WHERE NOT EXISTS (SELECT 1 FROM pg_attribute a
                               WHERE a.attrelid = s.sto_oid AND a.attname = 'ruolo_sessione' AND NOT a.attisdropped)
               OR NOT EXISTS (SELECT 1 FROM pg_attribute a
                                JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
                                JOIN pg_depend dep ON dep.classid = 'pg_attrdef'::regclass AND dep.objid = d.oid
                                                  AND dep.refclassid = 'pg_proc'::regclass
                                                  AND dep.refobjid = 'script.fn_nome_utente_di_sessione()'::regprocedure
                               WHERE a.attrelid = s.sto_oid AND a.attname = 'user_insert')),
          0::bigint,
          '10. ogni shadow ha ruolo_sessione e user_insert col default script.fn_nome_utente_di_sessione');

SELECT hasnt_function('dbops', 'fn_grant_storico_shadows',
          '11. dbops.fn_grant_storico_shadows non esiste: i privilegi che concedeva sono quelli tolti');

-- ============================================================
-- 12-13. Comportamento: il permesso si controlla prima delle righe.
--   Colonne che ESISTONO: su una assente il parser risponderebbe 42703.
-- ============================================================
SELECT throws_ok(
    $$ INSERT INTO storico.catasto_unita_immobiliari (catasto_unita_immobiliari_id) SELECT 1 WHERE false $$,
    '42501', NULL,
    '12. INSERT diretto su una shadow → permesso negato (42501): una versione non si inventa');
SELECT throws_ok(
    $$ UPDATE storico.catasto_unita_immobiliari SET id = id WHERE false $$,
    '42501', NULL,
    '13. UPDATE diretto su una shadow → permesso negato (42501): una versione non si riscrive');

-- ============================================================
-- 14-19. L'UPDATE della madre, come l'applicazione
-- ============================================================
SELECT ok(EXISTS (SELECT 1 FROM pg_trigger t
                   WHERE t.tgrelid = 'anagrafiche.catasto_unita_immobiliari'::regclass
                     AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure)
          AND pg_catalog.to_regclass('storico.catasto_unita_immobiliari') IS NOT NULL,
          '14. gemello: la madre di prova ha il trigger dello storico e la sua shadow');

SELECT set_config('app.jwt_user', 'pgtap.storico@zero', true);

CREATE TEMP TABLE _riga ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO anagrafiche.catasto_unita_immobiliari (foglio_catastale, particella)
    VALUES ('PGT', '1')
    RETURNING id)
SELECT id FROM ins;

UPDATE anagrafiche.catasto_unita_immobiliari SET particella = '2'
 WHERE id = (SELECT id FROM _riga);

SELECT is((SELECT count(*) FROM storico.catasto_unita_immobiliari s
            WHERE s.catasto_unita_immobiliari_id = (SELECT id FROM _riga)
              AND s.valid_to IS NULL AND s.snapshot ->> 'particella' = '2'),
          1::bigint,
          '15. l''UPDATE della madre fatto dall''app lascia la versione nuova: il trigger scrive per lei');

SELECT is((SELECT s.user_insert FROM storico.catasto_unita_immobiliari s
            WHERE s.catasto_unita_immobiliari_id = (SELECT id FROM _riga) AND s.valid_to IS NULL),
          'pgtap.storico@zero',
          '16. user_insert della versione = l''operatore della GUC, come user_update della madre');

SELECT is((SELECT s.ruolo_sessione FROM storico.catasto_unita_immobiliari s
            WHERE s.catasto_unita_immobiliari_id = (SELECT id FROM _riga) AND s.valid_to IS NULL),
          session_user::text,
          '17. ruolo_sessione = l''utente di connessione: la porta del database, non il proprietario del trigger');

SELECT is((SELECT s.user_insert || '|' || s.ruolo_sessione FROM storico.catasto_unita_immobiliari s
            WHERE s.catasto_unita_immobiliari_id = (SELECT id FROM _riga) AND s.tipo_operazione = 1),
          'pgtap.storico@zero|' || session_user,
          '18. la versione iniziale (lo stato di prima) porta lo stesso autore');

SELECT set_config('app.jwt_user', '', true);
UPDATE anagrafiche.catasto_unita_immobiliari SET particella = '3'
 WHERE id = (SELECT id FROM _riga);

SELECT is((SELECT s.user_insert FROM storico.catasto_unita_immobiliari s
            WHERE s.catasto_unita_immobiliari_id = (SELECT id FROM _riga) AND s.valid_to IS NULL),
          session_user::text,
          '19. senza GUC user_insert = l''utente di connessione, non il proprietario del trigger');

-- ============================================================
-- 20. ⛔ Montarlo da fuori. Una tabella temporanea e' dell'app, e l'app la puo'
--   creare ovunque abbia TEMP: e' la strada piu' corta per far scrivere al
--   trigger, come proprietario, in una shadow omonima.
-- ============================================================
CREATE TEMP TABLE catasto_unita_immobiliari (id bigint) ON COMMIT DROP;
SELECT throws_ok(
    $$ CREATE TRIGGER zz_pgtap_monta AFTER UPDATE ON pg_temp.catasto_unita_immobiliari
         FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('catasto_unita_immobiliari_id') $$,
    '42501', NULL,
    '20. l''app non puo'' montare il trigger dello storico su una tabella sua: niente EXECUTE');

-- ============================================================
-- 21. Il BB
-- ============================================================
SELECT is(script.fn_nome_utente_di_sessione(), session_user::text,
          '21. il BB senza GUC risponde l''utente di connessione');

SELECT * FROM finish();
ROLLBACK;
