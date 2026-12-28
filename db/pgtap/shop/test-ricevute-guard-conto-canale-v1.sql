-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La ricevuta vuole un conto del canale SHOP: shop.trgfn_ricevute_guard_ba_canale.
--   Brief: brief-negozio-area-clienti §10.1.
--
-- Elenco test (plan 6):
--  1) il guard e' montato una volta: BEFORE, per riga, INSERT e UPDATE
--  2) in UPDATE lo sveglia la sola colonna billing_account_id
--  3) la fixture: un conto ADMIN e un conto SHOP dello stesso cliente
--  4) ⛔ ricevuta sul conto ADMIN: E_SHOP_RICEVUTA_BA_CANALE_INVALIDO
--  5) ricevuta sul conto SHOP: il guard la lascia passare
--  6) ⛔ conto inesistente: E_PADRE_INESISTENTE, prima del guard del canale
--
-- ⚠️ Nel 5 l'app passa i guard e si ferma alla RLS (42501): shop.ricevute non ha
--   policy di scrittura. Da proprietario la riga nasce. I guard sono BEFORE, e
--   parlano prima della RLS: il 4 e il 6 valgono con tutti e due i ruoli.
-- ⛔ NON PROVATO, e dichiarato: lo spostamento di una ricevuta su un altro conto.
--   All'app serve una riga da modificare, e la RLS non gliela fa creare; il 2
--   tiene fermo il montaggio. Si prova quando la ricevuta avra' un verbo.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: in testa. I builder aprono e richiudono da se' la
--   finestra dove serve.
SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il contesto lo apre il builder del mondo.

SELECT plan(6);

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
  (SELECT array_agg((t.tgtype & 31)::int)
     FROM pg_trigger t
    WHERE t.tgrelid = 'shop.ricevute'::regclass
      AND t.tgfoid = 'shop.trgfn_ricevute_guard_ba_canale()'::regprocedure
      AND t.tgenabled = 'O'),
  ARRAY[1 + 2 + 4 + 16],  -- ROW, BEFORE, INSERT, UPDATE
  '1) il guard del canale: montato una volta, BEFORE INSERT OR UPDATE per riga');

SELECT is(
  (SELECT array_agg(a.attname::text)
     FROM pg_trigger t
     JOIN pg_attribute a ON a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr::int2[])
    WHERE t.tgrelid = 'shop.ricevute'::regclass
      AND t.tgfoid = 'shop.trgfn_ricevute_guard_ba_canale()'::regprocedure),
  ARRAY['billing_account_id'],
  '2) in UPDATE lo sveglia la sola colonna billing_account_id');

-- ============================================================
-- Fixture: un cliente con due conti, uno per canale
-- ============================================================
CREATE TEMP TABLE t_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('ricevuta canale');

-- Il conto SHOP, sullo stesso ruolo cliente, aperto col verbo. L'istanza nasce
--   un'istruzione prima del suo conto: finestra DEFERRED, come al COMMIT.
CREATE TEMP TABLE t_shop (billing_account_id bigint);
DO $shop$
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO t_shop
    SELECT b.billing_account_id
      FROM t_m m
      JOIN anagrafiche.billing_account ba ON ba.id = m.billing_account_id
     CROSS JOIN LATERAL anagrafiche.fn_crea_billing_account(
               m.cliente_soggetto_ruolo_id, m.utility_id,
               jsonb_build_object('canale_origine', 'SHOP', 'categoria_cliente_id', ba.categoria_cliente_id),
               p_emittente_soggetto_ruolo_id := m.emittente_soggetto_ruolo_id) b;
    SET CONSTRAINTS ALL IMMEDIATE;
END
$shop$;

SELECT is(
  (SELECT array_agg(ba.canale_origine::text ORDER BY ba.canale_origine::text)
     FROM anagrafiche.billing_account ba
    WHERE ba.id IN (SELECT billing_account_id FROM t_m
                    UNION ALL
                    SELECT billing_account_id FROM t_shop)),
  ARRAY['ADMIN', 'SHOP'],
  '3) la fixture: un conto ADMIN e un conto SHOP, tutti e due visibili');

-- La ricevuta del cliente sul conto dato.
CREATE OR REPLACE FUNCTION pg_temp.ricevuta(p_conto bigint) RETURNS text
LANGUAGE sql AS $$
    SELECT format(
        $q$INSERT INTO shop.ricevute (numero, soggetto_ruolo_id, billing_account_id, totale_lordo, pagamento_metodo)
           VALUES (%L, %s, %s, 12.20, 'CARTA')$q$,
        'PGTAP-CANALE-' || p_conto, (SELECT cliente_soggetto_ruolo_id FROM t_m), p_conto)
$$;

-- ============================================================
-- Il guard
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.ricevuta((SELECT billing_account_id FROM t_m))),
  'E_SHOP_RICEVUTA_BA_CANALE_INVALIDO',
  '4) ricevuta su un conto ADMIN: rifiutata');

SELECT ok(
  COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.ricevuta((SELECT billing_account_id FROM t_shop))), 'ok')
    IN ('ok', '42501'),
  '5) ricevuta sul conto SHOP: passa il guard (nasce, o dall''app la ferma la RLS)');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.ricevuta(-1)),
  'E_PADRE_INESISTENTE',
  '6) conto inesistente: lo ferma il trigger dei padri, prima del canale');

SELECT * FROM finish();

ROLLBACK;
