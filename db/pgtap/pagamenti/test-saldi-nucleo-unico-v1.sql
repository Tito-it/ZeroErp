-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: i saldi di rata e documento dalle stesse righe, il verso contrario senza
--       rata, e l'eccedenza in una sede sola
--       (changeSet 20261214-91 · -92 · -93 · -94 · -95 · -96)
--
-- Elenco test (plan 19):
--  1) Riferimenti costruiti e a catalogo
--  2) ⭐ Verso contrario REGISTRATO senza rata: lo prende la rata pagata oltre il dovuto
--  3) ⭐ ...e DICHIARATO la rata da' la stessa risposta: i due stadi hanno una regola
--  4) Due rate oltre il dovuto: dalla piu' vecchia, e il resto sulla prima
--  5) L'incassato senza rata che non si divide esatto: la somma delle rate tiene
--  6) Movimenti senza rata che si annullano: cassa e traccia restano sulla prima rata
--  7) ⭐ Documento = somma delle rate, su tutte e quattro le colonne, per ogni caso
--  8) La porta a un documento e il nucleo per insiemi danno gli stessi numeri
--  9) La riga esclusa esce dal dichiarato, dalla porta e dal nucleo
-- 10) ⭐ Totale a zero con un residuo: e' eccedenza, ed e' nell'elenco
-- 11) Totale mancante: nessuna eccedenza, e fuori dall'elenco
-- 12) Il verso: CLIENTE col residuo negativo, AZIENDA col positivo
-- 13) ⭐ eccedenza_cliente e' la posizione NETTA, coi segni opposti
-- 14) Una decisione in lavorazione riduce la parte disponibile
-- 15) ⭐ ...e un incasso dichiarato, nel verso opposto, non la riapre
-- 16) Un fondo ASSEGNATO senza riga la riduce
-- 17) ⭐ ...e quando ha la sua riga non si toglie due volte
-- 18) Il residuo della sorgente restituisce la quota del suo fondo, e solo quella
-- 19) Le funzioni dei saldi sono STABLE e INVOKER
--
-- Scopo:
--  - ogni caso e' COSTRUITO: azienda, cliente, fatture, rate, movimenti e righe;
--  - i test 2 e 3 vanno letti insieme: la rata deve dare la stessa risposta prima e
--    dopo la registrazione della distinta;
--  - il test 7 e' l'invariante che regge tutto il resto, e gira su tutti i casi.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(19);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('saldi nucleo unico') c;

CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                       AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                      AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                              AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                           AS valuta_id,
       (SELECT id FROM vendite.tipi_fondi_fattura WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_fondo_id,
       m.soggetto_ruolo_id                                                          AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1) AS centro_banca_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                  AS stato_abbinata_id
  FROM _mondo m;

-- Una fattura per caso:
--   REG  verso contrario registrato          DIC  lo stesso, dichiarato
--   DUE  due rate oltre il dovuto            ARR  incassato che non si divide esatto
--   ANN  movimenti che si annullano          ZER  totale a zero
--   NUL  totale mancante                     NEG  documento a credito, pagato troppo
--   ECC  eccedenza con decisioni in corso
CREATE TEMP TABLE tmp_fatture AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, v.totale,
         jsonb_build_object('test_scope', 'pgtap_saldi_nucleo_unico', 'caso', v.caso)
    FROM tmp_refs r,
         (VALUES ('REG', 100.00), ('DIC', 100.00), ('DUE', 100.00), ('ARR', 30.00),
                 ('ANN', 100.00), ('ZER', 0.00), ('NUL', NULL), ('NEG', -100.00),
                 ('ECC', 100.00)) AS v(caso, totale)
  RETURNING id, meta ->> 'caso' AS caso
)
SELECT * FROM ins;

