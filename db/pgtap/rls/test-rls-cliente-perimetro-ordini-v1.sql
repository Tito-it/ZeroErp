-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova la veste CLIENTE, non l'operatore: il
--   contesto lo imposta a mano dentro il blocco $perimetro$, con l'identita' costruita.
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE … FORCE ROW LEVEL SECURITY, locale alla
--   transazione — e' il FORCE a rendere l'owner soggetto alle policy. E la
--   fixture costruisce DUE aziende e una veste cliente: un operatore dentro un
--   perimetro non potrebbe crearle. Stesso criterio di rls/test-rls-ordini-satelliti.
-- pgTAP test FUNZIONALE RLS — la veste CLIENTE vede i PROPRI ordini
-- rev 2026-10-25 (brief-db-pgtap-reso-costruito, giro D-4): l'ordine in bozza con la riga di
--   ciascun cliente da dbops.fn_pgtap_crea_ordine_con_righe (DRAFT, 1 x 100), un'azienda alla
--   volta sotto il contesto del suo operatore (il builder verifica che il BA sia dell'azienda di
--   chi agisce); poi il contesto si richiude, come prima della fixture.
--   Brief: brief-db-perimetro-una-volta-famiglie-residue §7 (giro 3),
--   changeSet 20261021-33..-36.
--
-- ⭐ IL PUNTO DI QUESTO FILE. Le policy del cliente su ordini e satelliti
--   chiedono il perimetro della veste una volta per istruzione
--   (script.fn_get_identita_ba_perimetro: i conti del suo cliente con la sua
--   azienda, dal 20261203-28) e per riga il conto della riga (la colonna
--   dell'ordine, o script.fn_resolve_controparte_ba_id coi modi 'ordine' e
--   'ordine_riga'). I test che c'erano provavano solo il NO (una veste che non
--   possiede l'ordine non vede niente): un perimetro che non lasciasse vedere
--   nulla a nessuno li avrebbe passati. Qui il SI' si costruisce: un cliente
--   con la sua veste CLIENTE e il suo ordine.
--
-- ⛔ IL CLIENTE LEGGE L'ORDINE USCITO DALLA BOZZA
--   (script.fn_scope_ordine_letto_dal_cliente): i due ordini della fixture
--   sono confermati, e il cliente A ne ha un secondo rimasto in bozza, che non
--   deve leggere, ne' lui ne' la sua riga (test 10).
--
-- Elenco test (plan 10):
--  1) il risolutore del conto, modo 'ordine': il conto dell'ordine
--  2) il risolutore del conto, modo 'ordine_riga': il conto dell'ordine della riga
--  3) il risolutore su un ordine che non c'e': NULL
--  4) il perimetro della veste CLIENTE: il conto del suo cliente con la sua azienda
--  5) ⛔ e non il conto del cliente B
--  6) ⭐ il cliente A vede il PROPRIO ordine (policy rls_ordini_cliente_ownership)
--  7) ⭐ e la PROPRIA riga (rls_ordini_righe_cliente_ownership, modo 'ordine')
--  8) ⛔ e NON l'ordine ne' la riga del cliente B
--  9) ⛔ senza veste non vede niente: fail-closed
-- 10) ⛔ il cliente A NON legge il proprio ordine in bozza, ne' la sua riga; e
--     per il risolutore quell'ordine non ha conto
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- Due aziende, un cliente per ciascuna, un ordine con una riga per cliente
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE _clienti AS
SELECT m.lato, m.emittente_fiscale_id, c.*
  FROM _mondi m
  CROSS JOIN LATERAL dbops.fn_pgtap_crea_cliente_ba('RLS cliente ordini ' || m.lato, NULL, m.soggetto_ruolo_id) c;

-- L'ordine di ciascun cliente, confermato con una riga: lo costruisce l'operatore
-- della sua azienda, un lato alla volta. Il cliente A ha anche un ordine rimasto
-- in bozza (lato 'A-bozza').
CREATE TEMP TABLE _ordini (lato text, ordine_id bigint, riga_id bigint, soggetto_ruolo_id bigint);

