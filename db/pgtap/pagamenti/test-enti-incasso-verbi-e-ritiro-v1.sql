-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: il canale d'incasso, dai suoi verbi al ritiro — pagamenti.fn_crea_ente_incasso,
--       pagamenti.fn_modifica_ente_incasso, script.fn_check_ente_incasso_ritirabile, i guard
--       di pagamenti.enti_incasso e di pagamenti.centri_riscossione, i cataloghi riservati
--       al SUPER_ADMIN nel pannello
-- ChangeSet: 00_schema/20261216-30 e -31, 20_code/20261216-32 … -45
-- Brief: brief-db-revisione-pagamenti §20 (giro 5)
--
-- Elenco test (plan 48):
--   Il verbo che crea
--    1) senza il livello sull'area: E_PERMESSO_NEGATO
--    2) col livello il canale nasce acceso e non ritirato, e l'azienda viene dal conto
--    3) l'azienda non e' un campo del form: E_CAMPO_NON_AMMESSO
--    4) il conto di un cliente: E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE
--    5) lo stesso codice nella stessa azienda: uq_enti_incasso_emittente_codice
--    6) lo stesso codice in un'altra azienda passa
--    7) il prestatore su un canale che non e' PSP: E_ENTE_INCASSO_RUOLO_SOLO_PSP
--    8) un canale PSP senza prestatore: E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO
--    9) un centro interno: E_ENTE_INCASSO_CENTRO_INTERNO
--   Il verbo che modifica
--   10) il canale di un'altra azienda: E_ENTE_INCASSO_NON_TROVATO
--   11) un canale che non c'e': lo stesso codice, senza dire quale dei due
--   12) il delta scrive solo le chiavi mandate
--   L'identita'
--   13) prima della prima distinta centro e conto si correggono
--   14) ...dopo, anche con la distinta in bozza, il conto no
--   15) ...ne' il centro
--   16) ...ne' il tipo
--   17) ...ne' il prestatore
--   18) ...ma la descrizione si'
--   19) un canale con una distinta non si spegne: si ritira
--   Il centro
--   20) un centro con dei canali non diventa interno: E_CENTRO_RISCOSSIONE_CON_CANALI
--   21) un centro con un canale acceso non si spegne
--   22) un centro senza canali il guard lo lascia passare (poi c'e' l'unicita' del centro interno)
--   Il ritiro
--   23) con una distinta aperta: E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE
--   24) con una data futura: E_ENTE_INCASSO_RITIRO_DATA_FUTURA
--   25) la lettura rende tutti i motivi, con la loro chiave
--   26) prima dell'ultima distinta: E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA
--   27) una distinta annullata non conta per la data
--   28) il PSP di un canale acceso e non ritirato non si spegne: E_PSP_ENTI_INCASSO_ATTIVI
--   28-bis) ...e a B, che non ha canali su quel PSP: E_MODIFICA_RISERVATA_AMMINISTRATORE
--   29) registrata la distinta, il canale si ritira
--   Dopo il ritiro
--   30) una distinta nuova no: E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--   31) ...ne' una distinta che c'e' gia' si sposta sul canale
--   32) un rimborso da quel canale no, con lo stesso codice
--   33) ...e l'atto resta in BOZZA
--   34) il ripensamento dei suoi incassi si'
--   35) ...e la sua distinta tiene il canale ritirato
--   36) la descrizione si cambia ancora
--   37) il PSP si spegne
--   38) ...e la pagina del PSP non conta piu' il canale
--   39) tolta la data col PSP spento: E_ENTE_INCASSO_PSP_SPENTO
--   40) riacceso il PSP, la data si toglie
--   41) ...e una distinta nuova nasce
--   I cataloghi del pannello
--   42) i quattro cataloghi condivisi li scrive solo un SUPER_ADMIN
--   43) un operatore con TUTTO sulle due aree: E_PERMESSO_NEGATO su tutti e quattro
--   44) ...e su un altro catalogo della stessa area scrive
--   45) il SUPER_ADMIN scrive
--   46) ...ma il codice interno non lo cambia nemmeno lui
--   La struttura
--   47) il canale dipende dalla distinta che nasce: il trigger dell'azienda lo tiene bloccato
--   I null dentro le colonne jsonb
--   48) alla nascita i null dentro regole_match e meta restano
--
-- ⚠️ Il caso 47 legge il corpo della funzione: la corsa fra chi ritira e chi apre una
--   distinta vuole due sessioni, e un pgTAP ne ha una sola.
-- Gira come l'applicazione: i canali li scrivono i due verbi, e la fixture solo dove il caso
--   riguarda un'altra tabella.
-- ------------------------------------------------------------

