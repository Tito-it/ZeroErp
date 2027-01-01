-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la fattura per mail, su richiesta del cliente dell'area clienti: il
--   verbo, che cosa lo ferma, e il terzo lavoro del processo delle mail.
-- Oggetti: shop.fatture_mail_richieste; shop.fn_fattura_chiedi_mail,
--   shop.fn_check_fattura_mail_richiedibile, shop.fn_fattura_mail_stato;
--   shop.fn_invio_lavoro, fn_invio_bozza, fn_invio_partito, fn_invio_fallito
--   (tipo FATTURA); shop.fn_stampa_scaricabile (documento_generato_id).
-- ChangeSet: 00_schema/shop/20261230-34; 20_code/shop/20261230-35, 20261230-36;
--   20_code/vendite/20261230-40 (il ramo dei legami della fattura).
-- Brief: brief-area-clienti-fatture-e-saldi §7, §10.6.
--
-- Gira come l'applicazione (runner di default). Il cliente e il suo conto li
-- costruisce dbops.fn_pgtap_crea_mondo_negozio; il processo e' l'utente tecnico
-- di invia_conferme_negozio. L'esito della posta lo scrive il test sulla
-- bozza: qui si prova chi lo LEGGE (shop.fn_stato_invio).
--
-- Le fatture: F_1 e F_2 del cliente, inviate; F_NON emessa e non inviata;
-- F_ALTRO di un altro cliente, inviata.
--
-- Elenco test (plan 29):
--   Che cosa ferma la richiesta
--    1) di un altro, non inviata, inesistente, senza id: E_FATTURA_NON_TROVATA
--    2) un operatore: E_FATTURA_NON_TROVATA
--    3) senza una stampa che esce: E_PORTALE_MAIL_SENZA_PDF, e la riga lo dice prima del clic
--    4) con la stampa ma senza un contatto con la mail: E_PORTALE_MAIL_SENZA_CONTATTO
--    5) con tutti e due: la riga dice che si puo' chiedere, e nessuna richiesta c'e'
--   La richiesta
--    6) il verbo rende lo stato: in corso, e non si puo' richiedere di nuovo
--    7) la riga scritta: da fare, della veste che ha chiesto, zero tentativi
--    7-bis) la richiesta e' un legame della fattura: un pezzo che la segue, e non ferma
--    8) la seconda richiesta mentre la prima e' aperta: E_PORTALE_MAIL_GIA_RICHIESTA
--    9) l'altra fattura si chiede lo stesso: la richiesta e' per fattura
--   10) il cliente non legge la tabella: lo stato gli arriva dalle letture
--   Il lavoro del processo
--   11) il lavoro porta la richiesta: fattura, numero, la stampa da allegare, il destinatario
--   12) una richiesta che non c'e': E_SHOP_INVIO_NON_TROVATO
--   13) la bozza si lega, e il lavoro la riporta: il giro dopo riparte da quella
--   14) un tentativo fallito: resta da fare, conta, scrive l'errore
--   15) per il cliente e' ancora in corso
--   16) confermata la bozza, «partito»: la riga e' in invio e l'errore si svuota
--   17) da li' il lavoro non la porta piu'
--   L'esito della posta
--   18) la posta non ha ancora spedito: in corso, e non si richiede
--   19) la posta ha spedito: inviata, con la data della richiesta, e si puo' richiedere
--   20) la seconda richiesta, dopo l'esito, nasce: due righe per la fattura
--   Il fallimento
--   21) finiti i tentativi il verbo rende FALLITA
--   22) il cliente legge FALLITA, e puo' riprovare subito
--   23) la nuova richiesta nasce, e il lavoro porta solo quella
--   A chi scrive la bozza
--   27) la bozza del processo scrive a chi il lavoro ha detto: il primo predefinito con una mail
--   28) la bozza di un operatore, sulla stessa stampa: il campo resta vuoto
--   La stampa non si produce
--   24) la stampa superata dopo la richiesta: il lavoro c'e', con la stampa vuota
--   Il catalogo
--   25) i tre codici E_PORTALE_MAIL_* sono a catalogo, ognuno col suo messaggio
--   26) il modello di mail PORTALE_FATTURA_RICHIESTA e' a catalogo, con le sue tre variabili
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(29);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_altro AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('fattura mail altro');
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('fattura mail');
GRANT SELECT ON t_mondo, t_altro TO PUBLIC;

