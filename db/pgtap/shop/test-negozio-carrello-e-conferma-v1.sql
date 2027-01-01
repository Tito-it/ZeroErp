-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti, dal carrello all'ordine: che cosa ferma
--   la conferma, che cosa scrive, e che cosa il cliente legge dopo.
-- Oggetti: shop.fn_carrello, fn_carrello_metti, fn_carrello_consegna,
--   fn_indirizzi_consegna, fn_carrello_conferma, fn_ordini, fn_ordine;
--   shop.fn_check_carrello_confermabile (dentro la conferma).
-- ChangeSet: 20_code/shop/20261229-24, -26, -28; 20_code/script/20261229-25;
--   20_code/vendite/20261230-08 e 20_code/shop/20261230-10 (casi 2, 37-39).
-- Brief: brief-negozio-area-clienti §3.8, casi 6, 7, 8, 9, 13, 14, 17, 18, 24; il
--   contratto e' al §4.5. La risposta scaduta del caso 7 sta in
--   test-negozio-risposta-scaduta-v1, che gira da proprietario.
--
-- Gira come l'applicazione (runner di default): la conferma scrive l'ordine
-- dentro un verbo SECURITY DEFINER, ed e' li' che il guard del perimetro
-- riconosce la veste del cliente. Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio (S e T a 95 per il cliente, Z a zero, K kit a
-- 30); qui si aggiungono un listino dell'utility che porta F e che nessuna
-- categoria usa (F si vede, senza prezzo), e due ordini scritti dall'operatore:
-- una bozza, e un ordine confermato col kit K. Un secondo negozio, senza ordini,
-- serve al caso dell'indirizzo; un terzo al prezzo di una riga AGGIUNTA del
-- contratto e alla consegna abituale sul soggetto (brief §9, R-10 e R-11).
-- ⭐ Gli ordini si leggono dal contesto dell'operatore: il cliente li legge solo
--   dalle sue due funzioni.
-- ⭐ Il caso 35 lo decide la row level security: da proprietario, che la
--   scavalca, sarebbe rosso. Che l'applicazione non SCRIVA quelle tabelle lo
--   prova test-negozio-postura-v1.
-- ⭐ Il requisito degli indirizzi del ruolo cliente e' configurazione
--   dell'installazione: il caso dell'indirizzo cancellato lo fissa nella sua
--   transazione (nessun indirizzo obbligatorio), come fa chi prova un ruolo.
--
-- Elenco test (plan 39):
--   La conferma si ferma
--    1) senza un carrello: E_SHOP_CARRELLO_NON_TROVATO
--    2) il carrello nasce con la consegna abituale del cliente: non c'e' un
--       indirizzo da scegliere prima di confermare (la consegna che manca e'
--       il caso 29)
--    3) l'indirizzo che non e' fra i suoi: E_SHOP_INDIRIZZO_NON_AMMESSO
--    4) con l'indirizzo il carrello e' confermabile, e il totale e' quello
--       delle righe con la loro IVA
--    5) carrello comune: un'altra persona cambia S con T, di pari prezzo. Il
--       totale coincide, la conferma si ferma: E_SHOP_CARRELLO_CAMBIATO
--    6) una riga senza prezzo: E_SHOP_RIGA_SENZA_PREZZO
--    7) una riga a zero senza omaggio: E_SHOP_RIGA_NON_ORDINABILE
--    8) una riga che ha perso l'IVA: E_SHOP_RIGA_NON_ORDINABILE
--    9) una riga non piu' in vendita: E_SHOP_RIGA_NON_VENDIBILE
--   10) e quella riga si lascia togliere
--   11) il totale che non e' quello visto: E_SHOP_TOTALE_CAMBIATO
--   12) dopo tutti i rifiuti non e' nato nessun ordine
--   La conferma
--   13) rende l'ordine confermato, col totale del carrello
--   14) la testata: canale SHOP, stato CONFERMATO, il carrello come sorgente,
--       il conto del cliente, nessun termine di pagamento
--   15) la riga di S: quantita', prezzo del listino del cliente, la sua
--       origine, l'IVA dell'articolo
--   16) la riga di K: il prezzo e' la somma dei componenti
--   17) gli indirizzi: la consegna scelta e la fatturazione
--   18) la seconda conferma dello stesso carrello rende lo stesso ordine
--   19) e non ne crea un altro
--   20) il kit: i componenti sono quelli dell'ordine scritto dall'operatore
--   21) e anche il prezzo della riga
--   22) dopo la conferma il carrello e' vuoto: il prossimo e' un carrello nuovo
--   I miei ordini (caso 18)
--   23) ci sono l'ordine del negozio e quello scritto dall'operatore; la bozza no
--   24) la bozza non si apre: E_ORD_NOT_FOUND
--   Da dove e' nato l'ordine (R-15; nel file stanno dopo il 23)
--   40) «I miei ordini» rende il canale: SHOP per l'ordine del negozio,
--       ADMIN per quello scritto dall'operatore
--   41) lo stesso nella risposta della conferma e nel dettaglio dei due ordini
--   Il cliente non scrive ordini da se' (caso 8)
--   25) non inserisce un ordine a mano
--   26) non porta la bozza dell'operatore a confermata: non la vede
--   27) nemmeno scrivendo lo stato sulla riga: la bozza e' rimasta bozza
--   28) sul conto ci sono i tre ordini di prima, e nessun altro
--   L'indirizzo (caso 24)
--   29) l'indirizzo cancellato dopo la scelta: il carrello non ha piu' la
--       consegna e la conferma si ferma, E_SHOP_CONSEGNA_MANCANTE
--   30) chi ha i soli indirizzi del soggetto sceglie fra quelli
--   31) e conferma
--   Il negozio che chiude (caso 14)
--   32) l'utility non ha piu' il negozio: E_SHOP_NEGOZIO_CHIUSO
--   33) il cliente cessato: E_SHOP_NEGOZIO_CHIUSO
--   34) il cliente cessato legge ancora i suoi ordini, e li apre
--   Le tabelle del negozio, lette da se' (caso 17)
--   35) il cliente non legge da se' ne' i carrelli, ne' le righe, ne' gli
--       articoli in vendita: li riceve solo dalle sue funzioni
--   36) controprova: l'operatore dell'azienda li legge
--   Il prezzo di una riga AGGIUNTA del contratto, e la consegna sul soggetto
--   37) il carrello ha la riga pronta e la consegna del soggetto, e si conferma
--   38) la riga dell'ordine porta il prezzo del contratto e l'origine CONTRATTO_AGGIUNTA
--   39) la consegna dell'ordine e' l'indirizzo del soggetto, la fatturazione quella del ruolo
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(41);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_indirizzo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio indirizzo');
CREATE TEMP TABLE t_aggiunta AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio aggiunta');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio conferma');
GRANT SELECT ON t_mondo, t_indirizzo, t_aggiunta TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente_di(p_auth_user_id integer, p_identita_id bigint) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', p_auth_user_id::text, false);
    PERFORM set_config('app.current_identita_id', p_identita_id::text, false);
