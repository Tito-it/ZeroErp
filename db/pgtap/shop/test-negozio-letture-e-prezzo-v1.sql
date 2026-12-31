-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti, dal lato di chi legge: chi compra, che
--   cosa vede, a che prezzo e con quale IVA.
-- Oggetti: shop.fn_clienti_negozio, fn_catalogo, fn_categorie, fn_articolo,
--   fn_carrello, fn_carrello_metti, fn_carrello_chiedi_prezzo,
--   fn_carrello_conferma, fn_ordini (le porte del cliente); shop.fn_vendibile_scrivi
--   e fn_categoria_scrivi (le scelte di vendita dell'operatore).
-- ChangeSet: 20_code/shop/20261229-22, -23, -24, -28, -29; 20_code/script/20261229-25
--   (il ramo della veste CLIENTE in script.trgfn_guard_emittente_scope).
-- Brief: brief-negozio-area-clienti §3.8, casi 1, 2, 3, 4, 5, 12, 19, 20, 21, 25;
--   il contratto e' al §4.5.
--
-- Gira come l'applicazione (runner di default): il cliente e' una veste dentro
-- la sessione dell'applicazione, e ogni caso passa dalle porte che l'app ha
-- davvero. Il negozio lo costruisce dbops.fn_pgtap_crea_mondo_negozio:
-- articolo S a listino a 100 (e il gemello T), Z a zero, F fuori dal listino del cliente, K kit
-- di due S coi componenti a 15; il cliente ha il listino con lo sconto del 5
-- per cento. Qui si aggiungono:
--   - un secondo cliente dello stesso soggetto e della stessa utility, su un
--     punto di fornitura vero (due contatori), con un'altra categoria e lo
--     sconto del 20 per cento;
--   - quattro clienti di altri soggetti, uno per stato: sospeso, pre-contrattuale,
--     annullato, chiuso con la chiusura futura; ognuno con la sua veste;
--   - un secondo listino dell'utility, che porta F e che nessuna categoria usa;
--   - l'articolo G, in vendita e in nessun listino;
--   - un titolo IVA sul soggetto del cliente sospeso;
--   - un secondo negozio, la cui azienda si ritira.
-- ⭐ Gli importi attesi si calcolano dall'aliquota dell'articolo letta a
--   catalogo: il test non conosce le aliquote dell'installazione.
--
-- Elenco test (plan 35):
--   Chi compra, e che cosa vede
--    1) la veste sceglie fra i suoi due clienti, e solo fra quelli
--    2) il catalogo del primo cliente: F da chiedere, K a 30, S a 95, Z a zero
--       e non ordinabile; G, in nessun listino dell'utility, non c'e'
--    3) il prezzo con l'IVA di S e' l'imponibile piu' l'aliquota dell'articolo
--    4) la scheda di G: E_SHOP_ARTICOLO_NON_TROVATO
--    5) la scheda di K dice che e' un kit, con due S
--   Due clienti, due prezzi, due carrelli (casi 1 e 4)
--    6) lo stesso articolo, per il secondo cliente, costa 80
--    7) ogni cliente ha il suo carrello, col suo totale
--    8) la scelta del cliente conta una riga per carrello
--   Il cliente di un altro (caso 3)
--    9) catalogo: E_CLIENTE_NON_TROVATO
--   10) carrello: E_CLIENTE_NON_TROVATO
--   11) mettere nel carrello: E_CLIENTE_NON_TROVATO
--   12) conferma: E_CLIENTE_NON_TROVATO
--   Lo zero e l'omaggio (caso 21)
--   13) Z a zero senza il segno: nel carrello e' NON_ORDINABILE
--   14) e il prezzo non si puo' chiedere: E_SHOP_PREZZO_NON_RICHIEDIBILE
--   15) col segno dell'omaggio Z e' ordinabile, ed e' un omaggio
--   Che cosa si mette in vendita (casi 12 e 20)
--   16) un servizio non si mette in vendita: E_SHOP_ARTICOLO_NON_MERCE
--   Il picker di «Metti in vendita» (R-16; nel file stanno dopo il 16)
--   36) propone la merce; il servizio e l'articolo ritirato restano in
--       elenco esclusi, col motivo
--   37) picker e verbo non dissentono, articolo per articolo
--   38) il motivo del servizio: reason, chiave e campo
--   39) la riga che c'e' gia' si salva anche se l'articolo e' stato ritirato dopo
--   17) la scelta generale non la scrive l'operatore di un'azienda
--   18) nemmeno la categoria generale
--   19) il super admin scrive l'una e l'altra
--   20) la scelta generale non prende la categoria di un'azienda
--   La scelta che vince (caso 5)
--   21) generale no, azienda si': K si vede
--   22) generale si', azienda no: F non si vede piu'
--   23) le categorie sono quelle della scelta dell'azienda
--   24) il catalogo filtrato per quella categoria porta il solo S
--   L'IVA del titolo (caso 2)
--   25) il cliente col titolo legge l'aliquota del titolo, quella che il
--       risolutore da' all'operatore
--   26) e il prezzo con l'IVA la porta
--   Chi compra, per stato (caso 19)
--   27) il sospeso compra
--   28) il chiuso con la chiusura futura compra
--   29) il pre-contrattuale non ha clienti fra cui scegliere
--   30) e ogni porta lo rifiuta: E_SHOP_NEGOZIO_CHIUSO
--   31) lo stesso per l'annullato
--   32) lo stesso per il cliente di un'azienda ritirata
--   33) che pero' legge ancora i suoi ordini
--   Le tabelle dei pagamenti (caso 25)
--   34) il cliente non scrive una tabella dei pagamenti sull'azienda del suo
--       conto, da nessuna delle due strade. Da se' lo ferma il permesso di
--       tabella, che l'applicazione non ha (42501), e dove quello manca il
--       guard del perimetro (E_SCOPE_EMITTENTE, da proprietario). Dal verbo
--       SECURITY DEFINER, dove il guard lo lascerebbe passare, lo ferma il
--       livello dell'area: E_PERMESSO_NEGATO
--   35) controprova del guard: l'operatore di quell'azienda lo passa. Distingue
--       solo da proprietario: come applicazione il permesso di tabella ferma
--       anche lui, e l'asserzione e' un presidio
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(39);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio letture');
CREATE TEMP TABLE t_ritirata AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio ritirata');
CREATE TEMP TABLE t_sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP-SA-negozio', true);
GRANT SELECT ON t_mondo, t_ritirata, t_sa TO PUBLIC;

