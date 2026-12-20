-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: l'abbinamento alla RATA — coerenza, capienza, forzatura, saldo
--
-- Elenco test (plan 18):
--  1) Riferimenti costruiti (azienda, operatore, cliente) e a catalogo
--  2) COERENZA: una rata di un'altra fattura e' rifiutata
--  3) Una rata SENZA fattura non parla qui: risponde il guard sui dati
--  4) Una riga che ci sta entra senza dire niente
--  5) CAPIENZA: quello che non ci sta e' rifiutato, coi numeri
--  6) ...ma con la conferma entra (D14-d)
--  7) ...e sulla riga resta scritto che e' stata forzata
--  8) fn_get_saldo_rata separa il registrato dal dichiarato
--  9) Il posting registra, e il mirror copia la rata sul movimento
-- 10) Il mirror rifiuta un movimento che nomina un'altra rata
-- 11) Dopo il posting il saldo della rata e' negativo: e' sovra-incassata
-- 12) `incassato` conta solo la CASSA, non i centri interni
-- 13) La vista mostra la rata sovra-incassata, e dice perche'
-- 14) ...e mostra anche il verso contrario, che il nome del piano ometteva
-- 15) Una riga SOSPESA non occupa spazio sulla rata
-- 16) ⭐ Portare a SCARTATA una riga sospesa NON e' rifiutato
-- 17) La rata resta invisibile a chi non deve vederla (fail-closed)
-- 18) Assert finale cleanup — ⚠️ ritirato il 2026-11-18: niente pulizia, il ROLLBACK basta
--
-- Scopo:
--  - collaudare la slice 2 per intero: l'incasso arriva alla RATA, e il
--    database distingue le due domande che sembrano una sola — la COERENZA
--    («questa rata e' di questa fattura?»), che rifiuta, e la CAPIENZA («c'e'
--    ancora spazio?»), che segnala e accetta se qualcuno conferma;
--  - presidiare il caso che si sbaglia facile (test 16): se la capienza si
--    verificasse a ogni cambio di stato, TOGLIERE di mezzo una riga sospesa
--    verrebbe rifiutato perche' un'altra riga ha nel frattempo occupato lo
--    spazio — si rifiuterebbe un gesto che libera;
--  - presidiare che «incassato» non sia «registrato» (test 12): i centri
--    interni saldano il documento ma in banca non entra niente;
--  - ⭐ i test 5-6 sono ANCHE il contratto di D16 (2026-09-14, brief
--    riga-manuale-nasce-abbinata §4 P-0): la riga manuale nasce con
--    INSERT diretto in ABBINATA, e il doppio tempo della capienza — rifiuto
--    coi numeri, poi `forzata = true` — vale sull'INSERT come sull'UPDATE.
--    E' il contratto su cui il backend fa nascere la riga gia' abbinata.
--
-- Piano: brief-db-posting-e-abbinamento-rata.md
--        §2.2 S2-1…S2-8 · Decisioni: brief madre D14-b/c/d/e · lotto 5
--
-- ⛔ LA FIXTURE SI COSTRUISCE, non si cerca (rev 2026-09-17 sera). Fino a quel
--   giorno il file pescava «l'ultimo billing account per data_insert» e ne
--   deduceva l'emittente: su un database ricostruito dai changelog (zeroerp_ci,
--   la CI) le anagrafiche sono a ZERO, tmp_refs usciva vuota e il file moriva
--   nel fixture — ERRORE_FIXTURE in baseline-rossi-ci.tsv, 18 asserzioni
--   collaudate solo su dbdev. E la stessa fixture, ricopiata, ha fatto nascere
--   rossi tre test nuovi (brief-db-distinta-ricerca-rate §4-bis.9). Ora:
--   un'azienda col suo operatore (dbops.fn_pgtap_crea_emittente_operatore)
--   PRIMA del contesto, un cliente fatturabile (dbops.fn_pgtap_crea_cliente_ba)
--   NEL contesto — guida pgtap-come-si-scrive-un-test §«Il mondo si
--   costruisce, non si cerca». Con un emittente nuovo la chiave di riuso di
--   fn_get_or_create_vendite_contabile (che dal 2026-09-15 comprende
--   l'emittente) non puo' agganciare una distinta preesistente della macchina.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

-- La registrazione (pagamenti.fn_posta_contabile) e' un verbo SECURITY DEFINER che chiede
-- registra_distinta all'utente di sessione (brief-db-revisione-pagamenti §13): l'operatore
-- costruito non ha azioni, gliela da' la fixture.
DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondo), 'registra_distinta');
END $az$;

