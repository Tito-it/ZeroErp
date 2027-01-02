-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le letture delle fatture dell'area clienti: i totali, l'elenco coi
--   filtri, il dettaglio.
-- Oggetti: shop.fn_fatture_totali, shop.fn_fatture, shop.fn_fattura (da
--   shop.fn_fatture_del_cliente, shop.fn_fatture_rate, shop.fn_stato_pagamento,
--   shop.fn_fattura_componi); vendite.fatture.valuta_id obbligatoria.
-- ChangeSet: 20_code/shop/20261230-35; 00_schema/vendite/20261230-33.
-- Brief: brief-area-clienti-fatture-e-saldi §7, §10.6.
--
-- Gira come l'applicazione (runner di default). Il cliente e il suo conto li
-- costruisce dbops.fn_pgtap_crea_mondo_negozio; le fatture le scrive
-- l'operatore, poi dbops.fn_pgtap_fattura_inviata le rende inviate. Ogni caso
-- e' costruito qui: nessuno si prova sui dati che ci sono.
--
-- Le fatture del cliente, con la data (giorni da oggi) e che cosa provano:
--   F_A     -40  300: due rate, la prima pagata, la seconda scaduta in parte
--   F_B     -10  120: una rata che scade fra venti giorni; ha la modalita'
--   F_C      -5   80: chiusa da un fondo, una compensazione e un movimento
--                     senza centro, senza denaro
--   F_NC     -3  -40: nota di credito, ancora a credito
--   F_SENZA  -2   10: senza rate
--   F_USD    -1   70: in dollari, con la rata che scade oggi
--   F_NON    oggi 999: emessa, non inviata. F_BOZZA: in bozza.
--   F_ALTRO: di un altro cliente, inviata.
--
-- Elenco test (plan 27):
--   I totali
--    1) la data a cui valgono e' la data operativa
--    2) due valute, due voci: da pagare, scaduto, a credito
--    3) la nota di credito non scala il dovuto: sta in «a credito»
--   L'elenco
--    4) tutte, dalla piu' recente: sei, senza la non inviata, la bozza e quella di un altro
--    5) da pagare: quelle con un residuo da pagare
--    6) scadute: la sola con dello scaduto
--    7) il filtro insieme al periodo, estremi compresi
--    8) una pagina di due righe saltandone una: il conto resta quello di tutte
--    9) senza dire il filtro valgono tutte, e il filtro si legge anche minuscolo
--   10) un filtro che non c'e': E_PARAMETRO_INVALIDO
--   La riga
--   11) due rate, una pagata e una scaduta in parte: totale, residuo, scaduto,
--       scadenza, stato
--   12) la rata non ancora scaduta: da pagare, con la sua scadenza
--   13) con la modalita' di pagamento la descrizione arriva; senza, manca e non e' un errore
--   14) chiusa da un fondo e da una compensazione: pagata
--   15) la nota di credito: a credito, col residuo negativo
--   16) senza rate: la scadenza manca, ed e' da pagare
--   17) la rata che scade oggi non e' scaduta
--   18) la fornitura e la valuta della riga
--   Il dettaglio
--   19) le rate, una per una: quante, importo, pagato, residuo, stato
--   20) il denaro arrivato: due pagamenti, e la loro somma e' l'incassato della base dei saldi
--   21) fondo, compensazione e movimento senza centro non sono pagamenti: stanno
--       negli altri regolamenti, col tipo
--   22) la riga del dettaglio e' quella dell'elenco, piu' i sette campi del dettaglio
--   23) «in lavorazione» non esce, ne' dall'elenco ne' dal dettaglio
--   Chi non la legge
--   24) non inviata, in bozza, di un altro, inesistente, senza id: E_FATTURA_NON_TROVATA
--   25) un operatore: nessuna riga, nessun totale, E_FATTURA_NON_TROVATA
--   Il PDF
--   26) senza una stampa la riga dice che non c'e', col motivo; con la stampa c'e'
--   La valuta
--   27) vendite.fatture.valuta_id e' obbligatoria
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(27);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_altro AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('fatture cliente altro');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('fatture cliente');
GRANT SELECT ON t_mondo, t_altro TO PUBLIC;

