-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le tre liste dell'operatore sul negozio dell'area clienti: le
--   richieste di prezzo, gli articoli in vendita, le categorie.
-- Oggetti: shop.vw_richieste_prezzo_lista, shop.vw_articoli_vendibili_lista,
--   shop.vw_categorie_lista, shop.fn_richiesta_prezzo_stato.
-- ChangeSet: 20_code/shop/20261229-29 (lo stato della riga), -38 (le viste).
-- Brief: brief-negozio-area-clienti §4.3.
--
-- Gira come l'applicazione (runner di default): chi vede quali righe lo decide
-- la row level security, e l'asserzione 14 vale solo cosi'. Due negozi, di due
-- aziende, da dbops.fn_pgtap_crea_mondo_negozio.
-- ⭐ Che le colonne iscritte in ui.lista_colonna esistano nelle viste lo prova
--   il presidio db/pgtap/ui/test-lista-colonna-campo-sorgente-in-vista-v1.sql,
--   per ogni lista: qui si prova che cosa le viste mostrano.
--
-- Elenco test (plan 16):
--    1) le tre viste sono security_invoker
--   Le richieste di prezzo
--    2) senza richieste la lista e' vuota, anche col carrello pieno
--    3) la richiesta del cliente: il cliente, l'azienda, l'articolo, la
--       quantita', lo stato IN_ATTESA, le azioni ammesse
--    4) lo stato della riga e' quello di shop.fn_richiesta_prezzo_stato
--    5) dopo la risposta: RISPOSTA, il prezzo, la scadenza, chi ha risposto,
--       l'avviso da fare, e la risposta non piu' ammessa
--    6) il cliente conferma il carrello: la richiesta esce dalla lista
--   Gli articoli in vendita
--    7) le righe del negozio: cinque articoli dell'azienda, in vendita, non comuni
--    8) le categorie della riga, nell'ordine del negozio, e quante sono
--    9) le immagini dell'articolo, contate
--   10) togliere dalla vendita non toglie la riga: vendibile diventa falso
--   11) la riga comune a tutte le aziende: senza azienda, generale
--   Le categorie
--   12) la categoria dell'azienda: codice, nome, ordine, accesa, quante righe la portano
--   13) la categoria comune: senza azienda, generale; quella spenta resta, spenta
--   Chi legge
--   14) l'operatore di un'altra azienda non vede ne' la richiesta, ne' le righe
--       in vendita, ne' la categoria dell'azienda; la riga e la categoria comuni si'
--   15) e per lui lo stato della riga e' vuoto: fuori perimetro risponde come «non c'e'»
--   16) il cliente non legge nessuna delle tre liste
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_altra AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio liste altra');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio liste');
CREATE TEMP TABLE t_sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-negozio-liste', true);
GRANT SELECT ON t_mondo, t_altra, t_sa TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.operatore_altra_azienda() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_altra)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.super_admin() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_sa)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

SELECT is(
    (SELECT string_agg(coalesce(c.reloptions::text, '-'), ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_class c
      WHERE c.oid IN ('shop.vw_richieste_prezzo_lista'::regclass,
                      'shop.vw_articoli_vendibili_lista'::regclass,
                      'shop.vw_categorie_lista'::regclass)),
    '{security_invoker=true} {security_invoker=true} {security_invoker=true}',
    '1) le tre viste sono security_invoker');

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'prezzo_override_manuale');
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT operatore_auth_user_id FROM t_mondo), 'catalogo', 'TUTTO');
END $fx$;

-- F si vede senza prezzo: sta in un listino dell'utility che la categoria del cliente non usa.
CREATE TEMP TABLE t_listino_b AS
SELECT l.* FROM t_mondo m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-liste-b', script.fn_data_operativa(), NULL, true) l;
DO $fx$
BEGIN
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(
                (SELECT listino_versione_id FROM t_listino_b), ARRAY[(SELECT articolo_f_id FROM t_mondo)], 50);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass,
                                         (SELECT listino_versione_id FROM t_listino_b), 'ATTIVA');
END
$fx$;