-- ⚠️ 3. VINCOLI DIFFERITI.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_costanti AS
SELECT 'pgtap_abbinamento_rata'::text AS test_scope;

-- Il cliente fatturabile, nel contesto dell'operatore: il legame BA -> emittente
-- lo scrive il trigger z90 verso l'emittente di chi agisce.
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('abbinamento rata') c;

CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                       AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                      AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                              AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                           AS valuta_id,
       m.soggetto_ruolo_id                                                          AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA' ORDER BY c.id LIMIT 1) AS centro_banca_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.is_fondo_fattura IS TRUE ORDER BY c.id LIMIT 1) AS centro_fondo_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                  AS stato_abbinata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SOSPESA' ORDER BY s.id LIMIT 1)                   AS stato_sospesa_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                  AS stato_scartata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'VALIDATA' ORDER BY s.id LIMIT 1)                  AS stato_validata_id
  FROM _mondo m;

SELECT ok(
  (SELECT registro_id IS NOT NULL AND billing_account_id IS NOT NULL
      AND emittente_soggetto_ruolo_id IS NOT NULL AND centro_banca_id IS NOT NULL
      AND centro_fondo_id IS NOT NULL AND stato_abbinata_id IS NOT NULL
      AND stato_sospesa_id IS NOT NULL AND stato_scartata_id IS NOT NULL
      AND stato_validata_id IS NOT NULL
     FROM tmp_refs),
  '1) Riferimenti costruiti (azienda, operatore, cliente, registro) e a catalogo (centri, stati)'
);

-- Due fatture: la nostra (F) e un'altra (G), che serve a provare la coerenza.
CREATE TEMP TABLE tmp_fatture AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, v.totale,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti),
                            'ruolo', v.ruolo)
    FROM tmp_refs r, (VALUES ('F', 350.00), ('G', 100.00)) AS v(ruolo, totale)
  RETURNING id, meta ->> 'ruolo' AS ruolo
)
SELECT * FROM ins;

-- Tre rate sulla nostra fattura, una sull'altra.
CREATE TEMP TABLE tmp_rate AS
WITH ins AS (
  INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
  SELECT f.id, v.n, script.fn_data_operativa() + v.n, v.importo,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti), 'rata', v.et)
    FROM (VALUES ('F', 1, 100.00, 'R1'),
                 ('F', 2, 200.00, 'R2'),
                 ('F', 3,  50.00, 'R3'),
                 ('G', 1, 100.00, 'RG')) AS v(ruolo, n, importo, et)
    JOIN tmp_fatture f ON f.ruolo = v.ruolo
  RETURNING id, meta ->> 'rata' AS etichetta, fattura_id
)
SELECT * FROM ins;

-- La distinta di lavoro, manuale come il lotto di un operatore.
CREATE TEMP TABLE tmp_contabile AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

-- ============================================================
-- 2) COERENZA — si rifiuta, ed e' un'incoerenza logica
-- ============================================================
-- ⚠️ Si asserisce il codice: il punto e' PROPRIO quale delle due domande ha
--   risposto, la coerenza o la capienza.
SELECT is(
  dbops.fn_pgtap_codice_errore(
  format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', %s,
      'importo', 10.00,
      'fattura_id', %s,
      'billing_account_id', %s,
      'scadenza_id', %s,
      'stato_id', %s))$q$,
         (SELECT contabile_id FROM tmp_contabile),
         (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
         (SELECT billing_account_id FROM tmp_refs),
         (SELECT id FROM tmp_rate WHERE etichetta = 'RG'),
         (SELECT stato_abbinata_id FROM tmp_refs))),
  'E_RIGA_CONTABILE_RATA_INCOERENTE',
  '2) Una rata di un''altra fattura e'' rifiutata'
);

