-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le mail del negozio dell'area clienti, dal lato del processo che le
--   prepara: l'avviso di una risposta al prezzo e la conferma di un ordine.
-- Oggetti: shop.fn_invio_lavoro, fn_invio_bozza, fn_invio_partito,
--   fn_invio_fallito, fn_stato_invio (il processo invia_conferme_negozio);
--   shop.fn_avviso_prezzo_riparti, fn_conferma_mail_riparti e le loro funzioni di
--   controllo, shop.vw_richieste_prezzo_azioni, shop.vw_ordini_conferma_mail_azioni
--   (l'operatore); config.fn_email_guard_autore dentro config.fn_email_bozza_crea
--   e config.fn_email_bozza_conferma.
-- ChangeSet: 20_code/config/20261229-31; 20_code/shop/20261229-32, -35.
-- Brief: brief-negozio-area-clienti §3.8, casi 16 e 23; §3.5.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio. Il processo e' l'utente tecnico di
-- invia_conferme_negozio sull'azienda del negozio, costruito qui; un secondo
-- utente tecnico, di un altro processo, serve da controprova.
-- ⭐ Quante volte si riprova lo dice il parametro SHOP_INVIO_MAX_TENTATIVI: il
--   test lo legge, e fallisce tante volte quante il parametro ne ammette.
-- ⭐ L'esito della posta si scrive sulla bozza (config.email_outbox), come fa il
--   processo che spedisce: qui lo scrive l'utente tecnico, sulla sua azienda.
-- ⭐ La mail con la stampa allegata (config.fn_email_bozza_da_documento) chiede un
--   documento generato, che nasce dal backend: qui la bozza e' senza allegato.
--
-- Elenco test (plan 30):
--   Chi legge il lavoro
--    1) un operatore non legge il lavoro del processo: E_PERMESSO_NEGATO
--    2) il processo legge l'avviso da fare: la riga, l'azienda, il
--       destinatario, l'esito RISPOSTA col prezzo, nessun tentativo
--   Gli argomenti
--    3) un tipo che non c'e': E_VALIDAZIONE
--    4) una riga che non c'e': E_SHOP_INVIO_NON_TROVATO
--    5) l'errore vuoto: E_VALIDAZIONE
--    6) «partito» senza una bozza: E_SHOP_INVIO_BOZZA_NON_VALIDA
--   La bozza (caso 23)
--    7) il processo prepara la bozza senza l'azione invia_email: nasce DRAFT,
--       dell'utente tecnico
--    8) l'utente tecnico di un altro processo no: E_PERMESSO_NEGATO
--    9) un operatore senza l'azione nemmeno: E_PERMESSO_NEGATO
--   10) una bozza che non c'e' non si lega all'invio: E_SHOP_INVIO_BOZZA_NON_VALIDA
--   11) la sua si', e il lavoro la porta
--   12) «partito» con la bozza non ancora confermata: E_SHOP_INVIO_BOZZA_NON_VALIDA
--   13) il processo conferma la bozza senza invia_email, e segna l'invio partito
--   14) da li' il lavoro e' vuoto: l'avviso parte una volta sola
--   15) «partito» due volte: E_SHOP_INVIO_NON_DA_FARE
--   L'esito della posta
--   16) la posta non riesce (la bozza torna DRAFT): l'operatore legge FALLITA
--   17) far ripartire un avviso non fallito: prima non si poteva
--       (AVVISO_NON_FALLITO nella vista), adesso la vista non lo ferma
--   18) l'operatore lo fa ripartire: torna da fare, senza bozza e senza tentativi
--   19) due volte: E_SHOP_AVVISO_NON_FALLITO
--   20) il lavoro lo porta di nuovo
--   21) la posta riesce (SENT): l'operatore legge SPEDITA
--   La conferma dell'ordine (caso 16)
--   22) il cliente conferma il carrello: il lavoro porta la conferma, col numero
--       dell'ordine
--   23) prima dell'ultimo tentativo la conferma e' ancora da fare, coi suoi tentativi
--   24) all'ultimo diventa FALLITA
--   25) e il lavoro non la porta piu'
--   26) fallire una conferma gia' fallita: E_SHOP_INVIO_NON_DA_FARE
--   27) l'operatore la legge FALLITA, coi tentativi e l'ultimo errore, e la puo'
--       far ripartire
--   28) un ordine che non c'e': E_ORD_NOT_FOUND
--   29) la fa ripartire: da fare, senza tentativi; due volte, E_SHOP_CONFERMA_NON_FALLITA
--   30) e il lavoro la porta di nuovo
--   Il destinatario: fra i predefiniti di istanza, ruolo e soggetto il primo con una mail
--   31) istanza, ruolo e soggetto hanno la mail: vince l'istanza
--   32) l'istanza senza mail, dello stesso tipo: la mail del ruolo
--   33) anche il ruolo senza mail, e di un tipo diverso: quella del soggetto
--   34) un non predefinito con la mail non si sceglie
--   35) nessun predefinito con la mail: destinatario vuoto, e il lavoro c'e' lo stesso
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(35);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio mail');
GRANT SELECT ON t_mondo TO PUBLIC;

