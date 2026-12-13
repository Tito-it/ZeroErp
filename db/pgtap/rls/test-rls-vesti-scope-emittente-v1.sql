-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova nove sessioni (operatori di due
--   aziende, SUPER_ADMIN con e senza azienda di lavoro, un operatore che ha
--   anche una veste CLIENTE, il cliente, la sessione vuota): il contesto lo
--   imposta a mano, una sessione alla volta.
-- pgTAP test FUNZIONALE RLS — le vesti CLIENTE sono un dato dell'azienda
--   ChangeSet 20261203-53 (le regole su tutte le vesti DEFINER), -54 (il
--   perimetro dell'operatore DEFINER), -55 (la RLS delle vesti), -56 e -62
--   (vw_accessi_altri per azienda); 20261212-08 (dbops.fn_pgtap_crea_cliente sul
--   ruolo cliente che esiste: il cliente su due aziende).
--   Brief: brief-db-accessi-area-clienti §5.12 (D-VC-9 a, GR-8), §5.13 (lotti E e G);
--   brief-db-accessi-area-clienti-residui, R-RS-2 (D-RS-1).
--
-- ⭐ IL PUNTO DI QUESTO FILE. Dal 20261203-55 la veste CLIENTE la vede
--   l'operatore che ha la sua azienda nel perimetro, e la sua credenziale; le
--   vesti degli operatori e dei processi le vedono tutti. Le regole che
--   decidono su TUTTE le vesti di una credenziale (la sincronizzazione
--   dell'account, la natura della credenziale) sono SECURITY DEFINER: un
--   operatore di A che spegne una veste non deve spegnere la credenziale che
--   un'altra azienda tiene aperta (GR-8).
--
-- ⛔ GIRA COME APPLICAZIONE, senza FORCE: da proprietario la RLS non scatta, e
--   le asserzioni 2-11 sarebbero verdi o rosse per costruzione. Con il FORCE la
--   catena policy della veste -> fn_get_emittenti_scope_pk_ids (DEFINER) ->
--   vesti ricorrerebbe (rls/test-rls-legami-della-veste-v1, rev 2026-12-04).
--   Le fixture passano dai builder dbops.fn_pgtap_*.
--
-- Elenco test (plan 20):
--   La struttura
--    1) la RLS e' accesa, con le tre policy (non_cliente, ef_whitelist, self_ownership)
--   Chi vede le vesti CLIENTE (A1, A5 su A; B2, B5, MB su B)
--    2) l'operatore di A: le vesti su A
--    3) l'operatore di B: le vesti su B
--    4) il SUPER_ADMIN senza azienda di lavoro: tutte
--    5) il SUPER_ADMIN che lavora su B: quelle su B
--    6) ⭐ l'operatore di A che ha anche una veste CLIENTE su B: le vesti su A e
--       la sua (self_ownership); e la policy non ricorre
--    7) il cliente: la sua veste e basta
--    8) ⛔ la sessione vuota e la veste OPERATORE senza utente: nessuna
--    9) la veste OPERATORE di A la vede anche l'operatore di B
--   La scrittura diretta
--   10) ⛔ nessuno scrive la tabella direttamente, nemmeno l'operatore di B una
--       veste su B: l'app legge soltanto (90_end/20261210-16)
--   11) la rete resta: la policy ef_whitelist ha il WITH CHECK
--   «Altri accessi» (vw_accessi_altri)
--   12) per l'operatore di A: le credenziali con una veste su A, con quella sola
--   13) per l'operatore di B: le credenziali con una veste su B
--   I clienti della veste per azienda (cliente_ids): il cliente c7 ha la riga di
--   anagrafiche.clienti su A e su B, e la credenziale u7 una veste su ciascuna
--   13-bis) ⭐ per l'operatore di A: la veste su A, col solo cliente di A
--   13-ter) ⭐ per l'operatore di B: la veste su B, col solo cliente di B
--   13-quater) per il SUPER_ADMIN senza azienda di lavoro: le due vesti, ognuna
--       col cliente della sua azienda
--   La sincronizzazione dell'account (GR-8)
--   14) ⭐ l'operatore di A revoca (fn_revoca_veste) la veste su A di una
--       credenziale che ne ha una accesa su B: la credenziale resta accesa
--   15) e revoca la sola veste di una credenziale: la credenziale si spegne
--   Il presidio del DEFINER (GR-8; Tid, 2026-12-04)
--   16) ⛔ le quattro regole su tutte le vesti del 20261203-53 sono SECURITY
--       DEFINER, col search_path fissato, e PUBLIC non le esegue. Le altre due
--       del -53 (script.fn_categoria_accesso, script.fn_credenziale_ha_vesti)
--       sono tornate INVOKER col 20261203-62, per decisione di Tid del
--       2026-12-04: non stanno qui
--   17) il trigger della veste delega la sincronizzazione alla DEFINER
--       (trgfn_identita_digitali_sync_auth_user_active chiama
--       fn_sync_auth_user_is_active)
--   ⭐ Perche' un presidio di catalogo: dal 2026-11-27 l'app non aggiorna le
--     vesti, le cambiano i verbi DEFINER, e sotto un verbo il trigger gira gia'
--     da proprietario. Il 14 e il 15 provano la REGOLA, non il DEFINER: un
--     ALTER ... SECURITY INVOKER (o un DROP+CREATE che lo perde) li
--     lascerebbe verdi, e la strada che li farebbe rossi (un INSERT diretto
--     dell'app, che il trigger vede sotto la RLS) non sta in questo file.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(20);

-- ============================================================
-- Fixture
-- ============================================================
-- Due aziende col loro operatore (tecnico); un operatore persona su A (M),
-- che avra' anche una veste CLIENTE su B.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _m AS
SELECT o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('RLS vesti multiveste', false) o;
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT auth_user_id FROM _m),
                                             (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'A'));