-- Chi agisce: l'operatore dell'azienda, il super admin, una veste cliente.
CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.super_admin() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_sa)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente(p_auth_user_id integer, p_identita_id bigint) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', p_auth_user_id::text, false);
    PERFORM set_config('app.current_identita_id', p_identita_id::text, false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- La lettera dell'articolo della fixture (S, Z, F, K, G), per leggere un catalogo.
CREATE TEMP TABLE t_art (lettera text PRIMARY KEY, articolo_id uuid);
GRANT SELECT ON t_art TO PUBLIC;

-- Il catalogo di un cliente in una riga: 'lettera:imponibile:ordinabile:omaggio:richiedibile:motivo',
-- coi booleani come li scrive format (t, f).
CREATE OR REPLACE FUNCTION pg_temp.catalogo(p_cliente_id bigint, p_categoria_id bigint DEFAULT NULL) RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(format('%s:%s:%s:%s:%s:%s', a.lettera, coalesce(round(c.imponibile, 2)::text, '-'),
                             c.ordinabile, c.omaggio, c.richiedibile, coalesce(c.motivo_key, '-')),
                      ' ' ORDER BY a.lettera)
      FROM shop.fn_catalogo(p_cliente_id, NULL, p_categoria_id, 50, 0) c
      JOIN t_art a ON a.articolo_id = c.articolo_id
$$;

SELECT pg_temp.operatore();

-- Il secondo cliente dello stesso soggetto e della stessa utility: un punto di
-- fornitura vero (l'istanza con l'indirizzo), il suo conto, un'altra categoria.
CREATE TEMP TABLE t_secondo (cliente_id bigint, billing_account_id bigint);
GRANT SELECT ON t_secondo TO PUBLIC;
SET CONSTRAINTS ALL DEFERRED;
DO $fx$
DECLARE
    m    record;
    v_iu anagrafiche.istanze_utilities.id%TYPE;
    v_ba anagrafiche.billing_account.id%TYPE;
BEGIN
    SELECT * INTO m FROM t_mondo;
    INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, codice, indirizzo_dettaglio_id)
    VALUES (m.cliente_soggetto_id, false, 'PGTAP-NEG-' || m.cliente_id, dbops.fn_pgtap_crea_indirizzo_dettaglio())
    RETURNING id INTO v_iu;
    INSERT INTO anagrafiche.billing_account
           (istanza_utility_id, soggetto_ruolo_id, utility_id, categoria_cliente_id, valido_dal)
    VALUES (v_iu, m.cliente_soggetto_ruolo_id, m.utility_id,
            (SELECT c.id FROM anagrafiche.categorie_clienti c
              WHERE c.attivo
                AND c.id <> (SELECT ba.categoria_cliente_id FROM anagrafiche.billing_account ba
                              WHERE ba.id = m.billing_account_id)
              ORDER BY c.id LIMIT 1),
            script.fn_data_operativa() - 30)
    RETURNING id INTO v_ba;
    INSERT INTO t_secondo
    SELECT c.cliente_id, v_ba
      FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id        := m.cliente_soggetto_id,
               p_campi              := jsonb_build_object(
                   'stato_cliente_id', (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AT'),
                   'data_attivazione', script.fn_data_operativa()),
               p_billing_account_id := v_ba,
               p_istanza_utility_id := v_iu) c;
