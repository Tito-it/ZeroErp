-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: le asserzioni di perimetro (11-13) girano dopo
--   `ALTER TABLE anagrafiche.resellers FORCE ROW LEVEL SECURITY`, dentro
--   questa transazione: cosi' l'owner subisce la policy come l'applicazione,
--   e il ROLLBACK la spegne. Il 14 accende anche FORCE su
--   anagrafiche.resellers per provare che il guard del soggetto la scavalca.
-- pgTAP test per Zero ERP
--
-- Test: il reseller e' una riga per azienda (D-R-25 di Tid, 2026-12-19).
--   Lo stesso soggetto, con lo stesso ruolo RE, ha un reseller per ogni
--   azienda con cui lavora: codice, descrizione e ritiro sono di quella
--   azienda. Il billing account prende solo un reseller della sua azienda
--   (D-R-15), e il reseller di un'azienda lo vede l'operatore di
--   quell'azienda (D-R-22).
-- Oggetti: anagrafiche.resellers (emittente_soggetto_ruolo_id, l'unicita' per
--   ruolo e azienda, la policy rls_resellers_ef_whitelist),
--   anagrafiche.fn_crea_reseller, anagrafiche.fn_guard_ba_reseller_azienda e i
--   suoi due trigger differiti, anagrafiche.fn_resellers_proponibili,
--   anagrafiche.vw_soggetti_ruoli_stato,
--   anagrafiche.trgfn_soggetti_guard_ruoli_accesi,
--   anagrafiche.vw_resellers_dettaglio.
-- ChangeSet: 20261219-01 … -24.
-- Brief: brief-db-reseller §7.6, §6.6.2.
--
-- Elenco test (plan 16):
--   1) fn_crea_reseller, dall'operatore di A e da quello di B: due reseller
--      sullo stesso ruolo, uno per azienda, con due codici
--   2) un secondo reseller per la stessa azienda e' rifiutato
--   3) l'azienda di un reseller non cambia -> E_COLONNA_NON_MODIFICABILE
--   4) il billing account di A col reseller di B -> E_BA_RESELLER_ALTRA_AZIENDA
--   5) il billing account di A col reseller di A passa
--   6) il cambio d'azienda del billing account, col reseller dell'azienda di
--      prima -> E_BA_RESELLER_ALTRA_AZIENDA
--   7) il reseller ritirato presso A non entra in un billing account nuovo di A
--   8) ... e il reseller dello stesso soggetto presso B resta: un billing
--      account di B lo prende
--   9) vw_soggetti_ruoli_stato: il ruolo RE e' acceso e utilizzabile finche'
--      un suo reseller lo e'
--  10) fn_resellers_proponibili: i reseller accesi e non ritirati
--      dell'azienda del billing account
--  11) l'operatore di A vede il reseller di A, non quello di B
--  12) la veste CLIENTE non vede reseller
--  13) senza veste non si vede nessun reseller
--  14) il soggetto non si spegne finche' ha un reseller acceso presso B,
--      anche per l'operatore di A, che quel reseller non lo vede
--  15) l'operatore di A non scrive un reseller per B -> E_SCOPE_EMITTENTE
--  16) il guard dei ruoli accesi e' SECURITY DEFINER (senza, il 14 sarebbe
--      verde anche con un guard INVOKER: il runner e' il proprietario)
--  17) fn_resellers_proponibili per un billing account che non c'e': nessuna
--      riga, anche se l'azienda predefinita ha un reseller acceso (il
--      risolutore dell'azienda, per un id che non c'e', risponde con la
--      predefinita). La predefinita, se l'installazione non ce l'ha, e' una
--      terza azienda della fixture; il suo reseller, su un soggetto nuovo,
--      si costruisce da proprietario, senza utente di sessione.
--  18) vw_resellers_dettaglio, per l'operatore di A: la riga di A col suo
--      soggetto e la sua azienda, non quella di B dello stesso soggetto
--  La ricerca universale (brief-db-reseller §6.6.6, §6.6.8)
--  19) il catalogo: il reseller ha la sua tabella per il codice e per l'esistenza
--  20) l'operatore di A trova il soggetto che e' reseller anche per A, non quello
--      che e' reseller solo per B
--  21) il dettaglio dell'operatore di A: una riga sola, il reseller di A col suo
--      entita_id; per il reseller solo di B nessun dettaglio
--
-- Scopo:
--   ogni caso si COSTRUISCE: due aziende coi loro operatori
--   (fn_pgtap_crea_emittente_operatore), i reseller dalla madre nel contesto
--   dell'operatore di ciascuna, i billing account dal builder legati
--   all'azienda.
--   ⚠️ Il 3 lo fa un trigger generato (il lucchetto della colonna): c'e' solo
--     dopo la ricostruzione delle automazioni.
--   ⚠️ Il 6 cambia l'azienda di un billing account senza storia, senza padre
--     ne' figli: gli altri cancelli del cambio d'azienda tacciono.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre la fixture: due aziende, e
--   l'operatore di ciascuna crea il suo reseller.
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- p_lato: 'A' o 'B', l'etichetta della fixture, nessuna colonna dietro.
CREATE OR REPLACE FUNCTION pg_temp.az(p_lato text)
RETURNS anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE
LANGUAGE sql AS $f$ SELECT soggetto_ruolo_id FROM _mondi WHERE lato = p_lato $f$;

