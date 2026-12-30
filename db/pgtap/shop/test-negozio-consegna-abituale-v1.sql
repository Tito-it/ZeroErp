-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la consegna abituale di una fornitura, nel negozio dell'area clienti:
--   da dove viene, come il cliente la sceglie, e il carrello che nasce con lei.
-- Oggetti: shop.consegne_abituali; shop.fn_forniture,
--   shop.fn_consegna_abituale_scegli; shop.fn_indirizzi_consegna (i candidati,
--   da shop.fn_indirizzi_consegna_candidati); shop.fn_carrello_metti (il
--   carrello che nasce, da shop.fn_carrello_aperto_blocca).
-- ChangeSet: 00_schema/shop/20261230-09; 20_code/shop/20261230-10.
-- Brief: brief-negozio-area-clienti §9 (R-11), §16.
--
-- Gira come l'applicazione (runner di default). Due negozi costruiti da
-- dbops.fn_pgtap_crea_mondo_negozio: il cliente nasce con la fatturazione sul
-- ruolo e la sede legale sul soggetto, senza un indirizzo di consegna.
--   A  riceve una consegna sul SOGGETTO: e' il caso di chi ha la fatturazione
--      sul ruolo e la consegna sul soggetto;
--   B  riceve anche lui una consegna sul soggetto, e sceglie l'abituale prima
--      del carrello.
-- ⭐ Il ruolo cliente non ammette un indirizzo di consegna suo: e' configurazione
--   dell'installazione, e il test non la tocca.
-- ⭐ Gli indirizzi nuovi sono copie di quelli del builder con un altro tipo e
--   un altro testo: la forma dell'indirizzo non e' il caso del test.
-- ⭐ La tabella si legge dal contesto dell'operatore: il cliente la riceve solo
--   dalle sue funzioni. Che l'applicazione non la scriva lo prova
--   test-negozio-postura-v1.
-- ⭐ I casi 20 e 21 provano la policy: da proprietario la row level security
--   non si applica, e li' leggono tutte le righe.
--
-- Elenco test (plan 21):
--   Da dove viene
--    1) senza un indirizzo di consegna vale il ripiego: la fatturazione del ruolo
--    2) la lettura delle forniture: consegna e fatturazione, non scelta, modificabile
--    3) la consegna sul soggetto entra fra i candidati anche se il ruolo ha
--       indirizzi suoi; gli altri indirizzi del soggetto no
--    4) e diventa la consegna abituale
--    5) il carrello nasce con quella consegna, gia' confermabile
--   La scelta
--    6) il cliente sceglie un altro indirizzo: il verbo rende la fornitura riletta
--    7) e la lettura lo dice scelto
--    8) il carrello gia' aperto tiene la sua consegna
--    9) la scelta e' una riga sola, col suo indirizzo
--   10) sceglie di nuovo: la riga resta una, e cambia chiave
--   11) un indirizzo che non e' fra i candidati: E_SHOP_INDIRIZZO_NON_AMMESSO
--   12) il cliente di un altro: E_CLIENTE_NON_TROVATO
--   13) un operatore: E_CLIENTE_NON_TROVATO, e non legge forniture
--   14) l'indirizzo scelto viene cancellato: la scelta cade con lui
--   15) e la consegna abituale torna quella dell'anagrafica
--   Il carrello che nasce dopo la scelta
--   16) nasce con l'indirizzo scelto, non con quello che l'anagrafica risolve
--   A negozio chiuso
--   17) la fornitura si legge ancora, e la consegna non e' modificabile
--   18) il verbo si ferma: E_SHOP_NEGOZIO_CHIUSO
--   19) l'anagrafica non e' cambiata: nessun indirizzo e' nato o ha cambiato tipo
--   Chi legge la tabella
--   20) l'operatore di un'altra azienda non vede la scelta
--   21) il cliente dalla tabella non legge niente, nemmeno la sua
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_b AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio consegna B');
CREATE TEMP TABLE t_a AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio consegna A');
GRANT SELECT ON t_a, t_b TO PUBLIC;