END
$fx$;
SET CONSTRAINTS ALL IMMEDIATE;

INSERT INTO anagrafiche.categorie_clienti_listini
       (categoria_cliente_id, utility_id, emittente_soggetto_ruolo_id, listino_id,
        tipo_variazione, valore_variazione, valido_dal)
SELECT ba.categoria_cliente_id, m.utility_id, m.emittente_soggetto_ruolo_id, m.listino_id,
       'PERCENTUALE', -20, script.fn_data_operativa()
  FROM t_mondo m, t_secondo s
  JOIN anagrafiche.billing_account ba ON ba.id = s.billing_account_id;

-- Un cliente per stato, ognuno di un altro soggetto. L'annullato nasce
-- pre-contrattuale e si annulla dopo; il chiuso nasce attivo e si chiude fra
-- dieci giorni.
CREATE TEMP TABLE t_stato AS
SELECT s.stato, c.cliente_id, c.billing_account_id, c.soggetto_ruolo_id, c.soggetto_id,
       NULL::integer AS auth_user_id, NULL::bigint AS identita_id
  FROM t_mondo m,
       unnest(ARRAY['SOSPESO', 'PRE', 'ANNULLATO', 'CHIUSO']) s(stato),
       LATERAL dbops.fn_pgtap_crea_cliente(
           'negozio ' || s.stato, m.utility_id, m.emittente_soggetto_ruolo_id,
           (CASE s.stato WHEN 'SOSPESO' THEN 'SC' WHEN 'CHIUSO' THEN 'AT' ELSE 'PR' END)::varchar) c;
GRANT SELECT ON t_stato TO PUBLIC;

UPDATE anagrafiche.clienti
   SET stato_cliente_id = (SELECT id FROM config.stati_cliente WHERE codice_interno = 'AN')
 WHERE id = (SELECT cliente_id FROM t_stato WHERE stato = 'ANNULLATO');

UPDATE anagrafiche.clienti
   SET stato_cliente_id = (SELECT id FROM config.stati_cliente WHERE codice_interno = 'CH'),
       data_chiusura = script.fn_data_operativa() + 10
 WHERE id = (SELECT cliente_id FROM t_stato WHERE stato = 'CHIUSO');

UPDATE t_stato s
   SET auth_user_id = x.auth_user_id, identita_id = x.identita_id
  FROM (SELECT s2.stato, v.auth_user_id, v.identita_id
          FROM t_stato s2, dbops.fn_pgtap_crea_veste_cliente_con_utente(s2.soggetto_ruolo_id) v) x
 WHERE x.stato = s.stato;

-- Un secondo listino dell'utility, attivo, che porta F: nessuna categoria lo usa.
CREATE TEMP TABLE t_listino_b AS
SELECT l.* FROM t_mondo m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-b', script.fn_data_operativa(), NULL, true) l;
SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           (SELECT listino_versione_id FROM t_listino_b), ARRAY[(SELECT articolo_f_id FROM t_mondo)], 50);
SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass,
                                    (SELECT listino_versione_id FROM t_listino_b), 'ATTIVA');

-- G: in vendita, in nessun listino. Un servizio, per il rifiuto.
INSERT INTO t_art
SELECT x.lettera, x.articolo_id
  FROM t_mondo m,
       LATERAL (VALUES ('S', m.articolo_s_id), ('Z', m.articolo_z_id),
                       ('F', m.articolo_f_id), ('K', m.articolo_k_id)) x(lettera, articolo_id);
INSERT INTO t_art SELECT 'G', dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_G_' || m.cliente_id)::varchar) FROM t_mondo m;
INSERT INTO t_art
SELECT 'SERVIZIO',
       dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_SRV_' || m.cliente_id)::varchar, false,
           p_natura_vendita_id => (SELECT nv.id FROM config.nature_vendita nv
                                    WHERE NOT script.fn_natura_e_merce(nv.id) ORDER BY nv.id LIMIT 1))
  FROM t_mondo m;
SELECT shop.fn_vendibile_scrivi(a.articolo_id, m.emittente_soggetto_ruolo_id, true)
  FROM t_mondo m, t_art a WHERE a.lettera = 'G';

-- Il titolo IVA del cliente sospeso: un'aliquota diversa da quella dell'articolo.
CREATE TEMP TABLE t_iva AS
SELECT (SELECT i.aliquota_iva FROM config.iva i JOIN catalogo.articoli a ON a.iva_id = i.id
         WHERE a.id = m.articolo_s_id) AS aliquota_articolo,
       t.id AS iva_titolo_id, t.aliquota_iva AS aliquota_titolo
  FROM t_mondo m,
       LATERAL (SELECT i.id, i.aliquota_iva FROM config.iva i
                 WHERE i.aliquota_iva > 0
                   AND i.aliquota_iva <> (SELECT i2.aliquota_iva FROM config.iva i2
                                            JOIN catalogo.articoli a ON a.iva_id = i2.id
                                           WHERE a.id = m.articolo_s_id)
                 ORDER BY i.id LIMIT 1) t;
