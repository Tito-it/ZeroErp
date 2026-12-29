-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: helper generiche script.* dei componenti dei kit, provate sulle righe di preventivo
--   (script.fn_ricalcola_prezzo_padre_da_componenti,
--    script.trgfn_componenti_guard_coerenza_bom,
--    script.trgfn_componenti_calcola_quantita,
--    script.trgfn_componenti_propaga_qta)
--
-- Indice test:
--   1)  prezzo del kit = somma di prezzo x coefficiente dei componenti attivi
--   2)  un componente spento esce dalla somma
--   3)  nessun componente attivo -> prezzo 0
--   4)  guard: la riga padre non e' un kit -> E_DOC_RIGA_NON_COMPOSITO
--   5)  guard: legame della distinta di un altro kit -> E_DOC_COMPONENTE_NON_BOM
--   6)  guard: articolo diverso da quello del legame -> E_DOC_COMPONENTE_ID_INCOERENTE
--   7)  guard: un componente NASCOSTO in fattura e' ammesso
--   8)  guard: legame finito prima della data del documento -> E_DOC_COMPONENTE_BOM_NON_VALIDA
--   9)  guard: componente della distinta, in vigore -> ammesso
--   10) calcola_quantita: quantita = coefficiente x quantita' della riga, non quella scritta
--   11) propaga_qta: cambia la quantita' della riga -> i componenti la seguono
--   12) propaga_qta: quantita' invariata -> i componenti non si toccano
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce») e ogni
--   caso e' provato. Prima 1 e 2 erano veri anche senza dati (CASE ... THEN TRUE, OR TRUE),
--   3, 7 e 8 erano pass(), 9-12 guardavano solo che il trigger ci fosse. Il 7 dichiarava
--   E_DOC_COMPONENTE_NON_ESPOSTO, un controllo ritirato il 2026-05-13: ora prova la regola
--   di oggi, cioe' che il componente nascosto si scrive.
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

SELECT plan(12);

-- =========================================================
-- Fixture: un preventivo in bozza, una riga di quantita' 3 per caso.
--   PREZZI    kit: OBB obbligatorio (coeff. 1), FAC facoltativo (coeff. 2)
--   VUOTO     kit col solo FAC (coeff. 2): spento lui, non resta niente
--   GUARD     kit con OBB, NASC (nascosto in fattura) e FINITO (legame gia' chiuso)
--   SEMPLICE  un articolo che non e' un kit
-- =========================================================
CREATE TEMP TABLE _p AS
SELECT * FROM dbops.fn_pgtap_crea_preventivo('helper componenti');

CREATE TEMP TABLE _a AS
SELECT v.sigla,
       dbops.fn_pgtap_crea_articolo('PGT-HLP-' || v.sigla, false, p_is_composito => v.kit) AS id
  FROM (VALUES ('PREZZI', true), ('VUOTO', true), ('GUARD', true), ('SEMPLICE', false),
               ('OBB', false), ('FAC', false), ('NASC', false), ('FINITO', false)) AS v(sigla, kit);

INSERT INTO catalogo.articoli_componenti
    (prodotto_id, componente_id, coeff_qta, valido_dal, valido_al, esposizione_in_fattura, obbligatorio)
SELECT k.id, c.id, v.coeff, script.fn_data_operativa() - 60, script.fn_data_operativa() + v.fine,
       v.esposizione, v.obbl
  FROM (VALUES ('PREZZI', 'OBB',    1, NULL::int, 'DESCRITTIVO', true),
               ('PREZZI', 'FAC',    2, NULL,      'DESCRITTIVO', false),
               ('VUOTO',  'FAC',    2, NULL,      'DESCRITTIVO', false),
               ('GUARD',  'OBB',    2, NULL,      'DESCRITTIVO', true),
               ('GUARD',  'NASC',   1, NULL,      'NASCOSTO',    false),
               ('GUARD',  'FINITO', 1, -10,       'DESCRITTIVO', false))
           AS v(kit, comp, coeff, fine, esposizione, obbl)
  JOIN _a k ON k.sigla = v.kit
  JOIN _a c ON c.sigla = v.comp;

CREATE TEMP TABLE _r (caso text, riga_id bigint);
DO $righe$
DECLARE
    r      record;
    v_riga bigint;
BEGIN
    FOR r IN SELECT * FROM _a WHERE sigla IN ('PREZZI', 'VUOTO', 'GUARD', 'SEMPLICE') ORDER BY sigla LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, qta_operativa, uom_operativa_id, prezzo_unitario, iva_id)
        SELECT (SELECT preventivo_id FROM _p), a.id, 'Fixture pgTAP: ' || r.sigla, 3, a.uom_id, 1,
               (SELECT i.id FROM config.iva i WHERE i.attivo AND i.aliquota_iva > 0 ORDER BY i.id LIMIT 1)
          FROM catalogo.articoli a WHERE a.id = r.id
        RETURNING id INTO v_riga;
        INSERT INTO _r VALUES (r.sigla, v_riga);
    END LOOP;