END $$;

-- La veste del cliente del negozio principale.
CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE sql AS $$
    SELECT pg_temp.cliente_di(cliente_auth_user_id, cliente_identita_id) FROM t_mondo
$$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- Mette un articolo nel carrello del cliente della fixture (zero lo toglie).
CREATE OR REPLACE FUNCTION pg_temp.metti(p_articolo_id uuid, p_quantita numeric) RETURNS jsonb
LANGUAGE sql AS $$ SELECT shop.fn_carrello_metti(m.cliente_id, p_articolo_id, NULL, p_quantita) FROM t_mondo m $$;

-- Il carrello com'e' adesso.
CREATE OR REPLACE FUNCTION pg_temp.carrello() RETURNS jsonb
LANGUAGE sql AS $$ SELECT shop.fn_carrello(m.cliente_id) FROM t_mondo m $$;

-- La conferma del carrello letto in p_carrello, col totale visto (o quello dato): il codice.
CREATE OR REPLACE FUNCTION pg_temp.conferma(p_carrello jsonb, p_totale numeric DEFAULT NULL) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)',
                                 m.cliente_id, p_carrello->>'carrello_id', p_carrello->>'versione',
                                 coalesce(p_totale, (p_carrello->>'totale_con_iva')::numeric)))
      FROM t_mondo m
$$;

-- Lo stato della riga di un articolo nel carrello com'e' adesso.
CREATE OR REPLACE FUNCTION pg_temp.stato_riga(p_articolo_id uuid) RETURNS text
LANGUAGE sql AS $$
    SELECT r.riga->>'stato'
      FROM jsonb_array_elements(pg_temp.carrello()->'righe') r(riga)
     WHERE (r.riga->>'articolo_id')::uuid = p_articolo_id
$$;

-- Sceglie per la consegna il primo indirizzo offerto, e rende il carrello.
CREATE OR REPLACE FUNCTION pg_temp.scegli_consegna() RETURNS jsonb
LANGUAGE sql AS $$
    SELECT shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id)
      FROM t_mondo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i
     ORDER BY i.indirizzo_id
     LIMIT 1
$$;

SELECT pg_temp.operatore();

-- L'aliquota degli articoli della fixture.
CREATE TEMP TABLE t_iva AS
SELECT i.aliquota_iva AS aliquota
  FROM t_mondo m JOIN catalogo.articoli a ON a.id = m.articolo_s_id JOIN config.iva i ON i.id = a.iva_id;
GRANT SELECT ON t_iva TO PUBLIC;

