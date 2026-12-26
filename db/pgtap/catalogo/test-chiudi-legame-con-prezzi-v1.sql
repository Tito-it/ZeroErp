-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la chiusura di un legame di distinta coi suoi prezzi bundle
--   (catalogo.fn_chiudi_legame_distinta, vendite.fn_prezzi_legame_oltre_la_fine,
--   script.fn_check_legame_distinta_chiudibile, il guard della distinta e la porta
--   del guard d'immutabilita' dei prezzi).
--
-- Elenco test (plan 33: 1-31, 4-bis e 17-bis):
--  1) il lettore: L1 chiuso a ieri tocca due prezzi, uno CHIUDE (versione ATTIVA) e
--     uno TOGLIE (bozza che comincia dopo)
--  2) la check su L1 a ieri: nessun motivo
--  3) UPDATE diretto della fine di L1 -> l'avviso E_BOM_CHIUSURA_CON_PREZZI
--  4) col solo diritto sul catalogo il verbo rifiuta un legame con prezzi
--     (E_PERMESSO_NEGATO: servono anche i listini, Q21)
--  4-bis) col diritto anche sui listini, senza conferma -> E_BOM_CHIUSURA_CON_PREZZI
--  5) il verbo con la conferma sbagliata -> E_BOM_CHIUSURA_CON_PREZZI
--  6) il verbo con la conferma giusta: un prezzo chiuso, uno tolto
--  7) dopo: il legame finisce ieri
--  8) dopo: il prezzo della versione ATTIVA finisce ieri, col prezzo di prima
--  9) dopo: il prezzo della bozza non c'e' piu'
-- 10) la porta senza il proprietario non apre: un prezzo di versione ATTIVA non si
--     accorcia dall'applicazione nemmeno con la GUC
-- 11) L2 ha un prezzo ATTIVO che comincia fra trenta giorni: la check da'
--     E_BOM_CHIUSURA_PRIMA_DEI_PREZZI con quella data
-- 12) il verbo su L2 a ieri -> E_BOM_CHIUSURA_PRIMA_DEI_PREZZI
-- 13) UPDATE diretto su L2 a ieri -> E_BOM_CHIUSURA_PRIMA_DEI_PREZZI (parla prima
--     cio' che vieta)
-- 14) il verbo su L2 al primo giorno ammesso, con la conferma: chiude
-- 15) L3 e' prezzato nel listino di un'altra azienda: il lettore non ne dice niente
-- 16) il verbo su L3 -> E_MODIFICA_RISERVATA_AMMINISTRATORE (guide/architettura-permessi §6.5)
-- 17) UPDATE diretto su L3 -> E_MODIFICA_RISERVATA_AMMINISTRATORE
-- 17-bis) L5 e' prezzato da tutti e due: prima il motivo sui prezzi propri, poi quello generico
-- 18) L4 senza prezzi: il verbo chiude senza conferma (0 chiusi, 0 tolti)
-- 19) legame inesistente -> E_BOM_LEGAME_NOT_FOUND
-- 20) senza permesso (utente senza veste) -> E_PERMESSO_NEGATO
--   IL SUPER_ADMIN CHE HA SCELTO MIA (D-MC-4: legge e chiude i prezzi di tutte le aziende)
-- 21) l'operatore MIA su L6 legge il solo prezzo suo, con la sua azienda
-- 22) ... e il conteggio dei prezzi che non legge e' 2
-- 23) il SUPER_ADMIN su L6 legge i tre prezzi, ognuno con la sua azienda
-- 24) ... e il conteggio e' 0
-- 25) la check su L6: nessun motivo
-- 26) il verbo con la conferma dei soli prezzi MIEI -> E_BOM_CHIUSURA_CON_PREZZI
-- 27) UPDATE diretto su L6 -> E_BOM_CHIUSURA_CON_PREZZI, non il motivo generico
-- 28) il verbo con la conferma di tutti: due chiusi, uno tolto
-- 29) dopo: i due prezzi finiscono ieri, quello della bozza altrui non c'e' piu'
-- 30) L7 ha un prezzo ALTRUI che comincia fra trenta giorni ->
--     E_BOM_CHIUSURA_PRIMA_DEI_PREZZI, con quella data
-- 31) nessuno in sessione (un processo): E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE
--
-- Scopo:
--  - un prezzo bundle sta dentro il periodo del suo legame (FK temporale): chiudendo
--    il legame si chiudono anche i prezzi, mai in silenzio, mai fuori dal perimetro
--    di chi chiude, mai accorciando un prezzo prima del suo inizio.
--
-- Mondo: due aziende costruite (MIA, ALTRUI); articoli e legami costruiti; un
--   listino per azienda, con versioni costruite qui (date relative al giorno
--   aziendale). I livelli d'area dell'operatore MIA li scrive il test (catalogo
--   TUTTO; vendite prima LETTURA, poi TUTTO).
--
-- ⚠️ Il test 10 e' ROSSO DA OWNER e verde come app, per costruzione: la porta si
--   apre al proprietario della tabella, e la prova prima dell'apply gira da owner.
-- ------------------------------------------------------------