-- I due utenti tecnici dell'azienda: quello del processo, e quello di un altro.
CREATE TEMP TABLE t_tecnico (quale text PRIMARY KEY, auth_user_id integer);
GRANT SELECT ON t_tecnico TO PUBLIC;
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO t_tecnico
SELECT 'processo', dbops.fn_pgtap_fixture_crea_utente_tecnico('invia_conferme_negozio', m.emittente_codice, NULL)
  FROM t_mondo m;
INSERT INTO t_tecnico
SELECT 'altro', dbops.fn_pgtap_fixture_crea_utente_tecnico('send_pending_emails', m.emittente_codice, NULL)
  FROM t_mondo m;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.processo() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_tecnico WHERE quale = 'processo')); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

-- Una bozza di mail per l'azienda del negozio, da chi e' in sessione: l'istruzione.
CREATE OR REPLACE FUNCTION pg_temp.sql_bozza() RETURNS text
LANGUAGE sql AS $$
    SELECT format($q$SELECT config.fn_email_bozza_crea(jsonb_build_object(
                        'ambito', 'OPERATORE', 'emittente_fiscale_id', %s,
                        'destinatario', 'cliente@example.test', 'oggetto', 'Negozio pgTAP',
                        'corpo_html', '<p>pgTAP</p>'))$q$, m.emittente_fiscale_id)
      FROM t_mondo m
$$;

SELECT pg_temp.operatore();
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'rispondi_prezzo_negozio');
END $fx$;

-- Quanti tentativi ammette il parametro, per l'azienda del negozio.
CREATE TEMP TABLE t_parametro AS
SELECT script.fn_get_parameter_full('SHOP_INVIO_MAX_TENTATIVI', m.emittente_fiscale_id)::integer AS massimo FROM t_mondo m;
GRANT SELECT ON t_parametro TO PUBLIC;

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
CREATE TEMP TABLE t_riga (riga_id bigint, carrello_id bigint);
GRANT SELECT ON t_riga TO PUBLIC;
DO $fx$
DECLARE
    k jsonb;
BEGIN
    PERFORM shop.fn_carrello_metti(m.cliente_id, m.articolo_f_id, NULL, 2) FROM t_mondo m;
    SELECT shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id) INTO k
      FROM t_mondo m, LATERAL shop.fn_indirizzi_consegna(m.cliente_id) i
     ORDER BY i.indirizzo_id LIMIT 1;
    INSERT INTO t_riga VALUES ((k->'righe'->0->>'riga_id')::bigint, (k->>'carrello_id')::bigint);
    PERFORM shop.fn_carrello_chiedi_prezzo((SELECT cliente_id FROM t_mondo), (SELECT riga_id FROM t_riga));
END
$fx$;

SELECT pg_temp.operatore();

SELECT is(pg_temp.codice('SELECT * FROM shop.fn_invio_lavoro()'), 'E_PERMESSO_NEGATO',
          '1) un operatore non legge il lavoro del processo: E_PERMESSO_NEGATO');

DO $fx$ BEGIN
    PERFORM shop.fn_richiesta_prezzo_rispondi((SELECT riga_id FROM t_riga), 80, script.fn_data_operativa() + 5);
END $fx$;

-- ============================================================
-- Il lavoro, gli argomenti
-- ============================================================
SELECT pg_temp.processo();