CREATE TEMP TABLE tmp_rate AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT f.id, v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('rata', v.caso || v.n)
    FROM (VALUES ('REG', 1, 50.00), ('REG', 2, 50.00),
                 ('DIC', 1, 50.00), ('DIC', 2, 50.00),
                 ('DUE', 1, 30.00), ('DUE', 2, 30.00), ('DUE', 3, 40.00),
                 ('ARR', 1, 10.00), ('ARR', 2, 10.00), ('ARR', 3, 10.00),
                 ('ANN', 1, 60.00), ('ANN', 2, 40.00),
                 ('NEG', 1, -60.00), ('NEG', 2, -40.00),
                 ('ECC', 1, 100.00)) AS v(caso, n, importo)
    JOIN tmp_fatture f ON f.caso = v.caso
  RETURNING id, fattura_id, meta ->> 'rata' AS etichetta
)
SELECT * FROM ins;

-- I movimenti: l'app li legge soltanto, li scrive la fixture.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti'::regclass,
    jsonb_build_object('fattura_id', f.id,
                       'billing_account_id', r.billing_account_id,
                       'scadenza_id', (SELECT t.id FROM tmp_rate t WHERE t.etichetta = v.rata),
                       'centro_riscossione_id', CASE WHEN v.cassa THEN r.centro_banca_id END,
                       'data_effettiva', script.fn_data_operativa(),
                       'data_registrazione', script.fn_data_operativa(),
                       'importo', v.importo))
  FROM tmp_refs r,
       (VALUES ('REG', 'REG2',  80.00, true),  ('REG', NULL, -20.00, true),
               ('DIC', 'DIC2',  80.00, true),
               ('DUE', 'DUE1',  40.00, true),  ('DUE', 'DUE2', 50.00, true),
               ('DUE', NULL,   -45.00, true),
               ('ARR', NULL,    10.00, true),  ('ARR', NULL,   20.00, false),
               ('ANN', NULL,    50.00, true),  ('ANN', NULL,  -50.00, false),
               ('ZER', NULL,    40.00, true),
               ('NUL', NULL,    40.00, true),
               ('NEG', NULL,  -150.00, true),
               ('ECC', NULL,   200.00, true)) AS v(caso, rata, importo, cassa)
  JOIN tmp_fatture f ON f.caso = v.caso; END $fx$;

CREATE TEMP TABLE tmp_distinta AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', 'pgtap_saldi_nucleo_unico'),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

-- Una riga in lavorazione senza rata. Forzata: il caso e' il saldo, non la capienza.
CREATE FUNCTION pg_temp.dichiara(p_caso text, p_importo numeric, p_fondo bigint DEFAULT NULL)
RETURNS bigint LANGUAGE sql AS $$
  SELECT (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
             'contabile_id', (SELECT contabile_id FROM tmp_distinta),
             'data_pagamento', script.fn_data_operativa(),
             'importo', p_importo,
             'fattura_id', (SELECT id FROM tmp_fatture WHERE caso = p_caso),
             'billing_account_id', r.billing_account_id,
             'stato_id', r.stato_abbinata_id,
             'fondo_source_id', p_fondo,
             'forzata', true)) ->> 'id')::bigint
    FROM tmp_refs r
$$;

-- Una colonna delle rate di un caso, in ordine, a due decimali.
CREATE FUNCTION pg_temp.rate(p_caso text, p_colonna text)
RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(round((to_jsonb(k) ->> p_colonna)::numeric, 2)::text, ' | ' ORDER BY r.etichetta)
    FROM pagamenti.fn_get_saldi_rate(ARRAY(SELECT t.id FROM tmp_rate t WHERE t.etichetta LIKE p_caso || '%')) k
    JOIN tmp_rate r ON r.id = k.scadenza_id
$$;

CREATE FUNCTION pg_temp.eccedenza(p_caso text)
RETURNS TABLE(saldo numeric, eccedenza numeric, disponibile numeric, chi text) LANGUAGE sql AS $$
  SELECT e.saldo, e.eccedenza, e.eccedenza_disponibile, e.chi_e_in_credito
    FROM pagamenti.fn_get_eccedenze_fatture(ARRAY[(SELECT id FROM tmp_fatture WHERE caso = p_caso)]) e
$$;

