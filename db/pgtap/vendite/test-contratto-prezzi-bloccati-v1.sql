-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il contratto a prezzi bloccati (changeSet 20261217-01, -07, -08, -16 ...
--       -19, -22, brief-db-listino-versione-chiusa-dalle-date, §12.5, P-2 e P-3).
--       Tiene per tutta la durata la versione fissata all'attivazione, o quella
--       dell'offerta firmata; gli altri contratti non portano una versione.
--
-- ⭐ TUTTO COSTRUITO. La V2 del listino A si attiva DOPO le attivazioni e le
--   firme, e chiude la V1 al 31-08-2026.
--
-- Listino A, quote fisse: V1 dal 2025-01-01, V2 dal 2026-09-01.
--   Q 100 -> 120 · R 40, tolta · N nuova a 15 · K kit F1 x2 + F2: 50 -> 60
-- Contratti: CB bloccato, CS segue, CD bozza. Offerte: OB bloccata, OS no, OR
--   da revisionare.
--
-- Indice test (1..18):
--   1) la spunta senza listino: 23514            2) la creazione accetta la scelta
--   3) l'attivazione fissa la versione, solo a chi blocca
--   4) Q tiene il prezzo, anche a versione finita  5) R, tolta, continua
--   6) N, nuova, non si addebita                 7) il kit tiene il prezzo
--   8) la stessa quota di chi segue cambia       9) l'anteprima di attivazione del listino
--                                                  non conta il bloccato fra chi resta senza
--  10) fuori bozza la scelta e' ferma: contratto 11) e offerta
--  12) il contratto da offerta bloccata porta la versione firmata, quello no
--  13) attivato dopo la V2, la tiene            14) e la addebita; l'altro segue
--  15) spunta tolta in bozza: versione via      16) listino cambiato: versione via
--  17) versione scritta a mano senza spunta: non resta
--  18) la revisione dell'offerta copia la scelta
-- ------------------------------------------------------------

BEGIN;
SET CONSTRAINTS ALL IMMEDIATE;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(18);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.tip(p text) RETURNS smallint LANGUAGE sql STABLE AS
$fx$ SELECT t.id FROM config.listini_tipologie t WHERE t.codice = p $fx$;

CREATE TEMP TABLE tmp_sl_mondo AS
SELECT v.k, m.*
  FROM (VALUES ('CB'), ('CS'), ('CD'), ('CN'), ('OB'), ('OS'), ('OR')) v(k),
       LATERAL dbops.fn_pgtap_crea_mondo_cliente('prezzi bloccati ' || v.k) m;

CREATE TEMP TABLE tmp_sl_lst (k text PRIMARY KEY, id bigint);
DO $fx$
DECLARE r text; v_id bigint;
BEGIN
  FOREACH r IN ARRAY ARRAY['A', 'B'] LOOP
    INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
    VALUES ('PGTAP_PB_' || r || '_' || substr(md5(clock_timestamp()::text || random()::text), 1, 10),
            'Fixture pgTAP: prezzi bloccati ' || r,
            (SELECT utility_id FROM tmp_sl_mondo WHERE k = 'CB'),
            pg_temp.tip('QUOTA_FISSA'), script.fn_pgtap_emittente_sr_operatore())
    RETURNING id INTO v_id;
    INSERT INTO tmp_sl_lst VALUES (r, v_id);
  END LOOP;
