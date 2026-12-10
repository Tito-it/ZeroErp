-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il nome e le note della riga di un kit arrivano sulla testa del kit in
--   fattura. La testa non ha una riga sua: il nome viaggia sul pezzo
--   (kit_descrizione), le note con l'ancora KIT, e in fattura si agganciano a
--   fatture_righe.kit_key.
--   Brief: brief-db-righe-documento-posizione-descrizione-note, D-KT-1 (a),
--   D-KT-2 (a), §15.6. ChangeSet 20261210-20 … -29.
--
-- Elenco test (plan 22):
--   1) ⭐ il pezzo porta il nome che il documento da' al kit, e tiene come
--      descrizione la sua; un'attivita' sciolta non ha il nome di un kit
--   2) senza una riga di documento: il nome dell'articolo del kit
--   3) un componente_di che non e' un uuid: nessun nome, e nessun errore di cast
--   4) lo smistamento ripetuto riscrive il nome del kit
--   5) ⭐ l'emissione: l'attivita' del pezzo ha il nome del kit e le note della
--      riga del kit con l'ancora KIT, senza riga e senza chiave
--   6) ...e nessuna nota di riga: le note del kit non sono del pezzo
--   7) ⭐ la riemissione riscrive le note KIT: l'aggiunta se ne va, quelle del
--      documento restano una volta sola
--   8) ⭐ in fattura: due pezzi dello stesso kit, le note sulla testa una volta
--      sola, con posizione, ordine e flag di stampa
--   9) ...tutte con la kit_key della testa e senza riga
--  10) ⭐ lo stesso kit su un altro periodo (stessa kit_key): nessuna nota in piu'
--  11) ⭐ un altro kit nella stessa fattura ha le sue
--  12) ⭐ fn_note_da_stampare: le note KIT da stampare dopo quelle di riga, con
--      target_kit_key; l'interna no
--  13) vw_note espone nota_target_kit_key
--  14) ⭐ vw_fattura_righe_lista: kit_key sulla testa, una per periodo, e la
--      stessa chiave delle note; vuota sulla riga sciolta
--  15) ⭐ la rettifica di un pezzo dice il nome che la fattura ha dato al kit
--  16) ...e non porta le note
--  17) ⭐ una nota KIT scritta a mano sulla fattura:
--      E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE
--  18) ...e togliere quella della generazione: lo stesso
--  19) ⭐ KIT su un documento che non e' la fattura: chk_prevnote_anchor
--  20) una chiave di kit su una nota di testata: chk_note_kit_key
--  21) il building block: una chiave di kit senza l'ancora KIT, e un'ancora che
--      non esiste: E_DBOPS_CHIAMATA_NON_VALIDA
--  22) ⭐ PRESIDIO: il building block ha una firma sola, coi tre parametri nuovi
--      facoltativi
--
-- ⚠️ Non provato qui: la porta della copia aperta dal proprietario su una riga di
--   un'altra fattura o di un altro kit. Il test gira come l'applicazione, che non e'
--   mai il proprietario: il rifiuto arriva prima.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: ordine, articoli, commessa e fattura dai builder
--   dbops.fn_pgtap_*. I pezzi li scrive la madre del push
--   (vendite.fn_upsert_commessa_attivita) con la chiave #CMP: e componente_di nel
--   meta, come il backend; le righe di kit della fattura si scrivono qui, perche'
--   dbops.fn_pgtap_fattura_attivita non ha le colonne del kit.
-- ------------------------------------------------------------

BEGIN;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

CREATE TEMP TABLE _stile AS
SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE';

-- ============================================================
-- La fixture: un ordine con due righe di kit (K1 con le note, K2 con una) e una
-- riga sciolta con la sua nota; una commessa coi pezzi.
-- ============================================================
CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-CKT-KIT1', false) AS k1,
       dbops.fn_pgtap_crea_articolo('PGT-CKT-KIT2', false) AS k2,
       dbops.fn_pgtap_crea_articolo('PGT-CKT-PEZA', false) AS pa,
       dbops.fn_pgtap_crea_articolo('PGT-CKT-PEZB', false) AS pb,
       dbops.fn_pgtap_crea_articolo('PGT-CKT-SOLO', false) AS solo;