CREATE TEMP TABLE t_tipo AS
SELECT t.codice_interno AS codice, t.id FROM config.tipi_indirizzi t WHERE t.codice_interno IN ('CON', 'FATT', 'SEDELEG');
GRANT SELECT ON t_tipo TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.tipo(p_codice text) RETURNS integer
LANGUAGE sql AS $$ SELECT id FROM t_tipo WHERE codice = p_codice $$;

-- Il contesto dell'operatore di un negozio, e la veste del suo cliente.
CREATE OR REPLACE FUNCTION pg_temp.operatore(p_auth_user_id integer) RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(p_auth_user_id); END $$;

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

-- I candidati di un cliente: 'origine:tipo:risolta', in ordine.
CREATE OR REPLACE FUNCTION pg_temp.candidati(p_cliente_id bigint) RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(format('%s:%s', i.origine, i.tipo_codice), ',' ORDER BY i.origine, i.tipo_codice)
      FROM shop.fn_indirizzi_consegna(p_cliente_id) i
$$;

-- La fornitura di un cliente, come la legge la veste.
CREATE OR REPLACE FUNCTION pg_temp.fornitura(p_cliente_id bigint)
RETURNS TABLE(origine text, indirizzo_id bigint, indirizzo text, scelta boolean, modificabile boolean, fatturazione text)
LANGUAGE sql AS $$
    SELECT f.consegna_origine, f.consegna_indirizzo_id, f.consegna_indirizzo, f.consegna_scelta,
           f.consegna_modificabile, f.fatturazione_indirizzo
      FROM shop.fn_forniture() f
     WHERE f.cliente_id = p_cliente_id
$$;

-- Gli indirizzi di ruolo e soggetto dei due clienti, per il caso 19: tabella, id e tipo.
CREATE OR REPLACE FUNCTION pg_temp.anagrafica() RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(x.riga, ',' ORDER BY x.riga)
      FROM (SELECT format('R%s:%s', i.id, i.tipo_indirizzo_id) AS riga
              FROM anagrafiche.indirizzi i
             WHERE i.soggetto_ruolo_id IN ((SELECT cliente_soggetto_ruolo_id FROM t_a), (SELECT cliente_soggetto_ruolo_id FROM t_b))
            UNION ALL
            SELECT format('S%s:%s', i.id, i.tipo_indirizzo_id)
              FROM anagrafiche.indirizzi_soggetti i
             WHERE i.soggetto_id IN ((SELECT cliente_soggetto_id FROM t_a), (SELECT cliente_soggetto_id FROM t_b))) x
$$;

-- Gli indirizzi che i casi nominano: K = quale, id.
-- ⛔ Ognuno si legge dal contesto dell'operatore della sua azienda: quello
--   dell'altra non lo vede.
CREATE TEMP TABLE t_ind (k text PRIMARY KEY, id bigint);
GRANT SELECT ON t_ind TO PUBLIC;
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_b;
INSERT INTO t_ind
SELECT 'B_FATT', i.id FROM anagrafiche.indirizzi i, t_b m
 WHERE i.soggetto_ruolo_id = m.cliente_soggetto_ruolo_id AND i.tipo_indirizzo_id = pg_temp.tipo('FATT');
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
INSERT INTO t_ind
SELECT 'A_FATT', i.id FROM anagrafiche.indirizzi i, t_a m
 WHERE i.soggetto_ruolo_id = m.cliente_soggetto_ruolo_id AND i.tipo_indirizzo_id = pg_temp.tipo('FATT');
INSERT INTO t_ind
SELECT 'A_SEDELEG', i.id FROM anagrafiche.indirizzi_soggetti i, t_a m
 WHERE i.soggetto_id = m.cliente_soggetto_id AND i.tipo_indirizzo_id = pg_temp.tipo('SEDELEG');

DO $fx$ BEGIN
    IF (SELECT count(*) FROM t_ind) <> 3 THEN
        RAISE EXCEPTION 'fixture: il cliente del builder non ha la fatturazione sul ruolo e la sede legale sul soggetto';
    END IF;
END $fx$;

