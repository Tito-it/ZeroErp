-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.trgfn_guard_emittente_scope controlla il proprio montaggio.
--   BEFORE ROW, INSERT o UPDATE, due argomenti (modo, colonna) e la colonna
--   nella tabella; altrimenti E_TRIGGER_ARGOMENTI_INVALIDI.
--   Brief: brief-db-revisione-script §4.2, giro 1a, B-1. ChangeSet 20261220-06.
--
-- ⭐ Il caso: una colonna sbagliata nel montaggio dava NULL a ogni riga, e il
--   ramo «nessun padrone» faceva passare tutto senza controllo del perimetro.
--   Il test 2 e' quel caso, ed era verde nel modo sbagliato (la riga entrava).
-- ⚠️ I montaggi di prova stanno su una tabella temporanea: il guard non ne
--   legge il contenuto prima del blocco 0, e col montaggio giusto e la colonna
--   nulla esce dal ramo «nessun padrone» (test 5).
--
-- Indice test (1..5):
--   1) i montaggi reali sono tutti BEFORE ROW INSERT/UPDATE con (modo, colonna) e la colonna nella tabella
--   2) colonna che la tabella non ha: E_TRIGGER_ARGOMENTI_INVALIDI
--   3) un solo argomento: E_TRIGGER_ARGOMENTI_INVALIDI
--   4) montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI
--   5) montaggio giusto, colonna nulla: passa
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(5);

-- Il codice d'errore (canale CONSTRAINT) di un'istruzione che deve fallire;
-- NULL se passa.
CREATE FUNCTION pg_temp.codice_di(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
BEGIN
    EXECUTE p_sql;
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN v_codice;
END $f$;

-- 1
SELECT is(
    (SELECT string_agg(t.tgrelid::regclass::text || '.' || t.tgname, ', ' ORDER BY 1)
       FROM pg_trigger t
       CROSS JOIN LATERAL (SELECT dbops.fn_trigger_argomenti(t.tgargs) AS a) x
      WHERE t.tgfoid = 'script.trgfn_guard_emittente_scope'::regproc
        AND NOT (t.tgnargs = 2
                 AND (t.tgtype & 1) = 1        -- ROW
                 AND (t.tgtype & 2) = 2        -- BEFORE
                 AND (t.tgtype & (8 | 32)) = 0 -- ne' DELETE ne' TRUNCATE
                 AND EXISTS (SELECT 1 FROM pg_attribute at
                              WHERE at.attrelid = t.tgrelid
                                AND at.attname  = x.a[2]
                                AND at.attnum   > 0
                                AND NOT at.attisdropped))),
    NULL,
    '1) i montaggi reali di trgfn_guard_emittente_scope sono BEFORE ROW INSERT/UPDATE con (modo, colonna della tabella)');

CREATE TEMP TABLE _m (id int, emittente_fiscale_id bigint);

-- 2
CREATE TRIGGER trg_m_colonna_sbagliata
    BEFORE INSERT ON _m FOR EACH ROW
    EXECUTE FUNCTION script.trgfn_guard_emittente_scope('fiscale', 'emittente_fiscale');

SELECT is(
    pg_temp.codice_di('INSERT INTO _m VALUES (1, NULL)'),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '2) montato su una colonna che la tabella non ha: E_TRIGGER_ARGOMENTI_INVALIDI (prima la riga passava senza controllo)');

DROP TRIGGER trg_m_colonna_sbagliata ON _m;

-- 3
CREATE TRIGGER trg_m_un_argomento
    BEFORE INSERT ON _m FOR EACH ROW
    EXECUTE FUNCTION script.trgfn_guard_emittente_scope('fiscale');

SELECT is(
    pg_temp.codice_di('INSERT INTO _m VALUES (2, NULL)'),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '3) montato con un solo argomento: E_TRIGGER_ARGOMENTI_INVALIDI');

DROP TRIGGER trg_m_un_argomento ON _m;

-- 4
CREATE TRIGGER trg_m_after
    AFTER INSERT ON _m FOR EACH ROW
    EXECUTE FUNCTION script.trgfn_guard_emittente_scope('fiscale', 'emittente_fiscale_id');

SELECT is(
    pg_temp.codice_di('INSERT INTO _m VALUES (3, NULL)'),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '4) montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI (un guard AFTER non ferma niente)');

DROP TRIGGER trg_m_after ON _m;

-- 5
CREATE TRIGGER trg_m_giusto
    BEFORE INSERT ON _m FOR EACH ROW
    EXECUTE FUNCTION script.trgfn_guard_emittente_scope('fiscale', 'emittente_fiscale_id');

SELECT is(
    pg_temp.codice_di('INSERT INTO _m VALUES (4, NULL)'),
    NULL,
    '5) montaggio giusto e colonna nulla: nessun padrone, passa');

SELECT * FROM finish();
ROLLBACK;
