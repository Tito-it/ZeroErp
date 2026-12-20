-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il reseller e' un attributo del billing account
--   (anagrafiche.billing_account.reseller_id, la riga del reseller) e si ritira
--   con una data (anagrafiche.resellers.obsoleto_dal). Il reseller e' una riga
--   per azienda: i casi per azienda stanno in test-reseller-per-azienda-v1.
-- Oggetti: anagrafiche.fn_crea_reseller, anagrafiche.fn_assegna_reseller_billing_account,
--   anagrafiche.fn_check_ba_reseller_modificabile, i trigger del billing account
--   (a01 reseller dal padre, a05 reseller con storia, a10 reseller non ritirato,
--   z95 albero col reseller), vendite.fn_build_fattura_key,
--   anagrafiche.vw_soggetti_ruoli_stato.
-- ChangeSet: 20261218-01 … -18; la colonna della riga, 20261219-01 … -23.
-- Brief: brief-db-reseller (D-R-0 … D-R-9; D-R-25, §7.6).
--
-- Elenco test (plan 20):
--   1) fn_crea_reseller: il codice lo genera il trigger (RES-), sul ruolo RE del soggetto
--   2) il reseller nuovo e' acceso e utilizzabile (vw_soggetti_ruoli_stato)
--   3) il soggetto del reseller non cambia -> E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE
--   4) un billing account nasce col suo reseller
--   5) il figlio nato senza reseller prende quello del padre
--   6) D-R-8: il figlio nuovo con un altro reseller sotto la famiglia -> E_ALBERO_RESELLER_MISTO
--   7) D-R-8: lo stesso cliente con un altro reseller, senza padre, nasce
--   8) il figlio cambia reseller da solo -> E_ALBERO_RESELLER_MISTO (verso il padre)
--   9) il padre cambia reseller da solo -> E_ALBERO_RESELLER_MISTO (verso i figli)
--  10) fn_assegna_reseller_billing_account dal figlio cambia la famiglia intera: 2 righe
--  11) ... padre e figlio hanno il reseller nuovo
--  12) ... riassegnare lo stesso reseller non tocca nessuna riga
--  13) la chiave di fattura porta il reseller del billing account
--  14) la check: col primo documento il reseller non si cambia (BA_CON_STORIA, con la
--      reason_key del pulsante); senza, si'
--  15) dopo il primo documento -> E_BA_RESELLER_CON_STORIA
--  16) un billing account nuovo su un reseller ritirato oggi -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--  17) il billing account che c'era si risalva col reseller ritirato
--  18) D-R-9: il figlio nuovo sotto un padre col reseller ritirato -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--  19) il reseller ritirato non e' utilizzabile (vw_soggetti_ruoli_stato)
--  20) il reseller nominato da un billing account non si spegne: si ritira (E_ATTIVO_BLOCK_SI_RITIRA)
--
-- Scopo:
--   ogni caso si COSTRUISCE: i reseller nascono dalla madre, i billing account
--   da pg_temp.nuovo_ba, il documento dal builder della commessa. Si gira come
--   l'applicazione, nel contesto dell'operatore del mondo.
--   ⭐ Il figlio nuovo eredita il reseller PRIMA dei giudizi (a01): per questo
--     il 18 risponde col ritiro e non con un albero misto.
--   ⭐ I test 8 e 9 presidiano i due versi del guard dell'albero: quello verso
--     i figli e' quello che si dimentica.
--   ⚠️ Il 16 e il 18 usano un secondo cliente: un secondo padre dello stesso
--     cliente sulla stessa azienda lo ferma prima E_PARENT_SECONDO_PADRE.
--   ⚠️ Il 3 e il 20 li fanno trigger generati (lucchetto, block dell'attivo):
--     ci sono solo dopo la ricostruzione delle automazioni.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente
--   (azienda e operatore propri).
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(20);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('reseller');

-- Il secondo cliente, nell'azienda di chi agisce: la famiglia del ritiro.
CREATE TEMP TABLE _cli2 AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('reseller C2') c;

CREATE TEMP TABLE _sogg AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Reseller uno pgTAP')  AS s1,
       dbops.fn_pgtap_crea_soggetto_pg('Reseller due pgTAP')  AS s2,
       dbops.fn_pgtap_crea_soggetto_pg('Reseller tre pgTAP')  AS s3;

-- Il requisito degli indirizzi del reseller, costruito VUOTO. Non e' l'oggetto di
-- questo test, ed e' configurazione dell'amministratore: su una macchina il ruolo
-- RE puo' avere un indirizzo obbligatorio (dbdev, 2026-12-19: CON), e la madre
-- senza indirizzi verrebbe rifiutata al commit. Come test-crea-vettore-psp-v1, il
-- test fissa la configurazione del ruolo che crea; il ROLLBACK la rimette.
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'RE');

