-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: quale veste OPERATORE si guarda partendo dalla risorsa umana,
--   script.fn_get_auth_user_id_for_risorsa_umana (20261223-52). La domanda e' la
--   stessa di script.fn_veste_di_riferimento, che entra dalla credenziale: l'accesa,
--   altrimenti la spenta piu' recente (data_insert, poi id).
--
-- Il caso in cui l'ordine conta davvero (test 7 e 8): due vesti OPERATORE spente
--   dello stesso soggetto_ruolo, con data_insert e id in ordine opposto. La seconda
--   nasce con un altro operatore (id piu' alto, un'altra credenziale), poi la fixture
--   dbops.fn_pgtap_imposta_veste la sposta sul soggetto_ruolo del primo e ne porta
--   indietro la data di nascita (20261223-60): in una transazione sola now() le
--   farebbe nascere allo stesso istante. Il test 2, di forma, resta: chi cambia
--   l'ordine in una sola delle due funzioni lo fa cadere anche senza questo caso.
--
-- Elenco test (plan 8):
--   La forma
--    1) una sola firma, INVOKER, STABLE, e l'app la esegue
--    2) ⭐ l'ordine e' quello di fn_veste_di_riferimento: stesso ORDER BY
--   Il comportamento
--    3) veste accesa: la credenziale dell'operatore
--    4) ...ed e' la credenziale della veste che fn_veste_di_riferimento sceglie
--    5) veste spenta: la credenziale si legge ancora (nessun filtro su attivo)
--    6) risorsa umana NULL o assente: NULL
--   Due vesti spente
--    7) il caso e' costruito: stesso soggetto_ruolo, spente, la piu' recente ha l'id piu' basso
--    8) ⭐ vince la piu' recente per data_insert, non quella con l'id piu' alto
--
-- ROLLBACK in coda.
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

CREATE TEMP TABLE _t_op AS
SELECT o.auth_user_id, o.identita_id, o.risorsa_umana_id, o.soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_operatore_umano('veste della risorsa umana') o;

-- L'ORDER BY di una funzione BEGIN ATOMIC, dal testo che PostgreSQL ricostruisce:
--   colonne con l'alias della tabella, nessun nome qualificato.
CREATE FUNCTION pg_temp.ordine_di(p_funzione regproc) RETURNS text LANGUAGE sql STABLE
AS $$
    SELECT regexp_replace(
               substring(pg_get_functiondef(p_funzione) FROM 'ORDER BY\s+(.*?)\s+LIMIT'),
               '\s+', ' ', 'g')
$$;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    (SELECT count(*)::text || '/' || bool_and(NOT p.prosecdef)::text || '/'
            || string_agg(p.provolatile::text, '') || '/'
            || bool_and(has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))::text
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname = 'fn_get_auth_user_id_for_risorsa_umana'),
    '1/true/s/true',
    '1) fn_get_auth_user_id_for_risorsa_umana: una firma, INVOKER, STABLE, l''app la esegue');

SELECT is(
    pg_temp.ordine_di('script.fn_get_auth_user_id_for_risorsa_umana'),
    COALESCE(pg_temp.ordine_di('script.fn_veste_di_riferimento'), 'ordine non letto'),
    '2) l''ordine fra le vesti e'' quello di fn_veste_di_riferimento: stesso ORDER BY');

-- ============================================================
-- Il comportamento
-- ============================================================
SELECT is(
    script.fn_get_auth_user_id_for_risorsa_umana((SELECT risorsa_umana_id FROM _t_op)),
    (SELECT auth_user_id FROM _t_op),
    '3) veste accesa: la credenziale dell''operatore');

SELECT is(
    (SELECT idg.auth_user_id
       FROM anagrafiche.identita_digitali idg
      WHERE idg.id = script.fn_veste_di_riferimento(
                         (SELECT auth_user_id FROM _t_op), 'OPERATORE'::config.ruolo_applicativo)),
    script.fn_get_auth_user_id_for_risorsa_umana((SELECT risorsa_umana_id FROM _t_op)),
    '4) e'' la credenziale della veste che fn_veste_di_riferimento sceglie');

SELECT dbops.fn_pgtap_imposta_veste(o.identita_id, jsonb_build_object('attivo', false))
  FROM _t_op o;

SELECT is(
    script.fn_get_auth_user_id_for_risorsa_umana((SELECT risorsa_umana_id FROM _t_op)),
    (SELECT auth_user_id FROM _t_op),
    '5) veste spenta: la credenziale si legge ancora, nessun filtro su attivo');

SELECT is(
    num_nonnulls(script.fn_get_auth_user_id_for_risorsa_umana(NULL),
                 script.fn_get_auth_user_id_for_risorsa_umana(
                     (SELECT max(ru.id) + 1000 FROM anagrafiche.risorse_umane ru))),
    0,
    '6) risorsa umana NULL o assente: NULL');

-- ============================================================
-- Due vesti spente: data di nascita e id in ordine opposto
-- ============================================================
-- La seconda veste nasce dopo (id piu' alto) con un altro operatore, quindi con
-- un'altra credenziale: e' da quella che si riconosce quale veste e' stata scelta.
CREATE TEMP TABLE _t_op2 AS
SELECT o.auth_user_id, o.identita_id
  FROM dbops.fn_pgtap_crea_operatore_umano('veste della risorsa umana, seconda') o;

SELECT dbops.fn_pgtap_imposta_veste(o2.identita_id, jsonb_build_object('attivo', false))
  FROM _t_op2 o2;

-- Spenta, passa sul soggetto_ruolo del primo operatore e nasce un giorno prima.
SELECT dbops.fn_pgtap_imposta_veste(
           o2.identita_id,
           jsonb_build_object('soggetto_ruolo_id', o1.soggetto_ruolo_id,
                              'data_insert', now() - interval '1 day'))
  FROM _t_op o1, _t_op2 o2;

SELECT is(
    (SELECT format('%s/%s/%s/%s',
                   count(*),
                   bool_or(idg.attivo),
                   (array_agg(idg.id ORDER BY idg.data_insert DESC))[1] = min(idg.id),
                   count(DISTINCT idg.auth_user_id))
       FROM anagrafiche.identita_digitali idg
      WHERE idg.soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _t_op)
        AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo),
    '2/f/t/2',
    '7) il caso: due vesti OPERATORE dello stesso soggetto_ruolo, spente, la piu'' recente ha l''id piu'' basso, due credenziali');

SELECT is(
    script.fn_get_auth_user_id_for_risorsa_umana((SELECT risorsa_umana_id FROM _t_op)),
    (SELECT auth_user_id FROM _t_op),
    '8) due vesti spente: vince la piu'' recente per data_insert, non quella con l''id piu'' alto');

SELECT * FROM finish();
ROLLBACK;
