-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: refactor quantita/qta_operativa su vendite.preventivi_righe.
--       Migrations 20260531-05 (factor nullable), 20260531-06 (qta_operativa
--       NOT NULL + quantita nullable + check spostato su sorgente).
--
-- Modello canonico: la SORGENTE e' qta_operativa, quantita e' DERIVATA dal
-- trigger script.trgfn_qta_from_operativa (UNA sola derivazione).
--
-- Indice test (1..10):
--   Struttura:
--   1) qta_operativa NOT NULL
--   2) quantita NULLABLE
--   3) chk_prevrighe_qta_operativa_nonzero presente
--   4) chk_prevrighe_quantita_pos ASSENTE (rimosso)
--   5) factor_to_base NULLABLE (no default 1)
--   Fixture:
--   6) riferimenti minimi + preventivo DRAFT creati
--   Comportamento:
--   7) factor=1: qta_operativa=2 -> quantita=2 (derivazione singola, no factor^2)
--   8) factor!=1 (articolo costruito, unita' operativa a factor 6): qta_operativa=2, factor NULL
--      -> quantita=12 (regressione smoke 8a: NON 72) e factor_to_base snapshot=6
--   9) qta_operativa negativa ammessa (resi/storni) -> lives, quantita negativa
--  10) qta_operativa=0 -> check_violation 23514
--  11) qta_operativa NULL -> E_QTA_MISSING dal trigger (messaggio parlante)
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

SELECT plan(11);

-- ============================================================
-- 1) qta_operativa NOT NULL
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM information_schema.columns
            WHERE table_schema='vendite' AND table_name='preventivi_righe'
              AND column_name='qta_operativa' AND is_nullable='NO'),
    '1) preventivi_righe.qta_operativa NOT NULL'
);

-- ============================================================
-- 2) quantita NULLABLE
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM information_schema.columns
            WHERE table_schema='vendite' AND table_name='preventivi_righe'
              AND column_name='quantita' AND is_nullable='YES'),
    '2) preventivi_righe.quantita NULLABLE (derivata dal trigger)'
);

-- ============================================================
-- 3) chk_prevrighe_qta_operativa_nonzero presente
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM pg_constraint c
             JOIN pg_class r ON r.oid=c.conrelid
             JOIN pg_namespace n ON n.oid=r.relnamespace
            WHERE n.nspname='vendite' AND r.relname='preventivi_righe'
              AND c.conname='chk_prevrighe_qta_operativa_nonzero'),
    '3) chk_prevrighe_qta_operativa_nonzero presente (check sulla sorgente)'
);

-- ============================================================
-- 4) chk_prevrighe_quantita_pos ASSENTE
-- ============================================================
SELECT ok(
    NOT EXISTS(SELECT 1 FROM pg_constraint c
             JOIN pg_class r ON r.oid=c.conrelid
             JOIN pg_namespace n ON n.oid=r.relnamespace
            WHERE n.nspname='vendite' AND r.relname='preventivi_righe'
              AND c.conname='chk_prevrighe_quantita_pos'),
    '4) chk_prevrighe_quantita_pos rimosso (negativi ammessi)'
);

-- ============================================================
-- 5) factor_to_base NULLABLE
-- ============================================================
SELECT ok(
    EXISTS(SELECT 1 FROM information_schema.columns
            WHERE table_schema='vendite' AND table_name='preventivi_righe'
              AND column_name='factor_to_base' AND is_nullable='YES'),
    '5) preventivi_righe.factor_to_base NULLABLE (abilita snapshot da mapping)'
);

-- ============================================================
-- Fixture: preventivo DRAFT + due articoli, tutti COSTRUITI
-- ============================================================
-- rev 2026-11-29: preventivo, articoli e mappatura si costruiscono
--   (dbops.fn_pgtap_crea_preventivo, dbops.fn_pgtap_crea_articolo e una riga
--   di catalogo.articoli_uom_operativa). Prima si pescavano il primo billing
--   account, il primo emittente e il seed ...0101 con l'unita' 2 a fattore 6:
--   da zero non ce n'erano, la testata non nasceva e la 8 si saltava.
--   Articoli di merce, come in dbops.fn_pgtap_crea_preventivo_con_righe.
CREATE TEMP TABLE tmp_qta_prev AS
SELECT p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('qta operativa', 'DRAFT') p;

CREATE TEMP TABLE tmp_qta_art AS
WITH nv AS (
    SELECT n.id FROM config.nature_vendita n
     WHERE script.fn_natura_e_merce(n.id) AND n.attivo IS TRUE
     ORDER BY n.id LIMIT 1
)
SELECT dbops.fn_pgtap_crea_articolo('PGT-QTA-F1', false,
           p_natura_vendita_id => (SELECT id FROM nv)) AS f1,
       dbops.fn_pgtap_crea_articolo('PGT-QTA-F6', false,
           p_natura_vendita_id => (SELECT id FROM nv)) AS f6;

-- L'unita' operativa dell'articolo f6: la prima attiva diversa dalla sua base,
-- a fattore 6 (la forma della regressione smoke 8a).
CREATE TEMP TABLE tmp_qta_uom AS
SELECT u.id AS uom_id
  FROM catalogo.unita_misura u
 WHERE u.attivo IS TRUE
   AND u.id <> (SELECT a.uom_id FROM catalogo.articoli a
                 WHERE a.id = (SELECT f6 FROM tmp_qta_art))
 ORDER BY u.id LIMIT 1;

