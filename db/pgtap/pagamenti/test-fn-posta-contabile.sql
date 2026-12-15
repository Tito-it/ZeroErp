-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: la MADRE DEL POSTING — pagamenti.fn_posta_contabile
--
-- Elenco test (plan 24):
--  1) Riferimenti costruiti (azienda, operatore, cliente) e a catalogo
--  2) La distinta nasce in BOZZA con le sue quattro righe
--  3) Una distinta non VALIDATA non si registra: E_CONTABILE_NON_REGISTRABILE
--  4) ⭐ Senza dichiarazione non si registra (Q13 (a)): E_PAGAMENTI_CHIAMATA_NON_VALIDA
--  5) Una dichiarazione delle ABBINATE che non corrisponde viene rifiutata
--  6) ...e cosi' una delle SOSPESE (Q26 (a))
--  7) ...e non ha registrato NIENTE: zero movimenti
--  8) ⭐ La registrazione crea un movimento per OGNI riga abbinata o sospesa
--  9) ...porta le abbinate a POSTATA
-- 10) ...e le sospese a DA_ATTRIBUIRE, e la funzione lo dice
-- 11) ...nessuna riga scartata
-- 12) Il totale postato e' quello delle abbinate
-- 13) ...e quello da attribuire quello delle sospese
-- 14) L'esito e' dichiarato, non dedotto
-- 15) QUADRATURA: somma movimenti = somma delle righe con un movimento
-- 16) ⭐ Il movimento della sospesa non porta fattura ne' cliente, e la riga li perde
-- 17) ⭐ Dopo la registrazione il saldo della fattura cala delle sole ABBINATE
-- 18) La distinta e' CHIUSA: la chiusura e' una conseguenza
-- 19) La conferma e' scritta sul documento (data_conferma / user_conferma)
-- 20) Registrare una seconda volta e' rifiutato, e lo dice
-- 21) ⭐ Sotto una distinta registrata una riga non cambia stato
-- 22) «Niente da registrare» NON e' un errore: e' un esito (solo scartate)
-- 23) ...e la distinta si chiude lo stesso, con la sua riga scartata contata
-- 24) Una distinta che non esiste e' rifiutata
--
-- Scopo:
--  - collaudare il changeSet in cui NASCE IL PRIMO MOVIMENTO del progetto:
--    fino a qui `pagamenti.fn_get_saldo_fattura` rispondeva «residuo = totale»
--    per costruzione, perche' nessuna funzione scriveva vendite_movimenti. Il
--    test 17 e' la prova che la slice serve;
--  - presidiare le tre decisioni prese scrivendo la madre: la chiusura come
--    CONSEGUENZA del registrare (test 18, 23), la dichiarazione di chi conferma
--    che rifiuta PRIMA di scrivere (test 4-7), e «niente da postare» come
--    esito e non come errore (test 22);
--  - presidiare la quinta mossa del guard sulla distinta finale (test 21):
--    cio' che e' registrato si ripensa (pagamenti.fn_ripensa_righe), non si
--    lavora.
--
-- rev 2026-12-14 (brief-db-revisione-pagamenti, giro 2b): la dichiarazione e'
--   obbligatoria e di due coppie, abbinate e sospese (Q13 (a), Q26 (a)); la
--   sospesa registrata diventa DA_ATTRIBUIRE col suo movimento senza fattura;
--   la registrazione chiude sempre, e «niente da postare» resta solo a una
--   distinta di scartate. I rifiuti si asseriscono sul CODICE
--   (dbops.fn_pgtap_codice_errore), non sullo SQLSTATE.
--
-- Piano: brief-db-posting-e-abbinamento-rata.md
--        §2.1 S1-10, §2.4 casi 1, 2, 3, 5, 13 · lotto 4
--
-- ⛔ LA FIXTURE SI COSTRUISCE, non si cerca (rev 2026-09-17 sera). Fino a quel
--   giorno il file pescava «l'ultimo billing account per data_insert» e ne
--   deduceva l'emittente: su un database ricostruito dai changelog (zeroerp_ci,
--   la CI) le anagrafiche sono a ZERO, tmp_refs usciva vuota e il file moriva
--   nel fixture — ERRORE_FIXTURE in baseline-rossi-ci.tsv, e il PRIMO
--   MOVIMENTO del progetto era collaudato solo su dbdev. Ora: un'azienda col
--   suo operatore (dbops.fn_pgtap_crea_emittente_operatore) PRIMA del
--   contesto, un cliente fatturabile (dbops.fn_pgtap_crea_cliente_ba) NEL
--   contesto — guida pgtap-come-si-scrive-un-test §«Il mondo si costruisce,
--   non si cerca». Con un emittente nuovo la chiave di riuso di
--   fn_get_or_create_vendite_contabile (che dal 2026-09-15 comprende
--   l'emittente) non puo' agganciare una distinta preesistente della macchina.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⛔ L'AZIENDA SI COSTRUISCE, e il contesto e' quello del SUO operatore.
CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

-- ⚠️ 2. CONTESTO APPLICATIVO: si gira come gira l'applicazione (OPERATORE +
--   RLS attiva), non come owner.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

