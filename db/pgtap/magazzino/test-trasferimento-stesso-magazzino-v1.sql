-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il TRASFERIMENTO DA UN MAGAZZINO A SE' STESSO esiste solo dove ci sono
--   scaffali. Partenza e arrivo uguali sono lo spostamento fra due ubicazioni:
--   in un magazzino senza ubicazioni il documento non si registrerebbe mai, e
--   non nasce; e le ubicazioni non si spengono sotto un trasferimento aperto
--   da qui a qui.
--   Oggetti: magazzino.trgfn_trasferimenti_guard_stesso_magazzino (e il suo
--   montaggio), magazzino.trgfn_magazzini_guard_usa_ubicazioni,
--   magazzino.fn_aggiungi_trasferimento, magazzino.fn_modifica_magazzino.
--
-- ⭐ I casi si COSTRUISCONO: un'azienda nuova col suo operatore (TUTTO
--   sull'area magazzino), un magazzino per storia. Gira come l'APPLICAZIONE,
--   dai verbi.
--
-- Elenco test (plan 16):
--   la nascita
--    1) S -> S, S senza ubicazioni: E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI,
--       campo magazzino_id_to
--    2) ...la frase nomina il magazzino
--    3) S -> D, due magazzini senza ubicazioni: nasce
--    4) C -> C, C con le ubicazioni: nasce
--   le ubicazioni di C, con C -> C aperto
--    5) in bozza: E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI, campo usa_ubicazioni
--    6) ...la frase nomina il magazzino e il trasferimento
--    7) confermato: lo stesso
--    8) riaperto e annullato: si spengono
--    9) ...e C -> C non nasce piu'
--   10) e si riaccendono: nessun trasferimento le ferma
--   il resto non conta
--   11) E -> D aperto (due magazzini): le ubicazioni di E si spengono
--   12) S -> D aperto: le ubicazioni di S si accendono
--   il montaggio
--   13) il trigger su trasferimenti: BEFORE INSERT OR UPDATE OF i due magazzini, a10
--   14) la funzione: SECURITY DEFINER, search_path bloccato
--   15) parla dopo il guard dell'emittente (stesso_emittente < stesso_magazzino)
--   16) PUBLIC non la esegue
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
DO $liv$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _az), 'magazzino', 'TUTTO');
END $liv$;

CREATE TEMP TABLE _fix (s bigint, d bigint, c bigint, e bigint);
INSERT INTO _fix
SELECT dbops.fn_pgtap_crea_magazzino('PGT-TSM-S', false), dbops.fn_pgtap_crea_magazzino('PGT-TSM-D', false),
       dbops.fn_pgtap_crea_magazzino('PGT-TSM-C', true),  dbops.fn_pgtap_crea_magazzino('PGT-TSM-E', true);

-- L'esito di un'istruzione: NULL se passa (e resta fatta), altrimenti
-- «codice:campo» dai due canali strutturati dell'errore (CONSTRAINT e COLUMN).
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_cod text; v_col text;
BEGIN
    EXECUTE p_sql;
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME, v_col = COLUMN_NAME;
    RETURN COALESCE(NULLIF(v_cod, ''), SQLSTATE) || ':' || COALESCE(NULLIF(v_col, ''), '-');
END $$;
CREATE FUNCTION pg_temp.nasce(p_da bigint, p_a bigint) RETURNS text LANGUAGE sql AS $$
    SELECT pg_temp.esito(format('SELECT magazzino.fn_aggiungi_trasferimento(%s, %s)', p_da, p_a)) $$;
CREATE FUNCTION pg_temp.grana(p_mag bigint, p_usa boolean) RETURNS text LANGUAGE sql AS $$
    SELECT pg_temp.esito(format('SELECT magazzino.fn_modifica_magazzino(%s, %L::jsonb)', p_mag,
                                jsonb_build_object('usa_ubicazioni', p_usa))) $$;
CREATE FUNCTION pg_temp.stato(p_id bigint, p_stato text) RETURNS void LANGUAGE sql AS $$
    SELECT magazzino.fn_cambia_stato_documento_interno('TRASFERIMENTO', p_id, p_stato) $$;

-- ============================================================
-- 1-4 La nascita
-- ============================================================
SELECT is(pg_temp.nasce(s, s), 'E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI:magazzino_id_to',
          '1) da S a S, senza ubicazioni: non nasce, e il campo e'' l''arrivo') FROM _fix;
SELECT throws_like(format('SELECT magazzino.fn_aggiungi_trasferimento(%s, %s)', s, s),
          '%Il magazzino PGT-TSM-S non usa le ubicazioni: un trasferimento da lì a lì non sposterebbe niente.%',
          '2) la frase nomina il magazzino') FROM _fix;

