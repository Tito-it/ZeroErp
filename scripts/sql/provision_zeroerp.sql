\set ON_ERROR_STOP on
-- ============================================================================
-- ZeroErp — Provisioning dei RUOLI DI SISTEMA (modello unico)
-- ----------------------------------------------------------------------------
-- Brief: docs/it/dev/work-done/2026/brief-db-ruoli-di-sistema.md §3, §4
--
-- I nomi dei ruoli sono di SISTEMA e non si configurano: il database li nomina
-- (grant, policy, presidi). Chi installa e vuole un utente suo lo AGGIUNGE come
-- membro di un ruolo di sistema, non lo rinomina.
--
--   zeroerp_owner  proprietario di TUTTI gli oggetti del progetto, tranne le
--                  funzioni che dbops.sec_functions_owner vuole di un
--                  superuser (il canale dblink le rifiuta altrimenti). Lo usano
--                  Liquibase e `manage.py migrate`.
--   zeroerp_job    il demone pgAgent. Non possiede niente: puo' SOLO chiamare
--                  le procedure dei job (maintenance.proc_*_job), che sono
--                  SECURITY DEFINER di zeroerp_owner (20261014-55).
--   zeroerp_app    il backend. La sua postura la da' la fase post.
--   zeroerp_log    il canale dei registri fuori transazione (dblink). Nasce
--                  qui, PRIMA delle migrazioni: 90_end/20260905-38 gli da' il
--                  giornale dei job solo se il ruolo c'e' gia'. I suoi diritti
--                  su dbops.error_log e i parametri del canale li da'
--                  scripts/sql/provision_dblink_log_channel.sql, dopo.
--
-- ── Le tre fasi (variabile `fase`), da SUPERUSER ─────────────────────────────
--   ruoli  sul database `postgres`: crea i ruoli che mancano e il database
--          `db_name` con owner zeroerp_owner. Prima delle migrazioni.
--   pre    sul database del progetto, DOPO il provision-pre di Liquibase (che
--          gira da superuser e crea le sue tabelle e `internal`): le passa a
--          zeroerp_owner; da' i diritti su `pgagent`.
--   post   sul database del progetto, alla fine (dopo Liquibase, provision-post,
--          ci_apply, `manage.py migrate`): la postura di zeroerp_app, EXECUTE di
--          zeroerp_job sulle procedure dei job, l'AMBIENTE dell'installazione
--          (-v ambiente=SVILUPPO|PRODUZIONE, vedi sotto), ripassa la proprieta',
--          e VERIFICA che l'owner sia uno solo — se no si ferma, nominando gli
--          oggetti.
--
-- ── ⛔ L'ambiente (dal 2026-10-16) ───────────────────────────────────────────
--   Si sceglie all'installazione, come le password: -v ambiente=SVILUPPO oppure
--   -v ambiente=PRODUZIONE alla fase post. Nessun default (decisione di Tid,
--   brief-db-processi-accensione-per-ambiente R-2): la prima volta, se manca, lo
--   script si ferma e chiede di scegliere. Poi e' IMMUTABILE: il parametro
--   diventa facoltativo, ma se c'e' deve coincidere col valore scritto.
--
-- ── ⛔ Le password (D-3) ──────────────────────────────────────────────────────
--   Nessun default. Si passano con -v owner_password=… -v job_password=…
--   -v app_password=… -v log_password=…, e servono SOLO per creare un ruolo che
--   manca: se manca il ruolo e manca la sua password, lo script si ferma.
--   ⚠️ Di un ruolo che ESISTE la password non si tocca mai: i ruoli sono di
--   CLUSTER, e lo stesso ruolo puo' servire un altro database (lo sviluppo).
--
-- Esempio (fase ruoli):
--   sudo -u postgres psql -d postgres -v fase=ruoli -v db_name=zeroerp_ruoli \
--        -v owner_password=… -v job_password=… -v app_password=… \
--        -v log_password=… \
--        < scripts/sql/provision_zeroerp.sql
-- Esempio (fase post, prima volta):
--   sudo -u postgres psql -d zeroerp_ruoli -v fase=post -v ambiente=SVILUPPO \
--        < scripts/sql/provision_zeroerp.sql
-- ============================================================================

-- ⛔ Ogni fermo e' un ERRORE VERO, non `\quit 1`: psql ignora il codice di
--   `\quit` («parametro in eccesso ignorato») ed esce con 0, cioe' un controllo
--   fallito risulterebbe riuscito a chi lo lancia da uno script.
\if :{?fase}
\else
DO $$ BEGIN RAISE EXCEPTION 'manca -v fase=ruoli|pre|post'; END $$;
\endif

SELECT :'fase' IN ('ruoli', 'pre', 'post') AS fase_valida \gset
\if :fase_valida
\else
DO $$ BEGIN RAISE EXCEPTION 'fase sconosciuta (attese: ruoli, pre, post)'; END $$;
\endif

SELECT rolsuper AS sono_superuser FROM pg_roles WHERE rolname = current_user \gset
\if :sono_superuser
\else
DO $$ BEGIN RAISE EXCEPTION 'il provisioning dei ruoli di sistema gira da superuser'; END $$;
\endif

-- Le password viaggiano come GUC di questa sessione, non interpolate nei blocchi
-- DO (psql non interpola dentro $$…$$). Vuoto = non passata.
\if :{?owner_password}
SELECT set_config('zeroerp.prov_owner_password', :'owner_password', false) \gset _x_
\endif
\if :{?job_password}
SELECT set_config('zeroerp.prov_job_password', :'job_password', false) \gset _x_
\endif
\if :{?app_password}
SELECT set_config('zeroerp.prov_app_password', :'app_password', false) \gset _x_
\endif
\if :{?log_password}
SELECT set_config('zeroerp.prov_log_password', :'log_password', false) \gset _x_
\endif

-- ============================================================================
-- FASE ruoli
-- ============================================================================
SELECT :'fase' = 'ruoli' AS fase_ruoli \gset
\if :fase_ruoli

\echo [ZeroErp] fase ruoli: i ruoli di sistema
DO $ruoli$
DECLARE
    r       record;
    v_pwd   text;
BEGIN
    FOR r IN SELECT * FROM (VALUES
        ('zeroerp_owner', 'zeroerp.prov_owner_password',
         'Proprietario degli oggetti di ZeroERP — progetto di Tid (Michele Carlo Titini). Ruolo di sistema: il nome non si cambia; un utente personale ne diventa membro con ALTER ROLE <utente> SET role = zeroerp_owner.'),
        ('zeroerp_job',   'zeroerp.prov_job_password',
         'Il demone pgAgent di ZeroERP. Non possiede niente: chiama soltanto le procedure dei job (maintenance.proc_*_job), che girano come zeroerp_owner. Ruolo di sistema: il nome non si cambia.'),
        ('zeroerp_app',   'zeroerp.prov_app_password',
         'Il backend di ZeroERP: NOBYPASSRLS, non proprietario, la RLS lo filtra. Ruolo di sistema: il nome non si cambia.'),
        ('zeroerp_log',   'zeroerp.prov_log_password',
         'Il canale dei registri di ZeroERP: scrive dbops.error_log e il giornale dei job su una connessione separata (dblink), cosi'' il verbale di un errore sopravvive al rollback. Solo INSERT. Ruolo di sistema: il nome non si cambia.')
    ) AS t(ruolo, guc, commento)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r.ruolo) THEN
            v_pwd := nullif(current_setting(r.guc, true), '');
            IF v_pwd IS NULL THEN
                RAISE EXCEPTION 'Il ruolo % manca e non e'' stata passata la sua password: nessun default (D-3).', r.ruolo;
            END IF;
            EXECUTE format('CREATE ROLE %I LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS PASSWORD %L',
                           r.ruolo, v_pwd);
            RAISE NOTICE 'creato il ruolo %', r.ruolo;
        END IF;
        -- ⛔ La postura e' parte del modello: un ruolo di sistema che esiste con
        --   attributi diversi non si «corregge» in silenzio, si segnala.
        IF EXISTS (SELECT 1 FROM pg_roles
                    WHERE rolname = r.ruolo
                      AND (rolsuper OR rolbypassrls OR rolcreaterole OR NOT rolcanlogin)) THEN
            RAISE EXCEPTION 'Il ruolo % esiste ma non ha la postura del modello (superuser, bypassrls, createrole o senza login): va guardato a mano.', r.ruolo;
        END IF;
        EXECUTE format('COMMENT ON ROLE %I IS %L', r.ruolo, r.commento);
    END LOOP;
END
$ruoli$;

-- ⭐ pg_read_all_stats a zeroerp_owner (D-6, Tid 2026-10-15). pg_stat_activity
--   maschera backend_start/state/query delle sessioni di un ALTRO ruolo, e il
--   ruolo che conta e' chi LEGGE (current_user), non il proprietario della vista.
--   Chi legge come proprietario — il digest (fn_conta_presidio, DEFINER), una
--   psql di un utente personale che lavora come owner — vedrebbe vuoto l'orario
--   delle sessioni di zeroerp_app in dbops.vw_processi_programmazione. Sola
--   lettura delle statistiche; ruolo di cluster, quindi qui e mai in un changeSet.
GRANT pg_read_all_stats TO zeroerp_owner;

\if :{?db_name}
SELECT format('CREATE DATABASE %I OWNER zeroerp_owner', :'db_name')
 WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'db_name')
\gexec
SELECT format('ALTER DATABASE %I OWNER TO zeroerp_owner', :'db_name')
\gexec
SELECT format('GRANT CONNECT ON DATABASE %I TO zeroerp_job, zeroerp_app, zeroerp_log', :'db_name')
\gexec
\endif

\endif

