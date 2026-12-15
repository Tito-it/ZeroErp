-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i guard di filiali e conti si mettono in fila coi lucchetti giusti,
--       presi prima della lettura che decide
--
-- Elenco test (plan 8):
--   1) il guard del conto legge i codici bloccando la riga della filiale (FOR KEY SHARE)
--   2) i codici della filiale stanno in un indice unico intero: cambiarli blocca la riga FOR UPDATE
--   3) il guard della filiale prende il lucchetto della banca prima di leggerne il paese
--   4) ... e quello dello sportello prima di cercare lo stesso sportello
--   5) il guard del soggetto prende il lucchetto della banca prima di cercarne le filiali
--   6) ... e gli sportelli in ordine di codici, non di id
--   7) nessuno dei quattro corpi scrive una chiave a mano: le chiavi stanno nelle due funzioni
--   8) la filiale che nasce tiene i lucchetti della sua banca e del suo sportello
--
-- Scopo:
--   presidiare la cura di F3 (il conto e il cambio dei codici della filiale in
--   contemporanea) e di F4 (la filiale nuova e il cambio di stato della banca).
--   Ogni regola si rompe da due lati, ognuno col suo guard; i due lati si
--   incontrano su un lucchetto in comune, preso PRIMA della lettura che decide:
--   chi arriva secondo legge dopo il COMMIT del primo. Per F3 e' la riga della
--   filiale, per F4 un lucchetto di transazione.
--   ⚠️ 2) e' la meta' nascosta di F3: il guard della filiale non prende
--   lucchetti, li prende l'UPDATE. FOR UPDATE, che ferma il FOR KEY SHARE del
--   conto, PostgreSQL lo usa solo se cambia una colonna di un indice unico
--   intero: senza quell'indice i due lati non si incontrano piu', in silenzio.
--   ⚠️ Una sessione sola non vede l'attesa (guida pgTAP, «Ciò che una sessione
--   sola non prova»): 1-7 asseriscono la FORMA; 8 che l'istruzione TIENE il
--   lucchetto (pg_locks della stessa transazione).
--   La corsa vera, a due sessioni, e' provata una volta a mano (brief, D5).
--   Le chiavi in pg_locks: classid e objid sono i 32 bit alti e bassi della
--   chiave bigint, senza segno (objsubid = 1).
--
-- Brief: brief-db-revisione-anagrafiche-fix §2 F3, F4; §5 D5; §7.7
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- I corpi, letti una volta.
CREATE TEMP TABLE _def AS
SELECT p.proname AS nome, pg_get_functiondef(p.oid) AS def
  FROM pg_proc p
 WHERE p.pronamespace = 'anagrafiche'::regnamespace
   AND p.proname IN ('trgfn_conti_bancari_guard_iban_filiale',
                     'trgfn_bank_branches_guard_iban_conti',
                     'trgfn_bank_branches_guard_unica_per_paese',
                     'trgfn_soggetti_guard_filiali_unica_per_paese');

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
-- 1-7. La forma
-- ============================================================
SELECT ok(
    (SELECT def ~ 'FROM anagrafiche\.bank_branches b\s+WHERE b\.id = NEW\.bank_branch_id\s+FOR KEY SHARE;'
       FROM _def WHERE nome = 'trgfn_conti_bancari_guard_iban_filiale'),
    '1) il guard del conto legge i codici bloccando la riga della filiale (FOR KEY SHARE)');

SELECT is(
    (SELECT count(DISTINCT a.attname)::int
       FROM pg_index i
       JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY (i.indkey::int2[])
      WHERE i.indrelid = 'anagrafiche.bank_branches'::regclass
        AND i.indisunique AND i.indimmediate AND i.indisvalid
        AND i.indpred IS NULL AND i.indexprs IS NULL
        AND a.attname IN ('bank_code', 'branch_code')),
    2,
    '2) i codici della filiale stanno in un indice unico intero: cambiarli blocca la riga FOR UPDATE');

SELECT ok(
    pg_temp.prima('trgfn_bank_branches_guard_unica_per_paese',
                  'anagrafiche.fn_chiave_lucchetto_filiali_banca(', 'FROM anagrafiche.soggetti s'),
    '3) il guard della filiale prende il lucchetto della banca prima di leggerne il paese');

SELECT ok(
    pg_temp.prima('trgfn_bank_branches_guard_unica_per_paese',
                  'anagrafiche.fn_chiave_lucchetto_sportello(', 'anagrafiche.fn_filiale_stessi_codici('),
    '4) ... e quello dello sportello prima di cercare lo stesso sportello');

SELECT ok(
    pg_temp.prima('trgfn_soggetti_guard_filiali_unica_per_paese',
                  'anagrafiche.fn_chiave_lucchetto_filiali_banca(', 'FROM anagrafiche.bank_branches b'),
    '5) il guard del soggetto prende il lucchetto della banca prima di cercarne le filiali');

SELECT ok(
    pg_temp.prima('trgfn_soggetti_guard_filiali_unica_per_paese',
                  'ORDER BY b.bank_code, b.branch_code', 'anagrafiche.fn_chiave_lucchetto_sportello('),
    '6) ... e gli sportelli in ordine di codici, non di id');

SELECT is(
    (SELECT count(*)::int FROM _def WHERE def ~ 'hashtext'),
    0,
    '7) nessuno dei quattro corpi scrive una chiave a mano: le chiavi stanno nelle due funzioni');

-- ============================================================
-- 8. La filiale che nasce
-- ============================================================
CREATE TEMP TABLE _fil AS
SELECT f.* FROM dbops.fn_pgtap_crea_filiale_bancaria('L6 lucchetti') f;

CREATE TEMP TABLE _b AS
SELECT b.id, b.bank_code, b.branch_code, f.banca_soggetto_id, s.stato_id
  FROM _fil f
  JOIN anagrafiche.bank_branches b ON b.id = f.bank_branch_id
  JOIN anagrafiche.soggetti s ON s.id = f.banca_soggetto_id;

SELECT ok(
    (SELECT pg_temp.tengo(anagrafiche.fn_chiave_lucchetto_filiali_banca(b.banca_soggetto_id))
            AND pg_temp.tengo(anagrafiche.fn_chiave_lucchetto_sportello(b.stato_id, b.bank_code, b.branch_code))
       FROM _b b),
    '8) la filiale che nasce tiene i lucchetti della sua banca e del suo sportello');

SELECT * FROM finish();
ROLLBACK;