SELECT ok(
  (SELECT num_nulls(registro_id, billing_account_id, utility_id, tipo_doc_fiscale_id, valuta_id,
                    tipo_fondo_id, centro_banca_id, stato_abbinata_id) = 0 FROM tmp_refs)
  AND (SELECT count(*) = 9 FROM tmp_fatture)
  AND (SELECT count(*) = 15 FROM tmp_rate),
  '1) Riferimenti costruiti e a catalogo'
);

-- ============================================================
-- 2-4) Il verso contrario senza rata
-- ============================================================
SELECT is(
  pg_temp.rate('REG', 'saldo'), '50.00 | -10.00',
  '2) Un rimborso di 20 registrato senza rata toglie l''eccesso dalla rata 2, non riapre la 1'
);

SELECT pg_temp.dichiara('DIC', -20.00);

SELECT is(
  (SELECT string_agg(round(k.saldo - k.in_lavorazione, 2)::text, ' | ' ORDER BY r.etichetta)
     FROM pagamenti.fn_get_saldi_rate(ARRAY(SELECT id FROM tmp_rate WHERE etichetta LIKE 'DIC%')) k
     JOIN tmp_rate r ON r.id = k.scadenza_id),
  pg_temp.rate('REG', 'saldo'),
  '3) Lo stesso rimborso solo dichiarato: lo spazio di ogni rata e'' quello che sara'' dopo la registrazione'
);

SELECT is(
  pg_temp.rate('DUE', 'saldo'), '15.00 | 0.00 | 40.00',
  '4) Due rate oltre il dovuto (10 e 20) e un rimborso di 45: si azzerano, e i 15 che restano vanno sulla prima'
);

-- ============================================================
-- 5-7) La somma delle rate e' il documento
-- ============================================================
SELECT is(
  (SELECT string_agg(k.incassato::numeric(18,6)::text, ' | ' ORDER BY r.etichetta)
     FROM pagamenti.fn_get_saldi_rate(ARRAY(SELECT id FROM tmp_rate WHERE etichetta LIKE 'ARR%')) k
     JOIN tmp_rate r ON r.id = k.scadenza_id),
  '3.333333 | 3.333334 | 3.333333',
  '5) Dieci di cassa su tre rate uguali: si arrotonda il cumulato, e la somma resta dieci'
);

SELECT is(
  (SELECT string_agg(round(k.saldo, 2) || '/' || round(k.incassato, 2) || '/' || k.has_movimenti, ' | '
                     ORDER BY r.etichetta)
     FROM pagamenti.fn_get_saldi_rate(ARRAY(SELECT id FROM tmp_rate WHERE etichetta LIKE 'ANN%')) k
     JOIN tmp_rate r ON r.id = k.scadenza_id),
  '60.00/50.00/true | 40.00/0.00/false',
  '6) Movimenti senza rata che si annullano: la cassa e la traccia restano sulla prima rata'
);

SELECT is_empty(
  $q$
    SELECT f.caso, d.saldo, d.in_lavorazione, d.incassato, d.has_movimenti,
           sum(k.saldo), sum(k.in_lavorazione), sum(k.incassato), bool_or(k.has_movimenti)
      FROM tmp_fatture f
      JOIN tmp_rate r ON r.fattura_id = f.id
      JOIN pagamenti.fn_get_saldi_rate(ARRAY(SELECT id FROM tmp_rate)) k ON k.scadenza_id = r.id
      JOIN pagamenti.fn_get_saldi_fatture(ARRAY(SELECT id FROM tmp_fatture)) d ON d.fattura_id = f.id
     GROUP BY f.caso, d.saldo, d.in_lavorazione, d.incassato, d.has_movimenti
    HAVING sum(k.saldo) <> d.saldo
        OR sum(k.in_lavorazione) <> d.in_lavorazione
        OR sum(k.incassato) <> d.incassato
        OR bool_or(k.has_movimenti) <> d.has_movimenti
  $q$,
  '7) Documento = somma delle rate su saldo, in lavorazione, incassato e movimenti, per ogni caso'
);