BEGIN;

-- Le due aziende si costruiscono PRIMA del contesto.
CREATE TEMP TABLE tmp_cl_mondi AS
SELECT 'MIA'    AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'ALTRUI' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Una utility che ammette una tipologia di listino (fn_pgtap_crea_listino la pretende).
CREATE TEMP TABLE tmp_cl_u AS
SELECT min(u.id) AS u
  FROM config.utilities u
 WHERE EXISTS (SELECT 1 FROM config.listini_tipologie_utilities ltu
                WHERE ltu.utility_id = u.id AND ltu.attivo);

CREATE OR REPLACE FUNCTION pg_temp.oggi() RETURNS date LANGUAGE sql STABLE AS
$fx$ SELECT script.fn_data_operativa() $fx$;

-- Scopo: il prefisso fisso del messaggio di un codice, per throws_like.
CREATE OR REPLACE FUNCTION pg_temp.msg(p_codice text)
RETURNS text LANGUAGE sql STABLE AS $fx$
  SELECT split_part(m.messaggio, '%s', 1) || '%' FROM config.messaggi_errore m
   WHERE m.codice = p_codice AND m.lingua = 'it'
$fx$;

-- ============================================================
-- Il lato ALTRUI: il suo listino, con un prezzo bundle di L3.
-- ============================================================
DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'ALTRUI'));
END $ctx$;

-- Una versione chiusa nel passato: le versioni del test non le si sovrappongono.
CREATE TEMP TABLE tmp_cl_l_altrui AS
SELECT * FROM dbops.fn_pgtap_crea_listino((SELECT u FROM tmp_cl_u), 'legame altrui',
                                          pg_temp.oggi() - 200, pg_temp.oggi() - 150);

-- Articoli e legami: comuni a tutte le aziende, della tipologia del listino.
CREATE TEMP TABLE tmp_cl_art AS
SELECT v.s, dbops.fn_pgtap_crea_articolo('PGTAP-CLP-' || v.s,
         p_listino_tipologia_id => (SELECT tipologia_id FROM tmp_cl_l_altrui),
         p_is_composito         => v.s = 'K') AS id
  FROM (VALUES ('K'), ('F1'), ('F2'), ('F3'), ('F4'), ('F5'), ('F6'), ('F7'), ('S')) v(s);

CREATE OR REPLACE FUNCTION pg_temp.art(p text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_cl_art WHERE s = p $fx$;

CREATE TEMP TABLE tmp_cl_leg AS
WITH ins AS (
  INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal)
  SELECT pg_temp.art('K'), pg_temp.art(v.f), 2, pg_temp.oggi() - 100
    FROM (VALUES ('F1'), ('F2'), ('F3'), ('F4'), ('F5'), ('F6'), ('F7')) v(f)
  RETURNING id, componente_id)
SELECT 'L' || substr(a.s, 2) AS l, ins.id
  FROM ins JOIN tmp_cl_art a ON a.id = ins.componente_id;

CREATE OR REPLACE FUNCTION pg_temp.leg(p text) RETURNS uuid LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_cl_leg WHERE l = p $fx$;

