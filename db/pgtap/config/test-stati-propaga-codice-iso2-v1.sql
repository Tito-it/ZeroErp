-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il codice ISO2 di uno Stato arriva alle sue copie
--   config.trgfn_stati_propaga_codice_iso2, trigger
--   trg_stati_z90_propaga_codice_iso2_upd (20261221-17).
--   Brief: brief-db-revisione-script §4.2 (Q-S-15).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - forme_giuridiche.stato_iso2 e tipi_soggetto_dettaglio.stato_iso2 sono la
--     copia di stati.codice_iso2: un cambio dello Stato le raggiunge subito;
--   - le raggiunge solo per quello Stato;
--   - togliere il codice a uno Stato che ha copie si rifiuta, e niente cambia;
--     a uno Stato senza copie e' ammesso.
--
-- Elenco test (plan 7):
--   1) la copia nasce allineata (precondizione)
--   2) il cambio del codice arriva a forme_giuridiche
--   3) ... e a tipi_soggetto_dettaglio
--   4) le copie di un altro Stato non si toccano
--   5) togliere il codice a uno Stato con copie si rifiuta, con la frase
--   6) ... e due spazi (char(2) vuoto) sono un codice assente
--   7) uno Stato senza copie puo' perdere il codice
--
-- Fixture: due Stati di prova coi codici della riserva d'uso privato
--   dell'ISO 3166 (XA, XB, XC), una forma giuridica ciascuno, una natura.
--   Gira come l'applicazione: le tre tabelle le scrive il pannello.
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

CREATE TEMP TABLE _s (k text PRIMARY KEY, id integer);
WITH ins AS (
    INSERT INTO config.stati (descrizione, codice_iso2) VALUES ('pgTAP Stato A', 'XA') RETURNING id)
INSERT INTO _s SELECT 'A', id FROM ins;
WITH ins AS (
    INSERT INTO config.stati (descrizione, codice_iso2) VALUES ('pgTAP Stato B', 'XB') RETURNING id)
INSERT INTO _s SELECT 'B', id FROM ins;
WITH ins AS (
    INSERT INTO config.stati (descrizione, codice_iso2) VALUES ('pgTAP Stato vuoto', 'XV') RETURNING id)
INSERT INTO _s SELECT 'V', id FROM ins;

INSERT INTO config.forme_giuridiche (stato_id, codice, descrizione)
SELECT id, 'PGTAPISO', 'pgTAP forma ' || k FROM _s WHERE k IN ('A', 'B');

INSERT INTO config.tipi_soggetto_dettaglio
       (tipo_soggetto_id, stato_id, codice_interno, formato_cf, formato_piva, dati_societari_policy, sesso_policy)
SELECT 'PG', id, 'PGTAP_ISO2', 'NON_APPLICABILE', 'NON_APPLICABILE', 'NONE', 'NONE' FROM _s WHERE k = 'A';

-- Le copie di uno Stato: forma/natura.
CREATE FUNCTION pg_temp.copie(p_k text) RETURNS text LANGUAGE sql STABLE
AS $$
    SELECT COALESCE((SELECT fg.stato_iso2 FROM config.forme_giuridiche fg JOIN _s ON _s.id = fg.stato_id WHERE _s.k = p_k), '-')
        || '/' || COALESCE((SELECT td.stato_iso2 FROM config.tipi_soggetto_dettaglio td JOIN _s ON _s.id = td.stato_id WHERE _s.k = p_k), '-')
$$;

SELECT is(pg_temp.copie('A') || ' ' || pg_temp.copie('B'), 'XA/XA XB/-',
    '1) precondizione: la copia nasce allineata allo Stato');

UPDATE config.stati SET codice_iso2 = 'XC' WHERE id = (SELECT id FROM _s WHERE k = 'A');

SELECT is(split_part(pg_temp.copie('A'), '/', 1), 'XC',
    '2) il codice nuovo dello Stato arriva alle forme giuridiche');
SELECT is(split_part(pg_temp.copie('A'), '/', 2), 'XC',
    '3) ... e alle nature dei soggetti');
SELECT is(pg_temp.copie('B'), 'XB/-',
    '4) le copie di un altro Stato non si toccano');

SELECT throws_like(
    $$ UPDATE config.stati SET codice_iso2 = NULL WHERE id = (SELECT id FROM _s WHERE k = 'A') $$,
    '%il codice ISO2 dello Stato pgTAP Stato A serve alle sue forme giuridiche%',
    '5) togliere il codice a uno Stato che ha copie si rifiuta, e la frase dice quale Stato');
SELECT throws_like(
    $$ UPDATE config.stati SET codice_iso2 = '  ' WHERE id = (SELECT id FROM _s WHERE k = 'A') $$,
    '%il codice ISO2 dello Stato pgTAP Stato A serve alle sue forme giuridiche%',
    '6) ... e due spazi sono un codice assente');

SELECT lives_ok(
    $$ UPDATE config.stati SET codice_iso2 = NULL WHERE id = (SELECT id FROM _s WHERE k = 'V') $$,
    '7) uno Stato senza copie puo'' perdere il codice');

SELECT * FROM finish();
ROLLBACK;
