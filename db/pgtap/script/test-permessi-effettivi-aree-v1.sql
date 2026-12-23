-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture fabbrica due aree funzionali (una accesa e una
--   spenta) e scrive a mano gli override d'area: config.aree_funzionali e le tabelle
--   che danno l'accesso sono in sola lettura per l'app, e le scrivono solo i verbi
--   del SUPER_ADMIN. I soggetti del test sono funzioni di lettura delle tabelle di
--   config, che non hanno RLS: il ruolo di connessione non cambia cio' che misurano.
-- pgTAP test per Zero ERP
--
-- Test: la sede unica della catena d'area, script.fn_get_permessi_effettivi_aree
--   (20261223-41), e i suoi tre lettori: script.fn_resolve_livello_area (-42),
--   script.fn_get_user_permissions_map (-43), script.fn_get_permessi_riepilogo_aree
--   (-44).
--
-- ⭐ Ogni caso si COSTRUISCE: due aree di fixture che nessun profilo copre (una
--   accesa, una spenta), quattro operatori umani fabbricati, livelli dati con
--   override. Sulle aree di fixture l'ereditato e' assente per costruzione: il passo
--   «ereditato dal profilo» lo prova script/test-fn-get-permessi-ereditati-v1, che
--   confronta resolver e mappa col building block dell'ereditato su profili costruiti;
--   qui il test 13 chiede che la colonna livello_ereditato sia quella del building
--   block, area per area, qualunque profilo l'operatore abbia.
--
-- Elenco test (plan 16):
--   La forma
--    1) una sola firma, INVOKER, STABLE, e l'app la esegue
--    2) ⭐ sede unica: resolver, mappa e riepilogo la leggono e non toccano gli override
--   La catena, area accesa
--    3) override valido: livello = override, scelto
--    4) nessun override e nessun profilo: BLOCCATO, non scelto
--    5) override scaduto: non vale, BLOCCATO, non scelto
--    6) override BLOCCATO: BLOCCATO, ma scelto
--    7) super admin: TUTTO, e l'override scritto resta leggibile
--    8) veste OPERATORE spenta: BLOCCATO, e l'override scritto resta leggibile
--   Il catalogo
--    9) area spenta: accesa = false, BLOCCATO anche al super admin
--   10) area fuori catalogo, chiesta per nome: una riga, area_id NULL, BLOCCATO
--   11) senza area: una riga per ogni area del catalogo, accese e spente
--   Il gate di contesto
--   12) veste di sessione diversa da OPERATORE: BLOCCATO a tutti, super admin compreso
--   I lettori
--   13) livello_ereditato e profilo = fn_get_permessi_ereditati_aree, area per area
--   14) fn_resolve_livello_area = la colonna livello, per ogni (operatore, area);
--       area NULL = BLOCCATO
--   15) fn_get_user_permissions_map = le righe accese, e l'area spenta non c'e'
--   16) fn_get_permessi_riepilogo_aree = la colonna livello sulle aree accese
--
-- ROLLBACK in coda.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- ============================================================
-- Fixture — due aree che nessun profilo copre, quattro operatori
-- ============================================================
INSERT INTO config.aree_funzionali (codice, codice_interno, descrizione, schema_db, attivo)
VALUES ('pgtap_ea_accesa', 'PGTAP_EA_ACCESA', 'Fixture pgTAP aree effettive, accesa', 'pgtap_ea_accesa', true);

-- Operatori: A (override valido), B (niente), C (override scaduto), D (override
--   BLOCCATO), S (super admin), V (veste spenta dopo la fixture).
CREATE TEMP TABLE _t_op (sigla text, auth_user_id integer, identita_id bigint);
INSERT INTO _t_op SELECT 'A', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive A') o;
INSERT INTO _t_op SELECT 'B', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive B') o;
INSERT INTO _t_op SELECT 'C', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive C') o;
INSERT INTO _t_op SELECT 'D', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive D') o;
INSERT INTO _t_op SELECT 'S', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive S', p_super_admin := true) o;
INSERT INTO _t_op SELECT 'V', o.auth_user_id, o.identita_id FROM dbops.fn_pgtap_crea_operatore_umano('aree effettive V') o;

CREATE FUNCTION pg_temp.op(p_sigla text) RETURNS integer LANGUAGE sql STABLE
AS $$ SELECT auth_user_id FROM _t_op WHERE sigla = p_sigla $$;

-- Un override d'area, con la sua finestra.
CREATE FUNCTION pg_temp.area(p_user integer, p_schema text, p_livello text,
                             p_dal date DEFAULT script.fn_data_operativa(), p_al date DEFAULT NULL)
RETURNS void LANGUAGE sql
AS $$
    INSERT INTO config.user_override_aree (auth_user_id, area_id, livello, motivo, valido_dal, valido_al)
    SELECT p_user, af.id, p_livello::config.livello_accesso, 'Fixture pgTAP', p_dal, p_al
      FROM config.aree_funzionali af WHERE af.schema_db = p_schema
$$;