GRANT SELECT ON t_iva TO PUBLIC;

-- La natura del titolare deve ammettere il tipo di titolo (la matrice e' di
-- catalogo: si apre la voce che serve).
INSERT INTO config.tipi_titolo_iva_tipi_soggetto_dettaglio (tipo_titolo_iva_id, tipo_soggetto_dettaglio_id, attivo)
SELECT tt.id, s.tipo_soggetto_dettaglio_id, true
  FROM t_stato f
  JOIN anagrafiche.soggetti s ON s.id = f.soggetto_id
 CROSS JOIN config.tipi_titolo_iva tt
 WHERE f.stato = 'SOSPESO' AND tt.codice_interno = 'USO_INDUSTRIALE'
ON CONFLICT (tipo_titolo_iva_id, tipo_soggetto_dettaglio_id) DO UPDATE SET attivo = true;

INSERT INTO anagrafiche.soggetti_titoli_iva
       (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id, ambito, valido_dal, meta)
SELECT f.soggetto_id, m.emittente_fiscale_id,
       (SELECT id FROM config.tipi_titolo_iva WHERE codice_interno = 'USO_INDUSTRIALE'),
       i.iva_titolo_id, 'TUTTO', script.fn_data_operativa() - 1,
       jsonb_build_object('test_scope', 'pgtap_negozio')
  FROM t_stato f, t_mondo m, t_iva i
 WHERE f.stato = 'SOSPESO';

-- L'aliquota che il risolutore da' all'operatore per quel cliente.
CREATE TEMP TABLE t_iva_operatore AS
SELECT r.origine, r.aliquota
  FROM t_mondo m, t_stato s,
       LATERAL vendite.fn_resolve_iva_riga(m.articolo_s_id, script.fn_data_operativa(), NULL,
                                           s.billing_account_id, m.utility_id, s.soggetto_id,
                                           m.emittente_fiscale_id) r
 WHERE s.stato = 'SOSPESO';
GRANT SELECT ON t_iva_operatore TO PUBLIC;

-- ============================================================
-- Chi compra, e che cosa vede
-- ============================================================
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_mondo;

SELECT is(
    (SELECT string_agg(CASE WHEN n.cliente_id = m.cliente_id THEN 'primo' ELSE 'secondo' END, ' '
                       ORDER BY n.cliente_id = m.cliente_id DESC)
       FROM shop.fn_clienti_negozio() n, t_mondo m),
    'primo secondo',
    '1) la veste sceglie fra i suoi due clienti, e solo fra quelli');

SELECT is(pg_temp.catalogo((SELECT cliente_id FROM t_mondo)),
          'F:-:f:f:t:senza_prezzo K:30.00:t:f:f:- S:95.00:t:f:f:- Z:0.00:f:f:f:zero_non_omaggio',
          '2) il catalogo: F da chiedere, K a 30, S a 95, Z a zero e non ordinabile; G non c''e''');

SELECT is(
    (SELECT format('%s|%s', c.aliquota, c.prezzo_con_iva)
       FROM t_mondo m, shop.fn_catalogo(m.cliente_id, NULL, NULL, 50, 0) c
      WHERE c.articolo_id = m.articolo_s_id),
    (SELECT format('%s|%s', i.aliquota_articolo, round(95 * (1 + i.aliquota_articolo / 100), 2)) FROM t_iva i),
    '3) il prezzo con l''IVA di S e'' l''imponibile piu'' l''aliquota dell''articolo');

SELECT is(pg_temp.codice(format('SELECT shop.fn_articolo(%s, %L)',
                                (SELECT cliente_id FROM t_mondo), (SELECT articolo_id FROM t_art WHERE lettera = 'G'))),
          'E_SHOP_ARTICOLO_NON_TROVATO',
          '4) la scheda di un articolo in nessun listino dell''utility: E_SHOP_ARTICOLO_NON_TROVATO');

SELECT is(
    (SELECT format('%s|%s|%s', j->>'e_kit', jsonb_array_length(j->'componenti'),
                   round((j->'componenti'->0->>'quantita')::numeric, 2))
       FROM (SELECT shop.fn_articolo(m.cliente_id, m.articolo_k_id) AS j FROM t_mondo m) x),
    'true|1|2.00',
    '5) la scheda di K dice che e'' un kit, con due S');

-- ============================================================
-- Due clienti, due prezzi, due carrelli
-- ============================================================
SELECT is(pg_temp.catalogo((SELECT cliente_id FROM t_secondo)),
          'F:-:f:f:t:senza_prezzo K:30.00:t:f:f:- S:80.00:t:f:f:- Z:0.00:f:f:f:zero_non_omaggio',
          '6) lo stesso articolo, per il secondo cliente della stessa persona, costa 80');

