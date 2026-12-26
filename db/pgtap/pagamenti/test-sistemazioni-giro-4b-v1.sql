-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il riporto e la compensazione arrivano davvero sulla fattura di destinazione,
--       e un fondo che cade, o che si annulla, cade intero
--
-- Elenco test (plan 54):
--  1) fixture: l'origine ha 100 di eccedenza, la destinazione 500 di totale e di rate
--  IL RIPORTO
--  2) il fondo nasce col segno del credito (negativo), ASSEGNATO, per decisione di una persona
--  3) ...ed e' applicato alla destinazione, agganciato al suo atto
--  4) il totale della destinazione scende di quanto si e' riportato
--  5) ...e le rate lo seguono
--  6) la distinta del riporto porta il giorno della conferma, non la data della fattura d'origine
--  7) l'eccedenza disponibile scende subito, prima che la distinta si registri
--  8) un secondo riporto oltre il disponibile si rifiuta
--  9) ...e il suo atto resta in BOZZA
--  DUE RIPORTI FRA GLI STESSI DOCUMENTI
-- 10) il secondo si somma al primo, su totale e rate
-- 11) annullare il primo lascia in piedi il fondo del secondo
-- 12) ...e totale e rate tornano a quelli del solo secondo
-- 13) annullare anche il secondo riporta la destinazione a com'era
--  QUANDO IL RIPORTO NON SI PUO' FARE
-- 14) destinazione congelata
-- 15) destinazione in un'altra valuta
-- 16) importo zero, e 17) importo negativo
-- 18) destinazione con una rata gia' incassata
-- 19) ...e non resta ne' il fondo ne' l'atto confermato
-- 20) una destinazione senza totali accetta il riporto, e i totali li fara' il suo lotto
--  LA COMPENSAZIONE
-- 21) oltre il residuo della destinazione si rifiuta
-- 22) su una destinazione senza totali si rifiuta
-- 23) entro il residuo si conferma
--  LA SORGENTE SI COPRE
-- 24) il fondo di un riporto non cade da solo
-- 25) ...e la destinazione tiene il suo credito
-- 26) un fondo automatico invece cade: l'atto va ad ANNULLATO
-- 27) ...la sua riga contabile sparisce
-- 28) ...la riga sulla figlia anche
-- 29) ...e il totale torna quello della sola figlia
--  CANCELLARE UN FONDO
-- 30) la cancellazione toglie solo la riga di quell'atto
-- 31) ...e rifa' totale e rate
--  UNA FATTURA COPERTA PER INTERO
-- 32) il riporto la porta a zero, senza rate
-- 33) l'annullo le ridà il totale e le rate
--  UN CREDITO PIU' GRANDE DELLA FATTURA
-- 34) il riporto porta il totale sotto zero, con una rata sola dello stesso importo
-- 35) ...e il documento si numera: la natura la dice il totale del documento
--  LA RIGA CONTABILE A ZERO
-- 36) parla il vincolo dell'importo, non la capienza della rata
--  LA PRENOTAZIONE DELLE FATTURE DI UN GIRO
-- 37) una distinta che non esiste
-- 38) la distinta vera passa, anche con un id di fattura inesistente nell'elenco
-- 39) ...e i lucchetti delle due fatture sono presi
-- 40) l'elenco vuoto e il NULL passano
--  I VINCOLI DELL'AGGANCIO
-- 41) un atto si applica una volta sola
-- 42) un aggancio a un atto inesistente si rifiuta, dal presidio dei padri
--  FINO ALLA REGISTRAZIONE
-- 43) registrata la distinta del riporto, l'origine e' a zero e il fondo e' ESEGUITO
-- 44) ...la destinazione tiene il suo credito anche dopo un ricalcolo
-- 45) ...e il riporto non si annulla piu'
-- 46) un altro riporto dello stesso giorno va in una distinta nuova
--  UN DOCUMENTO A TOTALE ZERO
-- 47) con un incasso addosso ha un'eccedenza, e si conferma
--  I RIFIUTI, PER CODICE
-- 48) non si conferma un atto annullato
-- 49) non si annulla due volte
-- 50) non si scarta una bozza senza dire perche'
-- 51) i due documenti sono dello stesso cliente
-- 52) un documento senza il servizio non da' un riporto
-- 53) un documento non si riporta su se stesso
--  CHI NON HA IL PERMESSO
-- 54) la prenotazione chiede il livello TUTTO sull'area pagamenti
--
-- ⚠️ Le due sessioni che confermano insieme non si provano qui: un pgTAP ne ha una sola.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

DO $perm$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area(current_setting('app.current_user_id')::integer, 'pagamenti', 'TUTTO');
  PERFORM dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'governa_fondo_fattura');
  PERFORM dbops.fn_pgtap_concedi_azione(current_setting('app.current_user_id')::integer, 'registra_distinta');
END $perm$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(54);

-- ============================================================
-- Fixture — un cliente, e le fatture che ogni caso si costruisce
-- ============================================================
CREATE TEMP TABLE _cliente AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('giro 4b cliente', 'DRAFT');

