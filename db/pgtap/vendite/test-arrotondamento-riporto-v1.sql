-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il riporto dell'arrotondamento sul totale a pagare compensa
--   (brief-db-be-residui-fattura-numerata §4.3, §4.4, §4.6: D-RF-1, D-RF-2, D-RF-3;
--    changeSet 20261226-89 … -93)
-- ------------------------------------------------------------
-- Perche' questo file esiste
--   Il riporto serve a non accumulare lo scarto fra cio' che si chiede e cio' che
--   e' dovuto. Una fattura sola non lo mostra: il precedente e' zero, e il segno
--   sbagliato resta invisibile. Qui le fatture sono piu' d'una, di fila, nello
--   stesso ambito, e si guarda lo scarto dopo OGNI fattura.
--
-- Elenco test (plan 12):
--  La funzione del contributo
--   1) precedente piu' attuale; vuoto vale zero
--  Il riporto, un metodo per volta (dieci fatture ciascuno)
--   2) HALF_UP, 0 decimali: 10 x 10,30 chiedono 103
--   3) HALF_UP, 1 decimale: 6 x 10,03 chiedono 60,2
--   4) i quattro metodi: lo scarto non arriva mai all'unita' (mezza per gli HALF)
--   5) il saldo d'ambito e' lo scarto fra chiesto e dovuto
--   6) ogni testata: totale a pagare = documento + precedente + attuale
--   7) la fixture esercita il riporto: ci sono precedenti dei due segni
--  Il riporto puo' portare sotto zero il solo totale a pagare (D-RF-3)
--   8) UP, 0,87 poi 0,07: la seconda chiede -1, e il documento resta 0,07
--  Ricalcolare
--   9) l'ultima fattura ricalcolata non cambia
--  Il legame
--  10) attuale zero ma riporto: il legame ARROTONDAMENTO c'e'
--  11) precedente e attuale che si annullano: il legame non c'e'
--  La riga (D-RF-1)
--  12) emittente a 0 decimali: la riga resta ai centesimi, il totale a pagare e' intero
--
-- ⚠️ Il lucchetto sulla riga d'ambito non si vede da una sessione sola: la prova con
--   due sessioni e' nel §4.7 del brief.
-- ------------------------------------------------------------

BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

-- Un cliente per caso: ogni caso ha il suo ambito e parte da saldo zero.
CREATE TEMP TABLE _casi AS
SELECT v.caso, v.dec, v.metodo, c.billing_account_id, c.utility_id
  FROM (VALUES ('HU0', 0, 'HALF_UP'), ('HU1', 1, 'HALF_UP'), ('HD0', 0, 'HALF_DOWN'),
               ('UP0', 0, 'UP'), ('DN0', 0, 'DOWN'), ('NEG', 0, 'UP'),
               ('LEG', 0, 'HALF_UP'), ('RIGA', 0, 'HALF_UP')) v(caso, dec, metodo),
       LATERAL dbops.fn_pgtap_crea_cliente_ba('riporto ' || v.caso) c;

CREATE TEMP TABLE _fatture (caso text, n integer, id bigint, dovuto numeric);

-- Una fattura in bozza col suo riepilogo, poi il ricalcolo. I parametri
-- dell'azienda per l'utility si scrivono prima di ognuna: sono per azienda e
-- utility, e i casi condividono l'utility.
CREATE FUNCTION pg_temp.fattura(p_caso text, p_n integer, p_dovuto numeric) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_id bigint;
BEGIN
    UPDATE anagrafiche.emittenti_fiscali_utilities e
       SET arrotondamento_importi_dec = c.dec, metodo_arrotondamento_importi = c.metodo
      FROM _casi c, _mondo m
     WHERE c.caso = p_caso
       AND e.emittente_soggetto_ruolo_id = m.soggetto_ruolo_id
       AND e.utility_id = c.utility_id;

    INSERT INTO vendite.fatture
        (registro_id, data, emittente_soggetto_ruolo_id, billing_account_id, tasso_cambio,
         natura_doc_id, stato_doc_fiscale_id, tipo_doc_fiscale_id, valuta_id, utility_id, meta)
    SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), script.fn_data_operativa(),
           m.soggetto_ruolo_id, c.billing_account_id, 1,
           config.fn_get_natura_doc_fiscale_id('FATTURA'),
           (SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = 'DRAFT'),
           (SELECT t.id FROM config.tipi_doc_fiscale t WHERE t.attivo IS TRUE ORDER BY t.id LIMIT 1),
           (SELECT v.id FROM config.valute v ORDER BY v.id LIMIT 1),
           c.utility_id, jsonb_build_object('test_scope', 'pgtap_riporto', 'caso', p_caso, 'n', p_n)
      FROM _casi c, _mondo m
     WHERE c.caso = p_caso
    RETURNING id INTO v_id;

    INSERT INTO vendite.fatture_riepiloghi_iva (fattura_id, imponibile, imposta, arrotondamento)
    VALUES (v_id, p_dovuto, 0, 0);

    PERFORM vendite.fn_ricalcola_totali_fattura(v_id);
    INSERT INTO _fatture VALUES (p_caso, p_n, v_id, p_dovuto);
    RETURN v_id;
