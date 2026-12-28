-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: «Altri accessi» calcola per le sole righe mostrate cio' che mostra
--       soltanto (vesti, secondo_fattore_obbligatorio), e legge la categoria
--       per insieme; righe e valori restano quelli
-- ChangeSet: 20261211-05 (script.fn_categorie_accesso), -06
--            (script.fn_categoria_accesso la legge), -07 (vw_accessi_altri);
--            20261217-33 (la lista prima delle colonne: 13, 14)
-- Brief: brief-db-accessi-area-clienti §5.15.16, F, «R-P26-2»;
--        brief-db-secondo-fattore-vesti-aziendali §15.2 (D-SF-8)
--
-- Gira come l'applicazione (runner di default), guardando da SUPER_ADMIN senza
-- azienda di lavoro: vede tutte le vesti. La lista letta dall'operatore di
-- un'azienda la prova rls/test-rls-vesti-scope-emittente-v1 (12, 13).
--
-- ⭐ Il costo si misura sui GIRI del piano (Actual Loops), non sui tempi ne' sulla
--   scelta del planner: con una pagina da 2 righe su 6, cio' che si calcola dopo
--   il LIMIT gira 2 volte, cio' che si calcola prima 6. Non dipende ne' dagli
--   indici ne' dalla popolazione.
--
-- Elenco test (plan 14):
--   La categoria
--    1) fn_categorie_accesso: cliente ALTRO, operatore OPERATORE, utente tecnico
--       SISTEMA; la credenziale senza vesti non c'e'
--    2) fn_categoria_accesso dice lo stesso di fn_categorie_accesso su ogni
--       credenziale, e ALTRO dove la riga manca
--    3) la regola ha una sede: fn_categoria_accesso e la vista dipendono da
--       fn_categorie_accesso, la vista non da fn_categoria_accesso
--    4) ⛔ fn_categorie_accesso si incorpora nella query che la chiama
--   I valori
--    5) tre vesti su una credenziale (due aziende, una spenta) e una fornitore:
--       ruolo, azienda, stato, utilizzabile, nell'ordine ruolo e id
--    6) cliente_ids: il cliente dell'azienda della veste, e solo su quella
--    7) fornitore_ids: i fornitori del ruolo della veste (qui nessuno ha la riga)
--    8) secondo_fattore_obbligatorio: vero dove e' imposto (u1) e per chi entra per
--       un'azienda (multi, fornitore societa'); falso per i clienti privati
--    9) vesti e i riassunti (vesti_elenco, stato_accesso) leggono le stesse vesti,
--       su ogni riga della vista: il FROM e' scritto due volte
--   Il costo
--   10) l'obbligo del secondo fattore: 2 giri per una pagina da 2
--   11) le vesti: 2 giri per una pagina da 2
--   12) filtrare sull'obbligo funziona ancora: le due credenziali che lo hanno
--   13) ⭐ filtrare sull'obbligo lo calcola per le righe della lista, non per
--       le credenziali che ne restano fuori (operatori, utenti tecnici)
--   14) ...e per l'operatore di un'azienda nemmeno per le vesti delle altre
-- ------------------------------------------------------------
BEGIN;

-- L'utente tecnico e le due aziende si costruiscono prima del contesto.
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
CREATE TEMP TABLE _cb AS
SELECT * FROM dbops.fn_pgtap_crea_cliente('costo pagina B', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'));
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _ca AS
SELECT * FROM dbops.fn_pgtap_crea_cliente('costo pagina A', NULL, (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'),
    -- Un privato: la sua veste non porta l'obbligo del secondo fattore.
    p_soggetto_ruolo_id := dbops.fn_pgtap_crea_soggetto_ruolo(
        dbops.fn_pgtap_crea_soggetto_pf('Costo pagina'), 'CL'));
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(14);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _op AS
SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('costo pagina', false) o;
CREATE TEMP TABLE _fo AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('costo pagina fornitore'), 'FO') AS sr_id;

CREATE OR REPLACE FUNCTION pg_temp.credenziale(p_nome text) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE v_id integer;  -- ⚠️ niente %TYPE su django.*
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_pag_' || p_nome || '_' || substring(md5(clock_timestamp()::text) FROM 1 FOR 8),
            '!', false, false, false, '', '', '', now())
    RETURNING id INTO v_id;
    RETURN v_id;
END $$;