-- Scopo: una versione di listino in bozza, con la riga d'appoggio (la check
--   d'attivazione vuole un prezzo).
CREATE OR REPLACE FUNCTION pg_temp.versione(p_listino bigint, p_cod text, p_dal date)
RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE v bigint;
BEGIN
    INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal)
    VALUES (p_listino, p_cod, p_dal) RETURNING id INTO v;
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v, ARRAY[pg_temp.art('S')], 10);
    RETURN v;
END $fx$;

-- Scopo: un prezzo bundle del legame p_l nella versione p_v, dal p_dal, aperto.
CREATE OR REPLACE FUNCTION pg_temp.prezzo(p_v bigint, p_l text, p_dal date, p_prezzo numeric)
RETURNS bigint LANGUAGE sql AS $fx$
    INSERT INTO vendite.listini_righe_componenti
        (listino_versione_id, articolo_componente_id, articolo_padre_id, articolo_figlio_id,
         prezzo, valido_dal)
    SELECT p_v, ac.id, ac.prodotto_id, ac.componente_id, p_prezzo, p_dal
      FROM catalogo.articoli_componenti ac
     WHERE ac.id = pg_temp.leg(p_l)
    RETURNING id
$fx$;

CREATE TEMP TABLE tmp_cl_ver (k text, id bigint);
CREATE TEMP TABLE tmp_cl_pr  (k text, id bigint);

DO $fx$
DECLARE v bigint;
BEGIN
    v := pg_temp.versione((SELECT listino_id FROM tmp_cl_l_altrui), 'PGTAP_ALT', pg_temp.oggi() - 50);
    INSERT INTO tmp_cl_pr VALUES ('P_ALT_L3', pg_temp.prezzo(v, 'L3', pg_temp.oggi() - 50, 7));
    INSERT INTO tmp_cl_pr VALUES ('P_ALT_L5', pg_temp.prezzo(v, 'L5', pg_temp.oggi() - 50, 7));
    INSERT INTO tmp_cl_pr VALUES ('P_ALT_L6', pg_temp.prezzo(v, 'L6', pg_temp.oggi() - 50, 7));
    INSERT INTO tmp_cl_pr VALUES ('P_ALT_L7', pg_temp.prezzo(v, 'L7', pg_temp.oggi() + 30, 7));
    PERFORM vendite.fn_attiva_versione_listino(v);
    INSERT INTO tmp_cl_ver VALUES ('ALT', v);

    -- La bozza ALTRUI, fra sessanta giorni.
    v := pg_temp.versione((SELECT listino_id FROM tmp_cl_l_altrui), 'PGTAP_ALB', pg_temp.oggi() + 60);
    INSERT INTO tmp_cl_pr VALUES ('P_ALB_L6', pg_temp.prezzo(v, 'L6', pg_temp.oggi() + 60, 9));
    INSERT INTO tmp_cl_ver VALUES ('ALB', v);
END $fx$;

-- ============================================================
-- Il lato MIA: il listino con una versione ATTIVA e una bozza dopo.
-- ============================================================
DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'MIA'));
END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(33);

CREATE TEMP TABLE tmp_cl_l_mio AS
SELECT * FROM dbops.fn_pgtap_crea_listino((SELECT u FROM tmp_cl_u), 'legame mio',
                                          pg_temp.oggi() - 200, pg_temp.oggi() - 150);