CREATE TEMP TABLE _ord AS
SELECT o.ordine_id, o.ordine_uid, o.billing_account_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('pgTAP catena kit', 'DRAFT',
           p_righe => jsonb_build_array(
               jsonb_build_object('articolo_id', (SELECT k1 FROM _art),   'descrizione', 'Kit come lo dice l''ordine'),
               jsonb_build_object('articolo_id', (SELECT k2 FROM _art),   'descrizione', 'Secondo kit'),
               jsonb_build_object('articolo_id', (SELECT solo FROM _art), 'descrizione', 'Riga sciolta'))) o;

CREATE FUNCTION pg_temp.riga(p_art uuid) RETURNS bigint LANGUAGE sql STABLE AS
$f$ SELECT r.id FROM vendite.ordini_righe r
    WHERE r.ordine_id = (SELECT ordine_id FROM _ord) AND r.articolo_id = p_art $f$;

INSERT INTO vendite.note (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq,
                          testo, in_stampa, id_stile)
SELECT 'ORDINE_VENDITA', (SELECT ordine_id FROM _ord), v.riga, 'RIGA', v.posizione, v.seq,
       v.testo, v.in_stampa, s.id
  FROM _stile s, _art a,
       LATERAL (VALUES (pg_temp.riga(a.k1),   'BEFORE', 1, 'kit prima',    true),
                       (pg_temp.riga(a.k1),   'AFTER',  1, 'kit interna',  false),
                       (pg_temp.riga(a.k1),   'AFTER',  2, 'kit dopo',     true),
                       (pg_temp.riga(a.k2),   'AFTER',  1, 'secondo dopo', true),
                       (pg_temp.riga(a.solo), 'AFTER',  1, 'solo dopo',    true))
               AS v(riga, posizione, seq, testo, in_stampa);

CREATE TEMP TABLE _c AS
SELECT c.commessa_id
  FROM dbops.fn_pgtap_crea_commessa('pgTAP catena kit', NULL,
                                    (SELECT billing_account_id FROM _ord), false) c;

-- La riga sciolta, dal builder: e' anche il modello da cui i pezzi prendono cio'
-- che per il test e' indifferente (impianto, unita', competenza, valuta).
CREATE TEMP TABLE _ca AS
SELECT 'SOLO'::text AS k, a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita(
           p_commessa_id      => (SELECT commessa_id FROM _c),
           p_articolo_id      => (SELECT solo FROM _art),
           p_sorgente_codice  => 'ORDINE_VENDITA',
           p_sorgente_chiave  => (SELECT ordine_uid::text FROM _ord),
           p_sorgente_riga_id => (SELECT pg_temp.riga(solo) FROM _art)) a;

-- Il pezzo di un kit, scritto dalla madre come lo scrive il backend. Con
-- p_riga NULL viene dal documento intero; con p_rettificata corregge una riga
-- di fattura, e non ha un documento, come in vendite.fn_accredita_riga_reso.
-- p_suffisso distingue due attivita' dello stesso pezzo.
CREATE FUNCTION pg_temp.pezzo(p_articolo uuid, p_kit text, p_riga bigint, p_suffisso text DEFAULT '',
                              p_rettificata bigint DEFAULT NULL)