-- Una fattura definitiva da 100 incassata per 200: 100 di eccedenza. La data e'
-- di quaranta giorni fa, o il caso 6 non distinguerebbe i due giorni.
CREATE FUNCTION pg_temp.fx_origine(p_etichetta text) RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE
  v_id bigint;
  v_ba bigint := (SELECT billing_account_id FROM _cliente);
BEGIN
  SELECT b.fattura_id INTO v_id FROM dbops.fn_pgtap_crea_fattura(p_etichetta, 'DEFINITIVA', v_ba) b;
  UPDATE vendite.fatture
     SET minimo = false, totale_a_pagare = 100, data = script.fn_data_operativa() - 40
   WHERE id = v_id;
  PERFORM pg_temp.fx_incassa(v_id, 200, NULL);
  RETURN v_id;
END;
$fx$;

CREATE FUNCTION pg_temp.fx_incassa(p_fattura bigint, p_importo numeric, p_scadenza bigint)
RETURNS void LANGUAGE plpgsql AS $fx$
BEGIN
  PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
      jsonb_build_object('fattura_id', p_fattura,
                         'scadenza_id', p_scadenza,
                         'billing_account_id', (SELECT billing_account_id FROM _cliente),
                         'data_effettiva', script.fn_data_operativa(),
                         'data_registrazione', script.fn_data_operativa(),
                         'importo', p_importo));
END;
$fx$;

-- Una bozza con i totali e le rate fatti dalle funzioni vere.
CREATE FUNCTION pg_temp.fx_destinazione(p_etichetta text, p_imponibile numeric) RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE
  v_id bigint;
BEGIN
  SELECT b.fattura_id INTO v_id
    FROM dbops.fn_pgtap_crea_fattura(p_etichetta, 'DRAFT', (SELECT billing_account_id FROM _cliente)) b;
  UPDATE vendite.fatture
     SET termine_pagamento_id = (SELECT t.id FROM config.termini_pagamento t
                                  WHERE t.codice_interno = 'TP_1RATA' AND t.attivo IS TRUE)
   WHERE id = v_id;
  INSERT INTO vendite.fatture_riepiloghi_iva (fattura_id, imponibile, imposta, arrotondamento)
  VALUES (v_id, p_imponibile, 0, 0);
  PERFORM vendite.fn_ricalcola_totali_fattura(v_id);
  PERFORM vendite.fn_genera_scadenze_fattura(v_id);
  RETURN v_id;
END;
$fx$;

-- Totale e somma delle rate, insieme: e' la coppia che deve restare d'accordo.
CREATE FUNCTION pg_temp.conti(p_id bigint) RETURNS text LANGUAGE sql AS $fx$
  SELECT format('%s/%s', round(f.totale_a_pagare, 2),
                (SELECT round(COALESCE(sum(s.importo), 0), 2)
                   FROM vendite.fatture_scadenze s WHERE s.fattura_id = f.id))
    FROM vendite.fatture f WHERE f.id = p_id
$fx$;

CREATE FUNCTION pg_temp.atto(p_origine bigint, p_strada text, p_importo numeric, p_destinazione bigint)
RETURNS bigint LANGUAGE sql AS $fx$
  SELECT pagamenti.fn_crea_sistemazione(p_origine, p_strada, p_importo, p_destinazione, 'giro 4b')
$fx$;

CREATE FUNCTION pg_temp.esito_conferma(p_atto bigint) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(
           format('SELECT * FROM pagamenti.fn_conferma_sistemazione(%s)', p_atto))
$fx$;

CREATE FUNCTION pg_temp.disponibile(p_id bigint) RETURNS numeric LANGUAGE sql AS $fx$
  SELECT e.eccedenza_disponibile FROM pagamenti.fn_get_eccedenze_fatture(ARRAY[p_id]) e
$fx$;

CREATE TEMP TABLE _f AS
SELECT pg_temp.fx_origine('giro 4b origine')             AS origine,
       pg_temp.fx_destinazione('giro 4b destinazione', 500) AS dest;

SELECT is(
  format('%s %s', round(pg_temp.disponibile((SELECT origine FROM _f)), 2),
                  pg_temp.conti((SELECT dest FROM _f))),
  '100.00 500.00/500.00',
  '1) fixture: 100 di eccedenza, e una destinazione da 500 di totale e di rate');

-- ============================================================
-- IL RIPORTO
-- ============================================================
CREATE TEMP TABLE _r1 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 60, (SELECT dest FROM _f)) AS atto;
-- Il verbo in un'istruzione separata dall'asserzione, come in tutto il file.
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _r1));
CREATE TEMP TABLE _fondo1 AS
SELECT s.fondo_source_id AS id FROM pagamenti.sistemazioni s WHERE s.id = (SELECT atto FROM _r1);

