-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
-- Il reso di una riga di fattura che il plafond ha coperto in parte: due parti, due
--   IVA, e il reso si divide fra loro in proporzione.
--   Brief: brief-db-be-residui-fattura-numerata §8.1 (D-RF-7, D-RF-8, Tid 2026-12-27).
--   ChangeSet: 20261227-14 (i tetti), -15 (il guard del ponte), -16 (il verbo).
--
-- Il mondo si fabbrica. La spezzatura la scrive il backend
--   (plafond_fattura_service): qui la ricalca pg_temp.spezza, sulla riga vera della
--   fattura in bozza.
--
-- Elenco test (plan 11):
--  Partita A: 10 pezzi a 250.000, 4 al titolo (prezzo corretto 250.000,0025) e 6
--  all'ordinaria (249.999,998333)
--   1) ⭐ reso di 5: due rettifiche, 2 sulla capofila e 3 sulla parte, ognuna col suo #RET
--   2) ...ognuna porta l'IVA della sua riga, e il prezzo CONCORDATO (la riga non e'
--      resa per intero)
--   3) la riga esce dalla coda, e la partita pareggia a rettifiche emesse
--   4) ⭐ reso degli altri 5 (prima rifiutato: la capofila ha 4 pezzi): le parti si
--      chiudono esatte, 4 e 6
--   5) ⛔ il tetto del documento conta le due parti: un pezzo oltre i 10 e' rifiutato
--  Partita B: la stessa riga, resa tutta in una volta
--   6) ⭐ ogni parte rende il suo importo: quantita' della riga e prezzo corretto
--   7) l'annullo dell'accredito toglie le due parti, e la riga torna in coda intera
--  Partita C: una frazione che non finisce (1 pezzo su 3 coperto per 1/3)
--   8) tre resi da 1: le parti chiudono esatte, senza scarti
--  Partita D: un kit, due componenti con coefficiente 2 e 0,5
--   9) ⭐ ogni parte e' un kit intero: stessa quota padre sui due componenti
--  10) ...e la partita resta misurabile e pareggia
--  Partite E e F: due bolle fuse in una riga di fattura sola
--  11) ⭐ accreditata la prima, la seconda si accredita ancora
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP reso riga spezzata');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(11);

CREATE TEMP TABLE t_com AS
SELECT c.commessa_id
  FROM dbops.fn_pgtap_crea_commessa('reso riga spezzata', NULL,
           (SELECT billing_account_id FROM t_mondo), p_con_sorgente_root => true) c;

-- Due IVA diverse: quella del titolo e l'ordinaria.
CREATE TEMP TABLE t_iva AS
SELECT min(i.id) AS titolo, max(i.id) AS ordinaria FROM config.iva i WHERE i.attivo IS TRUE;

CREATE TEMP TABLE t_p (k text PRIMARY KEY, articolo_id uuid, ddt_id bigint, ddt_uid uuid, ddt_riga_id bigint, seg text);
CREATE TEMP TABLE t_a (k text, comp text, attivita_id bigint, riga_id bigint);

-- Una partita di merce: ordine, bolla consegnata.
CREATE FUNCTION pg_temp.partita(p_k text, p_qta numeric, p_prezzo numeric) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_art uuid := dbops.fn_pgtap_crea_articolo('PGTAP-RSP-' || p_k, false);
BEGIN
    INSERT INTO t_p
    SELECT p_k, v_art, b.ddt_id, b.ddt_uid, b.ddt_riga_id,
           script.fn_segment_key('DDT_VENDITA', b.ddt_uid::text, b.ddt_riga_id)
      FROM dbops.fn_pgtap_crea_ddt_da_ordine('reso spezzata ' || p_k,
               p_billing_account_id   => (SELECT billing_account_id FROM t_mondo),
               p_quantita             => p_qta,
               p_prezzo               => p_prezzo,
               p_articolo_id          => v_art,
               p_fatturazione_trigger => 'CONSEGNATO') b;
END $f$;

-- L'attivita' di una partita che non e' un kit.
CREATE FUNCTION pg_temp.attivita(p_k text, p_qta numeric, p_prezzo numeric) RETURNS bigint
LANGUAGE sql AS $f$
    SELECT a.attivita_id
      FROM t_p p,
           dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM t_com), p_prezzo,
               p_articolo_id      => p.articolo_id,
               p_sorgente_codice  => 'DDT_VENDITA',
               p_sorgente_chiave  => p.ddt_uid::text,
               p_sorgente_riga_id => p.ddt_riga_id,
               p_quantita         => p_qta) a
     WHERE p.k = p_k
