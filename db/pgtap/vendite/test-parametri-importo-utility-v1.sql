-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i parametri d'importo hanno un valore di sistema, e la riga
--   dell'emittente per l'utility e' un override (brief-db-modelli-documento-
--   standard §10.3 K-7, D-7; §2 Q-6 … Q-8; changeSet 20261020-99, 20261021-01 … -03)
-- ------------------------------------------------------------
-- ⭐ Rev 2026-11-27 (brief-db-revisione-anagrafiche §25.9, D-T8b-2, 20261126-87):
--   un ruolo che non e' un emittente non riceve piu' i valori di sistema in
--   silenzio: E_PARAMETRO_INVALIDO (13, 14). L'utility che manca resta zero
--   righe (6, 12): e' il segnale che i lettori traducono in E_CONFIG_MANCANTE.
--
-- ⭐ Rev 2026-11-27 (brief-db-utility-gestite-dall-emittente §6 D-U-1, D-U-11, §7-bis;
--   20261127-34, -35): la riga dell'emittente dice che l'azienda gestisce
--   l'utility, e i parametri sono facoltativi. personalizzata = almeno un
--   parametro (16, 17); nessuna colonna attivo (18); azienda e utility ferme (19, 20).
--   U3 (20261127-36, -39): l'azienda di prova nasce con la riga di ogni utility
--   ammessa, senza parametri; i test la completano con UPDATE invece di crearla, e
--   non la cancellano (la ferma la FK del collegamento del BA).
--
-- ⭐ Rev 2026-11-28 (brief-db-revisione-anagrafiche §26.4, D-QBE2, 20261128-05):
--   la riga chiede i parametri dell'emittente solo quando le servono. Con la
--   regola dell'articolo l'emittente non si guarda (21, 24); senza regola e con
--   l'emittente NULL, cioe' «non lo so», la risposta e' NULL e non un rifiuto (22);
--   un ruolo che non e' un emittente, senza regola, resta rifiutato (23).
--
-- ⭐ Rev 2026-12-26 (brief-db-be-residui-fattura-numerata §4.3, D-RF-1, 20261226-90):
--   l'importo di riga e' sempre ai centesimi. 11 e 12 provavano la catena revocata
--   (i decimali dell'emittente sulla riga, il rifiuto senza utility) e si girano: la
--   configurazione non tocca la riga, e la fattura senza utility si ferma ai totali (9).
--   vendite.fn_parametri_importo_riga resta provata (21-24) finche' la legge il backend.
--
-- Elenco test (plan 24):
--  Struttura
--   1) config.utilities ha i due parametri di sistema, NOT NULL
--  Il BB (anagrafiche.fn_parametri_importo_utility)
--   2) emittente nuovo, riga senza parametri: il valore di sistema dell'utility, non personalizzata
--   3) le soglie senza la riga sono NULL («nessun minimo», Q-7)
--   4) la policy generale dell'emittente (rounding_policy) vale per il metodo
--   5) la riga dell'emittente vince su tutto, ed e' personalizzata
--   6) un'utility che non esiste: zero righe
--  Q-8: un emittente nuovo porta una fattura al ricalcolo dei totali
--   7) fn_ricalcola_totali_fattura senza la riga dell'emittente non solleva
--   8) il totale e' arrotondato coi decimali di sistema
--   9) la fattura senza utility: E_CONFIG_MANCANTE, come prima
--  Il lookup delle utility di un BA
--  10) mostra i parametri effettivi, non NULL
--  L'importo di riga non segue la configurazione (D-RF-1)
--  11) emittente a 0 decimali e regola dell'articolo a 5: le due righe ai centesimi, HALF_UP
--  12) riga su una fattura senza utility: nasce, ai centesimi
--  Il ruolo che non e' un emittente (D-T8b-2)
--  13) il ruolo del cliente: E_PARAMETRO_INVALIDO, non i valori di sistema
--  14) nessun ruolo (NULL): E_PARAMETRO_INVALIDO
--  La riga dice che l'azienda gestisce l'utility (D-U-1, D-U-11)
--  15) decimali e metodo della riga sono facoltativi
--  16) la riga senza parametri: i valori di sistema, non personalizzata
--  17) la riga con le sole soglie: personalizzata, decimali di sistema
--  18) la riga non si spegne: non ha una colonna attivo (D-U-14, dal 2026-11-29)
--  19) la riga non cambia utility (lucchetto di colonna)
--  20) il lucchetto e' dichiarato su azienda e utility
--  La riga chiede l'emittente solo quando le serve (D-QBE2)
--  21) regola dell'articolo, emittente NULL: i valori della regola, nessun rifiuto
--  22) nessuna regola, emittente NULL: una riga di NULL, nessun rifiuto
--  23) nessuna regola, il ruolo del cliente: E_PARAMETRO_INVALIDO
--  24) regola dell'articolo, il ruolo del cliente: i valori della regola
--
-- Scopo:
--  - provare sui casi COSTRUITI la regola di D-7: sistema, poi policy generale
--    dell'emittente (solo per il metodo), poi la riga dell'emittente;
--  - ⭐ Q-8 e' il presidio che avrebbe visto il buco prima dello smoke:
--    dbops.fn_pgtap_crea_fattura scrive la riga dell'emittente a mano, quindi i
--    test che la usano non lo vedono. Qui la fattura si costruisce senza.
--  - Gira come l'applicazione (zeroerp_app + contesto operatore).
-- ------------------------------------------------------------

BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(24);

CREATE TEMP TABLE _cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('parametri importo') c;

CREATE TEMP TABLE _rif AS
SELECT m.soggetto_ruolo_id                                   AS emittente_sr_id,
       m.emittente_fiscale_id,
       c.billing_account_id,
       c.utility_id,
       u.arrotondamento_importi_dec                          AS dec_sistema,
       u.metodo_arrotondamento_importi                       AS metodo_sistema,
       script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id) AS registro_id,
       config.fn_get_natura_doc_fiscale_id('FATTURA')        AS natura_fattura_id,
       (SELECT s.id FROM config.stati_doc_fiscale s
         WHERE s.codice_interno = 'DRAFT')                   AS stato_draft_id,
       -- ⛔ catalogo SCELTO, con il suo ORDER BY (come dbops.fn_pgtap_crea_fattura)
       (SELECT t.id FROM config.tipi_doc_fiscale t
         WHERE t.attivo IS TRUE ORDER BY t.id LIMIT 1)       AS tipo_doc_fiscale_id,
       (SELECT v.id FROM config.valute v ORDER BY v.id LIMIT 1) AS valuta_id
  FROM _mondo m, _cli c
  JOIN config.utilities u ON u.id = c.utility_id;

-- ============================================================
-- Struttura
-- ============================================================
SELECT is(
  (SELECT count(*)::int FROM information_schema.columns
    WHERE table_schema = 'config' AND table_name = 'utilities'
      AND column_name IN ('arrotondamento_importi_dec', 'metodo_arrotondamento_importi')
      AND is_nullable = 'NO'),
  2,
  '1) config.utilities ha i due parametri di sistema, NOT NULL');

-- ============================================================
-- Il BB
-- ============================================================
SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi, p.personalizzata)::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  (SELECT row(dec_sistema, metodo_sistema, false)::text FROM _rif),
  '2) emittente nuovo, riga senza parametri: il valore di sistema dell''utility');

