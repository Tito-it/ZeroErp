-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la descrizione e le note di riga viaggiano con la riga lungo la
--   catena di vendita. Il building block della copia delle note di riga
--   (script.fn_note_righe_copia), le cinque generazioni che lo chiamano, la
--   descrizione sulla riga di commessa (vendite.fn_upsert_commessa_attivita)
--   e sull'attivita' fatturabile, con le note, all'emissione
--   (vendite.fn_emit_attivita_fatturabili_da_commessa).
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 2, lotto C
--   (D-RD-3, D-RD-14, D-RD-22, D-RD-23; §11.2 K-5). ChangeSet 20261208-33 … -47.
--   V-C-1 (Tid, 2026-12-09): il pezzo di un kit non e' la riga del kit
--   (vendite.fn_riga_documento_dell_attivita, 20261208-53 … -56). Il nome e le
--   note del kit fino alla testa in fattura: vendite/test-righe-catena-kit-v1.
--
-- Elenco test (plan 19):
--   1) ⭐ PRESIDIO: il building block e' SECURITY INVOKER, VOLATILE, e lo
--      chiamano ESATTAMENTE le otto strade delle note di riga
--   2) elenchi di lunghezza diversa: E_DBOPS_CHIAMATA_NON_VALIDA
--   3) ⭐ preventivo -> ordine: le note di riga sulla riga d'ordine, con
--      posizione, ordine e flag di stampa
--   4) ...e la nota di testata del preventivo resta sua
--   5) la copia ripetuta con p_una_volta: niente di nuovo
--   6) ...senza: tutto, in coda alle note che la riga ha gia' (seq)
--   7) revisione del preventivo: le note di riga sulla revisione nuova
--   8) ⭐ ordine -> bolla: le note di riga, e la posizione dal database
--   9) reso -> bolla di riconsegna: le note di riga
--  10) offerta -> ordine: le note dell'eccezione sulla riga che ne nasce
--  10-bis) ⭐ revisione dell'offerta: le note di riga dell'eccezione sull'eccezione
--      della revisione nuova, e la nota di testata resta della rev N
--      (20261208-60)
--  11) ⭐ la riga di commessa prende la descrizione della riga di documento
--      da cui nasce; senza documento, quella dell'articolo
--  11-bis) ⭐ il pezzo di un kit (cita la riga del kit, con l'articolo del
--      componente) tiene la descrizione del suo articolo
--  11-ter) ⭐ ...e all'emissione non prende le note della riga del kit
--  12) ⭐ l'emissione: l'attivita' fatturabile ha la descrizione della riga di
--      commessa e le note della riga di documento; senza documento, nessuna
--  13) ⭐ la riemissione riscrive le note: quella aggiunta sull'attivita' se ne
--      va, quelle del documento restano una volta sola
--  14) ...e la descrizione segue la riga di commessa
--  15) la riga di fattura prende le note dell'attivita' (la copia K-4, ora dal
--      building block)
--  16) la rettifica prende la descrizione della riga di fattura che corregge
--
-- ⚠️ Non provato qui: la copia sotto FORCE ROW LEVEL SECURITY. Il building
--   block e' INVOKER: legge e scrive sotto le policy di chi chiama, provate dai
--   test rls/ delle note.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: i documenti dai builder dbops.fn_pgtap_crea_*
--   in bozza, le note di riga scritte in bozza, poi lo stato dal verbo
--   (dbops.fn_pgtap_porta_a_stato) e la generazione con la madre vera. Si
--   legge solo il seed degli stili di nota.
-- ------------------------------------------------------------

BEGIN;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(19);

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

CREATE TEMP TABLE _stile AS
SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE';