$f$;

CREATE FUNCTION pg_temp.fattura(p_k text, p_qta numeric, p_prezzo numeric) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_att bigint := pg_temp.attivita(p_k, p_qta, p_prezzo);
BEGIN
    INSERT INTO t_a
    SELECT p_k, '-', v_att, f.fattura_riga_id
      FROM dbops.fn_pgtap_fattura_attivita('reso spezzata ' || p_k, ARRAY[v_att]) f;
END $f$;

-- La spezzatura, come la scrive il backend: la capofila scende alla quota coperta,
-- la parte prende il resto. Il prezzo concordato nel meta solo se il prezzo cambia.
CREATE FUNCTION pg_temp.spezza(p_riga bigint, p_qta numeric, p_prezzo numeric, p_prezzo_resto numeric) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    r vendite.fatture_righe%ROWTYPE;
BEGIN
    SELECT * INTO r FROM vendite.fatture_righe WHERE id = p_riga;
    UPDATE vendite.fatture_righe
       SET qta = p_qta, prezzo_unitario = p_prezzo, iva_id = (SELECT titolo FROM t_iva),
           meta = COALESCE(meta, '{}') || CASE WHEN p_prezzo <> r.prezzo_unitario
                      THEN jsonb_build_object('prezzo_unitario_concordato', r.prezzo_unitario::text) ELSE '{}' END
     WHERE id = p_riga;
    INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id, qta,
           prezzo_unitario, iva_id, competenza_dal, competenza_al, riga_capofila_id, meta)
    SELECT r.fattura_id, (SELECT max(x.riga_nr) + 1 FROM vendite.fatture_righe x WHERE x.fattura_id = r.fattura_id),
           r.articolo_id, r.descrizione, r.uom_id, r.qta - p_qta, p_prezzo_resto, (SELECT ordinaria FROM t_iva),
           r.competenza_dal, r.competenza_al, r.id,
           CASE WHEN p_prezzo_resto <> r.prezzo_unitario
                THEN jsonb_build_object('prezzo_unitario_concordato', r.prezzo_unitario::text) ELSE '{}' END;
END $f$;

CREATE TEMP TABLE t_e (k text, giro int, resi_riga_id bigint, attivita_id bigint, riga_id bigint, qta numeric, qta_partita numeric);

-- Il reso di p_qta pezzi e il suo accredito, dal verbo.
CREATE FUNCTION pg_temp.rendi(p_k text, p_giro int, p_qta numeric) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_rr     bigint;
    v_codice text;
BEGIN
    SELECT x.resi_riga_id INTO v_rr
      FROM t_p p, dbops.fn_pgtap_crea_reso('reso spezzata ' || p_k || p_giro, p.ddt_id, p_qta,
                                           p_ddt_riga_id => p.ddt_riga_id) x
     WHERE p.k = p_k;
    INSERT INTO t_e
    SELECT p_k, p_giro, v_rr, e.commessa_attivita_id, e.fattura_riga_rettificata_id, e.qta, e.qta_partita
      FROM vendite.fn_accredita_riga_reso(v_rr) e;
    RETURN 'ok';
EXCEPTION WHEN SQLSTATE 'P0001' THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN v_codice;
END $f$;

-- Le rettifiche di un giro: parte, quantita' in commessa, quota, suffisso, prezzo.
CREATE FUNCTION pg_temp.esito(p_k text, p_giro int) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(CASE WHEN fr.riga_capofila_id IS NULL THEN 'capofila' ELSE 'parte' END
                      || ' ' || trim_scale(ca.quantita) || '/' || trim_scale(e.qta_partita)
                      || ' ' || substring(ca.segment_key FROM '#RET:[0-9]+')
                      || ' ' || trim_scale(ca.prezzo_snapshot),
                      ' | ' ORDER BY fr.riga_capofila_id NULLS FIRST, ca.segment_key)
      FROM t_e e
      JOIN vendite.commesse_attivita ca ON ca.id = e.attivita_id
      JOIN vendite.fatture_righe fr ON fr.id = e.riga_id
     WHERE e.k = p_k AND e.giro = p_giro
$f$;