-- La registrazione (pagamenti.fn_posta_contabile) e' un verbo SECURITY DEFINER che chiede
-- registra_distinta all'utente di sessione (brief-db-revisione-pagamenti §13): l'operatore
-- costruito non ha azioni, gliela da' la fixture.
DO $az$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondo), 'registra_distinta');
END $az$;

-- ⚠️ 3. VINCOLI DIFFERITI: senza, non verrebbero mai esercitati (si chiude in
--   ROLLBACK) e il file sarebbe verde per sottrazione.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(24);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_costanti AS
SELECT 'pgtap_posta_contabile'::text AS test_scope;

-- Il cliente fatturabile, nel contesto dell'operatore: il legame BA -> emittente
-- lo scrive il trigger z90 verso l'emittente di chi agisce.
CREATE TEMP TABLE tmp_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('posta contabile') c;

-- ⚠️ Il centro NON si fabbrica: dal 2026-08-21 i cinque centri sono seminati e
--   i due ruoli interni sono unici per vincolo. Un test che se li crea da solo
--   non verifica il seed: lo nasconde.
-- ⭐ E si prende BANCA, non FONDI_FATTURA: qui si registra denaro ARRIVATO.
CREATE TEMP TABLE tmp_refs AS
SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id)                       AS registro_id,
       (SELECT billing_account_id FROM tmp_cli)                                      AS billing_account_id,
       (SELECT utility_id FROM tmp_cli)                                              AS utility_id,
       (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
       (SELECT id FROM config.valute ORDER BY id LIMIT 1)                           AS valuta_id,
       m.soggetto_ruolo_id                                                          AS emittente_soggetto_ruolo_id,
       (SELECT c.id FROM pagamenti.centri_riscossione c
         WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
         ORDER BY c.id LIMIT 1)                                                     AS centro_banca_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' ORDER BY s.id LIMIT 1)                 AS stato_abbinata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SOSPESA' ORDER BY s.id LIMIT 1)                  AS stato_sospesa_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'DA_ABBINARE' ORDER BY s.id LIMIT 1)              AS stato_da_abbinare_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'SCARTATA' ORDER BY s.id LIMIT 1)                 AS stato_scartata_id,
       (SELECT s.id FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'VALIDATA' ORDER BY s.id LIMIT 1)                 AS stato_validata_id
  FROM _mondo m;

SELECT ok(
  (SELECT registro_id IS NOT NULL
      AND billing_account_id IS NOT NULL
      AND tipo_doc_fiscale_id IS NOT NULL
      AND valuta_id IS NOT NULL
      AND emittente_soggetto_ruolo_id IS NOT NULL
      AND centro_banca_id IS NOT NULL
      AND stato_abbinata_id IS NOT NULL
      AND stato_sospesa_id IS NOT NULL
      AND stato_da_abbinare_id IS NOT NULL
      AND stato_scartata_id IS NOT NULL
      AND stato_validata_id IS NOT NULL
     FROM tmp_refs),
  '1) Riferimenti costruiti (azienda, operatore, cliente, registro) e a catalogo (centro BANCA, stati)'
);

-- La fattura da incassare: 300, di cui se ne registrano 150.
CREATE TEMP TABLE tmp_fattura AS
WITH ins AS (
  INSERT INTO vendite.fatture (
      registro_id, data, emittente_soggetto_ruolo_id, billing_account_id,
      tipo_doc_fiscale_id, valuta_id, utility_id, totale_a_pagare, meta)
  SELECT r.registro_id, script.fn_data_operativa(), r.emittente_soggetto_ruolo_id, r.billing_account_id,
         r.tipo_doc_fiscale_id, r.valuta_id, r.utility_id, 300.00,
         jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))
    FROM tmp_refs r
  RETURNING id
)
SELECT * FROM ins;