CREATE OR REPLACE FUNCTION pg_temp.utente(p_lato text)
RETURNS integer   -- django.auth_user.id, a cui il DB non si lega
LANGUAGE sql AS $f$ SELECT auth_user_id FROM _mondi WHERE lato = p_lato $f$;

-- I clienti, prima del contesto (il trigger z90 del BA scriverebbe un secondo
-- legame): due conti di A e uno di B.
CREATE TEMP TABLE _ba (etichetta text PRIMARY KEY, ba_id bigint);
INSERT INTO _ba
SELECT 'A1', c.billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('reseller az A1', NULL, pg_temp.az('A')) c;
INSERT INTO _ba
SELECT 'A2', c.billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('reseller az A2', NULL, pg_temp.az('A')) c;
INSERT INTO _ba
SELECT 'B1', c.billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('reseller az B1', NULL, pg_temp.az('B')) c;

CREATE OR REPLACE FUNCTION pg_temp.ba(p_etichetta text)
RETURNS anagrafiche.billing_account.id%TYPE
LANGUAGE sql AS $f$ SELECT ba_id FROM _ba WHERE etichetta = p_etichetta $f$;

CREATE TEMP TABLE _sogg AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Reseller per azienda uno pgTAP') AS s1,
       dbops.fn_pgtap_crea_soggetto_pg('Reseller per azienda due pgTAP') AS s2,
       dbops.fn_pgtap_crea_soggetto_pg('Reseller per azienda tre pgTAP') AS s3;

-- Il requisito degli indirizzi del reseller, costruito VUOTO: e' configurazione
-- dell'amministratore, non l'oggetto del test (come test-reseller-billing-account-v1).
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'RE');

CREATE TEMP TABLE _res (etichetta text PRIMARY KEY, reseller_id bigint, sr_id bigint);

-- p_etichetta: il nome del caso nel test; p_soggetto: s1 o s2 della fixture.
CREATE OR REPLACE FUNCTION pg_temp.crea_reseller(p_etichetta text, p_lato text, p_soggetto uuid)
RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(pg_temp.utente(p_lato));
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO _res
    SELECT p_etichetta, r.reseller_id, r.soggetto_ruolo_id
      FROM anagrafiche.fn_crea_reseller(p_soggetto,
               jsonb_build_object('descrizione', 'Reseller ' || p_etichetta || ' pgTAP')) r;
    SET CONSTRAINTS ALL IMMEDIATE;
END
$f$;