CREATE OR REPLACE FUNCTION pg_temp.ind(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT id FROM t_ind WHERE k = p_k $$;

-- ============================================================
-- Da dove viene
-- ============================================================
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_a;

SELECT is(pg_temp.candidati((SELECT cliente_id FROM t_a)), 'RUOLO:FATT',
          '1) senza un indirizzo di consegna il solo candidato e'' la fatturazione del ruolo');

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s', f.origine, f.indirizzo_id = pg_temp.ind('A_FATT'), f.scelta, f.modificabile,
                   f.fatturazione = f.indirizzo AND f.indirizzo IS NOT NULL)
       FROM t_a m, LATERAL pg_temp.fornitura(m.cliente_id) f),
    'RUOLO|t|f|t|t',
    '2) la fornitura: la consegna abituale e'' il ripiego sulla fatturazione, non scelta, modificabile');

-- La consegna sul soggetto: una copia della sede legale, col tipo CON.
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
INSERT INTO anagrafiche.indirizzi_soggetti (soggetto_id, tipo_indirizzo_id, indirizzo_libero,
                                            stato_id, comune_id, codice_postale_id, locality, postal_code)
SELECT i.soggetto_id, pg_temp.tipo('CON'), 'Via pgTAP consegna soggetto 9',
       i.stato_id, i.comune_id, i.codice_postale_id, i.locality, i.postal_code
  FROM anagrafiche.indirizzi_soggetti i
 WHERE i.id = pg_temp.ind('A_SEDELEG');
INSERT INTO t_ind
SELECT 'A_CON_S', i.id FROM anagrafiche.indirizzi_soggetti i, t_a m
 WHERE i.soggetto_id = m.cliente_soggetto_id AND i.tipo_indirizzo_id = pg_temp.tipo('CON');
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_a;

SELECT is(pg_temp.candidati((SELECT cliente_id FROM t_a)), 'RUOLO:FATT,SOGGETTO:CON',
          '3) la consegna sul soggetto e'' fra i candidati anche col ruolo che ha indirizzi suoi; la sede legale no');

SELECT is(
    (SELECT format('%s|%s|%s', f.origine, f.indirizzo_id = pg_temp.ind('A_CON_S'), f.scelta)
       FROM t_a m, LATERAL pg_temp.fornitura(m.cliente_id) f),
    'SOGGETTO|t|f',
    '4) e diventa la consegna abituale: viene dall''anagrafica, non da una scelta');

SELECT is(
    (SELECT format('%s|%s|%s', k->'consegna'->>'origine', (k->'consegna'->>'indirizzo_id')::bigint = pg_temp.ind('A_CON_S'),
                   k->>'confermabile')
       FROM (SELECT shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1) AS k FROM t_a m) x),
    'SOGGETTO|t|true',
    '5) il carrello nasce con la consegna abituale, ed e'' gia'' confermabile');

-- ============================================================
-- La scelta
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s', s.cliente_id = m.cliente_id, s.consegna_origine,
                   s.consegna_indirizzo_id = pg_temp.ind('A_FATT'), s.consegna_scelta)
       FROM t_a m, LATERAL shop.fn_consegna_abituale_scegli(m.cliente_id, 'RUOLO', pg_temp.ind('A_FATT')) s),
    't|RUOLO|t|t',
    '6) il cliente sceglie la fatturazione del ruolo: il verbo rende la fornitura riletta');

SELECT is(
    (SELECT format('%s|%s|%s', f.origine, f.indirizzo_id = pg_temp.ind('A_FATT'), f.scelta)
       FROM t_a m, LATERAL pg_temp.fornitura(m.cliente_id) f),
    'RUOLO|t|t',
    '7) e la lettura delle forniture la dice scelta');

SELECT is(
    (SELECT format('%s|%s', k->'consegna'->>'origine', (k->'consegna'->>'indirizzo_id')::bigint = pg_temp.ind('A_CON_S'))
       FROM (SELECT shop.fn_carrello(m.cliente_id) AS k FROM t_a m) x),
    'SOGGETTO|t',
    '8) il carrello gia'' aperto tiene la consegna con cui e'' nato');

SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
SELECT is(
    (SELECT string_agg(format('%s|%s', a.indirizzo_id = pg_temp.ind('A_FATT'), a.indirizzo_soggetto_id IS NULL), ',')
       FROM shop.consegne_abituali a, t_a m WHERE a.cliente_id = m.cliente_id),
    't|t',
    '9) la scelta e'' una riga sola, con l''indirizzo del ruolo');

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_a;
DO $fx$ BEGIN
    PERFORM 1 FROM t_a m, LATERAL shop.fn_consegna_abituale_scegli(m.cliente_id, 'SOGGETTO', pg_temp.ind('A_CON_S')) s;
END $fx$;
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
SELECT is(
    (SELECT string_agg(format('%s|%s', a.indirizzo_id IS NULL, a.indirizzo_soggetto_id = pg_temp.ind('A_CON_S')), ',')
       FROM shop.consegne_abituali a, t_a m WHERE a.cliente_id = m.cliente_id),
    't|t',
    '10) sceglie di nuovo: la riga resta una, e nomina l''indirizzo del soggetto');

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_a;
SELECT is(pg_temp.codice(format($$SELECT * FROM shop.fn_consegna_abituale_scegli(%s, 'SOGGETTO', %s)$$,
                                (SELECT cliente_id FROM t_a), pg_temp.ind('A_SEDELEG'))),
          'E_SHOP_INDIRIZZO_NON_AMMESSO',
          '11) la sede legale non e'' fra i candidati: E_SHOP_INDIRIZZO_NON_AMMESSO');

SELECT is(pg_temp.codice(format($$SELECT * FROM shop.fn_consegna_abituale_scegli(%s, 'RUOLO', %s)$$,
                                (SELECT cliente_id FROM t_b), pg_temp.ind('B_FATT'))),
          'E_CLIENTE_NON_TROVATO',
          '12) il cliente di un altro: E_CLIENTE_NON_TROVATO');

SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
SELECT is(
    (SELECT format('%s|%s',
                   pg_temp.codice(format($$SELECT * FROM shop.fn_consegna_abituale_scegli(%s, 'RUOLO', %s)$$,
                                         m.cliente_id, pg_temp.ind('A_FATT'))),
                   (SELECT count(*) FROM shop.fn_forniture()))
       FROM t_a m),
    'E_CLIENTE_NON_TROVATO|0',
    '13) un operatore non sceglie per il cliente, e non legge forniture');

-- L'indirizzo scelto si cancella dall'anagrafica.
DELETE FROM anagrafiche.indirizzi_soggetti WHERE id = pg_temp.ind('A_CON_S');
SELECT is(
    (SELECT count(*)::integer FROM shop.consegne_abituali a, t_a m WHERE a.cliente_id = m.cliente_id),
    0,
    '14) l''indirizzo scelto viene cancellato: la scelta cade con lui');

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_a;
SELECT is(
    (SELECT format('%s|%s|%s', f.origine, f.indirizzo_id = pg_temp.ind('A_FATT'), f.scelta)
       FROM t_a m, LATERAL pg_temp.fornitura(m.cliente_id) f),
    'RUOLO|t|f',
    '15) e la consegna abituale torna quella che l''anagrafica risolve');

-- ============================================================
-- Il carrello che nasce dopo la scelta
-- B riceve una consegna sul soggetto: l'anagrafica risolve quella, il cliente
-- sceglie la fatturazione del ruolo.
-- ============================================================
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_b;
INSERT INTO anagrafiche.indirizzi_soggetti (soggetto_id, tipo_indirizzo_id, indirizzo_libero,
                                            stato_id, comune_id, codice_postale_id, locality, postal_code)
SELECT i.soggetto_id, pg_temp.tipo('CON'), 'Via pgTAP consegna soggetto 7',
       i.stato_id, i.comune_id, i.codice_postale_id, i.locality, i.postal_code
  FROM anagrafiche.indirizzi_soggetti i, t_b m
 WHERE i.soggetto_id = m.cliente_soggetto_id AND i.tipo_indirizzo_id = pg_temp.tipo('SEDELEG');