DO $ctx_a$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
END $ctx_a$;
INSERT INTO _ordini
SELECT 'A', b.ordine_id, b.ordine_riga_id, b.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('RLS cliente ordini A', 'CONFERMATO',
           p_billing_account_id   => (SELECT billing_account_id FROM _clienti WHERE lato = 'A'),
           p_fatturazione_trigger => 'CONFERMATO',
           p_quantita => 1, p_prezzo => 100) b;
INSERT INTO _ordini
SELECT 'A-bozza', b.ordine_id, b.ordine_riga_id, b.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('RLS cliente ordini A bozza', 'DRAFT',
           p_billing_account_id   => (SELECT billing_account_id FROM _clienti WHERE lato = 'A'),
           p_fatturazione_trigger => 'CONFERMATO',
           p_quantita => 1, p_prezzo => 100) b;

DO $ctx_b$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
END $ctx_b$;
INSERT INTO _ordini
SELECT 'B', b.ordine_id, b.ordine_riga_id, b.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('RLS cliente ordini B', 'CONFERMATO',
           p_billing_account_id   => (SELECT billing_account_id FROM _clienti WHERE lato = 'B'),
           p_fatturazione_trigger => 'CONFERMATO',
           p_quantita => 1, p_prezzo => 100) b;

-- Il contesto dell'operatore si richiude: la veste la imposta il blocco $perimetro$.
DO $ctx_chiuso$ BEGIN
    PERFORM set_config('app.ruolo_applicativo', '', false);
    PERFORM set_config('app.current_user_id', '', false);
END $ctx_chiuso$;

CREATE TEMP TABLE _righe AS SELECT o.lato, o.riga_id, o.ordine_id FROM _ordini o;