RETURNS bigint LANGUAGE sql AS $f$
    SELECT u.attivita_id
      FROM vendite.commesse_attivita m,
           vendite.fn_upsert_commessa_attivita(
               p_commessa_id                   => m.commessa_id,
               p_segment_key                   => (script.fn_segment_key('ORDINE_VENDITA',
                                                       (SELECT ordine_uid::text FROM _ord), p_riga)
                                                   || p_suffisso || '#CMP:' || p_articolo::text)::varchar,
               p_articolo_id                   => p_articolo,
               p_istanza_utility_id            => m.istanza_utility_id,
               p_data_attivita                 => m.data_attivita,
               p_uom_id                        => m.uom_id,
               p_quantita                      => CASE WHEN p_rettificata IS NULL THEN 1 ELSE -1 END,
               p_competenza_mese               => m.competenza_mese,
               p_competenza_dal                => m.competenza_dal,
               p_competenza_al                 => m.competenza_al,
               p_prezzo_snapshot               => 10,
               p_prezzo_base_snapshot          => 10,
               p_origine_prezzo                => 'MANUALE',
               p_tipo_variazione_applicata     => 'NESSUNA',
               p_valore_variazione_applicata   => NULL,
               p_promo_id                      => NULL,
               p_contratto_id                  => NULL,
               p_categoria_cliente_id_snapshot => NULL,
               p_classe_utenza_id_snapshot     => NULL,
               p_tipo_doc_fiscale_id           => m.tipo_doc_fiscale_id,
               p_valuta_id                     => m.valuta_id,
               p_prezzo_bloccato               => true,
               p_stato_approvazione            => 'APPROVATA',
               p_sorgente_tipo_id              => CASE WHEN p_rettificata IS NULL THEN m.sorgente_tipo_id END,
               p_sorgente_chiave               => CASE WHEN p_rettificata IS NULL
                                                       THEN (SELECT ordine_uid::text FROM _ord) END,
               p_tipo_movimento                => CASE WHEN p_rettificata IS NULL THEN 'NORMALE' ELSE 'RETTIFICA' END,
               p_meta                          => jsonb_build_object('componente_di', p_kit,
                                                                     'esposizione', 'DESCRITTIVO'),
               p_fattura_riga_rettificata_id   => p_rettificata,
               p_sorgente_riga                 => p_riga) u
     WHERE m.id = (SELECT attivita_id FROM _ca WHERE k = 'SOLO');
$f$;

INSERT INTO _ca
SELECT v.k, v.id
  FROM _art a,
       LATERAL (VALUES ('K1A',  pg_temp.pezzo(a.pa, a.k1::text, pg_temp.riga(a.k1))),
                       ('K1B',  pg_temp.pezzo(a.pb, a.k1::text, pg_temp.riga(a.k1))),
                       ('K2A',  pg_temp.pezzo(a.pa, a.k2::text, pg_temp.riga(a.k2)))) AS v(k, id);

CREATE FUNCTION pg_temp.ca(p text) RETURNS bigint LANGUAGE sql STABLE AS
$f$ SELECT attivita_id FROM _ca WHERE k = p $f$;
CREATE FUNCTION pg_temp.af(p text) RETURNS bigint LANGUAGE sql STABLE AS
$f$ SELECT af.id FROM vendite.attivita_fatturabili af WHERE af.commessa_attivita_id = pg_temp.ca(p) $f$;

-- Le note di una testata con un'ancora, nell'ordine di stampa.
CREATE FUNCTION pg_temp.note_di(p_tipo text, p_testata bigint, p_ancora text, p_kit text DEFAULT NULL)
RETURNS text LANGUAGE sql AS $f$
    SELECT string_agg(n.posizione || '|' || n.testo || '|' || n.in_stampa, ','
                      ORDER BY n.posizione DESC, n.seq)
      FROM vendite.note n
     WHERE n.target_tipo = p_tipo AND n.target_id = p_testata AND n.anchor_tipo = p_ancora
       AND (p_kit IS NULL OR n.target_kit_key = p_kit);
$f$;

CREATE FUNCTION pg_temp.attese() RETURNS text LANGUAGE sql AS
$f$ SELECT 'BEFORE|kit prima|true,AFTER|kit interna|false,AFTER|kit dopo|true' $f$;