DO $fx$
DECLARE v bigint;
BEGIN
    -- ATT: ATTIVA da cinquanta giorni fa, aperta. L1 dal suo inizio; L2 e L5 fra trenta giorni.
    v := pg_temp.versione((SELECT listino_id FROM tmp_cl_l_mio), 'PGTAP_ATT', pg_temp.oggi() - 50);
    INSERT INTO tmp_cl_pr VALUES ('P_ATT_L1', pg_temp.prezzo(v, 'L1', pg_temp.oggi() - 50, 11));
    INSERT INTO tmp_cl_pr VALUES ('P_ATT_L2', pg_temp.prezzo(v, 'L2', pg_temp.oggi() + 30, 13));
    INSERT INTO tmp_cl_pr VALUES ('P_ATT_L5', pg_temp.prezzo(v, 'L5', pg_temp.oggi() + 30, 13));
    INSERT INTO tmp_cl_pr VALUES ('P_ATT_L6', pg_temp.prezzo(v, 'L6', pg_temp.oggi() - 50, 13));
    PERFORM vendite.fn_attiva_versione_listino(v);
    INSERT INTO tmp_cl_ver VALUES ('ATT', v);

    -- BOZ: in bozza, fra sessanta giorni. L1 dal suo inizio.
    v := pg_temp.versione((SELECT listino_id FROM tmp_cl_l_mio), 'PGTAP_BOZ', pg_temp.oggi() + 60);
    INSERT INTO tmp_cl_pr VALUES ('P_BOZ_L1', pg_temp.prezzo(v, 'L1', pg_temp.oggi() + 60, 17));
    INSERT INTO tmp_cl_ver VALUES ('BOZ', v);
END $fx$;

CREATE OR REPLACE FUNCTION pg_temp.pr(p text) RETURNS bigint LANGUAGE sql STABLE AS
$fx$ SELECT id FROM tmp_cl_pr WHERE k = p $fx$;

-- Scopo: il livello su un'area dell'operatore MIA, come lo scrive il pannello dei
--   permessi. L'operatore costruito non ha il catalogo, e ha gia' la sua riga sulle
--   vendite: si scrive o si cambia.
-- ⭐ rev 2026-11-25 (D-L a, brief-db-porte-aperte-dalla-sola-guc): il livello d'area lo
--   da' il builder dbops.fn_pgtap_concedi_livello_area; la copia pg_temp.livello_area
--   che stava qui e' ritirata (regola del 2).

SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'MIA'), 'catalogo', 'TUTTO');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'MIA'), 'vendite', 'LETTURA');

-- ============================================================
-- L1: un prezzo da chiudere, uno da togliere.
-- ============================================================

-- 1
SELECT results_eq(
    $q$ SELECT riga_id, esito, nel_perimetro
          FROM vendite.fn_prezzi_legame_oltre_la_fine(pg_temp.leg('L1'), pg_temp.oggi() - 1)
         ORDER BY riga_id $q$,
    $q$ VALUES (pg_temp.pr('P_ATT_L1'), 'CHIUDE', true),
               (pg_temp.pr('P_BOZ_L1'), 'TOGLIE', true) $q$,
    '1) il lettore: L1 a ieri tocca il prezzo ATTIVO (CHIUDE) e quello della bozza dopo (TOGLIE)');

-- 2
SELECT is(script.fn_check_legame_distinta_chiudibile(pg_temp.leg('L1'), pg_temp.oggi() - 1),
          '[]'::jsonb,
          '2) la check su L1 a ieri: nessun motivo che vieta');

-- 3
SELECT throws_like(
    format('UPDATE catalogo.articoli_componenti SET valido_al = %L WHERE id = %L',
           pg_temp.oggi() - 1, pg_temp.leg('L1')),
    pg_temp.msg('E_BOM_CHIUSURA_CON_PREZZI'),
    '3) UPDATE diretto della fine di L1: l''avviso coi prezzi');

-- 4
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 2)',
           pg_temp.leg('L1'), pg_temp.oggi() - 1),
    pg_temp.msg('E_PERMESSO_NEGATO'),
    '4) col solo diritto sul catalogo, un legame con prezzi non si chiude: servono anche i listini');

SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'MIA'), 'vendite', 'TUTTO');

-- 4-bis
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L)',
           pg_temp.leg('L1'), pg_temp.oggi() - 1),
    pg_temp.msg('E_BOM_CHIUSURA_CON_PREZZI'),
    '4-bis) il verbo senza conferma: l''avviso');

-- 5
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 1)',
           pg_temp.leg('L1'), pg_temp.oggi() - 1),
    pg_temp.msg('E_BOM_CHIUSURA_CON_PREZZI'),
    '5) il verbo con la conferma che non corrisponde: l''avviso');

-- 6
SELECT results_eq(
    format('SELECT prezzi_chiusi, prezzi_tolti FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 2)',
           pg_temp.leg('L1'), pg_temp.oggi() - 1),
    $q$ VALUES (1, 1) $q$,
    '6) il verbo con la conferma giusta: un prezzo chiuso, uno tolto');

