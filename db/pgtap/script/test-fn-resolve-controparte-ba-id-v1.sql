-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_resolve_controparte_ba_id(modo, chiave) — di quale conto e'
--   una riga, per ogni modo, e solo se il cliente quel documento lo legge; e
--   il ritiro dei pezzi del cliente per soggetto.
--   Brief: brief-db-accessi-area-clienti §5.13 (lotto B: 20261203-30 il
--   risolutore, 20261203-34 il ritiro). Prende il posto di
--   script/test-fn-resolve-controparte-sr-id-v1, ritirato con la sua funzione.
--
-- ⛔ SI COSTRUISCE TUTTO: una fattura col suo invio SDI, due ordini dello stesso
--   cliente sullo stesso conto (uno nato da ADMIN, uno dallo SHOP) con una riga
--   ciascuno. Il perimetro della veste CLIENTE e' sui conti: il canale della
--   riga non conta (GR-1), e i due ordini danno lo stesso conto.
--
-- ⛔ IL DOCUMENTO CHE IL CLIENTE NON LEGGE NON HA CONTO: la fattura non ancora
--   inviata (script.fn_scope_fattura_letta_dal_cliente) e l'ordine in bozza
--   (script.fn_scope_ordine_letto_dal_cliente) rendono NULL in ogni modo, e con
--   loro le figlie. La fixture nasce cosi' (casi 1 e 2), poi la fattura viene
--   inviata e gli ordini confermati, e i modi rispondono (casi 3..7).
--
-- Indice test (plan 14):
--    1. ⛔ fattura non inviata -> NULL, lei e il suo tentativo di invio
--    2. ⛔ ordine in bozza -> NULL, lui e la sua riga, da ADMIN e dallo SHOP
--    3. fattura inviata -> il conto della fattura
--    4. fattura_sdi -> quello della sua fattura
--    5. ordine confermato -> il conto dell'ordine
--    6. ⭐ l'ordine nato dallo shop -> lo stesso conto: il canale non conta
--    7. ordine_riga -> quello del suo ordine
--    8. chiave NULL -> NULL, per ogni modo
--    9. chiave che non c'e' -> NULL
--   10. ⛔ un modo sconosciuto SOLLEVA (non risponde NULL): E_PARAMETRO_INVALIDO
--   11. ⛔ i modi del soggetto e dello shop non ci sono: sollevano anche loro
--   12. ⛔ script.fn_resolve_controparte_sr_id non c'e' piu'
--   13. ⛔ script.fn_scope_note_shop_perimetro non c'e' piu'
--   14. ⛔ la firma sul soggetto di script.fn_scope_note_cliente_perimetro non
--       c'e' piu': resta quella sui conti
-- BEGIN; + rollback a fine file.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come gira l'applicazione (OPERATORE + RLS).
-- Il risolutore e' DEFINER: risponde lo stesso, ed e' cio' che serve alle policy.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(14);

-- ============================================================
-- La fixture
-- ============================================================
-- La fattura porta con se' azienda, cliente e conto.
CREATE TEMP TABLE _f AS SELECT * FROM dbops.fn_pgtap_crea_fattura('PGTAP-CONTO-RIGA');

CREATE TEMP TABLE _sdi AS
WITH s AS (
    -- ⚠️ DA_INVIARE: la fattura della fixture nasce senza numero, e un
    --   tentativo in ogni altro stato chiede una fattura numerata
    --   (vendite.trgfn_fatture_sdi_guard_fattura_numerata). E' la fattura non
    --   ancora inviata del caso 1.
    INSERT INTO vendite.fatture_sdi (fattura_id, stato_sdi_id)
    SELECT f.fattura_id, (SELECT st.id FROM config.stati_sdi st WHERE st.codice_interno = 'DA_INVIARE')
      FROM _f f
    RETURNING id
)
SELECT id AS sdi_id FROM s;