SELECT is(
  (SELECT format('%s %s %s', round(x.importo, 2), x.stato, x.origine)
     FROM vendite.fatture_fondi_fattura_source x WHERE x.id = (SELECT id FROM _fondo1)),
  '-60.00 ASSEGNATO MANUALE',
  '2) il fondo nasce col segno del credito, ASSEGNATO, per decisione di una persona');

SELECT is(
  (SELECT string_agg(format('%s %s', round(ff.importo, 2), ff.riferimento_fattura_id), ',')
     FROM vendite.fatture_fondi_fattura ff
    WHERE ff.fattura_id = (SELECT dest FROM _f)
      AND ff.fondo_source_id = (SELECT id FROM _fondo1)),
  format('-60.00 %s', (SELECT origine FROM _f)),
  '3) il fondo e'' applicato alla destinazione, agganciato al suo atto');

SELECT is(
  (SELECT round(totale_a_pagare, 2) FROM vendite.fatture WHERE id = (SELECT dest FROM _f)),
  440.00,
  '4) il totale della destinazione scende di quanto si e'' riportato');

SELECT is(
  (SELECT round(sum(importo), 2) FROM vendite.fatture_scadenze WHERE fattura_id = (SELECT dest FROM _f)),
  440.00,
  '5) le rate seguono il totale');

SELECT is(
  (SELECT format('%s %s %s', c.data_contabile, r.data_valuta, round(r.importo, 2))
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.vendite_contabili c ON c.id = r.contabile_id
    WHERE r.fondo_source_id = (SELECT id FROM _fondo1) AND r.attivo IS TRUE),
  format('%s %s -60.00', script.fn_data_operativa(), script.fn_data_operativa()),
  '6) la distinta del riporto porta il giorno della conferma, non la data dell''origine');

SELECT is(
  round(pg_temp.disponibile((SELECT origine FROM _f)), 2), 40.00,
  '7) l''eccedenza disponibile scende subito, prima che la distinta si registri');

CREATE TEMP TABLE _troppo AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 60, (SELECT dest FROM _f)) AS atto;

SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _troppo)), 'E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE',
  '8) un secondo riporto oltre il disponibile si rifiuta');

SELECT is(
  (SELECT stato::text FROM pagamenti.sistemazioni WHERE id = (SELECT atto FROM _troppo)), 'BOZZA',
  '9) l''atto rifiutato resta in BOZZA');

-- ============================================================
-- DUE RIPORTI FRA GLI STESSI DOCUMENTI
-- ============================================================
CREATE TEMP TABLE _r2 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 30, (SELECT dest FROM _f)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _r2));

SELECT is(
  pg_temp.conti((SELECT dest FROM _f)), '410.00/410.00',
  '10) il secondo riporto si somma al primo, su totale e rate');

SELECT pagamenti.fn_annulla_sistemazione((SELECT atto FROM _r1), 'il primo era sbagliato');

SELECT is(
  (SELECT string_agg(round(ff.importo, 2)::text, ',')
     FROM vendite.fatture_fondi_fattura ff WHERE ff.fattura_id = (SELECT dest FROM _f)),
  '-30.00',
  '11) annullare il primo lascia in piedi il fondo del secondo');

SELECT is(
  pg_temp.conti((SELECT dest FROM _f)), '470.00/470.00',
  '12) totale e rate tornano a quelli del solo secondo');

SELECT pagamenti.fn_annulla_sistemazione((SELECT atto FROM _r2), 'anche il secondo');

SELECT is(
  format('%s %s', pg_temp.conti((SELECT dest FROM _f)),
                  round(pg_temp.disponibile((SELECT origine FROM _f)), 2)),
  '500.00/500.00 100.00',
  '13) annullati tutti e due, la destinazione torna com''era e l''eccedenza e'' di nuovo libera');

-- ============================================================
-- QUANDO IL RIPORTO NON SI PUO' FARE
-- ============================================================
CREATE TEMP TABLE _congelata AS
SELECT b.fattura_id AS id
  FROM dbops.fn_pgtap_crea_fattura('giro 4b congelata', 'DEFINITIVA',
                                   (SELECT billing_account_id FROM _cliente)) b;
CREATE TEMP TABLE _a14 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 10, (SELECT id FROM _congelata)) AS atto;

SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _a14)), 'E_SISTEMAZIONE_DESTINAZIONE_CONGELATA',
  '14) una destinazione congelata non riceve piu'' niente');

CREATE TEMP TABLE _altra_valuta AS
SELECT pg_temp.fx_destinazione('giro 4b altra valuta', 500) AS id;
UPDATE vendite.fatture
   SET valuta_id = (SELECT v.id FROM config.valute v
                     WHERE v.id <> (SELECT valuta_id FROM vendite.fatture WHERE id = (SELECT origine FROM _f))
                     ORDER BY v.id LIMIT 1)
 WHERE id = (SELECT id FROM _altra_valuta);

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_crea_sistemazione(%s, 'RIPORTO', 10, %s, 'x')$q$,
    (SELECT origine FROM _f), (SELECT id FROM _altra_valuta))),
  'E_SISTEMAZIONE_VALUTE_DIVERSE',
  '15) due documenti in valute diverse non si sistemano fra loro');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_crea_sistemazione(%s, 'RIPORTO', 0, %s, 'x')$q$,
    (SELECT origine FROM _f), (SELECT dest FROM _f))),
  'chk_sistemazioni_importo_positivo',
  '16) un importo a zero si rifiuta');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_crea_sistemazione(%s, 'RIPORTO', -10, %s, 'x')$q$,
    (SELECT origine FROM _f), (SELECT dest FROM _f))),
  'chk_sistemazioni_importo_positivo',
  '17) un importo negativo si rifiuta: il segno lo da'' il saldo');