-- Un secondo listino dell'utility, attivo, che porta F: nessuna categoria lo usa.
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

-- Gli ordini dell'operatore: una bozza con S, e un ordine col kit K, che nasce
-- in bozza, prende i componenti dal listino e poi si conferma.
CREATE TEMP TABLE t_bozza AS
SELECT o.* FROM t_mondo m,
       dbops.fn_pgtap_crea_ordine_con_righe('negozio bozza', 'DRAFT', m.billing_account_id, 1, 10, m.articolo_s_id) o;
CREATE TEMP TABLE t_operatore AS
SELECT o.* FROM t_mondo m,
       dbops.fn_pgtap_crea_ordine_con_righe('negozio operatore', 'DRAFT', m.billing_account_id, 1, 10, m.articolo_k_id) o;
GRANT SELECT ON t_bozza, t_operatore TO PUBLIC;
DO $fx$
BEGIN
    PERFORM vendite.fn_ordine_riga_componenti_init(
                (SELECT ordine_riga_id FROM t_operatore), (SELECT emittente_soggetto_ruolo_id FROM t_mondo),
                script.fn_data_operativa(), NULL::jsonb);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ordini'::regclass, (SELECT ordine_id FROM t_operatore), 'CONFERMATO');
END
$fx$;

-- Gli ordini nati dal negozio sul conto del cliente, letti dall'operatore.
CREATE OR REPLACE FUNCTION pg_temp.ordini_del_negozio() RETURNS bigint
LANGUAGE sql AS $$
    SELECT count(*) FROM vendite.ordini o
     WHERE o.billing_account_id = (SELECT billing_account_id FROM t_mondo)
       AND o.canale_origine = 'SHOP'
$$;

-- ============================================================
-- La conferma si ferma
-- ============================================================
SELECT pg_temp.cliente();

SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, 0, 1, 0)', (SELECT cliente_id FROM t_mondo))),
          'E_SHOP_CARRELLO_NON_TROVATO', '1) senza un carrello: E_SHOP_CARRELLO_NON_TROVATO');

DO $fx$ BEGIN
    PERFORM pg_temp.metti((SELECT articolo_s_id FROM t_mondo), 3);
    PERFORM pg_temp.metti((SELECT articolo_k_id FROM t_mondo), 1);
END $fx$;

SELECT is(
    (SELECT format('%s|%s|%s', k->'consegna'->>'origine', k->>'confermabile', jsonb_array_length(k->'motivi'))
       FROM (SELECT pg_temp.carrello() AS k) x),
    'RUOLO|true|0',
    '2) il carrello nasce con la consegna abituale del cliente: e'' confermabile senza scegliere un indirizzo');

SELECT is(pg_temp.codice(format($$SELECT shop.fn_carrello_consegna(%s, 'RUOLO', -1)$$, (SELECT cliente_id FROM t_mondo))),
          'E_SHOP_INDIRIZZO_NON_AMMESSO', '3) l''indirizzo che non e'' fra i suoi: E_SHOP_INDIRIZZO_NON_AMMESSO');

CREATE TEMP TABLE t_letto AS SELECT pg_temp.scegli_consegna() AS k;

SELECT is(
    (SELECT format('%s|%s', k->>'confermabile', k->>'totale_con_iva') FROM t_letto),
    (SELECT format('true|%s', round((3 * 95 + 30) * (1 + i.aliquota / 100), 2)) FROM t_iva i),
    '4) con l''indirizzo il carrello e'' confermabile, e il totale e'' quello delle righe con la loro IVA');

-- Un'altra persona con lo stesso carrello: via S, dentro T, stessa quantita'.
DO $fx$ BEGIN
    PERFORM pg_temp.metti((SELECT articolo_s_id FROM t_mondo), 0);
    PERFORM pg_temp.metti((SELECT articolo_t_id FROM t_mondo), 3);
END $fx$;

SELECT is(
    (SELECT format('%s|%s', (pg_temp.carrello()->>'totale_con_iva') = (k->>'totale_con_iva'), pg_temp.conferma(k))
       FROM t_letto),
    't|E_SHOP_CARRELLO_CAMBIATO',
    '5) carrello comune: S cambiato con T di pari prezzo, il totale coincide e la conferma si ferma');

-- Torna S al posto di T; poi una riga alla volta che non si puo' ordinare.
DO $fx$ BEGIN
    PERFORM pg_temp.metti((SELECT articolo_t_id FROM t_mondo), 0);
    PERFORM pg_temp.metti((SELECT articolo_s_id FROM t_mondo), 3);
    PERFORM pg_temp.metti((SELECT articolo_f_id FROM t_mondo), 1);
END $fx$;

SELECT is(pg_temp.stato_riga((SELECT articolo_f_id FROM t_mondo)) || '|' || pg_temp.conferma(pg_temp.carrello()),
          'SENZA_PREZZO|E_SHOP_RIGA_SENZA_PREZZO', '6) una riga senza prezzo: E_SHOP_RIGA_SENZA_PREZZO');