-- La riga della sede per un'area: «accesa/override/livello/scelto».
CREATE FUNCTION pg_temp.riga(p_user integer, p_schema text) RETURNS text LANGUAGE sql STABLE
AS $$
    SELECT string_agg(e.accesa::text || '/' || COALESCE(e.livello_override::text, '-') || '/'
                      || e.livello::text || '/' || e.scelto::text, ' ; ')
      FROM script.fn_get_permessi_effettivi_aree(p_user, p_schema) e
$$;

SELECT pg_temp.area(pg_temp.op('A'), 'pgtap_ea_accesa', 'LETTURA');
SELECT pg_temp.area(pg_temp.op('C'), 'pgtap_ea_accesa', 'TUTTO',
                    script.fn_data_operativa() - 10, script.fn_data_operativa() - 5);
SELECT pg_temp.area(pg_temp.op('D'), 'pgtap_ea_accesa', 'BLOCCATO');
SELECT pg_temp.area(pg_temp.op(s), 'pgtap_ea_accesa', 'BLOCCATO') FROM unnest(ARRAY['S', 'V']) s;

UPDATE anagrafiche.identita_digitali SET attivo = false
 WHERE id = (SELECT identita_id FROM _t_op WHERE sigla = 'V');

-- L'area spenta nasce spenta col suo override: i trigger che lo vietano sono
--   differiti, e il caso vive dentro la transazione. Cosi' si prova la regola dei
--   permessi, non loro.
SET CONSTRAINTS ALL DEFERRED;

INSERT INTO config.aree_funzionali (codice, codice_interno, descrizione, schema_db, attivo)
VALUES ('pgtap_ea_spenta', 'PGTAP_EA_SPENTA', 'Fixture pgTAP aree effettive, spenta', 'pgtap_ea_spenta', false);

SELECT pg_temp.area(pg_temp.op('A'), 'pgtap_ea_spenta', 'TUTTO');

-- ============================================================
-- 1-2 La forma
-- ============================================================
SELECT is(
    (SELECT count(*)::text || '/' || bool_and(NOT p.prosecdef)::text || '/' || min(p.provolatile::text)
            || '/' || bool_and(has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))::text
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname = 'fn_get_permessi_effettivi_aree'),
    '1/true/s/true',
    '1) fn_get_permessi_effettivi_aree: una sola firma, INVOKER, STABLE, e l''app la esegue');

-- Commenti tolti, nome seguito da parentesi: i tre lettori sono plpgsql, il loro
--   testo resta come e' stato scritto.
SELECT is(
    (SELECT COALESCE(string_agg(p.proname, ',' ORDER BY p.proname)
                       FILTER (WHERE NOT (s ~ 'script\.fn_get_permessi_effettivi_aree\s*\('
                                          AND s !~ 'user_override_aree\s'
                                          AND s !~ 'fn_get_permessi_ereditati_aree')), 'nessuna')
            || '/' || count(*)::text
       FROM pg_proc p
      CROSS JOIN LATERAL (SELECT regexp_replace(p.prosrc, '--[^\n]*', '', 'g') AS s) t
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname IN ('fn_resolve_livello_area', 'fn_get_user_permissions_map',
                          'fn_get_permessi_riepilogo_aree')),
    'nessuna/3',
    '2) sede unica: resolver, mappa e riepilogo leggono la sede e non rileggono override ne'' ereditato');

-- ============================================================
-- 3-8 La catena, sull'area accesa
-- ============================================================
SELECT is(pg_temp.riga(pg_temp.op('A'), 'pgtap_ea_accesa'), 'true/LETTURA/LETTURA/true',
    '3) override valido: il livello e'' quello dell''override, ed e'' una scelta');

SELECT is(pg_temp.riga(pg_temp.op('B'), 'pgtap_ea_accesa'), 'true/-/BLOCCATO/false',
    '4) nessun override e nessun profilo: BLOCCATO di default, non scelto');

SELECT is(pg_temp.riga(pg_temp.op('C'), 'pgtap_ea_accesa'), 'true/-/BLOCCATO/false',
    '5) override scaduto: non vale, BLOCCATO di default, non scelto');

SELECT is(pg_temp.riga(pg_temp.op('D'), 'pgtap_ea_accesa'), 'true/BLOCCATO/BLOCCATO/true',
    '6) override BLOCCATO: BLOCCATO, ma e'' una scelta');

SELECT is(pg_temp.riga(pg_temp.op('S'), 'pgtap_ea_accesa'), 'true/BLOCCATO/TUTTO/true',
    '7) super admin: TUTTO, e l''override scritto resta leggibile');

SELECT is(pg_temp.riga(pg_temp.op('V'), 'pgtap_ea_accesa'), 'true/BLOCCATO/BLOCCATO/true',
    '8) veste OPERATORE spenta: BLOCCATO, e l''override scritto resta leggibile');

-- ============================================================
-- 9-11 Il catalogo
-- ============================================================
SELECT is(
    pg_temp.riga(pg_temp.op('A'), 'pgtap_ea_spenta') || ' | ' || pg_temp.riga(pg_temp.op('S'), 'pgtap_ea_spenta'),
    'false/TUTTO/BLOCCATO/true | false/-/BLOCCATO/false',
    '9) area spenta: accesa = false e BLOCCATO, all''operatore con l''override TUTTO e al super admin');

