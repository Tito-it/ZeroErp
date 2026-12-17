-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il contratto segue il listino (changeSet 20261217-02 ... 20261217-15,
--       brief-db-listino-versione-chiusa-dalle-date, D-9, §11.8 e §12.2).
--       Versione, quote fisse e periodicita' si leggono all'inizio di ogni
--       periodo; un mese senza listino non si perde; lo storno misura il pezzo
--       com'era.
--
-- ⭐ TUTTO COSTRUITO: mondi, listini e articoli dai builder. Date fisse nel
--   passato, il giro passato per p_competenza_mese. Le versioni nuove si
--   attivano DOPO i contratti: un contratto non si attiva su un listino senza
--   una versione in vigore.
--
-- Listini (V1 dal 2025-01-01 senza fine; la V2 la chiude):
--   A  quote fisse, contratti C1 e C4 (sconto -10%). V2 dal 2026-09-01:
--      Q 100 -> 120 · R 40, tolta · N nuova a 15 · P 9 TRIMESTRALE -> 4 MENSILE
--      K kit F1 x2 + F2: 50 -> 60
--   B  servizi, contratto C2. V2 dal 01-09 al 30-09-2026, poi niente:
--      S 10, ADESIONE, tolta · X AGGIUNTA a 7, fuori listino
--   C  quote fisse, contratto C3. V2 dal 01-09 al 30-09-2026, poi un vuoto:
--      Z 100 -> 110 -> (V3 dal 15-10) 130 -> (V4, 01-14 ottobre) 115
--   D  quote fisse, contratto C5 dal 2025-11-01, trimestri nov-gen. V2 dal
--      2026-01-01: Y 100 -> 120 · J tolta
--
-- Indice test (1..22):
--   1) Q: gli arretrati al prezzo del loro mese       2) N: solo da settembre
--   3) R: smette, senza scarto                        4) P: il trimestre finisce, poi mensile
--   5) K: il kit cambia prezzo con la versione        6) la versione scritta su ogni pezzo
--   7) S uscita dal listino: scarto suo, e da ottobre il listino mancante
--   8) X: il prezzo della riga si genera lo stesso    9) gli scartati non partono
--  10) Z: il listino finito non e' silenzio          11) la dashboard lo dice
--  12) il vuoto coperto a meta' mese: il mese resta scoperto, il dopo riparte
--  13) il buco fra due mesi addebitati torna a uscire, da solo
--  14) addebitato tutto, non esce piu' niente
--  15) il pezzo a cavallo dell'anno: due versioni    16) J: il pezzo dell'anno nuovo non c'e'
--  17) lo storno con la periodicita' del pezzo, non del listino nuovo
--  18) lo storno di una quota uscita dal listino     19) la fine arretra ancora
--  20) il pezzo gia' tagliato dalla fine si misura su se stesso
--  21) attivazione: conta l'inizio del contratto     22) e le righe si vedono, kit compreso
-- ------------------------------------------------------------

BEGIN;
SET CONSTRAINTS ALL IMMEDIATE;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(22);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.tip(p text) RETURNS smallint LANGUAGE sql STABLE AS
$fx$ SELECT t.id FROM config.listini_tipologie t WHERE t.codice = p $fx$;

CREATE TEMP TABLE tmp_sl_mondo AS
SELECT v.k, m.*
  FROM (VALUES ('C1'), ('C2'), ('C3'), ('C4'), ('C5'), ('C6'), ('C7'), ('C8')) v(k),
       LATERAL dbops.fn_pgtap_crea_mondo_cliente('segue il listino ' || v.k) m;

-- La coppia utility / SERVIZI si ammette qui.
INSERT INTO config.listini_tipologie_utilities (utility_id, tipologia_id)
SELECT DISTINCT m.utility_id, pg_temp.tip('SERVIZI') FROM tmp_sl_mondo m
 WHERE NOT EXISTS (SELECT 1 FROM config.listini_tipologie_utilities x
                    WHERE x.utility_id = m.utility_id AND x.tipologia_id = pg_temp.tip('SERVIZI'));