DO $fx$ BEGIN
    PERFORM pg_temp.metti((SELECT articolo_f_id FROM t_mondo), 0);
    PERFORM pg_temp.metti((SELECT articolo_z_id FROM t_mondo), 1);
END $fx$;

SELECT is(pg_temp.stato_riga((SELECT articolo_z_id FROM t_mondo)) || '|' || pg_temp.conferma(pg_temp.carrello()),
          'NON_ORDINABILE|E_SHOP_RIGA_NON_ORDINABILE', '7) una riga a zero senza omaggio: E_SHOP_RIGA_NON_ORDINABILE');

DO $fx$ BEGIN
    PERFORM pg_temp.metti((SELECT articolo_z_id FROM t_mondo), 0);
    PERFORM pg_temp.metti((SELECT articolo_t_id FROM t_mondo), 1);
END $fx$;

-- T perde l'IVA.
SELECT pg_temp.operatore();
UPDATE catalogo.articoli SET iva_id = NULL WHERE id = (SELECT articolo_t_id FROM t_mondo);
SELECT pg_temp.cliente();

SELECT is(pg_temp.stato_riga((SELECT articolo_t_id FROM t_mondo)) || '|' || pg_temp.conferma(pg_temp.carrello()),
          'NON_ORDINABILE|E_SHOP_RIGA_NON_ORDINABILE', '8) una riga che ha perso l''IVA: E_SHOP_RIGA_NON_ORDINABILE');

-- T riprende l'IVA ed esce dalla vendita.
SELECT pg_temp.operatore();
UPDATE catalogo.articoli a
   SET iva_id = (SELECT s.iva_id FROM catalogo.articoli s WHERE s.id = (SELECT articolo_s_id FROM t_mondo))
 WHERE a.id = (SELECT articolo_t_id FROM t_mondo);
DO $fx$ BEGIN
    PERFORM shop.fn_vendibile_scrivi(m.articolo_t_id, m.emittente_soggetto_ruolo_id, false) FROM t_mondo m;
END $fx$;
SELECT pg_temp.cliente();

SELECT is(pg_temp.stato_riga((SELECT articolo_t_id FROM t_mondo)) || '|' || pg_temp.conferma(pg_temp.carrello()),
          'NON_VENDIBILE|E_SHOP_RIGA_NON_VENDIBILE', '9) una riga non piu'' in vendita: E_SHOP_RIGA_NON_VENDIBILE');

SELECT is(
    pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 0)',
                          (SELECT cliente_id FROM t_mondo), (SELECT articolo_t_id FROM t_mondo)))
    || '|' || coalesce(pg_temp.stato_riga((SELECT articolo_t_id FROM t_mondo)), 'tolta'),
    'ok|tolta', '10) e quella riga si lascia togliere');

CREATE TEMP TABLE t_pronto AS SELECT pg_temp.carrello() AS k;

SELECT is(pg_temp.conferma(k, (k->>'totale_con_iva')::numeric + 1), 'E_SHOP_TOTALE_CAMBIATO',
          '11) il totale che non e'' quello visto: E_SHOP_TOTALE_CAMBIATO')
  FROM t_pronto;

SELECT pg_temp.operatore();
SELECT is(pg_temp.ordini_del_negozio(), 0::bigint, '12) dopo tutti i rifiuti non e'' nato nessun ordine');

-- ============================================================
-- La conferma
-- ============================================================
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_ordine AS
SELECT shop.fn_carrello_conferma(m.cliente_id, (p.k->>'carrello_id')::bigint, (p.k->>'versione')::integer,
                                 (p.k->>'totale_con_iva')::numeric) AS o
  FROM t_mondo m, t_pronto p;
GRANT SELECT ON t_ordine, t_pronto TO PUBLIC;

SELECT is(
    (SELECT format('%s|%s|%s', o->>'stato', o->>'totale_con_iva', jsonb_array_length(o->'righe')) FROM t_ordine),
    (SELECT format('CONFERMATO|%s|2', p.k->>'totale_con_iva') FROM t_pronto p),
    '13) la conferma rende l''ordine confermato, col totale del carrello');