-- L'utente tecnico del processo delle mail, per l'azienda del cliente.
CREATE TEMP TABLE t_tecnico (auth_user_id integer);
GRANT SELECT ON t_tecnico TO PUBLIC;
SET CONSTRAINTS ALL DEFERRED;
INSERT INTO t_tecnico
SELECT dbops.fn_pgtap_fixture_crea_utente_tecnico('invia_conferme_negozio', m.emittente_codice, NULL)
  FROM t_mondo m;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.processo() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_tecnico)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

CREATE TEMP TABLE t_doc (k text PRIMARY KEY, id bigint);
GRANT SELECT ON t_doc TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.doc(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT id FROM t_doc WHERE k = p_k $$;

DO $fx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_altro)); END $fx$;
INSERT INTO t_doc
SELECT 'F_ALTRO', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('mail altro', 'EMESSA', (SELECT billing_account_id FROM t_altro)) f;
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.doc('F_ALTRO')); END $fx$;

SELECT pg_temp.operatore();
INSERT INTO t_doc
SELECT 'F_1', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('mail uno', 'EMESSA', (SELECT billing_account_id FROM t_mondo)) f;
INSERT INTO t_doc
SELECT 'F_2', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('mail due', 'EMESSA', (SELECT billing_account_id FROM t_mondo)) f;
INSERT INTO t_doc
SELECT 'F_NON', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('mail non inviata', 'EMESSA', (SELECT billing_account_id FROM t_mondo)) f;
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.doc('F_1'));
    PERFORM dbops.fn_pgtap_fattura_inviata(pg_temp.doc('F_2'));
END $fx$;

-- Nessun contatto predefinito del cliente ha una mail: i casi la mettono quando serve.
UPDATE anagrafiche.contatti SET email = NULL
 WHERE soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo) AND is_default;

-- Quanti tentativi ammette il parametro, per l'azienda del cliente.
CREATE TEMP TABLE t_parametro AS
SELECT script.fn_get_parameter_full('SHOP_INVIO_MAX_TENTATIVI', m.emittente_fiscale_id)::integer AS massimo FROM t_mondo m;
GRANT SELECT ON t_parametro TO PUBLIC;

-- Le stampe delle fatture: K = quale, la stampa.
CREATE TEMP TABLE t_stampa (k text PRIMARY KEY, documento_generato_id bigint);
GRANT SELECT ON t_stampa TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.stampa(p_k text) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO t_stampa
    SELECT p_k, s.documento_generato_id
      FROM dbops.fn_pgtap_crea_stampa('FATTURA'::varchar, pg_temp.doc(p_k), NULL,
                                      (SELECT emittente_fiscale_id FROM t_mondo), 'FATTURA_VENDITA'::varchar) s
$$;

-- I quattro campi della mail come li legge il cliente, dal dettaglio:
-- 'si puo' chiedere|motivo|stato|ha una data'.
CREATE OR REPLACE FUNCTION pg_temp.mail(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', (f ->> 'mail_richiedibile')::boolean,
                  coalesce(replace(f ->> 'mail_motivo_key', 'portale.fatture.mail_reason.', ''), '-'),
                  f ->> 'mail_stato', (f ->> 'mail_data') IS NOT NULL)
      FROM (SELECT shop.fn_fattura(pg_temp.doc(p_k)) AS f) x
$$;

-- Le richieste di una fattura, come le legge l'operatore: 'stato:tentativi' dalla piu' vecchia.
CREATE OR REPLACE FUNCTION pg_temp.richieste(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s:%s', r.stato, r.tentativi), ',' ORDER BY r.id), '-')
      FROM shop.fatture_mail_richieste r
     WHERE r.fattura_id = pg_temp.doc(p_k)
$$;

-- L'ultima richiesta di una fattura.
CREATE OR REPLACE FUNCTION pg_temp.richiesta(p_k text) RETURNS bigint
LANGUAGE sql AS $$
    SELECT max(r.id) FROM shop.fatture_mail_richieste r WHERE r.fattura_id = pg_temp.doc(p_k)
$$;

-- Il lavoro FATTURA del processo per l'azienda del cliente:
-- 'chiave della fattura:tentativi:bozza', una voce per richiesta.
CREATE OR REPLACE FUNCTION pg_temp.lavoro() RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(format('%s:%s:%s', d.k, l.tentativi, coalesce(l.email_id::text, '-')), ',' ORDER BY d.k), '-')
      FROM shop.fn_invio_lavoro() l
      JOIN t_doc d ON d.id = l.fattura_id
     WHERE l.tipo = 'FATTURA'