-- Due ordini del cliente sullo stesso conto: uno da ADMIN, uno dallo SHOP
-- (il canale nasce con l'ordine).
CREATE TEMP TABLE _ord AS
WITH o AS (
    INSERT INTO vendite.ordini
        (soggetto_ruolo_id, billing_account_id, stato_doc_ordine_id, fatturazione_trigger,
         emittente_fiscale_id, canale_origine)
    SELECT f.cliente_soggetto_ruolo_id, f.billing_account_id,
           (SELECT st.id FROM config.stati_doc_ordini st ORDER BY st.id LIMIT 1),
           'CONFERMATO', f.emittente_fiscale_id, c.canale
      FROM _f f
      CROSS JOIN (VALUES ('ADMIN'::config.canale_origine), ('SHOP'::config.canale_origine)) c(canale)
    RETURNING id, canale_origine
)
SELECT o.canale_origine AS canale, o.id AS ordine_id FROM o;

-- La riga di ciascun ordine, in bozza: il builder la scrive sulla testata del test.
CREATE TEMP TABLE _righe AS
SELECT o.canale, b.ordine_riga_id AS riga_id
  FROM _ord o
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_ordine_con_righe('conto riga ' || o.canale, 'DRAFT',
           p_quantita => 1, p_prezzo => 10, p_ordine_id => o.ordine_id) b;

-- ============================================================
-- 1..2. Il documento che il cliente non legge non ha conto
-- ============================================================
SELECT is(
    ARRAY[script.fn_resolve_controparte_ba_id('fattura', (SELECT fattura_id FROM _f)),
          script.fn_resolve_controparte_ba_id('fattura_sdi', (SELECT sdi_id FROM _sdi))],
    ARRAY[NULL, NULL]::bigint[],
    '1. fattura non inviata -> NULL, lei e il suo tentativo di invio');

SELECT is(
    (SELECT count(*)::int
       FROM (SELECT script.fn_resolve_controparte_ba_id('ordine', o.ordine_id) AS conto FROM _ord o
             UNION ALL
             SELECT script.fn_resolve_controparte_ba_id('ordine_riga', r.riga_id) FROM _righe r) x
      WHERE x.conto IS NOT NULL),
    0,
    '2. ordine in bozza -> NULL, lui e la sua riga, da ADMIN e dallo SHOP');

-- La fattura parte e gli ordini escono dalla bozza: da qui il cliente li legge.
DO $avanti$
BEGIN
    PERFORM dbops.fn_pgtap_fattura_inviata(f.fattura_id) FROM _f f;
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ordini', o.ordine_id, 'CONFERMATO') FROM _ord o;
END $avanti$;

-- ============================================================
-- 3..7. I modi
-- ============================================================
SELECT is(script.fn_resolve_controparte_ba_id('fattura', (SELECT fattura_id FROM _f)),
          (SELECT billing_account_id FROM _f),
          '3. fattura -> il conto della fattura');

SELECT is(script.fn_resolve_controparte_ba_id('fattura_sdi', (SELECT sdi_id FROM _sdi)),
          (SELECT billing_account_id FROM _f),
          '4. fattura_sdi -> quello della sua fattura');

SELECT is(script.fn_resolve_controparte_ba_id('ordine', (SELECT ordine_id FROM _ord WHERE canale = 'ADMIN')),
          (SELECT billing_account_id FROM _f),
          '5. ordine -> il conto dell''ordine');

SELECT is(script.fn_resolve_controparte_ba_id('ordine', (SELECT ordine_id FROM _ord WHERE canale = 'SHOP')),
          (SELECT billing_account_id FROM _f),
          '6. l''ordine nato dallo shop -> lo stesso conto: il canale non conta');

SELECT is(script.fn_resolve_controparte_ba_id('ordine_riga', (SELECT riga_id FROM _righe WHERE canale = 'ADMIN')),
          (SELECT billing_account_id FROM _f),
          '7. ordine_riga -> quello del suo ordine');

-- ============================================================
-- 8..11. I bordi
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM unnest(ARRAY['fattura', 'fattura_sdi', 'ordine', 'ordine_riga']) m
      WHERE script.fn_resolve_controparte_ba_id(m, NULL) IS NOT NULL),
    0,
    '8. chiave NULL -> NULL, per ogni modo');

SELECT is(
    (SELECT count(*)::int FROM unnest(ARRAY['fattura', 'fattura_sdi', 'ordine', 'ordine_riga']) m
      WHERE script.fn_resolve_controparte_ba_id(m, -1) IS NOT NULL),
    0,
    '9. chiave che non c''e'' -> NULL, per ogni modo');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT script.fn_resolve_controparte_ba_id('modo_che_non_esiste', 1)$$),
    'E_PARAMETRO_INVALIDO',
    '10. un modo sconosciuto SOLLEVA, non risponde NULL');

SELECT is(
    (SELECT string_agg(DISTINCT coalesce(dbops.fn_pgtap_codice_errore(
                format('SELECT script.fn_resolve_controparte_ba_id(%L, 1)', m)), 'passa'), ',')
       FROM unnest(ARRAY['billing_account', 'billing_account_shop', 'ordine_shop', 'ordine_riga_shop']) m),
    'E_PARAMETRO_INVALIDO',
    '11. i modi del soggetto e dello shop non ci sono: sollevano anche loro');

-- ============================================================
-- 12..14. Il ritiro (20261203-34)
-- ============================================================
SELECT hasnt_function('script', 'fn_resolve_controparte_sr_id',
    '12. script.fn_resolve_controparte_sr_id non c''e'' piu'': il conto della riga lo dice fn_resolve_controparte_ba_id');

SELECT hasnt_function('script', 'fn_scope_note_shop_perimetro',
    '13. script.fn_scope_note_shop_perimetro non c''e'' piu'': le note dello shop non hanno una policy loro');

SELECT is(
    (SELECT string_agg(pg_catalog.pg_get_function_identity_arguments(p.oid), ' | ')
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script' AND p.proname = 'fn_scope_note_cliente_perimetro'),
    'p_perimetro bigint[], p_target_tipo character varying, p_target_id bigint',
    '14. fn_scope_note_cliente_perimetro ha una firma sola, sui conti');

SELECT * FROM finish();
ROLLBACK;