-- I clienti: cA su A, cB su B. Ogni conto lo fa nascere l'operatore della sua
-- azienda.
CREATE TEMP TABLE _clienti (chi text, soggetto_ruolo_id bigint, billing_account_id bigint);
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
INSERT INTO _clienti
SELECT 'cA', c.soggetto_ruolo_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_cliente_ba('RLS vesti cA', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
INSERT INTO _clienti
SELECT 'cB', c.soggetto_ruolo_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_cliente_ba('RLS vesti cB', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B')) c;

-- Il cliente c7, con la riga di anagrafiche.clienti su due aziende: nasce su A,
-- e il suo ruolo cliente diventa cliente anche di B. Ogni riga la fa nascere
-- l'operatore della sua azienda.
CREATE TEMP TABLE _c7 (lato text, cliente_id bigint, soggetto_ruolo_id bigint);
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
INSERT INTO _c7
SELECT 'A', c.cliente_id, c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente('RLS vesti c7 A', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
INSERT INTO _c7
SELECT 'B', c.cliente_id, c.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_cliente('RLS vesti c7 B', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
                                   p_soggetto_ruolo_id := (SELECT soggetto_ruolo_id FROM _c7 WHERE lato = 'A')) c;
INSERT INTO _clienti
SELECT 'c7', c.soggetto_ruolo_id, NULL FROM _c7 c WHERE c.lato = 'A';
SET CONSTRAINTS ALL IMMEDIATE;

-- Le credenziali dei clienti: u1 (cA), u2 (cB), u5 (cA e cB), u6 (nessuna
-- veste: la scrittura diretta), u7 (c7 su A e su B).
CREATE TEMP TABLE _cred (chi text, auth_user_id int);
DO $cred$
DECLARE
    v_chi text;
    v_au  int;
BEGIN
    FOREACH v_chi IN ARRAY ARRAY['u1', 'u2', 'u5', 'u6', 'u7'] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_vesti_' || v_chi || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (v_chi, v_au);
    END LOOP;
END
$cred$;

-- Le vesti CLIENTE: il nome e' credenziale e azienda.
CREATE TEMP TABLE _vesti AS
SELECT v.chi, v.cred,
       dbops.fn_pgtap_crea_veste(
           CASE WHEN v.cred = 'M' THEN (SELECT auth_user_id FROM _m)
                ELSE (SELECT auth_user_id FROM _cred c WHERE c.chi = v.cred) END,
           (SELECT soggetto_ruolo_id FROM _clienti c WHERE c.chi = v.cliente),
           'CLIENTE',
           (SELECT soggetto_ruolo_id FROM _mondi m WHERE m.lato = v.lato),
           true) AS id
  FROM (VALUES ('A1', 'u1', 'cA', 'A'),
               ('B2', 'u2', 'cB', 'B'),
               ('A5', 'u5', 'cA', 'A'),
               ('B5', 'u5', 'cB', 'B'),
               ('MB', 'M',  'cB', 'B'),
               ('A7', 'u7', 'c7', 'A'),
               ('B7', 'u7', 'c7', 'B')) v(chi, cred, cliente, lato);

-- Le vesti CLIENTE del test che la sessione vede, per nome.
CREATE OR REPLACE FUNCTION pg_temp.viste() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(v.chi, ',' ORDER BY v.chi), '')
      FROM _vesti v
     WHERE v.chi IN ('A1', 'A5', 'B2', 'B5', 'MB')
       AND EXISTS (SELECT 1 FROM anagrafiche.identita_digitali idg WHERE idg.id = v.id)
$$;

-- Le righe di «Altri accessi» per le credenziali u1, u2, u5: il numero di vesti
-- della riga, '-' se la riga non c'e'.
CREATE OR REPLACE FUNCTION pg_temp.altri() RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(c.chi || '=' || coalesce((SELECT jsonb_array_length(a.vesti)::text
                                                  FROM anagrafiche.vw_accessi_altri a
                                                 WHERE a.auth_user_id = c.auth_user_id), '-'),
                      ',' ORDER BY c.chi)
      FROM _cred c
     WHERE c.chi IN ('u1', 'u2', 'u5')
$$;

-- La sessione del cliente, come la darebbe il middleware.
-- ⛔ L'utente della veste viene dalla fixture, non da identita_digitali: dentro
--   la stessa SELECT il primo set_config ha gia' messo il ruolo CLIENTE, e la
--   lettura della veste passerebbe per la RLS del cliente con l'utente di prima
--   (NULL, e la sessione non avrebbe utente).
CREATE OR REPLACE FUNCTION pg_temp.come_cliente(p_veste text) RETURNS void
LANGUAGE sql AS $$
    SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true),
           set_config('app.current_identita_id', (SELECT v.id FROM _vesti v WHERE v.chi = p_veste)::text, true),
           set_config('app.current_user_id',
                      (SELECT CASE WHEN v.cred = 'M' THEN (SELECT m.auth_user_id FROM _m m)
                                   ELSE (SELECT c.auth_user_id FROM _cred c WHERE c.chi = v.cred) END
                         FROM _vesti v WHERE v.chi = p_veste)::text, true)
$$;

CREATE OR REPLACE FUNCTION pg_temp.op(p_lato text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT m.auth_user_id FROM _mondi m WHERE m.lato = p_lato));
END $$;