$$;

-- Una bozza di mail per l'azienda del cliente, da chi e' in sessione.
CREATE TEMP TABLE t_bozza (giro integer PRIMARY KEY, email_id bigint);
GRANT SELECT ON t_bozza TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.bozza(p_giro integer) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO t_bozza
    SELECT p_giro, config.fn_email_bozza_crea(jsonb_build_object(
                       'ambito', 'OPERATORE', 'emittente_fiscale_id', m.emittente_fiscale_id,
                       'destinatario', 'cliente@example.test', 'oggetto', 'Fattura pgTAP',
                       'corpo_html', '<p>pgTAP</p>'))
      FROM t_mondo m
$$;

-- ============================================================
-- Che cosa ferma la richiesta
-- ============================================================
SELECT pg_temp.cliente();

SELECT is(
    (SELECT string_agg(pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', coalesce(v.id::text, 'NULL'))),
                       ' ' ORDER BY v.n)
       FROM (VALUES (1, pg_temp.doc('F_ALTRO')), (2, pg_temp.doc('F_NON')), (3, -1::bigint), (4, NULL::bigint)) AS v(n, id)),
    'E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA E_FATTURA_NON_TROVATA',
    '1) di un altro, non inviata, inesistente, senza id: E_FATTURA_NON_TROVATA, uguale');

SELECT pg_temp.operatore();
SELECT is(pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))),
          'E_FATTURA_NON_TROVATA', '2) un operatore: E_FATTURA_NON_TROVATA');

SELECT pg_temp.cliente();
SELECT is(
    pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))) || ' ' || pg_temp.mail('F_1'),
    'E_PORTALE_MAIL_SENZA_PDF f|senza_pdf|NESSUNA|f',
    '3) senza una stampa che esce: E_PORTALE_MAIL_SENZA_PDF, e la riga lo dice prima del clic');

SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.stampa('F_1'); PERFORM pg_temp.stampa('F_2'); END $fx$;

SELECT pg_temp.cliente();
SELECT is(
    pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))) || ' ' || pg_temp.mail('F_1'),
    'E_PORTALE_MAIL_SENZA_CONTATTO f|senza_contatto|NESSUNA|f',
    '4) con la stampa ma senza un contatto con la mail: E_PORTALE_MAIL_SENZA_CONTATTO');

SELECT pg_temp.operatore();
UPDATE anagrafiche.contatti SET nominativo = 'pgTAP soggetto', email = 'soggetto@example.test'
 WHERE soggetto_id = (SELECT cliente_soggetto_id FROM t_mondo) AND soggetto_ruolo_id IS NULL AND is_default;

SELECT pg_temp.cliente();
SELECT is(pg_temp.mail('F_1'), 't|-|NESSUNA|f',
          '5) con la stampa e il contatto: la riga dice che si puo'' chiedere, e nessuna richiesta c''e''');

-- ============================================================
-- La richiesta
-- ============================================================
CREATE TEMP TABLE t_esito AS
SELECT shop.fn_fattura_chiedi_mail(pg_temp.doc('F_1')) AS j;
GRANT SELECT ON t_esito TO PUBLIC;

SELECT is(
    (SELECT format('%s|%s|%s|%s|%s', (j ->> 'fattura_id')::bigint = pg_temp.doc('F_1'), j ->> 'mail_stato',
                   j ->> 'mail_richiedibile', j ->> 'mail_motivo_key', (j ->> 'mail_data') IS NOT NULL)
       FROM t_esito),
    't|IN_CORSO|false|portale.fatture.mail_reason.gia_richiesta|t',
    '6) il verbo rende lo stato: in corso, e non si puo'' richiedere di nuovo');

SELECT pg_temp.operatore();
SELECT is(
    (SELECT format('%s|%s|%s|%s', r.stato, r.tentativi, r.email_id IS NULL,
                   r.identita_digitale_id = (SELECT cliente_identita_id FROM t_mondo))
       FROM shop.fatture_mail_richieste r WHERE r.fattura_id = pg_temp.doc('F_1')),
    'DA_FARE|0|t|t',
    '7) la riga scritta: da fare, della veste che ha chiesto, zero tentativi, nessuna bozza');

