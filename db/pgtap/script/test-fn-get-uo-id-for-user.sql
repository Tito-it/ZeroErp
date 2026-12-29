-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_get_uo_id_for_user
-- Riferimento: 13.3.7 WIP multi-face-auth (helper risoluzione UO da
-- auth_user_id, catena identita_digitali -> soggetti_ruoli ->
-- risorse_umane -> unita_organizzativa_id).
--
-- Semantica attesa:
--   - auth_user_id inesistente -> NULL
--   - utente non operatore (es. CLIENTE) -> NULL
--   - utente operatore senza RU attiva / senza UO -> NULL
--   - utente operatore con RU attiva e UO -> integer UO id
--
-- rev 2026-12-20: la veste si giudica con script.fn_veste_utilizzabile e il
--   rapporto con le sue date (20261220-05, brief-db-revisione-script A1-1).
-- rev 2026-12-29: anche i casi 2-4 costruiscono i loro utenti (guida pgTAP, «Il
--   mondo si costruisce»): prima si cercavano, e senza si saltavano.
--
-- Indice test (1..7):
--    1. Utente auth_user_id inesistente -> NULL
--    2. Utente con la sola veste CLIENTE -> NULL
--    3. Utente OPERATORE col rapporto senza UO -> NULL
--    4. Due vesti, CLIENTE e OPERATORE -> la UO della veste OPERATORE
--    5. Operatore costruito, veste e rapporto in corso, UO assegnata -> la UO
--    6. La stessa veste scaduta ieri (valido_al) -> NULL
--    7. Lo stesso rapporto chiuso ieri (valido_al) -> NULL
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

SELECT plan(7);

-- =========================================================
-- 1) auth_user_id inesistente -> NULL
-- =========================================================
SELECT is(
    script.fn_get_uo_id_for_user(
        (SELECT COALESCE(MAX(id), 0) + 999999 FROM django.auth_user)
    ),
    NULL::integer,
    '1. auth_user_id inesistente -> NULL'
);

-- =========================================================
-- 2..4) Il filtro sulla veste
-- =========================================================
-- CLI: una credenziale nuova con la sola veste CLIENTE. OP: un operatore umano.
CREATE TEMP TABLE _uo AS SELECT id FROM config.unita_organizzative ORDER BY id LIMIT 1;
CREATE TEMP TABLE _c AS SELECT * FROM dbops.fn_pgtap_crea_cliente('uo per utente');
CREATE TEMP TABLE _cli AS
WITH ins AS (
    INSERT INTO django.auth_user
        (username, password, is_active, is_staff, is_superuser, first_name, last_name, email, date_joined)
    VALUES ('_pgtap_uo_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id
)
SELECT id AS auth_user_id FROM ins;
SELECT dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cli), (SELECT soggetto_ruolo_id FROM _c),
                                 'CLIENTE', NULL, true);
CREATE TEMP TABLE _op1 AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('PGT-UO-SENZA');

SELECT is(
    (SELECT string_agg(i.ruolo_applicativo::text, ',') FROM anagrafiche.identita_digitali i
      WHERE i.auth_user_id = (SELECT auth_user_id FROM _cli) AND i.attivo)
        || '/' || coalesce(script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _cli))::text, 'NULL'),
    'CLIENTE/NULL',
    '2. Utente con la sola veste CLIENTE -> NULL');

SELECT is(
    (SELECT count(*) FILTER (WHERE ru.attivo AND ru.unita_organizzativa_id IS NULL)
       FROM anagrafiche.risorse_umane ru WHERE ru.id = (SELECT risorsa_umana_id FROM _op1))
        || '/' || coalesce(script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _op1))::text, 'NULL'),
    '1/NULL',
    '3. Utente OPERATORE col rapporto in corso ma senza UO -> NULL');

-- La stessa persona anche cliente: la risposta resta quella della veste OPERATORE.
UPDATE anagrafiche.risorse_umane SET unita_organizzativa_id = (SELECT id FROM _uo)
 WHERE id = (SELECT risorsa_umana_id FROM _op1);
SELECT dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _op1), (SELECT soggetto_ruolo_id FROM _c),
                                 'CLIENTE', NULL, true);
SELECT is(
    script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _op1)),
    (SELECT id FROM _uo),
    '4. Utente con le vesti CLIENTE e OPERATORE -> la UO della veste OPERATORE');

-- =========================================================
-- 5..7) Operatore costruito: la veste e il rapporto nelle loro date
-- =========================================================
-- La fixture non apre il contesto e lascia i vincoli IMMEDIATE; cio' che
-- scrive si legge in un'istruzione separata.
CREATE TEMP TABLE _op AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('PGT-UO-VESTE');
UPDATE anagrafiche.risorse_umane
   SET unita_organizzativa_id = (SELECT id FROM _uo)
 WHERE id = (SELECT risorsa_umana_id FROM _op);

SELECT is(
    script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _op)),
    (SELECT id FROM _uo),
    '5. Operatore con veste utilizzabile e rapporto in corso: la UO del rapporto');

SAVEPOINT veste_scaduta;
-- L'app non aggiorna identita_digitali: la veste si invecchia dalla fixture.
SELECT dbops.fn_pgtap_imposta_veste(
    (SELECT identita_id FROM _op),
    jsonb_build_object('valido_dal', script.fn_data_operativa() - 10,
                       'valido_al',  script.fn_data_operativa() - 1));

SELECT is(
    script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _op)),
    NULL::integer,
    '6. La veste OPERATORE scaduta ieri (attivo resta true): NULL, la veste non e'' utilizzabile');
ROLLBACK TO SAVEPOINT veste_scaduta;

UPDATE anagrafiche.risorse_umane
   SET valido_dal = script.fn_data_operativa() - 10,
       valido_al  = script.fn_data_operativa() - 1
 WHERE id = (SELECT risorsa_umana_id FROM _op);

SELECT is(
    script.fn_get_uo_id_for_user((SELECT auth_user_id FROM _op)),
    NULL::integer,
    '7. Il rapporto chiuso ieri (attivo resta true): NULL, un rapporto chiuso non porta una UO');

SELECT * FROM finish();
ROLLBACK;