CREATE TEMP TABLE _incassata AS
SELECT pg_temp.fx_destinazione('giro 4b rata incassata', 500) AS id;
SELECT pg_temp.fx_incassa((SELECT id FROM _incassata), 10,
       (SELECT min(s.id) FROM vendite.fatture_scadenze s WHERE s.fattura_id = (SELECT id FROM _incassata)));
CREATE TEMP TABLE _a18 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 10, (SELECT id FROM _incassata)) AS atto;

SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _a18)), 'E_SCADENZE_RATE_IMPEGNATE',
  '18) una destinazione con una rata gia'' incassata: il piano non si rifa''');

SELECT is(
  (SELECT format('%s %s', s.stato,
                 (SELECT count(*) FROM vendite.fatture_fondi_fattura_source x
                   WHERE x.fattura_figlia_id = (SELECT id FROM _incassata)))
     FROM pagamenti.sistemazioni s WHERE s.id = (SELECT atto FROM _a18)),
  'BOZZA 0',
  '19) non resta ne'' il fondo ne'' l''atto confermato');

CREATE TEMP TABLE _senza_totali AS
SELECT b.fattura_id AS id
  FROM dbops.fn_pgtap_crea_fattura('giro 4b senza totali', 'DRAFT',
                                   (SELECT billing_account_id FROM _cliente)) b;
UPDATE vendite.fatture SET totale_a_pagare = NULL, totale_doc = NULL
 WHERE id = (SELECT id FROM _senza_totali);
CREATE TEMP TABLE _a20 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'RIPORTO', 10, (SELECT id FROM _senza_totali)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a20));

SELECT is(
  (SELECT format('%s %s', COALESCE(f.totale_a_pagare::text, 'nessun totale'),
                 (SELECT round(sum(ff.importo), 2) FROM vendite.fatture_fondi_fattura ff WHERE ff.fattura_id = f.id))
     FROM vendite.fatture f WHERE f.id = (SELECT id FROM _senza_totali)),
  'nessun totale -10.00',
  '20) una destinazione senza totali prende il fondo, e i totali li fara'' il suo lotto');

-- ============================================================
-- LA COMPENSAZIONE
-- ============================================================
CREATE TEMP TABLE _piccola AS SELECT pg_temp.fx_destinazione('giro 4b piccola', 20) AS id;
CREATE TEMP TABLE _a21 AS
SELECT pg_temp.atto((SELECT origine FROM _f), 'COMPENSAZIONE', 50, (SELECT id FROM _piccola)) AS troppo,
       pg_temp.atto((SELECT origine FROM _f), 'COMPENSAZIONE', 5, (SELECT id FROM _senza_totali)) AS senza_totali,
       pg_temp.atto((SELECT origine FROM _f), 'COMPENSAZIONE', 20, (SELECT id FROM _piccola)) AS giusta;

SELECT is(
  pg_temp.esito_conferma((SELECT troppo FROM _a21)), 'E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE',
  '21) una compensazione oltre il residuo della destinazione si rifiuta');

SELECT is(
  pg_temp.esito_conferma((SELECT senza_totali FROM _a21)), 'E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE',
  '22) senza totali non c''e'' un residuo da coprire');

SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT giusta FROM _a21));
SELECT is(
  (SELECT stato::text FROM pagamenti.sistemazioni WHERE id = (SELECT giusta FROM _a21)), 'CONFERMATA',
  '23) entro il residuo, e fino all''ultimo centesimo, si conferma');

-- ============================================================
-- LA SORGENTE SI COPRE
-- ============================================================
CREATE TEMP TABLE _g AS
SELECT pg_temp.fx_origine('giro 4b origine che si copre')  AS origine,
       pg_temp.fx_destinazione('giro 4b riporto tenuto', 500) AS dest;
CREATE TEMP TABLE _a24 AS
SELECT pg_temp.atto((SELECT origine FROM _g), 'RIPORTO', 100, (SELECT dest FROM _g)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a24));

-- L'eccedenza sparisce per un'altra strada, e qualcuno ricalcola la destinazione.
SELECT pg_temp.fx_incassa((SELECT origine FROM _g), -100, NULL);
SELECT vendite.fn_ricalcola_totali_fattura((SELECT dest FROM _g));

