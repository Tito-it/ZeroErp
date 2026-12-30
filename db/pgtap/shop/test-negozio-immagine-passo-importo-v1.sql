-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: tre letture del cliente del negozio: il file di un'immagine, il passo
--   dell'unita', l'importo di riga con l'IVA.
-- Oggetti: shop.fn_immagine; shop.fn_catalogo (passo); shop.fn_carrello
--   (passo, importo_con_iva), composto da shop.fn_carrello_componi.
-- ChangeSet: 20_code/shop/20261230-03, 20261230-04.
-- Brief: brief-negozio-area-clienti §9 (R-3, R-4, R-5).
--
-- Elenco test (plan 11):
--   L'immagine
--   1) il cliente legge chiave, tipo e impronta dell'immagine di un articolo che vede
--   2) quella di un articolo tolto dalla vendita: E_ARTICOLO_IMMAGINE_NON_TROVATA
--   3) e una che non esiste: lo stesso codice
--   4a) un operatore: E_CLIENTE_NON_TROVATO
--   4b) il cliente di un altro: lo stesso
--   Il passo
--   5) il catalogo porta il passo dell'unita' base, lo stesso della scheda
--   6) il carrello quello dell'unita' della riga, che e' un altro
--   L'importo
--   7) con una riga sola, l'importo con l'IVA e' il totale del carrello
--   8) l'importo con l'IVA e' l'importo piu' la sua imposta
--   9) una riga senza prezzo non ha importo con l'IVA
--   10) con un prezzo a tre decimali l'imposta si calcola sull'importo gia' arrotondato, come nel totale
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(11);

CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio immagine');
GRANT SELECT ON t_mondo TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- ============================================================
-- Fixture
-- ============================================================
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT operatore_auth_user_id FROM t_mondo), 'catalogo', 'TUTTO');
END $fx$;
SELECT pg_temp.operatore();

-- Un'immagine su S, che si vede, e una su T, che si toglie dalla vendita.
CREATE TEMP TABLE t_immagine (lettera text PRIMARY KEY, id bigint);
GRANT SELECT ON t_immagine TO PUBLIC;
INSERT INTO t_immagine
SELECT 'S', catalogo.fn_aggiungi_immagine_articolo(m.articolo_s_id, 'image/png', 's.png', 10, 'pgtap/negozio/s-' || m.cliente_id, repeat('a', 64)) FROM t_mondo m;
INSERT INTO t_immagine
SELECT 'T', catalogo.fn_aggiungi_immagine_articolo(m.articolo_t_id, 'image/png', 't.png', 10, 'pgtap/negozio/t-' || m.cliente_id, repeat('b', 64)) FROM t_mondo m;
DO $fx$ BEGIN
    PERFORM shop.fn_vendibile_scrivi(m.articolo_t_id, m.emittente_soggetto_ruolo_id, false) FROM t_mondo m;
END $fx$;

-- S si vende anche a scatole di 12, a passo mezzo.
CREATE TEMP TABLE t_uom AS
SELECT um.id AS scatola
  FROM catalogo.unita_misura um, t_mondo m
  JOIN catalogo.articoli a ON a.id = m.articolo_s_id
 WHERE um.id <> a.uom_id AND um.attivo
 ORDER BY um.id LIMIT 1;
GRANT SELECT ON t_uom TO PUBLIC;
INSERT INTO catalogo.articoli_uom_operativa (articolo_id, uom_id, factor_to_base, is_sell_uom, qty_step, max_decimals)
SELECT m.articolo_s_id, u.scatola, 12, true, 0.5, 2 FROM t_mondo m, t_uom u;

-- F si vede senza prezzo: sta in un listino che la categoria del cliente non usa.
CREATE TEMP TABLE t_listino_b AS
SELECT l.* FROM t_mondo m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-b', script.fn_data_operativa(), NULL, true) l;
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(
                (SELECT listino_versione_id FROM t_listino_b), ARRAY[(SELECT articolo_f_id FROM t_mondo)], 50);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass, (SELECT listino_versione_id FROM t_listino_b), 'ATTIVA');
END $fx$;

-- ============================================================
-- L'immagine
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.sql_immagine(p_cliente_id bigint, p_immagine_id bigint) RETURNS text
LANGUAGE sql AS $$ SELECT format('SELECT * FROM shop.fn_immagine(%s, %s)', p_cliente_id, p_immagine_id) $$;

SELECT is(pg_temp.codice(pg_temp.sql_immagine((SELECT cliente_id FROM t_mondo), (SELECT id FROM t_immagine WHERE lettera = 'S'))),
          'E_CLIENTE_NON_TROVATO', '4a) un operatore non passa dalla porta del cliente: E_CLIENTE_NON_TROVATO');

SELECT pg_temp.cliente();
SELECT is(
    (SELECT format('%s|%s|%s', i.storage_key = 'pgtap/negozio/s-' || m.cliente_id, i.mime_type, i.sha256 = repeat('a', 64))
       FROM t_mondo m, t_immagine t, LATERAL shop.fn_immagine(m.cliente_id, t.id) i WHERE t.lettera = 'S'),
    't|image/png|t', '1) il cliente legge chiave, tipo e impronta dell''immagine di un articolo che vede');
