-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: emittenti fiscali + mapping billing_account + default
--
-- Elenco test:
-- 2) Creato soggetto PG 1 di supporto
-- 3) Creato soggetto PG 2 di supporto
-- 4) Esiste il ruolo EF in config.tipi_ruoli
-- 5) Creato/recuperato ruolo EF per soggetto 1
-- 6) Inserito emittente fiscale 1
-- 7) Esiste esattamente un emittente di default nel mapping
-- 8) Il billing_account nasce collegato a un'azienda
-- 9) L'azienda del billing_account e' quella del suo collegamento
-- 10) Creato/recuperato ruolo EF per soggetto 2
-- 11) Inserito emittente fiscale 2
-- 12) Cambio d'azienda del BA senza documenti: si MODIFICA il collegamento
-- 13) La funzione emittente risponde l'azienda nuova
--
-- ⭐ rev 2026-11-26 (brief-db-revisione-anagrafiche §24.5, 20261126-27 … -33):
--   ogni BA ha sempre il suo collegamento, e il collegamento non si cancella.
--   I test 8, 9, 12, 13 costruivano un BA scollegato (cancellandone il
--   collegamento) e provavano il ripiego sulla predefinita: il caso non puo'
--   piu' nascere, e provano il contratto nuovo.
-- 14) Blocco disattivazione emittente con mapping
-- 15) Un ruolo che non e' EF non diventa un emittente (E_SOGGETTI_RUOLI)
--
-- ⭐ rev 2026-11-27 (brief-db-revisione-anagrafiche §25.9, D-T8b-4): il 15. Il
--   guard di ruolo dell'emittente (trgfn_emittenti_fiscali_guard_ruolo_emi_fis)
--   non aveva un test del rifiuto.
--
-- rev 2026-12-29: soggetti, ruoli e billing account dai builder (guida pgTAP, «Il mondo si
--   costruisce»). Prima i due soggetti nascevano senza l'indirizzo obbligatorio e il file
--   rinunciava ai vincoli differiti; il conto si prendeva dai dati. Il vecchio 1 controllava
--   solo il catalogo di quella fixture: la numerazione parte dal 2.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(14);

-- Le sigle emittente hanno una FORMA vincolata (chk_emittenti_fiscali_codice_forma):
--   maiuscole e cifre, 2..10 caratteri, niente trattino — la sigla entra nel codice commessa
--   `CMM-<sigla>-<anno>-<numero>`, che si legge separando sul trattino.
CREATE TEMP TABLE tmp_costanti_ef AS
SELECT 'pgtap_emittenti_fiscali'::text AS test_scope,
       ('EF' || right(x.ts, 8))::text  AS codice_ef1,
       ('EG' || right(x.ts, 8))::text  AS codice_ef2
  FROM (SELECT to_char(clock_timestamp(), 'YYYYMMDDHH24MISSMS') AS ts) x;

-- ============================================================
-- 2-3) Due persone giuridiche complete (dati societari, contatti, indirizzi)
-- ============================================================
CREATE TEMP TABLE tmp_soggetto_1 AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Emittente soggetto 1') AS soggetto_id;
SELECT ok((SELECT soggetto_id IS NOT NULL FROM tmp_soggetto_1), 'Creato soggetto PG 1 di supporto');

CREATE TEMP TABLE tmp_soggetto_2 AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Emittente soggetto 2') AS soggetto_id;
SELECT ok((SELECT soggetto_id IS NOT NULL FROM tmp_soggetto_2), 'Creato soggetto PG 2 di supporto');

-- ============================================================
-- 4) Ruolo EF presente
-- ============================================================
CREATE TEMP TABLE tmp_ruolo_ef AS
SELECT id AS tipo_ruolo_id
FROM config.tipi_ruoli
WHERE codice_interno = 'EF';

SELECT ok(
    (SELECT count(*) FROM tmp_ruolo_ef) = 1,
    'Esiste il ruolo EF in config.tipi_ruoli'
);

-- ============================================================
-- 5) Ruolo EF per soggetto 1
-- ============================================================
CREATE TEMP TABLE tmp_ef_role_1 AS
SELECT
    dbops.fn_pgtap_crea_soggetto_ruolo(
        (SELECT soggetto_id FROM tmp_soggetto_1), 'EF') AS soggetto_ruolo_id;

