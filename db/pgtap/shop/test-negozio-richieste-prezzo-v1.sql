-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il negozio dell'area clienti, la richiesta di prezzo: il cliente chiede,
--   l'operatore risponde o rifiuta, la riga resta ferma finche' serve.
-- Oggetti: shop.fn_carrello_chiedi_prezzo, fn_carrello_metti, fn_carrello_conferma
--   (il cliente); shop.fn_richiesta_prezzo_rispondi, fn_richiesta_prezzo_rifiuta,
--   fn_check_richiesta_prezzo_decidibile, shop.vw_richieste_prezzo_azioni
--   (l'operatore).
-- ChangeSet: 20_code/shop/20261229-24, -28, -29, -35.
-- Brief: brief-negozio-area-clienti §3.8, casi 11, 15, 21 (la risposta a zero),
--   22; il contratto e' al §4.5. La riga SCADUTA sta in
--   test-negozio-risposta-scaduta-v1, che gira da proprietario.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio; qui si aggiungono tre articoli senza
-- prezzo per il cliente (F, G, H: in vendita, in un listino dell'utility che la
-- categoria del cliente non usa) e un secondo negozio, di un'altra azienda, col
-- suo operatore.
-- ⭐ Il caso 7 lo decide la row level security dei clienti: da proprietario, che
--   la scavalca, sarebbe rosso.
-- ⭐ La richiesta superata (caso 22) si costruisce passando la categoria del
--   cliente a quel listino: da li' il risolutore da' un prezzo a F, G e H.
--
-- Elenco test (plan 30):
--   Il cliente chiede
--    1) una riga senza prezzo si puo' chiedere: diventa IN_ATTESA, con l'ora
--    2) chiedere due volte: E_SHOP_PREZZO_NON_RICHIEDIBILE
--    3) la riga in attesa e' ferma: un'altra quantita', E_SHOP_RIGA_FERMA
--    4) e ferma la conferma: E_SHOP_RIGA_IN_ATTESA
--   Chi risponde
--    5) senza l'azione rispondi_prezzo_negozio: E_PERMESSO_NEGATO
--    6) l'operatore di un'altra azienda, che l'azione ce l'ha, non trova la
--       riga: ne' per rispondere ne' per rifiutare (E_SHOP_RIGA_NON_TROVATA)
--    7) e non legge ne' il carrello, ne' la riga, ne' la richiesta
--    8) il prezzo a zero: E_SHOP_PREZZO_RISPOSTA_NON_VALIDO
--    9) la scadenza passata, o vuota: E_SHOP_SCADENZA_NON_VALIDA
--   10) una riga che non c'e': E_SHOP_RIGA_NON_TROVATA
--   11) il rifiuto senza il motivo: E_SHOP_MOTIVO_OBBLIGATORIO
--   12) prima della risposta la vista delle azioni non ferma ne' la risposta ne'
--       il rifiuto
--   La risposta
--   13) l'operatore risponde: l'avviso per il cliente e' da fare
--   14) rispondere due volte: E_SHOP_RICHIESTA_NON_APERTA
--   15) e la vista delle azioni dice lo stesso motivo, con la chiave del testo
--   16) il cliente legge la riga RISPOSTA, col prezzo dell'operatore e la scadenza
--   17) la riga con la risposta e' ferma: E_SHOP_RIGA_FERMA
--   Il rifiuto
--   18) l'operatore rifiuta la seconda riga: il cliente la legge RIFIUTATA, col motivo
--   19) la riga rifiutata e' ferma: E_SHOP_RIGA_FERMA
--   20) e ferma la conferma finche' c'e': E_SHOP_RIGA_RIFIUTATA
--   21) si lascia togliere
--   22) tolta quella, il carrello con la risposta e' confermabile
--   23) e l'ordine porta il prezzo dell'operatore, con l'origine MANUALE
--   La richiesta superata (caso 22)
--   24) tre righe ferme: una in attesa, una con la risposta, una rifiutata
--   25) il listino da' un prezzo: tornano tutte PRONTA
--   26) col prezzo del listino, non con quello della risposta
--   27) e si lasciano cambiare
--   28) la risposta a una riga non piu' in attesa: E_SHOP_RICHIESTA_NON_APERTA
--   29) il carrello e' confermabile
--   30) e la conferma passa
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(30);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_altra AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio altra azienda');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio richieste');
GRANT SELECT ON t_mondo, t_altra TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.operatore_altra_azienda() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_altra)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- L'operatore dell'altra azienda ha l'azione: gli manca solo l'azienda.
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_altra), 'rispondi_prezzo_negozio');
END $fx$;