-- 7
SELECT is((SELECT valido_al FROM catalogo.articoli_componenti WHERE id = pg_temp.leg('L1')),
          pg_temp.oggi() - 1,
          '7) il legame L1 finisce ieri');

-- 8
SELECT results_eq(
    format('SELECT valido_al, prezzo FROM vendite.listini_righe_componenti WHERE id = %s',
           pg_temp.pr('P_ATT_L1')),
    format('VALUES (%L::date, 11::numeric)', pg_temp.oggi() - 1),
    '8) il prezzo della versione ATTIVA finisce ieri, col prezzo di prima');

-- 9
SELECT is((SELECT count(*)::integer FROM vendite.listini_righe_componenti
            WHERE id = pg_temp.pr('P_BOZ_L1')),
          0,
          '9) il prezzo della bozza che cominciava dopo non c''e'' piu''');

-- 10
SELECT set_config('zeroerp.legame_distinta_chiudi', pg_temp.leg('L2')::text, true);
SELECT throws_ok(
    format('UPDATE vendite.listini_righe_componenti SET valido_al = %L WHERE id = %s',
           pg_temp.oggi() + 40, pg_temp.pr('P_ATT_L2')),
    'P0001', NULL,
    '10) la porta senza il proprietario non apre: dall''applicazione la fine di un prezzo ATTIVO non cambia');
SELECT set_config('zeroerp.legame_distinta_chiudi', '', true);

-- ============================================================
-- L2: il prezzo ATTIVO comincia fra trenta giorni.
-- ============================================================

-- 11
SELECT is(
    script.fn_check_legame_distinta_chiudibile(pg_temp.leg('L2'), pg_temp.oggi() - 1) -> 0
      -> 'dettaglio' ->> 'valido_al_min',
    (pg_temp.oggi() + 30)::text,
    '11) la check su L2 a ieri: il primo motivo da'' come prima fine l''inizio del prezzo');

-- 12
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 1)',
           pg_temp.leg('L2'), pg_temp.oggi() - 1),
    pg_temp.msg('E_BOM_CHIUSURA_PRIMA_DEI_PREZZI'),
    '12) il verbo su L2 a ieri: E_BOM_CHIUSURA_PRIMA_DEI_PREZZI');

-- 13
SELECT throws_like(
    format('UPDATE catalogo.articoli_componenti SET valido_al = %L WHERE id = %L',
           pg_temp.oggi() - 1, pg_temp.leg('L2')),
    pg_temp.msg('E_BOM_CHIUSURA_PRIMA_DEI_PREZZI'),
    '13) UPDATE diretto su L2 a ieri: parla prima cio'' che vieta');

-- 14
SELECT results_eq(
    format('SELECT valido_al_dopo, prezzi_chiusi FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 1)',
           pg_temp.leg('L2'), pg_temp.oggi() + 30),
    format('VALUES (%L::date, 1)', pg_temp.oggi() + 30),
    '14) il verbo su L2 al primo giorno ammesso, con la conferma: chiude');

-- ============================================================
-- L3: prezzato da un'altra azienda.
-- ============================================================

-- 15
SELECT is_empty(
    $q$ SELECT riga_id, esito
          FROM vendite.fn_prezzi_legame_oltre_la_fine(pg_temp.leg('L3'), pg_temp.oggi() - 1) $q$,
    '15) il prezzo di un''altra azienda: il lettore non dice nemmeno che c''e''');

-- 16
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 1)',
           pg_temp.leg('L3'), pg_temp.oggi() - 1),
    pg_temp.msg('E_MODIFICA_RISERVATA_AMMINISTRATORE'),
    '16) il verbo su L3: E_MODIFICA_RISERVATA_AMMINISTRATORE');

-- 17
SELECT throws_like(
    format('UPDATE catalogo.articoli_componenti SET valido_al = %L WHERE id = %L',
           pg_temp.oggi() - 1, pg_temp.leg('L3')),
    pg_temp.msg('E_MODIFICA_RISERVATA_AMMINISTRATORE'),
    '17) UPDATE diretto su L3: E_MODIFICA_RISERVATA_AMMINISTRATORE');