-- I listini: A, C, D, E quote fisse, B servizi. E comincia fra 30 giorni.
CREATE TEMP TABLE tmp_sl_lst (k text PRIMARY KEY, id bigint);
DO $fx$
DECLARE r record; v_id bigint;
BEGIN
  FOR r IN SELECT * FROM (VALUES ('A','QUOTA_FISSA'),('B','SERVIZI'),('C','QUOTA_FISSA'),
                                 ('D','QUOTA_FISSA'),('E','QUOTA_FISSA')) v(k, t) LOOP
    INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
    VALUES ('PGTAP_SL_' || r.k || '_' || substr(md5(clock_timestamp()::text || random()::text), 1, 10),
            'Fixture pgTAP: segue il listino ' || r.k,
            (SELECT utility_id FROM tmp_sl_mondo WHERE k = 'C1'),
            pg_temp.tip(r.t), script.fn_pgtap_emittente_sr_operatore())
    RETURNING id INTO v_id;
    INSERT INTO tmp_sl_lst VALUES (r.k, v_id);
  END LOOP;
END $fx$;
CREATE OR REPLACE FUNCTION pg_temp.lst(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_lst WHERE k = p $fx$;

CREATE TEMP TABLE tmp_sl_art AS
SELECT v.s, dbops.fn_pgtap_crea_articolo('PGTAP-SL-' || v.s,
         p_listino_tipologia_id => pg_temp.tip(v.t), p_is_composito => v.s = 'K') AS id
  FROM (VALUES ('Q','QUOTA_FISSA'),('R','QUOTA_FISSA'),('N','QUOTA_FISSA'),('P','QUOTA_FISSA'),
               ('K','QUOTA_FISSA'),('F1','SERVIZI'),('F2','SERVIZI'),('S','SERVIZI'),('X','SERVIZI'),
               ('Z','QUOTA_FISSA'),('Y','QUOTA_FISSA'),('J','QUOTA_FISSA')) v(s, t);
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
  PERFORM pg_temp.versione('A1', '2025-01-01', NULL,
    '{"Q":[100,"MENSILE"],"R":[40,"MENSILE"],"P":[10,"TRIMESTRALE"]}', 10);
  PERFORM pg_temp.versione('B1', '2025-01-01', NULL, '{"S":[10,"MENSILE"]}');
  PERFORM pg_temp.versione('C1', '2025-01-01', NULL, '{"Z":[100,"MENSILE"]}');
  PERFORM pg_temp.versione('D1', '2025-01-01', NULL, '{"Y":[100,"TRIMESTRALE"],"J":[30,"TRIMESTRALE"]}');
  PERFORM pg_temp.versione('E1', script.fn_data_operativa() + 30, NULL, '{"Q":[100,"MENSILE"]}', 10);
END $fx$;

-- I contratti. C4 e C6 finiranno prima; C7 e C8 sul listino che deve cominciare.
CREATE TEMP TABLE tmp_sl_ctr AS
SELECT v.k, (SELECT x.contratto_id
               FROM dbops.fn_pgtap_crea_contratto('segue il listino ' || v.k, 'DRAFT', m.billing_account_id,
                      NULL, v.dal, NULL, NULL, pg_temp.lst(v.l)) x) AS id
  FROM (VALUES ('C1','A',date '2026-06-01'), ('C2','B','2026-06-01'), ('C3','C','2026-06-01'),
               ('C4','A','2026-07-01'), ('C5','D','2025-11-01'), ('C6','A','2026-08-01'),
               ('C7','E', script.fn_data_operativa() + 30), ('C8','E', script.fn_data_operativa() + 29)) v(k, l, dal)
  JOIN tmp_sl_mondo m ON m.k = v.k;
CREATE OR REPLACE FUNCTION pg_temp.ctr(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sl_ctr WHERE k = p $fx$;

UPDATE vendite.contratti SET tipo_variazione_globale = 'PERCENTUALE', valore_variazione_globale = -10
 WHERE id IN (pg_temp.ctr('C1'), pg_temp.ctr('C4'));
UPDATE vendite.contratti SET mese_partenza_canone = 2 WHERE id = pg_temp.ctr('C5');
UPDATE vendite.contratti SET valido_al = '2026-08-20' WHERE id = pg_temp.ctr('C6');

INSERT INTO vendite.contratti_righe (contratto_id, articolo_id, tipo_eccezione, prezzo_unitario,
       tipo_erogazione, fonte_quantita_attesa, qta_operativa, quantita, periodicita)
VALUES (pg_temp.ctr('C2'), pg_temp.art('S'), 'ADESIONE', NULL, 'CANONE', 'FISSA', 1, 1, 'MENSILE'),
       (pg_temp.ctr('C2'), pg_temp.art('X'), 'AGGIUNTA', 7,    'CANONE', 'FISSA', 1, 1, 'MENSILE');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, id, 'ATTIVO')
     FROM tmp_sl_ctr WHERE k NOT IN ('C7', 'C8');
END $fx$;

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

-- Scopo: l'invio in commessa di cio' che il lister del push da' a un giro.
CREATE OR REPLACE FUNCTION pg_temp.invia(p_ctr text, p_mese date, p_dal date DEFAULT NULL) RETURNS integer
LANGUAGE plpgsql AS $fx$
DECLARE l record; v_n integer := 0;
BEGIN
  FOR l IN SELECT * FROM vendite.fn_list_contratti_da_pushare(p_mese, NULL, NULL, pg_temp.ctr(p_ctr)) x
            WHERE p_dal IS NULL OR x.competenza_dal >= p_dal LOOP
    PERFORM u.attivita_id
       FROM vendite.fn_upsert_commessa_attivita(
         p_commessa_id => vendite.fn_get_or_create_commessa(
            p_billing_account_id => l.billing_account_id, p_utility_id => l.utility_id,
            p_tipo_commessa => 'AUTO', p_policy_fatturazione => 'DA_DOCUMENTO',
            p_fatturazione_immediata => l.fatturazione_immediata,
            p_priorita_operativa => 'NORMALE', p_competenza_dal => NULL, p_competenza_al => NULL,
            p_meta => '{}'::jsonb, p_force_new => false),
         p_segment_key => l.segment_key, p_articolo_id => l.articolo_id,
         p_istanza_utility_id => l.istanza_utility_id, p_data_attivita => l.data_attivita,
         p_uom_id => l.uom_id, p_quantita => l.quantita, p_competenza_mese => l.competenza_mese,
         p_competenza_dal => l.competenza_dal, p_competenza_al => l.competenza_al,
         p_prezzo_snapshot => l.prezzo_snapshot, p_prezzo_bloccato => l.prezzo_bloccato,
         p_meta => COALESCE(l.meta, '{}'::jsonb), p_sorgente_tipo_id => l.sorgente_tipo_id, p_sorgente_chiave => l.sorgente_chiave,
         p_sorgente_riga => l.riga_id, p_tipo_doc_fiscale_id => l.tipo_doc_fiscale_id,
         p_tipo_movimento => l.tipo_movimento, p_pricing_mode => l.pricing_mode,
         p_qta_operativa => l.qta_operativa, p_uom_operativa_id => l.uom_operativa_id,
         p_factor_to_base => l.factor_to_base, p_origine_prezzo => NULL,
         p_prezzo_base_snapshot => NULL, p_tipo_variazione_applicata => NULL,
         p_valore_variazione_applicata => NULL, p_promo_id => NULL, p_contratto_id => NULL,
         p_categoria_cliente_id_snapshot => NULL, p_classe_utenza_id_snapshot => NULL,
         p_listino_versione_id => l.listino_versione_id, p_listino_riga_id => l.listino_riga_id) u;
    v_n := v_n + 1;
  END LOOP;
  RETURN v_n;
END $fx$;

-- Prima dei listini nuovi: C4 addebita luglio e agosto, C6 il suo pezzo di agosto.
DO $fx$ BEGIN
  PERFORM pg_temp.invia('C4', '2026-08-01');
  PERFORM pg_temp.invia('C6', '2026-08-01');
END $fx$;

DO $fx$ BEGIN
  PERFORM pg_temp.versione('A2', '2026-09-01', NULL,
    '{"Q":[120,"MENSILE"],"N":[15,"MENSILE"],"P":[4,"MENSILE"]}', 15);
  PERFORM pg_temp.versione('B2', '2026-09-01', '2026-09-30', '{"F2":[1,"MENSILE"]}');
  PERFORM pg_temp.versione('C2', '2026-09-01', '2026-09-30', '{"Z":[110,"MENSILE"]}');
  PERFORM pg_temp.versione('D2', '2026-01-01', NULL, '{"Y":[120,"TRIMESTRALE"]}');
END $fx$;

-- ============================================================
-- Versione, quote e periodicita' per ogni periodo
-- ============================================================
SELECT is(pg_temp.giro('C1', 'Q', '2026-11-01'),
  '2026-06 1 x 90, 2026-07 1 x 90, 2026-08 1 x 90, 2026-09 1 x 108, 2026-10 1 x 108, 2026-11 1 x 108',
  '1) gli arretrati escono al prezzo del loro mese, con lo sconto');
SELECT is(pg_temp.giro('C1', 'N', '2026-11-01'),
  '2026-09 1 x 13.5, 2026-10 1 x 13.5, 2026-11 1 x 13.5',
  '2) la quota nuova si addebita da quando esiste, non dall''inizio del contratto');
SELECT is(pg_temp.giro('C1', 'R', '2026-11-01'),
  '2026-06 1 x 36, 2026-07 1 x 36, 2026-08 1 x 36',
  '3) la quota tolta smette, e non e'' uno scarto');
SELECT is(pg_temp.giro('C1', 'P', '2026-11-01'),
  '2026-06 0.333333 x 9, 2026-07 1 x 9, 2026-10 1 x 3.6, 2026-11 1 x 3.6',
  '4) il trimestre cominciato finisce col suo prezzo; la periodicita'' nuova parte dal giorno dopo');
SELECT is(pg_temp.giro('C1', 'K', '2026-11-01'),
  '2026-06 1 x 50, 2026-07 1 x 50, 2026-08 1 x 50, 2026-09 1 x 60, 2026-10 1 x 60, 2026-11 1 x 60',
  '5) il kit: la somma dei componenti della versione di quel mese');
SELECT is(
  (SELECT string_agg(to_char(l.competenza_dal, 'MM') || '=' || v.k, ' ' ORDER BY l.competenza_dal)
     FROM vendite.fn_contratti_addebiti_maturati_con_provenienza('2026-11-01', NULL, pg_temp.ctr('C1')) l
     JOIN tmp_sl_ver v ON v.id = l.listino_versione_id
    WHERE l.articolo_id = pg_temp.art('Q'))
  || ' | ' || (SELECT COALESCE(c.listino_versione_id::text, 'nessuna') FROM vendite.contratti c WHERE c.id = pg_temp.ctr('C1')),
  '06=A1 07=A1 08=A1 09=A2 10=A2 11=A2 | nessuna',
  '6) ogni pezzo porta la versione del suo prezzo; sul contratto non ce n''e'' una');

-- ============================================================
-- Che cosa manca, detto
-- ============================================================
SELECT is(pg_temp.giro('C2', 'S', '2026-11-01'),
  '2026-06 1 x 10, 2026-07 1 x 10, 2026-08 1 x 10, 2026-09 1 ARTICOLO_NON_A_LISTINO, LISTINO_MANCANTE 2026-10-01/',
  '7) l''articolo aderito uscito dal listino non prende il prezzo di un altro; poi il listino manca');
SELECT is(pg_temp.giro('C2', 'X', '2026-11-01'),
  '2026-06 1 x 7, 2026-07 1 x 7, 2026-08 1 x 7, 2026-09 1 x 7, 2026-10 1 x 7, 2026-11 1 x 7',
  '8) la riga col prezzo del contratto si genera anche senza listino');
SELECT is(
  (SELECT count(*)::integer FROM vendite.fn_list_contratti_da_pushare('2026-11-01', NULL, NULL, pg_temp.ctr('C2'))),
  9, '9) al push vanno i soli addebiti col prezzo: tre di S e sei di X');
SELECT is(pg_temp.giro('C3', 'Z', '2026-11-01'),
  '2026-06 1 x 100, 2026-07 1 x 100, 2026-08 1 x 100, 2026-09 1 x 110, LISTINO_MANCANTE 2026-10-01/',
  '10) finito il listino la quota non sparisce: lo scarto porta il primo giorno scoperto');
SELECT is(
  (SELECT d.motivo_fermo::text FROM vendite.vw_dash_fatturazione_contratti d WHERE d.documento_id = pg_temp.ctr('C3')),
  'CANONE_NON_GENERABILE', '11) la dashboard lo mostra come canone che non si puo'' generare');

-- ============================================================
-- Il mese scoperto non si perde
-- ============================================================
DO $fx$ BEGIN
  PERFORM pg_temp.versione('C3', '2026-10-15', NULL, '{"Z":[130,"MENSILE"]}');
END $fx$;
SELECT is(pg_temp.giro('C3', 'Z', '2026-11-01'),
  '2026-06 1 x 100, 2026-07 1 x 100, 2026-08 1 x 100, 2026-09 1 x 110, 2026-11 1 x 130, LISTINO_MANCANTE 2026-10-01/2026-10-14',
  '12) ottobre comincia senza listino e resta scoperto; novembre riparte');

DO $fx$ BEGIN
  PERFORM pg_temp.invia('C3', '2026-11-01');
  PERFORM pg_temp.versione('C4', '2026-10-01', '2026-10-14', '{"Z":[115,"MENSILE"]}');
END $fx$;
SELECT is(pg_temp.giro('C3', 'Z', '2026-11-01'), '2026-10 1 x 115',
  '13) coperto il vuoto con una versione, esce il mese che mancava, e solo quello');
DO $fx$ BEGIN PERFORM pg_temp.invia('C3', '2026-11-01'); END $fx$;
SELECT is(pg_temp.giro('C3', 'Z', '2026-11-01'), NULL, '14) addebitato anche quello, non resta niente');

-- ============================================================
-- Il pezzo a cavallo dell'anno
-- ============================================================
SELECT is(pg_temp.giro('C5', 'Y', '2025-11-01'), '2025-11 0.666667 x 100, 2026-01 0.333333 x 120',
  '15) il trimestre nov-gen: ogni pezzo al prezzo del suo primo giorno');
SELECT is(pg_temp.giro('C5', 'J', '2026-03-01'), '2025-11 0.666667 x 30',
  '16) tolta dal 1 gennaio: il pezzo dell''anno nuovo non si addebita');

-- ============================================================
-- Lo storno misura il pezzo com'era
-- ============================================================
UPDATE vendite.contratti SET valido_al = '2026-08-15' WHERE id = pg_temp.ctr('C4');
SELECT is(pg_temp.giro('C4', 'P', '2026-11-01'), '2026-08 -0.505376 x 9',
  '17) il trimestre addebitato si storna da trimestre, anche se la voce oggi e'' mensile');
SELECT is(pg_temp.giro('C4', 'R', '2026-11-01'), '2026-08 -0.516129 x 36',
  '18) la quota uscita dal listino si storna lo stesso');
DO $fx$ BEGIN PERFORM pg_temp.invia('C4', '2026-11-01'); END $fx$;
UPDATE vendite.contratti SET valido_al = '2026-07-31' WHERE id = pg_temp.ctr('C4');
SELECT is(pg_temp.giro('C4', 'P', '2026-11-01') || ' | ' || pg_temp.giro('C4', 'R', '2026-11-01'),
  '2026-08 -0.161291 x 9 | 2026-08 -0.483871 x 36',
  '19) la fine arretra ancora: la differenza, e un pezzo mai goduto si storna per intero');
UPDATE vendite.contratti SET valido_al = '2026-08-10' WHERE id = pg_temp.ctr('C6');
SELECT is(pg_temp.giro('C6', 'Q', '2026-11-01'), '2026-08 -0.32258 x 100',
  '20) venti giorni addebitati, dieci goduti: restano dieci giorni su trentuno');

-- ============================================================
-- L'attivazione
-- ============================================================
SELECT is(
  COALESCE((SELECT m ->> 'codice' FROM jsonb_array_elements(script.fn_check_listino_congelabile('CONTRATTO',
              c8.listino_id, c8.listino_versione_id, c8.valido_dal)) m LIMIT 1), '-')
  || ' | ' || script.fn_check_listino_congelabile('CONTRATTO', c7.listino_id, c7.listino_versione_id, c7.valido_dal)::text,
  'E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO | []',
  '21) il listino comincia col contratto: si attiva oggi; un giorno prima no')
  FROM vendite.contratti c7, vendite.contratti c8
 WHERE c7.id = pg_temp.ctr('C7') AND c8.id = pg_temp.ctr('C8');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, pg_temp.ctr('C7'), 'ATTIVO');
END $fx$;
SELECT is(
  (SELECT string_agg(a.s || '=' || trim_scale(p.prezzo_finale)::text, ' ' ORDER BY a.s)
     FROM vendite.fn_contratto_righe_preview(pg_temp.ctr('C7')) p JOIN tmp_sl_art a ON a.id = p.articolo_id),
  'K=50 Q=100', '22) il contratto futuro e'' attivo e mostra le righe che paghera'', kit compreso');

SELECT * FROM finish();
ROLLBACK;
