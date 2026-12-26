-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La finestra di correzione dell'identificativo fiscale (codice fiscale, partita IVA, stato).
--   anagrafiche.fn_aziende_dei_conti_del_soggetto          (20261205-16)
--   anagrafiche.fn_check_verifica_soggetto, sul BB          (-17)
--   anagrafiche.fn_soggetto_documenti_fiscali_emittenti    (20261226-68)
--   anagrafiche.fn_check_correzione_id_fiscale             (-19)
--   anagrafiche.fn_id_fiscale_bloccato(soggetto, valore)   (-20, la vecchia ritirata da -23)
--   anagrafiche.fn_soggetto_id_fiscale_bloccato            (-21)
--   anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile (-22; il motivo solo col livello: 20261206-09)
--   anagrafiche.fn_ha_livello_correzione_id_fiscale       (20261206-07, letta da -08 e -09)
--   Brief: brief-db-accessi-area-clienti §5.6.5 punto 4 (D-P8, D-P12 c, E-7), §5.15.6 (L4, Q-FI-1 … Q-FI-4),
--          §5.15.8 (V-L4-1).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): una fattura in bozza senza istantanea
--   col suo mondo (azienda A, operatore, cliente S: dbops.fn_pgtap_crea_fattura),
--   un'azienda B col suo operatore, un SUPER_ADMIN; per la gerarchia, un ente di
--   San Marino con lo stesso identificativo di S e un conto figlio di quello di S.
-- ⛔ NON PROVATO, e dichiarato: la fattura NUMERATA e la ricevuta. La numerata
--   ha sempre l'istantanea (la bozza non esce senza), quindi la prova il ramo
--   dell'istantanea (11-13); la ricevuta vuole un conto del canale SHOP, che
--   nessuna strada del database crea (il limite di
--   shop/test-ricevute-nella-grammatica-documenti-v1).
-- ⛔ NON PROVATO, e dichiarato: la finestra che si RIAPRE quando la bozza esce.
--   La bozza esce col reset del lotto (vendite.fn_cleanup_fatture_by_ids, del
--   solo proprietario: il test resta sul runner dell'app); nessuno stato
--   abortivo vale oggi per la fattura. Che la bozza senza istantanea e senza
--   numero non chiuda la finestra lo prova il 5.
--
-- Elenco test (plan 25):
--   La forma
--    1) le funzioni: le aziende dei conti e la check STABLE DEFINER; i documenti fiscali, la regola e il livello STABLE INVOKER
--    2) una sola regola: la firma col solo valore e' ritirata
--    3) ⭐ presidio: la sola famiglia fiscale e' FATTURA (una nuova va in fn_soggetto_documenti_fiscali_emittenti)
--   La finestra aperta
--    4) ⛔ l'operatore di A senza il livello TUTTO: E_SOGGETTO_ID_FISCALE_IMMUTABILE
--    5) col livello: la check e' vuota (la bozza senza istantanea non conta) e il form accende la partita IVA
--    6) ⭐ l'operatore di A corregge codice fiscale e partita IVA: passa
--    6-bis) ... e i due valori sono quelli nuovi
--    7) ⛔ ... ma svuotare resta del SUPER_ADMIN (Q-FI-3): E_SOGGETTO_ID_FISCALE_IMMUTABILE
--   Un'altra azienda (Q-FI-2)
--    8) la check per l'operatore di B: E_MODIFICA_RISERVATA_AMMINISTRATORE (guide/architettura-permessi §6.5), e il form spegne
--    9) ⛔ l'operatore di B corregge: E_MODIFICA_RISERVATA_AMMINISTRATORE
--   10) l'azienda A come soggetto: la corregge chi la ha nel perimetro, non B
--   La gerarchia di conti (Q-FI-4)
--   11) la check di S: E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI
--   12) ... e quella dell'altro soggetto, dal lato del figlio
--   13) ⛔ l'operatore di A corregge S: E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI
--   La finestra chiusa dal documento (Q-FI-1); il suo motivo parla per primo
--   14) la bozza prende l'istantanea: la check del cliente e quella dell'azienda dicono il documento fiscale
--   15) ⛔ l'operatore di A corregge: E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE
--   15-bis) ⭐ B, col documento e la gerarchia di A: un motivo generico solo, che non parla di niente
--   16) il form dell'operatore di A spegne la partita IVA
--   16-bis) ⛔ senza il livello TUTTO, a finestra chiusa: E_SOGGETTO_ID_FISCALE_IMMUTABILE, non il motivo
--   16-ter) ⛔ senza utente di sessione, a finestra chiusa: E_SOGGETTO_ID_FISCALE_IMMUTABILE
--   Il SUPER_ADMIN
--   17) per lui la finestra non c'e': la check e' vuota anche col documento e la gerarchia
--   La chiamata e la verifica
--   18) ⛔ id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA
--   19) soggetto inesistente: la check e' vuota, nemmeno il documento fiscale
--   20) la verifica (L3) legge i conti dal BB: per A nessun motivo
--   21) ... per B il suo motivo
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: in testa. Gli helper aprono e RICHIUDONO da se' la
--   finestra dove serve (e' il loro contratto).
SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il contesto lo apre il builder della fattura, e
--   il test lo sposta fra gli operatori delle due aziende e il SUPER_ADMIN.

SELECT plan(25);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE t_f AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('finestra identificativo');

-- Il cliente S, società (codice fiscale uguale alla partita IVA).
CREATE TEMP TABLE t_s AS
SELECT sr.soggetto_id
  FROM anagrafiche.billing_account ba
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ba.soggetto_ruolo_id
 WHERE ba.id = (SELECT billing_account_id FROM t_f);

-- L'azienda A come soggetto.
CREATE TEMP TABLE t_ea AS
SELECT sr.soggetto_id
  FROM anagrafiche.soggetti_ruoli sr
 WHERE sr.id = (SELECT emittente_soggetto_ruolo_id FROM t_f);

CREATE TEMP TABLE t_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_sa AS
SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-finestra', true);

-- Le due partite IVA della correzione.
CREATE TEMP TABLE t_piva AS
SELECT dbops.fn_pgtap_piva_libera() AS nuova;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_f)); END $ctx$;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
  (SELECT array_agg(p.proname::text || ':' || p.provolatile::text || ':' || p.prosecdef::text ORDER BY p.proname)
     FROM pg_proc p
    WHERE p.oid IN ('anagrafiche.fn_aziende_dei_conti_del_soggetto(uuid)'::regprocedure,
                    'anagrafiche.fn_soggetto_documenti_fiscali_emittenti(uuid)'::regprocedure,
                    'anagrafiche.fn_check_correzione_id_fiscale(uuid)'::regprocedure,
                    'anagrafiche.fn_id_fiscale_bloccato(uuid,text)'::regprocedure,
                    'anagrafiche.fn_ha_livello_correzione_id_fiscale(integer)'::regprocedure)),
  ARRAY['fn_aziende_dei_conti_del_soggetto:s:true',
        'fn_check_correzione_id_fiscale:s:true',
        'fn_ha_livello_correzione_id_fiscale:s:false',
        'fn_id_fiscale_bloccato:s:false',
        'fn_soggetto_documenti_fiscali_emittenti:s:false'],
  '1) le aziende dei conti e la check STABLE DEFINER; i documenti fiscali, la regola e il livello STABLE INVOKER');