BEGIN;

-- Due aziende coi loro operatori: A agisce, B prova il perimetro e l'unicita'.
CREATE TEMP TABLE _m AS
SELECT 'A'::text AS lato, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
UNION ALL
SELECT 'B'::text, m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

CREATE FUNCTION pg_temp.agisce(p_lato text) RETURNS void LANGUAGE sql AS $fx$
  SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m WHERE lato = p_lato))
$fx$;

DO $ctx$ BEGIN PERFORM pg_temp.agisce('A'); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(49);

-- ============================================================
-- Fixture: i conti, il prestatore, i centri
-- ============================================================
CREATE TEMP TABLE _cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('canali verbi');
CREATE TEMP TABLE _fil AS
SELECT bank_branch_id AS id FROM dbops.fn_pgtap_crea_filiale_bancaria('canali verbi');

CREATE TEMP TABLE _conti AS
SELECT v.et, v.sr, dbops.fn_pgtap_iban((SELECT id FROM _fil), v.iban) AS iban, NULL::bigint AS legame
  FROM (SELECT 'A1' AS et, soggetto_ruolo_id AS sr, 'CANALIVA1' AS iban FROM _m WHERE lato = 'A'
        UNION ALL SELECT 'A2', soggetto_ruolo_id, 'CANALIVA2' FROM _m WHERE lato = 'A'
        UNION ALL SELECT 'B1', soggetto_ruolo_id, 'CANALIVB1' FROM _m WHERE lato = 'B'
        UNION ALL SELECT 'C1', soggetto_ruolo_id, 'CANALIVC1' FROM _cli) v;

INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo)
SELECT iban, (SELECT id FROM _fil), true FROM _conti;

INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari (soggetto_ruolo_id, conto_bancario_id, uso, predefinito)
SELECT t.sr, c.id, 'INCASSO', false
  FROM _conti t
  JOIN anagrafiche.conti_bancari c ON c.iban = script.fn_normalizza_codice_bancario(t.iban);

UPDATE _conti t
   SET legame = l.id
  FROM anagrafiche.soggetti_ruoli_conti_bancari l
  JOIN anagrafiche.conti_bancari c ON c.id = l.conto_bancario_id
 WHERE c.iban = script.fn_normalizza_codice_bancario(t.iban) AND l.soggetto_ruolo_id = t.sr;

CREATE TEMP TABLE _psp AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('PSP uno canali'), 'PSP') AS uno,
       dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('PSP due canali'), 'PSP') AS due;
INSERT INTO anagrafiche.psp (soggetto_ruolo_id, descrizione)
SELECT uno, 'PSP uno canali' FROM _psp UNION ALL SELECT due, 'PSP due canali' FROM _psp;

CREATE FUNCTION pg_temp.centro(p_codice_interno text) RETURNS bigint LANGUAGE sql AS $fx$
  SELECT id FROM pagamenti.centri_riscossione WHERE codice_interno = p_codice_interno
$fx$;

CREATE FUNCTION pg_temp.legame(p_et text) RETURNS bigint LANGUAGE sql AS $fx$
  SELECT legame FROM _conti WHERE et = p_et
$fx$;

-- I dati di un canale: banca, centro BANCA, primo conto di A; p_altro vince.
CREATE FUNCTION pg_temp.dati(p_codice text, p_altro jsonb DEFAULT '{}') RETURNS jsonb LANGUAGE sql AS $fx$
  SELECT jsonb_build_object('codice', p_codice, 'descrizione', 'canale pgTAP', 'tipo', 'BANCA',
                            'centro_riscossione_id', pg_temp.centro('BANCA'),
                            'soggetto_ruolo_conto_bancario_id', pg_temp.legame('A1')) || p_altro
$fx$;

CREATE FUNCTION pg_temp.esito_crea(p_dati jsonb) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format('SELECT pagamenti.fn_crea_ente_incasso(%L::jsonb)', p_dati))
$fx$;

CREATE FUNCTION pg_temp.esito_modifica(p_id bigint, p_dati jsonb) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(
           format('SELECT pagamenti.fn_modifica_ente_incasso(%s, %L::jsonb)', p_id, p_dati))
$fx$;