END
$righe$;

-- Scrive un componente sotto una riga: il legame e' quello di (kit, componente) in distinta,
--   l'articolo quello indicato. Rende chi l'ha rifiutato; NULL = scritto.
--   La quantita' scritta e' 99: quella vera la mette il trigger.
CREATE FUNCTION pg_temp.scrivi(p_riga text, p_kit text, p_comp text, p_prezzo numeric,
                               p_articolo text DEFAULT NULL) RETURNS text LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_codice_errore(format(
        $q$ INSERT INTO vendite.preventivi_righe_componenti
                (riga_preventivo_id, articolo_componente_id, componente_id, coeff_qta_snapshot,
                 quantita, prezzo_unitario, origine_prezzo, uom_operativa_id)
            SELECT %s, ac.id, a.id, ac.coeff_qta, 99, %s, 'MANUALE', a.uom_id
              FROM catalogo.articoli_componenti ac, catalogo.articoli a
             WHERE ac.prodotto_id = %L AND ac.componente_id = %L AND a.id = %L $q$,
        (SELECT riga_id FROM _r WHERE caso = p_riga), p_prezzo,
        (SELECT id FROM _a WHERE sigla = p_kit), (SELECT id FROM _a WHERE sigla = p_comp),
        (SELECT id FROM _a WHERE sigla = coalesce(p_articolo, p_comp))))
$f$;
-- Il prezzo della riga.
CREATE FUNCTION pg_temp.prezzo(p_riga text) RETURNS numeric LANGUAGE sql AS $f$
    SELECT trim_scale(prezzo_unitario) FROM vendite.preventivi_righe
     WHERE id = (SELECT riga_id FROM _r WHERE caso = p_riga)
$f$;
-- I componenti di una riga: sigla=quantita', in ordine di sigla.
CREATE FUNCTION pg_temp.componenti(p_riga text) RETURNS text LANGUAGE sql AS $f$
    SELECT coalesce(string_agg(a.sigla || '=' || trim_scale(c.quantita), ' ' ORDER BY a.sigla), '-')
      FROM vendite.preventivi_righe_componenti c JOIN _a a ON a.id = c.componente_id
     WHERE c.riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = p_riga)
$f$;
-- Le versioni fisiche delle righe dei componenti: cambiano a ogni UPDATE, anche a valori uguali.
CREATE FUNCTION pg_temp.versioni(p_riga text) RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(c.ctid::text, ' ' ORDER BY c.id)
      FROM vendite.preventivi_righe_componenti c
     WHERE c.riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = p_riga)
$f$;

-- Le scritture stanno in istruzioni a parte: chi rilegge non vede cio' che scrive la stessa.
CREATE TEMP TABLE _esiti (caso text, errore text);
INSERT INTO _esiti SELECT 'prezzi obb', pg_temp.scrivi('PREZZI', 'PREZZI', 'OBB', 10);
INSERT INTO _esiti SELECT 'prezzi fac', pg_temp.scrivi('PREZZI', 'PREZZI', 'FAC', 20);
INSERT INTO _esiti SELECT 'vuoto fac',  pg_temp.scrivi('VUOTO',  'VUOTO',  'FAC', 20);

-- =========================================================
-- 1-3) fn_ricalcola_prezzo_padre_da_componenti (la chiama il trigger z90 dei componenti)
-- =========================================================
SELECT is(pg_temp.prezzo('PREZZI'), 50::numeric,
    '1) prezzo del kit: 10 x 1 + 20 x 2 = 50');

