-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il prezzo dei canoni che viene dal listino porta la variazione globale
--       del contratto e la periodicita' della riga (changeSet 20261216-01 ...
--       20261216-05, brief-db-listino-versione-chiusa-dalle-date §11.9 e §12.4,
--       giro 0). Decisione di Tid, 2026-12-16: se la periodicita' e' scritta sul
--       contratto vale quella, e il prezzo del listino si converte.
--
-- ⭐ TUTTO COSTRUITO: un listino SERVIZI e uno QUOTA_FISSA, articoli dal
--   builder. Date fisse nel passato, il giro passato per p_competenza_mese.
--
-- Articoli del listino SERVIZI (contratto CP, sconto globale -10%):
--   S  10 MENSILE, riga TRIMESTRALE · T  30 TRIMESTRALE, riga MENSILE
--   A  1200 ANNUALE, riga MENSILE   · N  10 senza periodicita', riga TRIMESTRALE
--   H  50 all'ora, MENSILE, riga TRIMESTRALE di 10 ore
--   D  10 al mese di calendario, quantita' a DURATA, riga TRIMESTRALE
--   U  100 una tantum · K  kit MENSILE di F1 x2 a 10 e F2 a 30, riga TRIMESTRALE
--   X  fuori listino, AGGIUNTA a 7 TRIMESTRALE
-- Listino QUOTA_FISSA (contratto CV, variazione globale -5): Q 100, O 100 con
--   OVERRIDE a 80.
--
-- Indice test (1..15):
--   1) S: (10 - 10%) x 3 = 27 a trimestre   2) T: (30 - 10%) / 3 = 9 al mese
--   3) A: 90 esatti al mese, non 89,99      4) N: senza periodicita' a listino, 9
--   5) H: le ore non si convertono, 45      6) D: la durata conta gia' i mesi
--   7) U: l'ADESIONE una tantum ha lo sconto e non si converte
--   8) K: il kit convertito, senza sconto (regola del resolver), e i suoi componenti
--   9) X: il prezzo della riga non si tocca
--  10) CV: la variazione a valore fisso sulla quota fissa, l'OVERRIDE intatto
--  11) la provenienza di S: base del listino, variazione, contratto, meta
--  12) l'anteprima del contratto dice lo stesso prezzo del lister
--  13) il resolver: contratto esplicito in BOZZA si', un altro documento del
--      cliente paga il prezzo del listino non convertito
--  14) il resolver rifiuta contratto esplicito e versione preferita insieme, e il
--      contratto di un altro cliente; l'articolo fuori dal listino e' un esito
--  15) il componente del kit col contratto esplicito: il prezzo convertito, lo
--      stesso di vendite.fn_contratto_kit_componenti (il riallineamento)
-- ------------------------------------------------------------

BEGIN;
SET CONSTRAINTS ALL IMMEDIATE;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(15);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.tip(p text) RETURNS smallint LANGUAGE sql STABLE AS
$fx$ SELECT t.id FROM config.listini_tipologie t WHERE t.codice = p $fx$;
CREATE OR REPLACE FUNCTION pg_temp.uom(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT u.id FROM catalogo.unita_misura u WHERE u.codice = p $fx$;

CREATE TEMP TABLE tmp_sp_mondo AS
SELECT v.k, m.*
  FROM (VALUES ('CP'), ('CV'), ('CB')) v(k),
       LATERAL dbops.fn_pgtap_crea_mondo_cliente('sconto e periodicita ' || v.k) m;

-- La coppia utility / SERVIZI si ammette qui.
INSERT INTO config.listini_tipologie_utilities (utility_id, tipologia_id)
SELECT DISTINCT m.utility_id, pg_temp.tip('SERVIZI') FROM tmp_sp_mondo m
 WHERE NOT EXISTS (SELECT 1 FROM config.listini_tipologie_utilities x
                    WHERE x.utility_id = m.utility_id AND x.tipologia_id = pg_temp.tip('SERVIZI'));

CREATE TEMP TABLE tmp_sp_lst AS
WITH ins AS (
  INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
  SELECT 'PGTAP_SP_' || v.k || '_' || substr(md5(clock_timestamp()::text || random()::text), 1, 10),
         'Fixture pgTAP: sconto e periodicita ' || v.k,
         (SELECT utility_id FROM tmp_sp_mondo WHERE k = 'CP'),
         pg_temp.tip(v.k), script.fn_pgtap_emittente_sr_operatore()
    FROM (VALUES ('QUOTA_FISSA'), ('SERVIZI')) v(k)
  RETURNING id, tipologia_id)
SELECT * FROM ins;

CREATE TEMP TABLE tmp_sp_ver AS
WITH ins AS (
  INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal)
  SELECT id, 'PGTAP_V1', date '2026-01-01' FROM tmp_sp_lst
  RETURNING id, listino_id)