-- La distinta: manuale, come il lotto di lavoro di un operatore.
CREATE TEMP TABLE tmp_contabile AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa(),
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

-- Quattro righe: due abbinate (100 + 50) e due sospese (30 + 20).
-- ⚠️ Le sospese portano comunque fattura e cliente: il test 16 prova che la
--   registrazione li toglie, perche' lo stato d'arrivo (DA_ATTRIBUIRE) non li
--   pretende e il movimento nasce senza.
-- ⭐ Rev 2026-09-18 (D20-a): D era DA_ABBINARE ed e' SOSPESA. Da quel giorno
--   una distinta con righe non lavorate non entra in VALIDATA — e' la regola
--   che entra, non una regressione — e la quarta mossa (test 17) si prova
--   dalla sospesa, che e' l'unico stato che puo' davvero restare indietro.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile),
    'riferimento_ente', v.rif,
    'data_pagamento', script.fn_data_operativa(),
    'data_valuta', script.fn_data_operativa(),
    'importo', v.importo,
    'fattura_id', (SELECT id FROM tmp_fattura),
    'billing_account_id', r.billing_account_id,
    'stato_id', v.stato_id,
    'motivo_sospeso', CASE WHEN v.stato_id = r.stato_sospesa_id THEN 'da capire' END,
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r,
       (VALUES ('PGTAP_A', 100.00, 'ABBINATA'),
               ('PGTAP_B',  50.00, 'ABBINATA'),
               ('PGTAP_C',  30.00, 'SOSPESA'),
               ('PGTAP_D',  20.00, 'SOSPESA')) AS raw(rif, importo, stato)
       CROSS JOIN LATERAL (
         SELECT raw.rif, raw.importo,
                CASE raw.stato
                  WHEN 'ABBINATA'    THEN r.stato_abbinata_id
                  ELSE                    r.stato_sospesa_id
                END AS stato_id) v; END $fx$;

SELECT is(
  (SELECT COUNT(*)::int FROM pagamenti.vendite_contabili_righe cr
    WHERE cr.contabile_id = (SELECT contabile_id FROM tmp_contabile)),
  4,
  '2) La distinta nasce in BOZZA con le sue quattro righe'
);

-- ============================================================
-- 3) Da BOZZA non si registra
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      'SELECT * FROM pagamenti.fn_posta_contabile(%s, 2, 150.00, 2, 50.00)',
      (SELECT contabile_id FROM tmp_contabile))),
  'E_CONTABILE_NON_REGISTRABILE',
  '3) Una distinta non VALIDATA non si registra'
);

-- L'operatore dichiara di aver finito di inserire.
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
    jsonb_build_object('importo_dichiarato', 200.00, 'stato_id', (SELECT stato_validata_id FROM tmp_refs)),
    jsonb_build_object('id', (SELECT contabile_id FROM tmp_contabile))); END $fx$;

-- ============================================================
-- 4-7) La dichiarazione di chi conferma (D13, Q13 (a), Q26 (a))
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      'SELECT * FROM pagamenti.fn_posta_contabile(%s, NULL, NULL, NULL, NULL)',
      (SELECT contabile_id FROM tmp_contabile))),
  'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
  '4) Senza dichiarazione non si registra: e'' obbligatoria'
);

-- Chi conferma dice di aver visto 3 abbinate per 200: ce ne sono 2 per 150.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      'SELECT * FROM pagamenti.fn_posta_contabile(%s, 3, 200.00, 2, 50.00)',
      (SELECT contabile_id FROM tmp_contabile))),
  'E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE',
  '5) Una dichiarazione delle abbinate che non corrisponde viene rifiutata'
);

-- Le abbinate giuste, le sospese no: 1 per 30, e sono 2 per 50.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      'SELECT * FROM pagamenti.fn_posta_contabile(%s, 2, 150.00, 1, 30.00)',
      (SELECT contabile_id FROM tmp_contabile))),
  'E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE',
  '6) ...e cosi'' una delle sospese: anche quelle diventano movimento'
);