SELECT pg_temp.operatore();

-- F, G, H: in vendita, in un listino dell'utility che la categoria del cliente non usa.
CREATE TEMP TABLE t_art (lettera text PRIMARY KEY, articolo_id uuid, riga_id bigint);
GRANT SELECT, UPDATE ON t_art TO PUBLIC;
INSERT INTO t_art (lettera, articolo_id) SELECT 'F', articolo_f_id FROM t_mondo;
INSERT INTO t_art (lettera, articolo_id)
SELECT x.lettera, dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_' || x.lettera || '_' || m.cliente_id)::varchar)
  FROM t_mondo m, unnest(ARRAY['G', 'H']) x(lettera);
UPDATE catalogo.articoli a
   SET iva_id = (SELECT s.iva_id FROM catalogo.articoli s WHERE s.id = (SELECT articolo_s_id FROM t_mondo))
 WHERE a.id IN (SELECT articolo_id FROM t_art WHERE lettera IN ('G', 'H'));

CREATE TEMP TABLE t_listino_b AS
SELECT l.* FROM t_mondo m, dbops.fn_pgtap_crea_listino(m.utility_id, 'negozio-b', script.fn_data_operativa(), NULL, true) l;
DO $fx$
BEGIN
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(
                (SELECT listino_versione_id FROM t_listino_b), (SELECT array_agg(articolo_id) FROM t_art), 50);
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass,
                                         (SELECT listino_versione_id FROM t_listino_b), 'ATTIVA');
    PERFORM shop.fn_vendibile_scrivi(a.articolo_id, m.emittente_soggetto_ruolo_id, true)
       FROM t_mondo m, t_art a WHERE a.lettera IN ('G', 'H');
END
$fx$;

-- Mette un articolo della fixture nel carrello (zero lo toglie).
CREATE OR REPLACE FUNCTION pg_temp.metti(p_lettera text, p_quantita numeric) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT shop.fn_carrello_metti(m.cliente_id, a.articolo_id, NULL, p_quantita)
      FROM t_mondo m, t_art a WHERE a.lettera = p_lettera
$$;

CREATE OR REPLACE FUNCTION pg_temp.carrello() RETURNS jsonb
LANGUAGE sql AS $$ SELECT shop.fn_carrello(m.cliente_id) FROM t_mondo m $$;

-- La riga di un articolo nel carrello com'e' adesso.
CREATE OR REPLACE FUNCTION pg_temp.riga(p_lettera text) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT r.riga
      FROM jsonb_array_elements(pg_temp.carrello()->'righe') r(riga), t_art a
     WHERE a.lettera = p_lettera AND (r.riga->>'articolo_id')::uuid = a.articolo_id
$$;

-- Mette la riga e ne ricorda l'id; chiede il prezzo.
CREATE OR REPLACE FUNCTION pg_temp.metti_e_chiedi(p_lettera text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM pg_temp.metti(p_lettera, 2);
    UPDATE t_art SET riga_id = (pg_temp.riga(p_lettera)->>'riga_id')::bigint WHERE lettera = p_lettera;
    PERFORM shop.fn_carrello_chiedi_prezzo((SELECT cliente_id FROM t_mondo),
                                           (SELECT riga_id FROM t_art WHERE lettera = p_lettera));
END $$;

-- Il codice di un'altra quantita' sulla riga.
CREATE OR REPLACE FUNCTION pg_temp.cambia_quantita(p_lettera text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 5)', m.cliente_id, a.articolo_id))
      FROM t_mondo m, t_art a WHERE a.lettera = p_lettera
$$;

-- La conferma del carrello com'e' adesso: il codice.
CREATE OR REPLACE FUNCTION pg_temp.conferma() RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_carrello_conferma(%s, %s, %s, %s)',
                                 m.cliente_id, k->>'carrello_id', k->>'versione', k->>'totale_con_iva'))
      FROM t_mondo m, (SELECT pg_temp.carrello() AS k) x
$$;

CREATE OR REPLACE FUNCTION pg_temp.scegli_consegna() RETURNS jsonb
LANGUAGE sql AS $$
    SELECT shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id)
      FROM t_mondo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i
     ORDER BY i.indirizzo_id
     LIMIT 1