-- Il tipo RICHIESTA_MAIL del vocabolario vendite.tipi_legami_fattura e il suo ramo
-- in vendite.fn_fatture_legami (20261230-40): l'operatore la legge fra i legami.
SELECT is(
    (SELECT string_agg(format('%s|%s|%s|%s|%s|%s', l.famiglia, l.chi_disfa, l.stato, l.ferma_pulizia, l.ferma_recupero,
                              l.record_id = (SELECT r.id FROM shop.fatture_mail_richieste r
                                              WHERE r.fattura_id = pg_temp.doc('F_1'))), ' ')
       FROM vendite.fn_fatture_legami(ARRAY[pg_temp.doc('F_1')]) l
      WHERE l.tipo = 'RICHIESTA_MAIL'),
    'PEZZO|FATTURA|DA_FARE|f|f|t',
    '7-bis) la richiesta e'' un legame della fattura: un pezzo che la segue, e non ferma');

SELECT pg_temp.cliente();
SELECT is(pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))),
          'E_PORTALE_MAIL_GIA_RICHIESTA',
          '8) la seconda richiesta mentre la prima e'' aperta: E_PORTALE_MAIL_GIA_RICHIESTA');

CREATE TEMP TABLE t_due AS
SELECT pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_2'))) AS esito;
GRANT SELECT ON t_due TO PUBLIC;
SELECT is((SELECT esito FROM t_due) || ' ' || pg_temp.mail('F_2'),
          'ok f|gia_richiesta|IN_CORSO|t',
          '9) l''altra fattura si chiede lo stesso: la richiesta e'' per fattura');

SELECT is((SELECT count(*) FROM shop.fatture_mail_richieste), 0::bigint,
          '10) il cliente non legge la tabella: lo stato gli arriva dalle letture');

-- ============================================================
-- Il lavoro del processo
-- ============================================================
SELECT pg_temp.processo();
SELECT is(
    (SELECT format('%s|%s|%s|%s|%s|%s', l.id = pg_temp.richiesta('F_1'), l.fattura_numero IS NOT NULL,
                   l.documento_generato_id = (SELECT documento_generato_id FROM t_stampa WHERE k = 'F_1'),
                   l.destinatario, l.emittente_fiscale_id = (SELECT emittente_fiscale_id FROM t_mondo),
                   l.cliente_id = (SELECT cliente_id FROM t_mondo))
       FROM shop.fn_invio_lavoro() l
      WHERE l.tipo = 'FATTURA' AND l.fattura_id = pg_temp.doc('F_1')),
    't|t|t|soggetto@example.test|t|t',
    '11) il lavoro porta la richiesta: fattura, numero, la stampa da allegare, il destinatario');

SELECT is(pg_temp.codice($$SELECT shop.fn_invio_fallito('FATTURA', -1, 'x')$$), 'E_SHOP_INVIO_NON_TROVATO',
          '12) una richiesta che non c''e'': E_SHOP_INVIO_NON_TROVATO');

DO $fx$ BEGIN
    PERFORM pg_temp.bozza(1);
    PERFORM shop.fn_invio_bozza('FATTURA', pg_temp.richiesta('F_1'), (SELECT email_id FROM t_bozza WHERE giro = 1));
END $fx$;
SELECT is(pg_temp.lavoro(), (SELECT format('F_1:0:%s,F_2:0:-', email_id) FROM t_bozza WHERE giro = 1),
          '13) la bozza si lega, e il lavoro la riporta: il giro dopo riparte da quella');

CREATE TEMP TABLE t_fallito AS
SELECT shop.fn_invio_fallito('FATTURA', pg_temp.richiesta('F_1'), 'pgTAP: la posta non risponde') AS stato;
GRANT SELECT ON t_fallito TO PUBLIC;
SELECT is(
    (SELECT stato FROM t_fallito)
    || '|' || (SELECT format('%s|%s', r.tentativi, r.ultimo_errore)
                 FROM shop.fatture_mail_richieste r WHERE r.id = pg_temp.richiesta('F_1')),
    'DA_FARE|1|pgTAP: la posta non risponde',
    '14) un tentativo fallito: resta da fare, conta, scrive l''errore');

SELECT pg_temp.cliente();
SELECT is(pg_temp.mail('F_1'), 'f|gia_richiesta|IN_CORSO|t', '15) per il cliente e'' ancora in corso');