SELECT ok(
    (SELECT soggetto_ruolo_id FROM tmp_ef_role_1) IS NOT NULL,
    'Creato/recuperato ruolo EF per soggetto 1'
);

-- ============================================================
-- 6) Inserimento emittente fiscale 1
-- ============================================================
CREATE TEMP TABLE tmp_emittente_1 AS
WITH ins_emittente AS (
    -- `descrizione` non esiste piu' (cantiere emittente, Fase 4 /
    -- 20260802-22): la denominazione viene dalla ragione sociale del
    -- soggetto associato, che questa fixture crea gia'.
    INSERT INTO anagrafiche.emittenti_fiscali (
        soggetto_ruolo_id,
        codice,
        brand_meta
    )
    SELECT
        r.soggetto_ruolo_id,
        k.codice_ef1,
        jsonb_build_object('test_scope', k.test_scope)
    FROM tmp_ef_role_1 r,
         tmp_costanti_ef k
    RETURNING id, soggetto_ruolo_id
)
SELECT id FROM ins_emittente;

SELECT is(
    (SELECT count(*)::int FROM tmp_emittente_1),
    1,
    'Inserito emittente fiscale 1'
);

-- ============================================================
-- 7) Verifica default mapping (1 solo)
-- ============================================================
SELECT is(
    (SELECT count(*)::int
       FROM anagrafiche.emittenti_fiscali_billing_account
      WHERE is_default = true),
    1,
    'Esiste esattamente un emittente di default nel mapping'
);

-- ============================================================
-- 8) Un billing account nuovo nasce collegato all'azienda di chi agisce
--    ⚠️ Nuovo, quindi senza storia: il cambio d'azienda del test 12 e' ancora
--    ammesso (anagrafiche.trgfn_efba_guard_storia_emittente lo vieta a chi ha
--    gia' fatturato o ha lavoro in commessa).
--    rev 2026-12-29: il cliente e il conto li costruisce il builder; prima il
--    soggetto si prendeva dal primo conto del database, e senza i test 8, 9 e
--    12-14 si saltavano.
-- ============================================================
CREATE TEMP TABLE tmp_ba_no_map AS
SELECT c.billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('emittenti fiscali') c;

SELECT is(
    (SELECT m.emittente_soggetto_ruolo_id
       FROM anagrafiche.emittenti_fiscali_billing_account m
       JOIN tmp_ba_no_map t ON t.billing_account_id = m.billing_account_id),
    script.fn_pgtap_emittente_sr_operatore(),
    'Il billing_account nasce collegato all''azienda di chi lo crea');

-- ============================================================
-- 9) Fallback funzione emittente (default)
-- ============================================================
SELECT is(
        anagrafiche.fn_get_emittente_fiscale_id((SELECT billing_account_id FROM tmp_ba_no_map)),
        (SELECT m.emittente_soggetto_ruolo_id::bigint
           FROM anagrafiche.emittenti_fiscali_billing_account m
           JOIN tmp_ba_no_map t ON t.billing_account_id = m.billing_account_id),
        'L''azienda del billing_account e'' quella del suo collegamento');

-- ============================================================
-- 10) Ruolo EF per soggetto 2
-- ============================================================
CREATE TEMP TABLE tmp_ef_role_2 AS
SELECT
    dbops.fn_pgtap_crea_soggetto_ruolo(
        (SELECT soggetto_id FROM tmp_soggetto_2), 'EF') AS soggetto_ruolo_id;

SELECT ok(
    (SELECT soggetto_ruolo_id FROM tmp_ef_role_2) IS NOT NULL,
    'Creato/recuperato ruolo EF per soggetto 2'
);

-- ============================================================
-- 11) Inserimento emittente fiscale 2
-- ============================================================
CREATE TEMP TABLE tmp_emittente_2 AS
WITH ins_emittente AS (
    -- Vedi la nota sull'emittente 1: niente piu' `descrizione`.
    INSERT INTO anagrafiche.emittenti_fiscali (
        soggetto_ruolo_id,
        codice,
        brand_meta
    )
    SELECT
        r.soggetto_ruolo_id,
        k.codice_ef2,
        jsonb_build_object('test_scope', k.test_scope)
    FROM tmp_ef_role_2 r,
         tmp_costanti_ef k
    RETURNING id, soggetto_ruolo_id
)
SELECT id FROM ins_emittente;

