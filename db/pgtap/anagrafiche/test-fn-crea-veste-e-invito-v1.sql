-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La nascita della veste esterna, in due pezzi:
--   anagrafiche.fn_crea_veste    la madre, senza permesso e riservata (20261203-48, -52)
--   anagrafiche.fn_invita_veste  il verbo dell'invito, col guard per azienda: la
--                                firma con l'email, la sola (20261210-13)
--   Brief: brief-db-accessi-area-clienti §5.12 E-3, §5.11.1 A1, §5.13 (lotto D);
--   §5.14 (l'azienda dell'invito ha la sua porta principale, D-PO-3).
--   Prende il posto di anagrafiche/test-fn-crea-veste-portale-v1, ritirato con
--   anagrafiche.fn_crea_veste_portale (20261203-51).
--
-- ⭐ Il caso si COSTRUISCE: un cliente col suo conto dal builder (sull'azienda
--   del contesto), un fornitore, un ruolo cliente SENZA conto, un'altra
--   azienda; operatori umani dal builder (persone: la natura della credenziale
--   ammette le vesti esterne). L'operatore dell'invito ha il livello TUTTO su
--   anagrafiche e lavora sull'azienda del cliente.
-- ⚠️ Gira come l'applicazione, che la madre NON la esegue: la madre si prova
--   attraverso la fixture dbops.fn_pgtap_crea_veste, che la chiama e basta
--   (la veste CLIENTE senza azienda prende quella del conto del ruolo). I guard
--   della tabella hanno i loro pgTAP: qui si prova che la madre li attraversa.
--
-- Elenco test (plan 15):
--   La forma
--    1) la madre e' INVOKER, e non e' eseguibile dall'app ne' da PUBLIC
--    2) il verbo dell'invito ha una firma sola, e' SECURITY DEFINER col
--       search_path fissato, ed e' eseguibile dall'app
--    3) anagrafiche.fn_crea_veste_portale non c'e' piu'
--   La madre
--    4) una veste CLIENTE spenta sul ruolo cliente, con l'azienda del suo conto
--    5) una veste FORNITORE_PORTALE accesa sul ruolo fornitore, senza azienda
--    6) la veste OPERATORE: E_SCRIPT_CHIAMATA_NON_VALIDA (ha le sue madri)
--    7) attivo NULL: E_SCRIPT_CHIAMATA_NON_VALIDA (nessun default)
--    8) la veste CLIENTE su un ruolo fornitore: la rifiuta il guard di coerenza
--    9) il fornitore con un'azienda: E_VESTE_AZIENDA_INCOERENTE
--   Il verbo dell'invito
--   10) l'operatore col livello TUTTO e l'azienda nel perimetro invita: la
--       veste nasce spenta, CLIENTE, sull'azienda data
--   11) ⛔ un'azienda fuori dal suo perimetro: E_SCOPE_EMITTENTE
--   12) ⛔ un operatore senza il livello: E_PERMESSO_NEGATO
--   13) ⛔ senza utente in sessione: E_PERMESSO_NEGATO (fail-closed)
--   14) ⛔ un ruolo cliente senza conto con l'azienda: E_VESTE_AZIENDA_SENZA_CONTO
--       (il guard differito, con i vincoli IMMEDIATE)
--   Le copie
--   15) la madre scrive con script.fn_scrivi_riga_da_jsonb, e nessun'altra
--       funzione DB scrive a mano una veste esterna
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(15);

CREATE OR REPLACE FUNCTION pg_temp.corpo(p regprocedure) RETURNS text
LANGUAGE sql AS $$
    SELECT regexp_replace(p2.prosrc, '--[^\n]*', '', 'g') FROM pg_proc p2 WHERE p2.oid = p
$$;

-- ⚠️ format('%s') scrive un booleano t/f, non true/false.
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

-- Un'email nuova a ogni chiamata: la credenziale la crea il verbo.
CREATE OR REPLACE FUNCTION pg_temp.email() RETURNS text
LANGUAGE sql VOLATILE AS $$
    SELECT 'veste.invitata.' || replace(gen_random_uuid()::text, '-', '') || '@example.com'
$$;

-- ============================================================
-- Fixture
-- ============================================================
-- Il cliente col suo conto (sull'azienda del contesto), un fornitore, un ruolo
-- cliente senza conto.
CREATE TEMP TABLE t_m AS
SELECT (SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('veste e invito') c)              AS sr_cl,
       dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('Veste fornitore pgTAP'), 'FO')  AS sr_fo,
       NULL::bigint AS sr_senza;
-- Il ruolo senza conto lo costruisce un SUPER_ADMIN: a un operatore il builder darebbe il conto,
--   perche' senza non ne vedrebbe gli indirizzi (rev 2026-12-26, 20261226-20).
DO $nudo$
DECLARE
    v_prima jsonb := dbops.fn_pgtap_entra_come_super_admin('veste-senza-conto');
    v_az    text  := current_setting('app.current_emittente_id', true);
BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    UPDATE t_m SET sr_senza = dbops.fn_pgtap_crea_soggetto_ruolo(
                                  dbops.fn_pgtap_crea_soggetto_pg('Veste senza conto pgTAP'), 'CL');
    PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);
    PERFORM set_config('app.current_emittente_id', COALESCE(v_az, ''), true);
END
$nudo$;
SET CONSTRAINTS ALL IMMEDIATE;

-- L'azienda del conto del cliente, e un'altra azienda.
CREATE TEMP TABLE t_az AS
SELECT script.fn_get_ba_emittente_sr_id_installazione(ba.id) AS sr_id,
       (SELECT ef.id FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.soggetto_ruolo_id = script.fn_get_ba_emittente_sr_id_installazione(ba.id)) AS ef_id,
       (SELECT e.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_emittente('INVB') e) AS altra_sr_id
  FROM anagrafiche.billing_account ba
 WHERE ba.soggetto_ruolo_id = (SELECT sr_cl FROM t_m);

-- L'invito di una veste CLIENTE vuole la porta principale dell'azienda
--   (20261204-31): la fixture la apre. Il caso senza porta sta in
--   anagrafiche/test-porte-url-principale-v1.
SELECT dbops.fn_pgtap_crea_porta((SELECT sr_id FROM t_az));

-- Le persone invitate, e gli operatori: _ana col livello TUTTO sull'azienda del
-- cliente, _op senza livello.
CREATE TEMP TABLE t_u AS
SELECT (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste invitata 1', false) o) AS au1,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste invitata 2', false) o) AS au2,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste invitante', false) o)   AS ana,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste senza livello', false) o) AS op;
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT ana FROM t_u), 'anagrafiche', 'TUTTO');
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT ana FROM t_u), (SELECT ef_id FROM t_az));
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT op FROM t_u), (SELECT ef_id FROM t_az));

-- Le due vesti dalla madre, attraverso la fixture.
CREATE TEMP TABLE t_v AS
SELECT dbops.fn_pgtap_crea_veste(u.au1, m.sr_cl, 'CLIENTE', NULL, false)           AS v_cl,
       dbops.fn_pgtap_crea_veste(u.au2, m.sr_fo, 'FORNITORE_PORTALE', NULL, true)  AS v_fo
  FROM t_m m, t_u u;

-- ============================================================
-- 1-3 La forma
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s', p.prosecdef,
                   has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                   has_function_privilege('public', p.oid, 'EXECUTE'))
       FROM pg_proc p
      WHERE p.oid = 'anagrafiche.fn_crea_veste(integer, bigint, config.ruolo_applicativo, bigint, boolean)'::regprocedure),
    'f|f|f',
    '1. la madre e'' INVOKER, e non la eseguono ne'' l''app ne'' PUBLIC');

SELECT is(
    (SELECT string_agg(format('%s|%s|%s', p.prosecdef, p.proconfig IS NOT NULL,
                              has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')), ' ')
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'anagrafiche' AND p.proname = 'fn_invita_veste'),
    't|t|t',
    '2. il verbo dell''invito ha una firma sola, e'' SECURITY DEFINER col search_path fissato, ed e'' dell''app');

SELECT hasnt_function('anagrafiche', 'fn_crea_veste_portale',
    '3. anagrafiche.fn_crea_veste_portale non c''e'' piu'': la madre e il verbo dell''invito');

-- ============================================================
-- 4-9 La madre
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s', i.ruolo_applicativo, i.attivo, i.emittente_soggetto_ruolo_id = a.sr_id)
       FROM t_v v JOIN anagrafiche.identita_digitali i ON i.id = v.v_cl, t_az a),
    'CLIENTE|f|t',
    '4. una veste CLIENTE spenta sul ruolo cliente, con l''azienda del suo conto');

SELECT is(
    (SELECT format('%s|%s|%s', i.ruolo_applicativo, i.attivo, i.emittente_soggetto_ruolo_id IS NULL)
       FROM t_v v JOIN anagrafiche.identita_digitali i ON i.id = v.v_fo),
    'FORNITORE_PORTALE|t|t',
    '5. una veste FORNITORE_PORTALE accesa sul ruolo fornitore, senza azienda');