END;
$f$;

CREATE FUNCTION pg_temp.saldo(p_caso text) RETURNS numeric
LANGUAGE sql AS $f$
    SELECT vendite.fn_get_arrotondamento_scope(f.billing_account_id, f.utility_id, f.tipo_doc_fiscale_id,
                                               f.emittente_soggetto_ruolo_id, f.valuta_id,
                                               f.termine_pagamento_id, f.modalita_pagamento_id)
      FROM vendite.fatture f
     WHERE f.id = (SELECT x.id FROM _fatture x WHERE x.caso = p_caso ORDER BY x.n LIMIT 1)
$f$;

-- ============================================================
-- La funzione del contributo
-- ============================================================
SELECT is(
    ARRAY[vendite.fn_contributo_arrotondamento(0.30, 0.40),
          vendite.fn_contributo_arrotondamento(0.30, NULL),
          vendite.fn_contributo_arrotondamento(NULL, NULL)],
    ARRAY[0.70, 0.30, 0]::numeric[],
    '1) il contributo e'' precedente piu'' attuale, e un importo vuoto vale zero');

-- ============================================================
-- Il riporto, fatture di fila
-- ============================================================
DO $giro$
DECLARE
    v_n integer;
BEGIN
    FOR v_n IN 1..10 LOOP
        PERFORM pg_temp.fattura('HU0', v_n, 10.30);
        -- Importi diversi fra loro, compreso un documento sotto l'unita'.
        PERFORM pg_temp.fattura('HD0', v_n, (ARRAY[10.30, 7.50, 0.20, 12.49, 3.51])[1 + v_n % 5]);
        PERFORM pg_temp.fattura('UP0', v_n, (ARRAY[10.30, 7.50, 0.20, 12.49, 3.51])[1 + v_n % 5]);
        PERFORM pg_temp.fattura('DN0', v_n, (ARRAY[10.30, 7.50, 0.20, 12.49, 3.51])[1 + v_n % 5]);
    END LOOP;
    FOR v_n IN 1..6 LOOP
        PERFORM pg_temp.fattura('HU1', v_n, 10.03);
    END LOOP;
END
$giro$;

SELECT is(
    (SELECT sum(f.totale_a_pagare) FROM _fatture x JOIN vendite.fatture f ON f.id = x.id WHERE x.caso = 'HU0'),
    103::numeric,
    '2) HALF_UP a 0 decimali: dieci fatture da 10,30 chiedono 103');

SELECT is(
    (SELECT sum(f.totale_a_pagare) FROM _fatture x JOIN vendite.fatture f ON f.id = x.id WHERE x.caso = 'HU1'),
    60.2::numeric,
    '3) HALF_UP a 1 decimale: sei fatture da 10,03 chiedono 60,2');

CREATE TEMP TABLE _scarti AS
SELECT x.caso, x.n, c.metodo, power(10::numeric, -c.dec) AS unita,
       sum(f.totale_a_pagare - x.dovuto) OVER (PARTITION BY x.caso ORDER BY x.n) AS scarto
  FROM _fatture x
  JOIN _casi c ON c.caso = x.caso
  JOIN vendite.fatture f ON f.id = x.id;

SELECT is(
    (SELECT array_agg(DISTINCT s.metodo ORDER BY s.metodo)::text || ' fuori limite: '
            || count(*) FILTER (WHERE CASE WHEN s.metodo LIKE 'HALF%' THEN abs(s.scarto) > s.unita / 2
                                           ELSE abs(s.scarto) >= s.unita END)
       FROM _scarti s),
    '{DOWN,HALF_DOWN,HALF_UP,UP} fuori limite: 0',
    '4) dopo ogni fattura lo scarto sta nel limite del metodo: mezza unita'' per gli HALF, meno di una per UP e DOWN');

SELECT is(
    (SELECT string_agg(y.caso, ',' ORDER BY y.caso)
       FROM (SELECT DISTINCT ON (s.caso) s.caso, s.scarto FROM _scarti s ORDER BY s.caso, s.n DESC) y
      WHERE pg_temp.saldo(y.caso) = y.scarto),
    'DN0,HD0,HU0,HU1,UP0',
    '5) il saldo d''ambito e'' lo scarto fra chiesto e dovuto, in ogni caso');