CREATE TEMP TABLE t_oggi AS SELECT script.fn_data_operativa() AS oggi;
GRANT SELECT ON t_oggi TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- Le fatture che i casi nominano: K = quale, id.
CREATE TEMP TABLE t_doc (k text PRIMARY KEY, id bigint);
GRANT SELECT ON t_doc TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.doc(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT id FROM t_doc WHERE k = p_k $$;

-- La fattura di un altro cliente, di un'altra azienda, inviata.
DO $fx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_altro)); END $fx$;
INSERT INTO t_doc
SELECT 'F_ALTRO', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('fatture altro', 'EMESSA', (SELECT billing_account_id FROM t_altro),
                                   p_totale_a_pagare => 55) f;
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.doc('F_ALTRO')); END $fx$;

-- Le fatture del cliente: nascono in bozza, ricevono data, natura, valuta e
-- modalita', poi vengono emesse.
SELECT pg_temp.operatore();
CREATE TEMP TABLE t_piano (k text PRIMARY KEY, giorni integer, totale numeric, natura text, valuta text, modalita boolean);
INSERT INTO t_piano VALUES
    ('F_A',     -40, 300, 'FATTURA',      NULL,  false),
    ('F_B',     -10, 120, 'FATTURA',      NULL,  true),
    ('F_C',      -5,  80, 'FATTURA',      NULL,  false),
    ('F_NC',     -3, -40, 'NOTA_CREDITO', NULL,  false),
    ('F_SENZA',  -2,  10, 'FATTURA',      NULL,  false),
    ('F_USD',    -1,  70, 'FATTURA',      'USD', false),
    ('F_NON',     0, 999, 'FATTURA',      NULL,  false),
    ('F_BOZZA',   0,  11, 'FATTURA',      NULL,  false);

DO $fx$
DECLARE
    p    record;
    v_id bigint;
BEGIN
    FOR p IN SELECT * FROM t_piano WHERE natura = 'FATTURA' ORDER BY giorni, k LOOP
        SELECT f.fattura_id INTO v_id
          FROM dbops.fn_pgtap_crea_fattura('fatture ' || p.k, 'DRAFT',
                                           (SELECT billing_account_id FROM t_mondo),
                                           p_totale_a_pagare => p.totale) f;
        INSERT INTO t_doc VALUES (p.k, v_id);
    END LOOP;
END
$fx$;

-- La nota di credito nasce a mano: la natura di una fattura non cambia dopo la
-- nascita, e il builder scrive solo fatture. Il resto lo prende da F_A.
WITH nc AS (
    INSERT INTO vendite.fatture
        (registro_id, data, emittente_soggetto_ruolo_id, billing_account_id, tipo_doc_fiscale_id,
         valuta_id, utility_id, natura_doc_id, totale_a_pagare, meta)
    SELECT f.registro_id, f.data, f.emittente_soggetto_ruolo_id, f.billing_account_id, f.tipo_doc_fiscale_id,
           f.valuta_id, f.utility_id,
           (SELECT n.id FROM config.nature_doc_fiscale n WHERE n.codice_interno = p.natura),
           p.totale, f.meta
      FROM t_piano p, vendite.fatture f
     WHERE p.natura = 'NOTA_CREDITO'
       AND f.id = pg_temp.doc('F_A')
    RETURNING id
)
INSERT INTO t_doc SELECT 'F_NC', nc.id FROM nc;

UPDATE vendite.fatture f
   SET data = (SELECT oggi FROM t_oggi) + p.giorni,
       valuta_id = COALESCE((SELECT v.id FROM config.valute v WHERE v.codice = p.valuta), f.valuta_id),
       modalita_pagamento_id = CASE WHEN p.modalita
                                    THEN (SELECT mp.id FROM config.modalita_pagamento mp ORDER BY mp.id LIMIT 1) END
  FROM t_piano p JOIN t_doc d ON d.k = p.k
 WHERE f.id = d.id;