END $fx$;
CREATE OR REPLACE FUNCTION pg_temp.lst(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_lst WHERE k = p $fx$;

CREATE TEMP TABLE tmp_sl_art AS
SELECT v.s, dbops.fn_pgtap_crea_articolo('PGTAP-PB-' || v.s,
         p_listino_tipologia_id => pg_temp.tip(v.t), p_is_composito => v.s = 'K') AS id
  FROM (VALUES ('Q','QUOTA_FISSA'),('R','QUOTA_FISSA'),('N','QUOTA_FISSA'),
               ('K','QUOTA_FISSA'),('F1','SERVIZI'),('F2','SERVIZI')) v(s, t);
CREATE OR REPLACE FUNCTION pg_temp.art(p text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_art WHERE s = p $fx$;

INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal)
VALUES (pg_temp.art('K'), pg_temp.art('F1'), 2, '2020-01-01'),
       (pg_temp.art('K'), pg_temp.art('F2'), 1, '2020-01-01');

-- Scopo: una versione di listino con le sue righe ({articolo: [prezzo,
--   periodicita]}) e, se dato, il kit K col prezzo di F1. La attiva.
CREATE TEMP TABLE tmp_sl_ver (k text PRIMARY KEY, id bigint);
CREATE OR REPLACE FUNCTION pg_temp.versione(p_k text, p_dal date, p_al date, p_righe jsonb, p_f1 numeric DEFAULT NULL)
RETURNS void LANGUAGE plpgsql AS $fx$
DECLARE v_id bigint; r record;
BEGIN
  INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal, valido_al)
  VALUES (pg_temp.lst(left(p_k, 1)), 'PGTAP_' || p_k, p_dal, p_al) RETURNING id INTO v_id;
  INSERT INTO tmp_sl_ver VALUES (p_k, v_id);
  FOR r IN SELECT key, value FROM jsonb_each(p_righe) LOOP
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v_id, ARRAY[pg_temp.art(r.key)], (r.value ->> 0)::numeric);
    UPDATE vendite.listini_righe SET periodicita = r.value ->> 1
     WHERE listino_versione_id = v_id AND articolo_id = pg_temp.art(r.key);
  END LOOP;
  IF p_f1 IS NOT NULL THEN
    INSERT INTO vendite.listini_righe_componenti (listino_versione_id, articolo_componente_id,
           articolo_padre_id, articolo_figlio_id, prezzo, valido_dal)
    SELECT v_id, ac.id, ac.prodotto_id, ac.componente_id,
           CASE WHEN ac.componente_id = pg_temp.art('F1') THEN p_f1 ELSE 30 END, p_dal
      FROM catalogo.articoli_componenti ac WHERE ac.prodotto_id = pg_temp.art('K');
    INSERT INTO vendite.listini_kit (listino_versione_id, articolo_padre_id, periodicita)
    VALUES (v_id, pg_temp.art('K'), 'MENSILE');
  END IF;
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass, v_id, 'ATTIVA');
END $fx$;
CREATE OR REPLACE FUNCTION pg_temp.ver(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_ver WHERE k = p $fx$;

DO $fx$ BEGIN
  PERFORM pg_temp.versione('A1', '2025-01-01', NULL, '{"Q":[100,"MENSILE"],"R":[40,"MENSILE"]}', 10);
  PERFORM pg_temp.versione('B1', '2025-01-01', NULL, '{"Q":[70,"MENSILE"]}');
END $fx$;

CREATE TEMP TABLE tmp_sl_ctr (k text PRIMARY KEY, id bigint);
INSERT INTO tmp_sl_ctr
SELECT m.k, (SELECT x.contratto_id
               FROM dbops.fn_pgtap_crea_contratto('prezzi bloccati ' || m.k, 'DRAFT', m.billing_account_id,
                      NULL, date '2026-06-01', NULL, NULL, pg_temp.lst('A')) x)
  FROM tmp_sl_mondo m WHERE m.k IN ('CB', 'CS', 'CD');
CREATE OR REPLACE FUNCTION pg_temp.ctr(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_ctr WHERE k = p $fx$;

CREATE TEMP TABLE tmp_sl_off AS
SELECT m.k, (SELECT x.offerta_id
               FROM dbops.fn_pgtap_crea_offerta('prezzi bloccati ' || m.k, 'BOZZA', m.billing_account_id,
                      pg_temp.lst('A')) x) AS id
  FROM tmp_sl_mondo m WHERE m.k IN ('OB', 'OS', 'OR');
CREATE OR REPLACE FUNCTION pg_temp.off(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_off WHERE k = p $fx$;

-- Scopo: lo stato dei prezzi di un contratto: la scelta e la versione.
CREATE OR REPLACE FUNCTION pg_temp.prezzi(p_id bigint) RETURNS text LANGUAGE sql AS $fx$
  SELECT CASE WHEN c.listino_versione_bloccata THEN 'bloccati' ELSE 'segue' END || ' '
         || COALESCE(v.k, c.listino_versione_id::text, '-')
    FROM vendite.contratti c LEFT JOIN tmp_sl_ver v ON v.id = c.listino_versione_id
   WHERE c.id = p_id
$fx$;

-- Scopo: gli addebiti di un articolo a un giro: «AAAA-MM quantita x prezzo»,
--   o lo scarto col suo tratto.
CREATE OR REPLACE FUNCTION pg_temp.giro(p_ctr text, p_art text, p_mese date) RETURNS text
LANGUAGE sql AS $fx$
  SELECT string_agg(
           CASE WHEN l.ramo = 3 THEN l.scarto || COALESCE(' ' || l.competenza_dal || '/' || COALESCE(l.competenza_al::text, ''), '')
                ELSE to_char(l.competenza_dal, 'YYYY-MM') || ' ' || trim_scale(l.quantita)::text
                     || COALESCE(' x ' || trim_scale(l.prezzo_snapshot)::text, '') || COALESCE(' ' || l.scarto, '') END,
           ', ' ORDER BY l.ramo, l.competenza_dal, l.segment_key)
    FROM vendite.fn_contratti_addebiti_maturati_con_provenienza(p_mese, NULL, pg_temp.ctr(p_ctr)) l
   WHERE l.articolo_id = pg_temp.art(p_art)
$fx$;

UPDATE vendite.contratti SET listino_versione_bloccata = true WHERE id = pg_temp.ctr('CB');
UPDATE vendite.offerte_commerciali SET validita_dal = '2026-06-01', validita_al = NULL,
       listino_versione_bloccata = k.k IN ('OB', 'OR')
  FROM tmp_sl_off k WHERE k.id = offerte_commerciali.id;

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, id, 'ATTIVO')
     FROM tmp_sl_ctr WHERE k IN ('CB', 'CS');
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.offerte_commerciali'::regclass, id,
                                       CASE WHEN k = 'OR' THEN 'EMESSA' ELSE 'ACCETTATA' END)
     FROM tmp_sl_off;
  PERFORM pg_temp.versione('A2', '2026-09-01', NULL, '{"Q":[120,"MENSILE"],"N":[15,"MENSILE"]}', 15);
END $fx$;

-- ============================================================
-- La scelta
-- ============================================================
SELECT throws_ok(
  format($q$UPDATE vendite.contratti SET listino_id = NULL, listino_versione_bloccata = true WHERE id = %s$q$, pg_temp.ctr('CD')),
  '23514', NULL, '1) senza listino non c''e'' niente da bloccare');
INSERT INTO tmp_sl_ctr
SELECT 'CN', x.contratto_id
  FROM tmp_sl_mondo m,
       LATERAL vendite.fn_create_contratto(jsonb_build_object(
         'billing_account_id', m.billing_account_id, 'utility_id', m.utility_id,
         'istanza_utility_id', m.istanza_utility_id,
         'emittente_fiscale_id', anagrafiche.fn_get_emittente_fiscale_pk(m.billing_account_id),
         'valido_dal', '2026-06-01', 'listino_id', pg_temp.lst('A'), 'listino_versione_bloccata', true)) x
 WHERE m.k = 'CN';
SELECT is(pg_temp.prezzi(pg_temp.ctr('CN')), 'bloccati -',
  '2) la creazione accetta la scelta; in bozza la versione non c''e'' ancora');

-- ============================================================
-- Il contratto attivo
-- ============================================================
SELECT is(pg_temp.prezzi(pg_temp.ctr('CB')) || ' | ' || pg_temp.prezzi(pg_temp.ctr('CS')),
  'bloccati A1 | segue -', '3) l''attivazione fissa la versione solo a chi blocca i prezzi');
SELECT is(pg_temp.giro('CB', 'Q', '2026-10-01'),
  '2026-06 1 x 100, 2026-07 1 x 100, 2026-08 1 x 100, 2026-09 1 x 100, 2026-10 1 x 100',
  '4) il prezzo resta quello fissato, anche dopo la fine di quella versione');
SELECT is(pg_temp.giro('CB', 'R', '2026-10-01'),
  '2026-06 1 x 40, 2026-07 1 x 40, 2026-08 1 x 40, 2026-09 1 x 40, 2026-10 1 x 40',
  '5) la quota tolta dal listino continua');
SELECT is(pg_temp.giro('CB', 'N', '2026-10-01'), NULL, '6) la quota nuova non lo riguarda');
SELECT is(pg_temp.giro('CB', 'K', '2026-10-01'),
  '2026-06 1 x 50, 2026-07 1 x 50, 2026-08 1 x 50, 2026-09 1 x 50, 2026-10 1 x 50',
  '7) il kit tiene i prezzi dei suoi componenti');
SELECT is(pg_temp.giro('CS', 'Q', '2026-10-01') || ' | ' || pg_temp.giro('CS', 'N', '2026-10-01'),
  '2026-06 1 x 100, 2026-07 1 x 100, 2026-08 1 x 100, 2026-09 1 x 120, 2026-10 1 x 120'
  || ' | 2026-09 1 x 15, 2026-10 1 x 15',
  '8) chi non blocca, sullo stesso listino, cambia');
SELECT is(
  (SELECT s.contratti || ' dal ' || s.dal
     FROM vendite.fn_listino_contratti_senza_prezzi(pg_temp.ver('A2'), script.fn_data_operativa() + 10) s),
  '1 dal ' || (script.fn_data_operativa() + 11),
  '9) chiudendo il listino fra dieci giorni resta senza prezzi solo chi lo segue');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'UPDATE vendite.contratti SET listino_versione_bloccata = false WHERE id = %s', pg_temp.ctr('CB'))),
  'E_DOC_CONDIZIONI_FUORI_BOZZA', '10) a contratto attivo la scelta e'' ferma');
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'UPDATE vendite.offerte_commerciali SET listino_versione_bloccata = false WHERE id = %s', pg_temp.off('OR'))),
  'E_DOC_CONDIZIONI_FUORI_BOZZA', '11) e a offerta emessa anche');

