-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: due inviti sulla stessa quaterna non lasciano due vesti.
-- Oggetti: anagrafiche.fn_invita_veste,
--   anagrafiche.identita_digitali (l'indice unico vale fra le vesti accese).
-- ChangeSet: 20_code/anagrafiche/20261214-36.
-- Brief: brief-db-revisione-anagrafiche-fix §2 F2; la forma (Tid, 2026-12-14):
--   il secondo invito riusa la veste.
--
-- ⭐ Il difetto: l'invito creava sempre una veste nuova, e l'unicita' della
--   quaterna (credenziale, ruolo anagrafico, tipo, azienda) vale solo fra le
--   vesti accese. Due inviti dello stesso referente sullo stesso ruolo e sulla
--   stessa azienda lasciavano due vesti spente; il secondo link aperto si
--   fermava sull'indice unico (23505), non su E_TOKEN. Ora il verbo rende la
--   veste che c'e', come fa il backend: un referente gia' invitato e' un
--   reinvio.
--
-- Elenco test (plan 3):
--   1) il primo invito crea una veste CLIENTE spenta
--   2) ⛔ il secondo invito, con la credenziale confermata, rende la stessa
--      veste
--   3) ⛔ dopo i due inviti la quaterna ha una veste sola
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(3);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
-- Il cliente col suo conto, sull'azienda del contesto.
CREATE TEMP TABLE t_m AS
SELECT (SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('invito stessa quaterna F2') c) AS sr_cl;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE t_az AS
SELECT script.fn_get_ba_emittente_sr_id_installazione(ba.id) AS sr_id,
       (SELECT ef.id FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.soggetto_ruolo_id = script.fn_get_ba_emittente_sr_id_installazione(ba.id)) AS ef_id
  FROM anagrafiche.billing_account ba
 WHERE ba.soggetto_ruolo_id = (SELECT sr_cl FROM t_m);

-- L'invito CLIENTE vuole la porta principale dell'azienda.
SELECT dbops.fn_pgtap_crea_porta((SELECT sr_id FROM t_az));

-- Chi invita: il livello TUTTO su anagrafiche, sull'azienda del cliente.
CREATE TEMP TABLE t_u AS
SELECT (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Invito F2 invitante', false) o) AS ana;
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT ana FROM t_u), 'anagrafiche', 'TUTTO');
SELECT dbops.fn_pgtap_sposta_scope_operatore((SELECT ana FROM t_u), (SELECT ef_id FROM t_az));

-- Un'email sola per i due inviti.
CREATE TEMP TABLE t_e AS
SELECT 'invito.f2.' || replace(gen_random_uuid()::text, '-', '') || '@example.com' AS email;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT ana FROM t_u)); END $ctx$;

-- ============================================================
-- 1-3 I due inviti
-- ============================================================
CREATE TEMP TABLE t_primo AS
SELECT i.identita_id, i.auth_user_id
  FROM anagrafiche.fn_invita_veste((SELECT email FROM t_e), (SELECT sr_cl FROM t_m), 'CLIENTE',
                                   (SELECT sr_id FROM t_az), NULL, 'Nome', 'Cognome') i;

SELECT is(
    (SELECT format('%s|%s', idg.ruolo_applicativo, idg.attivo)
       FROM t_primo p JOIN anagrafiche.identita_digitali idg ON idg.id = p.identita_id),
    'CLIENTE|f',
    '1) il primo invito crea una veste CLIENTE spenta');

-- Il secondo invito: stessa email, stesso ruolo, stessa azienda; la credenziale
--   che c'e' gia' si riusa col consenso (p_riusa_auth_user_id).
CREATE TEMP TABLE t_secondo AS
SELECT i.identita_id, i.auth_user_id
  FROM anagrafiche.fn_invita_veste((SELECT email FROM t_e), (SELECT sr_cl FROM t_m), 'CLIENTE',
                                   (SELECT sr_id FROM t_az), (SELECT auth_user_id FROM t_primo),
                                   'Nome', 'Cognome') i;

SELECT is(
    (SELECT format('%s|%s', s.identita_id = p.identita_id, s.auth_user_id = p.auth_user_id)
       FROM t_primo p, t_secondo s),
    't|t',
    '2) il secondo invito rende la stessa veste, della stessa credenziale');

SELECT is(
    (SELECT count(*)
       FROM anagrafiche.identita_digitali idg, t_primo p
      WHERE idg.auth_user_id = p.auth_user_id
        AND idg.soggetto_ruolo_id = (SELECT sr_cl FROM t_m)
        AND idg.ruolo_applicativo = 'CLIENTE'
        AND idg.emittente_soggetto_ruolo_id = (SELECT sr_id FROM t_az)),
    1::bigint,
    '3) dopo due inviti la quaterna ha una veste sola');

SELECT * FROM finish();
ROLLBACK;