INSERT INTO catalogo.articoli_uom_operativa (articolo_id, uom_id, factor_to_base)
SELECT a.f6, u.uom_id, 6 FROM tmp_qta_art a, tmp_qta_uom u;

CREATE TEMP TABLE tmp_qta_refs AS
SELECT (SELECT preventivo_id FROM tmp_qta_prev) AS preventivo_id,
       (SELECT f1 FROM tmp_qta_art)             AS articolo_f1_id,
       (SELECT f6 FROM tmp_qta_art)             AS articolo_f6_id,
       (SELECT uom_id FROM tmp_qta_uom)         AS uom_f6_id,
       -- iva > 0: il trigger z90 ricalcola_totali chiama fn_get_aliquota_iva(iva_id)
       (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE AND i.aliquota_iva > 0
         ORDER BY i.id LIMIT 1) AS iva_id;

SELECT ok(
    EXISTS(SELECT 1 FROM vendite.preventivi p, tmp_qta_refs r
            WHERE p.id = r.preventivo_id
              AND p.stato_doc_preventivo_id
                  = script.fn_doc_stato_iniziale_id('vendite.preventivi'::regclass))
    AND (SELECT articolo_f1_id IS NOT NULL AND articolo_f6_id IS NOT NULL
                AND uom_f6_id IS NOT NULL AND iva_id IS NOT NULL FROM tmp_qta_refs),
    '6) fixture: preventivo DRAFT creato + articoli factor=1 e factor=6 disponibili'
);

-- ============================================================
-- 7-9) Comportamenti positivi: INSERT top-level con RETURNING in tmp_qta_res
-- ============================================================
CREATE TEMP TABLE tmp_qta_res (label text, quantita numeric, qta_operativa numeric, factor_to_base numeric);

-- 7) factor=1: qta_operativa=2 -> quantita=2
WITH ins AS (
    INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, iva_id, prezzo_unitario, qta_operativa)
    SELECT r.preventivo_id, r.articolo_f1_id, r.iva_id, 10, 2
      FROM tmp_qta_refs r
    RETURNING quantita, qta_operativa, factor_to_base
)
INSERT INTO tmp_qta_res SELECT 'f1', quantita, qta_operativa, factor_to_base FROM ins;

-- 8) factor!=1: qta_operativa=2, uom 2, factor NULL -> quantita=12, factor snapshot=6
WITH ins AS (
    INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, iva_id, prezzo_unitario, qta_operativa, uom_operativa_id)
    SELECT r.preventivo_id, r.articolo_f6_id, r.iva_id, 10, 2, r.uom_f6_id
      FROM tmp_qta_refs r
    RETURNING quantita, qta_operativa, factor_to_base
)
INSERT INTO tmp_qta_res SELECT 'f6', quantita, qta_operativa, factor_to_base FROM ins;

-- 9) qta_operativa negativa -> ammessa, quantita negativa
WITH ins AS (
    INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, iva_id, prezzo_unitario, qta_operativa)
    SELECT r.preventivo_id, r.articolo_f1_id, r.iva_id, 10, -3
      FROM tmp_qta_refs r
    RETURNING quantita, qta_operativa, factor_to_base
)
INSERT INTO tmp_qta_res SELECT 'neg', quantita, qta_operativa, factor_to_base FROM ins;

SELECT is(
    (SELECT quantita FROM tmp_qta_res WHERE label='f1'),
    2::numeric,
    '7) factor=1: qta_operativa=2 -> quantita=2 (derivazione singola)'
);

SELECT ok(
    (SELECT quantita = 12 AND factor_to_base = 6 FROM tmp_qta_res WHERE label='f6'),
    '8) factor!=1: qta_operativa=2 -> quantita=12 (NON 72) e factor snapshot=6 (regressione 8a)'
);

SELECT is(
    (SELECT quantita FROM tmp_qta_res WHERE label='neg'),
    -3::numeric,
    '9) qta_operativa negativa ammessa -> quantita derivata negativa'
);

-- ============================================================
-- 10) qta_operativa=0 -> check_violation 23514
-- ============================================================
SELECT throws_ok(
    format(
        $$INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, prezzo_unitario, qta_operativa)
          VALUES (%s, %L::uuid, 10, 0)$$,
        (SELECT preventivo_id FROM tmp_qta_refs),
        (SELECT articolo_f1_id FROM tmp_qta_refs)
    ),
    '23514', NULL,
    '10) qta_operativa=0 -> chk_prevrighe_qta_operativa_nonzero (23514)'
);

-- ============================================================
-- 11) qta_operativa NULL -> E_QTA_MISSING dal trigger (P0001), prima del NOT NULL
-- ============================================================
SELECT throws_ok(
    format(
        $$INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, prezzo_unitario, qta_operativa)
          VALUES (%s, %L::uuid, 10, NULL)$$,
        (SELECT preventivo_id FROM tmp_qta_refs),
        (SELECT articolo_f1_id FROM tmp_qta_refs)
    ),
    'P0001', NULL,
    '11) qta_operativa NULL -> E_QTA_MISSING dal trigger (messaggio parlante)'
);

SELECT * FROM finish();
ROLLBACK;
