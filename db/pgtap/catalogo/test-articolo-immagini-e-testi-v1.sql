-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le immagini e i testi di un articolo, scritti dall'operatore e letti
--   dal cliente nel negozio dell'area clienti.
-- Oggetti: catalogo.fn_aggiungi_immagine_articolo, fn_ordina_immagini_articolo,
--   fn_togli_immagine_articolo, fn_scrivi_testo_articolo, fn_togli_testo_articolo,
--   catalogo.fn_articolo_contenuti_blocca; catalogo.articoli_immagini,
--   config.articoli_immagini_formati; shop.fn_articolo, shop.fn_catalogo.
-- ChangeSet: 00_schema 20261229-09, -10; 20_code/catalogo/20261229-34.
-- Brief: brief-negozio-area-clienti §4.3, §4.5.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio: il suo operatore ha le vendite, non il
-- catalogo, e il livello sull'articolo lo riceve a meta' del test.
-- ⭐ I formati ammessi sono un seed (config.articoli_immagini_formati): il test
--   usa due formati che il seed ammette e uno che non ammette, e lo dichiara
--   nella prima asserzione.
--
-- Elenco test (plan 26):
--    1) il seed ammette PNG e JPEG, non il PDF
--   Chi scrive
--    2) senza il livello sull'articolo l'immagine non si aggiunge: E_PERMESSO_NEGATO
--    3) e nemmeno il testo: E_PERMESSO_NEGATO
--    4) il cliente non scrive ne' immagini ne' testi
--   Le immagini
--    5) un formato non ammesso: E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO
--    6) un articolo che non c'e': E_ARTICOLO_NOT_FOUND
--    7) la descrizione del file incompleta: E_SCRIPT_CHIAMATA_NON_VALIDA
--    8) tre immagini vanno in coda, la prima e' la principale, il tipo e' normalizzato
--    9) l'ordine chiede tutte le immagini: un elenco monco e' E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO
--   10) una volta ciascuna: un elenco con un doppione idem
--   11) la principale e' una dell'elenco: una di fuori idem
--   12) l'ordine nuovo: la prima dell'elenco diventa la principale
--   13) l'ordine con la principale scelta
--   14) togliere rende la chiave del file
--   15) tolta la principale, lo diventa la prima che resta
--   16) togliere due volte: E_ARTICOLO_IMMAGINE_NON_TROVATA
--   I testi
--   17) due testi vanno in coda, ripuliti dagli spazi
--   18) un testo si corregge e si spegne, senza perdere il posto
--   19) il testo vuoto: E_VALIDAZIONE
--   20) il testo di un altro articolo: E_ARTICOLO_TESTO_NON_TROVATO
--   Il cliente
--   21) la scheda porta le immagini nel loro ordine, con la principale
--   22) la scheda porta i soli testi accesi
--   23) il catalogo porta la principale dell'articolo, e niente per gli altri
--   La pulizia
--   24) un testo si toglie
--   25) due volte: E_ARTICOLO_TESTO_NON_TROVATO
--   26) dopo, la scheda del cliente non lo porta piu' (ne resta uno, riacceso)
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio immagini');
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

-- L'istruzione che aggiunge un'immagine all'articolo S.
CREATE OR REPLACE FUNCTION pg_temp.sql_immagine(p_mime text, p_nome text, p_chiave text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('SELECT catalogo.fn_aggiungi_immagine_articolo(%L, %L, %L, 10, %L, %L)',
                  m.articolo_s_id, p_mime, p_nome, p_chiave, repeat('a', 64))
      FROM t_mondo m
$$;

-- Le immagini dell'articolo S, in una riga.
CREATE OR REPLACE FUNCTION pg_temp.immagini() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s:%s:%s', i.file_name, i.ordine, i.principale), ' ' ORDER BY i.ordine), '-')
      FROM catalogo.articoli_immagini i WHERE i.articolo_id = (SELECT articolo_s_id FROM t_mondo)
$$;

-- I testi dell'articolo S, in una riga.
CREATE OR REPLACE FUNCTION pg_temp.testi() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s:%s:%s', d.descrizione, d.ordine, d.attivo), ' | ' ORDER BY d.ordine), '-')
      FROM vendite.articoli_descrizioni_aggiuntive d WHERE d.articolo_id = (SELECT articolo_s_id FROM t_mondo)
$$;

SELECT is(
    (SELECT string_agg(f.mime_type, ',' ORDER BY f.mime_type)
       FROM config.formati_file f
      WHERE f.mime_type IN ('image/png', 'image/jpeg', 'application/pdf')
        AND EXISTS (SELECT FROM config.articoli_immagini_formati a WHERE a.formato_file_id = f.id)),
    'image/jpeg,image/png', '1) il seed ammette PNG e JPEG, non il PDF');

-- ============================================================
-- Chi scrive
-- ============================================================
SELECT pg_temp.operatore();

SELECT is(pg_temp.codice(pg_temp.sql_immagine('image/png', 'f0.png', 'k0')), 'E_PERMESSO_NEGATO',
          '2) senza il livello sull''articolo l''immagine non si aggiunge: E_PERMESSO_NEGATO');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_scrivi_testo_articolo(NULL, %L, %L)',
                                (SELECT articolo_s_id FROM t_mondo), 'Testo')),
          'E_PERMESSO_NEGATO', '3) e nemmeno il testo: E_PERMESSO_NEGATO');