-- Le rate, prima dell'emissione. F_SENZA non ne ha.
DELETE FROM vendite.fatture_scadenze s USING t_doc d WHERE s.fattura_id = d.id AND d.k <> 'F_ALTRO';
INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo)
SELECT pg_temp.doc(v.k), v.rata, (SELECT oggi FROM t_oggi) + v.giorni, v.importo
  FROM (VALUES ('F_A',   1, -30, 100),
               ('F_A',   2,  -5, 200),
               ('F_B',   1,  20, 120),
               ('F_C',   1,  -1,  80),
               ('F_NC',  1,  -1, -40),
               ('F_USD', 1,   0,  70),
               ('F_NON', 1, -20, 999)) AS v(k, rata, giorni, importo);

DO $fx$
DECLARE
    d record;
BEGIN
    FOR d IN SELECT t.k, t.id FROM t_doc t JOIN t_piano p ON p.k = t.k WHERE t.k <> 'F_BOZZA' ORDER BY p.giorni, t.k LOOP
        -- Per uscire dalla bozza la fattura vuole indirizzi e intestazione
        -- congelati, come li scrive la pipeline prima di emettere.
        PERFORM vendite.fn_snapshot_indirizzi_fattura(d.id);
        PERFORM vendite.fn_snapshot_intestazione_fattura(d.id);
        PERFORM dbops.fn_pgtap_porta_a_stato('vendite.fatture'::regclass, d.id, 'EMESSA');
        IF d.k <> 'F_NON' THEN
            PERFORM dbops.fn_pgtap_fattura_inviata(d.id);
        END IF;
    END LOOP;
END
$fx$;

-- I movimenti: il denaro, un fondo, una compensazione, uno senza centro.
CREATE OR REPLACE FUNCTION pg_temp.movimento(p_k text, p_rata integer, p_centro text, p_importo numeric) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
        jsonb_strip_nulls(jsonb_build_object(
            'fattura_id', pg_temp.doc(p_k),
            'billing_account_id', (SELECT billing_account_id FROM t_mondo),
            'scadenza_id', (SELECT s.id FROM vendite.fatture_scadenze s
                             WHERE s.fattura_id = pg_temp.doc(p_k) AND s.numero_rata = p_rata),
            'centro_riscossione_id', (SELECT c.id FROM pagamenti.centri_riscossione c
                                       WHERE c.codice_interno = p_centro ORDER BY c.id LIMIT 1),
            'data_effettiva', (SELECT oggi FROM t_oggi),
            'data_registrazione', (SELECT oggi FROM t_oggi),
            'importo', p_importo)));
END $$;

DO $fx$ BEGIN
    PERFORM pg_temp.movimento('F_A', 1, 'BANCA', 100);
    PERFORM pg_temp.movimento('F_A', 2, 'BANCA', 50);
    PERFORM pg_temp.movimento('F_C', 1, 'FONDI_FATTURA', 50);
    PERFORM pg_temp.movimento('F_C', 1, 'COMPENSAZIONI', 20);
    -- Senza centro di riscossione: il modello lo ammette, ed e' il tipo ALTRO.
    PERFORM pg_temp.movimento('F_C', 1, NULL, 10);
END $fx$;

-- La fixture e' quella attesa: nove fatture, sette rate, cinque movimenti.
-- L'incassato di F_A come lo dice la base dei saldi, letto dall'operatore.
CREATE TEMP TABLE t_base AS
SELECT (SELECT count(*) FROM t_doc) AS fatture,
       (SELECT count(*) FROM vendite.fatture_scadenze s JOIN t_doc d ON d.id = s.fattura_id WHERE d.k <> 'F_ALTRO') AS rate,
       (SELECT count(*) FROM pagamenti.vendite_movimenti m JOIN t_doc d ON d.id = m.fattura_id) AS movimenti,
       (SELECT round(s.incassato, 2) FROM pagamenti.fn_get_saldi_fatture(ARRAY[pg_temp.doc('F_A')]) s) AS incassato_a,
       (SELECT mp.descrizione FROM config.modalita_pagamento mp ORDER BY mp.id LIMIT 1) AS modalita;
GRANT SELECT ON t_base TO PUBLIC;
DO $fx$ BEGIN
    IF (SELECT format('%s|%s|%s', fatture, rate, movimenti) FROM t_base) <> '9|7|5' THEN
        RAISE EXCEPTION 'fixture: attese 9 fatture, 7 rate, 5 movimenti; avute %',
            (SELECT format('%s|%s|%s', fatture, rate, movimenti) FROM t_base);
    END IF;