-- ============================================================
-- 1-9) Il verbo che crea
-- ============================================================
SELECT is(pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_BANCA')), 'E_PERMESSO_NEGATO',
  '1) senza il livello sull''area pagamenti il canale non si crea');

DO $perm$
DECLARE m record;
BEGIN
  FOR m IN SELECT auth_user_id FROM _m LOOP
    PERFORM dbops.fn_pgtap_concedi_livello_area(m.auth_user_id, 'pagamenti', 'TUTTO');
    PERFORM dbops.fn_pgtap_concedi_azione(m.auth_user_id, 'registra_distinta');
    PERFORM dbops.fn_pgtap_concedi_azione(m.auth_user_id, 'governa_fondo_fattura');
  END LOOP;
END $perm$;

CREATE TEMP TABLE _e AS
SELECT pagamenti.fn_crea_ente_incasso(pg_temp.dati('PGTAP_CV_BANCA')) AS banca;

SELECT is(
  (SELECT format('%s|%s|%s', e.attivo, e.obsoleto_dal,
                 e.emittente_soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _m WHERE lato = 'A'))
     FROM pagamenti.enti_incasso e WHERE e.id = (SELECT banca FROM _e)),
  't||t',
  '2) col livello il canale nasce acceso e non ritirato, e l''azienda viene dal conto');

SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_X', jsonb_build_object('emittente_soggetto_ruolo_id',
      (SELECT soggetto_ruolo_id FROM _m WHERE lato = 'B')))),
  'E_CAMPO_NON_AMMESSO',
  '3) l''azienda non e'' un campo del form');

SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_X',
      jsonb_build_object('soggetto_ruolo_conto_bancario_id', pg_temp.legame('C1')))),
  'E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE',
  '4) il conto di un cliente non e'' il conto di un canale');

SELECT is(pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_BANCA')), 'uq_enti_incasso_emittente_codice',
  '5) lo stesso codice nella stessa azienda e'' un doppione');

DO $ctx$ BEGIN PERFORM pg_temp.agisce('B'); END $ctx$;
SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_BANCA',
      jsonb_build_object('soggetto_ruolo_conto_bancario_id', pg_temp.legame('B1')))),
  NULL,
  '6) lo stesso codice in un''altra azienda passa');
DO $ctx$ BEGIN PERFORM pg_temp.agisce('A'); END $ctx$;

SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_X',
      jsonb_build_object('soggetto_ruolo_id', (SELECT uno FROM _psp)))),
  'E_ENTE_INCASSO_RUOLO_SOLO_PSP',
  '7) il prestatore si indica solo su un canale PSP');

SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_X', '{"tipo": "PSP"}')),
  'E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO',
  '8) un canale PSP vuole il suo prestatore');

SELECT is(
  pg_temp.esito_crea(pg_temp.dati('PGTAP_CV_X',
      jsonb_build_object('centro_riscossione_id', pg_temp.centro('COMPENSAZIONI')))),
  'E_ENTE_INCASSO_CENTRO_INTERNO',
  '9) un centro interno non ha canali');

-- ============================================================
-- 10-12) Il verbo che modifica
-- ============================================================
DO $ctx$ BEGIN PERFORM pg_temp.agisce('B'); END $ctx$;
SELECT is(
  pg_temp.esito_modifica((SELECT banca FROM _e), '{"descrizione": "di un altro"}'),
  'E_ENTE_INCASSO_NON_TROVATO',
  '10) il canale di un''altra azienda non si trova');
DO $ctx$ BEGIN PERFORM pg_temp.agisce('A'); END $ctx$;

SELECT is(
  pg_temp.esito_modifica(-1, '{"descrizione": "non esiste"}'),
  'E_ENTE_INCASSO_NON_TROVATO',
  '11) un canale che non c''e'': la stessa risposta');

CREATE TEMP TABLE _mod AS
SELECT pagamenti.fn_modifica_ente_incasso((SELECT banca FROM _e), '{"descrizione": "canale cambiato"}') AS riga;

SELECT is(
  (SELECT format('%s|%s|%s|%s', m.riga ->> 'descrizione', m.riga ->> 'codice', e.descrizione, e.tipo)
     FROM _mod m JOIN pagamenti.enti_incasso e ON e.id = (m.riga ->> 'id')::bigint),
  'canale cambiato|PGTAP_CV_BANCA|canale cambiato|BANCA',
  '12) il delta scrive solo le chiavi mandate, e il verbo rende la riga');

