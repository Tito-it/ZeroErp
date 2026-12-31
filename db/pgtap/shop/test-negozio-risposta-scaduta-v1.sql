-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti, la risposta al prezzo che scade: la riga
--   si legge SCADUTA, resta ferma, ferma la conferma, e si puo' chiedere di nuovo.
-- Oggetti: shop.fn_carrello, fn_carrello_metti, fn_carrello_chiedi_prezzo,
--   fn_carrello_conferma, shop.fn_richiesta_prezzo_rispondi.
-- ChangeSet: 20_code/shop/20261229-24, -28, -29.
-- Brief: brief-negozio-area-clienti §3.8, casi 7 (la risposta scaduta) e 15; il
--   contratto e' al §4.5.
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: una risposta scaduta non si costruisce dai verbi, che rifiutano una scadenza passata: la data si scrive sulla riga del carrello, che l'applicazione ha in sola lettura
--
-- ⭐ Il resto del negozio gira come l'applicazione, nei file fratelli. Qui da
--   proprietario si prova solo cio' che viene PRIMA della scrittura dell'ordine:
--   la conferma di un carrello con una riga scaduta si ferma sulla riga, e
--   all'ordine non arriva.
--
-- Elenco test (plan 8):
--   1) la risposta non ancora scaduta: la riga e' RISPOSTA
--   2) con la scadenza a ieri la riga e' SCADUTA, senza prezzo
--   3) resta ferma: un'altra quantita', E_SHOP_RIGA_FERMA
--   4) ferma la conferma: E_SHOP_RIGA_SCADUTA, e il carrello lo dice prima
--   5) si puo' chiedere di nuovo: torna IN_ATTESA
--   6) l'operatore risponde di nuovo: torna RISPOSTA, col prezzo nuovo
--   7) scaduta un'altra volta, si lascia togliere
--   8) e il carrello resta senza righe
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio scaduta');
GRANT SELECT ON t_mondo TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

CREATE OR REPLACE FUNCTION pg_temp.carrello() RETURNS jsonb
LANGUAGE sql AS $$ SELECT shop.fn_carrello(m.cliente_id) FROM t_mondo m $$;

-- La riga di F nel carrello com'e' adesso.
CREATE OR REPLACE FUNCTION pg_temp.riga() RETURNS jsonb
LANGUAGE sql AS $$
    SELECT r.riga
      FROM jsonb_array_elements(pg_temp.carrello()->'righe') r(riga), t_mondo m
     WHERE (r.riga->>'articolo_id')::uuid = m.articolo_f_id
$$;

-- La riga di F, una volta nel carrello.
CREATE TEMP TABLE t_riga (riga_id bigint);
GRANT SELECT ON t_riga TO PUBLIC;

-- La risposta della riga scade ieri.
CREATE OR REPLACE FUNCTION pg_temp.scade() RETURNS void
LANGUAGE sql AS $$
    UPDATE shop.carrelli_righe SET risposta_valida_fino = script.fn_data_operativa() - 1
     WHERE id = (SELECT riga_id FROM t_riga)
$$;

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'rispondi_prezzo_negozio');
END $fx$;

-- F si vede senza prezzo: sta in un listino dell'utility che la categoria del cliente non usa.
CREATE TEMP TABLE t_listino_b AS
SELECT l.* FROM t_mondo m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-b', script.fn_data_operativa(), NULL, true) l;
DO $fx$
BEGIN
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(
                (SELECT listino_versione_id FROM t_listino_b), ARRAY[(SELECT articolo_f_id FROM t_mondo)], 50);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass,
                                         (SELECT listino_versione_id FROM t_listino_b), 'ATTIVA');
END
$fx$;

-- Il cliente mette F, sceglie la consegna e chiede il prezzo; l'operatore risponde.
SELECT pg_temp.cliente();
DO $fx$
BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 2) FROM t_mondo m;
    INSERT INTO t_riga SELECT (pg_temp.riga()->>'riga_id')::bigint;
    PERFORM shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id)
       FROM t_mondo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i;
    PERFORM shop.fn_carrello_chiedi_prezzo((SELECT cliente_id FROM t_mondo), (SELECT riga_id FROM t_riga));
END
$fx$;
SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_riga), 80, script.fn_data_operativa());
END $fx$;
SELECT pg_temp.cliente();

-- ============================================================
-- La risposta scade
-- ============================================================
SELECT is(pg_temp.riga()->>'stato', 'RISPOSTA', '1) la risposta che scade oggi vale ancora: la riga e'' RISPOSTA');

DO $fx$ BEGIN PERFORM pg_temp.scade(); END $fx$;

SELECT is(
    (SELECT format('%s|%s|%s', r->>'stato', r->>'imponibile' IS NULL, r->>'modificabile') FROM (SELECT pg_temp.riga() AS r) x),
    'SCADUTA|t|false', '2) con la scadenza a ieri la riga e'' SCADUTA, senza prezzo');

SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 5)',
                                (SELECT cliente_id FROM t_mondo), (SELECT articolo_f_id FROM t_mondo))),
          'E_SHOP_RIGA_FERMA', '3) resta ferma: un''altra quantita'', E_SHOP_RIGA_FERMA');

SELECT is(
    (SELECT format('%s|%s|%s', k->>'confermabile', k->'motivi'->0->>'codice',
                   pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)', m.cliente_id,
                                         k->>'carrello_id', k->>'versione', k->>'totale_con_iva')))
       FROM t_mondo m, (SELECT pg_temp.carrello() AS k) x),
    'false|E_SHOP_RIGA_SCADUTA|E_SHOP_RIGA_SCADUTA',
    '4) ferma la conferma: E_SHOP_RIGA_SCADUTA, e il carrello lo dice prima');

CREATE TEMP TABLE t_richiesta AS
SELECT pg_temp.codice(format('SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)',
                             (SELECT cliente_id FROM t_mondo), (SELECT riga_id FROM t_riga))) AS esito;

SELECT is((SELECT esito FROM t_richiesta) || '|' || (pg_temp.riga()->>'stato'), 'ok|IN_ATTESA',
          '5) si puo'' chiedere di nuovo: torna IN_ATTESA');

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_riga), 70, script.fn_data_operativa() + 3);
END $fx$;
SELECT pg_temp.cliente();

SELECT is(
    (SELECT format('%s|%s', r->>'stato', round((r->>'imponibile')::numeric, 2)) FROM (SELECT pg_temp.riga() AS r) x),
    'RISPOSTA|70.00', '6) l''operatore risponde di nuovo: torna RISPOSTA, col prezzo nuovo');

DO $fx$ BEGIN PERFORM pg_temp.scade(); END $fx$;

SELECT is(
    (pg_temp.riga()->>'stato')
    || '|' || pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 0)',
                                    (SELECT cliente_id FROM t_mondo), (SELECT articolo_f_id FROM t_mondo))),
    'SCADUTA|ok', '7) scaduta un''altra volta, si lascia togliere');

SELECT is(jsonb_array_length(pg_temp.carrello()->'righe'), 0, '8) e il carrello resta senza righe');

SELECT * FROM finish();
ROLLBACK;