-- ============================================================
-- 3) Una rata senza fattura: a parlare e' il guard sui DATI
-- ============================================================
-- ⭐ Il guard della rata tace apposta. Girando PRIMA (i BEFORE ROW vanno in
--   ordine alfabetico) coprirebbe il messaggio utile — «serve la fattura» —
--   con uno vero e inutile: «la rata non e' di quella fattura».
SELECT throws_like(
  format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', %s,
      'importo', 10.00,
      'scadenza_id', %s,
      'stato_id', %s))$q$,
         (SELECT contabile_id FROM tmp_contabile),
         (SELECT id FROM tmp_rate WHERE etichetta = 'R1'),
         (SELECT stato_abbinata_id FROM tmp_refs)),
  '%serv%',
  '3) Una rata senza fattura non parla qui: risponde il guard sui dati'
);

-- ============================================================
-- 4-7) Capienza e forzatura
-- ============================================================
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile),
    'riferimento_ente', 'PGTAP_R1_PIENA',
    'data_pagamento', script.fn_data_operativa(),
    'importo', 100.00,
    'fattura_id', (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
    'billing_account_id', r.billing_account_id,
    'scadenza_id', (SELECT id FROM tmp_rate WHERE etichetta = 'R1'),
    'stato_id', r.stato_abbinata_id,
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

SELECT is(
  (SELECT COUNT(*)::int FROM pagamenti.vendite_contabili_righe
    WHERE riferimento_ente = 'PGTAP_R1_PIENA'),
  1,
  '4) Una riga che ci sta entra senza dire niente'
);

-- La rata da 100 e' gia' impegnata per intero: questi 50 non ci rientrano.
SELECT throws_like(
  format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object(
      'contabile_id', %s,
      'importo', 50.00,
      'fattura_id', %s,
      'billing_account_id', %s,
      'scadenza_id', %s,
      'stato_id', %s))$q$,
         (SELECT contabile_id FROM tmp_contabile),
         (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
         (SELECT billing_account_id FROM tmp_refs),
         (SELECT id FROM tmp_rate WHERE etichetta = 'R1'),
         (SELECT stato_abbinata_id FROM tmp_refs)),
  -- ⭐ Dal 2026-09-18 il pattern guarda i NUMERI, a due decimali: v_residuo e'
  --   fatture_scadenze.importo%TYPE = numeric(18,6), e con ::text la frase
  --   diceva «restano 0.000000» accanto a «50.00» (20260918-04). Un pattern
  --   che non guarda i numeri e' verde con qualunque scala.
  '%restano 0.00 da regolare: un importo di 50.00 non ci rientra%',
  '5) Quello che non ci sta e'' rifiutato, coi numeri — a due decimali'
);

-- ⭐ Ma il cliente ha pagato due volte, e questo e' un fatto del mondo.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile),
    'riferimento_ente', 'PGTAP_R1_FORZATA',
    'data_pagamento', script.fn_data_operativa(),
    'importo', 50.00,
    'fattura_id', (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
    'billing_account_id', r.billing_account_id,
    'scadenza_id', (SELECT id FROM tmp_rate WHERE etichetta = 'R1'),
    'stato_id', r.stato_abbinata_id,
    'forzata', true,
    'motivo_forzatura', 'Il cliente ha pagato due volte lo stesso avviso',
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

SELECT is(
  (SELECT COUNT(*)::int FROM pagamenti.vendite_contabili_righe
    WHERE riferimento_ente = 'PGTAP_R1_FORZATA'),
  1,
  '6) ...ma con la conferma entra'
);

SELECT ok(
  (SELECT cr.forzata IS TRUE AND btrim(COALESCE(cr.motivo_forzatura, '')) <> ''
     FROM pagamenti.vendite_contabili_righe cr
    WHERE cr.riferimento_ente = 'PGTAP_R1_FORZATA'),
  '7) ...e sulla riga resta scritto che e'' stata forzata, col suo perche'''
);

-- ============================================================
-- 8) Il saldo separa il REGISTRATO dal DICHIARATO
-- ============================================================
CREATE TEMP TABLE tmp_saldo_prima AS
SELECT * FROM pagamenti.fn_get_saldo_rata((SELECT id FROM tmp_rate WHERE etichetta = 'R1'));