$$;

-- Il verbo della risposta sulla riga di una lettera: il codice.
CREATE OR REPLACE FUNCTION pg_temp.rispondi(p_lettera text, p_prezzo text, p_fino text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_richiesta_prezzo_rispondi(%s, %s, %s)', a.riga_id, p_prezzo, p_fino))
      FROM t_art a WHERE a.lettera = p_lettera
$$;

CREATE OR REPLACE FUNCTION pg_temp.rifiuta(p_lettera text, p_motivo text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT shop.fn_richiesta_prezzo_rifiuta(%s, %L)', a.riga_id, p_motivo))
      FROM t_art a WHERE a.lettera = p_lettera
$$;

-- ============================================================
-- Il cliente chiede
-- ============================================================
SELECT pg_temp.cliente();
DO $fx$ BEGIN
    PERFORM pg_temp.metti('F', 2);
    UPDATE t_art SET riga_id = (pg_temp.riga('F')->>'riga_id')::bigint WHERE lettera = 'F';
END $fx$;

SELECT is(
    (SELECT format('%s|%s|%s', pg_temp.riga('F')->>'stato',
                   pg_temp.codice(format('SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)', m.cliente_id, a.riga_id)),
                   pg_temp.riga('F')->>'stato')
       FROM t_mondo m, t_art a WHERE a.lettera = 'F'),
    'SENZA_PREZZO|ok|IN_ATTESA',
    '1) una riga senza prezzo si puo'' chiedere: diventa IN_ATTESA');

SELECT is(
    (SELECT pg_temp.codice(format('SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)', m.cliente_id, a.riga_id))
       FROM t_mondo m, t_art a WHERE a.lettera = 'F'),
    'E_SHOP_PREZZO_NON_RICHIEDIBILE', '2) chiedere due volte: E_SHOP_PREZZO_NON_RICHIEDIBILE');

SELECT is(pg_temp.cambia_quantita('F'), 'E_SHOP_RIGA_FERMA',
          '3) la riga in attesa e'' ferma: un''altra quantita'', E_SHOP_RIGA_FERMA');

DO $fx$ BEGIN PERFORM pg_temp.scegli_consegna(); END $fx$;
SELECT is(pg_temp.conferma(), 'E_SHOP_RIGA_IN_ATTESA', '4) e ferma la conferma: E_SHOP_RIGA_IN_ATTESA');

-- ============================================================
-- Chi risponde
-- ============================================================
SELECT pg_temp.operatore();
SELECT is(pg_temp.rispondi('F', '80', 'script.fn_data_operativa() + 5'), 'E_PERMESSO_NEGATO',
          '5) senza l''azione rispondi_prezzo_negozio: E_PERMESSO_NEGATO');

DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'rispondi_prezzo_negozio');
END $fx$;

SELECT pg_temp.operatore_altra_azienda();
SELECT is(pg_temp.rispondi('F', '80', 'script.fn_data_operativa() + 5') || '|' || pg_temp.rifiuta('F', 'non trattiamo'),
          'E_SHOP_RIGA_NON_TROVATA|E_SHOP_RIGA_NON_TROVATA',
          '6) l''operatore di un''altra azienda non trova la riga, ne'' per rispondere ne'' per rifiutare');

-- Carrello, riga e richiesta dell'altra azienda: nessuno dei tre.
SELECT is(
    (SELECT format('%s|%s|%s',
                   (SELECT count(*) FROM shop.carrelli k WHERE k.cliente_id = (SELECT cliente_id FROM t_mondo)),
                   (SELECT count(*) FROM shop.carrelli_righe r WHERE r.id = a.riga_id),
                   (SELECT count(*) FROM shop.vw_richieste_prezzo_azioni v WHERE v.riga_id = a.riga_id))
       FROM t_art a WHERE a.lettera = 'F'),
    '0|0|0', '7) e non legge ne'' il carrello, ne'' la riga, ne'' la richiesta');

SELECT pg_temp.operatore();
SELECT is(pg_temp.rispondi('F', '0', 'script.fn_data_operativa() + 5'), 'E_SHOP_PREZZO_RISPOSTA_NON_VALIDO',
          '8) il prezzo a zero: E_SHOP_PREZZO_RISPOSTA_NON_VALIDO');

SELECT is(pg_temp.rispondi('F', '80', 'script.fn_data_operativa() - 1') || '|' || pg_temp.rispondi('F', '80', 'NULL'),
          'E_SHOP_SCADENZA_NON_VALIDA|E_SHOP_SCADENZA_NON_VALIDA',
          '9) la scadenza passata, o vuota: E_SHOP_SCADENZA_NON_VALIDA');

SELECT is(pg_temp.codice('SELECT shop.fn_richiesta_prezzo_rispondi(-1, 80, script.fn_data_operativa() + 5)'),
          'E_SHOP_RIGA_NON_TROVATA', '10) una riga che non c''e'': E_SHOP_RIGA_NON_TROVATA');

SELECT is(pg_temp.rifiuta('F', '   '), 'E_SHOP_MOTIVO_OBBLIGATORIO',
          '11) il rifiuto senza il motivo: E_SHOP_MOTIVO_OBBLIGATORIO');

SELECT is(
    (SELECT format('%s|%s', coalesce(v.risposta_blocco_reason, '-'), coalesce(v.rifiuto_blocco_reason, '-'))
       FROM shop.vw_richieste_prezzo_azioni v WHERE v.riga_id = (SELECT riga_id FROM t_art WHERE lettera = 'F')),
    '-|-', '12) prima della risposta la vista delle azioni non ferma ne'' la risposta ne'' il rifiuto');

-- ============================================================
-- La risposta
-- ============================================================
-- ⛔ Il verbo e la lettura in due istruzioni: nella stessa, la vista leggerebbe la riga di prima.
CREATE TEMP TABLE t_risposta AS SELECT pg_temp.rispondi('F', '80', 'script.fn_data_operativa() + 5') AS esito;

SELECT is(
    (SELECT esito FROM t_risposta)
    || '|' || (SELECT v.avviso_stato FROM shop.vw_richieste_prezzo_azioni v
                WHERE v.riga_id = (SELECT riga_id FROM t_art WHERE lettera = 'F')),
    'ok|DA_FARE', '13) l''operatore risponde: l''avviso per il cliente e'' da fare');

SELECT is(pg_temp.rispondi('F', '70', 'script.fn_data_operativa() + 5'), 'E_SHOP_RICHIESTA_NON_APERTA',
          '14) rispondere due volte: E_SHOP_RICHIESTA_NON_APERTA');

SELECT is(
    (SELECT format('%s|%s|%s', v.risposta_blocco_reason, v.risposta_blocco_reason_key, v.rifiuto_blocco_reason)
       FROM shop.vw_richieste_prezzo_azioni v WHERE v.riga_id = (SELECT riga_id FROM t_art WHERE lettera = 'F')),
    'NON_IN_ATTESA|shop.richieste_prezzo.azione_reason.non_in_attesa|NON_IN_ATTESA',
    '15) e la vista delle azioni dice lo stesso motivo, con la chiave del testo');

SELECT pg_temp.cliente();
SELECT is(
    (SELECT format('%s|%s|%s', r->>'stato', round((r->>'imponibile')::numeric, 2),
                   (r->>'risposta_valida_fino')::date = script.fn_data_operativa() + 5)
       FROM (SELECT pg_temp.riga('F') AS r) x),
    'RISPOSTA|80.00|t',
    '16) il cliente legge la riga RISPOSTA, col prezzo dell''operatore e la scadenza');

SELECT is(pg_temp.cambia_quantita('F'), 'E_SHOP_RIGA_FERMA', '17) la riga con la risposta e'' ferma: E_SHOP_RIGA_FERMA');

-- ============================================================
-- Il rifiuto
-- ============================================================
DO $fx$ BEGIN PERFORM pg_temp.metti_e_chiedi('G'); END $fx$;
SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM shop.fn_richiesta_prezzo_rifiuta((SELECT riga_id FROM t_art WHERE lettera = 'G'), 'Non lo trattiamo piu'''); END $fx$;
SELECT pg_temp.cliente();

SELECT is(
    (SELECT format('%s|%s', r->>'stato', r->>'rifiuto_motivo') FROM (SELECT pg_temp.riga('G') AS r) x),
    'RIFIUTATA|Non lo trattiamo piu''',
    '18) l''operatore rifiuta la seconda riga: il cliente la legge RIFIUTATA, col motivo');

SELECT is(pg_temp.cambia_quantita('G'), 'E_SHOP_RIGA_FERMA', '19) la riga rifiutata e'' ferma: E_SHOP_RIGA_FERMA');

SELECT is(pg_temp.conferma(), 'E_SHOP_RIGA_RIFIUTATA', '20) e ferma la conferma finche'' c''e'': E_SHOP_RIGA_RIFIUTATA');

SELECT is(
    (SELECT pg_temp.codice(format('SELECT shop.fn_carrello_metti(%s, %L, NULL, 0)', m.cliente_id, a.articolo_id))
       FROM t_mondo m, t_art a WHERE a.lettera = 'G')
    || '|' || coalesce(pg_temp.riga('G')->>'stato', 'tolta'),
    'ok|tolta', '21) si lascia togliere');

SELECT is(pg_temp.carrello()->>'confermabile', 'true', '22) tolta quella, il carrello con la risposta e'' confermabile');

CREATE TEMP TABLE t_ordine AS
SELECT shop.fn_carrello_conferma(m.cliente_id, (x.k->>'carrello_id')::bigint, (x.k->>'versione')::integer,
                                 (x.k->>'totale_con_iva')::numeric) AS o
  FROM t_mondo m, (SELECT pg_temp.carrello() AS k) x;
GRANT SELECT ON t_ordine TO PUBLIC;

SELECT pg_temp.operatore();
SELECT is(
    (SELECT format('%s|%s|%s|%s', round(r.quantita, 2), round(r.prezzo_unitario, 2), r.origine_prezzo, r.listino_riga_id IS NULL)
       FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)),
    '2.00|80.00|MANUALE|t',
    '23) e l''ordine porta il prezzo dell''operatore, con l''origine MANUALE');