-- La veste CLIENTE del cliente A (sull'azienda del suo conto), su una credenziale costruita.
CREATE TEMP TABLE _veste (auth_user_id int, identita_id bigint);
DO $veste$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined)
    VALUES ('_pgtap_cli_ord_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    INSERT INTO _veste
    SELECT v_au, dbops.fn_pgtap_crea_veste(
               v_au, (SELECT soggetto_ruolo_id FROM _clienti WHERE lato = 'A'),
               'CLIENTE', NULL, true);
END
$veste$;

-- ============================================================
-- 1..5. I building block, chiesti direttamente
-- ============================================================
SELECT is(script.fn_resolve_controparte_ba_id('ordine', (SELECT ordine_id FROM _ordini WHERE lato = 'A')),
          (SELECT billing_account_id FROM _clienti WHERE lato = 'A'),
          '1. il risolutore del conto, modo ordine: il conto dell''ordine');

SELECT is(script.fn_resolve_controparte_ba_id('ordine_riga', (SELECT riga_id FROM _righe WHERE lato = 'A')),
          (SELECT billing_account_id FROM _clienti WHERE lato = 'A'),
          '2. il risolutore del conto, modo ordine_riga: il conto dell''ordine della riga');

SELECT is(script.fn_resolve_controparte_ba_id('ordine', -1), NULL::bigint,
          '3. il risolutore su un ordine che non c''e'': NULL');

SELECT is(script.fn_get_identita_ba_perimetro((SELECT identita_id FROM _veste)),
          ARRAY[(SELECT billing_account_id FROM _clienti WHERE lato = 'A')],
          '4. il perimetro della veste CLIENTE: il conto del suo cliente con la sua azienda');

SELECT ok(NOT coalesce((SELECT billing_account_id FROM _clienti WHERE lato = 'B')
                       = ANY (script.fn_get_identita_ba_perimetro((SELECT identita_id FROM _veste))), false),
          '5. e non il conto del cliente B');

-- ============================================================
-- 6..9. Il perimetro, esercitato dalle policy
-- ============================================================
-- FORCE locale alla transazione: senza, l'owner sarebbe esente e il test
-- misurerebbe tutto. Il ROLLBACK finale lo annulla.
ALTER TABLE vendite.ordini       FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini_righe FORCE ROW LEVEL SECURITY;

DO $perimetro$
DECLARE
    v_a  record;
    v_b  record;
    v_n  integer;
BEGIN
    SELECT o.ordine_id, r.riga_id INTO v_a
      FROM _ordini o JOIN _righe r ON r.ordine_id = o.ordine_id WHERE o.lato = 'A';
    SELECT o.ordine_id, r.riga_id INTO v_b
      FROM _ordini o JOIN _righe r ON r.ordine_id = o.ordine_id WHERE o.lato = 'B';

    -- La veste del cliente A, come la darebbe il middleware.
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_identita_id', (SELECT identita_id FROM _veste)::text, true);
    PERFORM set_config('app.current_user_id', (SELECT auth_user_id FROM _veste)::text, true);

    SELECT count(*) INTO v_n FROM vendite.ordini o WHERE o.id = v_a.ordine_id;
    PERFORM set_config('pgtap.ordine_a', v_n::text, true);
    SELECT count(*) INTO v_n FROM vendite.ordini_righe r WHERE r.id = v_a.riga_id;
    PERFORM set_config('pgtap.riga_a', v_n::text, true);
    SELECT (SELECT count(*) FROM vendite.ordini o WHERE o.id = v_b.ordine_id)
         + (SELECT count(*) FROM vendite.ordini_righe r WHERE r.id = v_b.riga_id)
      INTO v_n;
    PERFORM set_config('pgtap.di_b', v_n::text, true);

    -- ⛔ Il proprio ordine in bozza: il conto e' il suo, ma non lo legge.
    SELECT (SELECT count(*) FROM vendite.ordini o
             WHERE o.id = (SELECT ordine_id FROM _ordini WHERE lato = 'A-bozza'))
         + (SELECT count(*) FROM vendite.ordini_righe r
             WHERE r.id = (SELECT riga_id FROM _ordini WHERE lato = 'A-bozza'))
      INTO v_n;
    PERFORM set_config('pgtap.bozza_a', v_n::text, true);

    -- ⛔ Nessuna veste: fail-closed.
    PERFORM set_config('app.ruolo_applicativo', '', true);
    SELECT (SELECT count(*) FROM vendite.ordini o WHERE o.id IN (v_a.ordine_id, v_b.ordine_id))
         + (SELECT count(*) FROM vendite.ordini_righe r WHERE r.id IN (v_a.riga_id, v_b.riga_id))
      INTO v_n;
    PERFORM set_config('pgtap.senza_veste', v_n::text, true);

    PERFORM set_config('app.current_identita_id', '', true);
    PERFORM set_config('app.current_user_id', '', true);
END
$perimetro$;

ALTER TABLE vendite.ordini_righe NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini       NO FORCE ROW LEVEL SECURITY;

SELECT is(current_setting('pgtap.ordine_a', true), '1',
          '6. il cliente A vede il proprio ordine');

SELECT is(current_setting('pgtap.riga_a', true), '1',
          '7. e la riga del proprio ordine');

SELECT is(current_setting('pgtap.di_b', true), '0',
          '8. e NON l''ordine ne'' la riga del cliente B');

SELECT is(current_setting('pgtap.senza_veste', true), '0',
          '9. senza veste non vede niente: fail-closed');

SELECT is(
    current_setting('pgtap.bozza_a', true) || '/' ||
    coalesce(script.fn_resolve_controparte_ba_id('ordine',
                 (SELECT ordine_id FROM _ordini WHERE lato = 'A-bozza'))::text, 'NULL') || '/' ||
    coalesce(script.fn_resolve_controparte_ba_id('ordine_riga',
                 (SELECT riga_id FROM _ordini WHERE lato = 'A-bozza'))::text, 'NULL'),
    '0/NULL/NULL',
    '10. il cliente A NON legge il proprio ordine in bozza ne'' la sua riga, e per il risolutore quell''ordine non ha conto');

SELECT * FROM finish();
ROLLBACK;