-- Il lavoro del processo sul negozio della fixture, in una riga.
CREATE OR REPLACE FUNCTION pg_temp.lavoro() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s:%s:%s', l.tipo, l.tentativi, coalesce(l.email_id::text, '-')), ' ' ORDER BY l.tipo), '-')
      FROM shop.fn_invio_lavoro() l
     WHERE l.emittente_fiscale_id = (SELECT emittente_fiscale_id FROM t_mondo)
$$;

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s|%s|%s', l.tipo, l.id = r.riga_id, l.cliente_id = m.cliente_id,
                   nullif(l.destinatario, '') IS NOT NULL, l.esito, round(l.prezzo, 2), l.tentativi)
       FROM shop.fn_invio_lavoro() l, t_riga r, t_mondo m
      WHERE l.emittente_fiscale_id = m.emittente_fiscale_id),
    'AVVISO|t|t|t|RISPOSTA|80.00|0',
    '2) il processo legge l''avviso da fare: la riga, il cliente, il destinatario, l''esito col prezzo');

SELECT is(pg_temp.codice($$SELECT shop.fn_invio_fallito('BOH', 1, 'x')$$), 'E_VALIDAZIONE',
          '3) un tipo che non c''e'': E_VALIDAZIONE');
SELECT is(pg_temp.codice($$SELECT shop.fn_invio_fallito('AVVISO', -1, 'x')$$), 'E_SHOP_INVIO_NON_TROVATO',
          '4) una riga che non c''e'': E_SHOP_INVIO_NON_TROVATO');
SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_fallito('AVVISO', %s, '  ')$$, (SELECT riga_id FROM t_riga))),
          'E_VALIDAZIONE', '5) l''errore vuoto: E_VALIDAZIONE');
SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_partito('AVVISO', %s)$$, (SELECT riga_id FROM t_riga))),
          'E_SHOP_INVIO_BOZZA_NON_VALIDA', '6) «partito» senza una bozza: E_SHOP_INVIO_BOZZA_NON_VALIDA');

-- ============================================================
-- La bozza
-- ============================================================
CREATE TEMP TABLE t_bozza (giro integer PRIMARY KEY, email_id bigint);
GRANT SELECT ON t_bozza TO PUBLIC;
DO $fx$
DECLARE
    v_id bigint;
BEGIN
    EXECUTE pg_temp.sql_bozza() INTO v_id;
    INSERT INTO t_bozza VALUES (1, v_id);
END
$fx$;

SELECT is(
    (SELECT format('%s|%s|%s', o.stato, o.ambito,
                   o.creato_da_user_id = (SELECT auth_user_id FROM t_tecnico WHERE quale = 'processo'))
       FROM config.email_outbox o WHERE o.id = (SELECT email_id FROM t_bozza WHERE giro = 1)),
    'DRAFT|OPERATORE|t',
    '7) il processo prepara la bozza senza l''azione invia_email: nasce DRAFT, dell''utente tecnico');

SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_tecnico WHERE quale = 'altro'));
SELECT is(pg_temp.codice(pg_temp.sql_bozza()), 'E_PERMESSO_NEGATO',
          '8) l''utente tecnico di un altro processo no: E_PERMESSO_NEGATO');

SELECT pg_temp.operatore();
SELECT is(pg_temp.codice(pg_temp.sql_bozza()), 'E_PERMESSO_NEGATO',
          '9) un operatore senza l''azione nemmeno: E_PERMESSO_NEGATO');

SELECT pg_temp.processo();
SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_bozza('AVVISO', %s, -5)$$, (SELECT riga_id FROM t_riga))),
          'E_SHOP_INVIO_BOZZA_NON_VALIDA', '10) una bozza che non c''e'' non si lega all''invio: E_SHOP_INVIO_BOZZA_NON_VALIDA');

DO $fx$ BEGIN
    PERFORM shop.fn_invio_bozza('AVVISO', (SELECT riga_id FROM t_riga), (SELECT email_id FROM t_bozza WHERE giro = 1));
END $fx$;

SELECT is(pg_temp.lavoro(), (SELECT format('AVVISO:0:%s', email_id) FROM t_bozza WHERE giro = 1),
          '11) la sua si'', e il lavoro la porta');

SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_partito('AVVISO', %s)$$, (SELECT riga_id FROM t_riga))),
          'E_SHOP_INVIO_BOZZA_NON_VALIDA', '12) «partito» con la bozza non ancora confermata: E_SHOP_INVIO_BOZZA_NON_VALIDA');