-- ============================================================
-- La richiesta superata
-- ============================================================
SELECT pg_temp.cliente();
DO $fx$ BEGIN
    PERFORM pg_temp.metti_e_chiedi('F');
    PERFORM pg_temp.metti_e_chiedi('G');
    PERFORM pg_temp.metti_e_chiedi('H');
    PERFORM pg_temp.scegli_consegna();
END $fx$;
SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_art WHERE lettera = 'G'), 80, script.fn_data_operativa() + 5);
    PERFORM shop.fn_richiesta_prezzo_rifiuta((SELECT riga_id FROM t_art WHERE lettera = 'H'), 'Non disponibile');
END $fx$;
SELECT pg_temp.cliente();

SELECT is(format('%s|%s|%s', pg_temp.riga('F')->>'stato', pg_temp.riga('G')->>'stato', pg_temp.riga('H')->>'stato'),
          'IN_ATTESA|RISPOSTA|RIFIUTATA',
          '24) tre righe ferme: una in attesa, una con la risposta, una rifiutata');

-- La categoria del cliente passa al listino che porta F, G e H (una categoria
-- ha un listino solo per volta).
SELECT pg_temp.operatore();
UPDATE anagrafiche.categorie_clienti_listini ccl
   SET listino_id = (SELECT listino_id FROM t_listino_b), valore_variazione = 0
 WHERE ccl.listino_id = (SELECT listino_id FROM t_mondo)
   AND ccl.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo);
