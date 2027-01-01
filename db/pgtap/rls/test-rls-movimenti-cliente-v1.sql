-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE … FORCE ROW LEVEL SECURITY, locale alla
--   transazione: e' il FORCE a rendere il proprietario soggetto alle policy. E la
--   fixture costruisce DUE aziende: un operatore dentro un perimetro non potrebbe.
-- pgTAP test FUNZIONALE RLS — la veste CLIENTE sui movimenti delle sue fatture
--       (changeSet 20261214-97)
--
-- Elenco test (plan 9):
--  1) Struttura: una policy per veste, e quella del cliente e' di sola lettura
--  2) L'operatore di A vede il movimento di A e non quello di B
--  3) ⭐ Il cliente di A vede il movimento della sua fattura
--  4) ⛔ ...e non quello del cliente di B
--  5) ⭐ ...e il saldo della sua fattura e della sua rata e' quello vero
--  6) In lavorazione per il cliente e' zero: le righe contabili restano interne
--  7) ⛔ Un movimento da attribuire, senza fattura, il cliente non lo vede
--  8) ⛔ Senza veste non si vede niente
--  9) ⛔ Il movimento di una sua fattura NON ANCORA INVIATA il cliente non lo
--     vede: la fattura per lui non c'e' ancora, e con lei cio' che le sta sotto
--     (script.fn_scope_fattura_letta_dal_cliente). L'operatore lo vede
--
-- Scopo:
--  - la veste cliente vedeva fatture e rate e nessun movimento, e i saldi le
--    rispondevano che niente era pagato: il 5 e' il caso da cui nasce la policy;
--  - il 6 dichiara cio' che resta diverso fra le due vesti;
--  - le due fatture della fixture sono inviate (dbops.fn_pgtap_fattura_inviata):
--    e' la fattura che il cliente legge. La terza, di A, resta non inviata (9).
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(9);

-- ============================================================
-- I due mondi
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE _clienti AS
SELECT m.lato, m.soggetto_ruolo_id AS emittente_sr_id, m.auth_user_id, c.*
  FROM _mondi m
  CROSS JOIN LATERAL dbops.fn_pgtap_crea_cliente_ba(
      'RLS movimenti ' || m.lato, NULL, m.soggetto_ruolo_id) c;

CREATE TEMP TABLE _fatture AS
WITH f AS (
    INSERT INTO vendite.fatture
        (registro_id, emittente_soggetto_ruolo_id, billing_account_id, valuta_id, totale_a_pagare)
    SELECT script.fn_pgtap_registro_fattura(c.emittente_sr_id), c.emittente_sr_id,
           c.billing_account_id, vendite.fn_get_valuta_id(c.billing_account_id, c.emittente_sr_id), 100.00
      FROM _clienti c
    RETURNING id, billing_account_id
)
SELECT c.lato, f.id AS fattura_id, f.billing_account_id
  FROM f JOIN _clienti c ON c.billing_account_id = f.billing_account_id;

-- Le due fatture partono: il cliente legge la fattura inviata.
DO $inviate$ BEGIN PERFORM dbops.fn_pgtap_fattura_inviata(f.fattura_id) FROM _fatture f; END $inviate$;

-- Una terza fattura, di A, che non parte: ha un movimento registrato anche lei (test 9).
CREATE TEMP TABLE _non_inviata AS
WITH f AS (
    INSERT INTO vendite.fatture
        (registro_id, emittente_soggetto_ruolo_id, billing_account_id, valuta_id, totale_a_pagare)
    SELECT script.fn_pgtap_registro_fattura(c.emittente_sr_id), c.emittente_sr_id,
           c.billing_account_id, vendite.fn_get_valuta_id(c.billing_account_id, c.emittente_sr_id), 100.00
      FROM _clienti c WHERE c.lato = 'A'
    RETURNING id, billing_account_id
)
SELECT f.id AS fattura_id, f.billing_account_id FROM f;

CREATE TEMP TABLE _rate AS
WITH s AS (
    INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo)
    SELECT f.fattura_id, 1, script.fn_data_operativa() + 30, 100.00 FROM _fatture f
    RETURNING id, fattura_id
)
SELECT f.lato, s.id AS scadenza_id FROM s JOIN _fatture f ON f.fattura_id = s.fattura_id;