UPDATE vendite.preventivi_righe_componenti SET attivo = false
 WHERE riga_preventivo_id IN (SELECT riga_id FROM _r WHERE caso IN ('PREZZI', 'VUOTO'))
   AND componente_id = (SELECT id FROM _a WHERE sigla = 'FAC');

SELECT is(pg_temp.prezzo('PREZZI'), 10::numeric,
    '2) spento il facoltativo, il prezzo del kit e'' quello del solo obbligatorio');
SELECT is(pg_temp.prezzo('VUOTO'), 0::numeric,
    '3) nessun componente attivo: il prezzo del kit e'' 0');

-- =========================================================
-- 4-9) guard di coerenza con la distinta
-- =========================================================
SELECT is(pg_temp.scrivi('SEMPLICE', 'GUARD', 'OBB', 10), 'E_DOC_RIGA_NON_COMPOSITO',
    '4) riga di un articolo che non e'' un kit: E_DOC_RIGA_NON_COMPOSITO');
SELECT is(pg_temp.scrivi('GUARD', 'PREZZI', 'FAC', 10), 'E_DOC_COMPONENTE_NON_BOM',
    '5) legame della distinta di un altro kit: E_DOC_COMPONENTE_NON_BOM');
SELECT is(pg_temp.scrivi('GUARD', 'GUARD', 'OBB', 10, 'FAC'), 'E_DOC_COMPONENTE_ID_INCOERENTE',
    '6) articolo diverso da quello del legame: E_DOC_COMPONENTE_ID_INCOERENTE');

INSERT INTO _esiti SELECT 'nascosto', pg_temp.scrivi('GUARD', 'GUARD', 'NASC', 10);
SELECT is((SELECT coalesce(errore, 'passa') FROM _esiti WHERE caso = 'nascosto')
              || '/' || pg_temp.componenti('GUARD'), 'passa/NASC=3',
    '7) componente nascosto in fattura: ammesso, e la riga c''e''');

SELECT is(pg_temp.scrivi('GUARD', 'GUARD', 'FINITO', 10), 'E_DOC_COMPONENTE_BOM_NON_VALIDA',
    '8) legame finito prima della data del documento: E_DOC_COMPONENTE_BOM_NON_VALIDA');

INSERT INTO _esiti SELECT 'valido', pg_temp.scrivi('GUARD', 'GUARD', 'OBB', 10);
SELECT is((SELECT coalesce(errore, 'passa') FROM _esiti WHERE caso = 'valido'), 'passa',
    '9) componente della distinta, in vigore: ammesso');

-- =========================================================
-- 10) calcola_quantita
-- =========================================================
SELECT is(pg_temp.componenti('GUARD'), 'NASC=3 OBB=6',
    '10) quantita'' = coefficiente x quantita'' della riga (1 x 3, 2 x 3), non la 99 scritta');

-- =========================================================
-- 11-12) propaga_qta: prima il caso che non deve scattare, poi quello che deve
-- =========================================================
CREATE TEMP TABLE _versioni AS SELECT 'prima'::text AS quando, pg_temp.versioni('GUARD') AS v;
UPDATE vendite.preventivi_righe SET descrizione = descrizione || ' bis', qta_operativa = 3
 WHERE id = (SELECT riga_id FROM _r WHERE caso = 'GUARD');
INSERT INTO _versioni SELECT 'invariata', pg_temp.versioni('GUARD');
UPDATE vendite.preventivi_righe SET qta_operativa = 5
 WHERE id = (SELECT riga_id FROM _r WHERE caso = 'GUARD');
INSERT INTO _versioni SELECT 'cambiata', pg_temp.versioni('GUARD');

SELECT is(pg_temp.componenti('GUARD'), 'NASC=5 OBB=10',
    '11) la quantita'' della riga passa da 3 a 5: i componenti la seguono');
-- Il confronto col caso cambiato dice che la misura sa vedere un UPDATE.
SELECT is(
    (SELECT (max(v) FILTER (WHERE quando = 'invariata') = max(v) FILTER (WHERE quando = 'prima'))::text
            || '/' ||
            (max(v) FILTER (WHERE quando = 'cambiata') = max(v) FILTER (WHERE quando = 'invariata'))::text
       FROM _versioni),
    'true/false',
    '12) quantita'' invariata: i componenti non vengono riscritti (con quella cambiata si'')');

SELECT * FROM finish();
ROLLBACK;