-- ============================================================
-- Dall'offerta al contratto: la V2 e' partita fra la firma e il contratto
-- ============================================================
INSERT INTO tmp_sl_ctr
SELECT o.k, vendite.fn_push_offerta_a_contratto(o.id, NULL) FROM tmp_sl_off o WHERE o.k IN ('OB', 'OS');
SELECT is(pg_temp.prezzi(pg_temp.ctr('OB')) || ' | ' || pg_temp.prezzi(pg_temp.ctr('OS')),
  'bloccati A1 | segue -', '12) a prezzi bloccati passa la versione firmata; altrimenti nessuna');
DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, id, 'ATTIVO')
     FROM tmp_sl_ctr WHERE k IN ('OB', 'OS');
END $fx$;
SELECT is(pg_temp.prezzi(pg_temp.ctr('OB')) || ' | ' || pg_temp.prezzi(pg_temp.ctr('OS')),
  'bloccati A1 | segue -', '13) l''attivazione non la cambia con quella di oggi');
SELECT is(right(pg_temp.giro('OB', 'Q', '2026-10-01'), 15) || ' | ' || right(pg_temp.giro('OS', 'Q', '2026-10-01'), 15),
  '2026-10 1 x 100 | 2026-10 1 x 120', '14) uno paga il prezzo firmato, l''altro quello del listino');

