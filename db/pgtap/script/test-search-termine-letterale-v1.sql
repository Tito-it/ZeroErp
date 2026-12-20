-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: nella ricerca universale dei soggetti il termine e' un letterale.
--   script.fn_search_soggetti_universale compone il pattern con
--   script.fn_like_letterale: '%' e '_' digitati sono caratteri, non jolly.
--   Brief: brief-db-revisione-script §4.2, giro 1a, F-1. ChangeSet
--   20261220-01 (il building block) e 20261220-04.
--
-- ⭐ Il caso si costruisce: un soggetto VE col suo nome, e tre termini. Prima i
--   test 2 e 3 erano rossi: '_' valeva «un carattere qualunque» e '%' «una
--   sequenza qualunque», e il soggetto si trovava.
--
-- Indice test (1..3):
--   1) controprova: il nome scritto com'e' trova il soggetto
--   2) '_' al posto di una lettera non lo trova
--   3) '%' in mezzo al nome non lo trova
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(3);

-- Contesto applicativo: un'azienda col suo operatore, costruita, e il contesto
-- aperto su di lui.
CREATE TEMP TABLE _op AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op));
END $ctx$;

-- ⚠️ Costruire e leggere in due istruzioni: una JOIN nella stessa SELECT del
--   builder non vede la riga che il builder crea.
CREATE TEMP TABLE _sr AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('ZQLETTERALE § pgTAP termine'),
           'VE'::character varying) AS sr_id;

-- Se il soggetto-ruolo della fixture e' fra i risultati.
CREATE FUNCTION pg_temp.trova(p_term text) RETURNS boolean
LANGUAGE sql AS $$
    SELECT EXISTS (
        SELECT 1
          FROM script.fn_search_soggetti_universale(
                   p_term,
                   (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'VE'),
                   200, 0) r
         WHERE r.soggetto_ruolo_id = (SELECT sr_id FROM _sr))
$$;

SELECT ok(pg_temp.trova('zqletterale'),
    '1) controprova: «zqletterale» trova il soggetto');

SELECT ok(NOT pg_temp.trova('zq_etterale'),
    '2) «zq_etterale» non trova «ZQLETTERALE»: ''_'' e'' un carattere, non un jolly');

SELECT ok(NOT pg_temp.trova('zqle%rale'),
    '3) «zqle%rale» non trova «ZQLETTERALE»: ''%'' e'' un carattere, non un jolly');

SELECT * FROM finish();
ROLLBACK;