-- 17-bis
SELECT is(
    (SELECT array_agg(m.motivo ->> 'codice' ORDER BY m.n)
       FROM jsonb_array_elements(script.fn_check_legame_distinta_chiudibile(
                pg_temp.leg('L5'), pg_temp.oggi() - 1)) WITH ORDINALITY AS m(motivo, n)),
    ARRAY['E_BOM_CHIUSURA_PRIMA_DEI_PREZZI', 'E_MODIFICA_RISERVATA_AMMINISTRATORE'],
    '17-bis) prezzi propri e di un''altra azienda: parla prima il motivo che chi chiude puo'' togliere');

-- ============================================================
-- L4 senza prezzi, legame assente, permesso.
-- ============================================================

-- 18
SELECT results_eq(
    format('SELECT prezzi_chiusi, prezzi_tolti FROM catalogo.fn_chiudi_legame_distinta(%L, %L)',
           pg_temp.leg('L4'), pg_temp.oggi() - 1),
    $q$ VALUES (0, 0) $q$,
    '18) L4 senza prezzi: il verbo chiude senza conferma');

-- 19
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L)',
           uuidv7(), pg_temp.oggi() - 1),
    pg_temp.msg('E_BOM_LEGAME_NOT_FOUND'),
    '19) legame inesistente: E_BOM_LEGAME_NOT_FOUND');

-- 20 (cambia il contesto)
SELECT set_config('app.current_user_id', '999999999', true);
SELECT throws_like(
    format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L)',
           pg_temp.leg('L4'), pg_temp.oggi()),
    pg_temp.msg('E_PERMESSO_NEGATO'),
    '20) senza permesso: E_PERMESSO_NEGATO');

-- ============================================================
-- Il SUPER_ADMIN che ha scelto MIA come azienda di lavoro.
-- ============================================================

-- Scopo: il codice con cui il verbo risponde, NULL se passa.
CREATE OR REPLACE FUNCTION pg_temp.chiude(p_l text, p_conferma integer) RETURNS text
LANGUAGE sql AS $fx$
    SELECT dbops.fn_pgtap_codice_errore(
        format('SELECT * FROM catalogo.fn_chiudi_legame_distinta(%L, %L, %s)',
               pg_temp.leg(p_l), pg_temp.oggi() - 1, p_conferma))
$fx$;
CREATE OR REPLACE FUNCTION pg_temp.azienda(p_lato text) RETURNS text LANGUAGE sql STABLE AS $fx$
    SELECT s.ragione_sociale_completa
      FROM tmp_cl_mondi m
      JOIN anagrafiche.emittenti_fiscali ef ON ef.id = m.emittente_fiscale_id
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
      JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
     WHERE m.lato = p_lato
$fx$;

DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT auth_user_id FROM tmp_cl_mondi WHERE lato = 'MIA'));
END $ctx$;

-- 21
SELECT results_eq(
    $q$ SELECT riga_id, nel_perimetro, emittente_ragione_sociale::text
          FROM vendite.fn_prezzi_legame_oltre_la_fine(pg_temp.leg('L6'), pg_temp.oggi() - 1) $q$,
    $q$ VALUES (pg_temp.pr('P_ATT_L6'), true, pg_temp.azienda('MIA')) $q$,
    '21) l''operatore legge il solo prezzo suo, con la sua azienda');

-- 22
SELECT is(vendite.fn_prezzi_legame_fuori_perimetro_conta(pg_temp.leg('L6'), pg_temp.oggi() - 1), 2,
          '22) ... e i prezzi che non legge sono due');

DO $ctx$
BEGIN
    PERFORM dbops.fn_pgtap_entra_come_super_admin('legame di tutti');
    PERFORM set_config('app.current_emittente_id',
                       (SELECT emittente_fiscale_id::text FROM tmp_cl_mondi WHERE lato = 'MIA'), true);
END $ctx$;