SELECT is(
  (SELECT row(p.minimo_soglia_min, p.minimo_soglia_max)::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  row(NULL::numeric, NULL::numeric)::text,
  '3) senza la riga le soglie sono NULL: nessun minimo');

-- La policy generale dell'emittente: un metodo diverso da quello di sistema.
UPDATE anagrafiche.emittenti_fiscali ef
   SET rounding_policy = CASE WHEN r.metodo_sistema = 'UP' THEN 'DOWN' ELSE 'UP' END
  FROM _rif r
 WHERE ef.id = r.emittente_fiscale_id;

SELECT is(
  (SELECT p.metodo_arrotondamento_importi::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  (SELECT CASE WHEN metodo_sistema = 'UP' THEN 'DOWN' ELSE 'UP' END FROM _rif),
  '4) la policy generale dell''emittente vale per il metodo');

-- L'azienda di prova ha gia' la riga, senza parametri (20261127-39): la si completa.
UPDATE anagrafiche.emittenti_fiscali_utilities e
   SET arrotondamento_importi_dec = 0, metodo_arrotondamento_importi = 'HALF_DOWN',
       minimo_soglia_min = 10, minimo_soglia_max = 100
  FROM _rif r
 WHERE e.emittente_soggetto_ruolo_id = r.emittente_sr_id AND e.utility_id = r.utility_id;

SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi,
              p.minimo_soglia_min, p.minimo_soglia_max, p.personalizzata)::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  row(0::smallint, 'HALF_DOWN'::varchar, 10::numeric(20,8), 100::numeric(20,8), true)::text,
  '5) la riga dell''emittente vince su tutto, ed e'' personalizzata');

SELECT is(
  (SELECT count(*)::int
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, -1) p),
  0,
  '6) un''utility che non esiste: zero righe');

-- Si torna allo stato «emittente nuovo»: senza riga, senza policy generale.
-- La riga resta: l'azienda gestisce l'utility del BA, e la FK del collegamento
-- (20261127-36) ne ferma la cancellazione. Si tolgono i parametri.
UPDATE anagrafiche.emittenti_fiscali_utilities e
   SET arrotondamento_importi_dec = NULL, metodo_arrotondamento_importi = NULL,
       minimo_soglia_min = NULL, minimo_soglia_max = NULL
  FROM _rif r
 WHERE e.emittente_soggetto_ruolo_id = r.emittente_sr_id AND e.utility_id = r.utility_id;
UPDATE anagrafiche.emittenti_fiscali ef SET rounding_policy = NULL
  FROM _rif r WHERE ef.id = r.emittente_fiscale_id;

-- ============================================================
-- Q-8: la fattura di un emittente nuovo arriva al ricalcolo
-- ============================================================
CREATE TEMP TABLE _fatture AS
WITH ins AS (
    INSERT INTO vendite.fatture
        (registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
         tasso_cambio, natura_doc_id, stato_doc_fiscale_id, tipo_doc_fiscale_id,
         valuta_id, utility_id, meta)
    SELECT r.registro_id, script.fn_data_operativa(), r.emittente_sr_id, r.billing_account_id,
           1, r.natura_fattura_id, r.stato_draft_id, r.tipo_doc_fiscale_id, r.valuta_id,
           CASE WHEN n = 1 THEN r.utility_id END,
           jsonb_build_object('test_scope', 'pgtap_parametri_importo', 'n', n)
      FROM _rif r, generate_series(1, 2) n
    RETURNING id, (meta->>'n')::int AS n
)
SELECT CASE n WHEN 1 THEN 'CON_UTILITY' ELSE 'SENZA_UTILITY' END AS caso, id FROM ins;

-- Un riepilogo con un importo a tre decimali: il totale lo deve arrotondare.
INSERT INTO vendite.fatture_riepiloghi_iva (fattura_id, imponibile, imposta, arrotondamento)
SELECT id, 10.005, 0, 0 FROM _fatture WHERE caso = 'CON_UTILITY';

SELECT lives_ok(
  $$SELECT vendite.fn_ricalcola_totali_fattura((SELECT id FROM _fatture WHERE caso = 'CON_UTILITY'))$$,
  '7) senza la riga dell''emittente il ricalcolo dei totali non solleva');