SELECT pg_temp.cliente();

SELECT is(format('%s|%s|%s', pg_temp.riga('F')->>'stato', pg_temp.riga('G')->>'stato', pg_temp.riga('H')->>'stato'),
          'PRONTA|PRONTA|PRONTA', '25) il listino da'' un prezzo: tornano tutte PRONTA');

SELECT is(round((pg_temp.riga('G')->>'imponibile')::numeric, 2), 50.00,
          '26) col prezzo del listino, non con quello della risposta');

SELECT is(pg_temp.cambia_quantita('F') || '|' || pg_temp.cambia_quantita('G') || '|' || pg_temp.cambia_quantita('H'),
          'ok|ok|ok', '27) e si lasciano cambiare');

SELECT pg_temp.operatore();
SELECT is(pg_temp.rispondi('F', '80', 'script.fn_data_operativa() + 5'), 'E_SHOP_RICHIESTA_NON_APERTA',
          '28) la risposta a una riga non piu'' in attesa: E_SHOP_RICHIESTA_NON_APERTA');

SELECT pg_temp.cliente();
SELECT is(pg_temp.carrello()->>'confermabile', 'true', '29) il carrello e'' confermabile');

SELECT is(pg_temp.conferma(), 'ok', '30) e la conferma passa');

SELECT * FROM finish();
ROLLBACK;