CREATE FUNCTION pg_temp.partita_stato(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT m.stato || '/' || m.misurabile || '/' || trim_scale(m.rettificato)
      FROM t_p p, vendite.fn_partite_merce(ARRAY[p.ddt_id], NULL::bigint[]) m
     WHERE p.k = p_k AND m.ddt_riga_id = p.ddt_riga_id
$f$;

-- ============================================================
-- 1-5) Partita A
-- ============================================================
SELECT pg_temp.partita('A', 10, 250000);
SELECT pg_temp.fattura('A', 10, 250000);
SELECT pg_temp.spezza((SELECT riga_id FROM t_a WHERE k = 'A'), 4, 250000.0025, 249999.998333);

CREATE TEMP TABLE t_o (n int, o text);
INSERT INTO t_o SELECT 1, pg_temp.rendi('A', 1, 5);

SELECT is(
    (SELECT o FROM t_o WHERE n = 1) || ' ' || pg_temp.esito('A', 1),
    'ok capofila -2/2 #RET:1 250000 | parte -3/3 #RET:2 250000',
    '1) reso di 5 su 10, 4 al titolo: 2 sulla capofila e 3 sulla parte, ognuna col suo #RET e il prezzo concordato');

SELECT is(
    (SELECT string_agg((af.iva_id = i.titolo) || '/' || (af.iva_id = i.ordinaria), ' ' ORDER BY af.riga_capofila_id NULLS FIRST)
       FROM t_e e
       JOIN vendite.commesse_attivita ca ON ca.id = e.attivita_id
       JOIN vendite.fatture_righe af ON af.id = ca.fattura_riga_rettificata_id
      CROSS JOIN t_iva i
      WHERE e.k = 'A' AND e.giro = 1),
    'true/false false/true',
    '2) la rettifica della capofila punta alla riga con l''IVA del titolo, l''altra alla riga all''ordinaria');

DO $emetti$ BEGIN PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa((SELECT commessa_id FROM t_com), true, false); END $emetti$;

SELECT is(
    (SELECT count(*) FROM vendite.fn_resi_da_accreditare(ARRAY[(SELECT ddt_id FROM t_p WHERE k = 'A')], NULL::bigint[]))
        || ' ' || pg_temp.partita_stato('A'),
    '0 PAREGGIATA/true/-5',
    '3) la riga esce dalla coda, e a rettifiche emesse la partita pareggia');

INSERT INTO t_o SELECT 4, pg_temp.rendi('A', 2, 5);

SELECT is(
    (SELECT o FROM t_o WHERE n = 4) || ' ' || pg_temp.esito('A', 2) || ' totali='
        || (SELECT string_agg(trim_scale(x.q)::text, '+' ORDER BY x.cap NULLS FIRST)
              FROM (SELECT fr.riga_capofila_id AS cap, sum(e.qta) AS q
                      FROM t_e e JOIN vendite.fatture_righe fr ON fr.id = e.riga_id
                     WHERE e.k = 'A' GROUP BY 1) x),
    'ok capofila -2/2 #RET:3 250000 | parte -3/3 #RET:4 250000 totali=4+6',
    '4) il reso degli altri 5 si accredita, e le due parti si chiudono: 4 e 6');

CREATE FUNCTION pg_temp.oltre_il_tetto() RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
BEGIN
    INSERT INTO vendite.resi_righe_accrediti
           (resi_riga_id, fattura_riga_rettificata_id, qta, qta_partita, gruppo, commessa_attivita_id)
    SELECT (SELECT e.resi_riga_id FROM t_e e WHERE e.k = 'C' LIMIT 1), e.riga_id, 1, 1, 'pgtap#RET:99', e.attivita_id
      FROM t_e e
      JOIN vendite.fatture_righe fr ON fr.id = e.riga_id AND fr.riga_capofila_id IS NOT NULL
     WHERE e.k = 'A' AND e.giro = 1;
    RETURN 'scritto';
EXCEPTION WHEN SQLSTATE 'P0001' THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN v_codice;
END $f$;

-- Partita C prima del 5: gli presta una riga di reso che non e' di A (la coppia
-- reso/riga di fattura e' unica).
SELECT pg_temp.partita('C', 3, 100);
SELECT pg_temp.fattura('C', 3, 100);
SELECT pg_temp.spezza((SELECT riga_id FROM t_a WHERE k = 'C'), 1.0001, 100, 100);
INSERT INTO t_o SELECT 80 + g, pg_temp.rendi('C', g, 1) FROM generate_series(1, 3) g;

SELECT is(
    pg_temp.oltre_il_tetto(),
    'E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA',
    '5) resi i 10 pezzi, uno in piu'' e'' rifiutato: il tetto conta le due parti insieme');