-- ============================================================
-- 8-9) Le porte del documento
-- ============================================================
SELECT is_empty(
  $q$
    SELECT f.caso
      FROM tmp_fatture f
      JOIN pagamenti.fn_get_saldi_fatture(ARRAY(SELECT id FROM tmp_fatture)) n ON n.fattura_id = f.id
     CROSS JOIN LATERAL pagamenti.fn_get_saldo_fattura(f.id) p
     WHERE (p.saldo, p.in_lavorazione, p.incassato, p.has_movimenti)
           IS DISTINCT FROM (n.saldo, n.in_lavorazione, n.incassato, n.has_movimenti)
  $q$,
  '8) La porta a un documento e il nucleo per insiemi danno gli stessi numeri'
);

SELECT is(
  (SELECT (c.saldo_contabile, c.has_righe_postabili, s.in_lavorazione)
     FROM tmp_fatture f
     JOIN pagamenti.vendite_contabili_righe cr ON cr.fattura_id = f.id
    CROSS JOIN LATERAL pagamenti.fn_get_saldo_fattura_contabili(f.id, cr.id) c
    CROSS JOIN LATERAL pagamenti.fn_get_saldi_fatture(ARRAY[f.id], cr.id) s
    WHERE f.caso = 'DIC'),
  (0::numeric, false, 0::numeric),
  '9) La riga esclusa esce dal dichiarato, dalla porta e dal nucleo'
);

-- ============================================================
-- 10-13) L'eccedenza, il verso, la posizione netta
-- ============================================================
SELECT is(
  (SELECT (e.saldo, e.eccedenza, e.chi, count(v.fattura_id))
     FROM pg_temp.eccedenza('ZER') e
     LEFT JOIN pagamenti.vw_eccedenze_da_sistemare v
            ON v.fattura_id = (SELECT id FROM tmp_fatture WHERE caso = 'ZER')
    GROUP BY e.saldo, e.eccedenza, e.chi),
  (-40.00::numeric, 40.00::numeric, 'CLIENTE'::text, 1::bigint),
  '10) Totale a zero e 40 incassati: eccedenza di 40, ed e'' nell''elenco'
);

SELECT ok(
  (SELECT e.eccedenza = 0 AND e.disponibile = 0 AND num_nulls(e.chi) = 1 FROM pg_temp.eccedenza('NUL') e)
  AND NOT EXISTS (SELECT 1 FROM pagamenti.vw_eccedenze_da_sistemare v
                   WHERE v.fattura_id = (SELECT id FROM tmp_fatture WHERE caso = 'NUL')),
  '11) Totale mancante: nessuna eccedenza, e fuori dall''elenco'
);

SELECT is(
  (SELECT string_agg(f.caso || ' ' || v.chi_e_in_credito || ' ' || round(v.residuo, 2), ', ' ORDER BY f.caso)
     FROM pagamenti.vw_eccedenze_da_sistemare v
     JOIN tmp_fatture f ON f.id = v.fattura_id),
  'ECC CLIENTE -100.00, NEG AZIENDA 50.00, ZER CLIENTE -40.00',
  '12) Il verso lo dice il segno del residuo: negativo CLIENTE, positivo AZIENDA'
);

SELECT is(
  (SELECT string_agg(DISTINCT round(v.eccedenza_cliente, 2) || ' su ' || v.documenti_cliente, ', ')
     FROM pagamenti.vw_eccedenze_da_sistemare v
     JOIN tmp_fatture f ON f.id = v.fattura_id),
  '90.00 su 3',
  '13) La posizione del cliente e'' netta: 100 + 40 a suo credito, 50 a suo debito'
);

-- ============================================================
-- 14-18) Quanto ne resta da sistemare
-- ============================================================
SELECT pg_temp.dichiara('ECC', -60.00);

SELECT is(
  (SELECT (e.eccedenza, e.disponibile) FROM pg_temp.eccedenza('ECC') e),
  (100.00::numeric, 40.00::numeric),
  '14) Un rimborso di 60 in lavorazione: l''eccedenza e'' ancora 100, da sistemare ne restano 40'
);

SELECT pg_temp.dichiara('ECC', 30.00);