SELECT pg_temp.operatore();

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s|%s', o.canale_origine,
                   (SELECT s.codice_interno FROM config.stati_doc_ordini s WHERE s.id = o.stato_doc_ordine_id),
                   (SELECT s.codice_interno FROM config.sorgenti s WHERE s.id = o.sorgente_tipo_id),
                   o.sorgente_id = (SELECT (p.k->>'carrello_id')::bigint FROM t_pronto p),
                   o.billing_account_id = (SELECT billing_account_id FROM t_mondo),
                   o.termine_pagamento_id IS NULL)
       FROM vendite.ordini o
      WHERE o.id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)),
    'SHOP|CONFERMATO|CARRELLO_NEGOZIO|t|t|t',
    '14) la testata: canale SHOP, stato CONFERMATO, il carrello come sorgente, il conto del cliente, nessun termine di pagamento');

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s', round(r.quantita, 2), round(r.prezzo_unitario, 2), r.origine_prezzo,
                   r.listino_riga_id IS NOT NULL, (SELECT i.aliquota_iva FROM config.iva i WHERE i.id = r.iva_id))
       FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)
        AND r.articolo_id = (SELECT articolo_s_id FROM t_mondo)),
    (SELECT format('3.00|95.00|CATEGORIA|t|%s', i.aliquota) FROM t_iva i),
    '15) la riga di S: quantita'', prezzo del listino del cliente, la sua origine, l''IVA dell''articolo');

SELECT is(
    (SELECT format('%s|%s|%s', round(r.quantita, 2), round(r.prezzo_unitario, 2), r.origine_prezzo)
       FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)
        AND r.articolo_id = (SELECT articolo_k_id FROM t_mondo)),
    '1.00|30.00|COMPONENTI',
    '16) la riga di K: il prezzo e'' la somma dei componenti');

SELECT is(
    (SELECT string_agg(ti.codice_interno, ',' ORDER BY ti.codice_interno)
       FROM vendite.ordini_indirizzi oi
       JOIN config.tipi_indirizzi ti ON ti.id = oi.tipo_indirizzo_id
      WHERE oi.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)),
    'CON,FATT',
    '17) gli indirizzi dell''ordine: la consegna scelta e la fatturazione');

SELECT pg_temp.cliente();
SELECT is(
    (SELECT shop.fn_carrello_conferma(m.cliente_id, (p.k->>'carrello_id')::bigint, 1, 0)->>'ordine_id'
       FROM t_mondo m, t_pronto p),
    (SELECT t.o->>'ordine_id' FROM t_ordine t),
    '18) la seconda conferma dello stesso carrello rende lo stesso ordine');

SELECT pg_temp.operatore();
SELECT is(pg_temp.ordini_del_negozio(), 1::bigint, '19) e non ne crea un altro');

-- I componenti di una riga, in una stringa: quantita', prezzo e origine.
CREATE OR REPLACE FUNCTION pg_temp.componenti(p_riga_id bigint) RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(format('%s|%s|%s|%s', c.componente_id, round(c.quantita, 4), round(c.prezzo_unitario, 4), c.origine_prezzo),
                      ' ' ORDER BY c.componente_id)
      FROM vendite.ordini_righe_componenti c
     WHERE c.riga_ordine_id = p_riga_id
$$;

SELECT is(
    (SELECT pg_temp.componenti(r.id)
       FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)
        AND r.articolo_id = (SELECT articolo_k_id FROM t_mondo)),
    (SELECT pg_temp.componenti(ordine_riga_id) FROM t_operatore),
    '20) il kit: i componenti sono quelli dell''ordine scritto dall''operatore');

SELECT is(
    (SELECT format('%s|%s', round(r.prezzo_unitario, 2), r.origine_prezzo)
       FROM vendite.ordini_righe r WHERE r.id = (SELECT ordine_riga_id FROM t_operatore)),
    '30.00|COMPONENTI',
    '21) e anche il prezzo della riga');

SELECT pg_temp.cliente();
SELECT is(
    (SELECT format('%s|%s', k->>'carrello_id' IS NULL, jsonb_array_length(k->'righe')) FROM (SELECT pg_temp.carrello() AS k) x),
    't|0',
    '22) dopo la conferma il carrello e'' vuoto: il prossimo e'' un carrello nuovo');

-- ============================================================
-- I miei ordini
-- ============================================================
SELECT is(
    (SELECT string_agg(CASE o.ordine_id
                         WHEN (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t) THEN 'negozio'
                         WHEN (SELECT ordine_id FROM t_operatore) THEN 'operatore'
                         WHEN (SELECT ordine_id FROM t_bozza) THEN 'bozza'
                         ELSE 'altro' END || ':' || o.stato, ' ' ORDER BY o.ordine_id)
       FROM shop.fn_ordini(50, 0) o),
    (SELECT string_agg(x.chi || ':CONFERMATO', ' ' ORDER BY x.id)
       FROM (SELECT 'negozio' AS chi, (t.o->>'ordine_id')::bigint AS id FROM t_ordine t
             UNION ALL SELECT 'operatore', ordine_id FROM t_operatore) x),
    '23) ci sono l''ordine del negozio e quello scritto dall''operatore; la bozza no');