CREATE TEMP TABLE t_carrelli AS
SELECT 'primo' AS chi, shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1) AS j FROM t_mondo m
UNION ALL
SELECT 'secondo', shop.fn_carrello_metti(s.cliente_id, m.articolo_s_id, NULL, 1) FROM t_mondo m, t_secondo s;

SELECT is(
    (SELECT format('%s|%s|%s',
                   count(DISTINCT c.j->>'carrello_id'),
                   max((c.j->>'totale_con_iva')::numeric) FILTER (WHERE c.chi = 'primo'),
                   max((c.j->>'totale_con_iva')::numeric) FILTER (WHERE c.chi = 'secondo'))
       FROM t_carrelli c),
    (SELECT format('2|%s|%s', round(95 * (1 + i.aliquota_articolo / 100), 2),
                              round(80 * (1 + i.aliquota_articolo / 100), 2)) FROM t_iva i),
    '7) ogni cliente ha il suo carrello, col suo totale');

SELECT is(
    (SELECT string_agg(n.righe_carrello::text, ',' ORDER BY n.cliente_id)
       FROM shop.fn_clienti_negozio() n
      WHERE n.cliente_id IN ((SELECT cliente_id FROM t_mondo), (SELECT cliente_id FROM t_secondo))),
    '1,1',
    '8) la scelta del cliente conta una riga per carrello');

-- ============================================================
-- Il cliente di un altro
-- ============================================================
SELECT is(pg_temp.codice(format('SELECT * FROM shop.fn_catalogo(%s, NULL, NULL, 50, 0)',
                                (SELECT cliente_id FROM t_stato WHERE stato = 'SOSPESO'))),
          'E_CLIENTE_NON_TROVATO', '9) il catalogo per il cliente di un altro: E_CLIENTE_NON_TROVATO');
SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello(%s)',
                                (SELECT cliente_id FROM t_stato WHERE stato = 'SOSPESO'))),
          'E_CLIENTE_NON_TROVATO', '10) il carrello del cliente di un altro: E_CLIENTE_NON_TROVATO');
SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 1)',
                                (SELECT cliente_id FROM t_stato WHERE stato = 'SOSPESO'),
                                (SELECT articolo_s_id FROM t_mondo))),
          'E_CLIENTE_NON_TROVATO', '11) mettere nel carrello del cliente di un altro: E_CLIENTE_NON_TROVATO');
SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, 1, 0)',
                                (SELECT cliente_id FROM t_stato WHERE stato = 'SOSPESO'),
                                (SELECT (j->>'carrello_id')::bigint FROM t_carrelli WHERE chi = 'primo'))),
          'E_CLIENTE_NON_TROVATO', '12) confermare per il cliente di un altro: E_CLIENTE_NON_TROVATO');

-- ============================================================
-- Lo zero e l'omaggio
-- ============================================================
CREATE TEMP TABLE t_zero AS
SELECT r.riga FROM t_mondo m,
       LATERAL jsonb_array_elements(shop.fn_carrello_metti(m.cliente_id, m.articolo_z_id, NULL, 1)->'righe') r(riga)
 WHERE (r.riga->>'articolo_id')::uuid = m.articolo_z_id;

SELECT is((SELECT format('%s|%s', riga->>'stato', riga->>'motivo_key') FROM t_zero),
          'NON_ORDINABILE|zero_non_omaggio',
          '13) Z a zero senza il segno dell''omaggio: nel carrello e'' NON_ORDINABILE');

SELECT is(pg_temp.codice(format('SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)',
                                (SELECT cliente_id FROM t_mondo), (SELECT (riga->>'riga_id')::bigint FROM t_zero))),
          'E_SHOP_PREZZO_NON_RICHIEDIBILE',
          '14) e il prezzo non si puo'' chiedere: E_SHOP_PREZZO_NON_RICHIEDIBILE');

SELECT pg_temp.operatore();
SELECT shop.fn_vendibile_scrivi(m.articolo_z_id, m.emittente_soggetto_ruolo_id, true, true) FROM t_mondo m;
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_mondo;

SELECT is(
    (SELECT format('%s|%s|%s', r.riga->>'stato', r.riga->>'ordinabile', r.riga->>'omaggio')
       FROM t_mondo m, LATERAL jsonb_array_elements(shop.fn_carrello(m.cliente_id)->'righe') r(riga)
      WHERE (r.riga->>'articolo_id')::uuid = m.articolo_z_id),
    'PRONTA|true|true',
    '15) col segno dell''omaggio Z e'' ordinabile, ed e'' un omaggio');

-- ============================================================
-- Che cosa si mette in vendita
-- ============================================================
SELECT pg_temp.operatore();

SELECT is(pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, %s, true)',
                                (SELECT articolo_id FROM t_art WHERE lettera = 'SERVIZIO'),
                                (SELECT emittente_soggetto_ruolo_id FROM t_mondo))),
          'E_SHOP_ARTICOLO_NON_MERCE', '16) un servizio non si mette in vendita: E_SHOP_ARTICOLO_NON_MERCE');