SELECT is(
    pg_temp.codice(format('SELECT config.fn_email_bozza_conferma(%s)', (SELECT email_id FROM t_bozza WHERE giro = 1)))
    || '|' || pg_temp.codice(format($$SELECT shop.fn_invio_partito('AVVISO', %s)$$, (SELECT riga_id FROM t_riga))),
    'ok|ok', '13) il processo conferma la bozza senza invia_email, e segna l''invio partito');

SELECT is(pg_temp.lavoro(), '-', '14) da li'' il lavoro e'' vuoto: l''avviso parte una volta sola');

SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_partito('AVVISO', %s)$$, (SELECT riga_id FROM t_riga))),
          'E_SHOP_INVIO_NON_DA_FARE', '15) «partito» due volte: E_SHOP_INVIO_NON_DA_FARE');

-- ============================================================
-- L'esito della posta
-- ============================================================
-- Lo stato dell'avviso come lo legge l'operatore, col motivo della ripartenza.
CREATE OR REPLACE FUNCTION pg_temp.avviso() RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s', v.avviso_stato, v.avviso_tentativi, coalesce(v.avviso_riparti_blocco_reason, '-'))
      FROM shop.vw_richieste_prezzo_azioni v WHERE v.riga_id = (SELECT riga_id FROM t_riga)
$$;

CREATE TEMP TABLE t_prima AS SELECT NULL::text AS avviso;
SELECT pg_temp.operatore();
UPDATE t_prima SET avviso = pg_temp.avviso();

-- La posta non riesce: alla fine dei tentativi la bozza torna DRAFT.
SELECT pg_temp.processo();
UPDATE config.email_outbox SET stato = 'DRAFT' WHERE id = (SELECT email_id FROM t_bozza WHERE giro = 1);

SELECT pg_temp.operatore();
SELECT is(split_part(pg_temp.avviso(), '|', 1), 'FALLITA',
          '16) la posta non riesce (la bozza torna DRAFT): l''operatore legge FALLITA');

SELECT is((SELECT avviso FROM t_prima) || ' ' || pg_temp.avviso(),
          'IN_INVIO|0|AVVISO_NON_FALLITO FALLITA|0|-',
          '17) la ripartenza: in invio la vista la ferma (AVVISO_NON_FALLITO), fallita no');

CREATE TEMP TABLE t_riparti AS
SELECT pg_temp.codice(format('SELECT shop.fn_avviso_prezzo_riparti(%s)', (SELECT riga_id FROM t_riga))) AS esito;

SELECT is((SELECT esito FROM t_riparti) || '|' || pg_temp.avviso(), 'ok|DA_FARE|0|AVVISO_NON_FALLITO',
          '18) l''operatore lo fa ripartire: torna da fare, senza tentativi');

SELECT is(pg_temp.codice(format('SELECT shop.fn_avviso_prezzo_riparti(%s)', (SELECT riga_id FROM t_riga))),
          'E_SHOP_AVVISO_NON_FALLITO', '19) due volte: E_SHOP_AVVISO_NON_FALLITO');

SELECT pg_temp.processo();
SELECT is(pg_temp.lavoro(), 'AVVISO:0:-', '20) il lavoro lo porta di nuovo, senza bozza');

-- Secondo giro: bozza nuova, confermata, partita, e la posta riesce.
DO $fx$
DECLARE
    v_id bigint;
BEGIN
    EXECUTE pg_temp.sql_bozza() INTO v_id;
    INSERT INTO t_bozza VALUES (2, v_id);
    PERFORM shop.fn_invio_bozza('AVVISO', (SELECT riga_id FROM t_riga), v_id);
    PERFORM config.fn_email_bozza_conferma(v_id);
    PERFORM shop.fn_invio_partito('AVVISO', (SELECT riga_id FROM t_riga));
END
$fx$;
UPDATE config.email_outbox SET stato = 'SENT' WHERE id = (SELECT email_id FROM t_bozza WHERE giro = 2);

SELECT pg_temp.operatore();
SELECT is(split_part(pg_temp.avviso(), '|', 1), 'SPEDITA', '21) la posta riesce (SENT): l''operatore legge SPEDITA');

