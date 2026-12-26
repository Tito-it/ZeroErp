-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — la ragione e' scritta per esteso piu' sotto in
--   questo stesso file. Dichiarazione leggibile dal cancello
--   scripts/guardrail_pgtap_preambolo.py: distingue «escluso apposta» da
--   «dimenticato», che una nota in prosa non fa.
--   ⚠️ Da riguardare: le esclusioni `rls/` furono fatte IN BLOCCO, e almeno
--   una non ne aveva diritto (brief pgtap-runner-rls-baseline §30.2).
-- pgTAP test per Zero ERP
--
-- Test: struttura delle policy del cliente dopo il giro «la veste cliente per
-- azienda» (brief-db-accessi-area-clienti, lotto B, 20261203-32). Nato per le
-- migration 20260420-07 (le policy shop) e 20260420-08 (le policy portale
-- senza SHOP_CUSTOMER); da 20261203-32 la veste del cliente e' una, CLIENTE,
-- e vede i conti del suo cliente con la sua azienda: le policy shop sono
-- ritirate (GR-1), e quelle del cliente hanno il gate CLIENTE e il perimetro
-- dei conti.
--
-- Indice test (1..24):
--    Gruppo A — la ricevuta e il ritiro dello shop:
--      1-4:   rls_shop_ricevute_self_ownership (gate CLIENTE, perimetro dei conti)
--      5-8:   le policy shop non ci sono piu'; nessuna policy nomina un tipo
--             ritirato o filtra per canale
--    Gruppo B — le policy del cliente:
--      9-12:  rls_billing_account_self_ownership
--      13-16: rls_ordini_cliente_ownership
--      17-20: rls_fatture_ba_ownership
--      21-24: rls_fatture_scadenze_ba_ownership
--
-- Per ogni policy i 4 assert sono:
--   .1 policy esiste
--   .2 comando = SELECT
--   .3 permissive = PERMISSIVE
--   .4 USING expression contiene pattern atteso (fn scope + gate ruolo)
--
-- BEGIN; + rollback a fine file (no-op: test sono read-only, ma
-- manteniamo isolamento completo pgTAP).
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

SELECT plan(24);

-- =============================================================
-- GRUPPO A — La ricevuta, e il ritiro dello shop (20261203-32)
-- =============================================================

-- -------- 1-4: rls_shop_ricevute_self_ownership --------
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_policies
         WHERE schemaname = 'shop' AND tablename = 'ricevute'
           AND policyname = 'rls_shop_ricevute_self_ownership'
    ),
    '1. Policy rls_shop_ricevute_self_ownership esiste su shop.ricevute'
);

SELECT is(
    (SELECT cmd FROM pg_policies
      WHERE schemaname = 'shop' AND tablename = 'ricevute'
        AND policyname = 'rls_shop_ricevute_self_ownership'),
    'SELECT',
    '2. rls_shop_ricevute_self_ownership: comando = SELECT'
);

SELECT is(
    (SELECT permissive FROM pg_policies
      WHERE schemaname = 'shop' AND tablename = 'ricevute'
        AND policyname = 'rls_shop_ricevute_self_ownership'),
    'PERMISSIVE',
    '3. rls_shop_ricevute_self_ownership: PERMISSIVE'
);

SELECT ok(
    (SELECT qual FROM pg_policies
      WHERE schemaname = 'shop' AND tablename = 'ricevute'
        AND policyname = 'rls_shop_ricevute_self_ownership')
    -- Lo schema e' facoltativo: come app `script` e' nel search_path e il
    --   catalogo stampa il nome senza.
    ~ '= ''CLIENTE''::(config\.)?ruolo_applicativo.*fn_scope_ba_perimetro\(\( SELECT (script\.)?fn_get_identita_ba_perimetro\(.*\), billing_account_id\)',
    '4. rls_shop_ricevute_self_ownership: USING gate CLIENTE + perimetro dei conti della veste'
);

-- -------- 5-8: il ritiro dello shop (GR-1) --------
SELECT ok(
    NOT EXISTS (SELECT 1 FROM pg_policies
                 WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
                   AND policyname = 'rls_billing_account_shop'),
    '5. rls_billing_account_shop non c''e'' piu'': il conto lo vede la veste CLIENTE, da qualunque canale'
);

SELECT ok(
    NOT EXISTS (SELECT 1 FROM pg_policies
                 WHERE schemaname = 'vendite' AND tablename = 'ordini'
                   AND policyname = 'rls_ordini_shop'),
    '6. rls_ordini_shop non c''e'' piu'''
);

SELECT is(
    (SELECT string_agg(schemaname || '.' || tablename || '.' || policyname, ', ' ORDER BY 1)
       FROM pg_policies
      WHERE coalesce(qual, '') || coalesce(with_check, '') ~ '(CLIENTE_PORTALE|SHOP_CUSTOMER)'),
    NULL,
    '7. nessuna policy nomina un tipo di veste ritirato'
);

SELECT is(
    (SELECT string_agg(schemaname || '.' || tablename || '.' || policyname, ', ' ORDER BY 1)
       FROM pg_policies
      WHERE coalesce(qual, '') || coalesce(with_check, '') ~ 'canale_origine'),
    NULL,
    '8. nessuna policy filtra per canale_origine: il canale e'' un dato della nascita, non decide chi vede'
);

-- =============================================================
-- GRUPPO B — Le policy del cliente (20261203-32)
-- =============================================================