-- ============================================================
-- 1-4) Il nome del kit sulla riga di commessa
-- ============================================================
SELECT is(
    (SELECT string_agg(_ca.k || '=' || COALESCE(ca.kit_descrizione, '-') || '/' || (ca.descrizione = ar.descrizione)::text,
                       ',' ORDER BY _ca.k)
       FROM _ca JOIN vendite.commesse_attivita ca ON ca.id = _ca.attivita_id
       JOIN catalogo.articoli ar ON ar.id = ca.articolo_id
      WHERE _ca.k IN ('K1A', 'K1B', 'K2A'))
    || ',' || (SELECT 'SOLO=' || COALESCE(ca.kit_descrizione, '-') || '/' || ca.descrizione
                 FROM vendite.commesse_attivita ca WHERE ca.id = pg_temp.ca('SOLO')),
    'K1A=Kit come lo dice l''ordine/true,K1B=Kit come lo dice l''ordine/true,K2A=Secondo kit/true,'
    'SOLO=-/Riga sciolta',
    '1) il pezzo porta il nome che il documento da'' al kit e la descrizione sua; l''attivita'' sciolta nessuno');

CREATE TEMP TABLE _senza AS
SELECT pg_temp.pezzo(a.pb, a.k2::text, NULL) AS buono,
       pg_temp.pezzo(a.pb, 'non-un-uuid', NULL, '#rotto') AS rotto
  FROM _art a;

SELECT is(
    (SELECT ca.kit_descrizione FROM vendite.commesse_attivita ca WHERE ca.id = (SELECT buono FROM _senza)),
    (SELECT ar.descrizione FROM catalogo.articoli ar WHERE ar.id = (SELECT k2 FROM _art))::varchar,
    '2) senza una riga di documento: il nome dell''articolo del kit');

SELECT is(
    (SELECT COALESCE(ca.kit_descrizione, 'nessuno') FROM vendite.commesse_attivita ca
      WHERE ca.id = (SELECT rotto FROM _senza)),
    'nessuno',
    '3) un componente_di che non e'' un uuid: nessun nome, nessun errore');

UPDATE vendite.ordini_righe SET descrizione = 'Secondo kit, corretto'
 WHERE id = (SELECT pg_temp.riga(k2) FROM _art);
SELECT pg_temp.pezzo(a.pa, a.k2::text, pg_temp.riga(a.k2)) FROM _art a;

SELECT is(
    (SELECT ca.kit_descrizione FROM vendite.commesse_attivita ca WHERE ca.id = pg_temp.ca('K2A')),
    'Secondo kit, corretto',
    '4) lo smistamento ripetuto riscrive il nome del kit');

-- ============================================================
-- 5-7) L'emissione
-- ============================================================
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));

SELECT is(
    (SELECT af.kit_descrizione || '|' || pg_temp.note_di('ATTIVITA', af.id, 'KIT') || '|'
            || (SELECT count(*) FROM vendite.note n
                 WHERE n.target_tipo = 'ATTIVITA' AND n.target_id = af.id
                   AND (n.target_riga_id IS NOT NULL OR n.target_kit_key IS NOT NULL))::text
       FROM vendite.attivita_fatturabili af WHERE af.id = pg_temp.af('K1A')),
    'Kit come lo dice l''ordine|' || pg_temp.attese() || '|0',
    '5) l''emissione: il nome del kit e le note della riga del kit con l''ancora KIT, senza riga ne'' chiave');

SELECT is(
    COALESCE(pg_temp.note_di('ATTIVITA', pg_temp.af('K1A'), 'RIGA'), 'nessuna')
    || '/' || pg_temp.note_di('ATTIVITA', pg_temp.af('SOLO'), 'RIGA')
    || '/' || COALESCE(pg_temp.note_di('ATTIVITA', pg_temp.af('SOLO'), 'KIT'), 'nessuna'),
    'nessuna/AFTER|solo dopo|true/nessuna',
    '6) le note del kit non sono del pezzo; la riga sciolta ha le sue, e nessuna di kit');

INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, posizione, testo, id_stile)
SELECT 'ATTIVITA', pg_temp.af('K1A'), 'KIT', 'AFTER', 'aggiunta', s.id FROM _stile s;
UPDATE vendite.commesse_attivita SET stato_emissione = 'NON_EMESSA' WHERE id = pg_temp.ca('K1A');
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));

SELECT is(pg_temp.note_di('ATTIVITA', pg_temp.af('K1A'), 'KIT'), pg_temp.attese(),
    '7) la riemissione riscrive le note KIT: l''aggiunta se ne va, le altre restano una volta sola');

-- ============================================================
-- 8-11) La fattura
-- ============================================================
CREATE TEMP TABLE _f AS
SELECT f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('pgTAP catena kit', 'DRAFT', (SELECT billing_account_id FROM _ord)) f;

-- Una riga di fattura per l'attivita', come la scrive la generazione, e il
-- legame: e' il legame che copia le note. p_mesi sposta il periodo.
CREATE FUNCTION pg_temp.fattura(p_k text, p_kit_key text, p_mesi integer DEFAULT 0) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_riga vendite.fatture_righe.id%TYPE;
BEGIN
    INSERT INTO vendite.fatture_righe (
        fattura_id, articolo_id, descrizione, uom_id, qta, prezzo_unitario, iva_id,
        competenza_dal, competenza_al,
        kit_key, kit_esposizione, kit_articolo_padre_id, kit_descrizione_padre, kit_qta)
    SELECT (SELECT fattura_id FROM _f), af.articolo_id, af.descrizione, af.uom_id, 1, 10,
           (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
           (date '2026-01-01' + make_interval(months => p_mesi))::date,
           (date '2026-01-31' + make_interval(months => p_mesi))::date,
           p_kit_key,
           CASE WHEN p_kit_key IS NOT NULL THEN 'DESCRITTIVO' END,
           CASE WHEN p_kit_key IS NOT NULL THEN (af.meta ->> 'componente_di')::uuid END,
           af.kit_descrizione,
           CASE WHEN p_kit_key IS NOT NULL THEN 1 END
      FROM vendite.attivita_fatturabili af
     WHERE af.id = pg_temp.af(p_k)
    RETURNING id INTO v_riga;
    UPDATE vendite.attivita_fatturabili SET fattura_riga_id = v_riga WHERE id = pg_temp.af(p_k);
    RETURN v_riga;
END
$f$;

CREATE TEMP TABLE _fr (k text, riga_id bigint);
INSERT INTO _fr SELECT 'K1A', pg_temp.fattura('K1A', 'KIT-UNO');
INSERT INTO _fr SELECT 'SOLO', pg_temp.fattura('SOLO', NULL);

-- Il secondo pezzo dello stesso kit, sullo stesso periodo del primo.
CREATE TEMP TABLE _dopo_uno AS
SELECT pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'KIT', 'KIT-UNO') AS note;
INSERT INTO _fr SELECT 'K1B', pg_temp.fattura('K1B', 'KIT-UNO');

SELECT is(
    (SELECT note FROM _dopo_uno) || '/' || pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'KIT', 'KIT-UNO'),
    pg_temp.attese() || '/' || pg_temp.attese(),
    '8) due pezzi dello stesso kit: le note sulla testa una volta sola, con posizione, ordine e flag di stampa');

SELECT is(
    (SELECT count(*) || '|' || count(*) FILTER (WHERE n.target_kit_key = 'KIT-UNO' AND n.target_riga_id IS NULL)
       FROM vendite.note n
      WHERE n.target_tipo = 'FATTURA' AND n.target_id = (SELECT fattura_id FROM _f) AND n.anchor_tipo = 'KIT'),
    '3|3',
    '9) tutte con la kit_key della testa e senza riga');

