-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la veste CLIENTE accesa non resta su un'azienda dove il suo ruolo non ha conti.
-- Oggetti: anagrafiche.trgfn_efba_guard_vesti_accese_conto (il collegamento che cambia
--   azienda), anagrafiche.trgfn_identita_digitali_guard_conto_azienda (l'accensione),
--   script.fn_conti_soggetto_ruolo_azienda.
-- ChangeSet: 20_code/anagrafiche/20261214-37, 20261214-38.
-- Brief: brief-db-revisione-anagrafiche-fix §2 F11; la forma (Tid, 2026-12-14): lo
--   spostamento si ferma sulle vesti ACCESE, e la veste spenta o revocata si ferma
--   quando si riaccende.
--
-- ⭐ Il difetto: il guard del conto (E_VESTE_AZIENDA_SENZA_CONTO) scattava solo
--   sulla veste. Il collegamento di un billing account che passava a un'altra
--   azienda dopo la nascita della veste la lasciava su un'azienda senza conti.
--   L'unica strada e' il cambio d'azienda del collegamento di un conto senza
--   storia: cancellarlo, spostarlo su un altro conto, cancellare il billing
--   account o cambiarne il ruolo lo rifiutano gia' i trigger a03.
-- ⭐ Il caso si COSTRUISCE: il mondo di un cliente, un'altra azienda, la veste
--   CLIENTE accesa della persona del cliente.
--
-- Elenco test (plan 7):
--   1) la veste CLIENTE accesa nasce sull'azienda del conto del ruolo
--   2) ⛔ con la veste accesa il collegamento non cambia azienda:
--      E_VESTE_AZIENDA_SENZA_CONTO, e resta sull'azienda di prima
--   3) revocata la veste, il collegamento cambia azienda
--   4) la revoca della veste spenta su un'azienda senza conti passa
--   5) nessuna veste CLIENTE accesa del ruolo resta su un'azienda senza conti
--   6) il nuovo invito toglie la revoca: la veste resta spenta, e passa
--   7) ⛔ la veste che si riaccende li': E_VESTE_AZIENDA_SENZA_CONTO
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente
--   (azienda e operatore propri); il conto nasce collegato a quella azienda.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('veste conto che cambia F11');

CREATE TEMP TABLE t_altra AS
SELECT e.soggetto_ruolo_id AS sr_id FROM dbops.fn_pgtap_crea_emittente() e;

-- La credenziale della persona del cliente.
CREATE TEMP TABLE t_u AS
SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Veste F11 cliente', false) o;

-- Il nuovo invito (6) parte dalla porta principale dell'azienda.
SELECT dbops.fn_pgtap_crea_porta((SELECT emittente_soggetto_ruolo_id FROM t_mondo));

-- L'operatore del mondo revoca e reinvita la veste: il livello TUTTO su anagrafiche.
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_mondo), 'anagrafiche', 'TUTTO');

-- Il contesto torna all'operatore del mondo.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

-- La veste CLIENTE accesa: senza azienda, la fixture prende quella del conto.
CREATE TEMP TABLE t_v AS
SELECT dbops.fn_pgtap_crea_veste(u.auth_user_id, m.cliente_soggetto_ruolo_id, 'CLIENTE', NULL, true) AS id
  FROM t_mondo m, t_u u;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE OR REPLACE FUNCTION pg_temp.sposta() RETURNS text LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format(
               'UPDATE anagrafiche.emittenti_fiscali_billing_account SET emittente_soggetto_ruolo_id = %s '
               'WHERE billing_account_id = %s',
               (SELECT sr_id FROM t_altra), (SELECT billing_account_id FROM t_mondo)));
$$;

-- ============================================================
-- 1-2 La veste accesa ferma lo spostamento
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', idg.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id, idg.attivo)
       FROM t_v v JOIN anagrafiche.identita_digitali idg ON idg.id = v.id, t_mondo m),
    't|t',
    '1) la veste CLIENTE accesa nasce sull''azienda del conto del ruolo');

SELECT is(
    (SELECT pg_temp.sposta()) || '|' ||
    (SELECT format('%s', efba.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id)
       FROM anagrafiche.emittenti_fiscali_billing_account efba, t_mondo m
      WHERE efba.billing_account_id = m.billing_account_id),
    'E_VESTE_AZIENDA_SENZA_CONTO|t',
    '2) con la veste accesa il collegamento non cambia azienda: E_VESTE_AZIENDA_SENZA_CONTO');

-- ============================================================
-- 3-5 Revocata la veste, il conto si sposta
-- ============================================================
SELECT anagrafiche.fn_revoca_veste((SELECT id FROM t_v));
SET CONSTRAINTS ALL IMMEDIATE;

SELECT is(
    pg_temp.sposta(),
    NULL,
    '3) revocata la veste, il collegamento cambia azienda');

SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT anagrafiche.fn_revoca_veste(%s)', (SELECT id FROM t_v))),
    NULL,
    '4) la revoca della veste spenta, su un''azienda dove il ruolo non ha piu'' conti, passa');

SELECT is(
    (SELECT count(*)
       FROM anagrafiche.identita_digitali idg, t_mondo m
      WHERE idg.soggetto_ruolo_id = m.cliente_soggetto_ruolo_id
        AND idg.ruolo_applicativo = 'CLIENTE'
        AND idg.attivo
        AND cardinality(script.fn_conti_soggetto_ruolo_azienda(
                idg.soggetto_ruolo_id, idg.emittente_soggetto_ruolo_id)) = 0),
    0::bigint,
    '5) nessuna veste CLIENTE accesa del ruolo resta su un''azienda dove il ruolo non ha conti');

-- ============================================================
-- 6-7 La veste che si riaccende
-- ============================================================
-- Una veste revocata si riaccende solo dal nuovo invito (E_VESTE_REVOCATA):
--   l'emissione del link toglie il segno e la lascia spenta.
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT anagrafiche.fn_emetti_invito_veste(%s, %L, ''INVITO_PORTALE'', now() + interval ''1 day'', ''{}''::jsonb)',
        (SELECT id FROM t_v), 'pgtap-f11-' || gen_random_uuid())),
    NULL,
    '6) il nuovo invito toglie la revoca della veste rimasta sull''azienda senza conti: resta spenta, e passa');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT dbops.fn_pgtap_imposta_veste(%s, ''{"attivo": true}''::jsonb)', (SELECT id FROM t_v))),
    'E_VESTE_AZIENDA_SENZA_CONTO',
    '7) la veste che si riaccende su un''azienda senza conti: E_VESTE_AZIENDA_SENZA_CONTO');

SELECT * FROM finish();
ROLLBACK;