-- ============================================================
-- In bozza la versione segue la scelta
-- ============================================================
UPDATE vendite.contratti SET listino_versione_bloccata = true, listino_versione_id = pg_temp.ver('A1')
 WHERE id IN (pg_temp.ctr('CD'), pg_temp.ctr('CN'));
UPDATE vendite.contratti SET listino_versione_bloccata = false WHERE id = pg_temp.ctr('CD');
SELECT is(pg_temp.prezzi(pg_temp.ctr('CD')), 'segue -', '15) tolta la spunta, la versione se ne va');
UPDATE vendite.contratti SET listino_id = pg_temp.lst('B') WHERE id = pg_temp.ctr('CN');
SELECT is(pg_temp.prezzi(pg_temp.ctr('CN')), 'bloccati -',
  '16) cambiato il listino, la versione di quello di prima se ne va, la scelta resta');
UPDATE vendite.contratti SET listino_versione_id = pg_temp.ver('A1') WHERE id = pg_temp.ctr('CD');
SELECT is(pg_temp.prezzi(pg_temp.ctr('CD')), 'segue -', '17) senza la spunta una versione non si scrive');

CREATE TEMP TABLE tmp_sl_rev AS SELECT vendite.fn_crea_revisione_offerta(pg_temp.off('OR')) AS id;
SELECT is(
  (SELECT o.listino_versione_bloccata FROM vendite.offerte_commerciali o JOIN tmp_sl_rev r ON r.id = o.id),
  true, '18) la revisione dell''offerta porta la stessa scelta');

SELECT * FROM finish();
ROLLBACK;