SELECT ok(
  (SELECT saldo = 100.00 AND in_lavorazione = 150.00 AND has_movimenti IS FALSE
     FROM tmp_saldo_prima),
  '8) Niente registrato (saldo 100) e 150 dichiarati: sono due numeri diversi'
);

-- ============================================================
-- 9-10) Il posting, e il mirror che copia la rata
-- ============================================================
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
    jsonb_build_object('stato_id', (SELECT stato_validata_id FROM tmp_refs)),
    jsonb_build_object('id', (SELECT contabile_id FROM tmp_contabile))); END $fx$;

CREATE TEMP TABLE tmp_esito AS
SELECT * FROM dbops.fn_pgtap_registra_distinta((SELECT contabile_id FROM tmp_contabile));

SELECT is(
  (SELECT COUNT(*)::int
     FROM pagamenti.vendite_movimenti m
    WHERE m.scadenza_id = (SELECT id FROM tmp_rate WHERE etichetta = 'R1')),
  2,
  '9) Il posting registra, e il mirror copia la rata sul movimento'
);

-- ⚠️ Un movimento che nomina una rata diversa da quella della sua riga
--   racconterebbe un'altra storia. Il movimento a mano lo scrive la fixture:
--   l'app legge soltanto vendite_movimenti, e il mirror giudica come sempre.
SELECT throws_ok(
  format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
                     jsonb_build_object('contabile_riga_id', cr.id,
                                        'data_effettiva', script.fn_data_operativa(),
                                        'data_registrazione', script.fn_data_operativa(),
                                        'importo', 1.00, 'scadenza_id', %s))
             FROM pagamenti.vendite_contabili_righe cr
            WHERE cr.riferimento_ente = 'PGTAP_R1_PIENA'$q$,
         (SELECT id FROM tmp_rate WHERE etichetta = 'R2')),
  'P0001',
  NULL,
  '10) Il mirror rifiuta un movimento che nomina un''altra rata'
);

SELECT ok(
  (SELECT saldo = -50.00 FROM pagamenti.fn_get_saldo_rata(
      (SELECT id FROM tmp_rate WHERE etichetta = 'R1'))),
  '11) Dopo il posting il saldo della rata e'' negativo: e'' sovra-incassata'
);

-- ============================================================
-- 12) `incassato` non e' «registrato»
-- ============================================================
-- Una distinta sul centro interno dei fondi: salda il documento, ma in banca
-- non e' entrato niente.
-- E' GENERATA: su un centro interno nascono solo le distinte del sistema.
CREATE TEMP TABLE tmp_contabile_fondo AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_fondo_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - 1,
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'GENERATA'
  ) AS contabile_id;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile_fondo),
    'riferimento_ente', 'PGTAP_R3_FONDO',
    'data_pagamento', script.fn_data_operativa(),
    'importo', 50.00,
    'fattura_id', (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
    'billing_account_id', r.billing_account_id,
    'scadenza_id', (SELECT id FROM tmp_rate WHERE etichetta = 'R3'),
    'stato_id', r.stato_abbinata_id,
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
    jsonb_build_object('stato_id', (SELECT stato_validata_id FROM tmp_refs)),
    jsonb_build_object('id', (SELECT contabile_id FROM tmp_contabile_fondo))); END $fx$;

SELECT dbops.fn_pgtap_registra_distinta((SELECT contabile_id FROM tmp_contabile_fondo));

SELECT ok(
  (SELECT saldo = 0.00 AND incassato = 0.00 AND has_movimenti IS TRUE
     FROM pagamenti.fn_get_saldo_rata((SELECT id FROM tmp_rate WHERE etichetta = 'R3'))),
  '12) La rata e'' saldata ma NON incassata: il centro dei fondi non e'' cassa'
);

-- ============================================================
-- 13-14) L'elenco, e i suoi due motivi
-- ============================================================
SELECT is(
  (SELECT v.motivo FROM pagamenti.vw_rate_fuori_capienza v
    WHERE v.scadenza_id = (SELECT id FROM tmp_rate WHERE etichetta = 'R1')),
  'SOVRA_INCASSATA'::text,
  '13) La vista mostra la rata sovra-incassata, e dice perche'''
);