-- ⭐ E il punto non e' che rifiuta: e' che rifiuta PRIMA di scrivere. La
--   registrazione non si torna indietro, e un avviso dopo non ripara niente.
SELECT is(
  (SELECT COUNT(*)::int FROM pagamenti.vendite_movimenti m
    WHERE m.contabile_id = (SELECT contabile_id FROM tmp_contabile)),
  0,
  '7) ...e non ha registrato niente: zero movimenti'
);

-- Il saldo PRIMA, per il test 17: si legge una volta sola e si tiene.
CREATE TEMP TABLE tmp_saldo_prima AS
SELECT sf.saldo FROM pagamenti.fn_get_saldo_fattura((SELECT id FROM tmp_fattura)) sf;

-- ============================================================
-- La registrazione — il verbo in un'istruzione SEPARATA dalle asserzioni
-- ============================================================
-- ⚠️ La snapshot di statement legge PRIMA delle scritture: un'asserzione nella
--   stessa istruzione accuserebbe la funzione invece del test.
CREATE TEMP TABLE tmp_esito AS
SELECT * FROM pagamenti.fn_posta_contabile(
    (SELECT contabile_id FROM tmp_contabile), 2, 150.00, 2, 50.00);

SELECT is((SELECT movimenti_creati FROM tmp_esito), 4,
  '8) La registrazione crea un movimento per ogni riga abbinata o sospesa');

SELECT is((SELECT righe_postate FROM tmp_esito), 2,
  '9) ...porta le abbinate a POSTATA');

SELECT is((SELECT righe_da_attribuire FROM tmp_esito), 2,
  '10) ...e le sospese a DA_ATTRIBUIRE, e la funzione lo dice');

SELECT is((SELECT righe_scartate FROM tmp_esito), 0,
  '11) ...nessuna riga scartata');

SELECT is((SELECT totale_postato FROM tmp_esito), 150.00::numeric,
  '12) Il totale postato e'' quello delle abbinate');

SELECT is((SELECT totale_da_attribuire FROM tmp_esito), 50.00::numeric,
  '13) ...e quello da attribuire quello delle sospese');

SELECT is((SELECT esito FROM tmp_esito), 'POSTATA'::text,
  '14) L''esito e'' dichiarato, non dedotto');

-- ============================================================
-- 15) La quadratura: si asserisce il FATTO, non i singoli valori
-- ============================================================
SELECT is(
  (SELECT COALESCE(SUM(m.importo), 0)
     FROM pagamenti.vendite_movimenti m
    WHERE m.contabile_id = (SELECT contabile_id FROM tmp_contabile)),
  (SELECT COALESCE(SUM(cr.importo), 0)
     FROM pagamenti.vendite_contabili_righe cr
     JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
    WHERE cr.contabile_id = (SELECT contabile_id FROM tmp_contabile)
      AND st.ha_movimento IS TRUE),
  '15) Somma dei movimenti = somma delle righe che hanno un movimento'
);

-- ============================================================
-- 16) ⭐ Il denaro da attribuire: movimento senza fattura
-- ============================================================
SELECT is(
  (SELECT format('%s|%s|%s', st.codice_interno,
                 num_nulls(m.fattura_id, m.billing_account_id),
                 num_nulls(cr.fattura_id, cr.billing_account_id))
     FROM pagamenti.vendite_contabili_righe cr
     JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
     JOIN pagamenti.vendite_movimenti m ON m.contabile_riga_id = cr.id
    WHERE cr.contabile_id = (SELECT contabile_id FROM tmp_contabile)
      AND cr.riferimento_ente = 'PGTAP_C'),
  'DA_ATTRIBUIRE|2|2',
  '16) Il movimento della sospesa non porta fattura ne'' cliente, e la riga li perde'
);

-- ============================================================
-- 17) ⭐ La prova che questa slice serve
-- ============================================================
-- Il denaro da attribuire e' registrato ma non e' della fattura: il saldo cala
-- delle sole abbinate.
SELECT is(
  (SELECT sf.saldo FROM pagamenti.fn_get_saldo_fattura((SELECT id FROM tmp_fattura)) sf),
  (SELECT saldo - 150.00 FROM tmp_saldo_prima),
  '17) Dopo la registrazione il saldo della fattura cala delle sole abbinate'
);

-- ============================================================
-- 18-19) La chiusura e la conferma
-- ============================================================
SELECT is(
  (SELECT s.codice_interno
     FROM pagamenti.vendite_contabili c
     JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
    WHERE c.id = (SELECT contabile_id FROM tmp_contabile)),
  'CHIUSA'::text,
  '18) La distinta e'' chiusa: la chiusura e'' una conseguenza del registrare'
);