-- Lo stesso kit su un altro periodo: un'altra attivita' dello stesso pezzo,
-- emessa dopo, sulla stessa kit_key.
INSERT INTO _ca
SELECT 'K1A2', pg_temp.pezzo(a.pa, a.k1::text, pg_temp.riga(a.k1), '#2')
  FROM _art a;
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));
INSERT INTO _fr SELECT 'K1A2', pg_temp.fattura('K1A2', 'KIT-UNO', 1);

SELECT is(
    pg_temp.note_di('ATTIVITA', pg_temp.af('K1A2'), 'KIT')
    || '/' || pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'KIT', 'KIT-UNO'),
    pg_temp.attese() || '/' || pg_temp.attese(),
    '10) lo stesso kit su un altro periodo: il pezzo ha le sue note, la testa non ne prende altre');

INSERT INTO _fr SELECT 'K2A', pg_temp.fattura('K2A', 'KIT-DUE');

SELECT is(
    pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'KIT', 'KIT-DUE')
    || '/' || pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'KIT', 'KIT-UNO')
    || '/' || pg_temp.note_di('FATTURA', (SELECT fattura_id FROM _f), 'RIGA'),
    'AFTER|secondo dopo|true/' || pg_temp.attese() || '/AFTER|solo dopo|true',
    '11) un altro kit nella stessa fattura ha le sue, e la riga sciolta la sua');

-- ============================================================
-- 12-14) I lettori
-- ============================================================
SELECT is(
    (SELECT string_agg(s.testo || '>' || s.anchor_tipo || '>' || COALESCE(s.target_kit_key, '-'), ', ' ORDER BY s.n)
       FROM vendite.fn_note_da_stampare('FATTURA', (SELECT fattura_id FROM _f))
            WITH ORDINALITY AS s(nota_id, target_riga_id, anchor_tipo, posizione, seq, testo, in_markdown, stile,
                                 target_kit_key, n)),
    'solo dopo>RIGA>-, secondo dopo>KIT>KIT-DUE, kit prima>KIT>KIT-UNO, kit dopo>KIT>KIT-UNO',
    '12) le note da stampare: quelle di riga, poi le teste dei kit con la loro chiave; l''interna no');

SELECT is(
    (SELECT string_agg(v.nota_testo || '>' || COALESCE(v.nota_target_kit_key, '-'), ', ' ORDER BY v.nota_testo)
       FROM vendite.vw_note v
      WHERE v.nota_target_tipo = 'FATTURA' AND v.nota_target_id = (SELECT fattura_id FROM _f)
        AND v.nota_testo IN ('secondo dopo', 'solo dopo')),
    'secondo dopo>KIT-DUE, solo dopo>-',
    '13) vw_note espone nota_target_kit_key');

SELECT is(
    (SELECT string_agg(l.tipo_riga || '>' || l.descrizione || '>' || COALESCE(l.kit_key, '-') || '>' || l.n, ', '
                       ORDER BY l.kit_key NULLS LAST)
       FROM (SELECT v.tipo_riga, v.descrizione, v.kit_key, count(*) AS n
               FROM vendite.vw_fattura_righe_lista v
              WHERE v.fattura_id = (SELECT fattura_id FROM _f)
              GROUP BY v.tipo_riga, v.descrizione, v.kit_key) l),
    'KIT_PADRE>Secondo kit, corretto>KIT-DUE>1, KIT_PADRE>Kit come lo dice l''ordine>KIT-UNO>2, '
    'NORMALE>Riga sciolta>->1',
    '14) la lista: kit_key sulla testa, una testa per periodo con la stessa chiave; vuota sulla riga sciolta');

-- ============================================================
-- 15-16) La rettifica
-- ============================================================
-- La riga di fattura dice un nome suo, diverso da quello dell'ordine e
-- dell'articolo: la rettifica deve dire quello.
CREATE TEMP TABLE _rett AS
WITH agg AS (
    UPDATE vendite.fatture_righe SET kit_descrizione_padre = 'Kit come lo dice la fattura'
     WHERE id = (SELECT riga_id FROM _fr WHERE k = 'K1B')
    RETURNING id)