SELECT is(
    pg_temp.codice(format('SELECT dbops.fn_pgtap_crea_veste(%s, %s, ''OPERATORE'', NULL, true)',
                          (SELECT au2 FROM t_u), (SELECT sr_cl FROM t_m))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '6. la veste OPERATORE: E_SCRIPT_CHIAMATA_NON_VALIDA (ha le sue madri)');

SELECT is(
    pg_temp.codice(format('SELECT dbops.fn_pgtap_crea_veste(%s, %s, ''FORNITORE_PORTALE'', NULL, NULL)',
                          (SELECT au2 FROM t_u), (SELECT sr_fo FROM t_m))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '7. attivo NULL: E_SCRIPT_CHIAMATA_NON_VALIDA (nessun default)');

SELECT isnt(
    pg_temp.codice(format('SELECT dbops.fn_pgtap_crea_veste(%s, %s, ''CLIENTE'', %s, false)',
                          (SELECT au2 FROM t_u), (SELECT sr_fo FROM t_m), (SELECT sr_id FROM t_az))),
    'ok',
    '8. la veste CLIENTE su un ruolo fornitore: la rifiuta il guard di coerenza');

SELECT is(
    pg_temp.codice(format('SELECT dbops.fn_pgtap_crea_veste(%s, %s, ''FORNITORE_PORTALE'', %s, false)',
                          (SELECT au1 FROM t_u), (SELECT sr_fo FROM t_m), (SELECT sr_id FROM t_az))),
    'E_VESTE_AZIENDA_INCOERENTE',
    '9. il fornitore con un''azienda: E_VESTE_AZIENDA_INCOERENTE');

-- ============================================================
-- 10-14 Il verbo dell'invito
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT ana FROM t_u)); END $ctx$;

CREATE TEMP TABLE t_invito AS
SELECT i.identita_id AS id
  FROM anagrafiche.fn_invita_veste(pg_temp.email(), (SELECT sr_cl FROM t_m), 'CLIENTE',
                                   (SELECT sr_id FROM t_az), NULL, 'Nome', 'Cognome') i;
SELECT is(
    (SELECT format('%s|%s|%s', i.ruolo_applicativo, i.attivo, i.emittente_soggetto_ruolo_id = a.sr_id)
       FROM t_invito v JOIN anagrafiche.identita_digitali i ON i.id = v.id, t_az a),
    'CLIENTE|f|t',
    '10. col livello TUTTO e l''azienda nel perimetro l''invito crea la veste: spenta, CLIENTE, sull''azienda data');

SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_invita_veste(%L, %s, ''CLIENTE'', %s, NULL, ''Nome'', ''Cognome'')',
                          pg_temp.email(), (SELECT sr_cl FROM t_m), (SELECT altra_sr_id FROM t_az))),
    'E_SCOPE_EMITTENTE',
    '11. un''azienda fuori dal perimetro di chi invita: E_SCOPE_EMITTENTE');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT op FROM t_u)); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_invita_veste(%L, %s, ''CLIENTE'', %s, NULL, ''Nome'', ''Cognome'')',
                          pg_temp.email(), (SELECT sr_cl FROM t_m), (SELECT sr_id FROM t_az))),
    'E_PERMESSO_NEGATO',
    '12. un operatore senza il livello sul cliente: E_PERMESSO_NEGATO');

SELECT set_config('app.current_user_id', '', true);
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_invita_veste(%L, %s, ''CLIENTE'', %s, NULL, ''Nome'', ''Cognome'')',
                          pg_temp.email(), (SELECT sr_cl FROM t_m), (SELECT sr_id FROM t_az))),
    'E_PERMESSO_NEGATO',
    '13. senza utente in sessione non si invita (fail-closed)');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT ana FROM t_u)); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_invita_veste(%L, %s, ''CLIENTE'', %s, NULL, ''Nome'', ''Cognome'')',
                          pg_temp.email(), (SELECT sr_senza FROM t_m), (SELECT sr_id FROM t_az))),
    'E_VESTE_AZIENDA_SENZA_CONTO',
    '14. un ruolo cliente senza conto con l''azienda: E_VESTE_AZIENDA_SENZA_CONTO');

-- ============================================================
-- 15 Le copie
-- ============================================================
SELECT is(
    (SELECT (pg_temp.corpo('anagrafiche.fn_crea_veste(integer, bigint, config.ruolo_applicativo, bigint, boolean)'::regprocedure)
                ~ 'script\.fn_scrivi_riga_da_jsonb\(')::text
            || '|' || coalesce(
               (SELECT string_agg(p.oid::regprocedure::text, ', ')
                  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                 WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
                   AND p.prokind = 'f'
                   AND pg_temp.corpo(p.oid::regprocedure) ~* 'INSERT\s+INTO\s+anagrafiche\.identita_digitali'
                   AND pg_temp.corpo(p.oid::regprocedure) ~ '''(CLIENTE|FORNITORE_PORTALE)'''), 'nessuna')),
    'true|nessuna',
    '15. la madre scrive con script.fn_scrivi_riga_da_jsonb, e nessun''altra funzione scrive a mano una veste esterna');

SELECT * FROM finish();

ROLLBACK;