SELECT pg_temp.crea_reseller('RA',  'A', (SELECT s1 FROM _sogg));
SELECT pg_temp.crea_reseller('RB',  'B', (SELECT s1 FROM _sogg));
SELECT pg_temp.crea_reseller('RA2', 'A', (SELECT s2 FROM _sogg));
SELECT pg_temp.crea_reseller('RB2', 'B', (SELECT s2 FROM _sogg));
-- s3 e' reseller solo per B: il caso della ricerca (20, 21).
SELECT pg_temp.crea_reseller('RB3', 'B', (SELECT s3 FROM _sogg));

CREATE OR REPLACE FUNCTION pg_temp.r(p_etichetta text)
RETURNS anagrafiche.resellers.id%TYPE
LANGUAGE sql AS $f$ SELECT reseller_id FROM _res WHERE etichetta = p_etichetta $f$;

CREATE OR REPLACE FUNCTION pg_temp.sr(p_etichetta text)
RETURNS anagrafiche.soggetti_ruoli.id%TYPE
LANGUAGE sql AS $f$ SELECT sr_id FROM _res WHERE etichetta = p_etichetta $f$;

-- Da qui agisce l'operatore di A.
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('A'));

-- Un billing account nuovo dello stesso cliente di p_come_ba, col reseller alla
-- nascita: nasce nell'azienda di chi agisce (una saga: l'istanza pretende il suo
-- BA a fine finestra).
CREATE OR REPLACE FUNCTION pg_temp.nuovo_ba(
    p_etichetta text,
    p_come_ba   anagrafiche.billing_account.id%TYPE,
    p_reseller  anagrafiche.billing_account.reseller_id%TYPE)
RETURNS anagrafiche.billing_account.id%TYPE
LANGUAGE plpgsql AS $f$
DECLARE
    r    record;
    v_iu anagrafiche.istanze_utilities.id%TYPE;
    v_ba anagrafiche.billing_account.id%TYPE;
BEGIN
    SELECT ba.soggetto_ruolo_id, sr.soggetto_id, ba.utility_id, ba.categoria_cliente_id
      INTO r
      FROM anagrafiche.billing_account ba
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ba.soggetto_ruolo_id
     WHERE ba.id = p_come_ba;
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, codice)
    VALUES (r.soggetto_id, true, 'TST-RAZ-' || p_etichetta) RETURNING id INTO v_iu;
    INSERT INTO anagrafiche.billing_account
           (istanza_utility_id, soggetto_ruolo_id, utility_id, categoria_cliente_id,
            valido_dal, reseller_id)
    VALUES (v_iu, r.soggetto_ruolo_id, r.utility_id, r.categoria_cliente_id,
            script.fn_data_operativa(), p_reseller)
    RETURNING id INTO v_ba;
    SET CONSTRAINTS ALL IMMEDIATE;
    INSERT INTO _ba VALUES (p_etichetta, v_ba);
    RETURN v_ba;
END
$f$;

-- ============================================================
-- 1-3. Il reseller e' una riga per azienda
-- ============================================================
SELECT ok(
    (SELECT ra.soggetto_ruolo_id = rb.soggetto_ruolo_id
            AND ra.emittente_soggetto_ruolo_id = pg_temp.az('A')
            AND rb.emittente_soggetto_ruolo_id = pg_temp.az('B')
            AND ra.codice <> rb.codice
            AND ra.codice ~ '^RES-[0-9]+$' AND rb.codice ~ '^RES-[0-9]+$'
       FROM anagrafiche.resellers ra, anagrafiche.resellers rb
      WHERE ra.id = pg_temp.r('RA') AND rb.id = pg_temp.r('RB')),
    '1) lo stesso ruolo ha un reseller per A e uno per B, con due codici');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_crea_reseller(
                                          (SELECT s1 FROM _sogg),
                                          '{"descrizione": "Doppione pgTAP"}'::jsonb)$$),
    'uq_resellers_ruolo_emittente',
    '2) un secondo reseller per la stessa azienda e'' rifiutato');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.resellers
                                      SET emittente_soggetto_ruolo_id = pg_temp.az('B')
                                    WHERE id = pg_temp.r('RA2')$$),
    'E_COLONNA_NON_MODIFICABILE',
    '3) l''azienda di un reseller non cambia');