-- 10.005 coi parametri di sistema dell'utility; il valore atteso si calcola
-- con il BB unico dell'arrotondamento, cosi' il test non ricopia la formula.
SELECT is(
  (SELECT f.totale_a_pagare
     FROM vendite.fatture f
    WHERE f.id = (SELECT id FROM _fatture WHERE caso = 'CON_UTILITY')),
  (SELECT script.fn_arrotonda_importo(10.005, dec_sistema, metodo_sistema)::numeric(18,6) FROM _rif),
  '8) il totale e'' arrotondato coi parametri di sistema dell''utility');

SELECT throws_like(
  $$SELECT vendite.fn_ricalcola_totali_fattura((SELECT id FROM _fatture WHERE caso = 'SENZA_UTILITY'))$$,
  '%Configurazione mancante%',
  '9) la fattura senza utility: E_CONFIG_MANCANTE, come prima');

-- ============================================================
-- Il lookup delle utility di un BA
-- ============================================================
-- La matrice ruoli-utility si costruisce: l'utility del BA ammessa per il
-- cliente e per l'emittente (sullo scratch, come in CI, la matrice e' vuota).
INSERT INTO config.utilities_tipi_ruolo (utility_id, tipo_ruolo_id)
SELECT r.utility_id, tr.id
  FROM _rif r, config.tipi_ruoli tr
 WHERE tr.codice_interno IN ('CL', 'EF')
   AND NOT EXISTS (SELECT 1 FROM config.utilities_tipi_ruolo x
                    WHERE x.utility_id = r.utility_id AND x.tipo_ruolo_id = tr.id
                      AND x.attivo);

-- ⚠️ Non a vuoto: il lookup deve dare almeno una riga, e nessuna con NULL.
SELECT is(
  (SELECT row(count(*) > 0,
              count(*) FILTER (WHERE l.arrotondamento_importi_dec IS NULL
                                  OR l.metodo_arrotondamento_importi IS NULL))::text
     FROM _rif r, anagrafiche.fn_lookup_utilities_per_ba(r.billing_account_id, 'CL') l),
  row(true, 0::bigint)::text,
  '10) il lookup delle utility di un BA mostra i parametri effettivi, mai NULL');

-- ============================================================
-- L'importo di riga non segue la configurazione (D-RF-1)
-- ============================================================
-- L'emittente arrotonda a 0 decimali per questa utility; una riga e' senza
-- articolo, l'altra ha un articolo con la regola a 5 decimali DOWN. 10,605 dice
-- anche il metodo: HALF_UP da' 10,61, DOWN darebbe 10,60.
UPDATE anagrafiche.emittenti_fiscali_utilities e
   SET arrotondamento_importi_dec = 0, metodo_arrotondamento_importi = 'HALF_UP'
  FROM _rif r
 WHERE e.emittente_soggetto_ruolo_id = r.emittente_sr_id AND e.utility_id = r.utility_id;

CREATE TEMP TABLE _art_riga AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-PIR-RIGA') AS articolo_id;

INSERT INTO vendite.articolo_regole_fatturazione (articolo_id, arrotondamento_importi_dec,
                                                  metodo_arrotondamento_importi)
SELECT articolo_id, 5, 'DOWN' FROM _art_riga;

CREATE TEMP TABLE _riga AS
WITH ins AS (
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, descrizione, articolo_id, qta,
                                     prezzo_unitario, competenza_dal, competenza_al)
  SELECT f.id, a.n, 'Riga di prova', a.articolo_id, 1, 10.605,
         script.fn_data_operativa(), script.fn_data_operativa()
    FROM _fatture f, (SELECT 1 AS n, NULL::uuid AS articolo_id
                      UNION ALL SELECT 2, articolo_id FROM _art_riga) a
   WHERE f.caso = 'CON_UTILITY'
  RETURNING riga_nr, imponibile_riga)