-- ============================================================
-- 1. La struttura
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', c.relrowsecurity,
                   (SELECT string_agg(p.polname, ',' ORDER BY p.polname) FROM pg_policy p WHERE p.polrelid = c.oid))
       FROM pg_class c WHERE c.oid = 'anagrafiche.identita_digitali'::regclass),
    't|rls_identita_digitali_ef_whitelist,rls_identita_digitali_non_cliente,rls_identita_digitali_self_ownership',
    '1. la RLS delle vesti e'' accesa, con le tre policy');

-- ============================================================
-- 2-9 Chi vede le vesti CLIENTE
-- ============================================================
SELECT pg_temp.op('A');
SELECT is(pg_temp.viste(), 'A1,A5', '2. l''operatore di A vede le vesti su A');

SELECT pg_temp.op('B');
SELECT is(pg_temp.viste(), 'B2,B5,MB', '3. l''operatore di B vede le vesti su B');

CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('RLS vesti') AS ctx;
SELECT set_config('app.current_emittente_id', '', true);
SELECT is(pg_temp.viste(), 'A1,A5,B2,B5,MB', '4. il SUPER_ADMIN senza azienda di lavoro le vede tutte');

SELECT set_config('app.current_emittente_id', (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'B')::text, true);
SELECT is(pg_temp.viste(), 'B2,B5,MB', '5. il SUPER_ADMIN che lavora su B vede quelle su B');
-- ⛔ L'azienda di lavoro si toglie a mano: fn_pgtap_rimetti_contesto rimette
--   utente e ruolo, non app.current_emittente_id. Lasciata su B, l'operatore M
--   del 6 (perimetro A) lavorerebbe su B, fuori dal suo perimetro: vuoto.
SELECT set_config('app.current_emittente_id', '', true);
SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima));

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m)); END $ctx$;
SELECT is(pg_temp.viste(), 'A1,A5,MB',
    '6. l''operatore di A con una veste CLIENTE su B: le vesti su A e la sua, senza ricorsione');

SELECT pg_temp.come_cliente('A1');
SELECT is(pg_temp.viste(), 'A1', '7. il cliente vede la sua veste e basta');