SELECT is(
  (SELECT x.stato::text FROM vendite.fatture_fondi_fattura_source x
    WHERE x.fattura_figlia_id = (SELECT dest FROM _g)),
  'ASSEGNATO',
  '24) il fondo di un riporto non cade da solo: lo disfa chi annulla la sistemazione');

SELECT is(
  pg_temp.conti((SELECT dest FROM _g)), '400.00/400.00',
  '25) la destinazione tiene il suo credito');

-- Un fondo automatico e' un'altra cosa: il debito di una fattura sotto il minimo, portato
-- sulla successiva. Ha il segno della sua sorgente, e cade quando quella viene pagata.
CREATE TEMP TABLE _h AS
SELECT b.fattura_id AS origine, NULL::bigint AS dest
  FROM dbops.fn_pgtap_crea_fattura('giro 4b sorgente automatica', 'DEFINITIVA',
                                   (SELECT billing_account_id FROM _cliente)) b;
UPDATE _h SET dest = pg_temp.fx_destinazione('giro 4b figlia automatica', 500);
UPDATE vendite.fatture SET totale_a_pagare = 100 WHERE id = (SELECT origine FROM _h);

-- Il fondo come lo scrive il lotto: l'atto, la riga sulla figlia, il ricalcolo che fa
-- la riga contabile.
CREATE FUNCTION pg_temp.fx_fondo(p_sorgente bigint, p_figlia bigint, p_importo numeric, p_origine text)
RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE
  v_id bigint;
BEGIN
  INSERT INTO vendite.fatture_fondi_fattura_source
      (fattura_sorgente_id, tipo_fondo_fattura_id, importo, stato, fattura_figlia_id,
       data_assegnazione, user_assegnazione, billing_account_id, utility_id,
       tipo_doc_fiscale_id, emittente_soggetto_ruolo_id, valuta_id, origine, motivo)
  SELECT f.id, (SELECT t.id FROM vendite.tipi_fondi_fattura t WHERE t.codice_interno = 'F_F_ADD_ACC'),
         p_importo, 'ASSEGNATO', p_figlia, now(), 'pgtap', f.billing_account_id, f.utility_id,
         f.tipo_doc_fiscale_id, f.emittente_soggetto_ruolo_id, f.valuta_id,
         p_origine, CASE WHEN p_origine = 'MANUALE' THEN 'giro 4b' END
    FROM vendite.fatture f WHERE f.id = p_sorgente
  RETURNING id INTO v_id;
  INSERT INTO vendite.fatture_fondi_fattura
      (fattura_id, tipo_fondo_fattura_id, importo, riferimento_fattura_id, fondo_source_id)
  SELECT p_figlia, x.tipo_fondo_fattura_id, p_importo, p_sorgente, v_id
    FROM vendite.fatture_fondi_fattura_source x WHERE x.id = v_id;
  PERFORM vendite.fn_ricalcola_totali_fattura(p_figlia);
  PERFORM vendite.fn_genera_scadenze_fattura(p_figlia);
  RETURN v_id;
END;
$fx$;

CREATE TEMP TABLE _auto AS
SELECT pg_temp.fx_fondo((SELECT origine FROM _h), (SELECT dest FROM _h), 100, 'AUTOMATICA') AS id;
CREATE TEMP TABLE _auto_prima AS
SELECT pg_temp.conti((SELECT dest FROM _h)) AS conti,
       (SELECT count(*) FROM pagamenti.vendite_contabili_righe r
         WHERE r.fondo_source_id = (SELECT id FROM _auto)) AS righe;

SELECT pg_temp.fx_incassa((SELECT origine FROM _h), 100, NULL);
SELECT vendite.fn_ricalcola_totali_fattura((SELECT dest FROM _h));

-- Il «prima» sta nella stessa asserzione: senza, 27 e 28 passerebbero a vuoto.
SELECT is(
  (SELECT format('%s %s -> %s', p.conti, p.righe, x.stato)
     FROM _auto_prima p, vendite.fatture_fondi_fattura_source x WHERE x.id = (SELECT id FROM _auto)),
  '600.00/600.00 1 -> ANNULLATO',
  '26) un fondo automatico su una sorgente coperta cade');

SELECT is(
  (SELECT count(*)::integer FROM pagamenti.vendite_contabili_righe r
    WHERE r.fondo_source_id = (SELECT id FROM _auto)), 0,
  '27) con lui la sua riga contabile');

SELECT is(
  (SELECT count(*)::integer FROM vendite.fatture_fondi_fattura ff
    WHERE ff.fattura_id = (SELECT dest FROM _h)), 0,
  '28) ...e la riga sulla figlia');

SELECT is(
  (SELECT round(totale_a_pagare, 2) FROM vendite.fatture WHERE id = (SELECT dest FROM _h)), 500.00,
  '29) il totale torna quello della sola figlia, nello stesso ricalcolo');

-- ============================================================
-- CANCELLARE UN FONDO
-- ============================================================
-- Due fondi fra la stessa coppia di fatture: se ne cancella uno.
CREATE TEMP TABLE _k AS
SELECT pg_temp.fx_origine('giro 4b due fondi')         AS origine,
       pg_temp.fx_destinazione('giro 4b due fondi figlia', 500) AS dest;