SELECT pg_temp.processo();
CREATE TEMP TABLE t_partito AS
SELECT pg_temp.codice(format('SELECT config.fn_email_bozza_conferma(%s)', (SELECT email_id FROM t_bozza WHERE giro = 1)))
       || '|' || pg_temp.codice(format($$SELECT shop.fn_invio_partito('FATTURA', %s)$$, pg_temp.richiesta('F_1'))) AS esito;
GRANT SELECT ON t_partito TO PUBLIC;
SELECT is(
    (SELECT esito FROM t_partito)
    || '|' || (SELECT format('%s|%s', r.stato, r.ultimo_errore IS NULL)
                 FROM shop.fatture_mail_richieste r WHERE r.id = pg_temp.richiesta('F_1')),
    'ok|ok|IN_INVIO|t',
    '16) confermata la bozza, «partito»: la riga e'' in invio e l''errore si svuota');

SELECT is(pg_temp.lavoro(), 'F_2:0:-', '17) da li'' il lavoro non la porta piu''');

-- ============================================================
-- L'esito della posta
-- ============================================================
SELECT pg_temp.cliente();
SELECT is(pg_temp.mail('F_1') || ' ' || pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))),
          'f|gia_richiesta|IN_CORSO|t E_PORTALE_MAIL_GIA_RICHIESTA',
          '18) la posta non ha ancora spedito: in corso, e non si richiede');

SELECT pg_temp.processo();
UPDATE config.email_outbox SET stato = 'SENT' WHERE id = (SELECT email_id FROM t_bozza WHERE giro = 1);

SELECT pg_temp.cliente();
SELECT is(pg_temp.mail('F_1'), 't|-|INVIATA|t',
          '19) la posta ha spedito: inviata, con la data della richiesta, e si puo'' richiedere');

SELECT is(pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))), 'ok',
          '20) la seconda richiesta, dopo l''esito, nasce');

-- ============================================================
-- Il fallimento
-- ============================================================
SELECT pg_temp.processo();
CREATE TEMP TABLE t_falliti AS
SELECT g.n, shop.fn_invio_fallito('FATTURA', pg_temp.richiesta('F_1'), 'pgTAP: tentativo ' || g.n) AS stato
  FROM t_parametro p, generate_series(1, p.massimo) g(n);
GRANT SELECT ON t_falliti TO PUBLIC;

SELECT is((SELECT string_agg(DISTINCT f.stato, ',') FILTER (WHERE f.n < p.massimo)
                  || '→' || max(f.stato) FILTER (WHERE f.n = p.massimo)
             FROM t_falliti f, t_parametro p WHERE p.massimo > 1),
          'DA_FARE→FALLITA', '21) finiti i tentativi il verbo rende FALLITA');

SELECT pg_temp.cliente();
SELECT is(pg_temp.mail('F_1'), 't|-|FALLITA|t', '22) il cliente legge FALLITA, e puo'' riprovare subito');

CREATE TEMP TABLE t_riprova AS
SELECT pg_temp.codice(format('SELECT shop.fn_fattura_chiedi_mail(%s)', pg_temp.doc('F_1'))) AS esito;
GRANT SELECT ON t_riprova TO PUBLIC;

