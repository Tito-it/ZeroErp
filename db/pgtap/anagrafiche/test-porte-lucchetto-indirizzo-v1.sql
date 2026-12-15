-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i verbi delle porte si mettono in fila anche sull'indirizzo
--
-- Elenco test (plan 5):
--   1) l'apertura prende il lucchetto dell'indirizzo dopo quello dell'azienda ...
--   2) ... e prima del controllo dell'occupato
--   3) la modifica lo prende dopo il lucchetto della porta e prima del controllo dell'occupato
--   4) prima dell'apertura il lucchetto dell'indirizzo non e' preso ...
--   5) ... l'apertura lo tiene
--
-- Scopo:
--   presidiare la cura di F5. Il lucchetto dell'azienda mette in fila le
--   aperture della stessa azienda; lo stesso indirizzo scritto insieme su due
--   aziende passava due volte il controllo dell'occupato, e la seconda si
--   fermava sull'indice unico (23505) invece che su E_PORTA_INDIRIZZO_OCCUPATO.
--   ⚠️ Una sessione sola non vede l'attesa: 1-3 asseriscono la FORMA, 4-5 che
--   l'apertura TIENE il lucchetto (pg_locks della stessa transazione). La
--   corsa vera, a due sessioni, e' provata una volta a mano (brief, D5).
--   L'indirizzo porta una chiave casuale: la chiave del lucchetto non deve
--   essere gia' presa da nient'altro.
--
-- Brief: brief-db-revisione-anagrafiche-fix §2 F5; §5 D5; §7.7
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

CREATE TEMP TABLE _def AS
SELECT p.proname AS nome, pg_get_functiondef(p.oid) AS def
  FROM pg_proc p
 WHERE p.pronamespace = 'anagrafiche'::regnamespace
   AND p.proname IN ('fn_crea_porta_emittente', 'fn_modifica_porta_emittente');

-- «a» compare nel corpo, e prima di «b».
CREATE FUNCTION pg_temp.prima(p_nome text, p_a text, p_b text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT strpos(d.def, p_a) > 0 AND strpos(d.def, p_a) < strpos(d.def, p_b)
      FROM _def d WHERE d.nome = p_nome
$$;

-- La transazione tiene il lucchetto di transazione con questa chiave.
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
-- 1-3. La forma
-- ============================================================
SELECT ok(
    pg_temp.prima('fn_crea_porta_emittente',
                  'FOR NO KEY UPDATE', 'anagrafiche.fn_chiave_lucchetto_porta_indirizzo('),
    '1) l''apertura prende il lucchetto dell''indirizzo dopo quello dell''azienda ...');

SELECT ok(
    pg_temp.prima('fn_crea_porta_emittente',
                  'anagrafiche.fn_chiave_lucchetto_porta_indirizzo(', 'p.indirizzo::text = v_canonico'),
    '2) ... e prima del controllo dell''occupato');

SELECT ok(
    pg_temp.prima('fn_modifica_porta_emittente', 'FOR UPDATE;', 'anagrafiche.fn_chiave_lucchetto_porta_indirizzo(')
    AND pg_temp.prima('fn_modifica_porta_emittente',
                      'anagrafiche.fn_chiave_lucchetto_porta_indirizzo(', 'p.indirizzo::text = v_canonico'),
    '3) la modifica lo prende dopo il lucchetto della porta e prima del controllo dell''occupato');

-- ============================================================
-- 4-5. L'apertura
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT 'pgtap-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) || '.test' AS host;

CREATE TEMP TABLE _mondo AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('Porte lucchetto pgTAP') AS ctx;

-- La chiave dalla forma canonica, la stessa che il verbo calcola.
CREATE TEMP TABLE _chiave AS
SELECT anagrafiche.fn_chiave_lucchetto_porta_indirizzo(
           script.fn_porta_indirizzo_canonico(script.fn_porta_url_canonico(k.host))) AS chiave
  FROM _k k;

SELECT ok(
    (SELECT NOT pg_temp.tengo(chiave) FROM _chiave),
    '4) prima dell''apertura il lucchetto dell''indirizzo non e'' preso');

CREATE TEMP TABLE _porta AS
SELECT anagrafiche.fn_crea_porta_emittente((SELECT soggetto_ruolo_id FROM _mondo), (SELECT host FROM _k)) AS id;

SELECT ok(
    (SELECT pg_temp.tengo(chiave) FROM _chiave),
    '5) l''apertura tiene il lucchetto del suo indirizzo');

SELECT * FROM finish();
ROLLBACK;