SELECT pg_temp.cliente();
SELECT is(
    pg_temp.codice(pg_temp.sql_immagine('image/png', 'f0.png', 'k0')) || '|'
    || pg_temp.codice(format('SELECT catalogo.fn_scrivi_testo_articolo(NULL, %L, %L)',
                             (SELECT articolo_s_id FROM t_mondo), 'Testo')),
    'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO', '4) il cliente non scrive ne'' immagini ne'' testi');

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT operatore_auth_user_id FROM t_mondo), 'catalogo', 'TUTTO');
END $fx$;

-- ============================================================
-- Le immagini
-- ============================================================
SELECT is(pg_temp.codice(pg_temp.sql_immagine('application/pdf', 'f0.pdf', 'k0')),
          'E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO', '5) un formato non ammesso: E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_aggiungi_immagine_articolo(%L, %L, %L, 10, %L, %L)',
                                '00000000-0000-0000-0000-000000000001', 'image/png', 'f0.png', 'k0', repeat('a', 64))),
          'E_ARTICOLO_NOT_FOUND', '6) un articolo che non c''e'': E_ARTICOLO_NOT_FOUND');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_aggiungi_immagine_articolo(%L, %L, NULL, 10, %L, %L)',
                                (SELECT articolo_s_id FROM t_mondo), 'image/png', 'k0', repeat('a', 64))),
          'E_SCRIPT_CHIAMATA_NON_VALIDA', '7) la descrizione del file incompleta: E_SCRIPT_CHIAMATA_NON_VALIDA');

CREATE TEMP TABLE t_immagine (n integer PRIMARY KEY, id bigint);
GRANT SELECT ON t_immagine TO PUBLIC;
DO $fx$
DECLARE
    v_id bigint;
BEGIN
    EXECUTE pg_temp.sql_immagine(' IMAGE/PNG ', 'f1.png', 'k1') INTO v_id;  INSERT INTO t_immagine VALUES (1, v_id);
    EXECUTE pg_temp.sql_immagine('image/png', 'f2.png', 'k2') INTO v_id;    INSERT INTO t_immagine VALUES (2, v_id);
    EXECUTE pg_temp.sql_immagine('image/jpeg', 'f3.jpg', 'k3') INTO v_id;   INSERT INTO t_immagine VALUES (3, v_id);
END
$fx$;

SELECT is(
    pg_temp.immagini() || ' ' || (SELECT i.mime_type FROM catalogo.articoli_immagini i WHERE i.id = (SELECT id FROM t_immagine WHERE n = 1)),
    'f1.png:1:t f2.png:2:f f3.jpg:3:f image/png',
    '8) tre immagini vanno in coda, la prima e'' la principale, il tipo e'' normalizzato');

SELECT is(pg_temp.codice(format('SELECT catalogo.fn_ordina_immagini_articolo(%L, ARRAY[%s]::bigint[])',
                                (SELECT articolo_s_id FROM t_mondo), (SELECT id FROM t_immagine WHERE n = 1))),
          'E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO', '9) un elenco monco: E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_ordina_immagini_articolo(%L, ARRAY[%s]::bigint[])',
                                (SELECT articolo_s_id FROM t_mondo),
                                (SELECT string_agg(id::text, ',') || ',' || min(id) FROM t_immagine))),
          'E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO', '10) un elenco con un doppione: E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_ordina_immagini_articolo(%L, ARRAY[%s]::bigint[], -1)',
                                (SELECT articolo_s_id FROM t_mondo), (SELECT string_agg(id::text, ',') FROM t_immagine))),
          'E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO', '11) una principale fuori dall''elenco: E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO');

DO $fx$ BEGIN
    PERFORM catalogo.fn_ordina_immagini_articolo(
                (SELECT articolo_s_id FROM t_mondo),
                (SELECT array_agg(id ORDER BY CASE n WHEN 3 THEN 1 WHEN 1 THEN 2 ELSE 3 END) FROM t_immagine));
END $fx$;
SELECT is(pg_temp.immagini(), 'f3.jpg:1:t f1.png:2:f f2.png:3:f',
          '12) l''ordine nuovo: la prima dell''elenco diventa la principale');

DO $fx$ BEGIN
    PERFORM catalogo.fn_ordina_immagini_articolo(
                (SELECT articolo_s_id FROM t_mondo),
                (SELECT array_agg(id ORDER BY n) FROM t_immagine),
                (SELECT id FROM t_immagine WHERE n = 2));
END $fx$;
SELECT is(pg_temp.immagini(), 'f1.png:1:f f2.png:2:t f3.jpg:3:f', '13) l''ordine con la principale scelta');

CREATE TEMP TABLE t_tolta AS
SELECT catalogo.fn_togli_immagine_articolo((SELECT id FROM t_immagine WHERE n = 2)) AS chiave;