-- Le note di riga di prova su una riga: una prima (da stampare), due dopo
-- (la prima interna). Piu' una nota di testata sul documento.
CREATE FUNCTION pg_temp.scrivi_note(p_tipo text, p_testata bigint, p_riga bigint) RETURNS void
LANGUAGE sql AS $f$
    INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq,
                              testo, in_stampa, id_stile)
    SELECT p_tipo, p_testata, p_riga, 'RIGA', v.posizione, v.seq, v.testo, v.in_stampa, s.id
      FROM _stile s,
           (VALUES ('BEFORE', 1, 'prima', true),
                   ('AFTER',  1, 'dopo',  false),
                   ('AFTER',  2, 'dopo bis', true)) AS v(posizione, seq, testo, in_stampa);
    INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, posizione, testo, id_stile)
    SELECT p_tipo, p_testata, 'DOCUMENTO', 'HEADER', 'di testata', s.id FROM _stile s;
$f$;

-- Le note di riga di una riga, nell'ordine di stampa.
CREATE FUNCTION pg_temp.note_di(p_tipo text, p_riga bigint) RETURNS text
LANGUAGE sql AS $f$
    SELECT string_agg(n.posizione || '|' || n.testo || '|' || n.in_stampa, ','
                      ORDER BY n.posizione DESC, n.seq)
      FROM vendite.note n
     WHERE n.target_tipo = p_tipo AND n.anchor_tipo = 'RIGA' AND n.target_riga_id = p_riga;
$f$;

CREATE FUNCTION pg_temp.attese() RETURNS text LANGUAGE sql AS
$f$ SELECT 'BEFORE|prima|true,AFTER|dopo|false,AFTER|dopo bis|true' $f$;

-- ============================================================
-- 1-2) Il building block
-- ============================================================
SELECT is(
    (SELECT p.prosecdef::text || '|' || p.provolatile::text || '|'
            || (SELECT string_agg(c.oid::regproc::text, ',' ORDER BY c.oid::regproc::text)
                  FROM pg_catalog.pg_proc c
                 WHERE c.prosrc LIKE '%script.fn_note_righe_copia(%'
                   AND c.oid <> p.oid)
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.fn_note_righe_copia(regclass, text, bigint[], text, bigint, bigint[], boolean, text, text, text)'::regprocedure),
    'false|v|vendite.fn_crea_revisione_offerta,vendite.fn_crea_revisione_preventivo,vendite.fn_emit_attivita_fatturabili_da_commessa,'
    'vendite.fn_genera_ddt_da_ordine,vendite.fn_genera_ddt_riconsegna,vendite.fn_genera_ordine_da_offerta,'
    'vendite.fn_push_preventivo_a_ordine,vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura',
    '1) PRESIDIO: INVOKER, VOLATILE, chiamato dalle otto strade delle note di riga');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_note_righe_copia('vendite.note', 'PREVENTIVO', ARRAY[1, 2]::bigint[],
                                            'ORDINE_VENDITA', 1, ARRAY[1]::bigint[], false)$$),
    'E_DBOPS_CHIAMATA_NON_VALIDA',
    '2) elenchi di lunghezza diversa: E_DBOPS_CHIAMATA_NON_VALIDA');

-- ============================================================
-- 3-6) Preventivo -> ordine
-- ============================================================
CREATE TEMP TABLE _p1 AS
SELECT p.preventivo_id, p.preventivo_riga_id
  FROM dbops.fn_pgtap_crea_preventivo_con_righe('pgTAP catena push', 'DRAFT') p;
SELECT pg_temp.scrivi_note('PREVENTIVO', preventivo_id, preventivo_riga_id) FROM _p1;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.preventivi', (SELECT preventivo_id FROM _p1), 'EMESSO');
SELECT dbops.fn_pgtap_porta_a_stato('vendite.preventivi', (SELECT preventivo_id FROM _p1), 'ACCETTATO');

CREATE TEMP TABLE _o1 AS
SELECT vendite.fn_push_preventivo_a_ordine((SELECT preventivo_id FROM _p1)) AS ordine_id;
CREATE TEMP TABLE _o1r AS
SELECT r.id FROM vendite.ordini_righe r
 WHERE r.ordine_id = (SELECT ordine_id FROM _o1)
   AND r.preventivo_riga_id = (SELECT preventivo_riga_id FROM _p1);