-- ============================================================================
-- Il passaggio di proprieta', condiviso da pre e post
-- ============================================================================
-- Si passano a zeroerp_owner gli SCHEMI e le RELAZIONI del progetto che non sono
-- suoi: esclusi gli schemi di sistema, gli oggetti di un'estensione, gli schemi
-- che ospitano un'estensione, lo schema `public` (lo possiede
-- pg_database_owner, cioe' gia' lui). Anche le FUNZIONI, TRANNE quelle che il
-- registro dbops.sec_functions_owner vuole di un superuser (il canale dblink) e
-- la funzione che lo applica: il provision-pre ne crea una da superuser
-- (internal.trgfn_block_project_metadata), trovata il 2026-10-14.
SELECT :'fase' IN ('pre', 'post') AS fase_db \gset
\if :fase_db

\echo [ZeroErp] fase :fase: proprieta a zeroerp_owner
-- ⚠️ Nessun apostrofo nelle righe \echo: per psql apre una stringa che non si
--   chiude («stringa tra virgolette non terminata», corsa del 2026-10-14).
DO $proprieta$
DECLARE
    r          record;
    -- ⛔ Il registro si legge DINAMICO: nella fase pre la tabella non esiste
    --   ancora, e un riferimento statico fallisce gia' quando la query si
    --   pianifica, anche dietro un `to_regclass(…) IS NOT NULL` (corsa del
    --   2026-10-14).
    v_registro text[] := ARRAY[]::text[];
BEGIN
    IF to_regclass('dbops.sec_functions_owner') IS NOT NULL THEN
        EXECUTE 'SELECT coalesce(array_agg(schema_name || ''.'' || function_name), ARRAY[]::text[])
                   FROM dbops.sec_functions_owner'
           INTO v_registro;
    END IF;

    FOR r IN
        SELECT n.nspname
          FROM pg_namespace n
         WHERE n.nspname !~ '^pg_' AND n.nspname NOT IN ('information_schema', 'public')
           AND pg_get_userbyid(n.nspowner) <> 'zeroerp_owner'
           AND NOT EXISTS (SELECT 1 FROM pg_depend d
                            WHERE d.classid = 'pg_namespace'::regclass AND d.objid = n.oid
                              AND d.deptype = 'e')
           -- ⚠️ `pgagent` e `topology` OSPITANO un'estensione senza esserne membri
           --   (pgagent lo crea un changeSet prima dell'estensione): non sono del
           --   progetto, e il loro proprietario non si tocca.
           AND NOT EXISTS (SELECT 1 FROM pg_extension e WHERE e.extnamespace = n.oid)
    LOOP
        EXECUTE format('ALTER SCHEMA %I OWNER TO zeroerp_owner', r.nspname);
    END LOOP;

    FOR r IN
        SELECT c.oid::regclass AS rel, c.relkind
          FROM pg_class c
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE c.relkind IN ('r', 'p', 'v', 'm', 'S', 'f')
           AND n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
           AND pg_get_userbyid(c.relowner) <> 'zeroerp_owner'
           AND NOT EXISTS (SELECT 1 FROM pg_depend d
                            WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid
                              AND d.deptype = 'e')
           -- una sequenza posseduta da una colonna segue la sua tabella
           AND NOT (c.relkind = 'S' AND EXISTS (SELECT 1 FROM pg_depend d
                                                  WHERE d.classid = 'pg_class'::regclass
                                                    AND d.objid = c.oid AND d.deptype IN ('a', 'i')))
    LOOP
        EXECUTE format('ALTER %s %s OWNER TO zeroerp_owner',
                       CASE r.relkind WHEN 'S' THEN 'SEQUENCE'
                                      WHEN 'v' THEN 'VIEW'
                                      WHEN 'm' THEN 'MATERIALIZED VIEW'
                                      WHEN 'f' THEN 'FOREIGN TABLE'
                                      ELSE 'TABLE' END,
                       r.rel);
    END LOOP;

    FOR r IN
        SELECT p.oid::regprocedure AS firma, p.prokind
          FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
           AND pg_get_userbyid(p.proowner) <> 'zeroerp_owner'
           AND NOT EXISTS (SELECT 1 FROM pg_depend d
                            WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid
                              AND d.deptype = 'e')
           AND NOT (n.nspname = 'dbops' AND p.proname = 'fn_sync_functions_owner')
           -- Il registro nasce con le migrazioni: nella fase pre e' vuoto.
           AND NOT (n.nspname || '.' || p.proname = ANY (v_registro))
    LOOP
        EXECUTE format('ALTER %s %s OWNER TO zeroerp_owner',
                       CASE r.prokind WHEN 'p' THEN 'PROCEDURE'
                                      WHEN 'a' THEN 'AGGREGATE'
                                      ELSE 'FUNCTION' END,
                       r.firma);
    END LOOP;
END
$proprieta$;

\endif

-- ============================================================================
-- FASE pre
-- ============================================================================
SELECT :'fase' = 'pre' AS fase_pre \gset
\if :fase_pre

\echo [ZeroErp] fase pre: pgagent
-- zeroerp_owner: i changeSet di 85_pgagent creano i job (liquibase-setup-workflow §2).
-- zeroerp_job: il demone legge e scrive le sue tabelle e chiama le sue funzioni.
DO $pgagent$
BEGIN
    IF to_regnamespace('pgagent') IS NULL THEN
        RAISE NOTICE 'pgagent non c''e'' in questo database: niente da dare';
        RETURN;
    END IF;
    GRANT USAGE ON SCHEMA pgagent TO zeroerp_owner, zeroerp_job;
    GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA pgagent TO zeroerp_owner, zeroerp_job;
    GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA pgagent TO zeroerp_owner, zeroerp_job;
    GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA pgagent TO zeroerp_job;
END
$pgagent$;

\endif

-- ============================================================================
-- FASE post
-- ============================================================================
SELECT :'fase' = 'post' AS fase_post \gset
\if :fase_post

\echo [ZeroErp] fase post: la postura di zeroerp_app
-- ⭐ Era scripts/sql/provision_db_roles.sql, con tre variabili (app_role,
--   app_password, migrator_role con default `titodb`): unificato qui il
--   2026-10-15 (brief-db-ruoli-di-sistema, fase 4). I nomi sono di SISTEMA e
--   non si passano piu'; la password di zeroerp_app serve solo a CREARE il
--   ruolo, ed e' la fase ruoli a farlo: qui il ruolo deve esistere, e la sua
--   password non si tocca mai (i ruoli sono di cluster: D-3).
-- ⚠️ Gira DOPO ENTRAMBI i migratori (Liquibase e `manage.py migrate`): i
--   `GRANT … ON ALL TABLES IN SCHEMA` sono una fotografia, e devono vedere
--   anche le tabelle di `django` e le shadow `storico.*` di `ci_apply`.
\set app_role zeroerp_app
\set migrator_role zeroerp_owner
SELECT current_database() AS db_name \gset
DO $app$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'zeroerp_app') THEN
        RAISE EXCEPTION 'Il ruolo zeroerp_app manca: lo crea la fase ruoli, prima delle migrazioni.';
    END IF;
END
$app$;

SELECT format('GRANT CONNECT, TEMP ON DATABASE %I TO %I', :'db_name', :'app_role')
\gexec

SELECT format(
    'ALTER ROLE %I SET search_path = django,public,config,dbops,script,anagrafiche',
    :'app_role'
)
\gexec

-- ------------------------------------------------------------------
-- Sorgente unica della whitelist schemi applicativi.
-- Aggiungere qui i nuovi schemi: tutti i blocchi sottostanti la
-- leggono automaticamente. Solo schemi che zeroerp_app deve usare
-- a runtime. Escluso intenzionalmente: maintenance — l'app NON ne scrive
-- le tabelle (la porta è `script.fn_job_run_start/end`, SECURITY DEFINER)
-- e non deve ricevere il SIUD pieno che questa whitelist concede.
-- ⚠️ `maintenance` resta fuori di qui, ma riceve `USAGE` e il SOLO `SELECT`
--    sul giornale dei job in fondo allo script: il perché sta lì, e non è un
--    ripensamento su questa riga. ⛔ Fino al 2026-09-19 questa riga diceva
--    «l'app non ne legge né scrive le tabelle», ed era falsa a metà: cinque
--    lettori BE (`maintenance_repository`, `processi_repository`, la pipeline)
--    fanno SELECT diretta su `maintenance.job_run_log`, e il privilegio
--    esisteva solo su dev, dato a mano. Vedi il blocco in fondo.
--
-- ⭐ `django` STA QUI, dal 2026-09-13 — e fino a quel giorno era escluso con
--    la dicitura «gestito da Django». Django gestisce il DDL di quelle tabelle
--    (`manage.py migrate` le crea), NON i privilegi: nessun changeSet, nessun
--    passo di Django e nessuno script concedeva a `zeroerp_app` un solo
--    privilegio su `django.auth_user`. Eppure il ruolo applicativo ci passa a
--    ogni login (search_path = django,…) e SEDICI funzioni plpgsql SECURITY
--    INVOKER la leggono e la scrivono — `anagrafiche.fn_crea_auth_user`,
--    `script.fn_crea_utente_tecnico`, `fn_sync_auth_user_is_active`…
--    Sul database di sviluppo il privilegio c'era su tutti e 23 gli oggetti,
--    dato A MANO (`zeroerp_app=arwd/titodb`): esisteva su quella sola macchina.
--    Su un database ricostruito da zero — la CI — `manage.py migrate` crea le
--    tabelle e l'app non può nemmeno leggerle: 47 «permission denied for table
--    auth_user» nel log Postgres della corsa 34723456630 (12-09), ogni pgTAP che
--    crea un operatore morto nel fixture, e lo scratch di ci-local.sh non lo
--    vedeva perché COPIAVA le ACL di dev insieme allo schema.
--    È la stessa forma del `GRANT USAGE` su `maintenance` raccontato in fondo.
-- ⚠️ Vale anche l'ALTER DEFAULT PRIVILEGES qui sotto: le tabelle di Django
--    nascono DOPO Liquibase, quindi il `GRANT … ON ALL TABLES` le copre solo
--    se questo script gira dopo ENTRAMBI i migratori (in ci-validate.yaml sta
--    dopo `manage.py migrate` dal 2026-09-13); il default per il migratore
--    copre quelle che una migration Django futura creerà. Il pgTAP che pinna
--    la postura: db/pgtap/dbops/test-app-postura-schema-django-v1.sql.
-- ------------------------------------------------------------------
-- La tabella temporanea c'e' gia' se la fase post gira due volte nella stessa
-- sessione (converti_db_al_modello_ruoli.sql la include).
SELECT 'DROP TABLE pg_temp._app_schemas' WHERE to_regclass('pg_temp._app_schemas') IS NOT NULL
\gexec
CREATE TEMP TABLE _app_schemas (nspname TEXT);
INSERT INTO _app_schemas (nspname) VALUES
    ('acquisti'),
    ('anagrafiche'),
    ('catalogo'),
    ('config'),
    ('contabilita'),
    ('dbops'),
    ('django'),
    ('documenti'),
    ('magazzino'),
    ('pagamenti'),
    ('pratiche'),
    ('public'),
    ('script'),
    -- Dal 2026-11-08 (brief-db-revisione-dbops §22): shop.ricevute ha le policy
    -- dell'app; anche nel loop ci_apply 20260205-41.
    ('shop'),
    ('storico'),
    ('ui'),
    ('vendite');

