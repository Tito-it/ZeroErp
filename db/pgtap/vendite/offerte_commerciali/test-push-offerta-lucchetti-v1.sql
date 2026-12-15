-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i due verbi che generano un documento dall'offerta si mettono in fila
--       sull'offerta
--
-- Elenco test (plan 4):
--   1) il push blocca l'offerta (FOR UPDATE) prima di cercarne i documenti vivi
--   2) ... e cosi' il gemello, vendite.fn_genera_ordine_da_offerta
--   3) il push prende il lucchetto della combinazione prima di cercare il contratto sovrapposto
--   4) dopo il push la transazione tiene il lucchetto della combinazione, nel suo spazio di nomi
--
-- Scopo:
--   un'offerta genera al piu' un documento vivo, contratto o ordine. Fra i due
--   tipi nessun indice lo garantisce: lo tengono i due verbi, che si incontrano
--   sulla riga dell'offerta, bloccata PRIMA della lettura che decide.
--   ⚠️ Una sessione sola non vede l'attesa: 1-3 asseriscono la FORMA, 4 che
--   l'istruzione TIENE il lucchetto. La corsa vera, a due sessioni, e' provata a
--   mano (brief, §7.10).
--   ⚠️ Che la riga sia bloccata non si vede da xmax: l'ha gia' bloccata, nella
--   stessa transazione, il verbo che porta l'offerta ad ACCETTATA.
--
-- Brief: brief-db-revisione-anagrafiche-fix §7.9 K3, §7.10
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

CREATE TEMP TABLE _def AS
SELECT p.proname AS nome, pg_get_functiondef(p.oid) AS def
  FROM pg_proc p
 WHERE p.oid IN ('vendite.fn_push_offerta_a_contratto(bigint, bigint, boolean)'::regprocedure,
                 'vendite.fn_genera_ordine_da_offerta(bigint)'::regprocedure);

-- L'offerta letta FOR UPDATE, e prima dei documenti vivi.
CREATE FUNCTION pg_temp.in_fila(p_nome text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT regexp_instr(d.def, 'FROM vendite\.offerte_commerciali\s+WHERE id = p_offerta_id\s+FOR UPDATE;')
           BETWEEN 1 AND strpos(d.def, 'FROM vendite.fn_offerta_documenti_vivi(')
      FROM _def d WHERE d.nome = p_nome
$$;

-- ============================================================
-- 1-3. La forma
-- ============================================================
SELECT ok(pg_temp.in_fila('fn_push_offerta_a_contratto'),
    '1) il push blocca l''offerta (FOR UPDATE) prima di cercarne i documenti vivi');

SELECT ok(pg_temp.in_fila('fn_genera_ordine_da_offerta'),
    '2) ... e cosi'' il gemello, vendite.fn_genera_ordine_da_offerta');

SELECT ok(
    (SELECT strpos(def, 'pg_advisory_xact_lock(') BETWEEN 1 AND strpos(def, 'vendite.fn_contratto_sovrapposto(')
       FROM _def WHERE nome = 'fn_push_offerta_a_contratto'),
    '3) il push prende il lucchetto della combinazione prima di cercare il contratto sovrapposto');

-- ============================================================
-- 4. Un'offerta accettata, e il suo push
-- ============================================================
-- Cliente su una utility senza tipi_utenze: il guard tipo/classe sui satelliti
-- delle utility non c'entra col caso.
CREATE TEMP TABLE _cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba(
    'push offerta lucchetti',
    (SELECT u.id FROM config.utilities u
      WHERE NOT EXISTS (SELECT 1 FROM config.tipi_utenze tu WHERE tu.utility_id = u.id)
      ORDER BY u.id LIMIT 1));

CREATE TEMP TABLE _lis AS
SELECT * FROM dbops.fn_pgtap_crea_listino((SELECT utility_id FROM _cli), 'push offerta lucchetti');

CREATE TEMP TABLE _off AS
SELECT o.id FROM vendite.offerte_commerciali o WHERE false;
WITH nuova AS (
    INSERT INTO vendite.offerte_commerciali (
        emittente_fiscale_id, billing_account_id, istanza_utility_id, utility_id,
        listino_id, listino_versione_id, validita_dal, validita_al, stato_doc_offerta_id)
    SELECT script.fn_pgtap_emittente_operatore(), c.billing_account_id, c.istanza_utility_id, c.utility_id,
           l.listino_id, l.listino_versione_id, '2098-01-01', '2098-12-31',
           (SELECT s.id FROM config.stati_doc_offerte s WHERE s.codice_interno = 'BOZZA')
      FROM _cli c, _lis l
    RETURNING id)
INSERT INTO _off SELECT id FROM nuova;

SELECT dbops.fn_pgtap_porta_a_stato('vendite.offerte_commerciali', id, 'ACCETTATA') FROM _off;

SELECT vendite.fn_push_offerta_a_contratto(id, NULL::bigint, false) FROM _off;

SELECT ok(
    (SELECT EXISTS (
        SELECT 1 FROM pg_catalog.pg_locks l
         WHERE l.locktype = 'advisory'
           AND l.pid = pg_catalog.pg_backend_pid()
           AND l.granted
           AND l.objsubid = 2
           AND l.classid::bigint = (hashtext('vendite.contratti.overlap')::bigint & 4294967295)
           AND l.objid::bigint = (hashtext(c.billing_account_id::text || ':' || c.istanza_utility_id::text
                                           || ':' || c.utility_id::text || ':COMMODITY')::bigint & 4294967295))
       FROM _cli c),
    '4) il push tiene il lucchetto della combinazione, nel suo spazio di nomi');

SELECT * FROM finish();
ROLLBACK;