SELECT is(
  (SELECT array_agg(pg_get_function_identity_arguments(p.oid))
     FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'anagrafiche'
      AND p.proname = 'fn_id_fiscale_bloccato'),
  ARRAY['p_soggetto_id uuid, p_valore text'],
  '2) una sola regola: la firma col solo valore e'' ritirata');

SELECT is(
  (SELECT array_agg(fd.codice_interno::text ORDER BY fd.codice_interno)
     FROM vendite.famiglie_documento fd
    WHERE fd.ammette_regole_fiscali),
  ARRAY['FATTURA'],
  '3) la sola famiglia fiscale e'' FATTURA: una nuova va aggiunta a anagrafiche.fn_soggetto_documenti_fiscali_emittenti');

-- ============================================================
-- La finestra aperta
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    (SELECT nuova FROM t_piva), (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
  '4) l''operatore di A senza il livello TUTTO sul soggetto: rifiutato');

SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_f), 'anagrafiche', 'TUTTO');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_b), 'anagrafiche', 'TUTTO');

SELECT is(
  jsonb_build_array(
    anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)),
    anagrafiche.fn_soggetto_id_fiscale_bloccato((SELECT soggetto_id FROM t_s), 'partita_iva')),
  '[[], false]'::jsonb,
  '5) col livello: la check e'' vuota e il form accende la partita IVA');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET codice_fiscale = %1$L, partita_iva = %1$L WHERE id = %2$L$$,
    (SELECT nuova FROM t_piva), (SELECT soggetto_id FROM t_s))),
  NULL,
  '6) l''operatore di A corregge codice fiscale e partita IVA: passa');