-- Il canale: lo scrive chi crea l'ordine, e le letture del cliente lo rendono com'e'.
SELECT is(
    (SELECT string_agg(CASE o.ordine_id
                         WHEN (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t) THEN 'negozio'
                         WHEN (SELECT ordine_id FROM t_operatore) THEN 'operatore'
                         ELSE 'altro' END || ':' || o.canale_origine, ' ' ORDER BY o.ordine_id)
       FROM shop.fn_ordini(50, 0) o),
    (SELECT string_agg(x.chi || ':' || x.canale, ' ' ORDER BY x.id)
       FROM (SELECT 'negozio' AS chi, 'SHOP' AS canale, (t.o->>'ordine_id')::bigint AS id FROM t_ordine t
             UNION ALL SELECT 'operatore', 'ADMIN', ordine_id FROM t_operatore) x),
    '40) «I miei ordini» rende il canale: SHOP per l''ordine del negozio, ADMIN per quello dell''operatore');

SELECT is(
    (SELECT format('%s|%s|%s',
                   t.o->>'canale_origine',
                   shop.fn_ordine((t.o->>'ordine_id')::bigint)->>'canale_origine',
                   shop.fn_ordine((SELECT ordine_id FROM t_operatore))->>'canale_origine')
       FROM t_ordine t),
    'SHOP|SHOP|ADMIN',
    '41) lo stesso nella risposta della conferma e nel dettaglio dei due ordini');

SELECT is(pg_temp.codice(format('SELECT shop.fn_ordine(%s)', (SELECT ordine_id FROM t_bozza))),
          'E_ORD_NOT_FOUND', '24) la bozza non si apre: E_ORD_NOT_FOUND');

-- ============================================================
-- Il cliente non scrive ordini da se'
-- ============================================================
SELECT isnt(pg_temp.codice(format('INSERT INTO vendite.ordini (billing_account_id) VALUES (%s)',
                                  (SELECT billing_account_id FROM t_mondo))),
            'ok', '25) il cliente non inserisce un ordine a mano');

-- ⚠️ 2027-01-01: il cliente legge i soli ordini usciti dall'azienda (20261230-28 … -30,
--   brief-area-clienti-fatture-e-saldi), quindi la bozza non la vede nemmeno: il
--   builder si ferma alla lettura della testata, prima del verbo che rispondeva
--   E_ORD_NOT_FOUND. Si asserisce la frase del builder: un rifiuto senza codice
--   da solo non distingue.
CREATE OR REPLACE FUNCTION pg_temp.frase(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLERRM;
END $$;

SELECT matches(pg_temp.frase(format($$SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini'::regclass, %s, 'CONFERMATO')$$,
                                    (SELECT ordine_id FROM t_bozza))),
               'non esiste o non e'' visibile$',
               '26) non porta la bozza dell''operatore a confermata: non la vede');

DO $fx$
BEGIN
    -- Scrive lo stato sulla riga: un rifiuto, oppure nessuna riga toccata.
    PERFORM pg_temp.codice(format('UPDATE vendite.ordini SET stato_doc_ordine_id = %s WHERE id = %s',
                                  (SELECT o.stato_doc_ordine_id FROM t_operatore o), (SELECT ordine_id FROM t_bozza)));
END
$fx$;

SELECT pg_temp.operatore();
SELECT is(
    (SELECT o.stato_doc_ordine_id FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM t_bozza)),
    (SELECT stato_doc_ordine_id FROM t_bozza),
    '27) nemmeno scrivendo lo stato sulla riga: la bozza e'' rimasta bozza');

SELECT is(
    (SELECT count(*) FROM vendite.ordini o
      WHERE o.billing_account_id = (SELECT billing_account_id FROM t_mondo)),
    3::bigint,
    '28) sul conto ci sono i tre ordini di prima, e nessun altro');

-- ============================================================
-- L'indirizzo
-- Un secondo negozio, senza ordini: un indirizzo che un ordine ha gia' usato
-- non si cancella.
-- ============================================================
SELECT pg_temp.cliente_di((SELECT cliente_auth_user_id FROM t_indirizzo), (SELECT cliente_identita_id FROM t_indirizzo));
DO $fx$ BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1) FROM t_indirizzo m;
    PERFORM shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id)
       FROM t_indirizzo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i;
END $fx$;

-- Il ruolo cliente non ha piu' indirizzi obbligatori, e il suo indirizzo si cancella.
SELECT script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_indirizzo));
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT sr.tipo_ruolo_id FROM anagrafiche.soggetti_ruoli sr
                         WHERE sr.id = (SELECT cliente_soggetto_ruolo_id FROM t_indirizzo));
DELETE FROM anagrafiche.indirizzi WHERE soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM t_indirizzo);
SELECT pg_temp.cliente_di((SELECT cliente_auth_user_id FROM t_indirizzo), (SELECT cliente_identita_id FROM t_indirizzo));