SELECT pg_temp.processo();
SELECT is((SELECT esito FROM t_riprova) || ' ' || pg_temp.richieste('F_1') || ' ' || pg_temp.lavoro(),
          (SELECT format('ok IN_INVIO:1,FALLITA:%s,DA_FARE:0 F_1:0:-,F_2:0:-', massimo) FROM t_parametro),
          '23) la nuova richiesta nasce, e il lavoro porta solo quella: tre righe per la fattura,
           e la prima tiene il tentativo fallito che aveva quando e'' partita');

-- ============================================================
-- A chi scrive la bozza
-- Il ruolo riceve un predefinito SENZA mail, dello stesso tipo di quello
-- del soggetto: per l'operatore vince lui, e il campo resta vuoto.
-- ============================================================
SELECT pg_temp.operatore();
INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
SELECT k.tipo_contatto_id, k.soggetto_id, m.cliente_soggetto_ruolo_id, 'pgTAP ruolo senza mail', NULL, true
  FROM t_mondo m
  JOIN anagrafiche.contatti k ON k.soggetto_id = m.cliente_soggetto_id
                             AND k.soggetto_ruolo_id IS NULL AND k.is_default;

SELECT pg_temp.processo();
CREATE TEMP TABLE t_bozza_doc (chi text PRIMARY KEY, esito text, email_id bigint);
GRANT SELECT ON t_bozza_doc TO PUBLIC;
CREATE OR REPLACE FUNCTION pg_temp.bozza_doc(p_chi text, p_ambito text) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO t_bozza_doc
    SELECT p_chi, 'ok', config.fn_email_bozza_da_documento(
                            (SELECT documento_generato_id FROM t_stampa WHERE k = 'F_1'),
                            p_ambito::varchar, 'Fattura pgTAP', '<p>pgTAP</p>')
$$;
-- Lo stesso ambito che usera' l'operatore al caso 28: a decidere e' chi scrive.
DO $fx$ BEGIN PERFORM pg_temp.bozza_doc('processo', 'OPERATORE'); END $fx$;

SELECT is(
    (SELECT b.esito || '|' || coalesce(o.destinatario, '-') FROM t_bozza_doc b
       LEFT JOIN config.email_outbox o ON o.id = b.email_id WHERE b.chi = 'processo')
    || '|' || (SELECT coalesce(l.destinatario, '-') FROM shop.fn_invio_lavoro() l
                WHERE l.tipo = 'FATTURA' AND l.fattura_id = pg_temp.doc('F_1')),
    'ok|soggetto@example.test|soggetto@example.test',
    '27) la bozza del processo scrive a chi il lavoro ha detto: il primo predefinito con una mail');

-- Un operatore costruito non ha azioni: quella di spedire gli si concede.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_concedi_azione((SELECT operatore_auth_user_id FROM t_mondo), 'invia_email'); END $fx$;
SELECT pg_temp.operatore();
DO $fx$ BEGIN PERFORM pg_temp.bozza_doc('operatore', 'OPERATORE'); END $fx$;
SELECT is(
    (SELECT b.esito || '|' || coalesce(o.destinatario, '-') FROM t_bozza_doc b
       LEFT JOIN config.email_outbox o ON o.id = b.email_id WHERE b.chi = 'operatore'),
    'ok|-',
    '28) la bozza di un operatore, stessa stampa e stesso ambito: il predefinito del ruolo non ha la mail, e il campo resta vuoto');

-- ============================================================
-- La stampa non si produce
-- ============================================================
SELECT pg_temp.operatore();
INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
SELECT s.documento_generato_id, 'SUPERATO', 'OK', '{"pgtap": true}'::jsonb FROM t_stampa s WHERE s.k = 'F_2';

SELECT pg_temp.processo();
SELECT is(
    (SELECT format('%s|%s', count(*), count(l.documento_generato_id))
       FROM shop.fn_invio_lavoro() l
      WHERE l.tipo = 'FATTURA' AND l.fattura_id = pg_temp.doc('F_2')),
    '1|0',
    '24) la stampa superata dopo la richiesta: il lavoro c''e'', con la stampa vuota');

-- ============================================================
-- Il catalogo
-- ============================================================
SELECT is(
    (SELECT string_agg(c.codice || ' ' || c.classe, ', ' ORDER BY c.codice)
       FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice IN ('E_PORTALE_MAIL_SENZA_PDF', 'E_PORTALE_MAIL_SENZA_CONTATTO', 'E_PORTALE_MAIL_GIA_RICHIESTA')
        AND NULLIF(btrim(m.messaggio), '') IS NOT NULL),
    'E_PORTALE_MAIL_GIA_RICHIESTA CONFLITTO_STATO, E_PORTALE_MAIL_SENZA_CONTATTO CONFLITTO_STATO, E_PORTALE_MAIL_SENZA_PDF CONFLITTO_STATO',
    '25) i tre codici E_PORTALE_MAIL_* sono a catalogo, ognuno col suo messaggio');

SELECT is(
    (SELECT format('%s|%s', t.attivo, t.variabili_disponibili::jsonb @> '["fattura_numero", "fattura_data", "azienda"]'::jsonb)
       FROM config.email_template t WHERE t.codice = 'PORTALE_FATTURA_RICHIESTA' AND t.lingua = 'it'),
    't|t',
    '26) il modello di mail PORTALE_FATTURA_RICHIESTA e'' a catalogo, con le sue tre variabili');

SELECT * FROM finish();
ROLLBACK;