-- ============================================================
-- La conferma dell'ordine
-- ============================================================
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_ordine AS
SELECT shop.fn_carrello_conferma(m.cliente_id, (x.k->>'carrello_id')::bigint, (x.k->>'versione')::integer,
                                 (x.k->>'totale_con_iva')::numeric) AS o
  FROM t_mondo m, LATERAL (SELECT shop.fn_carrello(m.cliente_id) AS k) x;
GRANT SELECT ON t_ordine TO PUBLIC;

SELECT pg_temp.processo();
SELECT is(
    (SELECT format('%s|%s|%s|%s|%s', l.tipo, l.id = r.carrello_id, l.ordine_id = (t.o->>'ordine_id')::bigint,
                   l.ordine_numero = (t.o->>'numero'), l.tentativi)
       FROM shop.fn_invio_lavoro() l, t_riga r, t_ordine t
      WHERE l.emittente_fiscale_id = (SELECT emittente_fiscale_id FROM t_mondo)),
    'CONFERMA|t|t|t|0',
    '22) il cliente conferma il carrello: il lavoro porta la conferma, col numero dell''ordine');

-- Fallisce tante volte quante il parametro ne ammette, meno una.
CREATE TEMP TABLE t_esiti (n integer PRIMARY KEY, stato text);
DO $fx$
DECLARE
    i integer;
BEGIN
    FOR i IN 1 .. (SELECT massimo FROM t_parametro) LOOP
        INSERT INTO t_esiti
        VALUES (i, shop.fn_invio_fallito('CONFERMA', (SELECT carrello_id FROM t_riga), 'stampa non riuscita ' || i));
    END LOOP;
END
$fx$;

SELECT is(
    (SELECT coalesce(string_agg(DISTINCT e.stato, ','), 'DA_FARE') FROM t_esiti e, t_parametro p WHERE e.n < p.massimo),
    'DA_FARE', '23) prima dell''ultimo tentativo la conferma e'' ancora da fare');

SELECT is((SELECT e.stato FROM t_esiti e, t_parametro p WHERE e.n = p.massimo), 'FALLITA',
          '24) all''ultimo diventa FALLITA');

SELECT is(pg_temp.lavoro(), '-', '25) e il lavoro non la porta piu''');

SELECT is(pg_temp.codice(format($$SELECT shop.fn_invio_fallito('CONFERMA', %s, 'ancora')$$, (SELECT carrello_id FROM t_riga))),
          'E_SHOP_INVIO_NON_DA_FARE', '26) fallire una conferma gia'' fallita: E_SHOP_INVIO_NON_DA_FARE');

SELECT pg_temp.operatore();

-- La conferma per mail come la legge l'operatore.
CREATE OR REPLACE FUNCTION pg_temp.conferma_mail() RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', v.conferma_mail_stato, v.conferma_mail_tentativi,
                  coalesce(v.conferma_mail_ultimo_errore, '-'), coalesce(v.riparti_blocco_reason, '-'))
      FROM shop.vw_ordini_conferma_mail_azioni v
     WHERE v.ordine_id = (SELECT (t.o->>'ordine_id')::bigint FROM t_ordine t)
$$;

SELECT is(pg_temp.conferma_mail(),
          (SELECT format('FALLITA|%s|stampa non riuscita %s|-', p.massimo, p.massimo) FROM t_parametro p),
          '27) l''operatore la legge FALLITA, coi tentativi e l''ultimo errore, e la puo'' far ripartire');

SELECT is(pg_temp.codice('SELECT shop.fn_conferma_mail_riparti(-1)'), 'E_ORD_NOT_FOUND',
          '28) un ordine che non c''e'': E_ORD_NOT_FOUND');

CREATE TEMP TABLE t_riparti_conferma AS
SELECT pg_temp.codice(format('SELECT shop.fn_conferma_mail_riparti(%s)', (SELECT t.o->>'ordine_id' FROM t_ordine t))) AS esito;

SELECT is(
    (SELECT esito FROM t_riparti_conferma) || '|' || pg_temp.conferma_mail()
    || '|' || pg_temp.codice(format('SELECT shop.fn_conferma_mail_riparti(%s)', (SELECT t.o->>'ordine_id' FROM t_ordine t))),
    'ok|DA_FARE|0|-|CONFERMA_NON_FALLITA|E_SHOP_CONFERMA_NON_FALLITA',
    '29) la fa ripartire: da fare, senza tentativi; due volte, E_SHOP_CONFERMA_NON_FALLITA');

