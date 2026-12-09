-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: i buchi della numerazione si costruiscono solo dalla porta della
--   posizione (script.fn_righe_posizioni_applica dal proprietario della tabella)
--
-- Test: lo scambio di una riga con la vicina sopra i buchi della numerazione —
--   vendite.fn_documento_riga_scambia, script.fn_documento_riga_vicina e le
--   colonne sale_blocco_* / scende_blocco_* di vendite.vw_preventivi_righe_dettaglio
--   su un documento con le righe 1, 5, 6.
--   Richiesta BE del 2026-12-09 (D-SP-1 (a)): con una posizione assoluta
--   (riga_nr -+ 1) «giu'» sulla 1 la portava a 2, e a video non cambiava
--   niente. ChangeSet 20261208-72 … -76.
--
-- Elenco test (plan 6):
--   1) la fixture: un preventivo in bozza con le righe 1, 5, 6
--   2) ⭐ le frecce dalla vista: la 1 scende, la 6 sale, la 5 fa tutte e due
--   3) ⭐ «giu'» sulla 1 la scambia con la 5: i buchi restano dove sono
--   4) il verbo restituisce il riga_nr finale (5)
--   5) «su» sull'ultima la scambia con quella a 5
--   6) le frecce dalla vista, dopo i due scambi
--
-- ⚠️ PERCHE' DAL PROPRIETARIO (criterio di scripts/testpgtap.sh: il soggetto
--   non e' raggiungibile dall'applicazione). I buchi li puo' avere un documento
--   scritto prima che la posizione la decidesse il database (D-RD-26: restano
--   dove sono), ma il database non sa piu' crearne uno: la riga nasce in coda e
--   la cancellazione rinumera. Per costruirli il test chiama
--   script.fn_righe_posizioni_applica dal proprietario della tabella, che e' la
--   porta della posizione. Il resto (permesso, perimetro, bordi, sezioni) lo
--   prova come l'applicazione vendite/test-righe-scambio-vicina-v1.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: il preventivo da dbops.fn_pgtap_crea_preventivo,
--   l'articolo da dbops.fn_pgtap_crea_articolo. Si legge solo il seed delle
--   aliquote.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- Il livello TUTTO sul preventivo: il verbo lo chiede.
SELECT dbops.fn_pgtap_scrivi_override(
           'config.user_override_aree',
           NULLIF(current_setting('app.current_user_id', true), '')::integer,
           jsonb_build_object('area_id', a.id),
           '{"livello": "TUTTO", "motivo": "pgTAP righe scambio buchi"}'::jsonb)
  FROM config.aree_funzionali a
 WHERE a.schema_db = 'vendite';

SELECT dbops.fn_pgtap_scrivi_override(
           'config.user_override_oggetti',
           NULLIF(current_setting('app.current_user_id', true), '')::integer,
           '{"app_label": "vendite", "model_name": "preventivo"}'::jsonb,
           '{"livello": "TUTTO", "motivo": "pgTAP righe scambio buchi"}'::jsonb);

-- ============================================================
-- La fixture: tre righe (A, B, C) numerate 1, 2, 3, poi portate a 1, 5, 6
-- dalla porta della posizione.
-- ============================================================
CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP righe scambio buchi', 'DRAFT') p;

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RSB-MERCE', false) AS articolo_id;

DO $righe$
DECLARE
    v_nome text;
BEGIN
    FOREACH v_nome IN ARRAY ARRAY['A', 'B', 'C'] LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
        SELECT p.preventivo_id, a.articolo_id, v_nome, 10.00, 1,
               (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1)
          FROM _prev p, _art a;
    END LOOP;
END
$righe$;

CREATE OR REPLACE FUNCTION pg_temp.id_di(p_nome text)
RETURNS bigint LANGUAGE sql AS $f$
    SELECT pr.id FROM vendite.preventivi_righe pr
     WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev) AND pr.descrizione = p_nome;
$f$;

CREATE OR REPLACE FUNCTION pg_temp.posizioni()
RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(pr.descrizione || '=' || pr.riga_nr, ',' ORDER BY pr.riga_nr)
      FROM vendite.preventivi_righe pr
     WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev);
$f$;

CREATE OR REPLACE FUNCTION pg_temp.frecce()
RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(v.descrizione || ':' || COALESCE(v.sale_blocco_reason, '-') || '/'
                      || COALESCE(v.scende_blocco_reason, '-'), ',' ORDER BY v.riga_nr)
      FROM vendite.vw_preventivi_righe_dettaglio v
     WHERE v.preventivo_id = (SELECT preventivo_id FROM _prev);
$f$;

-- I buchi: la porta della posizione, dal proprietario della tabella.
SELECT script.fn_righe_posizioni_applica(
           'vendite.preventivi_righe', (SELECT preventivo_id FROM _prev),
           ARRAY[pg_temp.id_di('C'), pg_temp.id_di('B')], ARRAY[6, 5]);

SELECT is(pg_temp.posizioni(), 'A=1,B=5,C=6',
    '1) la fixture: le righe 1, 5, 6');

-- ============================================================
-- 2-6) Le frecce e lo scambio sopra i buchi
-- ============================================================
SELECT is(pg_temp.frecce(), 'A:GIA_IN_CIMA/-,B:-/-,C:-/GIA_IN_FONDO',
    '2) le frecce dalla vista: i buchi non fanno bordo');

CREATE TEMP TABLE _esito AS
SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('A'), 'GIU') AS riga_nr;

SELECT is(pg_temp.posizioni(), 'B=1,A=5,C=6',
    '3) «giu''» sulla 1 la scambia con la 5: i buchi restano dove sono');

SELECT is((SELECT riga_nr FROM _esito), 5,
    '4) il verbo restituisce il riga_nr finale');

SELECT vendite.fn_documento_riga_scambia('PREVENTIVO', pg_temp.id_di('C'), 'SU');

SELECT is(pg_temp.posizioni(), 'B=1,C=5,A=6',
    '5) «su» sull''ultima la scambia con quella a 5');

SELECT is(pg_temp.frecce(), 'B:GIA_IN_CIMA/-,C:-/-,A:-/GIA_IN_FONDO',
    '6) le frecce dalla vista, dopo i due scambi');

SELECT * FROM finish();
ROLLBACK;