-- ------------------------------------------------------------
-- Il picker di «Metti in vendita» e il verbo leggono la stessa check
-- ------------------------------------------------------------
-- RITIRATO: merce ritirata oggi, mai messa in vendita. VECCHIO: merce messa in
-- vendita e ritirata dopo. Stanno in una tabella loro, fuori da t_art: i
-- cataloghi letti piu' sotto non li contano.
CREATE TEMP TABLE t_vet (lettera text PRIMARY KEY, articolo_id uuid);
GRANT SELECT ON t_vet TO PUBLIC;
INSERT INTO t_vet SELECT 'RITIRATO', dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_RIT_' || m.cliente_id)::varchar) FROM t_mondo m;
INSERT INTO t_vet SELECT 'VECCHIO', dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_VEC_' || m.cliente_id)::varchar) FROM t_mondo m;
INSERT INTO t_vet SELECT a.lettera, a.articolo_id FROM t_art a WHERE a.lettera IN ('G', 'SERVIZIO');
DO $fx$
BEGIN
    PERFORM shop.fn_vendibile_scrivi(v.articolo_id, m.emittente_soggetto_ruolo_id, true)
       FROM t_mondo m, t_vet v WHERE v.lettera = 'VECCHIO';
    UPDATE catalogo.articoli SET obsoleto_dal = script.fn_data_operativa()
     WHERE id IN (SELECT v.articolo_id FROM t_vet v WHERE v.lettera IN ('RITIRATO', 'VECCHIO'));
    IF (SELECT count(*) FROM t_vet) <> 4 THEN
        RAISE EXCEPTION 'fixture: i quattro articoli della vetrina non sono nati';
    END IF;
END $fx$;

-- La ricerca 'PGTAP_NEG_' trova i quattro (e solo loro fra quelli di t_vet): G e'
-- merce, il servizio no, gli altri due sono ritirati.
SELECT is(
    (SELECT string_agg(v.lettera || ':' || coalesce(f.motivo->>'codice', 'ok'), ' ' ORDER BY v.lettera)
       FROM catalogo.fn_articoli_ammessi('ARTICOLO_VENDIBILE', NULL, 'PGTAP_NEG_', NULL) f
       JOIN t_vet v ON v.articolo_id = f.articolo_id),
    'G:ok RITIRATO:E_ARTICOLO_OBSOLETO SERVIZIO:E_SHOP_ARTICOLO_NON_MERCE VECCHIO:E_ARTICOLO_OBSOLETO',
    '36) il picker propone la merce; servizio e ritirati restano in elenco esclusi, col motivo');

-- Il verbo su una riga NUOVA (G ha gia' la sua, e passa comunque): il codice
-- che solleva e' il motivo del picker. Si contano le righe confrontate: un
-- confronto su zero righe sarebbe verde per sottrazione.
SELECT is(
    (SELECT format('%s|%s', count(*), count(*) FILTER (WHERE x.picker = x.verbo))
       FROM (SELECT coalesce(f.motivo->>'codice', 'ok') AS picker,
                    pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, %s, true)',
                                          v.articolo_id, m.emittente_soggetto_ruolo_id)) AS verbo
               FROM t_mondo m,
                    catalogo.fn_articoli_ammessi('ARTICOLO_VENDIBILE', NULL, 'PGTAP_NEG_', NULL) f
               JOIN t_vet v ON v.articolo_id = f.articolo_id
              WHERE v.lettera IN ('G', 'RITIRATO', 'SERVIZIO')) x),
    '3|3',
    '37) picker e verbo non dissentono, articolo per articolo');

SELECT is(
    (SELECT format('%s|%s|%s', x.m->>'reason', x.m->>'reason_key', x.m->'dettaglio'->>'campo')
       FROM (SELECT script.fn_check_articolo_riga('ARTICOLO_VENDIBILE', NULL, v.articolo_id) -> 0 AS m
               FROM t_vet v WHERE v.lettera = 'SERVIZIO') x),
    'NATURA_NON_MERCE|shop.vetrina.articolo_reason.natura_non_merce|articolo_id',
    '38) il motivo del servizio: reason, chiave e campo');

SELECT is(pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, %s, true)',
                                (SELECT articolo_id FROM t_vet WHERE lettera = 'VECCHIO'),
                                (SELECT emittente_soggetto_ruolo_id FROM t_mondo))),
          'ok', '39) la riga che c''e'' gia'' si salva anche se l''articolo e'' stato ritirato dopo');

SELECT is(pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, NULL, false)',
                                (SELECT articolo_k_id FROM t_mondo))),
          'E_MODIFICA_RISERVATA_AMMINISTRATORE',
          '17) la scelta generale non la scrive l''operatore di un''azienda');