-- ============================================================
-- 4-6. Il reseller del billing account e' della sua azienda (D-R-15)
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.billing_account
                                      SET reseller_id = pg_temp.r('RB')
                                    WHERE id = pg_temp.ba('A1')$$),
    'E_BA_RESELLER_ALTRA_AZIENDA',
    '4) il billing account di A col reseller di B e'' rifiutato');

SELECT lives_ok(
    $$UPDATE anagrafiche.billing_account SET reseller_id = pg_temp.r('RA')
       WHERE id = pg_temp.ba('A1')$$,
    '5) il billing account di A col reseller di A passa');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.emittenti_fiscali_billing_account
                                      SET emittente_soggetto_ruolo_id = pg_temp.az('B')
                                    WHERE billing_account_id = pg_temp.ba('A1')$$),
    'E_BA_RESELLER_ALTRA_AZIENDA',
    '6) il billing account non cambia azienda col reseller dell''azienda di prima');

-- ============================================================
-- 7-10. Il ritiro presso A non tocca B
-- ============================================================
UPDATE anagrafiche.resellers SET obsoleto_dal = script.fn_data_operativa()
 WHERE id = pg_temp.r('RA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.nuovo_ba('N', pg_temp.ba('A2'), pg_temp.r('RA'))$$),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '7) il reseller ritirato presso A non entra in un billing account nuovo di A');

SELECT lives_ok(
    $$UPDATE anagrafiche.billing_account SET reseller_id = pg_temp.r('RB')
       WHERE id = pg_temp.ba('B1')$$,
    '8) il reseller dello stesso soggetto presso B resta: il billing account di B lo prende');

SELECT ok(
    (SELECT v.acceso AND NOT v.ritirato AND v.utilizzabile
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = (SELECT sr_id FROM _res WHERE etichetta = 'RA')),
    '9) il ruolo RE e'' acceso e utilizzabile finche'' un suo reseller lo e''');

SELECT is(
    -- ⚠️ Le due liste hanno lunghezze diverse: un array di array le vorrebbe
    --   uguali, quindi ognuna si confronta come testo.
    ARRAY[(SELECT coalesce(array_agg(p.reseller_id ORDER BY p.reseller_id), '{}')::text
             FROM anagrafiche.fn_resellers_proponibili(pg_temp.ba('A2')) p
            WHERE p.reseller_id IN (pg_temp.r('RA'), pg_temp.r('RB'), pg_temp.r('RA2'), pg_temp.r('RB2'))),
          (SELECT coalesce(array_agg(p.reseller_id ORDER BY p.reseller_id), '{}')::text
             FROM anagrafiche.fn_resellers_proponibili(pg_temp.ba('B1')) p
            WHERE p.reseller_id IN (pg_temp.r('RA'), pg_temp.r('RB'), pg_temp.r('RA2'), pg_temp.r('RB2')))],
    ARRAY[ARRAY[pg_temp.r('RA2')]::text,
          (SELECT array_agg(x ORDER BY x) FROM unnest(ARRAY[pg_temp.r('RB'), pg_temp.r('RB2')]) x)::text],
    '10) fn_resellers_proponibili: i reseller accesi e non ritirati dell''azienda del billing account');

-- ============================================================
-- 11-16. Chi vede che cosa (D-R-22)
-- ============================================================
-- RA2 si spegne, RB2 resta acceso: il caso del 14.
UPDATE anagrafiche.resellers SET attivo = false WHERE id = pg_temp.r('RA2');

-- ⭐ Da qui l'owner subisce la RLS di anagrafiche.resellers, come l'app. Il
--   ROLLBACK finale la spegne.
-- ⚠️ lock_timeout: e' DDL su una tabella condivisa, meglio un errore leggibile
--   che un'attesa muta dietro un'altra sessione.
SET LOCAL lock_timeout = '5s';
ALTER TABLE anagrafiche.resellers FORCE ROW LEVEL SECURITY;
RESET lock_timeout;