-- ============================================================
-- Le richieste di prezzo
-- ============================================================
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_riga (riga_id bigint, carrello_id bigint);
GRANT SELECT ON t_riga TO PUBLIC;
DO $fx$
DECLARE
    k jsonb;
BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1) FROM t_mondo m;
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 2) FROM t_mondo m;
    SELECT shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id) INTO k
      FROM t_mondo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i
     ORDER BY i.indirizzo_id LIMIT 1;
    INSERT INTO t_riga
    SELECT (x->>'riga_id')::bigint, (k->>'carrello_id')::bigint
      FROM jsonb_array_elements(k->'righe') x
     WHERE (x->>'articolo_id')::uuid = (SELECT articolo_f_id FROM t_mondo);
END
$fx$;

SELECT pg_temp.operatore();

SELECT is((SELECT count(*)::integer FROM shop.vw_richieste_prezzo_lista l
            WHERE l.carrello_id = (SELECT carrello_id FROM t_riga)), 0,
          '2) senza richieste la lista e'' vuota, anche col carrello pieno');

SELECT pg_temp.cliente();
DO $fx$ BEGIN
    PERFORM shop.fn_carrello_chiedi_prezzo((SELECT cliente_id FROM t_mondo), (SELECT riga_id FROM t_riga));
END $fx$;

SELECT pg_temp.operatore();

-- La richiesta della fixture, com'e' nella lista: una riga di testo.
CREATE OR REPLACE FUNCTION pg_temp.richiesta() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s|%s|%s|%s|%s|%s|%s|%s|%s|%s',
                        l.stato,
                        l.cliente_id = m.cliente_id AND nullif(l.cliente_ragione_sociale, '') IS NOT NULL,
                        l.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id
                            AND nullif(l.emittente_ragione_sociale, '') IS NOT NULL,
                        l.articolo_id = m.articolo_f_id AND l.articolo_codice = a.codice,
                        round(l.quantita, 2),
                        l.uom_id = a.uom_id AND nullif(l.uom_codice, '') IS NOT NULL,
                        coalesce(round(l.risposta_prezzo, 2)::text, '-'),
                        coalesce(l.avviso_stato, '-'),
                        coalesce(l.risposta_blocco_reason, '-'),
                        coalesce(l.rifiuto_blocco_reason, '-')), ' ; '), 'nessuna')
      FROM t_mondo m
      JOIN catalogo.articoli a ON a.id = m.articolo_f_id
      JOIN shop.vw_richieste_prezzo_lista l ON l.riga_id = (SELECT riga_id FROM t_riga)
$$;

SELECT is(pg_temp.richiesta(), 'IN_ATTESA|t|t|t|2.00|t|-|-|-|-',
          '3) la richiesta del cliente: il cliente, l''azienda, l''articolo, la quantita'', IN_ATTESA, le azioni ammesse');

SELECT is(
    (SELECT bool_and(l.stato = shop.fn_richiesta_prezzo_stato(l.riga_id)) AND count(*) = 1
       FROM shop.vw_richieste_prezzo_lista l WHERE l.carrello_id = (SELECT carrello_id FROM t_riga)),
    true, '4) una riga sola, e il suo stato e'' quello di shop.fn_richiesta_prezzo_stato');

DO $fx$ BEGIN
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_riga), 80, script.fn_data_operativa() + 5);
END $fx$;

SELECT is(
    pg_temp.richiesta() || ' ' ||
    (SELECT format('%s|%s|%s', l.risposta_valida_fino = script.fn_data_operativa() + 5,
                   l.risposta_da_auth_user_id = m.operatore_auth_user_id, nullif(l.risposta_da, '') IS NOT NULL)
       FROM t_mondo m, shop.vw_richieste_prezzo_lista l WHERE l.riga_id = (SELECT riga_id FROM t_riga)),
    'RISPOSTA|t|t|t|2.00|t|80.00|DA_FARE|NON_IN_ATTESA|NON_IN_ATTESA t|t|t',
    '5) dopo la risposta: RISPOSTA, il prezzo, la scadenza, chi ha risposto, l''avviso da fare, la risposta non piu'' ammessa');