-- Filtra solo gli schemi che esistono nel DB corrente
-- (rende lo script applicabile a DB parziali / ambienti test)
DELETE FROM _app_schemas s
WHERE NOT EXISTS (SELECT 1 FROM pg_namespace n WHERE n.nspname = s.nspname);

SELECT format('GRANT USAGE ON SCHEMA %I TO %I', s.nspname, :'app_role')
FROM _app_schemas s
\gexec

SELECT format('GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA %I TO %I', s.nspname, :'app_role')
FROM _app_schemas s
\gexec

SELECT format('GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA %I TO %I', s.nspname, :'app_role')
FROM _app_schemas s
\gexec

SELECT format('GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA %I TO %I', s.nspname, :'app_role')
FROM _app_schemas s
\gexec

-- Oggetti futuri creati dal ruolo migrator (CI/deploy).
SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO %I',
    :'migrator_role', s.nspname, :'app_role'
)
FROM _app_schemas s
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I GRANT USAGE, SELECT ON SEQUENCES TO %I',
    :'migrator_role', s.nspname, :'app_role'
)
FROM _app_schemas s
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I GRANT EXECUTE ON FUNCTIONS TO %I',
    :'migrator_role', s.nspname, :'app_role'
)
FROM _app_schemas s
\gexec

-- ------------------------------------------------------------------
-- ⛔ POSTURA DICHIARATA: le viste (dal 2026-11-24)
--   Brief: brief-db-porte-aperte-dalla-sola-guc §5 (D-V), giro 3
--
-- Il `GRANT … ON ALL TABLES` qui sopra conta anche le viste. Sulle viste e sulle
-- viste materializzate l'applicazione ha solo SELECT: una vista aggiornabile
-- senza security_invoker scrive la tabella sotto coi permessi del suo
-- proprietario, e aggirerebbe la sola lettura della tabella. Stesso ramo, per
-- tipo, nel loop 90_end/ci_apply/20260205-41; forward su dev 90_end/20261123-47.
-- ⭐ Questa e' l'unica sede che arriva alle viste di `public` delle estensioni
--   (pgTAP, PostGIS): sono di postgres, e il changeSet, che gira come
--   proprietario, non le puo' toccare. Il loop non tocca `public`.
-- ⚠️ `django` resta fuori: i suoi oggetti sono dell'applicazione (§11.9).
-- Presidio: db/pgtap/dbops/test-viste-app-solo-select-v1.sql.
-- ------------------------------------------------------------------
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', c.oid::regclass, :'app_role')
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
JOIN _app_schemas s ON s.nspname = n.nspname
WHERE c.relkind IN ('v', 'm')
  AND n.nspname <> 'django'
\gexec

-- ------------------------------------------------------------------
-- ⛔ POSTURA DICHIARATA: i registri APPEND-ONLY (dal 2026-09-11)
--   Brief: brief-db-rls-storico-scope-congelato.md §8.4
--
-- I `GRANT ... ON ALL TABLES / ON ALL FUNCTIONS` qui sopra sono una FOTOGRAFIA
-- larga: danno all'applicazione anche ciò che il modello le NEGA. Due registri
-- — `dbops.audit_log`, `dbops.error_log` — raccontano ciò che l'applicazione fa
-- e sbaglia: il ruolo raccontato li legge e li aggiunge, non li riscrive né li
-- cancella: scrive con la sola `fn_audit_log_once` (la modalità sessione
-- `fn_audit_begin` → `fn_audit_end` è ritirata).
--
-- 🔴 PERCHÉ STA QUI, e non basta che stia nel changeSet e nel loop ci_apply.
--   Questo script è l'ULTIMA parola: in `ci-validate.yaml` e in `ci-local.sh`
--   gira DOPO il migrate e DOPO `--contexts=ci_apply`. Il changeSet
--   `90_end/20260911-09` revoca, il loop `90_end/ci_apply/20260205-41` porta
--   l'eccezione — e poi questo script rifaceva `GRANT UPDATE, DELETE` e
--   `GRANT EXECUTE` su tutto, riaprendo la postura in silenzio. Su dev non si
--   vede: il provisioning non si rilancia dopo ogni migrate. Trovato il
--   2026-09-11 da `db/pgtap/dbops/test-registri-append-only-postura-v1.sql`,
--   verde su dev e rosso sul database ricostruito da zero — che è il presidio
--   che tiene allineate le TRE sedi di questa postura.
--
-- ⚠️ Gli elenchi rispecchiano quelli del loop 20260205-41: chi ne cambia uno
--   cambia anche l'altro, e quel pgTAP lo dice se non lo fa.
-- Idempotente e difensivo: dove l'oggetto non esiste (DB parziale) salta.
-- ------------------------------------------------------------------
SELECT format('REVOKE UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('dbops.audit_log'), ('dbops.error_log')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ E lo schema `storico` è in SOLA LETTURA (dal 2026-11-29, brief
--   brief-db-storico-scrivibile-dall-app, giro 1): le shadow le scrive solo il
--   trigger `script.trgfn_storico_generic`, SECURITY DEFINER del proprietario, e
--   uno snapshot non si cancella mai; la retention è del proprietario. Anche i
--   privilegi di default dello schema: la shadow di domani nasce in sola
--   lettura. Stesso elenco `v_schemi_sola_lettura_app` nel loop 20260205-41 e
--   forward 90_end/20261128-51; `db/pgtap/storico/test-storico-scritto-dal-proprietario-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA %I FROM %I', 'storico', :'app_role')
WHERE EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'storico')
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I REVOKE INSERT, UPDATE, DELETE ON TABLES FROM %I',
    :'migrator_role', 'storico', :'app_role')
WHERE EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'storico')
\gexec

-- ⭐ LO SCHEMA dbops (dal 2026-12-25): brief
--   brief-be-fe-db-verifica-sicurezza-2026-12, §6.11 (D-VS-9). I registri di dbops
--   governano cio' che il proprietario esegue (indici, vincoli, lucchetti, storico,
--   presidi): l'app li legge soltanto, tranne le tabelle qui sotto, che scrive il
--   backend o una funzione INVOKER. audit_log ed error_log restano append-only (blocco
--   sopra). La regola e' dello schema: un registro nuovo nasce chiuso, anche nei
--   privilegi di default. Stesso elenco di `v_dbops_scritte_dall_app` nel loop
--   20260205-41 e del forward 90_end/20261225-13;
--   `db/pgtap/dbops/test-dbops-sola-lettura-app-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', c.oid::regclass, :'app_role')
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'dbops'
  AND c.relkind IN ('r', 'p')
  AND c.relname NOT IN ('audit_log', 'error_log',
                        'ai_query_log', 'coda_lavori', 'idempotency_keys',
                        'processi_accensione', 'request_log', 'sessioni_utente')
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I REVOKE INSERT, UPDATE, DELETE ON TABLES FROM %I',
    :'migrator_role', 'dbops', :'app_role')
WHERE EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'dbops')
\gexec

-- ⭐ LA PORTA DEL LEDGER DI MAGAZZINO (dal 2026-09-18): brief
--   brief-db-magazzino-lotto-2-motore, sezione 4.1 (D-L2-b) e 6-ter C2.
--   `magazzino.movimenti` e `magazzino.valore_giacenza` sono in SOLA LETTURA
--   per l'applicazione: scrive solo la primitiva `magazzino.fn_scrivi_movimento`
--   (SECURITY DEFINER del proprietario) e il ricalcolo del valore. È la sola
--   forma in cui «scrive solo la primitiva» è un fatto. `magazzino.movimenti_attesi`
--   resta scrivibile ma SENZA DELETE: un blocco si chiude, non si cancella.
--   Stesso elenco delle liste `v_tabelle_sola_lettura_app` e
--   `v_tabelle_senza_delete` del loop 20260205-41 e del forward 90_end/20260918-15;
--   chi ne cambia uno cambia gli altri, e `db/pgtap/magazzino/test-porta-ledger-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('magazzino.movimenti'), ('magazzino.valore_giacenza')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ Dal 2026-09-28 (Lotto 3, D-L3-j) `magazzino.movimenti_attesi` e' in SOLA
--   LETTURA: i blocchi li aprono e li liberano i verbi fn_apri_blocco /
--   fn_libera_blocco. Fino a quel giorno era senza DELETE soltanto. Stesso
--   elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20260928-83; `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('magazzino.movimenti_attesi')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA PORTA DELLO STATO DELLA CREDENZIALE (dal 2026-09-25): brief
--   brief-db-blocco-login-per-credenziale, sezione 2.2. `config.credenziali` e
--   `config.credenziali_provenienze` sono in SOLA LETTURA per l'applicazione:
--   tentativi, freni, blocco dell'admin e cambio password obbligatorio li
--   scrivono solo le funzioni DEFINER del proprietario. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20260925-24; `db/pgtap/config/test-credenziali-porta-v1.sql` lo dice
--   se non lo fa. Dal 2026-09-25 anche le gemelle del NOME TENTATO (R-7):
--   `config.nomi_tentati` e `config.nomi_tentati_provenienze`, forward
--   90_end/20260925-62. Dal 2026-09-29 anche il DEVICE DEL SECONDO FATTORE,
--   `config.auth_totp_device` (brief-db-secondo-fattore-totp §3): lo scrivono
--   solo i verbi script.fn_totp_*; forward 90_end/20260929-24, pgTAP
--   `db/pgtap/config/test-totp-porta-v1.sql`. Dal 2026-10-06 anche la TRACCIA
--   DELLE CREDENZIALI ELIMINATE, `config.credenziali_eliminate`
--   (brief-db-elimina-credenziale-senza-veste §4.2): la scrive solo
--   script.fn_elimina_credenziale; forward 90_end/20261006-15, pgTAP
--   `db/pgtap/config/test-elimina-credenziale-v1.sql`. Dal 2026-12-25 anche le
--   PROVENIENZE NOTE, `config.credenziali_provenienze_note`, esenti dall'attesa del
--   login: le scrive solo script.fn_registra_tentativo_login; forward
--   90_end/20261224-92, pgTAP `db/pgtap/config/test-credenziali-porta-v1.sql`.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.credenziali'), ('config.credenziali_provenienze'),
             ('config.credenziali_provenienze_note'),
             ('config.nomi_tentati'), ('config.nomi_tentati_provenienze'),
             ('config.auth_totp_device'), ('config.credenziali_eliminate')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ UNA CREDENZIALE SI ELIMINA SOLO DAL VERBO (dal 2026-10-06): brief