END $fx$;

-- L'elenco che il cliente legge: 'chiavi in ordine|totale_righe'.
CREATE OR REPLACE FUNCTION pg_temp.elenco(p_filtro text DEFAULT 'TUTTE', p_dal date DEFAULT NULL, p_al date DEFAULT NULL,
                                          p_limite integer DEFAULT 50, p_salta integer DEFAULT 0) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s',
                  coalesce((SELECT string_agg(d.k, ',' ORDER BY r.n)
                              FROM jsonb_array_elements(e.j -> 'righe') WITH ORDINALITY r(riga, n)
                              JOIN t_doc d ON d.id = (r.riga ->> 'fattura_id')::bigint), '-'),
                  e.j ->> 'totale_righe')
      FROM (SELECT shop.fn_fatture(p_limite, p_salta, p_filtro, p_dal, p_al) AS j) e
$$;

-- La riga di una fattura nell'elenco.
CREATE OR REPLACE FUNCTION pg_temp.riga(p_k text) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT r.riga
      FROM jsonb_array_elements(shop.fn_fatture(200, 0) -> 'righe') r(riga)
     WHERE (r.riga ->> 'fattura_id')::bigint = pg_temp.doc(p_k)
$$;

-- I campi di pagamento di una riga: 'totale|residuo|scaduto|giorni alla scadenza|stato'.
CREATE OR REPLACE FUNCTION pg_temp.pagamento(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s|%s', r ->> 'totale', r ->> 'residuo', r ->> 'scaduto',
                  coalesce(((r ->> 'scadenza')::date - (SELECT oggi FROM t_oggi))::text, '-'),
                  r ->> 'stato_pagamento')
      FROM (SELECT pg_temp.riga(p_k) AS r) x
$$;

-- ============================================================
-- I totali
-- ============================================================
SELECT pg_temp.cliente();

SELECT is((shop.fn_fatture_totali() ->> 'alla_data')::date, (SELECT oggi FROM t_oggi),
          '1) i totali valgono alla data operativa');

SELECT is(
    (SELECT string_agg(format('%s %s %s %s', v ->> 'valuta_codice', v ->> 'da_pagare', v ->> 'scaduto', v ->> 'a_credito'),
                       ' / ' ORDER BY n)
       FROM jsonb_array_elements(shop.fn_fatture_totali() -> 'valute') WITH ORDINALITY x(v, n)),
    'EUR 280.00 150.00 40.00 / USD 70.00 0.00 0.00',
    '2) due valute, due voci: da pagare, scaduto, a credito');

SELECT is(
    (SELECT (v ->> 'da_pagare')::numeric
       FROM jsonb_array_elements(shop.fn_fatture_totali() -> 'valute') x(v)
      WHERE v ->> 'valuta_codice' = 'EUR'),
    (SELECT sum(GREATEST((pg_temp.riga(k) ->> 'residuo')::numeric, 0))
       FROM unnest(ARRAY['F_A', 'F_B', 'F_C', 'F_SENZA']) k),
    '3) la nota di credito non scala il dovuto: il da pagare e'' la somma delle sole fatture da pagare');

-- ============================================================
-- L'elenco
-- ============================================================
SELECT is(pg_temp.elenco(), 'F_USD,F_SENZA,F_NC,F_C,F_B,F_A|6',
          '4) tutte, dalla piu'' recente: sei, senza la non inviata, la bozza e quella di un altro');

SELECT is(pg_temp.elenco('DA_PAGARE'), 'F_USD,F_SENZA,F_B,F_A|4',
          '5) da pagare: quelle con un residuo da pagare');

SELECT is(pg_temp.elenco('SCADUTE'), 'F_A|1', '6) scadute: la sola con dello scaduto');

SELECT is((SELECT pg_temp.elenco('DA_PAGARE', oggi - 10, oggi - 2) FROM t_oggi), 'F_SENZA,F_B|2',
          '7) il filtro insieme al periodo, estremi compresi');

SELECT is(pg_temp.elenco('TUTTE', NULL, NULL, 2, 1), 'F_SENZA,F_NC|6',
          '8) una pagina di due righe saltandone una: il conto resta quello di tutte');