SELECT is(
    (SELECT count(*) FILTER (WHERE f.totale_a_pagare = f.totale_doc + f.arrotondamento_precedente + f.arrotondamento_attuale)
            || '/' || count(*)
       FROM _fatture x JOIN vendite.fatture f ON f.id = x.id),
    '46/46',
    '6) ogni testata torna: totale a pagare = documento + precedente + attuale');

SELECT ok(
    (SELECT bool_or(f.arrotondamento_precedente > 0) AND bool_or(f.arrotondamento_precedente < 0)
       FROM _fatture x JOIN vendite.fatture f ON f.id = x.id),
    '7) la fixture esercita il riporto nei due versi');

-- ============================================================
-- Il riporto e il segno (D-RF-3)
-- ============================================================
SELECT pg_temp.fattura('NEG', 1, 0.87);
SELECT pg_temp.fattura('NEG', 2, 0.07);

SELECT is(
    (SELECT string_agg(trim_scale(f.totale_doc) || '->' || trim_scale(f.totale_a_pagare), ' ' ORDER BY x.n)
       FROM _fatture x JOIN vendite.fatture f ON f.id = x.id WHERE x.caso = 'NEG'),
    '0.87->1 0.07->-1',
    '8) il riporto porta sotto zero il solo totale a pagare: il documento resta positivo');

-- ============================================================
-- Ricalcolare
-- ============================================================
CREATE TEMP TABLE _prima AS
SELECT f.id, row(f.totale_a_pagare, f.arrotondamento_precedente, f.arrotondamento_attuale)::text AS testata,
       pg_temp.saldo('HU0') AS saldo
  FROM vendite.fatture f WHERE f.id = (SELECT id FROM _fatture WHERE caso = 'HU0' AND n = 10);

SELECT vendite.fn_ricalcola_totali_fattura((SELECT id FROM _prima));

SELECT is(
    (SELECT row(f.totale_a_pagare, f.arrotondamento_precedente, f.arrotondamento_attuale)::text
            || pg_temp.saldo('HU0') FROM vendite.fatture f WHERE f.id = (SELECT id FROM _prima)),
    (SELECT testata || saldo FROM _prima),
    '9) l''ultima fattura ricalcolata: stesso totale, stessa scomposizione, stesso saldo');

-- ============================================================
-- Il legame ARROTONDAMENTO
-- ============================================================
-- 10,30 chiede 10 e lascia 0,30 da chiedere; 0,70 ne chiede 1 e ha attuale zero.
SELECT pg_temp.fattura('LEG', 1, 10.30);
SELECT pg_temp.fattura('LEG', 2, 0.70);

SELECT is(
    (SELECT trim_scale(f.arrotondamento_precedente) || '/' || trim_scale(f.arrotondamento_attuale) || ' legami='
            || (SELECT count(*) FROM vendite.fn_fatture_legami(ARRAY[f.id]) l WHERE l.tipo = 'ARROTONDAMENTO')
       FROM vendite.fatture f WHERE f.id = (SELECT id FROM _fatture WHERE caso = 'LEG' AND n = 2)),
    '0.3/0 legami=1',
    '10) attuale zero ma un riporto: il legame ARROTONDAMENTO c''e''');

-- Saldo zero, poi 10,30 (lascia 0,30) e 10,00: riporto +0,30, attuale -0,30.
SELECT pg_temp.fattura('LEG', 3, 10.30);
SELECT pg_temp.fattura('LEG', 4, 10.00);

SELECT is(
    (SELECT trim_scale(f.arrotondamento_precedente) || '/' || trim_scale(f.arrotondamento_attuale) || ' legami='
            || (SELECT count(*) FROM vendite.fn_fatture_legami(ARRAY[f.id]) l WHERE l.tipo = 'ARROTONDAMENTO')
       FROM vendite.fatture f WHERE f.id = (SELECT id FROM _fatture WHERE caso = 'LEG' AND n = 4)),
    '0.3/-0.3 legami=0',
    '11) precedente e attuale che si annullano: nessun contributo, nessun legame');

-- ============================================================
-- La riga (D-RF-1)
-- ============================================================
SELECT pg_temp.fattura('RIGA', 1, 1000.33);

INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, descrizione, qta, prezzo_unitario,
                                   competenza_dal, competenza_al)
SELECT id, 1, 'Riga di prova', 1, 1000.33, script.fn_data_operativa(), script.fn_data_operativa()
  FROM _fatture WHERE caso = 'RIGA';

SELECT is(
    (SELECT trim_scale(r.imponibile_riga) || '/' || trim_scale(f.totale_a_pagare)
       FROM vendite.fatture_righe r JOIN vendite.fatture f ON f.id = r.fattura_id
      WHERE f.id = (SELECT id FROM _fatture WHERE caso = 'RIGA')),
    '1000.33/1000',
    '12) emittente a 0 decimali: la riga resta ai centesimi, intero e'' solo il totale a pagare');

SELECT * FROM finish();
ROLLBACK;