-- ⚠️ DEFERRED per la madre, come per gli altri ruoli specializzati.
SET CONSTRAINTS ALL DEFERRED;

CREATE TEMP TABLE _res (etichetta text PRIMARY KEY, reseller_id bigint, sr_id bigint);

INSERT INTO _res
SELECT 'R1', r.reseller_id, r.soggetto_ruolo_id
  FROM _sogg s, anagrafiche.fn_crea_reseller(s.s1, '{"descrizione": "Reseller uno pgTAP"}'::jsonb) r;
INSERT INTO _res
SELECT 'R2', r.reseller_id, r.soggetto_ruolo_id
  FROM _sogg s, anagrafiche.fn_crea_reseller(s.s2, '{"descrizione": "Reseller due pgTAP"}'::jsonb) r;
INSERT INTO _res
SELECT 'R3', r.reseller_id, r.soggetto_ruolo_id
  FROM _sogg s, anagrafiche.fn_crea_reseller(s.s3, '{"descrizione": "Reseller tre pgTAP"}'::jsonb) r;

SET CONSTRAINTS ALL IMMEDIATE;

-- p_etichetta: il nome del caso nel test, nessuna colonna dietro.
CREATE OR REPLACE FUNCTION pg_temp.r(p_etichetta text)
RETURNS anagrafiche.resellers.id%TYPE
LANGUAGE sql AS $f$ SELECT reseller_id FROM _res WHERE etichetta = p_etichetta $f$;

-- Il ruolo RE del reseller, per la vista dello stato.
CREATE OR REPLACE FUNCTION pg_temp.sr(p_etichetta text)
RETURNS anagrafiche.resellers.soggetto_ruolo_id%TYPE
LANGUAGE sql AS $f$ SELECT sr_id FROM _res WHERE etichetta = p_etichetta $f$;

CREATE TEMP TABLE _ba (etichetta text PRIMARY KEY, ba_id bigint);

CREATE OR REPLACE FUNCTION pg_temp.ba(p_etichetta text)
RETURNS anagrafiche.billing_account.id%TYPE
LANGUAGE sql AS $f$ SELECT ba_id FROM _ba WHERE etichetta = p_etichetta $f$;