SELECT is(
  (SELECT s.codice_fiscale || ' ' || s.partita_iva FROM anagrafiche.soggetti s
    WHERE s.id = (SELECT soggetto_id FROM t_s)),
  (SELECT nuova || ' ' || nuova FROM t_piva),
  '6-bis) ... e i due valori sono quelli nuovi');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET codice_fiscale = NULL WHERE id = %L$$,
    (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
  '7) svuotare il codice fiscale resta del SUPER_ADMIN, anche dentro la finestra');

-- ============================================================
-- Un'altra azienda (Q-FI-2)
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_b)); END $ctx$;

SELECT is(
  jsonb_build_array(
    anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)) -> 0 ->> 'codice',
    anagrafiche.fn_soggetto_id_fiscale_bloccato((SELECT soggetto_id FROM t_s), 'partita_iva')),
  '["E_MODIFICA_RISERVATA_AMMINISTRATORE", true]'::jsonb,
  '8) la check per l''operatore di B: il motivo generico, e il form spegne');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    dbops.fn_pgtap_piva_libera(), (SELECT soggetto_id FROM t_s))),
  'E_MODIFICA_RISERVATA_AMMINISTRATORE',
  '9) l''operatore di B corregge: rifiutato col motivo');

CREATE TEMP TABLE t_10 AS
SELECT anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_ea)) -> 0 ->> 'codice' AS per_b;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_f)); END $ctx$;

SELECT is(
  jsonb_build_array(
    (SELECT per_b FROM t_10),
    anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_ea))),
  '["E_MODIFICA_RISERVATA_AMMINISTRATORE", []]'::jsonb,
  '10) l''azienda A come soggetto: per B e'' di un''altra azienda, per A la finestra e'' aperta');

-- ============================================================
-- La gerarchia di conti (Q-FI-4)
-- ============================================================
-- Un ente di San Marino con lo stesso identificativo di S (la chiave e' lo
--   stato con l'identificativo), e un suo conto figlio di quello di S.
CREATE TEMP TABLE t_t AS
SELECT dbops.fn_pgtap_crea_soggetto_pg(
         'pgTAP gemello estero', 5,
         (SELECT st.id FROM config.stati st WHERE st.codice_iso2 = 'SM')::integer,
         (SELECT nuova FROM t_piva)) AS soggetto_id;

CREATE TEMP TABLE t_tr AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo((SELECT soggetto_id FROM t_t), 'CL') AS soggetto_ruolo_id;

CREATE TEMP TABLE t_tb AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba(
  'pgTAP gemello', (SELECT utility_id FROM t_f), NULL, (SELECT soggetto_ruolo_id FROM t_tr));

UPDATE anagrafiche.billing_account
   SET parent_account_id = (SELECT billing_account_id FROM t_f),
       valido_dal        = script.fn_data_operativa()
 WHERE id = (SELECT billing_account_id FROM t_tb);

SELECT is(
  anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)) -> 0 ->> 'codice',
  'E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI',
  '11) la check di S: un suo conto e'' padre del conto di un altro soggetto');