--   brief-db-elimina-credenziale-senza-veste §4.2. Su `django.auth_user`
--   l'applicazione perde il DELETE che la whitelist di `django` le concede qui
--   sopra: la sola porta e' script.fn_elimina_credenziale (SECURITY DEFINER),
--   che chiede SUPER_ADMIN, controlla vesti e storia e lascia la traccia.
--   Nessuna funzione e nessun punto del backend cancellava auth_user.
--   ⚠️ QUI e' la sede che conta: `django` non e' fra gli schemi del loop
--   20260205-41, e in CI il forward 90_end/20261006-15 gira prima di
--   manage.py migrate, quando la tabella non c'e' ancora (§11.9).
--   `db/pgtap/config/test-elimina-credenziale-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('django.auth_user')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA PORTA DEI DATI SOCIETARI (dal 2026-10-11): brief
--   brief-db-dati-fiscali-e-societari-del-soggetto, B-5.
--   `anagrafiche.dati_societari` e' in SOLA LETTURA per l'applicazione: la
--   scrive solo il verbo anagrafiche.fn_scrivi_dati_societari (SECURITY
--   DEFINER del proprietario). Il permesso resta al backend, come per
--   anagrafiche.soggetti. Stesso elenco di `v_tabelle_sola_lettura_app` nel loop
--   20260205-41 e del forward 90_end/20261011-04;
--   `db/pgtap/anagrafiche/test-fn-scrivi-dati-societari-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('anagrafiche.dati_societari')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ L'AMBIENTE DELL'INSTALLAZIONE (dal 2026-10-16): brief
--   brief-db-processi-accensione-per-ambiente, R-3. `dbops.installazione` e' in
--   SOLA LETTURA per l'applicazione: lo scrive solo questa fase, una volta
--   (blocco «L'ambiente» piu' sotto). Se l'app lo potesse cambiare, il
--   provisioning di sviluppo si accenderebbe in produzione con un giro di
--   UPDATE. Forward 90_end/20261016-32;
--   `db/pgtap/dbops/test-installazione-ambiente-v1.sql` lo dice se non lo fa.
-- La revoca la fa il blocco «LO SCHEMA dbops» qui sopra, che copre tutto lo schema.

-- ⭐ LE ETICHETTE DI PROVA (dal 2026-10-18): brief
--   brief-db-processi-accensione-per-ambiente, R-4. `dbops.credenziali_di_prova`
--   e `dbops.soggetti_di_prova` sono in SOLA LETTURA per l'applicazione: le
--   scrive solo il verbo dei dati di sviluppo (DEFINER). Forward
--   90_end/20261018-61; `db/pgtap/dbops/test-etichette-di-prova-v1.sql` lo dice
--   se non lo fa.
-- La revoca la fa il blocco «LO SCHEMA dbops» qui sopra, che copre tutto lo schema.

-- ⭐ I VOCABOLARI DI documenti E I FORMATI DI FILE (dal 2026-11-16): brief
--   brief-db-revisione-documenti, Q10. Li possiede il CSV: un valore nasce col
--   codice che lo sa usare. Stesso elenco di `v_tabelle_sola_lettura_app` nel
--   loop 20260205-41 e del forward 90_end/20261115-98;
--   `db/pgtap/documenti/test-documenti-vocabolari-forma-v1.sql` lo dice se non
--   lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('documenti.tipi_documento_output'), ('documenti.tipi_file_documento'),
             ('documenti.tipi_asset_documento'), ('documenti.render_engine_documento'),
             ('documenti.formati_template'), ('documenti.formati_pagina'),
             ('documenti.orientamenti_pagina'), ('config.formati_file'),
             ('documenti.tipi_asset_documento_formati'),
             ('documenti.tipi_file_documento_formati')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ I FORMATI AMMESSI DALLA MAIL (dal 2026-12-20): li possiede il CSV, come gli
--   abbinamenti delle stampe qui sopra. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261219-33; `db/pgtap/config/test-email-formati-ammessi-v1.sql` lo
--   dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.email_formati_ammessi')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL SEED DI PRIMO IMPIANTO E LE PORTE DI MANUTENZIONE (dal 2026-11-18): brief
--   brief-db-seed-primo-impianto-non-si-riscrive, §16.11. Il registro delle righe di
--   seed lo scrive solo il trigger DEFINER script.trgfn_seed_primo_impianto, il
--   diario delle porte solo script.fn_porta_manutenzione_aperta, il registro delle
--   tabelle iscritte il CSV. Forward 90_end/20261117-21;
--   `db/pgtap/dbops/test-seed-primo-impianto-postura-v1.sql` lo dice se non lo fa.
-- La revoca la fa il blocco «LO SCHEMA dbops» qui sopra, che copre tutto lo schema.

-- ⭐ IL CATALOGO DEI REGIMI FISCALI (dal 2026-11-22): brief
--   brief-db-fornitore-doppioni-del-soggetto, D-8 (la Q10 applicata). Lo possiede
--   il CSV, il codice RF e' del tracciato FatturaPA. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261121-16; `db/pgtap/config/test-regimi-fiscali-sola-lettura-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.regimi_fiscali')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE ANAGRAFICHE DI MAGAZZINO (dal 2026-11-22): brief
--   brief-db-magazzino-tutte-le-scritture-dal-verbo, Lotto 1. Magazzini,
--   ubicazioni, lotti e seriali li scrivono i verbi fn_aggiungi_* / fn_modifica_*;
--   eventi dei seriali e note non hanno scrittore applicativo. Le note sono
--   partizionate: madre e nove partizioni, ognuna col suo privilegio. Stesso
--   elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261122-10; `db/pgtap/magazzino/test-anagrafiche-magazzino-sola-lettura-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('magazzino.magazzini'), ('magazzino.ubicazioni'), ('magazzino.lotti'),
             ('magazzino.assets'), ('magazzino.eventi_assets'), ('magazzino.note'),
             ('magazzino.note_asset'), ('magazzino.note_evento_asset'),
             ('magazzino.note_inventario'), ('magazzino.note_inventario_riga'),
             ('magazzino.note_movimento'), ('magazzino.note_rettifica'),
             ('magazzino.note_rettifica_riga'), ('magazzino.note_trasferimento'),
             ('magazzino.note_trasferimento_riga')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ I DOCUMENTI INTERNI DI MAGAZZINO (dal 2026-11-23): brief
--   brief-db-magazzino-tutte-le-scritture-dal-verbo, Lotto 2 (P-5c). Inventari,
--   rettifiche, trasferimenti e le loro righe li scrivono i verbi DEFINER: la
--   nascita per famiglia, i verbi comuni dei documenti interni, la registrazione
--   fn_posta_*. Stesso elenco di `v_tabelle_sola_lettura_app` nel loop
--   20260205-41 e del forward 90_end/20261123-12;
--   `db/pgtap/magazzino/test-documenti-interni-sola-lettura-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('magazzino.inventari'), ('magazzino.inventari_righe'),
             ('magazzino.rettifiche'), ('magazzino.rettifiche_righe'),
             ('magazzino.trasferimenti'), ('magazzino.trasferimenti_righe')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE TABELLE CHE DANNO L'ACCESSO (dal 2026-11-26): brief