SELECT pg_temp.processo();
SELECT is(pg_temp.lavoro(), 'CONFERMA:0:-', '30) e il lavoro la porta di nuovo');

-- ============================================================
-- Il destinatario
-- Le regole dei contatti (chi e' predefinito) le tengono i trigger: qui si scrive
-- un contesto alla volta, e si toglie la mail a quello che non deve vincere.
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.destinatario() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(max(l.destinatario), '-') || '|' || count(*)
      FROM shop.fn_invio_lavoro() l
     WHERE l.emittente_fiscale_id = (SELECT emittente_fiscale_id FROM t_mondo)
$$;

SELECT pg_temp.operatore();
CREATE TEMP TABLE t_tipo AS
SELECT (SELECT id FROM config.tipi_contatti WHERE codice_interno = 'PRINCIPALE') AS uno,
       (SELECT id FROM config.tipi_contatti WHERE codice_interno = 'REFERENTE')  AS altro;
GRANT SELECT ON t_tipo TO PUBLIC;
-- Il soggetto ha il suo dal builder; il ruolo e l'istanza ne prendono uno a testa.
UPDATE anagrafiche.contatti SET nominativo = 'pgTAP soggetto', email = 'soggetto@example.test'
 WHERE soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo) AND soggetto_ruolo_id IS NULL AND is_default;
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
SELECT t.uno, m.cliente_soggetto_id, m.cliente_soggetto_ruolo_id, 'pgTAP ruolo', 'ruolo@example.test', true FROM t_mondo m, t_tipo t;
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, istanza_utility_id, nominativo, email, is_default)
SELECT t.uno, m.cliente_soggetto_id, m.cliente_soggetto_ruolo_id, c.istanza_utility_id, 'pgTAP istanza', 'istanza@example.test', true
  FROM t_mondo m JOIN anagrafiche.clienti c ON c.id = m.cliente_id, t_tipo t;

SELECT pg_temp.processo();
SELECT is(pg_temp.destinatario(), 'istanza@example.test|1', '31) istanza, ruolo e soggetto hanno la mail: vince l''istanza');

SELECT pg_temp.operatore();
UPDATE anagrafiche.contatti SET email = NULL WHERE nominativo = 'pgTAP istanza'
   AND soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo);
SELECT pg_temp.processo();
SELECT is(pg_temp.destinatario(), 'ruolo@example.test|1', '32) l''istanza senza mail, dello stesso tipo: la mail del ruolo');

SELECT pg_temp.operatore();
UPDATE anagrafiche.contatti SET email = NULL, tipo_contatto_id = (SELECT altro FROM t_tipo) WHERE nominativo = 'pgTAP ruolo'
   AND soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo);
SELECT pg_temp.processo();
SELECT is(pg_temp.destinatario(), 'soggetto@example.test|1',
          '33) anche il ruolo senza mail, e di un tipo diverso: quella del soggetto');

SELECT pg_temp.operatore();
UPDATE anagrafiche.contatti SET email = NULL WHERE nominativo = 'pgTAP soggetto'
   AND soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo);
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, nominativo, email, is_default)
SELECT t.altro, m.cliente_soggetto_id, 'pgTAP non predefinito', 'altro@example.test', false FROM t_mondo m, t_tipo t;
CREATE TEMP TABLE t_non_predefinito AS
SELECT count(*) AS n FROM anagrafiche.contatti c
 WHERE c.nominativo = 'pgTAP non predefinito' AND NOT c.is_default AND c.email IS NOT NULL
   AND c.soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo);
GRANT SELECT ON t_non_predefinito TO PUBLIC;
SELECT pg_temp.processo();
SELECT is((SELECT n FROM t_non_predefinito) || ' ' || split_part(pg_temp.destinatario(), '|', 1), '1 -',
          '34) un non predefinito con la mail non si sceglie');
SELECT is(pg_temp.destinatario(), '-|1',
          '35) nessun predefinito con la mail: destinatario vuoto, e il lavoro c''e'' lo stesso');

SELECT * FROM finish();
ROLLBACK;