-- Un billing account nuovo dello stesso cliente di p_come_ba, con la sua
-- istanza (una saga: l'istanza pretende il suo BA a fine finestra).
CREATE OR REPLACE FUNCTION pg_temp.nuovo_ba(
    p_etichetta text,
    p_come_ba   anagrafiche.billing_account.id%TYPE,
    p_parent    anagrafiche.billing_account.parent_account_id%TYPE,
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
    VALUES (r.soggetto_id, true, 'TST-RES-' || p_etichetta) RETURNING id INTO v_iu;
    INSERT INTO anagrafiche.billing_account
           (istanza_utility_id, soggetto_ruolo_id, utility_id, categoria_cliente_id,
            valido_dal, parent_account_id, reseller_id)
    VALUES (v_iu, r.soggetto_ruolo_id, r.utility_id, r.categoria_cliente_id,
            script.fn_data_operativa(), p_parent, p_reseller)
    RETURNING id INTO v_ba;
    SET CONSTRAINTS ALL IMMEDIATE;
    INSERT INTO _ba VALUES (p_etichetta, v_ba);
    RETURN v_ba;
END
$f$;

-- ============================================================
-- 1-3. Il reseller
-- ============================================================
SELECT ok(
    (SELECT r.codice ~ '^RES-[0-9]+$'
            AND sr.soggetto_id = (SELECT s1 FROM _sogg)
            AND tr.codice_interno = 'RE'
       FROM anagrafiche.resellers r
       JOIN anagrafiche.soggetti_ruoli sr ON sr.id = r.soggetto_ruolo_id
       JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
      WHERE r.id = pg_temp.r('R1')),
    '1) fn_crea_reseller: il codice lo genera il trigger (RES-), sul ruolo RE del soggetto');

SELECT ok(
    (SELECT v.acceso AND NOT v.ritirato AND v.utilizzabile
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = pg_temp.sr('R1')),
    '2) il reseller nuovo e'' acceso e utilizzabile');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.resellers
                                      SET soggetto_ruolo_id = pg_temp.sr('R2')
                                    WHERE id = pg_temp.r('R1')$$),
    'E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE',
    '3) il soggetto del reseller non cambia');

-- ============================================================
-- 4-9. La famiglia ha un reseller solo
-- ============================================================
SELECT pg_temp.nuovo_ba('P', (SELECT billing_account_id FROM _mondo), NULL, pg_temp.r('R1'));
SELECT pg_temp.nuovo_ba('F', pg_temp.ba('P'), pg_temp.ba('P'), NULL);

SELECT is(
    (SELECT reseller_id FROM anagrafiche.billing_account WHERE id = pg_temp.ba('P')),
    pg_temp.r('R1'),
    '4) un billing account nasce col suo reseller');

SELECT is(
    (SELECT reseller_id FROM anagrafiche.billing_account WHERE id = pg_temp.ba('F')),
    pg_temp.r('R1'),
    '5) il figlio nato senza reseller prende quello del padre');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.nuovo_ba('X', pg_temp.ba('P'), pg_temp.ba('P'), pg_temp.r('R2'))$$),
    'E_ALBERO_RESELLER_MISTO',
    '6) D-R-8: il figlio nuovo con un altro reseller sotto la famiglia e'' rifiutato');

SELECT lives_ok(
    $$SELECT pg_temp.nuovo_ba('Q', pg_temp.ba('P'), NULL, pg_temp.r('R2'))$$,
    '7) D-R-8: lo stesso cliente con un altro reseller, senza padre, nasce');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.billing_account
                                      SET reseller_id = pg_temp.r('R2')
                                    WHERE id = pg_temp.ba('F')$$),
    'E_ALBERO_RESELLER_MISTO',
    '8) il figlio cambia reseller da solo: rifiutato (verso il padre)');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.billing_account
                                      SET reseller_id = pg_temp.r('R2')
                                    WHERE id = pg_temp.ba('P')$$),
    'E_ALBERO_RESELLER_MISTO',
    '9) il padre cambia reseller da solo: rifiutato (verso i figli)');

-- ============================================================
-- 10-12. Il verbo: la famiglia intera
-- ============================================================
SELECT is(
    anagrafiche.fn_assegna_reseller_billing_account(pg_temp.ba('F'), pg_temp.r('R2')),
    2,
    '10) fn_assegna_reseller_billing_account dal figlio cambia la famiglia intera');

SELECT is(
    (SELECT array_agg(reseller_id ORDER BY id)
       FROM anagrafiche.billing_account WHERE id IN (pg_temp.ba('P'), pg_temp.ba('F'))),
    ARRAY[pg_temp.r('R2'), pg_temp.r('R2')],
    '11) padre e figlio hanno il reseller nuovo');

SELECT is(
    anagrafiche.fn_assegna_reseller_billing_account(pg_temp.ba('P'), pg_temp.r('R2')),
    0,
    '12) riassegnare lo stesso reseller non tocca nessuna riga');