SELECT ok(
  (SELECT c.data_conferma IS NOT NULL AND c.user_conferma IS NOT NULL
     FROM pagamenti.vendite_contabili c
    WHERE c.id = (SELECT contabile_id FROM tmp_contabile)),
  '19) La conferma e'' scritta sul documento, non solo avvenuta'
);

-- ============================================================
-- 20) Registrare due volte
-- ============================================================
-- ⭐ Non serve nessun meccanismo anti-replay: la distinta e' chiusa, e da li'
--   non si registra. Il doppio movimento resta impossibile anche per l'indice
--   unico su contabile_riga_id.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      'SELECT * FROM pagamenti.fn_posta_contabile(%s, 0, 0, 0, 0)',
      (SELECT contabile_id FROM tmp_contabile))),
  'E_CONTABILE_NON_REGISTRABILE',
  '20) Registrare una seconda volta e'' rifiutato, e lo dice'
);

-- ============================================================
-- 21) ⭐ La quinta mossa del guard sulla distinta finale
-- ============================================================
-- Sotto una distinta registrata le righe non si lavorano: si ripensano. Il
-- codice e' quello della registrata, non quello generico della finale.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili_righe'::regclass, jsonb_build_object('stato_id', %s), jsonb_build_object('contabile_id', %s, 'riferimento_ente', 'PGTAP_D'))$q$,
      (SELECT stato_abbinata_id FROM tmp_refs), (SELECT contabile_id FROM tmp_contabile))),
  'E_RIGA_CONTABILE_DISTINTA_REGISTRATA',
  '21) Sotto una distinta registrata una riga non cambia stato'
);

-- ============================================================
-- 22-23) «Niente da registrare» non e' un errore (Q-7, opzione B)
-- ============================================================
-- Dal giro 2b anche la sospesa diventa movimento: «niente» e' una distinta di
-- sole scartate.
CREATE TEMP TABLE tmp_contabile_vuota AS
SELECT dbops.fn_pgtap_apri_distinta(
    p_centro_riscossione_id => (SELECT centro_banca_id FROM tmp_refs),
    p_data_contabile        => script.fn_data_operativa() - 1,
    p_data_registrazione    => script.fn_data_operativa(),
    p_codice_stato_interno  => 'BOZZA',
    p_meta                  => jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti)),
    p_origine               => 'MANUALE'
  ) AS contabile_id;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
    'contabile_id', (SELECT contabile_id FROM tmp_contabile_vuota),
    'riferimento_ente', 'PGTAP_E',
    'data_pagamento', script.fn_data_operativa(),
    'importo', 10.00,
    'stato_id', r.stato_scartata_id,
    'motivo_sospeso', 'non e'' nostro',
    'meta', jsonb_build_object('test_scope', (SELECT test_scope FROM tmp_costanti))))
  FROM tmp_refs r; END $fx$;

DO $fx$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili'::regclass,
    jsonb_build_object('stato_id', (SELECT stato_validata_id FROM tmp_refs)),
    jsonb_build_object('id', (SELECT contabile_id FROM tmp_contabile_vuota))); END $fx$;

CREATE TEMP TABLE tmp_esito_vuota AS
SELECT * FROM pagamenti.fn_posta_contabile((SELECT contabile_id FROM tmp_contabile_vuota), 0, 0, 0, 0);

SELECT is(
  (SELECT esito FROM tmp_esito_vuota),
  'NULLA_DA_POSTARE'::text,
  '22) «Niente da registrare» e'' un esito, non un errore'
);

SELECT is(
  (SELECT format('%s|%s', s.codice_interno, (SELECT righe_scartate FROM tmp_esito_vuota))
     FROM pagamenti.vendite_contabili c
     JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
    WHERE c.id = (SELECT contabile_id FROM tmp_contabile_vuota)),
  'CHIUSA|1',
  '23) ...e la distinta si chiude lo stesso, con la sua riga scartata contata'
);

-- ============================================================
-- 24) Una distinta che non esiste
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore('SELECT * FROM pagamenti.fn_posta_contabile(999999999, 0, 0, 0, 0)'),
  'E_CONTABILE_NON_TROVATA',
  '24) Una distinta che non esiste e'' rifiutata'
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