-- Sessanta euro registrati su ognuna delle tre, e venti ancora in lavorazione su quella di A.
DO $mov$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
    jsonb_build_object('fattura_id', f.fattura_id,
                       'billing_account_id', f.billing_account_id,
                       'centro_riscossione_id', (SELECT c.id FROM pagamenti.centri_riscossione c
                                                  WHERE c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1),
                       'data_effettiva', script.fn_data_operativa(),
                       'data_registrazione', script.fn_data_operativa(),
                       'importo', 60.00))
  FROM (SELECT fattura_id, billing_account_id FROM _fatture
        UNION ALL
        SELECT fattura_id, billing_account_id FROM _non_inviata) f; END $mov$;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _clienti WHERE lato = 'A')); END $ctx$;

CREATE TEMP TABLE _distinta AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                 WHERE c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1),
    p_data_contabile        => script.fn_data_operativa(),
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => '{}'::jsonb,
    p_origine               => 'MANUALE') AS contabile_id;

CREATE TEMP TABLE _righe AS
SELECT v.ruolo,
       (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
            'contabile_id', (SELECT contabile_id FROM _distinta),
            'data_pagamento', script.fn_data_operativa(),
            'importo', v.importo,
            'fattura_id', CASE WHEN v.ruolo = 'DICHIARATA' THEN f.fattura_id END,
            'billing_account_id', CASE WHEN v.ruolo = 'DICHIARATA' THEN f.billing_account_id END,
            'stato_id', (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
                          WHERE s.codice_interno = CASE WHEN v.ruolo = 'DICHIARATA'
                                                        THEN 'ABBINATA' ELSE 'SOSPESA' END)))
        ->> 'id')::bigint AS riga_id
  FROM (VALUES ('DICHIARATA', 20.00), ('SENZA_FATTURA', 7.00)) AS v(ruolo, importo)
 CROSS JOIN (SELECT * FROM _fatture WHERE lato = 'A') f;

-- Il movimento da attribuire nasce da una riga SOSPESA, e non ha fattura.
CREATE TEMP TABLE _da_attribuire AS
SELECT (dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
            jsonb_build_object('contabile_riga_id', r.riga_id,
                               'data_effettiva', script.fn_data_operativa(),
                               'data_registrazione', script.fn_data_operativa(),
                               'importo', 7.00)) ->> 'id')::bigint AS movimento_id
  FROM _righe r WHERE r.ruolo = 'SENZA_FATTURA';

-- Le vesti del portale.
CREATE TEMP TABLE _portale (lato text, identita_id bigint);

DO $portale$
DECLARE
    c    record;
    v_u  integer;
BEGIN
    FOR c IN SELECT lato, soggetto_ruolo_id FROM _clienti LOOP
        INSERT INTO django.auth_user
            (username, password, is_active, is_staff, is_superuser,
             first_name, last_name, email, date_joined)
        VALUES ('_pgtap_rls_mov_' || c.lato || '_'
                    || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_u;

        INSERT INTO _portale
        VALUES (c.lato, dbops.fn_pgtap_crea_veste(v_u, c.soggetto_ruolo_id, 'CLIENTE', NULL, true));
    END LOOP;
END
$portale$;

-- ============================================================
-- 1) La struttura
-- ============================================================
SELECT is(
    (SELECT string_agg(p.polname || ' ' || p.polcmd::text, ', ' ORDER BY p.polname)
       FROM pg_policy p WHERE p.polrelid = 'pagamenti.vendite_movimenti'::regclass),
    'rls_vendite_movimenti_ba_ownership r, rls_vendite_movimenti_ef_whitelist *',
    '1) Una policy per veste, e quella del cliente e'' di sola lettura'
);

-- ============================================================
-- Il perimetro, esercitato
-- ============================================================
ALTER TABLE vendite.fatture                   FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.fatture_scadenze          FORCE ROW LEVEL SECURITY;
ALTER TABLE pagamenti.vendite_movimenti       FORCE ROW LEVEL SECURITY;
ALTER TABLE pagamenti.vendite_contabili_righe FORCE ROW LEVEL SECURITY;
ALTER TABLE pagamenti.vendite_contabili       FORCE ROW LEVEL SECURITY;

CREATE FUNCTION pg_temp.movimenti() RETURNS text LANGUAGE sql AS $$
    SELECT format('A=%s B=%s da attribuire=%s',
                  count(*) FILTER (WHERE m.fattura_id = (SELECT fattura_id FROM _fatture WHERE lato = 'A')),
                  count(*) FILTER (WHERE m.fattura_id = (SELECT fattura_id FROM _fatture WHERE lato = 'B')),
                  count(*) FILTER (WHERE m.id = (SELECT movimento_id FROM _da_attribuire)))
      FROM pagamenti.vendite_movimenti m
$$;

CREATE FUNCTION pg_temp.movimenti_non_inviata() RETURNS text LANGUAGE sql AS $$
    SELECT count(*)::text FROM pagamenti.vendite_movimenti m
     WHERE m.fattura_id = (SELECT fattura_id FROM _non_inviata)