-- ============================================================
-- 13-15. Il primo documento
-- ============================================================
-- Q ha un'attivita' fatturabile: commessa e attivita' dal builder, il lotto
-- DRAFT del cliente, l'emissione della madre.
CREATE TEMP TABLE _comm AS
SELECT * FROM dbops.fn_pgtap_crea_commessa('reseller', 'PRONTA_FATTURAZIONE',
                                           pg_temp.ba('Q'), p_con_sorgente_root => true);

CREATE TEMP TABLE _lotto AS
SELECT l.lotto_id
  FROM (SELECT c.billing_account_id, ca.tipo_doc_fiscale_id
          FROM _comm c
          JOIN vendite.commesse_attivita ca ON ca.id = c.attivita_id) x,
       dbops.fn_pgtap_crea_lotto('reseller', 'DRAFT', x.billing_account_id,
                                 x.tipo_doc_fiscale_id, p_del_cliente => true) l;

CREATE TEMP TABLE _pull AS
SELECT * FROM vendite.fn_emit_attivita_fatturabili_da_commessa(
         p_commessa_id   => (SELECT commessa_id FROM _comm),
         p_emit_batch_id => (SELECT fl.lock_batch_id FROM vendite.fatturazione_lotti fl
                              WHERE fl.id = (SELECT lotto_id FROM _lotto)));

SELECT is(
    (SELECT (vendite.fn_build_fattura_key(af.id) ->> 'reseller_id')::bigint
       FROM vendite.attivita_fatturabili af
      WHERE af.commessa_attivita_id = (SELECT attivita_id FROM _comm)),
    pg_temp.r('R2'),
    '13) la chiave di fattura porta il reseller del billing account');

SELECT is(
    ARRAY[jsonb_path_query_array(anagrafiche.fn_check_ba_reseller_modificabile(pg_temp.ba('Q')), '$[*].reason'),
          jsonb_path_query_array(anagrafiche.fn_check_ba_reseller_modificabile(pg_temp.ba('Q')), '$[*].reason_key'),
          jsonb_path_query_array(anagrafiche.fn_check_ba_reseller_modificabile(pg_temp.ba('P')), '$[*].reason')],
    ARRAY['["BA_CON_STORIA"]'::jsonb, '["anagrafiche.clienti.reseller_blocco.ba_con_storia"]'::jsonb, '[]'::jsonb],
    '14) la check: col primo documento il reseller non si cambia, con la reason_key del pulsante; senza, si''');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_assegna_reseller_billing_account(pg_temp.ba('Q'), pg_temp.r('R1'))$$),
    'E_BA_RESELLER_CON_STORIA',
    '15) dopo il primo documento il reseller non si cambia');

-- ============================================================
-- 16-20. Il ritiro
-- ============================================================
-- V, del secondo cliente, nasce col reseller che si ritira oggi.
SELECT pg_temp.nuovo_ba('V', (SELECT billing_account_id FROM _cli2), NULL, pg_temp.r('R3'));

UPDATE anagrafiche.resellers SET obsoleto_dal = script.fn_data_operativa()
 WHERE id = pg_temp.r('R3');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.nuovo_ba('N', pg_temp.ba('V'), NULL, pg_temp.r('R3'))$$),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '16) un billing account nuovo su un reseller ritirato oggi e'' rifiutato');

SELECT lives_ok(
    $$UPDATE anagrafiche.billing_account
         SET reseller_id = reseller_id
       WHERE id = pg_temp.ba('V')$$,
    '17) il billing account che c''era si risalva col reseller ritirato');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.nuovo_ba('VF', pg_temp.ba('V'), pg_temp.ba('V'), NULL)$$),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '18) D-R-9: il figlio nuovo sotto un padre col reseller ritirato e'' rifiutato');

SELECT ok(
    (SELECT v.ritirato AND NOT v.utilizzabile
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = pg_temp.sr('R3')),
    '19) il reseller ritirato non e'' utilizzabile');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.resellers SET attivo = false
                                    WHERE id = pg_temp.r('R2')$$),
    'E_ATTIVO_BLOCK_SI_RITIRA',
    '20) il reseller nominato da un billing account non si spegne: si ritira');

SELECT * FROM finish();
ROLLBACK;