SELECT set_config('app.ruolo_applicativo', '', true);
SELECT set_config('app.current_identita_id', '', true);
SELECT set_config('app.current_user_id', '', true);
SELECT set_config('app.current_emittente_id', '', true);
CREATE TEMP TABLE _vuota AS SELECT pg_temp.viste() AS v;
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT is((SELECT v FROM _vuota) || '/' || pg_temp.viste(), '/',
    '8. la sessione vuota e la veste OPERATORE senza utente non vedono vesti CLIENTE');

SELECT pg_temp.op('B');
SELECT is((SELECT count(*)::int FROM anagrafiche.identita_digitali idg
            WHERE idg.id = (SELECT identita_id FROM _mondi WHERE lato = 'A')),
    1,
    '9. la veste OPERATORE di A la vede anche l''operatore di B');

-- ============================================================
-- 10-11 La scrittura diretta
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.scrivi_veste_su_b() RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO anagrafiche.identita_digitali
        (soggetto_ruolo_id, auth_user_id, ruolo_applicativo, emittente_soggetto_ruolo_id, attivo)
    VALUES ((SELECT soggetto_ruolo_id FROM _clienti WHERE chi = 'cB'),
            (SELECT auth_user_id FROM _cred WHERE chi = 'u6'),
            'CLIENTE', (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'), false);
    -- La sottotransazione si annulla da se' (P0099): il soggetto del caso e' la policy.
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'passata: si annulla';
EXCEPTION
    WHEN SQLSTATE 'P0099' THEN RETURN 'PASSATA';
    WHEN insufficient_privilege THEN RETURN 'RIFIUTATA';
    WHEN OTHERS THEN RETURN 'ALTRO ' || SQLSTATE || ' ' || SQLERRM;
END $$;

CREATE TEMP TABLE _scritture (lato text, esito text);
SELECT pg_temp.op('A');
INSERT INTO _scritture SELECT 'A', pg_temp.scrivi_veste_su_b();
SELECT pg_temp.op('B');
INSERT INTO _scritture SELECT 'B', pg_temp.scrivi_veste_su_b();
SELECT is(
    (SELECT string_agg(lato || '=' || esito, ',' ORDER BY lato) FROM _scritture),
    'A=RIFIUTATA,B=RIFIUTATA',
    '10. nessun operatore scrive una veste direttamente: passa dai verbi');

SELECT is(
    (SELECT count(*)::int FROM pg_policy p
      WHERE p.polrelid = 'anagrafiche.identita_digitali'::regclass
        AND p.polname LIKE '%ef_whitelist%' AND p.polwithcheck IS NOT NULL),
    1,
    '11. la rete resta: la policy ef_whitelist ha il WITH CHECK');

-- ============================================================
-- 12-13 «Altri accessi»
-- ============================================================
SELECT pg_temp.op('A');
SELECT is(pg_temp.altri(), 'u1=1,u2=-,u5=1',
    '12. «Altri accessi» per l''operatore di A: le credenziali con una veste su A, con quella sola');

SELECT pg_temp.op('B');
SELECT is(pg_temp.altri(), 'u1=-,u2=1,u5=1',
    '13. «Altri accessi» per l''operatore di B: le credenziali con una veste su B');

-- Le vesti di u7 in «Altri accessi»: per ognuna l'azienda (A o B) e i suoi
-- clienti, per lato di _c7; '-' se la riga non c'e'.
CREATE OR REPLACE FUNCTION pg_temp.clienti_u7() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(
        (SELECT string_agg(
                    (SELECT m.lato FROM _mondi m
                      WHERE m.soggetto_ruolo_id = (v ->> 'emittente_soggetto_ruolo_id')::bigint)
                    || '=' ||
                    coalesce((SELECT string_agg(c.lato, '+' ORDER BY c.lato)
                                FROM jsonb_array_elements_text(v -> 'cliente_ids') k(id)
                                JOIN _c7 c ON c.cliente_id = k.id::bigint), ''),
                    ',' ORDER BY v ->> 'emittente_soggetto_ruolo_id')
           FROM anagrafiche.vw_accessi_altri a
          CROSS JOIN LATERAL jsonb_array_elements(a.vesti) v
          WHERE a.auth_user_id = (SELECT c.auth_user_id FROM _cred c WHERE c.chi = 'u7')),
        '-')
$$;

SELECT pg_temp.op('A');
SELECT is(pg_temp.clienti_u7(), 'A=A',
    '13-bis. il cliente su due aziende, per l''operatore di A: la veste su A, col solo cliente di A');

SELECT pg_temp.op('B');
SELECT is(pg_temp.clienti_u7(), 'B=B',
    '13-ter. il cliente su due aziende, per l''operatore di B: la veste su B, col solo cliente di B');

CREATE TEMP TABLE _prima_sa AS SELECT dbops.fn_pgtap_entra_come_super_admin('RLS vesti c7') AS ctx;
SELECT set_config('app.current_emittente_id', '', true);
SELECT is(
    pg_temp.clienti_u7(),
    (SELECT string_agg(m.lato || '=' || m.lato, ',' ORDER BY m.soggetto_ruolo_id::text) FROM _mondi m),
    '13-quater. il cliente su due aziende, per il SUPER_ADMIN senza azienda: le due vesti, ognuna col cliente della sua azienda');
SELECT dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima_sa));