SELECT id AS riga_id FROM agg;
INSERT INTO _ca
SELECT 'RETT', pg_temp.pezzo(a.pb, a.k1::text, NULL, '#RET:1', (SELECT riga_id FROM _rett))
  FROM _art a;

SELECT is(
    (SELECT ca.kit_descrizione FROM vendite.commesse_attivita ca WHERE ca.id = pg_temp.ca('RETT')),
    'Kit come lo dice la fattura',
    '15) la rettifica di un pezzo dice il nome che la fattura ha dato al kit');

SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(p_commessa_id => (SELECT commessa_id FROM _c));

SELECT is(
    (SELECT af.kit_descrizione || '|' || (SELECT count(*) FROM vendite.note n
                                           WHERE n.target_tipo = 'ATTIVITA' AND n.target_id = af.id)::text
       FROM vendite.attivita_fatturabili af WHERE af.id = pg_temp.af('RETT')),
    'Kit come lo dice la fattura|0',
    '16) ...e non porta le note');

-- ============================================================
-- 17-22) I rifiuti, e la firma
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, target_kit_key, posizione, testo, id_stile)
          VALUES ('FATTURA', %s, 'KIT', 'KIT-UNO', 'AFTER', 'a mano', %s)$$,
        (SELECT fattura_id FROM _f), (SELECT id FROM _stile))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '17) una nota KIT scritta a mano sulla fattura: rifiutata');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $$DELETE FROM vendite.note WHERE target_tipo = 'FATTURA' AND target_id = %s AND anchor_tipo = 'KIT'$$,
        (SELECT fattura_id FROM _f))),
    'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
    '18) togliere a mano quelle della generazione: rifiutato');

SELECT throws_ok(
    format($$INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, target_kit_key, posizione, testo, id_stile)
             VALUES ('PREVENTIVO', %s, 'KIT', 'KIT-UNO', 'AFTER', 'kit sul preventivo', %s)$$,
           (SELECT p.preventivo_id FROM dbops.fn_pgtap_crea_preventivo('pgTAP catena kit', 'DRAFT') p),
           (SELECT id FROM _stile)),
    '23514', NULL,
    '19) l''ancora KIT su un preventivo: la partizione la rifiuta');

SELECT throws_ok(
    format($$INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, target_kit_key, posizione, testo, id_stile)
             VALUES ('FATTURA', %s, 'DOCUMENTO', 'KIT-UNO', 'HEADER', 'testata con chiave', %s)$$,
           (SELECT fattura_id FROM _f), (SELECT id FROM _stile)),
    '23514', NULL,
    '20) una chiave di kit su una nota di testata: rifiutata');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_note_righe_copia('vendite.note', 'ATTIVITA', ARRAY[1]::bigint[], 'FATTURA', 1,
                                            ARRAY[1]::bigint[], true, p_kit_destinazione => 'KIT-UNO')$$)
    || ' ' ||
    dbops.fn_pgtap_codice_errore(
        $$SELECT script.fn_note_righe_copia('vendite.note', 'ATTIVITA', ARRAY[1]::bigint[], 'FATTURA', 1,
                                            ARRAY[1]::bigint[], true, p_ancora_origine => 'DOCUMENTO')$$),
    'E_DBOPS_CHIAMATA_NON_VALIDA E_DBOPS_CHIAMATA_NON_VALIDA',
    '21) il building block: chiave di kit senza l''ancora KIT, e un''ancora che non copia');

SELECT is(
    (SELECT count(*) || '|' || max(p.pronargs) || '|' || max(p.pronargdefaults)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script' AND p.proname = 'fn_note_righe_copia'),
    '1|10|3',
    '22) PRESIDIO: una firma sola, coi tre parametri del kit facoltativi');

SELECT * FROM finish();
ROLLBACK;