-- ============================================================
-- 13-19) L'identita'
-- ============================================================
-- Il canale su cui lavora il resto del file e' di un PSP.
CREATE TEMP TABLE _p AS
SELECT pagamenti.fn_crea_ente_incasso(pg_temp.dati('PGTAP_CV_PSP',
           jsonb_build_object('tipo', 'PSP', 'soggetto_ruolo_id', (SELECT uno FROM _psp)))) AS id;

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p),
      jsonb_build_object('centro_riscossione_id', pg_temp.centro('POSTE'),
                         'soggetto_ruolo_conto_bancario_id', pg_temp.legame('A2'))),
  NULL,
  '13) prima della prima distinta centro e conto si correggono');

-- Una distinta in bozza, di ieri: basta lei a fermare l'identita'.
CREATE TEMP TABLE _d AS
SELECT pagamenti.fn_apri_distinta(
           p_centro_riscossione_id => pg_temp.centro('POSTE'),
           p_data_contabile        => script.fn_data_operativa() - 1,
           p_ente_incasso_id       => (SELECT id FROM _p)) AS id;

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p),
      jsonb_build_object('soggetto_ruolo_conto_bancario_id', pg_temp.legame('A1'))),
  'E_ENTE_INCASSO_IDENTITA_IMMUTABILE',
  '14) con una distinta, anche in bozza, il conto non si cambia');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p),
      jsonb_build_object('centro_riscossione_id', pg_temp.centro('BANCA'))),
  'E_ENTE_INCASSO_IDENTITA_IMMUTABILE',
  '15) ...ne'' il centro');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"tipo": "BANCA", "soggetto_ruolo_id": null}'),
  'E_ENTE_INCASSO_IDENTITA_IMMUTABILE',
  '16) ...ne'' il tipo');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p),
      jsonb_build_object('soggetto_ruolo_id', (SELECT due FROM _psp))),
  'E_ENTE_INCASSO_IDENTITA_IMMUTABILE',
  '17) ...ne'' il prestatore');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"descrizione": "con una distinta"}'),
  NULL,
  '18) ...ma la descrizione si''');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"attivo": false}'),
  'E_ATTIVO_BLOCK_SI_RITIRA',
  '19) un canale con una distinta non si spegne: si ritira');

-- ============================================================
-- 20-22) Il centro
-- ============================================================
-- I centri li scrive la fixture: qui si giudicano i guard, non il pannello.
CREATE FUNCTION pg_temp.esito_centro(p_codice_interno text, p_dati jsonb) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format(
           'SELECT dbops.fn_pgtap_scrivi_pagamenti(''pagamenti.centri_riscossione'', %L::jsonb, %L::jsonb)',
           p_dati, jsonb_build_object('id', pg_temp.centro(p_codice_interno))))
$fx$;

-- Un centro tutto suo: quelli del programma hanno anche altri figli.
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.centri_riscossione',
           jsonb_build_object('codice', v, 'codice_interno', v, 'descrizione', 'centro pgTAP',
                              'is_compensazione', false, 'is_fondo_fattura', false, 'attivo', true))
  FROM unnest(ARRAY['PGTAP_CV_PIENO', 'PGTAP_CV_VUOTO']) v;
SELECT pagamenti.fn_crea_ente_incasso(pg_temp.dati('PGTAP_CV_CENTRO',
           jsonb_build_object('centro_riscossione_id', pg_temp.centro('PGTAP_CV_PIENO'))));

SELECT is(pg_temp.esito_centro('PGTAP_CV_PIENO', '{"is_compensazione": true}'),
  'E_CENTRO_RISCOSSIONE_CON_CANALI',
  '20) un centro con dei canali non diventa interno');

SELECT is(pg_temp.esito_centro('PGTAP_CV_PIENO', '{"attivo": false}'),
  'E_ATTIVO_BLOCK_CHILDREN_ACTIVE',
  '21) un centro con un canale acceso non si spegne');

SELECT is(pg_temp.esito_centro('PGTAP_CV_VUOTO', '{"is_compensazione": true}'),
  'uq_centri_riscossione_compensazione',
  '22) un centro senza canali il guard lo lascia passare: lo ferma solo l''unicita'' del centro interno');

