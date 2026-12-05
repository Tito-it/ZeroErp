-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-contesto: escluso — il file legge solo il catalogo (pg_trigger) e il registro
--   delle regole: nessuna riga di dominio, nessuna policy da attraversare.
--
-- Test: l'immutabilita' parla per prima — il lucchetto di colonna gira prima di
--   ogni altro BEFORE UPDATE di riga della sua tabella, tranne seed e forma
--   (fasi a00 … a02).
-- Brief: brief-db-immutabilita-parla-per-prima §8 (E5-bis, D-IM-1-bis)
-- ChangeSet: 20261205-06 (dbops.domini_task) · 80_data automation_rules_tbl.csv
--            (regola 8, template in a03)
--
-- Elenco test (plan 5):
--  1) ⛔ di lucchetti vivi ce ne sono: il presidio non passa a vuoto
--  2) il template della regola LOCK_COLUMNS e' in a03
--  3) ⭐ ogni lucchetto vivo si chiama come il template (anche quelli montati da
--     una migrazione fuori dall'ambito, come dbops.domini_task)
--  4) ⭐ PRESIDIO DELL'ORDINE EFFETTIVO: nessun BEFORE UPDATE di riga ordina
--     prima del lucchetto, tranne le fasi a00 … a02 della stessa tabella e
--     l'elenco chiuso delle eccezioni
--  5) ⛔ l'elenco chiuso non ha voci morte: ogni eccezione esiste ancora e
--     ordina davvero prima del lucchetto
--
-- ────────────────────────────────────────────────────────────────
-- ⭐ SI CONFRONTA L'ORDINE CHE POSTGRESQL USA, NON LA FASE SCRITTA NEL NOME.
--   I trigger della stessa tabella e dello stesso evento girano in ordine di
--   nome, byte per byte (COLLATE "C"). Una fase giusta dietro un prefisso
--   diverso dal nome della tabella (trg_emittenti_fiscali_ba_… sulla tabella
--   emittenti_fiscali_billing_account) ordina prima del lucchetto anche se la
--   sua fase viene dopo: il test 4 lo vede, una lettura della fase no.
--
-- ⛔ L'ELENCO CHIUSO E' DEBITO DICHIARATO, NON NORMA. Ogni voce e' un trigger
--   che oggi parla prima del lucchetto; si toglie quando il trigger si rinomina
--   col prefisso della sua tabella. Il test 5 la fa togliere quando non serve
--   piu'.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- Le eccezioni: tabella e trigger che oggi ordina prima del lucchetto.
CREATE TEMP TABLE _eccezioni (tabella regclass, trigger_name name) ON COMMIT DROP;
INSERT INTO _eccezioni VALUES
    ('anagrafiche.emittenti_fiscali_billing_account', 'trg_emittenti_fiscali_ba_a05_block_sposta_upd'),
    ('anagrafiche.emittenti_fiscali_billing_account', 'trg_emittenti_fiscali_ba_a10_guard_ritiro_gestore_ins_upd'),
    ('anagrafiche.emittenti_fiscali_billing_account', 'trg_emittenti_fiscali_ba_a10_guard_storia_emittente_ins_upd_dlt');

-- I lucchetti vivi si riconoscono dalla funzione, come per ogni regola.
CREATE TEMP TABLE _lucchetti ON COMMIT DROP AS
SELECT t.tgrelid::regclass AS tabella, c.relname, c.relnamespace::regnamespace::text AS schema_name, t.tgname
  FROM pg_catalog.pg_trigger t
  JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
 WHERE t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
   AND NOT t.tgisinternal;

-- Chi ordina prima del lucchetto, fra i BEFORE UPDATE di riga della stessa
-- tabella. tgtype: ROW (1), BEFORE (2), UPDATE (16).
CREATE TEMP TABLE _prima ON COMMIT DROP AS
SELECT l.tabella, l.tgname AS lucchetto, o.tgname AS trigger_name
  FROM _lucchetti l
  JOIN pg_catalog.pg_trigger o
    ON o.tgrelid = l.tabella
   AND NOT o.tgisinternal
   AND o.tgname <> l.tgname
   AND (o.tgtype & 1) = 1 AND (o.tgtype & 2) = 2 AND (o.tgtype & 16) = 16
   AND o.tgname COLLATE "C" < l.tgname COLLATE "C"
 WHERE NOT (left(o.tgname, length('trg_' || l.relname || '_')) = 'trg_' || l.relname || '_'
            AND substr(o.tgname, length('trg_' || l.relname || '_') + 1) ~ '^a0[0-2]_');

SELECT cmp_ok(
    (SELECT count(*)::int FROM _lucchetti), '>', 0,
    '1) di lucchetti di colonna vivi ce ne sono: il presidio non passa a vuoto'
);

SELECT is(
    (SELECT r.name_template FROM dbops.automation_rules_tbl r WHERE r.rule_type = 'LOCK_COLUMNS'),
    'trg_{table}_a03_lock_columns_upd',
    '2) il template della regola LOCK_COLUMNS e'' in a03'
);

SELECT is(
    (SELECT COALESCE(array_agg(l.tabella::text || ' ' || l.tgname ORDER BY l.tabella::text, l.tgname), ARRAY[]::text[])
       FROM _lucchetti l
      WHERE l.tgname <> dbops.fn_name_from_template(
                (SELECT r.name_template FROM dbops.automation_rules_tbl r WHERE r.rule_type = 'LOCK_COLUMNS'),
                l.schema_name, l.relname::text, NULL, NULL, NULL, NULL)),
    ARRAY[]::text[],
    '3) ogni lucchetto vivo si chiama come il template della regola'
);

SELECT is(
    (SELECT COALESCE(array_agg(p.tabella::text || ' ' || p.trigger_name || ' < ' || p.lucchetto
                              ORDER BY p.tabella::text, p.trigger_name),
                     ARRAY[]::text[])
       FROM _prima p
      WHERE NOT EXISTS (SELECT 1 FROM _eccezioni e
                         WHERE e.tabella = p.tabella AND e.trigger_name = p.trigger_name)),
    ARRAY[]::text[],
    '4) nessun BEFORE UPDATE di riga ordina prima del lucchetto, tranne a00 … a02 e l''elenco chiuso'
);

SELECT is(
    (SELECT COALESCE(array_agg(e.tabella::text || ' ' || e.trigger_name ORDER BY e.tabella::text, e.trigger_name), ARRAY[]::text[])
       FROM _eccezioni e
      WHERE NOT EXISTS (SELECT 1 FROM _prima p
                         WHERE p.tabella = e.tabella AND p.trigger_name = e.trigger_name)),
    ARRAY[]::text[],
    '5) ogni eccezione dell''elenco chiuso ordina ancora prima del lucchetto (nessuna voce morta)'
);

SELECT * FROM finish();
ROLLBACK;