SELECT pg_temp.cliente();
DO $fx$ BEGIN
    PERFORM shop.fn_carrello_conferma(m.cliente_id, (x.k->>'carrello_id')::bigint, (x.k->>'versione')::integer,
                                      (x.k->>'totale_con_iva')::numeric)
       FROM t_mondo m, LATERAL (SELECT shop.fn_carrello(m.cliente_id) AS k) x;
END $fx$;

SELECT pg_temp.operatore();
SELECT is(pg_temp.richiesta(), 'nessuna', '6) il cliente conferma il carrello: la richiesta esce dalla lista');

-- Una seconda richiesta, che resta aperta per le asserzioni su chi legge.
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_riga_2 (riga_id bigint);
GRANT SELECT ON t_riga_2 TO PUBLIC;
DO $fx$
DECLARE
    k jsonb;
BEGIN
    SELECT shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 3) INTO k FROM t_mondo m;
    INSERT INTO t_riga_2 SELECT (k->'righe'->0->>'riga_id')::bigint;
    PERFORM shop.fn_carrello_chiedi_prezzo((SELECT cliente_id FROM t_mondo), (SELECT riga_id FROM t_riga_2));
END
$fx$;

-- ============================================================
-- Gli articoli in vendita
-- ============================================================
SELECT pg_temp.operatore();

SELECT is(
    (SELECT format('%s|%s|%s|%s', count(*), bool_and(l.vendibile), bool_or(l.generale), bool_and(l.articolo_attivo))
       FROM shop.vw_articoli_vendibili_lista l
      WHERE l.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
        AND nullif(l.emittente_ragione_sociale, '') IS NOT NULL),
    '5|t|f|t', '7) le righe del negozio: cinque articoli dell''azienda, in vendita, non comuni');

-- Due categorie dell'azienda, la seconda prima nell'ordine; S le porta tutte e due.
CREATE TEMP TABLE t_cat (quale text PRIMARY KEY, id bigint);
GRANT SELECT ON t_cat TO PUBLIC;
INSERT INTO t_cat SELECT 'uno', shop.fn_categoria_scrivi(NULL, m.emittente_soggetto_ruolo_id, 'pgtap-l1', 'Lista uno', 20) FROM t_mondo m;
INSERT INTO t_cat SELECT 'due', shop.fn_categoria_scrivi(NULL, m.emittente_soggetto_ruolo_id, 'pgtap-l2', 'Lista due', 10) FROM t_mondo m;
INSERT INTO t_cat SELECT 'spenta', shop.fn_categoria_scrivi(NULL, m.emittente_soggetto_ruolo_id, 'pgtap-l3', 'Lista spenta', 30, false) FROM t_mondo m;
DO $fx$ BEGIN
    PERFORM shop.fn_vendibile_scrivi(m.articolo_s_id, m.emittente_soggetto_ruolo_id, true, false,
                                     (SELECT array_agg(id) FROM t_cat WHERE quale IN ('uno', 'due')))
       FROM t_mondo m;
END $fx$;

-- La riga «in vendita» di un articolo della fixture per l'azienda del negozio.
CREATE OR REPLACE FUNCTION pg_temp.vendibile(p_articolo_id uuid) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s|%s|%s|%s|%s', l.vendibile, l.omaggio, coalesce(l.categorie, '-'),
                                      l.categorie_numero, l.immagini_numero), ' ; '), 'nessuna')
      FROM shop.vw_articoli_vendibili_lista l
     WHERE l.articolo_id = p_articolo_id
       AND l.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
$$;

SELECT is(pg_temp.vendibile((SELECT articolo_s_id FROM t_mondo)), 't|f|Lista due, Lista uno|2|0',
          '8) le categorie della riga, nell''ordine del negozio, e quante sono');

DO $fx$ BEGIN
    PERFORM catalogo.fn_aggiungi_immagine_articolo(m.articolo_s_id, 'image/png', 'lista.png', 10, 'k-lista', repeat('a', 64))
       FROM t_mondo m;
END $fx$;
SELECT is(pg_temp.vendibile((SELECT articolo_s_id FROM t_mondo)), 't|f|Lista due, Lista uno|2|1',
          '9) le immagini dell''articolo, contate');

DO $fx$ BEGIN
    PERFORM shop.fn_vendibile_scrivi(m.articolo_t_id, m.emittente_soggetto_ruolo_id, false) FROM t_mondo m;