--   brief-db-porte-aperte-dalla-sola-guc, giro 10-bis. Lo scope dell'operatore,
--   i legami e il contenuto dei profili li scrivono i verbi DEFINER col guard del
--   SUPER_ADMIN, il provisioning di sviluppo, il primo amministratore e le fixture
--   dei pgTAP. Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41
--   e del forward 90_end/20261126-24; `db/pgtap/config/test-porta-tabelle-accesso-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.user_emittenti_fiscali'), ('config.profili_accesso_bindings'),
             ('config.profili_accesso'), ('config.profili_accesso_aree'),
             ('config.profili_accesso_azioni')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ GLI OVERRIDE E I CATALOGHI DEI PERMESSI (dal 2026-11-27): brief
--   brief-db-porte-aperte-dalla-sola-guc, giro 10-quater. Gli override utente li
--   scrivono i verbi DEFINER col guard del SUPER_ADMIN, il provisioning di
--   sviluppo e i builder dei pgTAP dai verbi; i due cataloghi solo il seed, e dal
--   2026-12-11 anche le relazioni fra gli oggetti (config.area_model_relations).
--   Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e dei
--   forward 90_end/20261126-62 e 90_end/20261211-04; `db/pgtap/config/test-porta-override-permessi-v1.sql`
--   lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.user_override_aree'), ('config.user_override_azioni'),
             ('config.user_override_oggetti'), ('config.azioni_processo'),
             ('config.area_model_overrides'), ('config.area_model_relations')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL REGISTRO DELLO STORICO (dal 2026-11-30): brief
--   brief-db-storico-scrivibile-dall-app, giro 2 (R-1, D-S-4). È l'unico
--   marcatore della classe di storicizzazione: una madre senza riga non lascia
--   versioni, quindi l'app che toglie una riga spegnerebbe lo storico di una
--   tabella. Lo scrive solo il seed. Stesso elenco di `v_tabelle_sola_lettura_app`
--   nel loop 20260205-41 e del forward 90_end/20261128-72;
--   `db/pgtap/storico/test-storico-dal-registro-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.storico_set_storicizza')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE PORTE DELLE AZIENDE (dal 2026-12-04): brief brief-db-accessi-area-clienti
--   §5.13, lotto C. `anagrafiche.emittenti_fiscali_porte` la scrivono solo i verbi
--   DEFINER del super admin anagrafiche.fn_crea_porta_emittente e
--   anagrafiche.fn_modifica_porta_emittente; nessun DELETE, la porta si spegne.
--   Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del
--   forward 90_end/20261203-42; il pgTAP di postura arriva col lotto G.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('anagrafiche.emittenti_fiscali_porte')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE DOMANDE D'ISCRIZIONE (dal 2026-12-06): brief brief-db-accessi-area-clienti
--   §5.15.10, lotto L5. `anagrafiche.iscrizioni` la scrivono solo i verbi DEFINER
--   dell'iscrizione (lotto L8) e la cancella il giro CLEANUP. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261206-17.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('anagrafiche.iscrizioni')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL FRENO DELL'ISCRIZIONE (dal 2026-12-06): brief brief-db-accessi-area-clienti
--   §5.15.14, lotto L8. `config.iscrizioni_provenienze` la scrive solo
--   anagrafiche.fn_registra_iscrizione (DEFINER) e la cancella il giro CLEANUP.
--   Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del
--   forward 90_end/20261206-75; presidio anagrafiche/test-iscrizione-v1.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.iscrizioni_provenienze')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE VESTI SI CAMBIANO DAI VERBI (dal 2026-11-27; dal 2026-12-10 anche la
--   nascita): brief brief-db-accessi-area-clienti, passo 3c e §5.15.16, F. Su
--   `anagrafiche.identita_digitali` l'applicazione legge soltanto: nascita,
--   accensione, revoca, nuovo invito, invito spedito e riattivazione sono verbi
--   DEFINER, e la fixture dei test e' dbops.fn_pgtap_imposta_veste. Stesso elenco
--   di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261210-16; `db/pgtap/anagrafiche/test-vesti-postura-app-v1.sql` lo
--   dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('anagrafiche.identita_digitali')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL TOKEN E' DEI VERBI (dal 2026-12-11): brief brief-db-accessi-area-clienti
--   §5.15.16, F. Su `config.token_monouso` l'applicazione non ha NESSUN privilegio,
--   nemmeno la lettura: un token scritto a mano vale una password o una veste, e ci
--   arrivano solo i verbi DEFINER. Stesso elenco di `v_tabelle_nessun_accesso_app`
--   nel loop 20260205-41 e del forward 90_end/20261210-60;
--   `db/pgtap/config/test-token-postura-app-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE ALL ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.token_monouso')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ PAGAMENTI, FATTI E VOCABOLARIO DAI VERBI (dal 2026-12-14): brief
--   brief-db-revisione-pagamenti §13 (giro 1). Movimenti, atti di sistemazione,
--   le due matrici, i due cataloghi degli stati, centri e mandati in SOLA LETTURA
--   per l'applicazione: li scrivono i verbi DEFINER della registrazione e delle
--   sistemazioni, il pannello e il seed.
--   Dal giro 2a (brief §14.2) anche la DISTINTA e i suoi legami coi lotti: la
--   testata la scrivono i verbi della distinta, la registrazione e la correzione, i
--   legami il get-or-create e il sync del fondo, tutti DEFINER.
--   Dal giro 3 (brief §15) anche le RIGHE: i cinque verbi e i processi DEFINER.
--   Dal giro 5 (brief §20) anche i CANALI D'INCASSO: i loro due verbi.
--   Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e dei forward
--   90_end/20261212-16, 90_end/20261213-18, 90_end/20261214-88 e 90_end/20261216-47;
--   `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('pagamenti.vendite_movimenti'), ('pagamenti.sistemazioni'),
             ('pagamenti.transizioni_stati_contabile'), ('pagamenti.transizioni_stati_contabile_riga'),
             ('pagamenti.vendite_contabili_stati'), ('pagamenti.vendite_contabili_righe_stati'),
             ('pagamenti.centri_riscossione'), ('pagamenti.sepa_mandati'),
             ('pagamenti.vendite_contabili'), ('pagamenti.vendite_contabili_lotti'),
             ('pagamenti.vendite_contabili_righe'), ('pagamenti.enti_incasso')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ I TIPI DI TOKEN MONOUSO (dal 2026-12-14): brief
--   brief-db-revisione-anagrafiche-fix, D2. Il vocabolario dei tipi del token lo
--   possiede il CSV: l'applicazione lo legge soltanto. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261214-35; `db/pgtap/config/test-token-postura-app-v1.sql` lo dice se
--   non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.tipi_token_monouso')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ I TIPI DI LEGAME DELLA FATTURA (dal 2026-12-23): brief
--   brief-db-fattura-numerata-non-inviata, D-12. L'elenco dei tipi di legame lo
--   possiede il CSV: l'applicazione lo legge soltanto. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261223-33; `db/pgtap/vendite/test-tipi-legami-fattura-v1.sql` lo dice
--   se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('vendite.tipi_legami_fattura')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA TRACCIA DEI RECUPERI DI NUMERI (dal 2026-12-23): brief
--   brief-db-fattura-numerata-non-inviata, C-3. La traccia la scrive il verbo
--   della procedura di recupero, da proprietario: l'applicazione la legge
--   soltanto. Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41
--   e del forward 90_end/20261223-74;
--   `db/pgtap/vendite/test-recuperi-numeri-traccia-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('vendite.recuperi_numeri'), ('vendite.recuperi_numeri_fatture')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA TRACCIA DELLE CORREZIONI DI FATTURA (dal 2026-12-26): brief
--   brief-db-be-correzione-fattura-numerata, §7. La scrivono i verbi della correzione, da
--   proprietario: l'applicazione la legge soltanto. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261226-37; `db/pgtap/vendite/test-correzione-fattura-v1.sql` lo dice
--   se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('vendite.correzioni_fatture'), ('vendite.correzioni_fatture_attivita')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE RICHIESTE ALL'AMMINISTRATORE (dal 2026-12-27): brief
--   brief-db-richiesta-all-amministratore, §7.3. Le scrivono i verbi della richiesta, da
--   proprietario: l'applicazione le legge soltanto. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261227-56;
--   `db/pgtap/pratiche/test-richiesta-amministratore-riservatezza-v1.sql` lo dice se
--   non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('pratiche.richieste_amministratore')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ L'IMMAGINE DEL SOGGETTO (dal 2026-12-28): brief
--   brief-db-be-fe-immagine-del-soggetto, §3. La scrivono i suoi due verbi, da
--   proprietario; i formati ammessi li possiede il CSV. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261227-76; `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` lo dice
--   se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('anagrafiche.soggetti_immagini'), ('config.soggetti_immagini_formati')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ GLI EVENTI DELL'AGENDA (dal 2026-12-28): brief
--   brief-db-agenda-operatore-e-avvisi, §10.3. Li scrivono i loro tre verbi, da
--   proprietario. Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e
--   del forward 90_end/20261228-08; `db/pgtap/pratiche/test-eventi-agenda-v1.sql` lo dice
--   se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('pratiche.eventi_agenda')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA MATRICE UTILITY / TIPI DI LISTINO (dal 2026-12-29): brief
--   brief-db-be-fe-tipi-di-listino-per-utility, §5 (DB-4). La scrive il verbo del
--   SUPER_ADMIN config.fn_imposta_tipo_listino_utility, da proprietario. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward 90_end/20261229-05;
--   `db/pgtap/config/test-tipi-listino-utility-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('config.listini_tipologie_utilities')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL NEGOZIO DELL'AREA CLIENTI (dal 2026-12-29): brief
--   brief-negozio-area-clienti, §3.3. Vetrina, carrello e immagini dell'articolo li
--   scrivono i loro verbi, da proprietario; i formati ammessi li possiede il CSV. Stesso
--   elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261229-36; `db/pgtap/shop/test-negozio-postura-v1.sql` lo dice se
--   non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('shop.categorie'), ('shop.articoli_vendibili'), ('shop.articoli_vendibili_categorie'),
             ('shop.carrelli'), ('shop.carrelli_righe'), ('catalogo.articoli_immagini'),
             ('config.articoli_immagini_formati')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA CONSEGNA ABITUALE DEL NEGOZIO (dal 2026-12-30): brief