-- Un rimborso dove non era entrato niente: il residuo SUPERA l'importo.
CREATE TEMP TABLE tmp_contabile_contraria AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - 2,
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile_contraria),
    'riferimento_ente', 'PGTAP_R2_CONTRARIA',
    'data_pagamento', script.fn_data_operativa(),
    'importo', -30.00,
    'fattura_id', (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
    'billing_account_id', r.billing_account_id,
    'scadenza_id', (SELECT id FROM tmp_rate WHERE etichetta = 'R2'),
    'stato_id', r.stato_abbinata_id,
    'forzata', true,
    'motivo_forzatura', 'Rimborso calcolato su un dato vecchio',
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
    jsonb_build_object('stato_id', (SELECT stato_validata_id FROM tmp_refs)),
    jsonb_build_object('id', (SELECT contabile_id FROM tmp_contabile_contraria))); END $fx$;

SELECT dbops.fn_pgtap_registra_distinta((SELECT contabile_id FROM tmp_contabile_contraria));

SELECT is(
  (SELECT v.motivo FROM pagamenti.vw_rate_fuori_capienza v
    WHERE v.scadenza_id = (SELECT id FROM tmp_rate WHERE etichetta = 'R2')),
  'MOVIMENTO_CONTRARIO'::text,
  '14) ...e mostra il verso contrario, che il nome del piano ometteva'
);

-- ============================================================
-- 15-16) Le righe sospese: non occupano, e si possono togliere
-- ============================================================
CREATE TEMP TABLE tmp_contabile_sospesa AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - 3,
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile_sospesa),
    'riferimento_ente', 'PGTAP_R3_SOSPESA',
    'data_pagamento', script.fn_data_operativa(),
    'importo', 999.00,
    'fattura_id', (SELECT id FROM tmp_fatture WHERE ruolo = 'F'),
    'billing_account_id', r.billing_account_id,
    'scadenza_id', (SELECT id FROM tmp_rate WHERE etichetta = 'R3'),
    'stato_id', r.stato_sospesa_id,
    'motivo_sospeso', 'in attesa di capire di chi e''',
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

SELECT is(
  (SELECT in_lavorazione FROM pagamenti.fn_get_saldo_rata(
      (SELECT id FROM tmp_rate WHERE etichetta = 'R3'))),
  0.00::numeric,
  '15) Una riga sospesa non occupa spazio sulla rata, per quanto grande sia'
);

-- ⭐ Il caso che si sbaglia facile: togliere di mezzo una riga sospesa e' un
--   gesto che LIBERA, e non deve incontrare il guard della capienza.
SELECT lives_ok(
  format($q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('stato_id', %s), jsonb_build_object('riferimento_ente', 'PGTAP_R3_SOSPESA'))$q$,
         (SELECT stato_scartata_id FROM tmp_refs)),
  '16) Portare a SCARTATA una riga sospesa non e'' rifiutato'
);

-- ============================================================
-- 17) La coerenza si chiede fuori dalla RLS, ma non regala niente
-- ============================================================
-- ⚠️ La funzione risponde su una coppia gia' nominata dal chiamante: su una
--   coppia che non esiste risponde FALSO, non «non lo so».
SELECT ok(
  (SELECT script.fn_check_scadenza_di_fattura(
            (SELECT id FROM tmp_rate WHERE etichetta = 'RG'),
            (SELECT id FROM tmp_fatture WHERE ruolo = 'F')) IS FALSE
      AND script.fn_check_scadenza_di_fattura(
            (SELECT id FROM tmp_rate WHERE etichetta = 'R1'),
            (SELECT id FROM tmp_fatture WHERE ruolo = 'F')) IS TRUE),
  '17) La domanda di coerenza risponde sul fatto, in entrambi i versi'
);

-- ============================================================
-- Niente pulizia: il test finisce in ROLLBACK, che ritira ogni fixture.
-- ⛔ La pulizia di prima cancellava i log con la porta di manutenzione
--    zeroerp.maintenance_allow_delete_logs, che dal 2026-11-18 si apre solo
--    per la sessione del migratore (script.fn_porta_manutenzione_aperta,
--    brief-db-seed-primo-impianto-non-si-riscrive §16.9): come app quei
--    DELETE sarebbero rifiutati. Si toglie la causa, come in create-cliente.sql.
-- ============================================================
SELECT * FROM finish();

ROLLBACK;