SELECT riga_nr, imponibile_riga FROM ins;

SELECT is(
  (SELECT array_agg(imponibile_riga ORDER BY riga_nr) FROM _riga),
  ARRAY[10.61, 10.61]::numeric[],
  '11) emittente a 0 decimali e regola dell''articolo a 5 DOWN: le due righe ai centesimi, HALF_UP');

CREATE TEMP TABLE _riga_nuda AS
WITH ins AS (
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, descrizione, qta,
                                     prezzo_unitario, competenza_dal, competenza_al)
  SELECT id, 1, 'Riga di prova', 1, 10.605, script.fn_data_operativa(), script.fn_data_operativa()
    FROM _fatture WHERE caso = 'SENZA_UTILITY'
  RETURNING imponibile_riga)
SELECT imponibile_riga FROM ins;

SELECT is(
  (SELECT imponibile_riga FROM _riga_nuda),
  10.61::numeric,
  '12) riga su una fattura senza utility: ai centesimi, si ferma il ricalcolo dei totali (9)');

-- ============================================================
-- Il ruolo che non e' un emittente
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT * FROM anagrafiche.fn_parametri_importo_utility(%s, %s)$$,
    (SELECT soggetto_ruolo_id FROM _cli), (SELECT utility_id FROM _rif))),
  'E_PARAMETRO_INVALIDO',
  '13) il ruolo del cliente non e'' un emittente: E_PARAMETRO_INVALIDO, non i valori di sistema');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT * FROM anagrafiche.fn_parametri_importo_utility(NULL, %s)$$,
    (SELECT utility_id FROM _rif))),
  'E_PARAMETRO_INVALIDO',
  '14) nessun ruolo: E_PARAMETRO_INVALIDO');

-- ============================================================
-- La riga dice che l'azienda gestisce l'utility
-- ============================================================
SELECT is(
  (SELECT count(*)::int FROM information_schema.columns
    WHERE table_schema = 'anagrafiche' AND table_name = 'emittenti_fiscali_utilities'
      AND column_name IN ('arrotondamento_importi_dec', 'metodo_arrotondamento_importi')
      AND is_nullable = 'YES'),
  2,
  '15) decimali e metodo della riga sono facoltativi');

-- La riga resta, senza nessun parametro. La policy
-- generale dell'emittente e' gia' tornata NULL (dopo il test 6).
UPDATE anagrafiche.emittenti_fiscali_utilities e
   SET arrotondamento_importi_dec = NULL, metodo_arrotondamento_importi = NULL,
       minimo_soglia_min = NULL, minimo_soglia_max = NULL
  FROM _rif r
 WHERE e.emittente_soggetto_ruolo_id = r.emittente_sr_id AND e.utility_id = r.utility_id;

SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi,
              p.minimo_soglia_min, p.minimo_soglia_max, p.personalizzata)::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  (SELECT row(dec_sistema, metodo_sistema, NULL::numeric, NULL::numeric, false)::text FROM _rif),
  '16) la riga senza parametri: i valori di sistema, e non e'' personalizzata');

UPDATE anagrafiche.emittenti_fiscali_utilities e
   SET minimo_soglia_min = 10, minimo_soglia_max = 100
  FROM _rif r
 WHERE e.emittente_soggetto_ruolo_id = r.emittente_sr_id AND e.utility_id = r.utility_id;

SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.personalizzata)::text
     FROM _rif r, anagrafiche.fn_parametri_importo_utility(r.emittente_sr_id, r.utility_id) p),
  (SELECT row(dec_sistema, true)::text FROM _rif),
  '17) la riga con le sole soglie: personalizzata, coi decimali di sistema');