SELECT is(
  (SELECT e.disponibile FROM pg_temp.eccedenza('ECC') e), 40.00::numeric,
  '15) Un incasso di 30 dichiarato nel verso opposto non riapre l''eccedenza gia'' impegnata'
);

CREATE TEMP TABLE tmp_fondo AS
WITH ins AS (
  INSERT INTO vendite.fatture_fondi_fattura_source (
      fattura_sorgente_id, tipo_fondo_fattura_id, importo, stato, billing_account_id, utility_id,
      tipo_doc_fiscale_id, emittente_soggetto_ruolo_id, valuta_id, origine, motivo)
  SELECT (SELECT id FROM tmp_fatture WHERE caso = 'ECC'), r.tipo_fondo_id, -25.00, 'ASSEGNATO',
         r.billing_account_id, r.utility_id, r.tipo_doc_fiscale_id, r.emittente_soggetto_ruolo_id,
         r.valuta_id, 'MANUALE', 'pgTAP saldi nucleo unico'
    FROM tmp_refs r
  RETURNING id
)
SELECT id FROM ins;

SELECT is(
  (SELECT (e.disponibile, v.eccedenza_disponibile)
     FROM pg_temp.eccedenza('ECC') e, pagamenti.vw_eccedenze_da_sistemare v
    WHERE v.fattura_id = (SELECT id FROM tmp_fatture WHERE caso = 'ECC')),
  (15.00::numeric, 15.00::numeric),
  '16) Un fondo ASSEGNATO di 25 che non ha ancora la riga riduce la parte disponibile, anche nell''elenco'
);

SELECT pg_temp.dichiara('ECC', -25.00, (SELECT id FROM tmp_fondo));

SELECT is(
  (SELECT e.disponibile FROM pg_temp.eccedenza('ECC') e), 15.00::numeric,
  '17) Quando il fondo ha la sua riga in lavorazione non si toglie due volte'
);

-- In lavorazione: -60 + 30 - 25. Al fondo si restituisce il suo -25.
SELECT is(
  (SELECT (vendite.fn_saldo_sorgente_fondo(f.id, (SELECT id FROM tmp_fondo)),
           vendite.fn_saldo_sorgente_fondo(f.id))
     FROM tmp_fatture f WHERE f.caso = 'ECC'),
  (-70.00::numeric, -45.00::numeric),
  '18) Il residuo della sorgente restituisce la quota del fondo che chiede, e solo quella'
);

-- ============================================================
-- 19) La postura
-- ============================================================
SELECT is(
  (SELECT string_agg(p.proname || ' ' || p.provolatile::text || ' ' || p.prosecdef::text, ', ' ORDER BY p.proname)
     FROM pg_proc p
    WHERE p.oid IN (
            'pagamenti.fn_get_righe_in_lavorazione(bigint[])'::regprocedure,
            'pagamenti.fn_get_importi_fatture(bigint[], bigint, jsonb)'::regprocedure,
            'pagamenti.fn_get_saldi_fatture(bigint[], bigint)'::regprocedure,
            'pagamenti.fn_get_eccedenze_fatture(bigint[])'::regprocedure,
            'pagamenti.fn_get_saldo_fattura(bigint, bigint)'::regprocedure,
            'pagamenti.fn_get_saldo_fattura_contabili(bigint, bigint)'::regprocedure,
            'pagamenti.fn_get_saldo_rata(bigint, bigint)'::regprocedure,
            'pagamenti.fn_get_saldi_rate(bigint[], bigint)'::regprocedure,
            'pagamenti.fn_get_saldi_rate_con_ipotesi(bigint[], bigint, jsonb)'::regprocedure,
            'vendite.fn_saldo_sorgente_fondo(bigint, bigint)'::regprocedure,
            'vendite.fn_fondo_fattura_proponibile(bigint, bigint)'::regprocedure)
      AND (p.provolatile <> 's' OR p.prosecdef)),
  NULL,
  '19) Le funzioni dei saldi sono tutte STABLE e INVOKER'
);

-- ============================================================
-- Chiusura
-- ============================================================
SELECT * FROM finish();
ROLLBACK;