$$;

CREATE TEMP TABLE _esiti (veste text, misura text, valore text);

-- ---------- veste OPERATORE di A ----------
INSERT INTO _esiti SELECT 'OPERATORE', 'movimenti', pg_temp.movimenti();
INSERT INTO _esiti SELECT 'OPERATORE', 'non_inviata', pg_temp.movimenti_non_inviata();
INSERT INTO _esiti
SELECT 'OPERATORE', 'in_lavorazione', round(s.in_lavorazione, 2)::text
  FROM pagamenti.fn_get_saldo_fattura((SELECT fattura_id FROM _fatture WHERE lato = 'A')) s;

-- ---------- veste CLIENTE di A ----------
DO $veste$ BEGIN
    PERFORM set_config('app.current_user_id', '', true);
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_identita_id',
                       (SELECT identita_id FROM _portale WHERE lato = 'A')::text, true);
END $veste$;

INSERT INTO _esiti SELECT 'CLIENTE', 'movimenti', pg_temp.movimenti();
INSERT INTO _esiti SELECT 'CLIENTE', 'non_inviata', pg_temp.movimenti_non_inviata();
INSERT INTO _esiti
SELECT 'CLIENTE', 'saldi', round(s.saldo, 2) || ' / ' || round(k.saldo, 2)
  FROM pagamenti.fn_get_saldo_fattura((SELECT fattura_id FROM _fatture WHERE lato = 'A')) s,
       pagamenti.fn_get_saldi_rate(ARRAY[(SELECT scadenza_id FROM _rate WHERE lato = 'A')]) k;
INSERT INTO _esiti
SELECT 'CLIENTE', 'in_lavorazione', round(s.in_lavorazione, 2)::text
  FROM pagamenti.fn_get_saldo_fattura((SELECT fattura_id FROM _fatture WHERE lato = 'A')) s;

-- ---------- nessuna veste ----------
DO $veste$ BEGIN
    PERFORM set_config('app.ruolo_applicativo', '', true);
    PERFORM set_config('app.current_identita_id', '', true);
END $veste$;

INSERT INTO _esiti SELECT 'NESSUNA', 'movimenti', pg_temp.movimenti();

ALTER TABLE pagamenti.vendite_contabili       NO FORCE ROW LEVEL SECURITY;
ALTER TABLE pagamenti.vendite_contabili_righe NO FORCE ROW LEVEL SECURITY;
ALTER TABLE pagamenti.vendite_movimenti       NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.fatture_scadenze          NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.fatture                   NO FORCE ROW LEVEL SECURITY;

CREATE FUNCTION pg_temp.esito(p_veste text, p_misura text) RETURNS text LANGUAGE sql AS $$
    SELECT e.valore FROM _esiti e WHERE e.veste = p_veste AND e.misura = p_misura
$$;

SELECT is(pg_temp.esito('OPERATORE', 'movimenti'), 'A=1 B=0 da attribuire=1',
          '2) L''operatore di A vede il movimento di A e quello da attribuire della sua distinta, non quello di B');

SELECT ok(pg_temp.esito('CLIENTE', 'movimenti') LIKE 'A=1 %',
          '3) Il cliente di A vede il movimento della sua fattura');

SELECT ok(pg_temp.esito('CLIENTE', 'movimenti') LIKE '% B=0 %',
          '4) ...e non quello del cliente di un''altra azienda');

SELECT is(pg_temp.esito('CLIENTE', 'saldi'), '40.00 / 40.00',
          '5) Il saldo che legge, della fattura e della rata, e'' quello vero: 100 meno 60');

SELECT is(pg_temp.esito('OPERATORE', 'in_lavorazione') || ' / ' || pg_temp.esito('CLIENTE', 'in_lavorazione'),
          '20.00 / 0.00',
          '6) In lavorazione: venti per l''operatore, zero per il cliente, che le righe contabili non le vede');

SELECT ok(pg_temp.esito('CLIENTE', 'movimenti') LIKE '% da attribuire=0',
          '7) Un movimento senza fattura non e'' di nessun cliente, e non si vede');

SELECT is(pg_temp.esito('NESSUNA', 'movimenti'), 'A=0 B=0 da attribuire=0',
          '8) Senza veste non si vede niente');

SELECT is(pg_temp.esito('OPERATORE', 'non_inviata') || ' / ' || pg_temp.esito('CLIENTE', 'non_inviata'),
          '1 / 0',
          '9) Il movimento di una fattura non ancora inviata: l''operatore lo vede, il cliente no');

SELECT * FROM finish();
ROLLBACK;