SELECT is(
    (SELECT format('%s|%s|%s', k->'consegna' = 'null'::jsonb, k->>'confermabile',
                   pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)', m.cliente_id,
                                         k->>'carrello_id', k->>'versione', k->>'totale_con_iva')))
       FROM t_indirizzo m, LATERAL (SELECT shop.fn_carrello(m.cliente_id) AS k) x),
    't|false|E_SHOP_CONSEGNA_MANCANTE',
    '29) l''indirizzo cancellato dopo la scelta: il carrello non ha piu'' la consegna e la conferma si ferma');

SELECT is(
    (SELECT string_agg(DISTINCT i.origine, ',') FROM t_indirizzo m, shop.fn_indirizzi_consegna(m.cliente_id) i),
    'SOGGETTO',
    '30) chi ha i soli indirizzi del soggetto sceglie fra quelli');

SELECT is(
    (SELECT format('%s|%s', k->'consegna'->>'origine',
                   pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)', x.cliente_id,
                                         k->>'carrello_id', k->>'versione', k->>'totale_con_iva')))
       FROM (SELECT m.cliente_id, shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id) AS k
               FROM t_indirizzo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i
              ORDER BY i.indirizzo_id LIMIT 1) x),
    'SOGGETTO|ok',
    '31) e conferma');

SELECT pg_temp.cliente();

-- ============================================================
-- Il negozio che chiude
-- Il carrello si legge PRIMA della chiusura: dopo, la conferma porta la
-- versione e il totale visti allora.
-- ============================================================
DO $fx$ BEGIN PERFORM pg_temp.metti((SELECT articolo_s_id FROM t_mondo), 1); END $fx$;
CREATE TEMP TABLE t_ultimo AS SELECT pg_temp.scegli_consegna() AS k;
GRANT SELECT ON t_ultimo TO PUBLIC;

SELECT pg_temp.operatore();
UPDATE anagrafiche.emittenti_fiscali_utilities
   SET aperta_negozio = false
 WHERE emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
   AND utility_id = (SELECT utility_id FROM t_mondo);
SELECT pg_temp.cliente();

SELECT is((SELECT pg_temp.conferma(k) FROM t_ultimo), 'E_SHOP_NEGOZIO_CHIUSO',
          '32) l''utility non ha piu'' il negozio: E_SHOP_NEGOZIO_CHIUSO');

-- Il negozio riapre, e il cliente cessa: la fornitura e' finita ieri.
SELECT pg_temp.operatore();
UPDATE anagrafiche.emittenti_fiscali_utilities
   SET aperta_negozio = true
 WHERE emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
   AND utility_id = (SELECT utility_id FROM t_mondo);
UPDATE anagrafiche.clienti
   SET stato_cliente_id = (SELECT id FROM config.stati_cliente WHERE codice_interno = 'CH'),
       data_attivazione = script.fn_data_operativa() - 30,
       data_chiusura = script.fn_data_operativa() - 1
 WHERE id = (SELECT cliente_id FROM t_mondo);
SELECT pg_temp.cliente();

SELECT is((SELECT pg_temp.conferma(k) FROM t_ultimo), 'E_SHOP_NEGOZIO_CHIUSO',
          '33) il cliente cessato: E_SHOP_NEGOZIO_CHIUSO');

SELECT is(
    (SELECT count(*)::text FROM shop.fn_ordini(50, 0))
    || '|' || pg_temp.codice(format('SELECT shop.fn_ordine(%s)', (SELECT t.o->>'ordine_id' FROM t_ordine t))),
    '2|ok',
    '34) il cliente cessato legge ancora i suoi ordini, e li apre');

-- ============================================================
-- Le tabelle del negozio, lette da se'
-- ============================================================
-- Quante righe legge chi e' in sessione, tabella per tabella.
CREATE OR REPLACE FUNCTION pg_temp.righe_del_negozio() RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s',
                  (SELECT count(*) FROM shop.carrelli k WHERE k.cliente_id = m.cliente_id) > 0,
                  (SELECT count(*) FROM shop.carrelli_righe r JOIN shop.carrelli k ON k.id = r.carrello_id
                    WHERE k.cliente_id = m.cliente_id) > 0,
                  (SELECT count(*) FROM shop.articoli_vendibili v
                    WHERE v.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id) > 0)
      FROM t_mondo m
$$;

SELECT is(pg_temp.righe_del_negozio(), 'f|f|f',
          '35) il cliente non legge da se'' ne'' i carrelli, ne'' le righe, ne'' gli articoli in vendita');

SELECT pg_temp.operatore();
SELECT is(pg_temp.righe_del_negozio(), 't|t|t', '36) controprova: l''operatore dell''azienda li legge');