SELECT is(pg_temp.elenco(NULL) || ' ' || pg_temp.elenco(' scadute '), 'F_USD,F_SENZA,F_NC,F_C,F_B,F_A|6 F_A|1',
          '9) senza dire il filtro valgono tutte, e il filtro si legge anche minuscolo');

SELECT is(pg_temp.codice($$SELECT shop.fn_fatture(50, 0, 'PAGATE')$$), 'E_PARAMETRO_INVALIDO',
          '10) un filtro che non c''e'': E_PARAMETRO_INVALIDO');

-- ============================================================
-- La riga
-- ============================================================
SELECT is(pg_temp.pagamento('F_A'), '300.00|150.00|150.00|-5|SCADUTA',
          '11) due rate, una pagata e una scaduta in parte: la scadenza e'' quella della rata aperta');

SELECT is(pg_temp.pagamento('F_B'), '120.00|120.00|0.00|20|DA_PAGARE',
          '12) la rata non ancora scaduta: da pagare, con la sua scadenza');

SELECT is(
    format('%s|%s|%s', pg_temp.riga('F_B') ->> 'modalita_pagamento',
           pg_temp.riga('F_A') ? 'modalita_pagamento', coalesce(pg_temp.riga('F_A') ->> 'modalita_pagamento', '-')),
    (SELECT format('%s|t|-', modalita) FROM t_base),
    '13) con la modalita'' di pagamento la descrizione arriva; senza, il campo e'' vuoto e non e'' un errore');

SELECT is(pg_temp.pagamento('F_C'), '80.00|0.00|0.00|-1|PAGATA',
          '14) chiusa da un fondo e da una compensazione: pagata, e la scadenza e'' l''ultima rata');

SELECT is(pg_temp.pagamento('F_NC') || '|' || (pg_temp.riga('F_NC') ->> 'natura'),
          '-40.00|-40.00|0.00|-1|A_CREDITO|NOTA_CREDITO',
          '15) la nota di credito: a credito, col residuo negativo');

SELECT is(pg_temp.pagamento('F_SENZA'), '10.00|10.00|0.00|-|DA_PAGARE',
          '16) senza rate: la scadenza manca, ed e'' da pagare');

SELECT is(pg_temp.pagamento('F_USD'), '70.00|70.00|0.00|0|DA_PAGARE',
          '17) la rata che scade oggi non e'' scaduta');

SELECT is(
    (SELECT format('%s|%s|%s|%s', (r ->> 'cliente_id')::bigint = (SELECT cliente_id FROM t_mondo),
                   r ->> 'utility_descrizione' IS NOT NULL, r ->> 'valuta_codice', r ->> 'numero' IS NOT NULL)
       FROM (SELECT pg_temp.riga('F_USD') AS r) x),
    't|t|USD|t',
    '18) la riga porta il cliente, la fornitura, la valuta e il numero');

-- ============================================================
-- Il dettaglio
-- ============================================================
SELECT is(
    (SELECT string_agg(format('%s/%s %s %s %s %s', t ->> 'numero_rata', t ->> 'rate_totali', t ->> 'importo',
                              t ->> 'pagato', t ->> 'residuo', t ->> 'stato'), ' · ' ORDER BY n)
       FROM jsonb_array_elements(shop.fn_fattura(pg_temp.doc('F_A')) -> 'rate') WITH ORDINALITY x(t, n)),
    '1/2 100.00 100.00 0.00 PAGATA · 2/2 200.00 50.00 150.00 SCADUTA',
    '19) le rate, una per una: quante, importo, pagato, residuo, stato');

SELECT is(
    (SELECT format('%s|%s|%s', count(*), sum((p ->> 'importo')::numeric),
                   string_agg(p ->> 'numero_rata', ',' ORDER BY p ->> 'numero_rata'))
       FROM jsonb_array_elements(shop.fn_fattura(pg_temp.doc('F_A')) -> 'pagamenti') x(p)),
    (SELECT format('2|%s|1,2', incassato_a) FROM t_base),
    '20) il denaro arrivato: due pagamenti, e la loro somma e'' l''incassato della base dei saldi');