SELECT is(
  anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_t)) -> 0 ->> 'codice',
  'E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI',
  '12) ... e quella dell''altro soggetto, dal lato del figlio');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    dbops.fn_pgtap_piva_libera(), (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI',
  '13) l''operatore di A corregge S: rifiutato col motivo');

-- ============================================================
-- La finestra chiusa dal documento (Q-FI-1)
-- ============================================================
-- La bozza prende l'istantanea come al passo DRAFT del lotto.
SELECT vendite.fn_snapshot_intestazione_fattura((SELECT fattura_id FROM t_f));

-- ⭐ fn_soggetto_documenti_fiscali_emittenti gira coi permessi di chi la chiama: il
--   caso la legge dalla check, che e' DEFINER e vede ogni azienda.
SELECT is(
  jsonb_build_array(
    anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)) -> 0 ->> 'codice',
    anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_ea)) -> 0 ->> 'codice'),
  '["E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE", "E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE"]'::jsonb,
  '14) la bozza con l''istantanea: la check del cliente e quella dell''azienda dicono il documento fiscale');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    dbops.fn_pgtap_piva_libera(), (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE',
  '15) l''operatore di A corregge dopo l''istantanea: rifiutato col motivo');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_b)); END $ctx$;

SELECT is(
  anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)),
  '[{"codice": "E_MODIFICA_RISERVATA_AMMINISTRATORE", "reason": "RISERVATA_AMMINISTRATORE",
     "reason_key": "common.azione_reason.riservata_amministratore", "dettaglio": {}, "valori": []}]'::jsonb,
  '15-bis) l''operatore di B: un motivo solo, che non dice del documento ne'' dei conti di A');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_f)); END $ctx$;

SELECT is(
  anagrafiche.fn_soggetto_id_fiscale_bloccato((SELECT soggetto_id FROM t_s), 'partita_iva'),
  true,
  '16) il form dell''operatore di A spegne la partita IVA');

-- Il motivo della finestra lo sente solo chi ha il livello (V-L4-1): si porta
--   l'operatore di A a LETTURA, poi gli si rende TUTTO; poi la sessione senza utente.
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_f), 'anagrafiche', 'LETTURA');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    dbops.fn_pgtap_piva_libera(), (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
  '16-bis) senza il livello TUTTO, a finestra chiusa: non si cambia, senza il motivo della finestra');

SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_f), 'anagrafiche', 'TUTTO');

SET LOCAL app.current_user_id = '';

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET partita_iva = %L WHERE id = %L$$,
    dbops.fn_pgtap_piva_libera(), (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
  '16-ter) senza utente di sessione, a finestra chiusa: non si cambia, senza il motivo della finestra');

-- ============================================================
-- Il SUPER_ADMIN
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_sa)); END $ctx$;

SELECT is(
  anagrafiche.fn_check_correzione_id_fiscale((SELECT soggetto_id FROM t_s)),
  '[]'::jsonb,
  '17) per il SUPER_ADMIN la finestra non c''e'': la check e'' vuota anche col documento e la gerarchia');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_f)); END $ctx$;

-- ============================================================
-- La chiamata e la verifica
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_check_correzione_id_fiscale(NULL)$$),
  'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '18) soggetto NULL: chiamata non valida');

SELECT is(
  anagrafiche.fn_check_correzione_id_fiscale(uuidv7()),
  '[]'::jsonb,
  '19) soggetto inesistente: nessun motivo, nemmeno il documento fiscale');

SELECT is(
  anagrafiche.fn_check_verifica_soggetto((SELECT soggetto_id FROM t_s)),
  '[]'::jsonb,
  '20) la verifica legge i conti dal BB: per l''operatore di A nessun motivo');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_b)); END $ctx$;

SELECT is(
  anagrafiche.fn_check_verifica_soggetto((SELECT soggetto_id FROM t_s)) -> 0 ->> 'codice',
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '21) ... per l''operatore di B il suo motivo');

SELECT * FROM finish();
ROLLBACK;