-- -------- 9-12: rls_billing_account_self_ownership  --------
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_policies
         WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
           AND policyname = 'rls_billing_account_self_ownership'
    ),
    '9. Policy rls_billing_account_self_ownership ancora presente'
);

SELECT is(
    (SELECT cmd FROM pg_policies
      WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
        AND policyname = 'rls_billing_account_self_ownership'),
    'SELECT',
    '10. rls_billing_account_self_ownership: comando = SELECT'
);

SELECT is(
    (SELECT permissive FROM pg_policies
      WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
        AND policyname = 'rls_billing_account_self_ownership'),
    'PERMISSIVE',
    '11. rls_billing_account_self_ownership: PERMISSIVE'
);

SELECT ok(
    (SELECT qual FROM pg_policies
      WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
        AND policyname = 'rls_billing_account_self_ownership')
    ~ '= ''CLIENTE''::(config\.)?ruolo_applicativo'
    AND (SELECT qual FROM pg_policies
          WHERE schemaname = 'anagrafiche' AND tablename = 'billing_account'
            AND policyname = 'rls_billing_account_self_ownership')
    !~ '(CLIENTE_PORTALE|SHOP_CUSTOMER)',
    '12. rls_billing_account_self_ownership: USING gate solo CLIENTE'
);

-- -------- 13-16: rls_ordini_cliente_ownership  --------
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_policies
         WHERE schemaname = 'vendite' AND tablename = 'ordini'
           AND policyname = 'rls_ordini_cliente_ownership'
    ),
    '13. Policy rls_ordini_cliente_ownership ancora presente'
);

SELECT is(
    (SELECT cmd FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'ordini'
        AND policyname = 'rls_ordini_cliente_ownership'),
    'SELECT',
    '14. rls_ordini_cliente_ownership: comando = SELECT'
);

SELECT is(
    (SELECT permissive FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'ordini'
        AND policyname = 'rls_ordini_cliente_ownership'),
    'PERMISSIVE',
    '15. rls_ordini_cliente_ownership: PERMISSIVE'
);

SELECT ok(
    (SELECT qual FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'ordini'
        AND policyname = 'rls_ordini_cliente_ownership')
    ~ '= ''CLIENTE''::(config\.)?ruolo_applicativo'
    AND (SELECT qual FROM pg_policies
          WHERE schemaname = 'vendite' AND tablename = 'ordini'
            AND policyname = 'rls_ordini_cliente_ownership')
    !~ '(CLIENTE_PORTALE|SHOP_CUSTOMER)',
    '16. rls_ordini_cliente_ownership: USING gate solo CLIENTE'
);

-- -------- 17-20: rls_fatture_ba_ownership  --------
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_policies
         WHERE schemaname = 'vendite' AND tablename = 'fatture'
           AND policyname = 'rls_fatture_ba_ownership'
    ),
    '17. Policy rls_fatture_ba_ownership ancora presente'
);

SELECT is(
    (SELECT cmd FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture'
        AND policyname = 'rls_fatture_ba_ownership'),
    'SELECT',
    '18. rls_fatture_ba_ownership: comando = SELECT'
);

SELECT is(
    (SELECT permissive FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture'
        AND policyname = 'rls_fatture_ba_ownership'),
    'PERMISSIVE',
    '19. rls_fatture_ba_ownership: PERMISSIVE'
);

SELECT ok(
    (SELECT qual FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture'
        AND policyname = 'rls_fatture_ba_ownership')
    ~ '= ''CLIENTE''::(config\.)?ruolo_applicativo'
    AND (SELECT qual FROM pg_policies
          WHERE schemaname = 'vendite' AND tablename = 'fatture'
            AND policyname = 'rls_fatture_ba_ownership')
    !~ '(CLIENTE_PORTALE|SHOP_CUSTOMER)',
    '20. rls_fatture_ba_ownership: USING gate solo CLIENTE'
);

-- -------- 21-24: rls_fatture_scadenze_ba_ownership  --------
SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_policies
         WHERE schemaname = 'vendite' AND tablename = 'fatture_scadenze'
           AND policyname = 'rls_fatture_scadenze_ba_ownership'
    ),
    '21. Policy rls_fatture_scadenze_ba_ownership ancora presente'
);

SELECT is(
    (SELECT cmd FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture_scadenze'
        AND policyname = 'rls_fatture_scadenze_ba_ownership'),
    'SELECT',
    '22. rls_fatture_scadenze_ba_ownership: comando = SELECT'
);

SELECT is(
    (SELECT permissive FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture_scadenze'
        AND policyname = 'rls_fatture_scadenze_ba_ownership'),
    'PERMISSIVE',
    '23. rls_fatture_scadenze_ba_ownership: PERMISSIVE'
);

SELECT ok(
    (SELECT qual FROM pg_policies
      WHERE schemaname = 'vendite' AND tablename = 'fatture_scadenze'
        AND policyname = 'rls_fatture_scadenze_ba_ownership')
    ~ '= ''CLIENTE''::(config\.)?ruolo_applicativo'
    AND (SELECT qual FROM pg_policies
          WHERE schemaname = 'vendite' AND tablename = 'fatture_scadenze'
            AND policyname = 'rls_fatture_scadenze_ba_ownership')
    !~ '(CLIENTE_PORTALE|SHOP_CUSTOMER)',
    '24. rls_fatture_scadenze_ba_ownership: USING gate solo CLIENTE'
);

SELECT * FROM finish();
ROLLBACK;