SELECT is(
    (SELECT array_agg(r.id ORDER BY r.id) FROM anagrafiche.resellers r
      WHERE r.id IN (pg_temp.r('RA'), pg_temp.r('RB'))),
    ARRAY[pg_temp.r('RA')],
    '11) l''operatore di A vede il reseller di A, non quello di B');

SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);

SELECT is(
    (SELECT count(*) FROM anagrafiche.resellers r
      WHERE r.id IN (pg_temp.r('RA'), pg_temp.r('RB'))),
    0::bigint,
    '12) la veste CLIENTE non vede reseller');

SELECT set_config('app.ruolo_applicativo', '', true);

SELECT is(
    (SELECT count(*) FROM anagrafiche.resellers r
      WHERE r.id IN (pg_temp.r('RA'), pg_temp.r('RB'))),
    0::bigint,
    '13) senza veste non si vede nessun reseller');

SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);

-- La vista della lista e del dettaglio e' security_invoker: vale la policy della
-- tabella. Il soggetto e l'azienda si leggono dalle loro tabelle, senza RLS.
SELECT is(
    (SELECT string_agg(format('%s|%s|%s|%s', v.id, v.ragione_sociale_completa,
                              v.emittente_soggetto_ruolo_id, v.emittente_ragione_sociale), ' ; ')
       FROM anagrafiche.vw_resellers_dettaglio v
      WHERE v.id IN (pg_temp.r('RA'), pg_temp.r('RB'))),
    (SELECT format('%s|%s|%s|%s', pg_temp.r('RA'), s.ragione_sociale_completa,
                   pg_temp.az('A'), s_ef.ragione_sociale_completa)
       FROM anagrafiche.soggetti s, anagrafiche.soggetti_ruoli sr_ef
       JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
      WHERE s.id = (SELECT s1 FROM _sogg) AND sr_ef.id = pg_temp.az('A')),
    '18) vw_resellers_dettaglio: l''operatore di A vede la riga di A, col soggetto e l''azienda; non quella di B');

-- ============================================================
-- 19-21. La ricerca universale
-- ============================================================
SELECT is(
    (SELECT concat_ws('|', tr.entita_tabella, tr.entita_esistenza)
       FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'RE'),
    'anagrafiche.resellers|anagrafiche.resellers',
    '19) il catalogo: il reseller ha la sua tabella per il codice e per l''esistenza');

-- La lista della ricerca per l'operatore di A: quali dei due soggetti-ruolo trova.
SELECT is(
    (SELECT string_agg(CASE r.soggetto_ruolo_id WHEN pg_temp.sr('RA') THEN 's1' ELSE 's3' END, ',' ORDER BY 1)
       FROM script.fn_search_soggetti_universale(
                'Reseller per azienda', (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'RE'),
                200, 0, NULL, 'ASC') r
      WHERE r.soggetto_ruolo_id IN (pg_temp.sr('RA'), pg_temp.sr('RB3'))),
    's1',
    '20) la ricerca dell''operatore di A trova il reseller anche di A, non quello solo di B');

SELECT is(
    ARRAY[(SELECT string_agg(e ->> 'entita_id', ',')
             FROM jsonb_array_elements(
                      script.fn_get_search_detail((SELECT s1 FROM _sogg),
                          (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'RE'))
                      -> 'entita_detail' -> 'righe') e),
          COALESCE(script.fn_get_search_detail((SELECT s3 FROM _sogg),
                       (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'RE'))::text, 'NULL')],
    ARRAY[pg_temp.r('RA')::text, 'NULL'],
    '21) il dettaglio dell''operatore di A: il solo reseller di A, col suo entita_id; per il reseller solo di B nessun dettaglio');