-- ============================================================
-- 23-29) Il ritiro
-- ============================================================
SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), jsonb_build_object('obsoleto_dal', script.fn_data_operativa())),
  'E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE',
  '23) con una distinta aperta il canale non si ritira');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), jsonb_build_object('obsoleto_dal', script.fn_data_operativa() + 1)),
  'E_ENTE_INCASSO_RITIRO_DATA_FUTURA',
  '24) la data di ritiro non e'' nel futuro');

SELECT is(
  (SELECT string_agg(format('%s=%s', m ->> 'codice', m ->> 'reason_key'), ',' ORDER BY o)
     FROM jsonb_array_elements(script.fn_check_ente_incasso_ritirabile(
              (SELECT id FROM _p), script.fn_data_operativa() - 2)) WITH ORDINALITY AS t(m, o)),
  'E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA=pagamenti.canali.ritiro.blocco.prima_di_una_distinta,'
  || 'E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE=pagamenti.canali.ritiro.blocco.con_distinte_aperte',
  '25) la lettura rende tutti i motivi, con la loro chiave');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), jsonb_build_object('obsoleto_dal', script.fn_data_operativa() - 2)),
  'E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA',
  '26) la data di ritiro non e'' prima dell''ultima distinta');

-- Su un altro canale: l'unica distinta e' di oggi ed e' annullata.
CREATE TEMP TABLE _annullata AS
SELECT pagamenti.fn_apri_distinta(
           p_centro_riscossione_id => pg_temp.centro('BANCA'),
           p_data_contabile        => script.fn_data_operativa(),
           p_ente_incasso_id       => (SELECT banca FROM _e)) AS id;
DO $an$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM _annullata), 'ANNULLATA');
END $an$;

SELECT is(
  pg_temp.esito_modifica((SELECT banca FROM _e), jsonb_build_object('obsoleto_dal', script.fn_data_operativa() - 5)),
  NULL,
  '27) una distinta annullata non conta per la data');

CREATE FUNCTION pg_temp.esito_psp(p_attivo boolean) RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format(
           'UPDATE anagrafiche.psp SET attivo = %L WHERE soggetto_ruolo_id = %s',
           p_attivo, (SELECT uno FROM _psp)))
$fx$;

SELECT is(pg_temp.esito_psp(false), 'E_PSP_ENTI_INCASSO_ATTIVI',
  '28) il PSP di un canale in uso non si spegne');

-- Il PSP e' comune, il canale e' di A: B e' fermato, ma non legge che un'altra azienda lo usa.
DO $ctx$ BEGIN PERFORM pg_temp.agisce('B'); END $ctx$;
SELECT is(pg_temp.esito_psp(false), 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
  '28-bis) lo spegne B, che non ha canali su quel PSP: il motivo generico');
DO $ctx$ BEGIN PERFORM pg_temp.agisce('A'); END $ctx$;

-- La distinta si registra: una riga da 100, su una fattura da 100 in una rata.
CREATE TEMP TABLE _f AS
SELECT b.fattura_id AS id FROM dbops.fn_pgtap_crea_fattura('canali verbi pagata', 'DRAFT',
                                   (SELECT billing_account_id FROM _cli)) b;
UPDATE vendite.fatture SET minimo = false, totale_a_pagare = 100 WHERE id = (SELECT id FROM _f);
INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo)
SELECT id, 1, script.fn_data_operativa(), 100 FROM _f;

CREATE TEMP TABLE _riga AS
SELECT (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
            'contabile_id', (SELECT id FROM _d),
            'riferimento_ente', 'PGTAP_CV_1',
            'data_pagamento', script.fn_data_operativa() - 1,
            'data_valuta', script.fn_data_operativa() - 1,
            'importo', 100,
            'fattura_id', (SELECT id FROM _f),
            'billing_account_id', (SELECT billing_account_id FROM _cli),
            'scadenza_id', (SELECT s.id FROM vendite.fatture_scadenze s WHERE s.fattura_id = (SELECT id FROM _f)),
            'stato_id', (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
                          WHERE s.codice_interno = 'ABBINATA')))
        ->> 'id')::bigint AS id;
DO $reg$ BEGIN
  PERFORM pagamenti.fn_cambia_stato_distinta((SELECT id FROM _d), 'VALIDATA');
  PERFORM * FROM pagamenti.fn_posta_contabile((SELECT id FROM _d), 1, 100.00, 0, 0.00);
END $reg$;

-- Una seconda distinta senza canale, per il caso 31, e un atto di rimborso, per il 32.
CREATE TEMP TABLE _senza AS
SELECT pagamenti.fn_apri_distinta(
           p_centro_riscossione_id => pg_temp.centro('POSTE'),
           p_data_contabile        => script.fn_data_operativa()) AS id;

