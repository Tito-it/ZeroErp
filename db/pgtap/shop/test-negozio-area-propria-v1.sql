-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti risponde alla sua area (shop), e non a quella
--   delle vendite: chi cura la vetrina non emette ordini, e viceversa.
-- Oggetti: shop.fn_guard_scrittura_negozio, letto dai verbi shop.fn_vendibile_scrivi,
--   shop.fn_categoria_scrivi, shop.fn_conferma_mail_riparti; l'azione
--   rispondi_prezzo_negozio in shop.fn_richiesta_prezzo_rispondi,
--   shop.fn_richiesta_prezzo_rifiuta, shop.fn_avviso_prezzo_riparti.
-- ChangeSet: 20_code/shop/20261230-01; il catalogo nei CSV di 80_data/sql/config.
-- Brief: brief-negozio-area-clienti §9 (R-7), §14.6.
--
-- ⭐ Un verbo chiamato su una riga che non c'e' distingue il permesso dal resto:
--   E_PERMESSO_NEGATO e' il guard, il codice «non trovato» e' di chi l'ha passato.
--
-- Elenco test (plan 7):
--   1) l'azione delle richieste di prezzo e' dell'area shop, e ne chiede il livello TUTTO
--   2) negozio si', vendite no: scrive la vetrina e fa ripartire la mail
--   3) vendite si', negozio in sola lettura: E_PERMESSO_NEGATO
--   4) lo stesso col negozio chiuso
--   5) l'azione delle vendite non apre le richieste di prezzo
--   6) quella del negozio si', con le vendite chiuse
--   7) ma col negozio in sola lettura l'azione non vale: il tetto e' della sua area
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio area');
GRANT SELECT ON t_mondo TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- Il livello dell'operatore sulle due aree.
CREATE OR REPLACE FUNCTION pg_temp.livelli(p_shop text, p_vendite text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT operatore_auth_user_id FROM t_mondo), 'shop', p_shop::config.livello_accesso);
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT operatore_auth_user_id FROM t_mondo), 'vendite', p_vendite::config.livello_accesso);
    PERFORM pg_temp.operatore();
END $$;

-- I tre gesti sotto il livello di scrittura del negozio.
CREATE OR REPLACE FUNCTION pg_temp.scrive() RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L::uuid, %s, true)', m.articolo_s_id, m.emittente_soggetto_ruolo_id))
           || '|' || pg_temp.codice('SELECT shop.fn_conferma_mail_riparti(-1)')
      FROM t_mondo m
$$;

-- I tre gesti sotto l'azione delle richieste di prezzo.
CREATE OR REPLACE FUNCTION pg_temp.decide() RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice('SELECT shop.fn_richiesta_prezzo_rispondi(-1, 10, script.fn_data_operativa())')
           || '|' || pg_temp.codice('SELECT shop.fn_richiesta_prezzo_rifiuta(-1, ''no'')')
           || '|' || pg_temp.codice('SELECT shop.fn_avviso_prezzo_riparti(-1)')
$$;

SELECT is(
    (SELECT af.schema_db || '|' || ap.livello_minimo_area
       FROM config.azioni_processo ap JOIN config.aree_funzionali af ON af.id = ap.area_id
      WHERE ap.permission_codename = 'rispondi_prezzo_negozio'),
    'shop|TUTTO', '1) l''azione delle richieste di prezzo e'' dell''area shop, e ne chiede il livello TUTTO');

DO $fx$ BEGIN PERFORM pg_temp.livelli('TUTTO', 'BLOCCATO'); END $fx$;
SELECT is(pg_temp.scrive(), 'ok|E_ORD_NOT_FOUND', '2) negozio si'', vendite no: scrive la vetrina e fa ripartire la mail');

DO $fx$ BEGIN PERFORM pg_temp.livelli('LETTURA', 'TUTTO'); END $fx$;
SELECT is(pg_temp.scrive(), 'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO', '3) vendite si'', negozio in sola lettura: E_PERMESSO_NEGATO');

DO $fx$ BEGIN PERFORM pg_temp.livelli('BLOCCATO', 'TUTTO'); END $fx$;
SELECT is(pg_temp.scrive(), 'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO', '4) lo stesso col negozio chiuso');

DO $fx$ BEGIN
    PERFORM pg_temp.livelli('TUTTO', 'TUTTO');
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'prezzo_override_manuale');
    PERFORM pg_temp.operatore();
END $fx$;
SELECT is(pg_temp.decide(), 'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO|E_PERMESSO_NEGATO',
          '5) l''azione delle vendite non apre le richieste di prezzo');

DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'rispondi_prezzo_negozio');
    PERFORM pg_temp.livelli('TUTTO', 'BLOCCATO');
END $fx$;
SELECT is(pg_temp.decide(), 'E_SHOP_RIGA_NON_TROVATA|E_SHOP_RIGA_NON_TROVATA|E_SHOP_RIGA_NON_TROVATA',
          '6) quella del negozio si'', con le vendite chiuse');

DO $fx$ BEGIN PERFORM pg_temp.livelli('LETTURA', 'TUTTO'); END $fx$;
SELECT is(pg_temp.decide(), 'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO|E_PERMESSO_NEGATO',
          '7) ma col negozio in sola lettura l''azione non vale: il tetto e'' della sua area');

SELECT * FROM finish();
ROLLBACK;