-- ⚠️ Il guard dei ruoli accesi e' SECURITY DEFINER del proprietario, e in
--   esercizio nessuna tabella ha il FORCE: il guard vede i reseller di tutte le
--   aziende anche quando agisce l'operatore di A. Il FORCE del test lo
--   accecherebbe, che in esercizio non accade: si spegne per il 14 e si
--   riaccende per il 15. Che il guard sia DEFINER lo fissa il 16 (senza, il 14
--   passerebbe anche con un guard INVOKER: il runner e' il proprietario).
SET LOCAL lock_timeout = '5s';
ALTER TABLE anagrafiche.resellers NO FORCE ROW LEVEL SECURITY;
RESET lock_timeout;

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.soggetti SET attivo = false
                                    WHERE id = (SELECT s2 FROM _sogg)$$),
    'E_MODIFICA_RISERVATA_AMMINISTRATORE',
    '14) il soggetto non si spegne col reseller acceso presso B, e l''operatore di A non legge perche''');

SET LOCAL lock_timeout = '5s';
ALTER TABLE anagrafiche.resellers FORCE ROW LEVEL SECURITY;
RESET lock_timeout;

SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO anagrafiche.resellers
                                          (soggetto_ruolo_id, descrizione, emittente_soggetto_ruolo_id)
                                   VALUES ((SELECT sr_id FROM _res WHERE etichetta = 'RA'),
                                           'Fuori perimetro pgTAP', pg_temp.az('B'))$$),
    'E_SCOPE_EMITTENTE',
    '15) l''operatore di A non scrive un reseller per B: lo ferma il guard del perimetro');

SELECT is_definer('anagrafiche', 'trgfn_soggetti_guard_ruoli_accesi', ARRAY[]::name[],
    '16) il guard dei ruoli accesi e'' SECURITY DEFINER: vede i ruoli di tutte le aziende');

-- ============================================================
-- 17. Il picker di un billing account che non c'e'
-- ============================================================
-- Da proprietario, senza utente di sessione e col FORCE spento (in esercizio
-- nessuna tabella lo ha): il guard del perimetro lascia passare la scrittura di
-- sistema, e il picker vede tutti i reseller. Il caso prova il corpo, non la
-- visibilita' (11-13): col FORCE acceso e senza utente il picker non vedrebbe
-- niente, e passerebbe a vuoto.
ALTER TABLE anagrafiche.resellers NO FORCE ROW LEVEL SECURITY;
-- Il soggetto e il ruolo nascono nel contesto dell'operatore di A, come gli altri.
CREATE TEMP TABLE _ruolo_predefinita AS
SELECT script.fn_get_or_create_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Reseller della predefinita pgTAP'), 'RE') AS sr_id;
SELECT set_config('app.current_user_id', '', false);
CREATE TEMP TABLE _predefinita AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO anagrafiche.emittenti_fiscali_billing_account (emittente_soggetto_ruolo_id, is_default)
SELECT p.soggetto_ruolo_id, true
  FROM _predefinita p
 WHERE NOT EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali_billing_account d WHERE d.is_default);
INSERT INTO anagrafiche.resellers (soggetto_ruolo_id, descrizione, emittente_soggetto_ruolo_id)
SELECT (SELECT sr_id FROM _ruolo_predefinita),
       'Reseller della predefinita pgTAP',
       d.emittente_soggetto_ruolo_id
  FROM anagrafiche.emittenti_fiscali_billing_account d
 WHERE d.is_default;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
    (SELECT count(*) FROM anagrafiche.fn_resellers_proponibili(
         (SELECT coalesce(max(ba.id), 0) + 1000 FROM anagrafiche.billing_account ba))),
    0::bigint,
    -- Il reseller della predefinita c'e' sempre: la predefinita, se mancava,
    -- l'ha creata il passo sopra (provato rosso col picker senza l'EXISTS).
    '17) fn_resellers_proponibili per un billing account che non c''e'': nessuna riga, non i reseller della predefinita');

SELECT * FROM finish();
ROLLBACK;