CREATE TEMP TABLE _ecc AS
SELECT b.fattura_id AS id FROM dbops.fn_pgtap_crea_fattura('canali verbi eccedenza', 'DEFINITIVA',
                                   (SELECT billing_account_id FROM _cli)) b;
UPDATE vendite.fatture SET minimo = false, totale_a_pagare = 40 WHERE id = (SELECT id FROM _ecc);
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
           jsonb_build_object('fattura_id', (SELECT id FROM _ecc),
                              'billing_account_id', (SELECT billing_account_id FROM _cli),
                              'data_effettiva', script.fn_data_operativa(),
                              'data_registrazione', script.fn_data_operativa(),
                              'importo', 100));
CREATE TEMP TABLE _atto AS
SELECT pagamenti.fn_crea_sistemazione((SELECT id FROM _ecc), 'RIMBORSO', 60, NULL, 'canali verbi') AS id;

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), jsonb_build_object('obsoleto_dal', script.fn_data_operativa())),
  NULL,
  '29) registrata la distinta, il canale si ritira');

-- ============================================================
-- 30-41) Dopo il ritiro
-- ============================================================
CREATE FUNCTION pg_temp.esito_distinta() RETURNS text LANGUAGE sql AS $fx$
  SELECT dbops.fn_pgtap_codice_errore(format(
           $q$SELECT pagamenti.fn_apri_distinta(p_centro_riscossione_id => %s,
                         p_data_contabile => script.fn_data_operativa(), p_ente_incasso_id => %s)$q$,
           pg_temp.centro('POSTE'), (SELECT id FROM _p)))
$fx$;

SELECT is(pg_temp.esito_distinta(), 'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
  '30) su un canale ritirato non nasce una distinta');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
      $q$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_contabili',
                    '{"ente_incasso_id": %s}'::jsonb, '{"id": %s}'::jsonb)$q$,
      (SELECT id FROM _p), (SELECT id FROM _senza))),
  'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
  '31) ...ne'' una distinta che c''e'' gia'' vi si sposta');

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT * FROM pagamenti.fn_conferma_sistemazione(%s, %s)',
                                      (SELECT id FROM _atto), (SELECT id FROM _p))),
  'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
  '32) un rimborso non esce da un canale ritirato');

SELECT is(
  (SELECT s.stato::text FROM pagamenti.sistemazioni s WHERE s.id = (SELECT id FROM _atto)),
  'BOZZA',
  '33) ...e l''atto resta in BOZZA');

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT * FROM pagamenti.fn_ripensa_righe(%s, %L::jsonb, %L)',
      (SELECT id FROM _d),
      jsonb_build_array(jsonb_build_object('contabile_riga_id', (SELECT id FROM _riga),
          'destinazioni', jsonb_build_array(jsonb_build_object('tipo', 'DA_ATTRIBUIRE', 'importo', 100)))),
      'canale ritirato')),
  NULL,
  '34) gli incassi di un canale ritirato si ripensano');

SELECT is(
  (SELECT string_agg(format('%s|%s', c.meta ->> 'origine', c.ente_incasso_id = (SELECT id FROM _p)), ',')
     FROM pagamenti.vendite_contabili c
    WHERE c.ente_incasso_id = (SELECT id FROM _p) AND c.id <> (SELECT id FROM _d)),
  'RIPENSAMENTO|t',
  '35) ...e la distinta del ripensamento tiene il canale');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"descrizione": "ritirato"}'),
  NULL,
  '36) la descrizione di un canale ritirato si cambia');

SELECT is(pg_temp.esito_psp(false), NULL,
  '37) ritirato il canale, il PSP si spegne');

SELECT is(
  (SELECT v.canali_attivi::int FROM anagrafiche.vw_psp_dettaglio v
    WHERE v.soggetto_ruolo_id = (SELECT uno FROM _psp)),
  0,
  '38) ...e la pagina del PSP non lo conta');

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"obsoleto_dal": null}'),
  'E_ENTE_INCASSO_PSP_SPENTO',
  '39) col PSP spento la data di ritiro non si toglie');

DO $psp$ BEGIN PERFORM pg_temp.esito_psp(true); END $psp$;

SELECT is(
  pg_temp.esito_modifica((SELECT id FROM _p), '{"obsoleto_dal": null}'),
  NULL,
  '40) riacceso il PSP, la data si toglie');

