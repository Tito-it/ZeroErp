-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il gestore nasce solo su un soggetto acceso.
-- Oggetti: anagrafiche.gestori,
--   anagrafiche.vw_soggetti_ruoli_stato (il gestore e' acceso se la riga c'e'),
--   anagrafiche.trgfn_soggetti_guard_ruoli_accesi (il soggetto non si spegne
--   con un ruolo acceso).
-- ChangeSet: 20_code/anagrafiche/20261214-27 (la cura).
-- Brief: brief-db-revisione-anagrafiche-fix §2 F1, §5 F1 (Tid, 2026-12-13: un
--   gestore e' sempre acceso, quindi ogni riga di gestori scritta chiede il
--   soggetto acceso).
--
-- ⭐ Il difetto: un ruolo GE senza la riga del gestore non e' acceso per la
--   vista, quindi non ferma lo spegnimento del soggetto. La riga del gestore
--   scritta DOPO accende il ruolo su un soggetto spento, e nessun guard guarda
--   soggetti.attivo: la regola «un ruolo acceso ha il soggetto acceso» si rompe.
--   Il caso si COSTRUISCE: un soggetto giuridico nuovo, il solo ruolo GE.
-- ⚠️ Il gestore e' uno per installazione (E_GESTORE_SINGLETON_VIOLATO): il caso
--   e' quello del PRIMO gestore. Dove un gestore c'e' gia' (dbdev) i casi 3-5
--   non si raggiungono e vanno in skip() col motivo; in CI e sullo scratch, che
--   un gestore non lo hanno, girano. Il 3 e il 4 scrivono in una
--   sotto-transazione annullata (pg_temp.prova), cosi' non si occupano il posto
--   a vicenda.
-- ⭐ Il 3 e' la riproduzione del difetto e la prova di mutazione della cura:
--   rosso senza 20261214-27, verde con. Il codice atteso e' quello delle altre
--   specializzazioni, E_RUOLO_SOGGETTO_SPENTO.
--
-- Elenco test (plan 5):
--   1) un ruolo GE senza la riga del gestore non e' acceso (la vista)
--   2) il soggetto col solo ruolo GE senza gestore si spegne
--   3) ⛔ la riga del gestore su quel soggetto spento: E_RUOLO_SOGGETTO_SPENTO
--   4) controprova: sul soggetto acceso la riga del gestore nasce
--   5) controprova: con il gestore il soggetto non si spegne
--      (E_SOGGETTO_RUOLI_ACCESI)
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
-- Il posto del gestore e' libero? (gestori non ha RLS: si legge tutta)
CREATE TEMP TABLE _posto AS
SELECT NOT EXISTS (SELECT 1 FROM anagrafiche.gestori) AS libero;

CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Gestore spento pgTAP F1') AS spento,
       dbops.fn_pgtap_crea_soggetto_pg('Gestore acceso pgTAP F1') AS acceso;

CREATE TEMP TABLE _r AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(s.spento, 'GE') AS sr_spento,
       dbops.fn_pgtap_crea_soggetto_ruolo(s.acceso, 'GE') AS sr_acceso
  FROM _s s;
SET CONSTRAINTS ALL IMMEDIATE;

-- La riga del gestore di un ruolo.
CREATE OR REPLACE FUNCTION pg_temp.gestore_sql(p_sr bigint) RETURNS text
LANGUAGE sql AS $$
    SELECT format('INSERT INTO anagrafiche.gestori (soggetto_ruolo_id, descrizione, cd_prod_software, valuta_id) '
                  'VALUES (%s, %L, %L, %s)',
                  p_sr, 'Gestore pgTAP F1 ' || p_sr, 'ZEROERP', dbops.fn_pgtap_valuta())
$$;

-- Esegue un'istruzione e la annulla: rende il codice di dbops.fn_pgtap_codice_errore
--   (NULL se passa). L'annullo e' l'eccezione finale, che riporta indietro la
--   sotto-transazione del blocco.
CREATE OR REPLACE FUNCTION pg_temp.prova(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome d'errore, nessuna colonna
BEGIN
    BEGIN
        v_codice := dbops.fn_pgtap_codice_errore(p_sql);
        RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'annulla';
    EXCEPTION WHEN SQLSTATE 'P0099' THEN
        NULL;
    END;
    RETURN v_codice;
END $$;

-- ============================================================
-- 1-3 Il difetto
-- ============================================================
SELECT is(
    (SELECT v.acceso FROM anagrafiche.vw_soggetti_ruoli_stato v, _r r
      WHERE v.soggetto_ruolo_id = r.sr_spento),
    false,
    '1) un ruolo GE senza la riga del gestore non e'' acceso');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT spento FROM _s))),
    NULL,
    '2) il soggetto col solo ruolo GE senza gestore si spegne');

SELECT CASE WHEN (SELECT libero FROM _posto) THEN
    is(pg_temp.prova(pg_temp.gestore_sql((SELECT sr_spento FROM _r))),
       'E_RUOLO_SOGGETTO_SPENTO',
       '3) la riga del gestore su un soggetto spento: E_RUOLO_SOGGETTO_SPENTO')
ELSE skip('un gestore c''e'' gia'' (singleton): il primo gestore non si raggiunge su questo database', 1)
END;

-- ============================================================
-- 4-5 Le controprove
-- ============================================================
SELECT CASE WHEN (SELECT libero FROM _posto) THEN
    is(pg_temp.prova(pg_temp.gestore_sql((SELECT sr_acceso FROM _r))),
       NULL,
       '4) sul soggetto acceso la riga del gestore nasce')
ELSE skip('un gestore c''e'' gia'' (singleton): il primo gestore non si raggiunge su questo database', 1)
END;

-- Il gestore vero, sul soggetto acceso: la scrittura resta.
SELECT CASE WHEN (SELECT libero FROM _posto)
            THEN dbops.fn_pgtap_codice_errore(pg_temp.gestore_sql((SELECT sr_acceso FROM _r))) END;

SELECT CASE WHEN (SELECT libero FROM _posto) THEN
    is(dbops.fn_pgtap_codice_errore(format(
           'UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT acceso FROM _s))),
       'E_SOGGETTO_RUOLI_ACCESI',
       '5) con il gestore il soggetto non si spegne')
ELSE skip('un gestore c''e'' gia'' (singleton): il primo gestore non si raggiunge su questo database', 1)
END;

SELECT * FROM finish();
ROLLBACK;
