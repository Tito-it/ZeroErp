-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-contesto: escluso — test STRUTTURALE sul catalogo (pg_trigger): nessuna
--   riga di dominio, nessuna policy da esercitare.
--
-- Test: nessun trigger BEFORE gira dopo quello dello storico
--   script.trgfn_storico_generic; le sei rinomine di 20261129-65.
--   Brief: brief-db-storico-continuo-versioni-e-tabelle (blocco A2, D-C-4, §7.2).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - la versione fotografa la riga com'e' alla fine dei BEFORE, e lo storico
--     decide se scriverla confrontando OLD e NEW: un BEFORE che viene dopo di lui
--     e cambia NEW cambia la riga senza versione (o con una versione che non e'
--     la riga). PostgreSQL esegue i BEFORE della stessa riga in ordine di nome,
--     byte per byte: si confronta in COLLATE "C";
--   - vale per l'UPDATE e per la DELETE, gli eventi su cui lo storico e' montato.
--
-- Elenco test (plan 3):
--   1) il presidio non gira a vuoto: il trigger dello storico e' montato
--   2) nessun BEFORE UPDATE, su una tabella con lo storico, viene dopo di lui
--   3) nessun BEFORE DELETE, su una tabella con lo storico, viene dopo di lui
--
-- ⚠️ Un nome con un prefisso diverso dal nome della tabella (lo schema, un'altra
--   parola) e' il modo in cui un trigger finisce dopo lo storico senza volerlo:
--   la convenzione e' in linee-guida-trigger, §«Il nome del trigger».
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(3);

CREATE TEMP TABLE _storico AS
SELECT t.tgrelid, t.tgname COLLATE "C" AS nome_storico
  FROM pg_trigger t
 WHERE t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
   AND NOT t.tgisinternal;

-- 1) Il presidio non gira a vuoto
SELECT ok(
    (SELECT count(*) FROM _storico) > 0,
    '1) il trigger dello storico e'' montato: il presidio ha tabelle da guardare'
);

-- 2) BEFORE UPDATE
SELECT is(
    (SELECT string_agg(t.tgrelid::regclass::text || ': ' || t.tgname, ', ' ORDER BY 1)
       FROM pg_trigger t
       JOIN _storico s ON s.tgrelid = t.tgrelid
      WHERE NOT t.tgisinternal
        AND (t.tgtype::int & 2) <> 0     -- BEFORE
        AND (t.tgtype::int & 1) <> 0     -- FOR EACH ROW
        AND (t.tgtype::int & 16) <> 0    -- UPDATE
        AND t.tgfoid <> 'script.trgfn_storico_generic()'::regprocedure
        AND t.tgname COLLATE "C" > s.nome_storico),
    NULL,
    '2) nessun BEFORE UPDATE, su una tabella con lo storico, viene dopo di lui'
);

-- 3) BEFORE DELETE
SELECT is(
    (SELECT string_agg(t.tgrelid::regclass::text || ': ' || t.tgname, ', ' ORDER BY 1)
       FROM pg_trigger t
       JOIN _storico s ON s.tgrelid = t.tgrelid
      WHERE NOT t.tgisinternal
        AND (t.tgtype::int & 2) <> 0     -- BEFORE
        AND (t.tgtype::int & 1) <> 0     -- FOR EACH ROW
        AND (t.tgtype::int & 8) <> 0     -- DELETE
        AND t.tgfoid <> 'script.trgfn_storico_generic()'::regprocedure
        AND t.tgname COLLATE "C" > s.nome_storico),
    NULL,
    '3) nessun BEFORE DELETE, su una tabella con lo storico, viene dopo di lui'
);

SELECT * FROM finish();
ROLLBACK;