SELECT is((SELECT chiave FROM t_tolta), 'k2', '14) togliere rende la chiave del file');
SELECT is(pg_temp.immagini(), 'f1.png:1:t f3.jpg:3:f', '15) tolta la principale, lo diventa la prima che resta');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_togli_immagine_articolo(%s)', (SELECT id FROM t_immagine WHERE n = 2))),
          'E_ARTICOLO_IMMAGINE_NON_TROVATA', '16) togliere due volte: E_ARTICOLO_IMMAGINE_NON_TROVATA');

-- ============================================================
-- I testi
-- ============================================================
CREATE TEMP TABLE t_testo (n integer PRIMARY KEY, id integer);
INSERT INTO t_testo SELECT 1, catalogo.fn_scrivi_testo_articolo(NULL, m.articolo_s_id, '  Primo testo  ') FROM t_mondo m;
INSERT INTO t_testo SELECT 2, catalogo.fn_scrivi_testo_articolo(NULL, m.articolo_s_id, 'Secondo') FROM t_mondo m;

SELECT is(pg_temp.testi(), 'Primo testo:1:t | Secondo:2:t', '17) due testi vanno in coda, ripuliti dagli spazi');

DO $fx$ BEGIN
    PERFORM catalogo.fn_scrivi_testo_articolo((SELECT id FROM t_testo WHERE n = 1), (SELECT articolo_s_id FROM t_mondo),
                                              'Primo corretto', NULL, false);
END $fx$;
SELECT is(pg_temp.testi(), 'Primo corretto:1:f | Secondo:2:t', '18) un testo si corregge e si spegne, senza perdere il posto');

SELECT is(pg_temp.codice(format('SELECT catalogo.fn_scrivi_testo_articolo(NULL, %L, %L)', (SELECT articolo_s_id FROM t_mondo), '  ')),
          'E_VALIDAZIONE', '19) il testo vuoto: E_VALIDAZIONE');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_scrivi_testo_articolo(%s, %L, %L)',
                                (SELECT id FROM t_testo WHERE n = 1), (SELECT articolo_z_id FROM t_mondo), 'x')),
          'E_ARTICOLO_TESTO_NON_TROVATO', '20) il testo di un altro articolo: E_ARTICOLO_TESTO_NON_TROVATO');

-- ============================================================
-- Il cliente
-- ============================================================
SELECT pg_temp.cliente();

SELECT is(
    (SELECT string_agg(format('%s:%s:%s', (x->>'immagine_id')::bigint = i.id, x->>'ordine', x->>'principale'), ' ' ORDER BY o)
       FROM t_mondo m,
            LATERAL jsonb_array_elements(shop.fn_articolo(m.cliente_id, m.articolo_s_id)->'immagini') WITH ORDINALITY AS e(x, o)
       JOIN t_immagine i ON i.n = CASE e.o WHEN 1 THEN 1 ELSE 3 END),
    't:1:true t:3:false', '21) la scheda porta le immagini nel loro ordine, con la principale');

SELECT is((SELECT shop.fn_articolo(m.cliente_id, m.articolo_s_id)->'testi' FROM t_mondo m), '["Secondo"]'::jsonb,
          '22) la scheda porta i soli testi accesi');

SELECT is(
    (SELECT format('%s|%s', count(*) FILTER (WHERE c.immagine_id IS NOT NULL),
                   bool_and(c.immagine_id = (SELECT id FROM t_immagine WHERE n = 1)) FILTER (WHERE c.articolo_id = m.articolo_s_id))
       FROM t_mondo m, LATERAL shop.fn_catalogo(m.cliente_id, NULL, NULL, 50, 0) c
      GROUP BY m.articolo_s_id),
    '1|t', '23) il catalogo porta la principale dell''articolo, e niente per gli altri');

-- ============================================================
-- La pulizia
-- ============================================================
SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM catalogo.fn_scrivi_testo_articolo((SELECT id FROM t_testo WHERE n = 1), (SELECT articolo_s_id FROM t_mondo),
                                              'Primo corretto', NULL, true);
END $fx$;

CREATE TEMP TABLE t_tolto AS
SELECT pg_temp.codice(format('SELECT catalogo.fn_togli_testo_articolo(%s)', (SELECT id FROM t_testo WHERE n = 2))) AS esito;

SELECT is((SELECT esito FROM t_tolto) || '|' || pg_temp.testi(), 'ok|Primo corretto:1:t', '24) un testo si toglie');
SELECT is(pg_temp.codice(format('SELECT catalogo.fn_togli_testo_articolo(%s)', (SELECT id FROM t_testo WHERE n = 2))),
          'E_ARTICOLO_TESTO_NON_TROVATO', '25) due volte: E_ARTICOLO_TESTO_NON_TROVATO');

SELECT pg_temp.cliente();
SELECT is((SELECT shop.fn_articolo(m.cliente_id, m.articolo_s_id)->'testi' FROM t_mondo m), '["Primo corretto"]'::jsonb,
          '26) dopo, la scheda del cliente porta il solo testo rimasto, riacceso');

SELECT * FROM finish();
ROLLBACK;