-- nuda: nessuna veste. multi: CLIENTE su A accesa, CLIENTE su B spenta,
-- FORNITORE_PORTALE accesa, su una societa': ha l'obbligo. u1..u4: una veste
-- CLIENTE su A, su un privato; u1 con l'obbligo imposto.
CREATE TEMP TABLE _c AS
SELECT n AS nome, pg_temp.credenziale(n) AS auth_user_id
  FROM unnest(ARRAY['nuda', 'multi', 'u1', 'u2', 'u3', 'u4']) n;
CREATE OR REPLACE FUNCTION pg_temp.u(p_nome text) RETURNS integer
LANGUAGE sql STABLE AS $$ SELECT auth_user_id FROM _c WHERE nome = p_nome $$;

SELECT dbops.fn_pgtap_crea_veste(pg_temp.u(n), (SELECT soggetto_ruolo_id FROM _ca), 'CLIENTE',
                                 (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true)
  FROM unnest(ARRAY['multi', 'u1', 'u2', 'u3', 'u4']) n;
SELECT dbops.fn_pgtap_crea_veste(pg_temp.u('multi'), (SELECT sr_id FROM _fo), 'FORNITORE_PORTALE', NULL, true);
SELECT dbops.fn_pgtap_crea_veste(pg_temp.u('multi'), (SELECT soggetto_ruolo_id FROM _cb), 'CLIENTE',
                                 (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'), false);

-- Da qui si guarda da SUPER_ADMIN, senza azienda di lavoro.
SELECT dbops.fn_pgtap_entra_come_super_admin('costo pagina');
SELECT set_config('app.current_emittente_id', '', true);
SELECT script.fn_imposta_totp_obbligatorio(pg_temp.u('u1'), true);

-- ============================================================
-- 1-4 La categoria
-- ============================================================
SELECT is(
    (SELECT string_agg(a.chi || '=' || COALESCE(k.categoria, 'manca'), ',' ORDER BY a.chi)
       FROM (SELECT 'cliente' AS chi, pg_temp.u('multi') AS id
             UNION ALL SELECT 'nuda', pg_temp.u('nuda')
             UNION ALL SELECT 'operatore', (SELECT auth_user_id FROM _op)
             UNION ALL SELECT 'tecnico', (SELECT auth_user_id FROM _mondi WHERE lato = 'A')) a
       LEFT JOIN script.fn_categorie_accesso() k ON k.auth_user_id = a.id),
    'cliente=ALTRO,nuda=manca,operatore=OPERATORE,tecnico=SISTEMA',
    '1) fn_categorie_accesso: una riga per credenziale con vesti, quella nuda manca');

SELECT is(
    (SELECT count(*)::int
       FROM script.fn_credenziali() c
       LEFT JOIN script.fn_categorie_accesso() k ON k.auth_user_id = c.auth_user_id
      WHERE script.fn_categoria_accesso(c.auth_user_id) IS DISTINCT FROM COALESCE(k.categoria, 'ALTRO')),
    0,
    '2) fn_categoria_accesso dice lo stesso su ogni credenziale, ALTRO dove la riga manca');

-- ⚠️ Per OID in pg_depend: il testo di una vista e di una BEGIN ATOMIC dipende dal
--   search_path di chi legge.
SELECT is(
    concat_ws('|',
        (SELECT count(*) FROM pg_depend d
          WHERE d.classid = 'pg_proc'::regclass
            AND d.objid = 'script.fn_categoria_accesso(integer)'::regprocedure
            AND d.refclassid = 'pg_proc'::regclass
            AND d.refobjid = 'script.fn_categorie_accesso()'::regprocedure),
        (SELECT string_agg(DISTINCT p.proname, ',')
           FROM pg_depend d
           JOIN pg_rewrite r ON r.oid = d.objid
           JOIN pg_proc p ON p.oid = d.refobjid
          WHERE d.classid = 'pg_rewrite'::regclass
            AND r.ev_class = 'anagrafiche.vw_accessi_altri'::regclass
            AND d.refclassid = 'pg_proc'::regclass
            AND p.oid IN ('script.fn_categorie_accesso()'::regprocedure,
                          'script.fn_categoria_accesso(integer)'::regprocedure))),
    '1|fn_categorie_accesso',
    '3) una sede sola: la funzione per id e la vista leggono fn_categorie_accesso');

CREATE OR REPLACE FUNCTION pg_temp.piano(p_sql text) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v json;
BEGIN
    EXECUTE 'EXPLAIN (ANALYZE, VERBOSE, TIMING OFF, BUFFERS OFF, FORMAT JSON) ' || p_sql INTO v;
    RETURN v::jsonb;
END $$;

-- ⛔ Con SECURITY DEFINER o una clausola SET resterebbe una Function Scan: tutta
--   la tabella letta anche per una credenziale sola.
SELECT is(
    (SELECT count(*)::int
       FROM jsonb_path_query(
                pg_temp.piano('SELECT * FROM script.fn_categorie_accesso() k WHERE k.auth_user_id = 1'),
                'strict $.** ? (@."Function Name" == "fn_categorie_accesso")')),
    0,
    '4) fn_categorie_accesso si incorpora: nessuna Function Scan nel piano');

-- ============================================================
-- 5-9 I valori
-- ============================================================
SELECT is(
    (SELECT string_agg(concat_ws(':', e ->> 'ruolo_applicativo',
                                 COALESCE((SELECT m.lato FROM _mondi m WHERE m.emittente_codice = e ->> 'azienda'), '-'),
                                 e ->> 'stato', e ->> 'utilizzabile'), ',' ORDER BY ord)
       FROM anagrafiche.vw_accessi_altri v
       CROSS JOIN LATERAL jsonb_array_elements(v.vesti) WITH ORDINALITY t(e, ord)
      WHERE v.auth_user_id = pg_temp.u('multi')),
    (SELECT string_agg(CASE i.ruolo_applicativo
                           WHEN 'FORNITORE_PORTALE' THEN 'FORNITORE_PORTALE:-:ATTIVO:true'
                           ELSE CASE WHEN i.attivo THEN 'CLIENTE:A:ATTIVO:true' ELSE 'CLIENTE:B:DISATTIVO:false' END
                       END, ',' ORDER BY i.ruolo_applicativo, i.id)
       FROM anagrafiche.identita_digitali i WHERE i.auth_user_id = pg_temp.u('multi')),
    '5) tre vesti: ruolo, azienda, stato e utilizzabile di ognuna, in ordine di ruolo e id');

SELECT is(
    (SELECT jsonb_object_agg(COALESCE((SELECT m.lato FROM _mondi m WHERE m.emittente_codice = e ->> 'azienda'), '-'),
                             e -> 'cliente_ids')
       FROM anagrafiche.vw_accessi_altri v
       CROSS JOIN LATERAL jsonb_array_elements(v.vesti) e
      WHERE v.auth_user_id = pg_temp.u('multi')),
    jsonb_build_object('A', jsonb_build_array((SELECT cliente_id FROM _ca)),
                       'B', jsonb_build_array((SELECT cliente_id FROM _cb)),
                       '-', '[]'::jsonb),
    '6) cliente_ids: il cliente dell''azienda della veste, nessuno sul fornitore');

SELECT is(
    (SELECT string_agg(concat_ws(':', e ->> 'ruolo_applicativo',
                                 (e -> 'fornitore_ids' =
                                  (SELECT COALESCE(jsonb_agg(f.id ORDER BY f.id), '[]'::jsonb)
                                     FROM anagrafiche.fornitori f
                                    WHERE f.soggetto_ruolo_id = (e ->> 'soggetto_ruolo_id')::bigint))::text,
                                 ((e ->> 'soggetto_ruolo_id')::bigint = (SELECT sr_id FROM _fo))::text), ','
                       ORDER BY e ->> 'ruolo_applicativo', e ->> 'identita_id')
       FROM anagrafiche.vw_accessi_altri v
       CROSS JOIN LATERAL jsonb_array_elements(v.vesti) e
      WHERE v.auth_user_id = pg_temp.u('multi')),
    'CLIENTE:true:false,CLIENTE:true:false,FORNITORE_PORTALE:true:true',
    '7) fornitore_ids sono i fornitori del ruolo della veste');

SELECT is(
    (SELECT string_agg(c.nome || '=' || v.secondo_fattore_obbligatorio::text, ',' ORDER BY c.nome)
       FROM _c c JOIN anagrafiche.vw_accessi_altri v ON v.auth_user_id = c.auth_user_id),
    'multi=true,nuda=false,u1=true,u2=false,u3=false,u4=false',
    '8) secondo_fattore_obbligatorio: imposto su u1, del fornitore societa'' per multi, non dei privati');

-- ⭐ vesti e i riassunti hanno ognuno il suo FROM: se uno cambia senza l'altro,
--   una riga mostra una veste che il filtro non vede.
SELECT is(
    (SELECT count(*) FILTER (WHERE x.ruoli IS DISTINCT FROM v.vesti_elenco
                                OR x.stato IS DISTINCT FROM v.stato_accesso)::text
            || '|' || (count(*) >= 6)::text
       FROM anagrafiche.vw_accessi_altri v
       CROSS JOIN LATERAL (
           SELECT string_agg(DISTINCT e ->> 'ruolo_applicativo', ', ' ORDER BY e ->> 'ruolo_applicativo') AS ruoli,
                  COALESCE((array_agg(e ->> 'stato' ORDER BY array_position(
                      ARRAY['ATTIVO', 'PENDING', 'NON_SPEDITO', 'DISATTIVO', 'REVOCATA'], e ->> 'stato')))[1],
                      'NESSUNO') AS stato
             FROM jsonb_array_elements(v.vesti) e) x),
    '0|true',
    '9) vesti, vesti_elenco e stato_accesso leggono le stesse vesti su ogni riga');

-- ============================================================
-- 10-12 Il costo
-- ============================================================
CREATE TEMP TABLE _piano AS
SELECT pg_temp.piano(format(
    'SELECT v.*, count(*) OVER () FROM anagrafiche.vw_accessi_altri v
      WHERE v.auth_user_id = ANY (%L::int[])
      ORDER BY v.nome_visualizzato, v.auth_user_id LIMIT 2',
    (SELECT array_agg(auth_user_id) FROM _c))) AS p;

SELECT is(
    (SELECT string_agg(n ->> 'Actual Loops', ',')
       FROM _piano, jsonb_path_query(p, 'strict $.** ? (@."Function Name" == "fn_totp_obbligatorio")') n),
    '2',
    '10) l''obbligo del secondo fattore si calcola per le 2 righe della pagina, non per le 6 della lista');

SELECT is(
    (SELECT string_agg(DISTINCT n ->> 'Actual Loops', ',')
       FROM _piano, jsonb_path_query(p, 'strict $.** ? (exists (@."Output"))') n
      WHERE (n -> 'Output')::text LIKE '%fn_veste_utilizzabile(%'),
    '2',
    '11) le vesti si compongono per le 2 righe della pagina, non per le 6 della lista');

SELECT is(
    (SELECT string_agg(c.nome, ',' ORDER BY c.nome)
       FROM anagrafiche.vw_accessi_altri v JOIN _c c ON c.auth_user_id = v.auth_user_id
      WHERE v.secondo_fattore_obbligatorio),
    'multi,u1',
    '12) filtrare sull''obbligo funziona ancora');

-- ⭐ 13-14: il filtro sull'obbligo gira sulle righe della lista. Senza il
--   recinto (20261217-33) il planner lo porta sulla scansione delle credenziali,
--   sotto la categoria e la visibilita': giri = tutte le credenziali. Si
--   confrontano i giri con le righe che la stessa lettura conta, non con un
--   numero: la popolazione della macchina non entra nell'attesa.
CREATE OR REPLACE FUNCTION pg_temp.giri_filtro_obbligo() RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_piano jsonb; v_giri text; v_righe bigint; v_credenziali bigint;
BEGIN
    v_piano := pg_temp.piano(
        'SELECT v.auth_user_id FROM anagrafiche.vw_accessi_altri v WHERE v.secondo_fattore_obbligatorio');
    SELECT string_agg(n ->> 'Actual Loops', ',') INTO v_giri
      FROM jsonb_path_query(v_piano, 'strict $.** ? (@."Function Name" == "fn_totp_obbligatorio")') n;
    SELECT count(*) INTO v_righe FROM anagrafiche.vw_accessi_altri;
    SELECT count(*) INTO v_credenziali FROM script.fn_credenziali();
    -- La prova morde solo se fuori dalla lista c'e' qualcuno: lo garantiscono
    -- l'operatore e i due utenti tecnici della fixture.
    RETURN concat_ws('|', (v_giri = v_righe::text)::text, (v_credenziali > v_righe)::text);
END $$;

SELECT is(
    pg_temp.giri_filtro_obbligo(),
    'true|true',
    '13) il filtro sull''obbligo lo calcola per le righe della lista, non per ogni credenziale');

-- L'operatore dell'azienda B vede le sole vesti di B: la lista e' piu' corta
-- di quella del SUPER_ADMIN, e il filtro resta dentro la sua.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;

SELECT is(
    pg_temp.giri_filtro_obbligo(),
    'true|true',
    '14) per l''operatore di un''azienda, il filtro gira sulle sole righe che vede');

SELECT * FROM finish();
ROLLBACK;