SELECT is(pg_temp.note_di('ORDINE_VENDITA', (SELECT id FROM _o1r)), pg_temp.attese(),
    '3) preventivo -> ordine: le note di riga sulla riga d''ordine, con posizione, ordine e flag di stampa');

SELECT is(
    (SELECT count(*)::int FROM vendite.note n
      WHERE n.target_tipo = 'ORDINE_VENDITA' AND n.target_id = (SELECT ordine_id FROM _o1)
        AND n.anchor_tipo = 'DOCUMENTO'),
    0,
    '4) la nota di testata del preventivo resta sua');

SELECT is(
    script.fn_note_righe_copia('vendite.note', 'PREVENTIVO', ARRAY[(SELECT preventivo_riga_id FROM _p1)],
                               'ORDINE_VENDITA', (SELECT ordine_id FROM _o1),
                               ARRAY[(SELECT id FROM _o1r)], true),
    0,
    '5) la copia ripetuta con p_una_volta: niente di nuovo');

-- La chiamata e la lettura in due istruzioni: nella stessa, le scritture della
-- funzione non si vedrebbero.
CREATE TEMP TABLE _copia AS
SELECT script.fn_note_righe_copia('vendite.note', 'PREVENTIVO', ARRAY[(SELECT preventivo_riga_id FROM _p1)],
                                  'ORDINE_VENDITA', (SELECT ordine_id FROM _o1),
                                  ARRAY[(SELECT id FROM _o1r)], false) AS n;

SELECT is(
    (SELECT n FROM _copia)::text
    || '|' || (SELECT string_agg(n.posizione || ':' || n.seq, ',' ORDER BY n.posizione DESC, n.seq)
                 FROM vendite.note n
                WHERE n.target_tipo = 'ORDINE_VENDITA' AND n.target_riga_id = (SELECT id FROM _o1r)),
    '3|BEFORE:0,BEFORE:1,AFTER:0,AFTER:1,AFTER:2,AFTER:3',
    '6) senza p_una_volta: tutto, in coda alle note che la riga ha gia''');

-- ============================================================
-- 7) Revisione del preventivo
-- ============================================================
CREATE TEMP TABLE _p2 AS
SELECT p.preventivo_id, p.preventivo_riga_id
  FROM dbops.fn_pgtap_crea_preventivo_con_righe('pgTAP catena revisione', 'DRAFT') p;
SELECT pg_temp.scrivi_note('PREVENTIVO', preventivo_id, preventivo_riga_id) FROM _p2;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.preventivi', (SELECT preventivo_id FROM _p2), 'EMESSO');

CREATE TEMP TABLE _p2n AS
SELECT r.nuovo_preventivo_id FROM vendite.fn_crea_revisione_preventivo((SELECT preventivo_id FROM _p2)) r;

SELECT is(
    (SELECT pg_temp.note_di('PREVENTIVO', pr.id) FROM vendite.preventivi_righe pr
      WHERE pr.preventivo_id = (SELECT nuovo_preventivo_id FROM _p2n)),
    pg_temp.attese(),
    '7) revisione del preventivo: le note di riga sulla revisione nuova');

-- ============================================================
-- 8) Ordine -> bolla
-- ============================================================
CREATE TEMP TABLE _o2 AS
SELECT o.ordine_id, o.ordine_uid, o.ordine_riga_id, o.articolo_id, o.billing_account_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pgTAP catena bolla', 'DRAFT',
           p_righe => '[{"descrizione": "Riga d''ordine della catena"}]'::jsonb) o;
SELECT pg_temp.scrivi_note('ORDINE_VENDITA', ordine_id, ordine_riga_id) FROM _o2;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _o2), 'CONFERMATO');

CREATE TEMP TABLE _d2 AS
SELECT vendite.fn_genera_ddt_da_ordine((SELECT ordine_id FROM _o2)) AS ddt_id;