-- Fino al 2026-11-29 la colonna c'era, fissa a true (un CHECK): il BLOCK
-- dell'azienda rispondeva «spegni le righe» su righe che non si spengono.
-- D-U-14 (a) l'ha tolta (brief-db-revisione-anagrafiche §27.4).
SELECT is(
  (SELECT count(*)::int FROM pg_attribute a
    WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_utilities'::regclass
      AND a.attname = 'attivo' AND a.attnum > 0 AND NOT a.attisdropped),
  0,
  '18) la riga non si spegne: non ha una colonna attivo (D-U-14, dal 2026-11-29)');

-- Un'utility diversa, ammessa per EF dal seed: senza il lucchetto passerebbe.
SELECT throws_ok(
  format($$UPDATE anagrafiche.emittenti_fiscali_utilities
              SET utility_id = (SELECT min(u.id) FROM config.utilities u WHERE u.id <> %2$s)
            WHERE emittente_soggetto_ruolo_id = %1$s AND utility_id = %2$s$$,
         (SELECT emittente_sr_id FROM _rif), (SELECT utility_id FROM _rif)),
  'P0001',
  NULL,
  '19) la riga non cambia utility');

SELECT is(
  (SELECT array_agg(l.column_name ORDER BY l.column_name)
     FROM dbops.automation_lock_columns l
    WHERE l.target_schema = 'anagrafiche'
      AND l.target_table = 'emittenti_fiscali_utilities'
      AND l.enabled IS TRUE),
  ARRAY['emittente_soggetto_ruolo_id', 'utility_id']::text[],
  '20) il lucchetto e'' dichiarato su azienda e utility');

-- ============================================================
-- La riga chiede l'emittente solo quando le serve (D-QBE2)
-- ============================================================
-- ⭐ Le due colonne della regola dell'articolo sono NOT NULL: con la regola
--   l'emittente non serve, e la riga non lo chiede. L'emittente NULL arriva
--   dal BE quando il BA della riga non e' visibile sotto RLS
--   (vendite.fn_resolve_registro_documento): e' «non lo so», non un ruolo
--   sbagliato. I decimali della regola (5) sono diversi da quelli di sistema e
--   dell'emittente, perche' l'esito dica da dove vengono.
CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-PIR-REGOLA') AS con_regola,
       dbops.fn_pgtap_crea_articolo('PGTAP-PIR-NUDO')   AS senza_regola;

INSERT INTO vendite.articolo_regole_fatturazione (articolo_id, arrotondamento_importi_dec,
                                                  metodo_arrotondamento_importi)
SELECT con_regola, 5, 'HALF_DOWN' FROM _art;

SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi)::text
     FROM _art a, _rif r, vendite.fn_parametri_importo_riga(a.con_regola, NULL, r.utility_id) p),
  row(5, 'HALF_DOWN')::text,
  '21) regola dell''articolo, emittente NULL: i valori della regola, nessun rifiuto');

SELECT is(
  (SELECT array_agg(row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi)::text)
     FROM _art a, _rif r, vendite.fn_parametri_importo_riga(a.senza_regola, NULL, r.utility_id) p),
  ARRAY[row(NULL::smallint, NULL::varchar)::text],
  '22) nessuna regola, emittente NULL: una riga di NULL, nessun rifiuto');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT * FROM vendite.fn_parametri_importo_riga(%L::uuid, %s, %s)$$,
    (SELECT senza_regola FROM _art), (SELECT soggetto_ruolo_id FROM _cli),
    (SELECT utility_id FROM _rif))),
  'E_PARAMETRO_INVALIDO',
  '23) nessuna regola, il ruolo del cliente: E_PARAMETRO_INVALIDO');

SELECT is(
  (SELECT row(p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi)::text
     FROM _art a, _cli c, _rif r,
          vendite.fn_parametri_importo_riga(a.con_regola, c.soggetto_ruolo_id, r.utility_id) p),
  row(5, 'HALF_DOWN')::text,
  '24) regola dell''articolo, il ruolo del cliente: i valori della regola');

SELECT * FROM finish();
ROLLBACK;