CREATE TEMP TABLE _k1 AS
SELECT pg_temp.fx_fondo((SELECT origine FROM _k), (SELECT dest FROM _k), -60, 'MANUALE') AS id;
CREATE TEMP TABLE _k2 AS
SELECT pg_temp.atto((SELECT origine FROM _k), 'RIPORTO', 25, (SELECT dest FROM _k)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _k2));

SELECT * FROM vendite.fn_cancella_fondo_fattura((SELECT id FROM _k1));

SELECT is(
  (SELECT string_agg(round(ff.importo, 2)::text, ',')
     FROM vendite.fatture_fondi_fattura ff WHERE ff.fattura_id = (SELECT dest FROM _k)),
  '-25.00',
  '30) la cancellazione toglie solo la riga di quell''atto');

SELECT is(
  pg_temp.conti((SELECT dest FROM _k)), '475.00/475.00',
  '31) e rifa'' totale e rate');

-- ============================================================
-- UNA FATTURA COPERTA PER INTERO
-- ============================================================
CREATE TEMP TABLE _z AS
SELECT pg_temp.fx_origine('giro 4b copre tutto')       AS origine,
       pg_temp.fx_destinazione('giro 4b coperta', 80) AS dest;
CREATE TEMP TABLE _a32 AS
SELECT pg_temp.atto((SELECT origine FROM _z), 'RIPORTO', 80, (SELECT dest FROM _z)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a32));

SELECT is(
  format('%s %s', pg_temp.conti((SELECT dest FROM _z)),
         (SELECT count(*) FROM vendite.fatture_scadenze WHERE fattura_id = (SELECT dest FROM _z))),
  '0.00/0.00 0',
  '32) coperta per intero: totale a zero e nessuna rata');

SELECT pagamenti.fn_annulla_sistemazione((SELECT atto FROM _a32), 'si disfa');

SELECT is(
  pg_temp.conti((SELECT dest FROM _z)), '80.00/80.00',
  '33) l''annullo le rida'' il totale e anche le rate, che non aveva piu''');

-- ============================================================
-- UN CREDITO PIU' GRANDE DELLA FATTURA
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT pg_temp.fx_origine('giro 4b credito grande')       AS origine,
       pg_temp.fx_destinazione('giro 4b fattura piccola', 40) AS dest;
CREATE TEMP TABLE _a42 AS
SELECT pg_temp.atto((SELECT origine FROM _m), 'RIPORTO', 100, (SELECT dest FROM _m)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a42));

SELECT is(
  format('%s %s', pg_temp.conti((SELECT dest FROM _m)),
         (SELECT count(*) FROM vendite.fatture_scadenze WHERE fattura_id = (SELECT dest FROM _m))),
  '-60.00/-60.00 1',
  '34) il riporto porta il totale sotto zero, con una rata sola');

-- La numerazione pretende almeno una riga.
INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, descrizione, qta, prezzo_unitario, iva_id,
                                   competenza_dal, competenza_al)
SELECT m.dest, 1, 'giro 4b', 1, 40,
       (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
       script.fn_data_operativa(), script.fn_data_operativa()
  FROM _m m;

-- E un riepilogo che dica le righe, codice per codice (l'ottava condizione): quello
-- della fixture nasce senza codice IVA, perche' la fattura non aveva righe.
UPDATE vendite.fatture_riepiloghi_iva i
   SET iva_id = r.iva_id
  FROM vendite.fatture_righe r
 WHERE i.fattura_id = (SELECT dest FROM _m)
   AND r.fattura_id = i.fattura_id;

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'SELECT * FROM vendite.fn_assign_numero_fattura(%s)', (SELECT dest FROM _m))),
  NULL,
  '35) e il documento si numera: la natura la dice il totale del documento, non il saldo');

-- ============================================================
-- LA RIGA CONTABILE A ZERO
-- ============================================================
-- La distinta della compensazione del caso 23 fa da distinta qualunque, in bozza.
CREATE TEMP TABLE _distinta AS
SELECT s.contabile_id AS id FROM pagamenti.sistemazioni s WHERE s.id = (SELECT giusta FROM _a21);

-- La rata e' gia' coperta per intero: con l'importo a zero il suo guard non ha niente
-- da dire, e deve parlare il vincolo.
CREATE TEMP TABLE _coperta AS SELECT pg_temp.fx_destinazione('giro 4b rata coperta', 50) AS id;
CREATE TEMP TABLE _rata AS
SELECT min(s.id) AS id FROM vendite.fatture_scadenze s WHERE s.fattura_id = (SELECT id FROM _coperta);
SELECT pg_temp.fx_incassa((SELECT id FROM _coperta), 50, (SELECT id FROM _rata));

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe',
         jsonb_build_object('contabile_id', %s, 'fattura_id', %s, 'scadenza_id', %s,
                            'billing_account_id', %s, 'importo', 0,
                            'data_pagamento', script.fn_data_operativa(),
                            'stato_id', (SELECT id FROM pagamenti.vendite_contabili_righe_stati
                                          WHERE codice_interno = 'ABBINATA')))$q$,
    (SELECT id FROM _distinta), (SELECT id FROM _coperta), (SELECT id FROM _rata),
    (SELECT billing_account_id FROM _cliente))),
  'chk_vendite_contabili_righe_importo_non_zero',
  '36) una riga a zero: parla il vincolo dell''importo, non la capienza della rata');

