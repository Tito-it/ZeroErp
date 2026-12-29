-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: immutabilita' della colonna canale_origine su
--   - anagrafiche.billing_account
--   - vendite.ordini
--   - vendite.fatture
-- Riferimento: migration 20260420-04 (§6.4 guida multi-face v2.0).
--
-- Trigger verificato:
--   trg_<tab>_a10_canale_origine_immutable_upd ->
--     script.trgfn_canale_origine_immutable()
--   Solleva E_CANALE_ORIGINE_IMMUTABILE su modifica della colonna.
--   UPDATE OF canale_origine: non scatta se la colonna non e'
--   nel SET.
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   conto, ordine e fattura nascono dai builder. I rifiuti asseriscono il codice:
--   prima erano throws_ok senza discriminante, verdi con qualunque errore.
--
-- Strategia: UPDATE ... SET canale_origine = '<valore>' con WHERE
-- che punta a una riga costruita. Verifica:
--   - stesso valore (no-op) -> lives_ok (IS DISTINCT FROM e' false)
--   - valore diverso -> throws (trigger blocca)
-- I test usano tutti UPDATE OF canale_origine esplicito per
-- forzare lo scatto del trigger; un UPDATE che non tocca la
-- colonna non farebbe scattare (e non va testato qui).
--
-- Indice test (1..5):
--    1. Conto, ordine e fattura nascono col canale ADMIN
--    2. UPDATE BA canale_origine = canale_origine (stesso valore) -> lives_ok
--    3. UPDATE BA canale_origine da ADMIN a PORTALE -> throws
--    4. UPDATE vendite.ordini canale_origine da ADMIN a SHOP -> throws
--    5. UPDATE vendite.fatture canale_origine da ADMIN a PORTALE -> throws
--
-- BEGIN; + rollback implicito a fine file.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(5);

-- =========================================================
-- Fixture: un ordine col suo cliente, e una fattura sullo stesso conto.
-- =========================================================
CREATE TEMP TABLE _t_ordine AS
SELECT o.ordine_id, o.billing_account_id
  FROM dbops.fn_pgtap_crea_ordine('canale origine') o;

CREATE TEMP TABLE _t_fattura AS
SELECT f.fattura_id
  FROM _t_ordine o,
       dbops.fn_pgtap_crea_fattura('canale origine', 'DRAFT', o.billing_account_id) f;

-- =========================================================
-- 1) Il punto di partenza dei rifiuti sotto: il canale e' ADMIN.
-- =========================================================
SELECT is(
    (SELECT format('%s|%s|%s', b.canale_origine, o.canale_origine, f.canale_origine)
       FROM _t_ordine x
       JOIN vendite.ordini o              ON o.id = x.ordine_id
       JOIN anagrafiche.billing_account b ON b.id = x.billing_account_id
       JOIN vendite.fatture f             ON f.id = (SELECT fattura_id FROM _t_fattura)),
    'ADMIN|ADMIN|ADMIN',
    '1. conto, ordine e fattura nascono col canale ADMIN'
);

-- =========================================================
-- 2) UPDATE BA canale_origine = valore corrente -> lives_ok
--    Il trigger usa IS DISTINCT FROM: stesso valore, nessun errore.
-- =========================================================
SELECT lives_ok(
    format('UPDATE anagrafiche.billing_account SET canale_origine = canale_origine WHERE id = %s',
           (SELECT billing_account_id FROM _t_ordine)),
    '2. UPDATE BA canale_origine=canale_origine (stesso valore) -> ok'
);

-- =========================================================
-- 3..5) Il canale non si cambia, su nessuna delle tre tabelle.
-- =========================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.billing_account SET canale_origine = ''PORTALE''::config.canale_origine WHERE id = %s',
        (SELECT billing_account_id FROM _t_ordine))),
    'E_CANALE_ORIGINE_IMMUTABILE',
    '3. UPDATE BA canale_origine ADMIN->PORTALE -> E_CANALE_ORIGINE_IMMUTABILE'
);

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.ordini SET canale_origine = ''SHOP''::config.canale_origine WHERE id = %s',
        (SELECT ordine_id FROM _t_ordine))),
    'E_CANALE_ORIGINE_IMMUTABILE',
    '4. UPDATE vendite.ordini canale ADMIN->SHOP -> E_CANALE_ORIGINE_IMMUTABILE'
);

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.fatture SET canale_origine = ''PORTALE''::config.canale_origine WHERE id = %s',
        (SELECT fattura_id FROM _t_fattura))),
    'E_CANALE_ORIGINE_IMMUTABILE',
    '5. UPDATE vendite.fatture canale ADMIN->PORTALE -> E_CANALE_ORIGINE_IMMUTABILE'
);

SELECT * FROM finish();
ROLLBACK;