SELECT is(pg_temp.codice(pg_temp.sql_immagine((SELECT cliente_id FROM t_mondo), (SELECT id FROM t_immagine WHERE lettera = 'T'))),
          'E_ARTICOLO_IMMAGINE_NON_TROVATA', '2) quella di un articolo tolto dalla vendita: E_ARTICOLO_IMMAGINE_NON_TROVATA');
SELECT is(pg_temp.codice(pg_temp.sql_immagine((SELECT cliente_id FROM t_mondo), -1)),
          'E_ARTICOLO_IMMAGINE_NON_TROVATA', '3) e una che non esiste: lo stesso codice');
SELECT is(pg_temp.codice(pg_temp.sql_immagine(-1, (SELECT id FROM t_immagine WHERE lettera = 'S'))),
          'E_CLIENTE_NON_TROVATO', '4b) il cliente di un altro: E_CLIENTE_NON_TROVATO');

-- ============================================================
-- Il passo
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', c.passo IS NOT NULL,
                   c.passo = (SELECT (u->>'passo')::numeric
                                FROM jsonb_array_elements(shop.fn_articolo(m.cliente_id, m.articolo_s_id)->'unita') u
                               WHERE (u->>'predefinita')::boolean))
       FROM t_mondo m, LATERAL shop.fn_catalogo(m.cliente_id, NULL, NULL, 50, 0) c WHERE c.articolo_id = m.articolo_s_id),
    't|t', '5) il catalogo porta il passo dell''unita'' base, lo stesso della scheda');

-- Una riga del carrello del cliente.
CREATE OR REPLACE FUNCTION pg_temp.riga(p_articolo_id uuid) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT r FROM t_mondo m, LATERAL jsonb_array_elements(shop.fn_carrello(m.cliente_id)->'righe') r
     WHERE r->>'articolo_id' = p_articolo_id::text
$$;

DO $fx$ BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, u.scatola, 0.5) FROM t_mondo m, t_uom u;
END $fx$;
SELECT is((SELECT (pg_temp.riga(articolo_s_id)->>'passo')::numeric FROM t_mondo), 0.5,
          '6) il carrello porta il passo dell''unita'' della riga, che e'' un altro');
DO $fx$ BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, a.uom_id, 3) FROM t_mondo m JOIN catalogo.articoli a ON a.id = m.articolo_s_id;
END $fx$;

-- ============================================================
-- L'importo
-- ============================================================
SELECT is(
    (SELECT (pg_temp.riga(m.articolo_s_id)->>'importo_con_iva')::numeric
            = (shop.fn_carrello(m.cliente_id)->>'totale_con_iva')::numeric
            AND (pg_temp.riga(m.articolo_s_id)->>'importo_con_iva')::numeric > (pg_temp.riga(m.articolo_s_id)->>'importo')::numeric
       FROM t_mondo m),
    true, '7) con una riga sola, l''importo con l''IVA e'' il totale del carrello');
SELECT is(
    (SELECT (x.r->>'importo_con_iva')::numeric
            = (x.r->>'importo')::numeric + round((x.r->>'importo')::numeric * (x.r->>'aliquota')::numeric / 100, 2)
       FROM (SELECT pg_temp.riga(articolo_s_id) AS r FROM t_mondo) x),
    true, '8) l''importo con l''IVA e'' l''importo piu'' la sua imposta');
DO $fx$ BEGIN PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 1) FROM t_mondo m; END $fx$;
SELECT is(
    (SELECT format('%s|%s', x.r->>'stato', coalesce(x.r->>'importo_con_iva', '-'))
       FROM (SELECT pg_temp.riga(articolo_f_id) AS r FROM t_mondo) x),
    'SENZA_PREZZO|-', '9) una riga senza prezzo non ha importo con l''IVA');

-- Il prezzo a tre decimali lo da' l'operatore, su F con l'IVA al 10 per cento. A 1,145 l'imposta sull'importo
-- arrotondato (1,15) da' 1,27; quella sull'importo pieno, sommata prima o dopo l'arrotondamento, 1,26.
SELECT pg_temp.operatore();
UPDATE catalogo.articoli SET iva_id = (SELECT i.id FROM config.iva i WHERE i.aliquota_iva = 10 ORDER BY i.id LIMIT 1)
 WHERE id = (SELECT articolo_f_id FROM t_mondo);
SELECT pg_temp.cliente();
DO $fx$ BEGIN
    PERFORM shop.fn_carrello_chiedi_prezzo(m.cliente_id, (pg_temp.riga(m.articolo_f_id)->>'riga_id')::bigint) FROM t_mondo m;
END $fx$;
CREATE TEMP TABLE t_riga_f AS SELECT (pg_temp.riga(articolo_f_id)->>'riga_id')::bigint AS riga_id FROM t_mondo;
GRANT SELECT ON t_riga_f TO PUBLIC;
SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'rispondi_prezzo_negozio');
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_riga_f), 1.145, script.fn_data_operativa() + 5);
END $fx$;
SELECT pg_temp.cliente();
SELECT is(
    (SELECT format('%s|%s|%s|%s', x.r->>'stato', (x.r->>'aliquota')::numeric = 10,
                   (x.r->>'importo')::numeric, (x.r->>'importo_con_iva')::numeric)
       FROM (SELECT pg_temp.riga(articolo_f_id) AS r FROM t_mondo) x),
    'RISPOSTA|t|1.15|1.27', '10) con un prezzo a tre decimali l''imposta si calcola sull''importo gia'' arrotondato');

SELECT * FROM finish();
ROLLBACK;