-- ============================================================
-- LA PRENOTAZIONE DELLE FATTURE DI UN GIRO
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(
    'SELECT pagamenti.fn_prenota_fatture_distinta(-1, ARRAY[1]::bigint[])'),
  'E_CONTABILE_NON_TROVATA',
  '37) una distinta che non esiste');

-- Due fatture che nessun caso ha ancora messo in fila.
CREATE TEMP TABLE _p AS
SELECT (SELECT b.fattura_id FROM dbops.fn_pgtap_crea_fattura('giro 4b prenota uno', 'DRAFT',
                                   (SELECT billing_account_id FROM _cliente)) b) AS uno,
       (SELECT b.fattura_id FROM dbops.fn_pgtap_crea_fattura('giro 4b prenota due', 'DRAFT',
                                   (SELECT billing_account_id FROM _cliente)) b) AS due;
CREATE TEMP TABLE _lucchetti_prima AS
SELECT count(*) AS n FROM pg_catalog.pg_locks l
 WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted;

SELECT lives_ok(
  format('SELECT pagamenti.fn_prenota_fatture_distinta(%s, ARRAY[%s, %s, -1]::bigint[])',
         (SELECT id FROM _distinta), (SELECT due FROM _p), (SELECT uno FROM _p)),
  '38) la distinta vera passa, anche con un id di fattura che non esiste');

SELECT is(
  (SELECT count(*) FROM pg_catalog.pg_locks l
    WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.granted)
  - (SELECT n FROM _lucchetti_prima),
  2::bigint,
  '39) i lucchetti presi sono due, uno per fattura');

SELECT lives_ok(
  format('SELECT pagamenti.fn_prenota_fatture_distinta(%1$s, ARRAY[]::bigint[]), pagamenti.fn_prenota_fatture_distinta(%1$s, NULL)',
         (SELECT id FROM _distinta)),
  '40) l''elenco vuoto e il NULL passano');

-- ============================================================
-- I VINCOLI DELL'AGGANCIO
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$INSERT INTO vendite.fatture_fondi_fattura
         (fattura_id, tipo_fondo_fattura_id, importo, riferimento_fattura_id, fondo_source_id)
       SELECT ff.fattura_id, ff.tipo_fondo_fattura_id, ff.importo, ff.riferimento_fattura_id, ff.fondo_source_id
         FROM vendite.fatture_fondi_fattura ff WHERE ff.fattura_id = %s$q$,
    (SELECT dest FROM _k))),
  'uq_fatture_fondi_fattura_fondo_source',
  '41) un atto si applica una volta sola');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$UPDATE vendite.fatture_fondi_fattura SET fondo_source_id = -1 WHERE fattura_id = %s$q$,
    (SELECT dest FROM _k))),
  'E_PADRE_INESISTENTE',
  '42) un aggancio a un atto inesistente si rifiuta');

-- ============================================================
-- FINO ALLA REGISTRAZIONE
-- ============================================================
CREATE TEMP TABLE _s AS
SELECT pg_temp.fx_origine('giro 4b registrato')           AS origine,
       pg_temp.fx_destinazione('giro 4b registrato dest', 500) AS dest;
CREATE TEMP TABLE _a44 AS
SELECT pg_temp.atto((SELECT origine FROM _s), 'RIPORTO', 100, (SELECT dest FROM _s)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a44));

-- I riporti dello stesso giorno stanno in una distinta sola: la si registra intera.
CREATE TEMP TABLE _reg AS
SELECT r.contabile_id AS id, count(*)::integer AS righe, sum(r.importo) AS totale
  FROM pagamenti.vendite_contabili_righe r
 WHERE r.attivo IS TRUE
   AND r.contabile_id = (SELECT x.contabile_id
                           FROM pagamenti.vendite_contabili_righe x
                           JOIN pagamenti.sistemazioni s ON s.fondo_source_id = x.fondo_source_id
                          WHERE s.id = (SELECT atto FROM _a44))
 GROUP BY r.contabile_id;
SELECT p.* FROM _reg g, LATERAL pagamenti.fn_posta_contabile(g.id, g.righe, g.totale, 0, 0.00) p;

SELECT is(
  (SELECT format('%s %s', round(g.saldo, 2),
                 (SELECT x.stato FROM vendite.fatture_fondi_fattura_source x
                   WHERE x.fattura_figlia_id = (SELECT dest FROM _s)))
     FROM pagamenti.fn_get_saldo_fattura((SELECT origine FROM _s)) g),
  '0.00 ESEGUITO',
  '43) registrata la distinta del riporto, l''origine e'' a zero e il fondo e'' ESEGUITO');