INSERT INTO t_ind
SELECT 'B_CON_S', i.id FROM anagrafiche.indirizzi_soggetti i, t_b m
 WHERE i.soggetto_id = m.cliente_soggetto_id AND i.tipo_indirizzo_id = pg_temp.tipo('CON');

CREATE TEMP TABLE t_prima AS SELECT pg_temp.anagrafica() AS righe;
GRANT SELECT ON t_prima TO PUBLIC;

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_b;
-- Prima della scelta l'anagrafica risolve la consegna del soggetto; poi il cliente sceglie.
CREATE TEMP TABLE t_b_prima AS
SELECT f.origine = 'SOGGETTO' AND f.indirizzo_id = pg_temp.ind('B_CON_S') AND NOT f.scelta AS risolta_dall_anagrafica
  FROM t_b m, LATERAL pg_temp.fornitura(m.cliente_id) f;
DO $fx$ BEGIN
    PERFORM 1 FROM t_b m, LATERAL shop.fn_consegna_abituale_scegli(m.cliente_id, 'RUOLO', pg_temp.ind('B_FATT')) s;
END $fx$;

SELECT is(
    (SELECT format('%s|%s|%s', (SELECT risolta_dall_anagrafica FROM t_b_prima), k->'consegna'->>'origine',
                   (k->'consegna'->>'indirizzo_id')::bigint = pg_temp.ind('B_FATT'))
       FROM (SELECT shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1) AS k FROM t_b m) x),
    't|RUOLO|t',
    '16) il carrello che nasce dopo la scelta prende l''indirizzo scelto, non quello che l''anagrafica risolve');

-- ============================================================
-- A negozio chiuso
-- ============================================================
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_b;
UPDATE anagrafiche.emittenti_fiscali_utilities
   SET aperta_negozio = false
 WHERE emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_b)
   AND utility_id = (SELECT utility_id FROM t_b);
SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_b;

SELECT is(
    (SELECT format('%s|%s|%s', f.indirizzo_id = pg_temp.ind('B_FATT'), f.scelta, f.modificabile)
       FROM t_b m, LATERAL pg_temp.fornitura(m.cliente_id) f),
    't|t|f',
    '17) a negozio chiuso la fornitura si legge ancora, con la sua consegna, e non e'' modificabile');

SELECT is(pg_temp.codice(format($$SELECT * FROM shop.fn_consegna_abituale_scegli(%s, 'RUOLO', %s)$$,
                                (SELECT cliente_id FROM t_b), pg_temp.ind('B_FATT'))),
          'E_SHOP_NEGOZIO_CHIUSO',
          '18) e il verbo si ferma: E_SHOP_NEGOZIO_CHIUSO');

SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_b;
SELECT is(pg_temp.anagrafica(), (SELECT righe FROM t_prima),
          '19) scegliere la consegna abituale non scrive l''anagrafica: stessi indirizzi, stessi tipi');

-- ============================================================
-- Chi legge la tabella (rls_consegne_abituali_via_cliente)
-- La scelta di B c'e' ancora (caso 16): la vede il suo operatore, e solo lui.
-- ============================================================
SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_a;
CREATE TEMP TABLE t_vista_da_a AS
SELECT count(*) AS righe FROM shop.consegne_abituali a, t_b m WHERE a.cliente_id = m.cliente_id;
GRANT SELECT ON t_vista_da_a TO PUBLIC;

SELECT pg_temp.operatore(operatore_auth_user_id) FROM t_b;
SELECT is(
    (SELECT format('%s|%s', (SELECT righe FROM t_vista_da_a), count(*))
       FROM shop.consegne_abituali a, t_b m WHERE a.cliente_id = m.cliente_id),
    '0|1',
    '20) l''operatore di un''altra azienda non vede la scelta; quello dell''azienda del cliente si''');

SELECT pg_temp.cliente(cliente_auth_user_id, cliente_identita_id) FROM t_b;
SELECT is(
    (SELECT count(*)::integer FROM shop.consegne_abituali),
    0,
    '21) il cliente dalla tabella non legge niente, nemmeno la sua scelta: gli arriva da shop.fn_forniture');

SELECT * FROM finish();
ROLLBACK;