SELECT is(
    (SELECT dr.riga_nr || '|' || pg_temp.note_di('DDT_VENDITA', dr.id)
       FROM vendite.ddt_righe dr WHERE dr.ddt_id = (SELECT ddt_id FROM _d2)),
    '1|' || pg_temp.attese(),
    '8) ordine -> bolla: le note di riga, e la posizione dal database');

-- ============================================================
-- 9) Reso -> bolla di riconsegna
-- ============================================================
CREATE TEMP TABLE _r AS
SELECT r.reso_id, r.resi_riga_id
  FROM dbops.fn_pgtap_crea_reso('pgTAP catena riconsegna', p_tipo_reso_codice => 'RESO_PER_RICONSEGNA',
                                p_stato_codice_interno => 'DRAFT') r;
SELECT pg_temp.scrivi_note('RESO_VENDITA', reso_id, resi_riga_id) FROM _r;
SELECT dbops.fn_pgtap_porta_a_stato('vendite.resi', (SELECT reso_id FROM _r), 'CONFERMATO');

CREATE TEMP TABLE _d3 AS
SELECT vendite.fn_genera_ddt_riconsegna((SELECT reso_id FROM _r)) AS ddt_id;

SELECT is(
    (SELECT pg_temp.note_di('DDT_VENDITA', dr.id) FROM vendite.ddt_righe dr
      WHERE dr.ddt_id = (SELECT ddt_id FROM _d3) AND dr.sorgente_riga = (SELECT resi_riga_id FROM _r)),
    pg_temp.attese(),
    '9) reso -> bolla di riconsegna: le note di riga');

-- ============================================================
-- 10) Offerta -> ordine
-- ============================================================
CREATE TEMP TABLE _off (offerta_id bigint, eccezione_id bigint);
DO $fx$
DECLARE
    v_off  vendite.offerte_commerciali.id%TYPE;
    v_ecc  vendite.offerte_commerciali_eccezioni.id%TYPE;
    v_art  catalogo.articoli.id%TYPE;
    v_qta  vendite.offerte_commerciali_eccezioni.qta_operativa%TYPE;
BEGIN
    SELECT o.offerta_id INTO v_off FROM dbops.fn_pgtap_crea_offerta('pgTAP catena offerta') o;
    v_art := dbops.fn_pgtap_crea_articolo(
                 ('PGT-CAT-OFF-' || substr(md5(clock_timestamp()::text), 1, 8))::varchar, false);
    SELECT 1.00 INTO v_qta FROM vendite.fn_articolo_erogazioni(v_art) e
     WHERE e.e_default AND e.fonte_quantita_attesa = 'FISSA' LIMIT 1;
    INSERT INTO vendite.offerte_commerciali_eccezioni (offerta_id, articolo_id, tipo_eccezione,
        prezzo_unitario, attivo, qta_operativa)
    VALUES (v_off, v_art, 'AGGIUNTA', 40, true, v_qta)
    RETURNING id INTO v_ecc;
    PERFORM pg_temp.scrivi_note('OFFERTA_COMMERCIALE', v_off, v_ecc);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.offerte_commerciali', v_off, 'ACCETTATA');
    INSERT INTO _off VALUES (v_off, v_ecc);
END $fx$;

CREATE TEMP TABLE _o3 AS
SELECT vendite.fn_genera_ordine_da_offerta((SELECT offerta_id FROM _off)) AS ordine_id;

SELECT is(
    (SELECT pg_temp.note_di('ORDINE_VENDITA', r.id) FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT ordine_id FROM _o3) AND r.sorgente_riga = (SELECT eccezione_id FROM _off)),
    pg_temp.attese(),
    '10) offerta -> ordine: le note dell''eccezione sulla riga che ne nasce');