SELECT is(pg_temp.esito_distinta(), NULL,
  '41) ...e una distinta nuova nasce');

-- ============================================================
-- 42-46) I cataloghi del pannello
-- ============================================================
CREATE TEMP TABLE _cat AS
SELECT t.codice_interno AS tabella
  FROM config.tabelle_gestibili t
 WHERE t.solo_super_admin;

SELECT is(
  (SELECT string_agg(tabella, ',' ORDER BY tabella) FROM _cat),
  'config.termini_pagamento,pagamenti.centri_riscossione,'
  || 'pagamenti.vendite_contabili_righe_stati,pagamenti.vendite_contabili_stati',
  '42) i quattro cataloghi condivisi li scrive solo un SUPER_ADMIN');

DO $perm$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _m WHERE lato = 'A'), 'config', 'TUTTO');
END $perm$;

-- Riscrive la descrizione com'e' sulla prima riga della tabella.
CREATE FUNCTION pg_temp.esito_pannello(p_tabella text, p_campo text, p_valore text) RETURNS text
LANGUAGE plpgsql AS $fx$
DECLARE v_id bigint;
BEGIN
  EXECUTE 'SELECT min(id) FROM ' || p_tabella::regclass INTO v_id;
  RETURN dbops.fn_pgtap_codice_errore(format('SELECT config.fn_pannello_scrivi(%L, %s, %L::jsonb)',
             p_tabella, v_id, jsonb_build_object(p_campo, p_valore)));
END $fx$;

SELECT is(
  (SELECT string_agg(COALESCE(pg_temp.esito_pannello(tabella, 'descrizione', 'pgTAP'), 'PASSA'), ',') FROM _cat),
  'E_PERMESSO_NEGATO,E_PERMESSO_NEGATO,E_PERMESSO_NEGATO,E_PERMESSO_NEGATO',
  '43) un operatore con TUTTO sulle due aree non li scrive');

SELECT is(pg_temp.esito_pannello('config.tipi_nota', 'descrizione', 'pgTAP'), NULL,
  '44) ...e un altro catalogo della stessa area si''');

CREATE TEMP TABLE _prima AS SELECT dbops.fn_pgtap_entra_come_super_admin('canali-verbi') AS contesto;

SELECT is(
  (SELECT string_agg(COALESCE(pg_temp.esito_pannello(tabella, 'descrizione', 'pgTAP'), 'PASSA'), ',') FROM _cat),
  'PASSA,PASSA,PASSA,PASSA',
  '45) il SUPER_ADMIN li scrive');

SELECT is(
  (SELECT string_agg(COALESCE(pg_temp.esito_pannello(tabella, 'codice_interno', 'PGTAP_CV_NO'), 'PASSA'), ',') FROM _cat),
  'E_CODICE_NON_MODIFICABILE,E_CODICE_NON_MODIFICABILE,'
  || 'E_CODICE_NON_MODIFICABILE,E_CODICE_NON_MODIFICABILE',
  '46) ...ma il codice interno non lo cambia nemmeno lui');

DO $ctx$ BEGIN PERFORM dbops.fn_pgtap_rimetti_contesto((SELECT contesto FROM _prima)); END $ctx$;

-- ============================================================
-- 47) La struttura
-- ============================================================
SELECT matches(
  (SELECT p.prosrc FROM pg_catalog.pg_proc p
    WHERE p.oid = 'pagamenti.trgfn_vendite_contabili_emittente'::regproc),
  'FOR KEY SHARE',
  '47) la distinta che nasce tiene bloccato il suo canale');

-- ============================================================
-- 48) I null dentro le colonne jsonb
-- ============================================================
CREATE TEMP TABLE _nulli AS
SELECT pagamenti.fn_crea_ente_incasso(pg_temp.dati('PGTAP_CV_NULLI',
         '{"regole_match": {"prefisso": null, "lunghezza": 5}, "meta": {"nota": null}}'::jsonb)) AS id;

SELECT is(
  (SELECT jsonb_build_array(e.regole_match, e.meta)
     FROM pagamenti.enti_incasso e WHERE e.id = (SELECT id FROM _nulli)),
  '[{"prefisso": null, "lunghezza": 5}, {"nota": null}]'::jsonb,
  '48) i null dentro regole_match e meta restano');

SELECT * FROM finish();
ROLLBACK;