-- ============================================================
-- 6-7) Partita B: tutto in una volta
-- ============================================================
SELECT pg_temp.partita('B', 10, 250000);
SELECT pg_temp.fattura('B', 10, 250000);
SELECT pg_temp.spezza((SELECT riga_id FROM t_a WHERE k = 'B'), 4, 250000.0025, 249999.998333);
INSERT INTO t_o SELECT 6, pg_temp.rendi('B', 1, 10);

SELECT is(
    (SELECT o FROM t_o WHERE n = 6) || ' ' || pg_temp.esito('B', 1) || ' importi='
        || (SELECT string_agg((round(e.qta * ca.prezzo_snapshot, 2) = fr.imponibile_riga)::text, '/')
              FROM t_e e
              JOIN vendite.commesse_attivita ca ON ca.id = e.attivita_id
              JOIN vendite.fatture_righe fr ON fr.id = e.riga_id
             WHERE e.k = 'B'),
    'ok capofila -4/4 #RET:1 250000.0025 | parte -6/6 #RET:2 249999.998333 importi=true/true',
    '6) reso intero: ogni parte rende il suo importo, col prezzo che la riga porta');

DO $annulla$ BEGIN
    PERFORM vendite.fn_annulla_accredito_riga_reso((SELECT min(resi_riga_id) FROM t_e WHERE k = 'B'), 'pgTAP: annullo');
END $annulla$;

SELECT is(
    (SELECT trim_scale(q.accredito_dovuto)::text
       FROM vendite.fn_resi_da_accreditare(ARRAY[(SELECT ddt_id FROM t_p WHERE k = 'B')], NULL::bigint[]) q)
        || ' ponte=' || (SELECT count(*) FROM vendite.resi_righe_accrediti a
                          WHERE a.resi_riga_id = (SELECT min(resi_riga_id) FROM t_e WHERE k = 'B')),
    '10 ponte=0',
    '7) l''annullo toglie le due parti, e la riga torna in coda per tutti i pezzi');

-- ============================================================
-- 8) Partita C: 1,0001 su 3
-- ============================================================
SELECT is(
    (SELECT string_agg(o, ',' ORDER BY n) FROM t_o WHERE n BETWEEN 81 AND 83) || ' '
        || (SELECT string_agg(trim_scale(x.q)::text, '+' ORDER BY x.cap NULLS FIRST)
              FROM (SELECT fr.riga_capofila_id AS cap, sum(e.qta) AS q
                      FROM t_e e JOIN vendite.fatture_righe fr ON fr.id = e.riga_id
                     WHERE e.k = 'C' GROUP BY 1) x),
    'ok,ok,ok 1.0001+1.9999',
    '8) tre resi da 1 su una frazione che non finisce: le due parti si chiudono esatte');

-- ============================================================
-- 9-10) Partita D: un kit
-- ============================================================
SELECT pg_temp.partita('D', 3, 100);

CREATE FUNCTION pg_temp.componente(p_comp text, p_coeff numeric, p_prezzo numeric) RETURNS bigint
LANGUAGE sql AS $f$
    SELECT u.attivita_id
      FROM t_p p
     CROSS JOIN t_mondo m
      JOIN anagrafiche.billing_account ba ON ba.id = m.billing_account_id
     CROSS JOIN LATERAL vendite.fn_upsert_commessa_attivita(
               p_commessa_id                   => (SELECT commessa_id FROM t_com),
               p_sorgente_tipo_id              => (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'DDT_VENDITA'),
               p_sorgente_chiave               => p.ddt_uid::text,
               p_segment_key                   => (p.seg || '#CMP:' || p_comp)::varchar,
               p_articolo_id                   => dbops.fn_pgtap_crea_articolo('PGTAP-RSP-D-' || p_comp, false),
               p_istanza_utility_id            => ba.istanza_utility_id,
               p_data_attivita                 => script.fn_data_operativa(),
               p_uom_id                        => (SELECT u.id FROM catalogo.unita_misura u WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1),
               p_quantita                      => 3 * p_coeff,
               p_competenza_mese               => script.fn_mese_di(script.fn_data_operativa()),
               p_competenza_dal                => script.fn_data_operativa(),
               p_competenza_al                 => script.fn_data_operativa(),
               p_prezzo_snapshot               => p_prezzo,
               p_prezzo_base_snapshot          => NULL,
               p_origine_prezzo                => NULL,
               p_tipo_variazione_applicata     => NULL,
               p_valore_variazione_applicata   => NULL,
               p_promo_id                      => NULL,
               p_contratto_id                  => NULL,
               p_categoria_cliente_id_snapshot => NULL,
               p_classe_utenza_id_snapshot     => NULL,
               p_tipo_doc_fiscale_id           => (SELECT t.id FROM config.tipi_doc_fiscale t WHERE t.attivo IS TRUE ORDER BY t.id LIMIT 1),
               p_valuta_id                     => (SELECT v.id FROM config.valute v ORDER BY v.id LIMIT 1),
               p_stato_approvazione            => 'APPROVATA',
               p_stato_emissione               => 'NON_EMESSA',
               p_tipo_movimento                => 'NORMALE',
               p_meta                          => jsonb_build_object('coeff_qta', p_coeff, 'componente_di', p.articolo_id::text,
                                                                     'esposizione', 'DESCRITTIVO', 'qta_padre', 3)) u
     WHERE p.k = 'D'