-- ============================================================
-- 10-bis) Revisione dell'offerta
-- ============================================================
CREATE TEMP TABLE _offr (offerta_id bigint, eccezione_id bigint);
DO $fx$
DECLARE
    v_off  vendite.offerte_commerciali.id%TYPE;
    v_ecc  vendite.offerte_commerciali_eccezioni.id%TYPE;
    v_art  catalogo.articoli.id%TYPE;
    v_qta  vendite.offerte_commerciali_eccezioni.qta_operativa%TYPE;
BEGIN
    SELECT o.offerta_id INTO v_off FROM dbops.fn_pgtap_crea_offerta('pgTAP catena revisione offerta') o;
    v_art := dbops.fn_pgtap_crea_articolo(
                 ('PGT-CAT-OFR-' || substr(md5(clock_timestamp()::text), 1, 8))::varchar, false);
    SELECT 1.00 INTO v_qta FROM vendite.fn_articolo_erogazioni(v_art) e
     WHERE e.e_default AND e.fonte_quantita_attesa = 'FISSA' LIMIT 1;
    INSERT INTO vendite.offerte_commerciali_eccezioni (offerta_id, articolo_id, tipo_eccezione,
        prezzo_unitario, attivo, qta_operativa)
    VALUES (v_off, v_art, 'AGGIUNTA', 40, true, v_qta)
    RETURNING id INTO v_ecc;
    PERFORM pg_temp.scrivi_note('OFFERTA_COMMERCIALE', v_off, v_ecc);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.offerte_commerciali', v_off, 'EMESSA');
    INSERT INTO _offr VALUES (v_off, v_ecc);
END $fx$;

CREATE TEMP TABLE _offrn AS
SELECT vendite.fn_crea_revisione_offerta((SELECT offerta_id FROM _offr)) AS offerta_id;

SELECT is(
    (SELECT pg_temp.note_di('OFFERTA_COMMERCIALE', e.id)
            || '#' || (SELECT count(*) FROM vendite.note n
                        WHERE n.target_tipo = 'OFFERTA_COMMERCIALE'
                          AND n.target_id = (SELECT offerta_id FROM _offrn)
                          AND n.anchor_tipo = 'DOCUMENTO')::text
       FROM vendite.offerte_commerciali_eccezioni e
      WHERE e.offerta_id = (SELECT offerta_id FROM _offrn)),
    pg_temp.attese() || '#0',
    '10-bis) revisione dell''offerta: le note di riga sull''eccezione nuova; la nota di testata resta della rev N');

-- ============================================================
-- 11-16) Commessa, emissione, fattura
-- ============================================================
CREATE TEMP TABLE _c AS
SELECT c.commessa_id
  FROM dbops.fn_pgtap_crea_commessa('pgTAP catena commessa', NULL,
                                    (SELECT billing_account_id FROM _o2), false) c;

-- Dalla riga d'ordine (con le sue note) e da un consumo (senza documento di riga).
CREATE TEMP TABLE _ca AS
SELECT 'ORD'::text AS k, a.attivita_id, a.articolo_id
  FROM dbops.fn_pgtap_crea_commessa_attivita(
           p_commessa_id      => (SELECT commessa_id FROM _c),
           p_articolo_id      => (SELECT articolo_id FROM _o2),
           p_sorgente_codice  => 'ORDINE_VENDITA',
           p_sorgente_chiave  => (SELECT ordine_uid::text FROM _o2),
           p_sorgente_riga_id => (SELECT ordine_riga_id FROM _o2)) a;
INSERT INTO _ca
SELECT 'CONS', a.attivita_id, a.articolo_id
  FROM dbops.fn_pgtap_crea_commessa_attivita(p_commessa_id => (SELECT commessa_id FROM _c)) a;