-- ============================================================
-- Il prezzo di una riga AGGIUNTA del contratto, e la consegna sul soggetto
-- Un terzo negozio. F sta in un listino che la categoria del cliente non usa;
-- il contratto del cliente, sul listino del negozio, lo porta con una riga
-- AGGIUNTA a 7: il resolver dei prezzi ne rende l'origine CONTRATTO_AGGIUNTA.
-- Il cliente ha la fatturazione sul ruolo e riceve una consegna sul soggetto:
-- il carrello nasce con quella.
-- ============================================================
SELECT script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_aggiunta));
CREATE TEMP TABLE t_listino_c AS
SELECT l.* FROM t_aggiunta m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-c', script.fn_data_operativa(), NULL, true) l;
DO $fx$
BEGIN
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(
                (SELECT listino_versione_id FROM t_listino_c), ARRAY[(SELECT articolo_f_id FROM t_aggiunta)], 50);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass,
                                         (SELECT listino_versione_id FROM t_listino_c), 'ATTIVA');
END
$fx$;
CREATE TEMP TABLE t_contratto AS
SELECT c.contratto_id
  FROM t_aggiunta m,
       dbops.fn_pgtap_crea_contratto('negozio aggiunta', 'DRAFT',
                                     p_billing_account_id => m.billing_account_id, p_listino_id => m.listino_id) c;
INSERT INTO vendite.contratti_righe (contratto_id, articolo_id, tipo_eccezione, prezzo_unitario)
SELECT c.contratto_id, m.articolo_f_id, 'AGGIUNTA', 7 FROM t_contratto c, t_aggiunta m;
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, (SELECT contratto_id FROM t_contratto), 'ATTIVO');
END $fx$;
-- La consegna sul soggetto: una copia del suo indirizzo, col tipo di consegna.
INSERT INTO anagrafiche.indirizzi_soggetti (soggetto_id, tipo_indirizzo_id, indirizzo_libero,
                                            stato_id, comune_id, codice_postale_id, locality, postal_code)
SELECT i.soggetto_id, (SELECT t.id FROM config.tipi_indirizzi t WHERE t.codice_interno = 'CON'),
       'Via pgTAP consegna soggetto 5', i.stato_id, i.comune_id, i.codice_postale_id, i.locality, i.postal_code
  FROM anagrafiche.indirizzi_soggetti i
 WHERE i.soggetto_id = (SELECT cliente_soggetto_id FROM t_aggiunta)
 ORDER BY i.id
 LIMIT 1;

SELECT pg_temp.cliente_di((SELECT cliente_auth_user_id FROM t_aggiunta), (SELECT cliente_identita_id FROM t_aggiunta));
CREATE TEMP TABLE t_carrello_aggiunta AS
SELECT shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 2) AS k FROM t_aggiunta m;
GRANT SELECT ON t_carrello_aggiunta TO PUBLIC;

SELECT is(
    (SELECT format('%s|%s|%s|%s', k->'righe'->0->>'stato', (k->'righe'->0->>'importo')::numeric,
                   k->'consegna'->>'origine',
                   pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)', m.cliente_id,
                                         k->>'carrello_id', k->>'versione', k->>'totale_con_iva')))
       FROM t_aggiunta m, t_carrello_aggiunta),
    'PRONTA|14.00|SOGGETTO|ok',
    '37) col prezzo di una riga AGGIUNTA del contratto e la consegna sul soggetto, il carrello si conferma');

SELECT script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_aggiunta));
SELECT is(
    (SELECT string_agg(format('%s|%s|%s', round(r.prezzo_unitario, 2), r.origine_prezzo, r.listino_versione_id IS NULL), ',')
       FROM vendite.ordini o
       JOIN vendite.ordini_righe r ON r.ordine_id = o.id
      WHERE o.billing_account_id = (SELECT billing_account_id FROM t_aggiunta)
        AND o.canale_origine = 'SHOP'),
    '7.00|CONTRATTO_AGGIUNTA|t',
    '38) la riga dell''ordine porta il prezzo del contratto e l''origine CONTRATTO_AGGIUNTA, senza listino');

SELECT is(
    (SELECT string_agg(format('%s:%s:%s', ti.codice_interno,
                              CASE ti.codice_interno
                                  WHEN 'CON' THEN (oi.snapshot->>'display' = (SELECT k->'consegna'->>'indirizzo' FROM t_carrello_aggiunta))::text
                                  ELSE '-' END,
                              oi.origine_indirizzo_id IS NULL), ',' ORDER BY ti.codice_interno)
       FROM vendite.ordini o
       JOIN vendite.ordini_indirizzi oi ON oi.ordine_id = o.id
       JOIN config.tipi_indirizzi ti ON ti.id = oi.tipo_indirizzo_id
      WHERE o.billing_account_id = (SELECT billing_account_id FROM t_aggiunta)
        AND o.canale_origine = 'SHOP'),
    'CON:true:t,FATT:-:f',
    '39) la consegna dell''ordine e'' l''indirizzo del soggetto, la fatturazione quella del ruolo');

SELECT * FROM finish();
ROLLBACK;
