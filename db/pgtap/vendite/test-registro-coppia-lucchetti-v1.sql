-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i due guard della coppia del registro si mettono in fila, e leggono il
--       registro dopo averlo bloccato
--
-- Elenco test (plan 6):
--   1) il guard del collegamento legge emittente e utility del registro FOR SHARE
--   2) ... prima di prendere il lucchetto dell'emittente, e quello prima di cercare l'occupante
--   3) il guard del registro prende il lucchetto del nuovo emittente prima di cercare l'occupante
--   4) nessuno dei due corpi scrive una chiave a mano: sta in vendite.fn_chiave_lucchetto_coppia_registro
--   5) la chiave distingue gli emittenti, e senza emittente e' NULL
--   6) i collegamenti che nascono tengono il lucchetto del loro emittente
--
-- Scopo:
--   la stessa regola («una coppia, un registro») si rompe da due lati: un
--   collegamento che nasce e un registro che cambia emittente o utility. I due
--   lati si incontrano sulla riga del registro, poi sul lucchetto dell'emittente.
--   ⚠️ Una sessione sola non vede l'attesa: 1-4 asseriscono la FORMA. La corsa
--   vera, a due sessioni, e' provata a mano (brief, §7.10).
--   ⚠️ 6) un emittente che nasce riceve il registro standard coi suoi
--   collegamenti: il lucchetto lo prende il guard del collegamento. Per questo
--   il lato del registro (3) ha solo la forma: il lucchetto e' gia' tenuto.
--
-- Brief: brief-db-revisione-anagrafiche-fix §7.9 K1, §7.10
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE _e ON COMMIT DROP AS
SELECT ceo.soggetto_ruolo_id AS sr, ceo.auth_user_id
  FROM dbops.fn_pgtap_crea_emittente_operatore() ceo;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _e)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

CREATE TEMP TABLE _def AS
SELECT p.proname AS nome, pg_get_functiondef(p.oid) AS def
  FROM pg_proc p
 WHERE p.oid IN ('vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica()'::regprocedure,
                 'vendite.trgfn_registri_fatturazione_guard_coppia_unica()'::regprocedure);

-- «a» compare nel corpo, e prima di «b».
CREATE FUNCTION pg_temp.prima(p_nome text, p_a text, p_b text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT strpos(d.def, p_a) > 0 AND strpos(d.def, p_a) < strpos(d.def, p_b)
      FROM _def d WHERE d.nome = p_nome
$$;

-- La sessione tiene il lucchetto con questa chiave: classid e objid sono i 32
-- bit alti e bassi, senza segno (objsubid = 1).
CREATE FUNCTION pg_temp.tengo(p_chiave bigint) RETURNS boolean
LANGUAGE sql AS $$
    SELECT EXISTS (
        SELECT 1 FROM pg_catalog.pg_locks l
         WHERE l.locktype = 'advisory'
           AND l.pid = pg_catalog.pg_backend_pid()
           AND l.granted
           AND l.objsubid = 1
           AND l.classid::bigint = ((p_chiave >> 32) & 4294967295)
           AND l.objid::bigint   = (p_chiave & 4294967295))
$$;

-- ============================================================
-- 1-4. La forma
-- ============================================================
SELECT ok(
    (SELECT def ~ 'FROM vendite\.registri_fatturazione r\s+WHERE r\.id = NEW\.registro_id\s+FOR SHARE;'
       FROM _def WHERE nome = 'trgfn_tipi_doc_fiscale_registri_guard_coppia_unica'),
    '1) il guard del collegamento legge emittente e utility del registro FOR SHARE');

SELECT ok(
    pg_temp.prima('trgfn_tipi_doc_fiscale_registri_guard_coppia_unica',
                  'FOR SHARE;', 'vendite.fn_chiave_lucchetto_coppia_registro(v_emittente)')
    AND pg_temp.prima('trgfn_tipi_doc_fiscale_registri_guard_coppia_unica',
                  'vendite.fn_chiave_lucchetto_coppia_registro(v_emittente)', 'vendite.fn_registro_che_copre_coppia('),
    '2) ... prima del lucchetto dell''emittente, e quello prima di cercare l''occupante');

SELECT ok(
    pg_temp.prima('trgfn_registri_fatturazione_guard_coppia_unica',
                  'vendite.fn_chiave_lucchetto_coppia_registro(NEW.emittente_soggetto_ruolo_id)',
                  'vendite.fn_registro_che_copre_coppia('),
    '3) il guard del registro prende il lucchetto del nuovo emittente prima di cercare l''occupante');

SELECT is(
    (SELECT count(*)::int FROM _def WHERE def ~ 'hashtext'),
    0,
    '4) nessuno dei due corpi scrive una chiave a mano');

-- ============================================================
-- 5-6. La chiave, e chi la tiene
-- ============================================================
SELECT ok(
    vendite.fn_chiave_lucchetto_coppia_registro(1) <> vendite.fn_chiave_lucchetto_coppia_registro(2)
    AND vendite.fn_chiave_lucchetto_coppia_registro(NULL) IS NULL,
    '5) la chiave distingue gli emittenti, e senza emittente e'' NULL');

SELECT ok(
    (SELECT pg_temp.tengo(vendite.fn_chiave_lucchetto_coppia_registro(sr))
            AND NOT pg_temp.tengo(vendite.fn_chiave_lucchetto_coppia_registro(-sr))
       FROM _e),
    '6) i collegamenti che nascono tengono il lucchetto del loro emittente');

SELECT * FROM finish();
ROLLBACK;