-- Il pezzo di un kit: cita la riga d'ordine (quella con le note), ma ha
-- l'articolo del componente, come le righe che il backend scrive per i kit.
INSERT INTO _ca
SELECT 'PEZZO', a.attivita_id, a.articolo_id
  FROM dbops.fn_pgtap_crea_commessa_attivita(
           p_commessa_id      => (SELECT commessa_id FROM _c),
           p_articolo_id      => dbops.fn_pgtap_crea_articolo(
                                     ('PGT-CAT-PEZ-' || substr(md5(clock_timestamp()::text), 1, 8))::varchar, false),
           p_sorgente_codice  => 'ORDINE_VENDITA',
           p_sorgente_chiave  => (SELECT ordine_uid::text FROM _o2),
           p_sorgente_riga_id => (SELECT ordine_riga_id FROM _o2),
           -- la chiave del pezzo e' sua, come quella che il backend compone per i kit
           p_chiave_etichetta => 'pezzo del kit') a;

CREATE FUNCTION pg_temp.ca(p text) RETURNS bigint LANGUAGE sql STABLE AS
$f$ SELECT attivita_id FROM _ca WHERE k = p $f$;
CREATE FUNCTION pg_temp.af(p text) RETURNS bigint LANGUAGE sql STABLE AS
$f$ SELECT af.id FROM vendite.attivita_fatturabili af WHERE af.commessa_attivita_id = pg_temp.ca(p) $f$;

SELECT is(
    (SELECT string_agg(_ca.k || '=' || ca.descrizione, ',' ORDER BY _ca.k)
       FROM _ca JOIN vendite.commesse_attivita ca ON ca.id = _ca.attivita_id
      WHERE _ca.k IN ('CONS', 'ORD')),
    (SELECT 'CONS=' || a.descrizione FROM catalogo.articoli a JOIN _ca ON _ca.articolo_id = a.id AND _ca.k = 'CONS')
    || ',ORD=Riga d''ordine della catena',
    '11) la riga di commessa prende la descrizione della riga di documento; senza documento, quella dell''articolo');

SELECT is(
    (SELECT (ca.descrizione = a.descrizione)::text || '|' || ca.descrizione
       FROM vendite.commesse_attivita ca JOIN catalogo.articoli a ON a.id = ca.articolo_id
      WHERE ca.id = pg_temp.ca('PEZZO')),
    'true|' || (SELECT a.descrizione FROM catalogo.articoli a JOIN _ca ON _ca.articolo_id = a.id AND _ca.k = 'PEZZO'),
    '11-bis) il pezzo di un kit tiene la descrizione del suo articolo, non quella della riga del kit');

SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));

SELECT is(
    (SELECT (af.descrizione = ca.descrizione)::text || '|' || COALESCE(pg_temp.note_di('ATTIVITA', af.id), 'nessuna')
       FROM vendite.attivita_fatturabili af JOIN vendite.commesse_attivita ca ON ca.id = af.commessa_attivita_id
      WHERE af.id = pg_temp.af('PEZZO')),
    'true|nessuna',
    '11-ter) all''emissione il pezzo non prende le note della riga del kit');

SELECT is(
    (SELECT af.descrizione || '|' || pg_temp.note_di('ATTIVITA', af.id) FROM vendite.attivita_fatturabili af
      WHERE af.id = pg_temp.af('ORD'))
    || '/' ||
    (SELECT (af.descrizione = ca.descrizione)::text || '|' || COALESCE(pg_temp.note_di('ATTIVITA', af.id), 'nessuna')
       FROM vendite.attivita_fatturabili af JOIN vendite.commesse_attivita ca ON ca.id = af.commessa_attivita_id
      WHERE af.id = pg_temp.af('CONS')),
    'Riga d''ordine della catena|' || pg_temp.attese() || '/true|nessuna',
    '12) l''emissione: descrizione della riga di commessa e note della riga di documento; senza documento, nessuna');

-- La riemissione: una nota aggiunta sull'attivita', la riga di commessa riaperta.
INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, testo, id_stile)
SELECT 'ATTIVITA', pg_temp.af('ORD'), pg_temp.af('ORD'), 'RIGA', 'AFTER', 'aggiunta', s.id FROM _stile s;
UPDATE vendite.commesse_attivita SET stato_emissione = 'NON_EMESSA', descrizione = 'Descrizione cambiata'
 WHERE id = pg_temp.ca('ORD');

SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));

SELECT is(pg_temp.note_di('ATTIVITA', pg_temp.af('ORD')), pg_temp.attese(),
    '13) la riemissione riscrive le note: l''aggiunta se ne va, quelle del documento restano una volta sola');

SELECT is((SELECT af.descrizione FROM vendite.attivita_fatturabili af WHERE af.id = pg_temp.af('ORD')),
    'Descrizione cambiata',
    '14) ...e la descrizione segue la riga di commessa');

-- La fattura: la riga prende le note dell'attivita' (K-4).
CREATE TEMP TABLE _f AS
SELECT f.attivita_id, f.fattura_id, f.fattura_riga_id
  FROM dbops.fn_pgtap_fattura_attivita('pgTAP catena fattura', ARRAY[pg_temp.ca('ORD'), pg_temp.ca('CONS')]) f;

SELECT is(
    pg_temp.note_di('FATTURA', (SELECT fattura_riga_id FROM _f WHERE attivita_id = pg_temp.ca('ORD'))),
    pg_temp.attese(),
    '15) la riga di fattura prende le note dell''attivita''');

-- La rettifica della riga di fattura del consumo: la madre, come la chiama
-- vendite.fn_accredita_riga_reso (senza documento, contro la riga di fattura).
CREATE TEMP TABLE _rett AS
SELECT u.attivita_id
  FROM vendite.commesse_attivita ca,
       vendite.fn_upsert_commessa_attivita(
           p_commessa_id                   => ca.commessa_id,
           p_segment_key                   => (ca.segment_key || '#RET:pgtap')::varchar,
           p_articolo_id                   => ca.articolo_id,
           p_istanza_utility_id            => ca.istanza_utility_id,
           p_data_attivita                 => ca.data_attivita,
           p_uom_id                        => ca.uom_id,
           p_quantita                      => -1,
           p_competenza_mese               => ca.competenza_mese,
           p_competenza_dal                => ca.competenza_dal,
           p_competenza_al                 => ca.competenza_al,
           p_prezzo_snapshot               => ca.prezzo_snapshot,
           p_prezzo_base_snapshot          => ca.prezzo_snapshot,
           p_origine_prezzo                => 'MANUALE',
           p_tipo_variazione_applicata     => 'NESSUNA',
           p_valore_variazione_applicata   => NULL,
           p_promo_id                      => NULL,
           p_contratto_id                  => NULL,
           p_categoria_cliente_id_snapshot => NULL,
           p_classe_utenza_id_snapshot     => NULL,
           p_tipo_doc_fiscale_id           => ca.tipo_doc_fiscale_id,
           p_valuta_id                     => ca.valuta_id,
           p_listino_versione_id           => NULL,
           p_prezzo_bloccato               => true,
           p_pricing_mode                  => 'FIXED',
           p_stato_approvazione            => 'APPROVATA',
           p_stato_emissione               => 'NON_EMESSA',
           p_sorgente_tipo_id              => NULL,
           p_sorgente_chiave               => NULL,
           p_tipo_movimento                => 'RETTIFICA',
           p_meta                          => '{}'::jsonb,
           p_fattura_riga_rettificata_id   => (SELECT fattura_riga_id FROM _f WHERE attivita_id = pg_temp.ca('CONS'))) u
 WHERE ca.id = pg_temp.ca('CONS');

SELECT is(
    (SELECT ca.descrizione FROM vendite.commesse_attivita ca WHERE ca.id = (SELECT attivita_id FROM _rett)),
    (SELECT fr.descrizione FROM vendite.fatture_righe fr
      WHERE fr.id = (SELECT fattura_riga_id FROM _f WHERE attivita_id = pg_temp.ca('CONS'))),
    '16) la rettifica prende la descrizione della riga di fattura che corregge');

SELECT * FROM finish();
ROLLBACK;