$f$;

CREATE TEMP TABLE t_kit AS
SELECT v.comp, pg_temp.componente(v.comp, v.coeff, 10) AS attivita_id
  FROM (VALUES ('C1', 2::numeric), ('C2', 0.5)) v(comp, coeff);

INSERT INTO t_a
SELECT 'D', k.comp, k.attivita_id, f.fattura_riga_id
  FROM dbops.fn_pgtap_fattura_attivita('reso spezzata D', ARRAY(SELECT attivita_id FROM t_kit ORDER BY comp)) f
  JOIN t_kit k ON k.attivita_id = f.attivita_id;

-- Coperto un terzo del kit: 1 kit su 3.
SELECT pg_temp.spezza(a.riga_id, CASE a.comp WHEN 'C1' THEN 2 ELSE 0.5 END, 10, 10) FROM t_a a WHERE a.k = 'D' ORDER BY a.comp;
INSERT INTO t_o SELECT 9, pg_temp.rendi('D', 1, 2);

-- 2 kit su 3, un terzo al titolo: 0,66667 (il coefficiente 0,5 lascia 5 decimali) e
-- il resto.
SELECT is(
    (SELECT o FROM t_o WHERE n = 9) || ' ' || pg_temp.esito('D', 1),
    'ok capofila -1.33334/0.66667 #RET:1 10 | capofila -0.333335/0.66667 #RET:1 10'
        || ' | parte -2.66666/1.33333 #RET:2 10 | parte -0.666665/1.33333 #RET:2 10',
    '9) un kit: ogni parte e'' un kit intero, con la stessa quota padre sui due componenti');

DO $emetti$ BEGIN PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa((SELECT commessa_id FROM t_com), true, false); END $emetti$;

SELECT is(
    pg_temp.partita_stato('D'),
    'PAREGGIATA/true/-2',
    '10) la partita del kit resta misurabile, e pareggia');

-- ============================================================
-- 11) Due bolle in una riga di fattura
-- ============================================================
SELECT pg_temp.partita('E', 5, 20);
SELECT pg_temp.partita('F', 5, 20);
SELECT pg_temp.fattura('E', 5, 20);

-- L'attivita' della seconda bolla sulla stessa riga: 10 pezzi in tutto.
CREATE TEMP TABLE t_f2 AS SELECT pg_temp.attivita('F', 5, 20) AS attivita_id;
DO $emetti$ BEGIN PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa((SELECT commessa_id FROM t_com), true, false); END $emetti$;
UPDATE vendite.fatture_righe SET qta = 10 WHERE id = (SELECT riga_id FROM t_a WHERE k = 'E');
UPDATE vendite.attivita_fatturabili SET fattura_riga_id = (SELECT riga_id FROM t_a WHERE k = 'E')
 WHERE commessa_attivita_id = (SELECT attivita_id FROM t_f2);

INSERT INTO t_o SELECT 11, pg_temp.rendi('E', 1, 5);
INSERT INTO t_o SELECT 12, pg_temp.rendi('F', 1, 5);

SELECT is(
    (SELECT string_agg(o, ' ' ORDER BY n) FROM t_o WHERE n IN (11, 12))
        || ' ' || pg_temp.esito('E', 1) || ' ; ' || pg_temp.esito('F', 1),
    'ok ok capofila -5/5 #RET:1 20 ; capofila -5/5 #RET:1 20',
    '11) due bolle in una riga di fattura: accreditata la prima, la seconda si accredita ancora');

SELECT * FROM finish();
ROLLBACK;