SELECT is(
    (SELECT count(*)::int FROM tmp_emittente_2),
    1,
    'Inserito emittente fiscale 2'
);

-- L'azienda 2 gestisce la utility del conto: senza, il conto non le si puo' collegare
--   (fk_emittenti_fiscali_ba_utility_gestita, differita: prima il file non la vedeva).
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
SELECT r.soggetto_ruolo_id, ba.utility_id
  FROM tmp_ef_role_2 r, tmp_ba_no_map t
  JOIN anagrafiche.billing_account ba ON ba.id = t.billing_account_id
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO NOTHING;

-- ============================================================
-- 12) Cambio d'azienda del BA senza documenti: si modifica il collegamento
-- ============================================================
CREATE TEMP TABLE tmp_map_ba AS
WITH upd AS (
    UPDATE anagrafiche.emittenti_fiscali_billing_account m
       SET emittente_soggetto_ruolo_id = r.soggetto_ruolo_id,
           meta = jsonb_build_object('test_scope', k.test_scope)
      FROM tmp_ba_no_map b,
           tmp_ef_role_2 r,
           tmp_costanti_ef k
     WHERE m.billing_account_id = b.billing_account_id
    RETURNING m.id
)
SELECT id FROM upd;

SELECT is(
        (SELECT count(*)::int FROM tmp_map_ba),
        1,
        'Cambio d''azienda del BA senza documenti: modificato il collegamento');

-- ============================================================
-- 13) Verifica override funzione emittente
-- ============================================================
SELECT is(
        anagrafiche.fn_get_emittente_fiscale_id((SELECT billing_account_id FROM tmp_ba_no_map)),
        (SELECT soggetto_ruolo_id::bigint FROM tmp_ef_role_2),
        'La funzione emittente risponde l''azienda nuova del collegamento');

-- ============================================================
-- 14) Blocco disattivazione emittente con mapping
-- ============================================================
-- E' il collegamento del test 12 a rendere l'emittente non disattivabile.
-- ⚠️ Anche la utility gestita la bloccherebbe, con lo stesso codice: accanto al rifiuto si
--   chiede al trigger del collegamento se vede la sua figlia (lo stesso lettore che usa lui).
SELECT is(
    dbops.fn_pgtap_codice_errore(
        'UPDATE anagrafiche.emittenti_fiscali SET attivo = false WHERE id = (SELECT id FROM tmp_emittente_2)')
    || '/' ||
    (SELECT string_agg(f.presenti::text, ',')
       FROM pg_trigger t,
            LATERAL dbops.fn_trigger_figlie_presenti(
                t.tgrelid, t.tgname, (SELECT soggetto_ruolo_id::text FROM tmp_ef_role_2)) f
      WHERE t.tgrelid = 'anagrafiche.emittenti_fiscali'::regclass
        AND pg_get_triggerdef(t.oid) LIKE '%trgfn_prevent_deactivate_if_children(''anagrafiche'', ''emittenti_fiscali_billing_account''%'),
    'E_ATTIVO_BLOCK_SI_RITIRA/true',
    'Blocco disattivazione emittente con mapping BA');

-- ============================================================
-- 15) Un ruolo che non e' EF non diventa un emittente
-- ============================================================
-- Il soggetto 2 prende un secondo ruolo, VENDITORE: e' un ruolo vero, ma non
-- quello di un'azienda che fattura.
CREATE TEMP TABLE tmp_ruolo_non_ef AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo((SELECT soggetto_id FROM tmp_soggetto_2), 'VE') AS soggetto_ruolo_id;

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$INSERT INTO anagrafiche.emittenti_fiscali (soggetto_ruolo_id, codice, brand_meta)
          VALUES (%s, %L, %L::jsonb)$$,
        (SELECT soggetto_ruolo_id FROM tmp_ruolo_non_ef),
        'EH' || right((SELECT codice_ef1 FROM tmp_costanti_ef), 8),
        jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti_ef))::text)),
    'E_SOGGETTI_RUOLI',
    '15) un ruolo che non e'' EF non diventa un emittente: E_SOGGETTI_RUOLI');

SELECT * FROM finish();
ROLLBACK;