SELECT * FROM ins;

CREATE OR REPLACE FUNCTION pg_temp.lst(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sp_lst WHERE tipologia_id = pg_temp.tip(p) $fx$;
CREATE OR REPLACE FUNCTION pg_temp.ver(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sp_ver WHERE listino_id = pg_temp.lst(p) $fx$;

CREATE TEMP TABLE tmp_sp_art AS
SELECT v.s, v.t, v.prezzo, v.per,
       dbops.fn_pgtap_crea_articolo('PGTAP-SP-' || v.s,
         p_uom_id               => pg_temp.uom(v.uom),
         p_listino_tipologia_id => pg_temp.tip(v.t),
         p_is_composito         => v.s = 'K') AS id
  FROM (VALUES ('S',  'SERVIZI',     10,   'MENSILE',     NULL),
               ('T',  'SERVIZI',     30,   'TRIMESTRALE', NULL),
               ('A',  'SERVIZI',     1200, 'ANNUALE',     NULL),
               ('N',  'SERVIZI',     10,   NULL,          NULL),
               ('H',  'SERVIZI',     50,   'MENSILE',     'HH'),
               ('D',  'SERVIZI',     10,   'MENSILE',     'MESE'),
               ('U',  'SERVIZI',     100,  'MENSILE',     NULL),
               ('K',  'SERVIZI',     NULL, 'MENSILE',     NULL),
               ('F1', 'SERVIZI',     NULL, NULL,          NULL),
               ('F2', 'SERVIZI',     NULL, NULL,          NULL),
               ('X',  'SERVIZI',     NULL, NULL,          NULL),
               ('Q',  'QUOTA_FISSA', 100,  'MENSILE',     NULL),
               ('O',  'QUOTA_FISSA', 100,  'MENSILE',     NULL)) v(s, t, prezzo, per, uom);

CREATE OR REPLACE FUNCTION pg_temp.art(p text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sp_art WHERE s = p $fx$;

INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal)
VALUES (pg_temp.art('K'), pg_temp.art('F1'), 2, '2020-01-01'),
       (pg_temp.art('K'), pg_temp.art('F2'), 1, '2020-01-01');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(pg_temp.ver(a.t), ARRAY[a.id], a.prezzo)
     FROM tmp_sp_art a WHERE a.prezzo IS NOT NULL;
END $fx$;
UPDATE vendite.listini_righe lr
   SET periodicita = a.per
  FROM tmp_sp_art a
 WHERE a.id = lr.articolo_id
   AND lr.listino_versione_id IN (SELECT id FROM tmp_sp_ver);

INSERT INTO vendite.listini_righe_componenti (listino_versione_id, articolo_componente_id,
       articolo_padre_id, articolo_figlio_id, prezzo, valido_dal)
SELECT pg_temp.ver('SERVIZI'), ac.id, ac.prodotto_id, ac.componente_id,
       CASE WHEN ac.componente_id = pg_temp.art('F1') THEN 10 ELSE 30 END, date '2026-01-01'
  FROM catalogo.articoli_componenti ac
 WHERE ac.prodotto_id = pg_temp.art('K');
INSERT INTO vendite.listini_kit (listino_versione_id, articolo_padre_id, periodicita)
VALUES (pg_temp.ver('SERVIZI'), pg_temp.art('K'), 'MENSILE');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass, v.id, 'ATTIVA')
     FROM tmp_sp_ver v;
END $fx$;

-- CP sconto -10%, CV variazione -5 a valore, CB come CP ma resta in bozza.
CREATE TEMP TABLE tmp_sp_ctr AS
SELECT v.k, (SELECT x.contratto_id
               FROM dbops.fn_pgtap_crea_contratto(
                      'sconto e periodicita ' || v.k, 'DRAFT', m.billing_account_id, NULL,
                      date '2026-07-01', NULL, NULL, pg_temp.lst(v.t)) x) AS id
  FROM (VALUES ('CP', 'SERVIZI'), ('CV', 'QUOTA_FISSA'), ('CB', 'SERVIZI')) v(k, t)
  JOIN tmp_sp_mondo m ON m.k = v.k;

CREATE OR REPLACE FUNCTION pg_temp.ctr(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_sp_ctr WHERE k = p $fx$;

UPDATE vendite.contratti SET tipo_variazione_globale = 'PERCENTUALE', valore_variazione_globale = -10
 WHERE id IN (pg_temp.ctr('CP'), pg_temp.ctr('CB'));
UPDATE vendite.contratti SET tipo_variazione_globale = 'VALORE_FISSO', valore_variazione_globale = -5
 WHERE id = pg_temp.ctr('CV');

INSERT INTO vendite.contratti_righe (contratto_id, articolo_id, tipo_eccezione, prezzo_unitario,
       tipo_erogazione, fonte_quantita_attesa, qta_operativa, quantita, periodicita)
VALUES (pg_temp.ctr('CP'), pg_temp.art('S'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'TRIMESTRALE'),
       (pg_temp.ctr('CP'), pg_temp.art('T'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'MENSILE'),
       (pg_temp.ctr('CP'), pg_temp.art('A'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'MENSILE'),
       (pg_temp.ctr('CP'), pg_temp.art('N'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'TRIMESTRALE'),
       (pg_temp.ctr('CP'), pg_temp.art('H'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  10,   10,   'TRIMESTRALE'),
       (pg_temp.ctr('CP'), pg_temp.art('D'), 'ADESIONE', NULL, 'CANONE',     'DURATA', NULL, NULL, 'TRIMESTRALE'),
       (pg_temp.ctr('CP'), pg_temp.art('U'), 'ADESIONE', NULL, 'UNA_TANTUM', 'FISSA',  1,    1,    NULL),
       (pg_temp.ctr('CP'), pg_temp.art('K'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'TRIMESTRALE'),
       (pg_temp.ctr('CP'), pg_temp.art('X'), 'AGGIUNTA', 7,    'CANONE',     'FISSA',  1,    1,    'TRIMESTRALE'),
       (pg_temp.ctr('CB'), pg_temp.art('S'), 'ADESIONE', NULL, 'CANONE',     'FISSA',  1,    1,    'TRIMESTRALE'),
       (pg_temp.ctr('CV'), pg_temp.art('O'), 'OVERRIDE', 80,   'CANONE',     'FISSA',  1,    1,    'MENSILE');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, id, 'ATTIVO')
     FROM tmp_sp_ctr WHERE k <> 'CB';
END $fx$;

-- Il giro di luglio 2026, scartati compresi: contratti dal 1 luglio, un pezzo a testa.
CREATE TEMP TABLE tmp_sp_giro AS
SELECT c.k, a.s, l.*
  FROM tmp_sp_ctr c
 CROSS JOIN LATERAL vendite.fn_contratti_addebiti_maturati_con_provenienza(
         p_competenza_mese => date '2026-07-01', p_contratto_id => c.id) l
  JOIN tmp_sp_art a ON a.id = l.articolo_id
 WHERE c.k <> 'CB';

-- Scopo: «quantita x prezzo scarto» dell'unico pezzo di un articolo.
CREATE OR REPLACE FUNCTION pg_temp.pezzo(p text) RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT string_agg(trim_scale(g.quantita)::text || ' x ' || COALESCE(trim_scale(g.prezzo_snapshot)::text, '-')
                    || COALESCE(' ' || g.scarto, ''), ', ')
    FROM tmp_sp_giro g WHERE g.s = p
$fx$;

-- Scopo: il prezzo del resolver per CP, CB o chi altro, con le due scelte in coda.
CREATE OR REPLACE FUNCTION pg_temp.risolvi(p_k text, p_art text, p_ver bigint, p_ctr bigint)
RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT COALESCE(trim_scale(r.prezzo_finale)::text, r.esito_codice)
    FROM tmp_sp_mondo m
   CROSS JOIN LATERAL vendite.fn_resolve_prezzo_listino_v2_esito(
           pg_temp.art(p_art), (SELECT uom_id FROM catalogo.articoli WHERE id = pg_temp.art(p_art)),
           date '2026-07-01', m.billing_account_id, m.utility_id,
           anagrafiche.fn_get_emittente_fiscale_id(m.billing_account_id),
           NULL, NULL, p_ver, p_ctr) r
   WHERE m.k = p_k
$fx$;

-- ============================================================
-- Il lister
-- ============================================================
SELECT is(pg_temp.pezzo('S'), '1 x 27', '1) 10 al mese su una riga trimestrale: (10 - 10%) x 3 = 27 a trimestre');
SELECT is(pg_temp.pezzo('T'), '1 x 9',  '2) 30 a trimestre su una riga mensile: (30 - 10%) / 3 = 9 al mese');
SELECT is(pg_temp.pezzo('A'), '1 x 90', '3) 1200 all''anno su una riga mensile: 90 esatti, niente resti di divisione');
SELECT is(pg_temp.pezzo('N'), '1 x 9',  '4) il listino senza periodicita'': il prezzo com''e'', con lo sconto');
SELECT is(pg_temp.pezzo('H'), '10 x 45', '5) il pacchetto di ore: il prezzo e'' all''ora, non si moltiplica');
SELECT is(pg_temp.pezzo('D'), '3 x 9',  '6) a durata: i tre mesi sono nella quantita'', il prezzo resta al mese');
SELECT is(pg_temp.pezzo('U'), '1 x 90', '7) l''ADESIONE una tantum: lo sconto c''e'', nessuna conversione');

SELECT is(
  pg_temp.pezzo('K') || ' | ' ||
  (SELECT string_agg(trim_scale(k.prezzo_unitario)::text, ',' ORDER BY k.prezzo_unitario)
     FROM vendite.fn_contratto_kit_componenti(pg_temp.ctr('CP'), pg_temp.art('K'), date '2026-07-01') k),
  '1 x 150 | 30,90',
  '8) il kit a 50 al mese su una riga trimestrale: 150, e i componenti 30 e 90 fanno la stessa somma (2 x 30 + 90)');

SELECT is(pg_temp.pezzo('X'), '1 x 7', '9) l''AGGIUNTA tiene il prezzo della riga');

SELECT is(
  pg_temp.pezzo('Q') || ' | ' || pg_temp.pezzo('O'),
  '1 x 95 | 1 x 80',
  '10) la quota fissa del listino con la variazione a valore (-5); l''OVERRIDE al suo prezzo');

SELECT is(
  (SELECT format('%s|%s|%s|%s|%s|%s', trim_scale(g.prezzo_base_snapshot), g.tipo_variazione_applicata,
                 trim_scale(g.valore_variazione_applicata), (g.prezzo_contratto_id = pg_temp.ctr('CP'))::text,
                 g.meta ->> 'periodicita', g.meta ->> 'periodicita_listino')
     FROM tmp_sp_giro g WHERE g.s = 'S')
  || ' / ' || (SELECT string_agg(g.s, ',' ORDER BY g.s) FROM tmp_sp_giro g WHERE g.meta ? 'periodicita_listino'),
  '10|PERCENTUALE|-10|true|TRIMESTRALE|MENSILE / A,D,H,K,S,T',
  '11) la provenienza: base del listino, variazione, contratto; il meta nomina la periodicita'' del listino solo quando e'' diversa');

-- ============================================================
-- L'anteprima
-- ============================================================
SELECT is(
  (SELECT string_agg(a.s || '=' || trim_scale(p.prezzo_finale)::text, ' ' ORDER BY a.s)
     FROM vendite.fn_contratto_righe_preview(pg_temp.ctr('CP')) p
     JOIN tmp_sp_art a ON a.id = p.articolo_id)
  || ' | ' ||
  (SELECT string_agg(trim_scale((c ->> 'prezzo')::numeric)::text, ',' ORDER BY (c ->> 'prezzo')::numeric)
     FROM vendite.fn_contratto_righe_preview(pg_temp.ctr('CP')) p,
          jsonb_array_elements(p.componenti) c
    WHERE p.articolo_id = pg_temp.art('K')),
  (SELECT string_agg(g.s || '=' || trim_scale(g.prezzo_snapshot)::text, ' ' ORDER BY g.s)
     FROM tmp_sp_giro g WHERE g.k = 'CP') || ' | 30,90',
  '12) l''anteprima del contratto dice i prezzi che il lister addebita, componenti del kit compresi');

-- ============================================================
-- Il resolver
-- ============================================================
SELECT is(
  pg_temp.risolvi('CB', 'S', NULL, pg_temp.ctr('CB')) || ' | ' || pg_temp.risolvi('CP', 'S', NULL, NULL),
  '27 | 9',
  '13) contratto esplicito: vale anche se non e'' quello attivo; senza, chi compra S paga il prezzo del listino scontato, non il trimestre');

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT pg_temp.risolvi(''CP'', ''S'', %s, %s)',
                                      pg_temp.ver('SERVIZI'), pg_temp.ctr('CP')))
  || ' | ' ||
  dbops.fn_pgtap_codice_errore(format('SELECT pg_temp.risolvi(''CV'', ''S'', NULL, %s)', pg_temp.ctr('CP')))
  || ' | ' ||
  pg_temp.risolvi('CP', 'F1', NULL, pg_temp.ctr('CP')),
  'E_PARAMETRO_INVALIDO | E_PARAMETRO_INVALIDO | E_PREZZO_LISTINO_RIGA_NON_TROVATA',
  '14) contratto e versione insieme, o il contratto di un altro cliente: parametro invalido; l''articolo fuori dal listino: un esito, non il listino di categoria');

SELECT is(
  (SELECT trim_scale(r.prezzo_finale)::text || '|' || r.origine
     FROM tmp_sp_mondo m
    CROSS JOIN LATERAL vendite.fn_resolve_prezzo_listino_v2(
            pg_temp.art('F1'), (SELECT uom_id FROM catalogo.articoli WHERE id = pg_temp.art('F1')),
            date '2026-07-01', m.billing_account_id, m.utility_id,
            anagrafiche.fn_get_emittente_fiscale_id(m.billing_account_id),
            NULL, pg_temp.art('K'), NULL, pg_temp.ctr('CP')) r
    WHERE m.k = 'CP'),
  '30|LISTINO_BUNDLE',
  '15) il componente del kit, chiesto al guscio col contratto esplicito: 10 al mese, 30 a trimestre');

SELECT * FROM finish();
ROLLBACK;