SELECT is(
    (SELECT count(*)::text || '/' || bool_and(e.area_id IS NULL)::text || '/' || min(e.area_schema_db)
            || '/' || bool_and(NOT e.accesa)::text || '/' || min(e.livello::text) || '/' || bool_and(NOT e.scelto)::text
       FROM script.fn_get_permessi_effettivi_aree(pg_temp.op('S'), 'pgtap_ea_non_esiste') e),
    '1/true/pgtap_ea_non_esiste/true/BLOCCATO/true',
    '10) area fuori catalogo chiesta per nome: una riga senza area_id, BLOCCATO anche al super admin');

SELECT is(
    (SELECT count(*)::text || '/' || count(*) FILTER (WHERE e.accesa)::text
       FROM script.fn_get_permessi_effettivi_aree(pg_temp.op('A')) e),
    (SELECT count(*)::text || '/' || count(*) FILTER (WHERE af.attivo)::text
       FROM config.aree_funzionali af),
    '11) senza area: una riga per ogni area del catalogo, e accesa dice quali sono accese');

-- ============================================================
-- 13-16 I lettori (prima del gate, che chiude tutto)
-- ============================================================
SELECT is(
    (SELECT count(*)::integer
       FROM _t_op o
      CROSS JOIN LATERAL script.fn_get_permessi_effettivi_aree(o.auth_user_id) x
       LEFT JOIN LATERAL (SELECT e.* FROM script.fn_get_permessi_ereditati_aree(o.auth_user_id) e
                           WHERE e.area_id = x.area_id) e ON true
      WHERE (x.livello_ereditato, x.profilo_accesso_id, x.profilo_tipo, x.profilo_descrizione)
            IS DISTINCT FROM (e.livello, e.profilo_accesso_id, e.profilo_tipo, e.profilo_descrizione)),
    0,
    '13) livello_ereditato e profilo: quelli di fn_get_permessi_ereditati_aree, per ogni operatore e area');

SELECT is(
    (SELECT count(*)::text
       FROM _t_op o
      CROSS JOIN LATERAL script.fn_get_permessi_effettivi_aree(o.auth_user_id) x
      WHERE script.fn_resolve_livello_area(o.auth_user_id, x.area_schema_db) IS DISTINCT FROM x.livello)
    || '/' || script.fn_resolve_livello_area(pg_temp.op('S'), NULL)::text
    || '/' || script.fn_resolve_livello_area(pg_temp.op('A'), 'pgtap_ea_accesa')::text
    || '/' || script.fn_resolve_livello_area(pg_temp.op('S'), 'pgtap_ea_non_esiste')::text,
    '0/BLOCCATO/LETTURA/BLOCCATO',
    '14) fn_resolve_livello_area: la colonna livello per ogni (operatore, area); area NULL e fuori catalogo BLOCCATO');

SELECT is(
    (SELECT count(*)::text
       FROM _t_op o
      WHERE script.fn_get_user_permissions_map(o.auth_user_id)
            IS DISTINCT FROM (SELECT COALESCE(jsonb_object_agg(x.area_schema_db, x.livello::text), '{}'::jsonb)
                                FROM script.fn_get_permessi_effettivi_aree(o.auth_user_id) x
                               WHERE x.accesa))
    || '/' || (script.fn_get_user_permissions_map(pg_temp.op('A')) ->> 'pgtap_ea_accesa')
    || '/' || (script.fn_get_user_permissions_map(pg_temp.op('A')) ? 'pgtap_ea_spenta')::text
    || '/' || (script.fn_get_user_permissions_map(pg_temp.op('S')) ->> 'pgtap_ea_accesa'),
    '0/LETTURA/false/TUTTO',
    '15) fn_get_user_permissions_map: le righe accese della sede; l''area spenta non c''e''');

SELECT is(
    (SELECT count(*)::text || '/' || count(*) FILTER (WHERE r.livello IS DISTINCT FROM x.livello)::text
       FROM script.fn_get_permessi_riepilogo_aree((SELECT array_agg(o.auth_user_id) FROM _t_op o)) r
       JOIN LATERAL script.fn_get_permessi_effettivi_aree(r.auth_user_id) x ON x.area_id = r.area_id),
    (SELECT (6 * count(*))::text || '/0' FROM config.aree_funzionali WHERE attivo),
    '16) fn_get_permessi_riepilogo_aree: una riga per (operatore, area accesa), col livello della sede');

-- ============================================================
-- 12 Il gate di contesto (per ultimo: chiude la sessione di fixture)
-- ============================================================
SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);

SELECT is(
    pg_temp.riga(pg_temp.op('A'), 'pgtap_ea_accesa') || ' | ' || pg_temp.riga(pg_temp.op('S'), 'pgtap_ea_accesa'),
    'true/LETTURA/BLOCCATO/true | true/BLOCCATO/BLOCCATO/true',
    '12) veste di sessione diversa da OPERATORE: BLOCCATO a tutti, super admin compreso; i dati scritti restano');

SELECT * FROM finish();
ROLLBACK;