SELECT vendite.fn_ricalcola_totali_fattura((SELECT dest FROM _s));
SELECT is(
  pg_temp.conti((SELECT dest FROM _s)), '400.00/400.00',
  '44) la destinazione tiene il suo credito anche dopo un ricalcolo');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_annulla_sistemazione(%s, 'troppo tardi')$q$, (SELECT atto FROM _a44))),
  'E_FONDO_NON_CANCELLABILE',
  '45) un riporto gia'' registrato non si annulla piu''');

CREATE TEMP TABLE _a47 AS
SELECT pg_temp.atto(pg_temp.fx_origine('giro 4b dopo la registrazione'), 'RIPORTO', 10,
                    (SELECT dest FROM _f)) AS atto;
SELECT * FROM pagamenti.fn_conferma_sistemazione((SELECT atto FROM _a47));

SELECT is(
  (SELECT count(*)::integer
     FROM pagamenti.vendite_contabili_righe r
     JOIN pagamenti.sistemazioni s ON s.fondo_source_id = r.fondo_source_id
    WHERE s.id = (SELECT atto FROM _a47)
      AND r.contabile_id <> (SELECT id FROM _reg)),
  1,
  '46) un riporto dello stesso giorno, a distinta registrata, va in una distinta nuova');

-- ============================================================
-- UN DOCUMENTO A TOTALE ZERO
-- ============================================================
CREATE TEMP TABLE _v AS SELECT pg_temp.fx_origine('giro 4b totale zero') AS origine;
UPDATE vendite.fatture SET totale_a_pagare = 0 WHERE id = (SELECT origine FROM _v);
CREATE TEMP TABLE _a48 AS
SELECT pg_temp.atto((SELECT origine FROM _v), 'COMPENSAZIONE', 200,
                    pg_temp.fx_destinazione('giro 4b totale zero dest', 300)) AS atto;

SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _a48)), NULL,
  '47) un documento a totale zero con un incasso addosso ha un''eccedenza, e si conferma');

-- ============================================================
-- I RIFIUTI, PER CODICE
-- ============================================================
SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _r1)), 'E_SISTEMAZIONE_NON_CONFERMABILE',
  '48) non si conferma un atto annullato');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_annulla_sistemazione(%s, 'di nuovo')$q$, (SELECT atto FROM _r1))),
  'E_SISTEMAZIONE_IMMUTABILE',
  '49) non si annulla due volte: parla l''atto terminale');

CREATE TEMP TABLE _a51 AS
SELECT pagamenti.fn_crea_sistemazione((SELECT origine FROM _f), 'COMPENSAZIONE', 5,
                                      (SELECT dest FROM _f), NULL) AS atto;
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'SELECT pagamenti.fn_annulla_sistemazione(%s, NULL)', (SELECT atto FROM _a51))),
  'E_SISTEMAZIONE_MOTIVO_OBBLIGATORIO',
  '50) non si scarta una bozza senza dire perche''');

CREATE TEMP TABLE _altro_cliente AS
SELECT fattura_id AS id FROM dbops.fn_pgtap_crea_fattura('giro 4b altro cliente', 'DRAFT');
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_crea_sistemazione(%s, 'RIPORTO', 5, %s, 'x')$q$,
    (SELECT origine FROM _f), (SELECT id FROM _altro_cliente))),
  'E_SISTEMAZIONE_DOCUMENTI_NON_ABBINABILI',
  '51) i due documenti sono dello stesso cliente');

CREATE TEMP TABLE _w AS SELECT pg_temp.fx_origine('giro 4b senza servizio') AS origine;
UPDATE vendite.fatture SET utility_id = NULL WHERE id = (SELECT origine FROM _w);
CREATE TEMP TABLE _a53 AS
SELECT pg_temp.atto((SELECT origine FROM _w), 'RIPORTO', 5, (SELECT dest FROM _f)) AS atto;
SELECT is(
  pg_temp.esito_conferma((SELECT atto FROM _a53)), 'E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE',
  '52) un documento senza il servizio non da'' un riporto');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$SELECT pagamenti.fn_crea_sistemazione(%1$s, 'RIPORTO', 5, %1$s, 'x')$q$, (SELECT origine FROM _f))),
  'E_SISTEMAZIONE_DOCUMENTI_INCOERENTI',
  '53) un documento non si riporta su se stesso');

-- ============================================================
-- CHI NON HA IL PERMESSO
-- ============================================================
DO $perm$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area(current_setting('app.current_user_id')::integer, 'pagamenti', 'LETTURA');
END $perm$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'SELECT pagamenti.fn_prenota_fatture_distinta(%s, NULL)', (SELECT id FROM _distinta))),
  'E_PERMESSO_NEGATO',
  '54) la prenotazione chiede il livello TUTTO sull''area pagamenti');

SELECT * FROM finish();
ROLLBACK;