CREATE TEMP TABLE _t (sd bigint, cc bigint, ed bigint);
INSERT INTO _t
SELECT magazzino.fn_aggiungi_trasferimento(s, d), magazzino.fn_aggiungi_trasferimento(c, c),
       magazzino.fn_aggiungi_trasferimento(e, d)
  FROM _fix;
SELECT ok((SELECT sd IS NOT NULL FROM _t), '3) da S a D, due magazzini senza ubicazioni: nasce');
SELECT ok((SELECT cc IS NOT NULL FROM _t), '4) da C a C, con le ubicazioni: nasce');

-- ============================================================
-- 5-10 Le ubicazioni di C, con C -> C aperto
-- ============================================================
SELECT is(pg_temp.grana(c, false), 'E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI:usa_ubicazioni',
          '5) in bozza: le ubicazioni non si spengono, e il campo e'' usa_ubicazioni') FROM _fix;
SELECT throws_like(format('SELECT magazzino.fn_modifica_magazzino(%s, ''{"usa_ubicazioni": false}''::jsonb)', c),
          format('%%Nel magazzino PGT-TSM-C è ancora aperto il trasferimento del %s fra i suoi scaffali%%',
                 to_char((SELECT t.data FROM magazzino.trasferimenti t WHERE t.id = (SELECT cc FROM _t)), 'DD/MM/YYYY')),
          '6) la frase nomina il magazzino e il trasferimento') FROM _fix;

DO $s$ BEGIN PERFORM pg_temp.stato((SELECT cc FROM _t), 'CONFIRM'); END $s$;
SELECT is(pg_temp.grana(c, false), 'E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI:usa_ubicazioni',
          '7) confermato: lo stesso') FROM _fix;

DO $s$ BEGIN
    PERFORM pg_temp.stato((SELECT cc FROM _t), 'DRAFT');
    PERFORM pg_temp.stato((SELECT cc FROM _t), 'CANCEL');
END $s$;
SELECT is(pg_temp.grana(c, false), NULL, '8) riaperto e annullato: le ubicazioni si spengono') FROM _fix;
SELECT is(pg_temp.nasce(c, c), 'E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI:magazzino_id_to',
          '9) ...e da C a C non nasce piu''') FROM _fix;
SELECT is(pg_temp.grana(c, true), NULL, '10) e si riaccendono') FROM _fix;

-- ============================================================
-- 11-12 Il resto non conta
-- ============================================================
SELECT is(pg_temp.grana(e, false), NULL,
          '11) un trasferimento aperto verso un altro magazzino non ferma lo spegnimento') FROM _fix;
SELECT is(pg_temp.grana(s, true), NULL,
          '12) le ubicazioni si accendono anche con un trasferimento aperto') FROM _fix;

-- ============================================================
-- 13-16 Il montaggio
-- ============================================================
SELECT is(
    (SELECT string_agg(t.tgname || ' ' || substring(pg_get_triggerdef(t.oid) FROM 'BEFORE [A-Z ,_a-z]+ ON'), ',')
       FROM pg_trigger t
      WHERE t.tgrelid = 'magazzino.trasferimenti'::regclass
        AND t.tgfoid = 'magazzino.trgfn_trasferimenti_guard_stesso_magazzino()'::regprocedure),
    'trg_trasferimenti_a10_guard_stesso_magazzino_ins_upd BEFORE INSERT OR UPDATE OF magazzino_id_from, magazzino_id_to ON',
    '13) montato una volta, in a10, all''INSERT e al cambio dei due magazzini');
SELECT is(
    (SELECT (p.prosecdef, p.proconfig)::text FROM pg_proc p
      WHERE p.oid = 'magazzino.trgfn_trasferimenti_guard_stesso_magazzino()'::regprocedure),
    '(t,"{""search_path=pg_catalog, public, pg_temp""}")',
    '14) SECURITY DEFINER col search_path bloccato: legge il magazzino senza la RLS di chi scrive');
SELECT ok(
    (SELECT e.tgname COLLATE "C" < m.tgname COLLATE "C"
       FROM pg_trigger e, pg_trigger m
      WHERE e.tgrelid = 'magazzino.trasferimenti'::regclass
        AND e.tgfoid = 'magazzino.trgfn_trasferimenti_guard_stesso_emittente()'::regprocedure
        AND m.tgrelid = e.tgrelid
        AND m.tgfoid = 'magazzino.trgfn_trasferimenti_guard_stesso_magazzino()'::regprocedure),
    '15) parla dopo il guard dell''emittente: un magazzino di un''altra azienda e'' detto per primo');
SELECT ok(NOT EXISTS (SELECT 1
                        FROM pg_proc p, aclexplode(p.proacl) a
                       WHERE p.oid = 'magazzino.trgfn_trasferimenti_guard_stesso_magazzino()'::regprocedure
                         AND a.grantee = 0 AND a.privilege_type = 'EXECUTE'),
          '16) PUBLIC non esegue una funzione SECURITY DEFINER');

SELECT * FROM finish();
ROLLBACK;
