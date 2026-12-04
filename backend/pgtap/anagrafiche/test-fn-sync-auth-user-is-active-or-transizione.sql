-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: anagrafiche.fn_sync_auth_user_is_active — scenario transizionale
-- Riferimento:
--   - migration 20260420-10 (semantica OR multi-veste)
--   - trigger trg_identita_digitali_z90_sync_auth_user_active_upd
--     (migration 20260418-75)
--   - handoff 20260421: bug osservato in smoke §8.3.9 — UPDATE
--     identita 19 SET attivo=false ha portato auth_user.is_active=false
--     pur avendo un'altra veste del cliente ancora attiva.
--
-- Obiettivo diagnostico: riprodurre il caso transizionale "2 vesti
-- attive → spengo 1 → is_active deve restare true".
--
-- ⭐ Riscritto il 2026-12-04 (brief-db-accessi-area-clienti §5.10.5, punto
-- 10): le due vesti erano scritte a mano coi tipi CLIENTE_PORTALE e
-- SHOP_CUSTOMER, ritirati (il guard di coerenza le rifiuta con
-- E_RUOLO_APPLICATIVO_RITIRATO). Ora sono due vesti CLIENTE di due clienti
-- COSTRUITI (dbops.fn_pgtap_crea_cliente_ba, un conto su un'azienda), nate
-- dalla fixture dbops.fn_pgtap_crea_veste (la madre non e' eseguibile
-- dall'app) e spente con dbops.fn_pgtap_imposta_veste. Fino ad allora la
-- fixture cercava due clienti «liberi» fra i dati presenti, e senza
-- saltava i test.
--
-- Strategia: 1 auth_user fresco + 2 clienti costruiti, ognuno col suo
-- conto. Due vesti CLIENTE accese, verifico is_active=true via OR. Poi le
-- spengo una alla volta e verifico la soglia: finche' almeno una veste e'
-- utilizzabile, is_active resta true. Quando tutte sono spente, false.
--
-- Il trigger AFTER UPDATE OF attivo chiama gia' la sync; la chiamata
-- esplicita dopo ogni spegnimento funge da "assert di coerenza"
-- (idempotente).
--
-- Indice test (1..4):
--    1. Precondizione: 2 vesti CLIENTE accese sulla credenziale, ognuna
--       sulla sua azienda
--    2. Baseline: 2 vesti accese -> is_active=true
--    3. BUG KEY: spengo la veste #1, la #2 resta accesa -> is_active=true
--       (OR tiene)
--    4. Negativo: spengo anche la #2 -> is_active=false
--
-- BEGIN; + rollback implicito.
-- ------------------------------------------------------------

BEGIN;

-- Il contesto dell'operatore della fixture (le tabelle del cliente sono sotto
-- la row level security, anche per l'owner).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(4);

-- =========================================================
-- Fixture: un'azienda con l'operatore in sessione (il conto nasce legato
-- all'azienda di chi agisce), due clienti costruiti, una credenziale nuova.
-- =========================================================
CREATE TEMP TABLE _op AS
SELECT o.* FROM dbops.fn_pgtap_crea_emittente_operatore() o;

CREATE TEMP TABLE _cl1 AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('sync transizione uno') c;
CREATE TEMP TABLE _cl2 AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('sync transizione due') c;

CREATE TEMP TABLE _t_au (auth_user_id int);
DO $$
DECLARE
    v_id int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined
    )
    VALUES (
        '_pgtap_sync_transizione_' || substring(md5(clock_timestamp()::text) from 1 for 8),
        '!', false, false, false, '', '', '', now()
    )
    RETURNING id INTO v_id;
    INSERT INTO _t_au (auth_user_id) VALUES (v_id);
END
$$;

-- Le due vesti CLIENTE accese: l'azienda NULL prende quella dei conti del
-- ruolo (uno solo per cliente).
CREATE TEMP TABLE _vesti AS
SELECT 1 AS rn,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _t_au), _cl1.soggetto_ruolo_id,
                                 'CLIENTE'::config.ruolo_applicativo, NULL, true) AS identita_id
  FROM _cl1
UNION ALL
SELECT 2,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _t_au), _cl2.soggetto_ruolo_id,
                                 'CLIENTE'::config.ruolo_applicativo, NULL, true)
  FROM _cl2;

SELECT is(
    (SELECT count(*)::int
       FROM anagrafiche.identita_digitali idg
       JOIN _vesti v ON v.identita_id = idg.id
      WHERE idg.attivo
        AND idg.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo
        AND idg.emittente_soggetto_ruolo_id IS NOT NULL),
    2,
    '1. Precondizione: 2 vesti CLIENTE accese, ognuna con la sua azienda'
);

-- =========================================================
-- 2) Baseline: 2 vesti accese -> is_active=true
-- =========================================================
SELECT anagrafiche.fn_sync_auth_user_is_active((SELECT auth_user_id FROM _t_au));

SELECT is(
    (SELECT is_active FROM django.auth_user WHERE id = (SELECT auth_user_id FROM _t_au)),
    true,
    '2. Baseline: 2 vesti accese -> is_active=true'
);

-- =========================================================
-- 3) BUG KEY: spengo la veste #1, la #2 resta accesa e utilizzabile.
--    Se questo test fallisce, bug nella funzione o nel trigger.
-- =========================================================
SELECT dbops.fn_pgtap_imposta_veste(identita_id, jsonb_build_object('attivo', false))
  FROM _vesti WHERE rn = 1;

SELECT anagrafiche.fn_sync_auth_user_is_active((SELECT auth_user_id FROM _t_au));

SELECT is(
    (SELECT is_active FROM django.auth_user WHERE id = (SELECT auth_user_id FROM _t_au)),
    true,
    '3. BUG KEY: spenta 1 veste su 2 -> is_active=true (OR tiene)'
);

-- =========================================================
-- 4) Negativo: spengo anche la #2. Nessuna veste utilizzabile.
-- =========================================================
SELECT dbops.fn_pgtap_imposta_veste(identita_id, jsonb_build_object('attivo', false))
  FROM _vesti WHERE rn = 2;

SELECT anagrafiche.fn_sync_auth_user_is_active((SELECT auth_user_id FROM _t_au));

SELECT is(
    (SELECT is_active FROM django.auth_user WHERE id = (SELECT auth_user_id FROM _t_au)),
    false,
    '4. Negativo: spente entrambe -> is_active=false'
);

SELECT * FROM finish();
ROLLBACK;
