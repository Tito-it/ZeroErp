-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova le sessioni di due vesti dello stesso
--   cliente: il contesto lo imposta a mano, una veste alla volta.
-- pgTAP test FUNZIONALE RLS — il perimetro del cliente e' per azienda
--   script.fn_get_identita_ba_perimetro (20261203-28): i conti della veste
--   CLIENTE utilizzabile, quelli del suo cliente con l'azienda della veste;
--   le policy del cliente sul conto (20261203-32).
--   Brief: brief-db-accessi-area-clienti §5.10.2 (D-VA-1 a, D-VC-3), §5.13
--   (lotti B e G).
--
-- ⭐ IL PUNTO DI QUESTO FILE. Lo stesso cliente ha un conto su A e uno su B
--   (dbops.fn_pgtap_crea_cliente_ba col quarto parametro, 20261204-05), e la
--   stessa credenziale una veste su ciascuna azienda. Dalla veste su A il conto
--   su B non si vede, e viceversa: il cliente entra dalla porta di un'azienda e
--   vede quell'azienda.
--
-- ⛔ GIRA COME APPLICAZIONE: da proprietario la RLS non scatta, e le
--   asserzioni 2, 3 e 5 sono verdi o rosse per costruzione. Il perimetro (1, 4) e'
--   una funzione SECURITY DEFINER, e risponde uguale da ogni ruolo.
--
-- Elenco test (plan 5):
--    1) il perimetro: la veste su A ha il conto su A, quella su B il conto su B
--    2) la policy del conto: dalla veste su A si vede il conto su A, non quello su B
--    3) dalla veste su B il conto su B, non quello su A
--    4) una veste spenta non ha perimetro (NULL)
--    5) ⛔ e dalla veste spenta non si vede nessuno dei due
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(5);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Il cliente: il conto su A dall'operatore di A, quello su B dall'operatore di B.
CREATE TEMP TABLE _conti (lato text, soggetto_ruolo_id bigint, billing_account_id bigint);
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'A')); END $ctx$;
INSERT INTO _conti
SELECT 'A', c.soggetto_ruolo_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Perimetro per azienda', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A')) c;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondi WHERE lato = 'B')); END $ctx$;
INSERT INTO _conti
SELECT 'B', c.soggetto_ruolo_id, c.billing_account_id
  FROM dbops.fn_pgtap_crea_cliente_ba('Perimetro per azienda', NULL,
           (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
           (SELECT soggetto_ruolo_id FROM _conti WHERE lato = 'A')) c;
SET CONSTRAINTS ALL IMMEDIATE;

-- La credenziale, con una veste per azienda.
CREATE TEMP TABLE _cred AS SELECT NULL::int AS auth_user_id;
DO $cred$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined)
    VALUES ('_pgtap_perimetro_az_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    UPDATE _cred SET auth_user_id = v_au;
END
$cred$;

CREATE TEMP TABLE _vesti AS
SELECT m.lato,
       dbops.fn_pgtap_crea_veste((SELECT auth_user_id FROM _cred),
                                 (SELECT soggetto_ruolo_id FROM _conti WHERE lato = 'A'),
                                 'CLIENTE', m.soggetto_ruolo_id, true) AS id
  FROM _mondi m;

-- I conti del cliente che la sessione della veste p_lato vede: A, B o vuoto.
CREATE OR REPLACE FUNCTION pg_temp.conti_visti(p_lato text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_esito text;
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_identita_id', (SELECT v.id FROM _vesti v WHERE v.lato = p_lato)::text, true);
    PERFORM set_config('app.current_user_id', (SELECT c.auth_user_id FROM _cred c)::text, true);
    PERFORM set_config('app.current_emittente_id', '', true);
    SELECT coalesce(string_agg(k.lato, ',' ORDER BY k.lato), '') INTO v_esito
      FROM _conti k
     WHERE EXISTS (SELECT 1 FROM anagrafiche.billing_account ba WHERE ba.id = k.billing_account_id);
    PERFORM set_config('app.ruolo_applicativo', '', true);
    PERFORM set_config('app.current_identita_id', '', true);
    PERFORM set_config('app.current_user_id', '', true);
    RETURN v_esito;
END $$;

-- ============================================================
-- 1 Il perimetro
-- ============================================================
SELECT is(
    (SELECT string_agg(v.lato || '=' || coalesce(
                (SELECT string_agg(k.lato, ',' ORDER BY k.lato) FROM _conti k
                  WHERE k.billing_account_id = ANY (script.fn_get_identita_ba_perimetro(v.id))), '-'),
            ';' ORDER BY v.lato)
       FROM _vesti v),
    'A=A;B=B',
    '1. la veste su A ha il conto su A, quella su B il conto su B');

-- ============================================================
-- 2-3 La policy del conto
-- ============================================================
SELECT is(pg_temp.conti_visti('A'), 'A', '2. dalla veste su A si vede il conto su A, non quello su B');
SELECT is(pg_temp.conti_visti('B'), 'B', '3. dalla veste su B si vede il conto su B, non quello su A');

-- ============================================================
-- 4-5 La veste spenta (in coda: cambia lo stato della veste)
-- ============================================================
-- ⛔ Dalla porta di fixture, non con un UPDATE: il runner e' l'applicazione, che
--   su identita_digitali non ha UPDATE (le vesti le scrivono i verbi).
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _vesti WHERE lato = 'A'),
                                    jsonb_build_object('attivo', false));

SELECT is(script.fn_get_identita_ba_perimetro((SELECT id FROM _vesti WHERE lato = 'A')), NULL::bigint[],
    '4. una veste spenta non ha perimetro');

SELECT is(pg_temp.conti_visti('A'), '', '5. dalla veste spenta non si vede nessun conto');

SELECT * FROM finish();
ROLLBACK;