END $fx$;
SELECT is(pg_temp.vendibile((SELECT articolo_t_id FROM t_mondo)), 'f|f|-|0|0',
          '10) togliere dalla vendita non toglie la riga: vendibile diventa falso');

-- La riga e la categoria comuni a tutte le aziende le scrive il super admin.
SELECT pg_temp.super_admin();
INSERT INTO t_cat SELECT 'comune', shop.fn_categoria_scrivi(NULL, NULL, 'pgtap-lc', 'Lista comune', 5);
DO $fx$ BEGIN
    PERFORM shop.fn_vendibile_scrivi(m.articolo_k_id, NULL, true) FROM t_mondo m;
END $fx$;

SELECT pg_temp.operatore();
SELECT is(
    (SELECT format('%s|%s|%s|%s', count(*), bool_and(l.generale), bool_and(l.emittente_ragione_sociale IS NULL), bool_and(l.vendibile))
       FROM shop.vw_articoli_vendibili_lista l
      WHERE l.articolo_id = (SELECT articolo_k_id FROM t_mondo) AND l.emittente_soggetto_ruolo_id IS NULL),
    '1|t|t|t', '11) la riga comune a tutte le aziende: senza azienda, generale');

-- ============================================================
-- Le categorie
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s|%s|%s|%s', upper(l.codice), l.descrizione, l.ordine, l.attivo, l.articoli_numero, l.generale,
                   l.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id AND nullif(l.emittente_ragione_sociale, '') IS NOT NULL)
       FROM t_mondo m, shop.vw_categorie_lista l WHERE l.categoria_id = (SELECT id FROM t_cat WHERE quale = 'uno')),
    'PGTAP-L1|Lista uno|20|t|1|f|t',
    '12) la categoria dell''azienda: codice, nome, ordine, accesa, quante righe la portano');

SELECT is(
    (SELECT string_agg(format('%s:%s:%s:%s', t.quale, l.generale, l.attivo, l.articoli_numero), ' ' ORDER BY t.quale)
       FROM t_cat t JOIN shop.vw_categorie_lista l ON l.categoria_id = t.id
      WHERE t.quale IN ('comune', 'spenta')),
    'comune:t:t:0 spenta:f:f:0',
    '13) la categoria comune: senza azienda, generale; quella spenta resta, spenta');

-- ============================================================
-- Chi legge
-- ============================================================
SELECT pg_temp.operatore_altra_azienda();

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s',
               (SELECT count(*) FROM shop.vw_richieste_prezzo_lista l WHERE l.riga_id = (SELECT riga_id FROM t_riga_2)),
               (SELECT count(*) FROM shop.vw_articoli_vendibili_lista l
                 WHERE l.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)),
               (SELECT count(*) FROM shop.vw_categorie_lista l WHERE l.categoria_id = (SELECT id FROM t_cat WHERE quale = 'uno')),
               (SELECT count(*) FROM shop.vw_articoli_vendibili_lista l
                 WHERE l.articolo_id = (SELECT articolo_k_id FROM t_mondo) AND l.generale),
               (SELECT count(*) FROM shop.vw_categorie_lista l WHERE l.categoria_id = (SELECT id FROM t_cat WHERE quale = 'comune')))),
    '0|0|0|1|1',
    '14) l''operatore di un''altra azienda non vede la richiesta, le righe in vendita, la categoria dell''azienda; le comuni si''');

SELECT is(shop.fn_richiesta_prezzo_stato((SELECT riga_id FROM t_riga_2)), NULL,
          '15) e per lui lo stato della riga e'' vuoto: fuori perimetro risponde come «non c''e''»');

SELECT pg_temp.cliente();
SELECT is(
    (SELECT count(*) FROM shop.vw_richieste_prezzo_lista)::text || '|' ||
    (SELECT count(*) FROM shop.vw_articoli_vendibili_lista)::text || '|' ||
    (SELECT count(*) FROM shop.vw_categorie_lista)::text,
    '0|0|0', '16) il cliente non legge nessuna delle tre liste');

SELECT * FROM finish();
ROLLBACK;