SELECT is(pg_temp.codice($$SELECT shop.fn_categoria_scrivi(NULL, NULL, 'pgtap-gen', 'Generale pgTAP')$$),
          'E_MODIFICA_RISERVATA_AMMINISTRATORE',
          '18) nemmeno la categoria generale');

SELECT shop.fn_categoria_scrivi(NULL, m.emittente_soggetto_ruolo_id, 'pgtap-az', 'Azienda pgTAP') FROM t_mondo m;
CREATE TEMP TABLE t_cat AS SELECT 'azienda' AS quale, id FROM shop.categorie WHERE lower(codice) = 'pgtap-az';
GRANT SELECT ON t_cat TO PUBLIC;

SELECT pg_temp.super_admin();

SELECT is(
    pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, NULL, false)', (SELECT articolo_k_id FROM t_mondo)))
    || '|' || pg_temp.codice($$SELECT shop.fn_categoria_scrivi(NULL, NULL, 'pgtap-gen', 'Generale pgTAP')$$),
    'ok|ok', '19) il super admin scrive la scelta generale e la categoria generale');

INSERT INTO t_cat SELECT 'generale', id FROM shop.categorie WHERE lower(codice) = 'pgtap-gen';

SELECT is(pg_temp.codice(format('SELECT shop.fn_vendibile_scrivi(%L, NULL, true, false, ARRAY[%s]::bigint[])',
                                (SELECT articolo_s_id FROM t_mondo), (SELECT id FROM t_cat WHERE quale = 'azienda'))),
          'E_SHOP_CATEGORIA_ALTRA_AZIENDA', '20) la scelta generale non prende la categoria di un''azienda');

-- S: scelta generale con la categoria generale, scelta dell'azienda con la sua.
-- F: generale si', azienda no.
SELECT shop.fn_vendibile_scrivi(m.articolo_s_id, NULL, true, false, ARRAY[(SELECT id FROM t_cat WHERE quale = 'generale')])
  FROM t_mondo m;
SELECT shop.fn_vendibile_scrivi(m.articolo_f_id, NULL, true) FROM t_mondo m;
SELECT pg_temp.operatore();
SELECT shop.fn_vendibile_scrivi(m.articolo_s_id, m.emittente_soggetto_ruolo_id, true, false,
                                ARRAY[(SELECT id FROM t_cat WHERE quale = 'azienda')])
  FROM t_mondo m;
SELECT shop.fn_vendibile_scrivi(m.articolo_f_id, m.emittente_soggetto_ruolo_id, false) FROM t_mondo m;

-- ============================================================
-- La scelta che vince
-- ============================================================
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_mondo;

SELECT ok(pg_temp.catalogo((SELECT cliente_id FROM t_mondo)) LIKE '%K:30.00:t:%',
          '21) generale no, azienda si'': K si vede');

SELECT ok(pg_temp.catalogo((SELECT cliente_id FROM t_mondo)) NOT LIKE '%F:%',
          '22) generale si'', azienda no: F non si vede piu''');

SELECT is(
    (SELECT string_agg(lower(c.codice), ',' ORDER BY c.codice)
       FROM t_mondo m, shop.fn_categorie(m.cliente_id) c
      WHERE c.categoria_id IN (SELECT id FROM t_cat)),
    'pgtap-az',
    '23) le categorie sono quelle della scelta dell''azienda, non della generale');

SELECT is(pg_temp.catalogo((SELECT cliente_id FROM t_mondo), (SELECT id FROM t_cat WHERE quale = 'azienda')),
          'S:95.00:t:f:f:-',
          '24) il catalogo filtrato per quella categoria porta il solo S');

-- ============================================================
-- L'IVA del titolo
-- ============================================================
SELECT pg_temp.cliente(auth_user_id, identita_id) FROM t_stato WHERE stato = 'SOSPESO';

SELECT is(
    (SELECT format('TITOLO|%s', c.aliquota)
       FROM t_stato s, t_mondo m, shop.fn_catalogo(s.cliente_id, NULL, NULL, 50, 0) c
      WHERE s.stato = 'SOSPESO' AND c.articolo_id = m.articolo_s_id),
    (SELECT format('%s|%s', o.origine, o.aliquota) FROM t_iva_operatore o),
    '25) il cliente col titolo legge l''aliquota del titolo, quella che il risolutore da'' all''operatore');

SELECT is(
    (SELECT c.prezzo_con_iva
       FROM t_stato s, t_mondo m, shop.fn_catalogo(s.cliente_id, NULL, NULL, 50, 0) c
      WHERE s.stato = 'SOSPESO' AND c.articolo_id = m.articolo_s_id),
    (SELECT round(95 * (1 + i.aliquota_titolo / 100), 2) FROM t_iva i),
    '26) e il prezzo con l''IVA la porta');