-- 23
SELECT results_eq(
    $q$ SELECT riga_id, esito, nel_perimetro, emittente_ragione_sociale::text
          FROM vendite.fn_prezzi_legame_oltre_la_fine(pg_temp.leg('L6'), pg_temp.oggi() - 1)
         ORDER BY riga_id $q$,
    $q$ SELECT * FROM (VALUES
            (pg_temp.pr('P_ATT_L6'), 'CHIUDE', true,  pg_temp.azienda('MIA')),
            (pg_temp.pr('P_ALT_L6'), 'CHIUDE', false, pg_temp.azienda('ALTRUI')),
            (pg_temp.pr('P_ALB_L6'), 'TOGLIE', false, pg_temp.azienda('ALTRUI'))) v(id, e, p, a)
         ORDER BY id $q$,
    '23) il SUPER_ADMIN legge i prezzi di tutte le aziende, ognuno con la sua');

-- 24
SELECT is(vendite.fn_prezzi_legame_fuori_perimetro_conta(pg_temp.leg('L6'), pg_temp.oggi() - 1), 0,
          '24) ... e non ne resta nessuno fuori');

-- 25
SELECT is(script.fn_check_legame_distinta_chiudibile(pg_temp.leg('L6'), pg_temp.oggi() - 1),
          '[]'::jsonb,
          '25) la check su L6: nessun motivo che vieta');

-- 26
SELECT is(pg_temp.chiude('L6', 1), 'E_BOM_CHIUSURA_CON_PREZZI',
          '26) la conferma dei soli prezzi dell''azienda di lavoro non basta');

-- 27
SELECT is(
    dbops.fn_pgtap_codice_errore(
        format('UPDATE catalogo.articoli_componenti SET valido_al = %L WHERE id = %L',
               pg_temp.oggi() - 1, pg_temp.leg('L6'))),
    'E_BOM_CHIUSURA_CON_PREZZI',
    '27) UPDATE diretto su L6: l''avviso, non un motivo che vieta');

-- 28
SELECT results_eq(
    format('SELECT prezzi_chiusi, prezzi_tolti FROM catalogo.fn_chiudi_legame_distinta(%L, %L, 3)',
           pg_temp.leg('L6'), pg_temp.oggi() - 1),
    $q$ VALUES (2, 1) $q$,
    '28) con la conferma di tutti: due prezzi chiusi, uno tolto');

-- 29 (senza azienda scelta, per rileggere anche le righe ALTRUI)
SELECT set_config('app.current_emittente_id', '', true);
SELECT results_eq(
    $q$ SELECT id, valido_al FROM vendite.listini_righe_componenti
         WHERE articolo_componente_id = pg_temp.leg('L6') ORDER BY id $q$,
    $q$ SELECT * FROM (VALUES (pg_temp.pr('P_ALT_L6'), pg_temp.oggi() - 1),
                              (pg_temp.pr('P_ATT_L6'), pg_temp.oggi() - 1)) v(id, al) ORDER BY id $q$,
    '29) i due prezzi finiscono ieri, quello della bozza altrui non c''e'' piu''');
SELECT set_config('app.current_emittente_id',
                  (SELECT emittente_fiscale_id::text FROM tmp_cl_mondi WHERE lato = 'MIA'), true);

-- 30
SELECT is(
    pg_temp.chiude('L7', 1) || ' '
        || (script.fn_check_legame_distinta_chiudibile(pg_temp.leg('L7'), pg_temp.oggi() - 1)
              -> 0 #>> '{dettaglio,valido_al_min}'),
    'E_BOM_CHIUSURA_PRIMA_DEI_PREZZI ' || (pg_temp.oggi() + 30)::text,
    '30) un prezzo altrui che comincia dopo: la prima fine ammessa');

-- 31 (per ultimo: nessuna sessione)
SELECT set_config('app.current_emittente_id', '', true),
       set_config('app.ruolo_applicativo', '', true),
       set_config('app.current_user_id', '', true);
SELECT is(
    script.fn_check_legame_distinta_chiudibile(pg_temp.leg('L3'), pg_temp.oggi() - 1) -> 0 ->> 'codice',
    'E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE',
    '31) un processo legge il motivo completo');

SELECT * FROM finish();
ROLLBACK;