SELECT is(
    (SELECT format('%s|%s', jsonb_array_length(f -> 'pagamenti'),
                   (SELECT string_agg(format('%s %s', a ->> 'tipo', a ->> 'importo'), ',' ORDER BY a ->> 'tipo')
                      FROM jsonb_array_elements(f -> 'altri_regolamenti') y(a)))
       FROM (SELECT shop.fn_fattura(pg_temp.doc('F_C')) AS f) x),
    '0|ALTRO 10.00,COMPENSAZIONE 20.00,FONDO 50.00',
    '21) fondo, compensazione e movimento senza centro non sono pagamenti: altri regolamenti, col tipo');

SELECT is(
    (SELECT format('%s|%s',
                   (f - ARRAY['imponibile', 'imposta', 'totale_documento', 'riepilogo_iva', 'rate',
                              'pagamenti', 'altri_regolamenti']) = pg_temp.riga('F_A'),
                   f ?& ARRAY['imponibile', 'imposta', 'totale_documento', 'riepilogo_iva', 'rate',
                              'pagamenti', 'altri_regolamenti'])
       FROM (SELECT shop.fn_fattura(pg_temp.doc('F_A')) AS f) x),
    't|t',
    '22) la riga del dettaglio e'' quella dell''elenco, piu'' i sette campi del dettaglio');

SELECT is(
    (SELECT (pg_temp.riga('F_A')::text || shop.fn_fattura(pg_temp.doc('F_A'))::text
             || shop.fn_fatture_totali()::text) ~ 'lavorazione'),
    false,
    '23) «in lavorazione» non esce, ne'' dall''elenco ne'' dal dettaglio ne'' dai totali');

-- ============================================================
-- Chi non la legge
-- ============================================================
SELECT is(
    (SELECT string_agg(pg_temp.codice(format('SELECT shop.fn_fattura(%s)', coalesce(v.id::text, 'NULL'))), ' ' ORDER BY v.n)
       FROM (VALUES (1, pg_temp.doc('F_NON')), (2, pg_temp.doc('F_BOZZA')), (3, pg_temp.doc('F_ALTRO')),
                    (4, -1::bigint), (5, NULL::bigint)) AS v(n, id)),
    'E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA',
    '24) non inviata, in bozza, di un altro, inesistente, senza id: E_FATTURA_NON_TROVATA, uguale');

SELECT pg_temp.operatore();
SELECT is(
    format('%s|%s|%s', pg_temp.elenco(), jsonb_array_length(shop.fn_fatture_totali() -> 'valute'),
           pg_temp.codice(format('SELECT shop.fn_fattura(%s)', pg_temp.doc('F_A')))),
    '-|0|0|E_FATTURA_NON_TROVATA',
    '25) un operatore: nessuna riga, nessun totale, E_FATTURA_NON_TROVATA');

-- ============================================================
-- Il PDF
-- ============================================================
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_pdf_prima AS
SELECT format('%s|%s', r ->> 'pdf_disponibile', r ->> 'pdf_motivo_key') AS v FROM (SELECT pg_temp.riga('F_B') AS r) x;
GRANT SELECT ON t_pdf_prima TO PUBLIC;

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_crea_stampa('FATTURA'::varchar, pg_temp.doc('F_B'), NULL,
                                       (SELECT emittente_fiscale_id FROM t_mondo), 'FATTURA_VENDITA'::varchar);
END $fx$;

SELECT pg_temp.cliente();
SELECT is(
    (SELECT v FROM t_pdf_prima) || ' → '
    || (SELECT format('%s|%s', r ->> 'pdf_disponibile', coalesce(r ->> 'pdf_motivo_key', '-'))
          FROM (SELECT pg_temp.riga('F_B') AS r) x),
    'false|shop.documenti.pdf_reason.non_disponibile → true|-',
    '26) senza una stampa la riga dice che il PDF non c''e'', col motivo; con la stampa c''e''');

-- ============================================================
-- La valuta
-- ============================================================
SELECT col_not_null('vendite', 'fatture', 'valuta_id', '27) vendite.fatture.valuta_id e'' obbligatoria');

SELECT * FROM finish();
ROLLBACK;