-- ============================================================
-- 14-15 La sincronizzazione dell'account (GR-8)
-- ============================================================
-- ⛔ Dal verbo, non con un UPDATE: il runner e' l'applicazione, che su
--   identita_digitali ha il solo SELECT (le vesti le cambiano i verbi DEFINER,
--   v_tabelle_sola_lettura_app). La strada dell'operatore e' la revoca, che
--   chiede il livello TUTTO sui clienti (fn_guard_gestione_veste): l'operatore
--   costruito non ha aree, e il livello lo da' la fixture.
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondi WHERE lato = 'A'),
                                           'anagrafiche', 'TUTTO');
SELECT pg_temp.op('A');
SELECT anagrafiche.fn_revoca_veste((SELECT id FROM _vesti WHERE chi = 'A5'));
SELECT is((SELECT u.is_active FROM django.auth_user u WHERE u.id = (SELECT auth_user_id FROM _cred WHERE chi = 'u5')),
    true,
    '14. l''operatore di A spegne la veste su A: la credenziale resta accesa, la tiene aperta la veste su B');

SELECT anagrafiche.fn_revoca_veste((SELECT id FROM _vesti WHERE chi = 'A1'));
SELECT is((SELECT u.is_active FROM django.auth_user u WHERE u.id = (SELECT auth_user_id FROM _cred WHERE chi = 'u1')),
    false,
    '15. e spegne la sola veste di una credenziale: la credenziale si spegne');

-- ============================================================
-- 16-17 Il presidio del DEFINER (GR-8)
-- ============================================================
-- ⚠️ Per OID (il regprocedure del letterale qualificato), e i nomi composti dal
--   catalogo: il testo di un regprocedure dipende dal search_path, e l'app ha
--   un path diverso dal proprietario.
CREATE TEMP TABLE _regole_definer AS
SELECT p.oid,
       n.nspname || '.' || p.proname AS nome,
       p.prosecdef,
       EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%') AS path_fisso,
       has_function_privilege('public', p.oid, 'EXECUTE') AS di_public
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE p.oid IN ('anagrafiche.fn_sync_auth_user_is_active(integer)'::regprocedure,
                 'anagrafiche.trgfn_soggetti_sync_auth_user_active()'::regprocedure,
                 'anagrafiche.trgfn_identita_digitali_guard_natura_credenziale()'::regprocedure,
                 'anagrafiche.trgfn_identita_digitali_guard_conto_azienda()'::regprocedure);
-- ⚠️ script.fn_categoria_accesso e script.fn_credenziale_ha_vesti non ci sono:
--   il 20261203-62 le ha riportate INVOKER (la categoria la decidono vesti che
--   tutti vedono; le orfane le vede solo il SUPER_ADMIN).

SELECT is(
    (SELECT count(*) || '|' || coalesce(string_agg(nome, ', ' ORDER BY nome)
                                         FILTER (WHERE NOT prosecdef OR NOT path_fisso OR di_public), '')
       FROM _regole_definer),
    '4|',
    '16. le quattro regole su tutte le vesti sono SECURITY DEFINER, col search_path fissato, e PUBLIC non le esegue');

SELECT is(
    (SELECT format('%s|%s',
                   EXISTS (SELECT 1 FROM pg_trigger t
                            WHERE t.tgrelid = 'anagrafiche.identita_digitali'::regclass
                              AND t.tgfoid  = 'anagrafiche.trgfn_identita_digitali_sync_auth_user_active()'::regprocedure
                              AND NOT t.tgisinternal),
                   p.prosrc ~ 'PERFORM anagrafiche\.fn_sync_auth_user_is_active\(')
       FROM pg_proc p
      WHERE p.oid = 'anagrafiche.trgfn_identita_digitali_sync_auth_user_active()'::regprocedure),
    't|t',
    '17. il trigger della veste delega la sincronizzazione a fn_sync_auth_user_is_active (la DEFINER)');

SELECT * FROM finish();
ROLLBACK;