--   brief-negozio-area-clienti, §9 (R-11). La scrive il verbo del cliente
--   shop.fn_consegna_abituale_scegli, da proprietario. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261230-13; `db/pgtap/shop/test-negozio-postura-v1.sql` lo dice se
--   non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('shop.consegne_abituali')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LE RICHIESTE DI MAIL DI UNA FATTURA (dal 2027-01-01): brief
--   brief-area-clienti-fatture-e-saldi, §10.6. Le scrivono il verbo del cliente
--   shop.fn_fattura_chiedi_mail e i verbi del processo delle mail, da proprietario.
--   Stesso elenco di `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20261230-37; `db/pgtap/shop/test-negozio-postura-v1.sql` lo dice se
--   non lo fa.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('shop.fatture_mail_richieste')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ LA PORTA DEL PANNELLO DI CONFIGURAZIONE (dal 2026-09-25): brief
--   brief-db-pannello-config-verbo-generico, sezione 3.5. `magazzino.causali` la
--   scrive solo il verbo config.fn_pannello_scrivi; `config.tabelle_gestibili` e'
--   la lista del verbo, e la scrive solo il seed. Stesso elenco di
--   `v_tabelle_sola_lettura_app` nel loop 20260205-41 e del forward
--   90_end/20260925-34; `db/pgtap/config/test-pannello-porta-v1.sql` lo dice se
--   non lo fa. Dal 2026-09-28 anche `config.aree_funzionali` (D-P9, §4.2): la
--   possiede il CSV, nome e ordine si cambiano li'. Forward 90_end/20260928-30.
--   Dal 2026-09-30 anche `ui.misure_pagina` (brief-db-misure-pagina-catalogo §2):
--   le misure «righe per pagina», possedute dal CSV. Forward 90_end/20260930-13,
--   pgTAP `db/pgtap/ui/test-misure-pagina-v1.sql`.
--   Dal 2026-11-21 anche le cinque tabelle del catalogo delle dashboard
--   (brief-db-revisione-ui, giro 5, U31): le possiede il CSV; la preferenza resta
--   scrivibile. Forward 90_end/20261120-60, pgTAP
--   `db/pgtap/ui/test-ui-catalogo-dashboard-v1.sql`.
SELECT format('REVOKE INSERT, UPDATE, DELETE ON TABLE %s FROM %I', t.nome, :'app_role')
FROM (VALUES ('magazzino.causali'), ('config.tabelle_gestibili'),
             ('config.aree_funzionali'), ('ui.misure_pagina'),
             ('ui.dashboard_definizione'), ('ui.widget'), ('ui.dashboard_widget'),
             ('ui.dashboard_preset'), ('ui.dashboard_preset_widget')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

-- ⭐ IL REGISTRO DEGLI OWNER (dal 2026-09-26): brief
--   brief-db-registro-owner-e-sync-riservati-al-migratore, sezione 2.2.
--   `dbops.sec_functions_owner` dichiara chi possiede le DEFINER di postgres, e
--   la sync la applica: chi scrive il registro sceglie il proprietario. Lo scrive
--   solo il migratore; l'app legge. La sync NON si revoca qui (D-3): e' di
--   postgres, la difende la guardia nel suo corpo (20_code/dbops/20260926-11), e
--   il `GRANT ... ON ALL FUNCTIONS` sopra resta innocuo. Forward
--   90_end/20260926-12; `db/pgtap/dbops/test-sec-functions-owner-riservato-v1.sql`
--   lo dice se non lo fa.
-- La revoca la fa il blocco «LO SCHEMA dbops» qui sopra, che copre tutto lo schema.

-- ⭐ E LA PORTA SULLE FUNZIONI (dal 2026-09-24): brief
--   brief-db-magazzino-verbi-con-permesso, sezione 2.3 (P-4). La primitiva e il
--   ricalcolo del valore sono RISERVATE: l'app li raggiunge solo dai verbi
--   (`fn_posta_inventario`, `fn_posta_rettifica`, SECURITY DEFINER), che
--   applicano registra_magazzino. La revoca va anche a PUBLIC (`=X` per default).
--   Stesso elenco di `v_fn_riservate` nel loop 20260205-41 e del forward
--   90_end/20260924-42; `db/pgtap/magazzino/test-porta-ledger-v1.sql` (17-18) lo
--   dice se non lo fa.
SELECT format('REVOKE EXECUTE ON FUNCTION %I.%I(%s) FROM PUBLIC, %I',
              n.nspname, p.proname, pg_get_function_identity_arguments(p.oid), :'app_role')
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE (n.nspname, p.proname) IN (
        ('magazzino', 'fn_scrivi_movimento'), ('magazzino', 'fn_ricalcola_valore_giacenza'),
        -- ⭐ Dal 2026-09-28 (Lotto 3): lo storno. Forward 90_end/20260928-83.
        ('magazzino', 'fn_storna_movimenti_sorgente'),
        -- ⭐ Dal 2026-12-10 i lucchetti del registro e il consumo dei blocchi: ci si arriva
        --   solo dalla primitiva, dai posting e dallo storno. La revoca nasce nei changeSet
        --   20261209-15, -20 e -21; brief brief-db-revisione-magazzino (§13).
        ('magazzino', 'fn_prendi_lucchetti_registro'), ('magazzino', 'fn_consuma_blocchi'),
        ('magazzino', 'fn_riapri_blocchi_consumati'),
        -- ⭐ Dal 2026-10-01 i posting della bolla e del reso stanno in vendite
        --   (erano magazzino.fn_posta_ddt / fn_posta_reso dal 28-09): il registro
        --   non legge le tabelle dei documenti. Forward 90_end/20261001-24; brief
        --   brief-db-magazzino-registro-anello-interno (P-5).
        ('vendite', 'fn_posta_ddt'), ('vendite', 'fn_posta_reso'),
        -- ⭐ Dal 2026-11-08 la copia di un'edizione di workflow: ci si arriva solo da
        --   fn_fork_definizione e fn_nuova_versione_definizione (DEFINER). Forward
        --   90_end/20261110-14; presidio pratiche/test-copia-definizione-riservata-v1.
        ('pratiche', 'fn_copia_definizione'),
        -- ⭐ Dal 2026-11-23 la fusione delle vie: la porta degli indirizzi si apre solo
        --   dal proprietario. Forward 90_end/20261123-45; presidio
        --   dbops/test-porte-manutenzione-solo-proprietario-v1.
        ('dbops', 'fn_admin_merge_stradario'),
        -- ⭐ Dal 2026-11-24 la gemella, la fusione dei comuni. Forward 90_end/20261123-46.
        ('dbops', 'fn_admin_merge_comune'),
        -- ⭐ Dal 2026-11-24 la primitiva dello scope emittenti: ci si arriva solo dal verbo
        --   script.fn_change_user_emittenti_scope (SUPER_ADMIN). Forward 90_end/20261124-06;
        --   presidio config/test-porta-scope-emittenti-v1.
        ('script', 'fn_applica_user_emittenti_scope'),
        -- ⭐ Dal 2026-11-25 le primitive del reset del lotto e del fondo fattura: ci si
        --   arriva solo dai verbi DEFINER del reset, del fondo e della sistemazione.
        --   Forward 90_end/20261125-22; presidio vendite/test-porta-reset-lotto-e-fondo-v1.
        ('vendite', 'fn_cleanup_fatture_by_ids'), ('vendite', 'fn_reset_fondi_fattura'),
        ('vendite', 'fn_applica_cancellazione_fondo_fattura'),
        -- ⭐ Dal 2026-12-23 i nuclei della pulizia e della riapertura del lotto: ci si arriva
        --   solo dai verbi DEFINER della pulizia, di «riporta in lavorazione» e del recupero
        --   dei numeri. Forward 90_end/20261223-98; presidio
        --   vendite/test-recupera-numeri-fatture-v1.
        ('vendite', 'fn_svuota_fatture_by_ids'), ('vendite', 'fn_lotto_riapri_in_bozza'),
        -- ⭐ Dal 2026-12-25 le tre primitive delle fatture che un reset conserva (recuperate,
        --   con soli PDF superati): ci arrivano solo i verbi. Forward 90_end/20261224-77;
        --   presidio vendite/test-annulla-lotto-dopo-recupero-v1.
        ('vendite', 'fn_lotto_sgancia_fatture'), ('vendite', 'fn_riporta_fatture_in_bozza'),
        ('vendite', 'fn_cleanup_fatture_conservando'),
        -- ⭐ Dal 2026-12-16 il riallineamento della fattura che riceve o perde un fondo.
        --   Forward 90_end/20261215-14; presidio pagamenti/test-porta-pagamenti-postura-v1.
        ('vendite', 'fn_riallinea_figlia_fondo'),
        -- ⭐ Dal 2026-11-26 le primitive dell'accesso e i passi interni della creazione
        --   dell'operatore: ci si arriva solo dai verbi DEFINER col guard del SUPER_ADMIN.
        --   Forward 90_end/20261126-25; presidio config/test-porta-tabelle-accesso-v1.
        ('config', 'fn_applica_lega_profilo_identita'), ('config', 'fn_applica_scrivi_profilo_accesso'),
        ('anagrafiche', 'fn_applica_crea_operatore'), ('script', 'fn_applica_crea_utente_tecnico'),
        ('anagrafiche', 'fn_crea_risorsa_umana'), ('anagrafiche', 'fn_crea_auth_user'),
        -- ⭐ Dal 2026-11-27 la primitiva degli override di un utente: ci si arriva solo
        --   dai tre verbi DEFINER col guard del SUPER_ADMIN. Forward 90_end/20261126-63;
        --   presidio config/test-porta-override-permessi-v1.
        ('config', 'fn_applica_imposta_override'),
        -- (Dal 2026-12-23 il trigger dello storico non sta piu' qui: lo chiude il blocco
        --   delle funzioni trigger DEFINER, subito sotto.)
        -- ⭐ Dal 2026-12-04 la madre della veste: ci si arriva solo dal verbo dell'invito
        --   anagrafiche.fn_invita_veste (guard per azienda). Forward 90_end/20261203-52;
        --   il pgTAP di postura arriva col lotto G del brief degli accessi.
        ('anagrafiche', 'fn_crea_veste'),
        -- ⭐ Dal 2026-12-06 il consumo del token: ci si arriva solo dai verbi DEFINER
        --   (anagrafiche.fn_accetta_invito_veste, la conferma della domanda). Forward
        --   90_end/20261206-26; presidio config/test-token-sede-unica-v1.
        ('config', 'fn_consuma_token'),
        -- ⭐ Dal 2026-12-06 la madre della credenziale: ci si arriva solo dai verbi
        --   (operatore, invito, conferma dell'iscrizione). Forward 90_end/20261206-47;
        --   presidio anagrafiche/test-credenziale-dell-email-v1.
        ('anagrafiche', 'fn_applica_credenziale_dell_email'),
        -- ⭐ Dal 2026-12-06 le funzioni interne dell'iscrizione (la madre della conferma,
        --   la decisione, la nascita del soggetto da una domanda): ci si arriva solo dai
        --   verbi DEFINER. Forward 90_end/20261206-75; presidio anagrafiche/test-iscrizione-v1.
        ('anagrafiche', 'fn_applica_conferma_iscrizione'),
        ('anagrafiche', 'fn_esito_conferma_iscrizione'),
        ('anagrafiche', 'fn_crea_soggetto_da_iscrizione'),
        -- ⭐ Dal 2026-12-10 l'accensione della veste (non chiede il token: ci si arriva
        --   dal link, anagrafiche.fn_accetta_invito_veste) e i due building block dei
        --   verbi del link. Forward 90_end/20261210-16; presidio config/test-token-verbi-v1.
        ('anagrafiche', 'fn_accendi_veste'),
        ('config', 'fn_leggi_token'),
        ('config', 'fn_spegni_token_pendenti'),
        -- ⭐ Dal 2026-12-11 il segno della revoca (ci si arriva dall'invito,
        --   anagrafiche.fn_emetti_invito_veste) e il freno del login (dal login e dalla
        --   conferma del reset). Forward 90_end/20261210-60; presidio
        --   config/test-token-postura-app-v1.
        ('anagrafiche', 'fn_togli_revoca_veste'),
        ('script', 'fn_azzera_tentativi_credenziale'),
        -- ⭐ Dal 2026-12-14 i due building block della nascita della distinta: ci si
        --   arriva da pagamenti.fn_apri_distinta e dai processi DEFINER. Forward
        --   90_end/20261213-18; presidio pagamenti/test-porta-pagamenti-postura-v1.
        ('pagamenti', 'fn_get_or_create_vendite_contabile'),
        ('pagamenti', 'fn_get_emittente_distinta'),
        -- ⭐ Dal 2026-12-14 il nucleo della registrazione: ci si arriva da
        --   pagamenti.fn_posta_contabile e pagamenti.fn_ripensa_righe. Forward
        --   90_end/20261214-23; presidio pagamenti/test-porta-pagamenti-postura-v1.
        ('pagamenti', 'fn_registra_distinta_interna'),
        -- ⭐ Dal 2026-12-15 i building block dei verbi delle righe contabili. Forward
        --   90_end/20261214-88; presidio pagamenti/test-porta-pagamenti-postura-v1.
        ('pagamenti', 'fn_prendi_riga_contabile'),
        ('pagamenti', 'fn_get_cliente_fattura_da_abbinare'),
        ('pagamenti', 'fn_prendi_lucchetti_fatture'),
        -- ⭐ Dal 2026-12-14 le funzioni interne di anagrafiche: ci si arriva solo dai verbi
        --   DEFINER e dalle madri riservate. Forward 90_end/20261214-47; presidio
        --   anagrafiche/test-funzioni-interne-riservate-v1.
        ('anagrafiche', 'fn_credenziale_di_altra_persona'),
        ('anagrafiche', 'fn_guard_credenziale_stessa_persona'),
        ('anagrafiche', 'fn_guard_riuso_credenziale_confermato'),
        ('anagrafiche', 'fn_guard_gestione_veste'),
        ('anagrafiche', 'fn_iscrizione_cliente_proposto'),
        ('anagrafiche', 'fn_crea_indirizzi_operatore'),
        ('anagrafiche', 'fn_check_ba_coppia_emittente_omogenea'),
        ('anagrafiche', 'fn_aziende_dei_conti_del_soggetto'),
        ('anagrafiche', 'fn_get_storia_emittente_ba'),
        -- ⭐ Dal 2026-12-29 le funzioni interne del negozio dell'area clienti: ci si arriva
        --   solo dai verbi DEFINER, che decidono chi e' il cliente. Forward
        --   90_end/20261229-36; presidio shop/test-negozio-postura-v1.
        ('shop', 'fn_negozio_aperto'),
        ('shop', 'fn_cliente_contesto'),
        ('shop', 'fn_cliente_di_sessione'),
        ('shop', 'fn_articoli_in_vista'),
        ('shop', 'fn_articolo_in_vista'),
        ('shop', 'fn_unita_vendita'),
        ('shop', 'fn_prezzo'),
        ('shop', 'fn_indirizzi_consegna_candidati'),
        ('shop', 'fn_carrello_righe_calcolate'),
        ('shop', 'fn_check_carrello_confermabile'),
        ('shop', 'fn_carrello_componi'),
        ('shop', 'fn_ordini_del_cliente'),
        ('shop', 'fn_ordine_componi'),
        ('shop', 'fn_carrello_aperto_blocca'),
        ('shop', 'fn_guard_scrittura_negozio'),
        ('shop', 'fn_guard_azienda_negozio'),
        ('shop', 'fn_richiesta_prezzo_blocca'),
        ('script', 'fn_veste_cliente_su_emittente'),
        ('shop', 'fn_guard_processo_invio'),
        ('shop', 'fn_invio_blocca'),
        -- ⭐ Dal 2026-12-30 la consegna abituale e il PDF del negozio. Forward
        --   90_end/20261230-13; presidio shop/test-negozio-postura-v1.
        ('shop', 'fn_consegna_abituale'),
        ('shop', 'fn_forniture_del_cliente'),
        ('shop', 'fn_stampa_scaricabile'),
        -- ⭐ Dal 2027-01-01 le fatture dell'area clienti. Forward
        --   90_end/20261230-37; presidio shop/test-negozio-postura-v1.
        ('shop', 'fn_stato_pagamento'),
        ('shop', 'fn_fatture_rate'),
        ('shop', 'fn_fatture_del_cliente'),
        ('shop', 'fn_check_fattura_mail_richiedibile'),
        ('shop', 'fn_fattura_mail_stato'),
        ('shop', 'fn_fattura_componi'))
  AND p.prokind = 'f'
\gexec

-- ⭐ E LE FUNZIONI TRIGGER SECURITY DEFINER (dal 2026-12-23): brief
--   brief-db-revisione-script §5.2 (Q-S-18, D-TF-1). L'EXECUTE di una funzione
--   trigger si controlla al CREATE TRIGGER: chi lo ha la monta su una tabella sua
--   (una temporanea, una in `django`) e la fa girare come proprietario. Il
--   `GRANT EXECUTE ON ALL FUNCTIONS` qui sopra le riapre tutte: questo blocco le
--   richiude. PER SPECIE, non per nome: vale per la funzione di domani. Stessa
--   regola nel loop 20260205-41 e nel forward 90_end/20261223-76;
--   `db/pgtap/dbops/test-trigger-definer-non-montabili-v1.sql` lo dice se non lo fa.
SELECT format('REVOKE EXECUTE ON FUNCTION %I.%I(%s) FROM PUBLIC, %I',
              n.nspname, p.proname, pg_get_function_identity_arguments(p.oid), :'app_role')
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE p.prosecdef
  AND p.prorettype = 'pg_catalog.trigger'::regtype
  AND NOT EXISTS (SELECT 1 FROM pg_depend d
                   WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e')
\gexec

-- ------------------------------------------------------------------
-- ⭐ ECCEZIONE: `maintenance` — `USAGE` sullo schema e il SOLO `SELECT` sul
--    giornale dei job. Niente altro.
--
-- `maintenance` resta FUORI dalla whitelist qui sopra, e deve restarci: la
-- whitelist concede SIUD su ogni tabella, e il giornale dei job NON si scrive
-- dall'applicazione. La postura dell'app su questo schema è in DUE righe:
--
--   * `USAGE` sullo schema — serve a RISOLVERE i nomi, e a nient'altro (il
--     perché sta sotto: il presidio dei riferimenti morti);
--   * `SELECT` su `maintenance.job_run_log` e sulla vista di presidio
--     `maintenance.vw_job_run_da_guardare` — l'app LEGGE il giornale: lista
--     dei processi automatici e corse di un processo (`processi_repository`),
--     riepilogo giri e liveness (`maintenance_repository`), esiti delle corsie
--     di fatturazione (`pipeline_service`), `job_liveness` nel digest dei
--     presidi. Cinque lettori, nessuno scrittore: la scrittura passa da
--     `script.fn_job_run_start/end` (SECURITY DEFINER) per l'app e dal ruolo
--     `zeroerp_log` (INSERT, changeSet `20260905-38`) per il canale fuori
--     transazione. Nessuna sequenza, e nessun GRANT su funzioni di `maintenance`.
--
-- ⚠️ Le FUNZIONI INVOKER di `maintenance` non sono chiuse all'app (rev 2026-11-24):
--   chi non ha un REVOKE nel suo changeSet tiene l'`=X` di default di PUBLIC, e il
--   privilegio di default per schema non lo toglie. Non è una strada: girano coi
--   permessi di chi chiama. Le SECURITY DEFINER invece non sono di PUBLIC (dal
--   2026-11-29, 90_end/20261128-32, presidio dbops/test-definer-senza-public-v1),
--   tranne quelle di postgres, che si difendono nel corpo. L'app esegue un elenco
--   dichiarato: `fn_sveglia_accesa`, per nome, che leggono il BE e pgAgent, e
--   `fn_job_run_log_failure`, di postgres e quindi da PUBLIC, che scrive cio' che
--   l'app scrive gia' con `script.fn_job_run_*`; lo pinna
--   db/pgtap/maintenance/test-app-definer-dichiarate-v1.sql, a criterio.
--   Brief: brief-db-porte-aperte-dalla-sola-guc §6.5 (D-H a, per le DEFINER
--   sostituita dalla decisione (b) di Tid del 2026-11-29).
--
-- ⛔ PERCHÉ IL `SELECT` STA QUI, ed è la QUARTA volta che la stessa regola si
--   scrive (linee-guida-sql §11.6 e §11.9, il `USAGE` qui sotto): fino al 2026-09-19 il
--   privilegio esisteva su dev (`job_run_log` → `zeroerp_app=r/titodb`), dato
--   A MANO, e da nessun'altra parte. Nessuno se n'è accorto per tre motivi che
--   si sommavano: i pgTAP che leggono il giornale come app erano in
--   `baseline-rossi-ci.tsv` come ERRORE_FIXTURE con la causa mai letta
--   (`maintenance/test-job-run-registrazione.sql`), i test Django in CI si
--   connettevano come OWNER (che possiede la tabella), e lo scratch riceve i
--   privilegi da questo script — che il `SELECT` non lo dava. Il 19-09 i test
--   Django in CI sono passati a `zeroerp_app` (ci-validate.yaml, per esercitare
--   la RLS) e SEDICI test sono morti su «permission denied for table
--   job_run_log», tutti sotto `list_processi`/`list_job_runs`. I test rossi
--   sono il presidio che ha funzionato, non il difetto.
--   Un privilegio che esiste su una sola macchina è un ricordo, non una
--   configurazione. Il pgTAP che pinna questa postura:
--   db/pgtap/maintenance/test-app-postura-job-run-log-v1.sql. Il changeSet
--   gemello per i database già provisionati: `90_end/20260919-08`.
--
-- ⛔ PERCHÉ SERVE, ed è un presidio che senza questa riga mente.
--   `dbops.fn_check_funzioni_riferimenti_morti` gira come ruolo APPLICATIVO —
--   è il solo modo di misurare ciò che l'applicazione vede davvero — e si
--   appoggia a `plpgsql_check`. Sulle funzioni che nominano `maintenance.*`
--   (`script.fn_job_run_start`, `script.fn_job_run_end`,
--   `maintenance.fn_run_and_log`, le `maintenance.proc_*_job`) l'analisi si
--   ferma su «permesso negato per lo schema maintenance» e le classifica come
--   riferimenti morti REALI. Otto funzioni, tutte sane.
--
-- ⚠️ Non è un difetto di esecuzione: quelle funzioni sono `SECURITY DEFINER`,
--   a runtime `maintenance` lo raggiungono comunque. È il PRESIDIO a dare due
--   risposte diverse sulla stessa funzione a seconda della macchina.
--
-- ⭐ COME È SALTATO FUORI, il 2026-09-09: confrontando il database di sviluppo
--   con uno ricostruito da zero. Su dev il grant c'era già
--   (`maintenance` → `zeroerp_app=U/titodb`), dato **a mano**: non lo concede
--   nessun changeSet e non lo concedeva questo script. Esisteva quindi su
--   quella sola macchina, e `db/pgtap/dbops/test-riferimenti-morti-v1.sql` era
--   verde lì e rosso su qualunque installazione nuova — compresa la CI.
--   È esattamente il caso descritto in `docs/it/guide/presidi-e-registri-del-debito.md`
--   §4: verificare solo sul database di sviluppo misura lo stato di UNA
--   macchina, non che le migrazioni sappiano ricostruirla.
--
-- Idempotente e additivo: dove il grant c'è già non cambia nulla.
-- ------------------------------------------------------------------
SELECT format('GRANT USAGE ON SCHEMA maintenance TO %I', :'app_role')
WHERE EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'maintenance')
\gexec

-- Il giornale dei job e la sua vista di presidio: SOLA LETTURA. Additivo; su
-- una macchina dove il grant c'è già non cambia nulla. `to_regclass` perché
-- lo script deve poter girare anche prima che la vista esista.
SELECT format('GRANT SELECT ON TABLE %s TO %I', t.nome, :'app_role')
FROM (VALUES ('maintenance.job_run_log'),
             ('maintenance.vw_job_run_da_guardare'),
             -- La legge maintenance.fn_pota_giornale_corse (INVOKER): senza,
             -- il presidio dei riferimenti morti, che misura come app, la dà
             -- REALE. Gemello: 90_end/20261123-37.
             ('maintenance.vw_job_run_corsie')) AS t(nome)
WHERE to_regclass(t.nome) IS NOT NULL
\gexec

\echo [ZeroErp] fase post: zeroerp_job sulle procedure dei job
DO $job$
DECLARE
    r record;
BEGIN
    IF to_regnamespace('maintenance') IS NULL THEN
        RAISE EXCEPTION 'Lo schema maintenance non c''e'': la fase post va dopo le migrazioni.';
    END IF;
    GRANT USAGE ON SCHEMA maintenance TO zeroerp_job;
    FOR r IN
        SELECT p.oid::regprocedure AS firma
          FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname = 'maintenance' AND p.prokind = 'p'
           AND p.proname LIKE 'proc\_%\_job'
    LOOP
        EXECUTE format('GRANT EXECUTE ON PROCEDURE %s TO zeroerp_job', r.firma);
    END LOOP;
    -- ⭐ Il cancello della sveglia: ogni passo pgAgent chiama
    --   maintenance.fn_sveglia_accesa prima della sua procedura. E' DEFINER, e
    --   dal 2026-11-29 le DEFINER non sono di PUBLIC (90_end/20261128-32): il
    --   grant a zeroerp_job sta qui, accanto alle procedure. Condizionale: il
    --   provisioning si lancia anche a migrate non concluso.
    --   ⛔ Su un database gia' in uso questa fase si rilancia PRIMA del migrate
    --   che porta il 20261128-32, o i job si fermano al cancello.
    IF to_regprocedure('maintenance.fn_sveglia_accesa(text)') IS NOT NULL THEN
        GRANT EXECUTE ON FUNCTION maintenance.fn_sveglia_accesa(text) TO zeroerp_job;
    END IF;
END
$job$;

\echo [ZeroErp] fase post: l'ambiente dell'installazione
-- ⛔ Si sceglie qui, una volta: -v ambiente=SVILUPPO|PRODUZIONE. Nessun default
--   (brief-db-processi-accensione-per-ambiente, R-2): un valore scritto da solo
--   dichiarerebbe un database al posto di chi lo conosce — dbdev, nato prima di
--   questa regola, sarebbe diventato PRODUZIONE per sempre. Poi e' immutabile:
--   il parametro diventa facoltativo, e se c'e' deve coincidere.
-- ⚠️ La riga la scrive zeroerp_owner (SET ROLE), proprietario della tabella:
--   l'audit dice chi l'ha scritta, e non e' un superuser.
SELECT set_config('zeroerp.prov_ambiente', '', false) \gset _x_
\if :{?ambiente}
SELECT set_config('zeroerp.prov_ambiente', :'ambiente', false) \gset _x_
\endif
SET ROLE zeroerp_owner;
DO $ambiente$
DECLARE
    v_chiesto  text := NULLIF(btrim(current_setting('zeroerp.prov_ambiente', true)), '');
    v_scritto  text;
BEGIN
    IF to_regclass('dbops.installazione') IS NULL THEN
        RAISE EXCEPTION 'dbops.installazione non c''e'': la fase post va dopo le migrazioni.';
    END IF;

    IF v_chiesto IS NOT NULL AND v_chiesto NOT IN ('SVILUPPO', 'PRODUZIONE') THEN
        RAISE EXCEPTION 'ambiente «%» non valido: -v ambiente=SVILUPPO oppure -v ambiente=PRODUZIONE.', v_chiesto;
    END IF;

    SELECT i.ambiente INTO v_scritto FROM dbops.installazione i WHERE i.id = 1;

    IF v_scritto IS NULL THEN
        IF v_chiesto IS NULL THEN
            RAISE EXCEPTION 'L''ambiente di questa installazione non e'' dichiarato: rilancia la fase post con -v ambiente=SVILUPPO oppure -v ambiente=PRODUZIONE. Si sceglie una volta e non si cambia piu''.';
        END IF;
        INSERT INTO dbops.installazione (ambiente) VALUES (v_chiesto);
        RAISE NOTICE 'ambiente dichiarato: %', v_chiesto;
    ELSIF v_chiesto IS NOT NULL AND v_chiesto <> v_scritto THEN
        RAISE EXCEPTION 'L''ambiente di questa installazione e'' % e non si cambia (chiesto: %).',
                        v_scritto, v_chiesto;
    ELSE
        RAISE NOTICE 'ambiente: % (gia'' dichiarato)', v_scritto;
    END IF;
END
$ambiente$;
RESET ROLE;

\echo [ZeroErp] fase post: verifica «un owner solo»
-- ⛔ Non si corregge: si nomina. Le funzioni di un altro proprietario sono ammesse
--   SOLO se il registro dbops.sec_functions_owner le dichiara (e la funzione che lo
--   applica, dbops.fn_sync_functions_owner).
DO $verifica$
DECLARE
    v_elenco text;
BEGIN
    WITH oggetti AS (
        SELECT 'schema ' || n.nspname AS cosa, n.nspowner AS own, n.oid, 'pg_namespace'::regclass AS cls
          FROM pg_namespace n
         WHERE n.nspname !~ '^pg_' AND n.nspname NOT IN ('information_schema', 'public')
           AND NOT EXISTS (SELECT 1 FROM pg_extension e WHERE e.extnamespace = n.oid)
        UNION ALL
        SELECT 'relazione ' || c.oid::regclass::text, c.relowner, c.oid, 'pg_class'::regclass
          FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE c.relkind IN ('r', 'p', 'v', 'm', 'S', 'f')
           AND n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
        UNION ALL
        SELECT 'funzione ' || p.oid::regprocedure::text, p.proowner, p.oid, 'pg_proc'::regclass
          FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
         WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
           AND NOT (n.nspname = 'dbops' AND p.proname = 'fn_sync_functions_owner')
           AND NOT EXISTS (
                 SELECT 1 FROM dbops.sec_functions_owner s
                  WHERE s.schema_name = n.nspname AND s.function_name = p.proname)
    )
    SELECT string_agg(o.cosa || ' (di ' || pg_get_userbyid(o.own) || ')', E'\n  ' ORDER BY o.cosa)
      INTO v_elenco
      FROM oggetti o
     WHERE pg_get_userbyid(o.own) <> 'zeroerp_owner'
       AND NOT EXISTS (SELECT 1 FROM pg_depend d
                        WHERE d.classid = o.cls AND d.objid = o.oid AND d.deptype = 'e');

    IF v_elenco IS NOT NULL THEN
        RAISE EXCEPTION E'Un owner solo: questi oggetti non sono di zeroerp_owner\n  %', v_elenco;
    END IF;
    RAISE NOTICE 'un owner solo: verificato';
END
$verifica$;

\endif

\echo [ZeroErp] provisioning ruoli di sistema: fase :fase completata