-- ============================================================
-- Chi compra, per stato
-- ============================================================
SELECT is(
    (SELECT count(*)::text FROM shop.fn_clienti_negozio())
    || '|' || pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 1)',
                                    (SELECT cliente_id FROM t_stato WHERE stato = 'SOSPESO'),
                                    (SELECT articolo_s_id FROM t_mondo))),
    '1|ok', '27) il sospeso compra');

SELECT pg_temp.cliente(auth_user_id, identita_id) FROM t_stato WHERE stato = 'CHIUSO';
SELECT is(
    (SELECT count(*)::text FROM shop.fn_clienti_negozio())
    || '|' || pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 1)',
                                    (SELECT cliente_id FROM t_stato WHERE stato = 'CHIUSO'),
                                    (SELECT articolo_s_id FROM t_mondo))),
    '1|ok', '28) il chiuso con la chiusura futura compra');

SELECT pg_temp.cliente(auth_user_id, identita_id) FROM t_stato WHERE stato = 'PRE';
SELECT is((SELECT count(*) FROM shop.fn_clienti_negozio()), 0::bigint,
          '29) il pre-contrattuale non ha clienti fra cui scegliere');

-- Le tre porte di un cliente: catalogo, carrello, mettere nel carrello.
CREATE OR REPLACE FUNCTION pg_temp.porte(p_cliente_id bigint) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT * FROM shop.fn_catalogo(%s, NULL, NULL, 50, 0)', p_cliente_id))
           || '|' || pg_temp.codice(format('SELECT shop.fn_carrello(%s)', p_cliente_id))
           || '|' || pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 1)',
                                           p_cliente_id, (SELECT articolo_s_id FROM t_mondo)))
$$;

SELECT is(pg_temp.porte((SELECT cliente_id FROM t_stato WHERE stato = 'PRE')),
          'E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO',
          '30) e ogni porta lo rifiuta: E_SHOP_NEGOZIO_CHIUSO');

SELECT pg_temp.cliente(auth_user_id, identita_id) FROM t_stato WHERE stato = 'ANNULLATO';
SELECT is(
    (SELECT count(*)::text FROM shop.fn_clienti_negozio())
    || '|' || pg_temp.porte((SELECT cliente_id FROM t_stato WHERE stato = 'ANNULLATO')),
    '0|E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO',
    '31) lo stesso per l''annullato');

-- L'azienda del secondo negozio si ritira oggi.
SELECT script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_ritirata));
UPDATE anagrafiche.emittenti_fiscali
   SET obsoleto_dal = script.fn_data_operativa()
 WHERE id = (SELECT emittente_fiscale_id FROM t_ritirata);

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_ritirata;
SELECT is(
    (SELECT count(*)::text FROM shop.fn_clienti_negozio())
    || '|' || pg_temp.porte((SELECT cliente_id FROM t_ritirata)),
    '0|E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO|E_SHOP_NEGOZIO_CHIUSO',
    '32) lo stesso per il cliente di un''azienda ritirata');

SELECT is(pg_temp.codice('SELECT * FROM shop.fn_ordini(10, 0)'), 'ok',
          '33) che pero'' legge ancora i suoi ordini');

-- ============================================================
-- Le tabelle dei pagamenti
-- Il guard e' BEFORE: risponde prima dei vincoli della tabella, e una riga con
-- la sola azienda basta a interrogarlo.
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.scrive_pagamenti() RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('INSERT INTO pagamenti.enti_incasso (emittente_soggetto_ruolo_id) VALUES (%s)',
                                 m.emittente_soggetto_ruolo_id))
           || '|' || pg_temp.codice(format('INSERT INTO pagamenti.vendite_contabili (emittente_soggetto_ruolo_id) VALUES (%s)',
                                           m.emittente_soggetto_ruolo_id))
      FROM t_mondo m
$$;

-- Il verbo che apre una distinta e' SECURITY DEFINER: li' dentro il guard
-- lascerebbe passare il cliente sull'azienda del suo conto, e lo ferma prima il
-- livello dell'area.
CREATE OR REPLACE FUNCTION pg_temp.apre_distinta() RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT pagamenti.fn_apri_distinta(NULL, script.fn_data_operativa(), NULL, 0, NULL, %s)',
                                 m.emittente_fiscale_id))
      FROM t_mondo m
$$;

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_mondo;
SELECT is(
    pg_temp.apre_distinta() || '|'
    || (pg_temp.scrive_pagamenti() IN ('42501|42501', 'E_SCOPE_EMITTENTE|E_SCOPE_EMITTENTE'))::text,
    'E_PERMESSO_NEGATO|true',
    '34) il cliente non scrive una tabella dei pagamenti sull''azienda del suo conto: ne'' da se'', ne'' dal verbo');

SELECT pg_temp.operatore();
SELECT ok(pg_temp.scrive_pagamenti() NOT LIKE '%E_SCOPE_EMITTENTE%',
          '35) controprova: l''operatore di quell''azienda il guard lo passa');

SELECT * FROM finish();
ROLLBACK;
