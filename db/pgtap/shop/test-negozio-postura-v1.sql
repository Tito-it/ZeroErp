-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la postura del negozio dell'area clienti. L'applicazione legge le
--   tabelle del negozio e non le scrive; le funzioni interne non le esegue.
-- Oggetti: le nove tabelle di v_tabelle_sola_lettura_app e le ventinove funzioni
--   di v_fn_riservate che sono del negozio e dell'area clienti
--   (90_end/20261229-36, 20261230-13, 20261230-37).
-- Brief: brief-negozio-area-clienti §3.3, §3.8 (caso 17); §9 (R-11, R-13, R-14);
--   brief-area-clienti-fatture-e-saldi §10.6.
--
-- ⭐ E' il pgTAP di postura delle tre sedi di linee-guida-sql §11.8 (il forward,
--   il loop 20260205-41, il provisioning): i due elenchi sono gli stessi.
-- ⭐ Il cliente dell'area clienti e' una veste dentro la sessione
--   dell'applicazione: quello che l'applicazione non scrive, non lo scrive
--   nemmeno lui. Per questo il caso 17 si prova sul ruolo e non sulla veste.
-- ⭐ Interne sono le funzioni che l'app raggiunge solo dai verbi SECURITY
--   DEFINER: ricevono il cliente gia' deciso, e chiamate da sole risponderebbero
--   per un cliente passato a mano.
-- ⭐ Controprove: restano dell'app le funzioni lette da una vista
--   security_invoker o chiamate da un verbo INVOKER; chiuse, spegnerebbero la
--   vista o il verbo per tutti.
-- ⭐ has_table_privilege e has_function_privilege interrogano il ruolo
--   nominato, non quello connesso: il test dice lo stesso come app e come
--   proprietario.
--
-- Elenco test (plan 50):
--   1-7)   la tabella: l'app la legge, non la inserisce, non la aggiorna, non
--          la cancella
--   8-27)  la funzione interna non e' eseguibile da zeroerp_app ne' da PUBLIC
--   28-35) controprova: la funzione e' dell'app, non di PUBLIC
--   36)    i verbi e le letture del cliente sono dell'app, non di PUBLIC
--   37)    shop.consegne_abituali: l'app la legge e non la scrive
--   38-40) le tre funzioni interne della consegna abituale e del PDF
--   41)    shop.fatture_mail_richieste: l'app la legge e non la scrive
--   42-47) le sei funzioni interne delle fatture dell'area clienti
--   48)    le letture e il verbo delle fatture sono dell'app, non di PUBLIC
--   49)    shop.fn_invio_lavoro, ricreata, resta dell'app e non di PUBLIC
--   50)    shop.fn_stampa_scaricabile, ricreata, resta riservata
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(50);

-- 'lettura|inserimento|aggiornamento|cancellazione' di una tabella, per l'app.
CREATE OR REPLACE FUNCTION pg_temp.scrivibile(p regclass) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', has_table_privilege('zeroerp_app', p, 'SELECT'),
                                 has_table_privilege('zeroerp_app', p, 'INSERT'),
                                 has_table_privilege('zeroerp_app', p, 'UPDATE'),
                                 has_table_privilege('zeroerp_app', p, 'DELETE'))
$$;

-- 'app|public' di una firma: t/f per ciascuno.
CREATE OR REPLACE FUNCTION pg_temp.eseguibile(p regprocedure) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s', has_function_privilege('zeroerp_app', p, 'EXECUTE'),
                           has_function_privilege('public', p, 'EXECUTE'))
$$;

SELECT is(pg_temp.scrivibile('shop.categorie'), 't|f|f|f',
          '1) shop.categorie: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('shop.articoli_vendibili'), 't|f|f|f',
          '2) shop.articoli_vendibili: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('shop.articoli_vendibili_categorie'), 't|f|f|f',
          '3) shop.articoli_vendibili_categorie: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('shop.carrelli'), 't|f|f|f',
          '4) shop.carrelli: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('shop.carrelli_righe'), 't|f|f|f',
          '5) shop.carrelli_righe: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('catalogo.articoli_immagini'), 't|f|f|f',
          '6) catalogo.articoli_immagini: l''app la legge e non la scrive');
SELECT is(pg_temp.scrivibile('config.articoli_immagini_formati'), 't|f|f|f',
          '7) config.articoli_immagini_formati: l''app la legge e non la scrive');

SELECT is(pg_temp.eseguibile('shop.fn_negozio_aperto(bigint)'),
          'f|f', '8) fn_negozio_aperto: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_cliente_contesto(bigint)'),
          'f|f', '9) fn_cliente_contesto: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_cliente_di_sessione(bigint, text, boolean)'),
          'f|f', '10) fn_cliente_di_sessione: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_articoli_in_vista(bigint, integer, uuid)'),
          'f|f', '11) fn_articoli_in_vista: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_articolo_in_vista(bigint, integer, uuid)'),
          'f|f', '12) fn_articolo_in_vista: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_unita_vendita(uuid, date)'),
          'f|f', '13) fn_unita_vendita: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_prezzo(uuid, bigint, bigint, integer, bigint, bigint, uuid, boolean, date)'),
          'f|f', '14) fn_prezzo: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_indirizzi_consegna_candidati(bigint, uuid, bigint)'),
          'f|f', '15) fn_indirizzi_consegna_candidati: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_carrello_righe_calcolate(bigint, bigint, integer, bigint, bigint, uuid, date)'),
          'f|f', '16) fn_carrello_righe_calcolate: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_check_carrello_confermabile(text[], boolean)'),
          'f|f', '17) fn_check_carrello_confermabile: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_carrello_componi(bigint, text)'),
          'f|f', '18) fn_carrello_componi: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_ordini_del_cliente(text, bigint)'),
          'f|f', '19) fn_ordini_del_cliente: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_ordine_componi(text, bigint)'),
          'f|f', '20) fn_ordine_componi: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_carrello_aperto_blocca(bigint, boolean)'),
          'f|f', '21) fn_carrello_aperto_blocca: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_guard_scrittura_negozio(text)'),
          'f|f', '22) fn_guard_scrittura_negozio: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_guard_azienda_negozio(integer, bigint, text)'),
          'f|f', '23) fn_guard_azienda_negozio: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_richiesta_prezzo_blocca(bigint)'),
          'f|f', '24) fn_richiesta_prezzo_blocca: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('script.fn_veste_cliente_su_emittente(bigint)'),
          'f|f', '25) fn_veste_cliente_su_emittente: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_guard_processo_invio(text)'),
          'f|f', '26) fn_guard_processo_invio: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_invio_blocca(text, bigint, integer, text)'),
          'f|f', '27) fn_invio_blocca: ne'' dell''app ne'' di PUBLIC');

SELECT is(pg_temp.eseguibile('shop.fn_check_richiesta_prezzo_decidibile(bigint)'),
          't|f', '28) controprova: shop.fn_check_richiesta_prezzo_decidibile e'' dell''app, perche'' la legge shop.vw_richieste_prezzo_azioni');
SELECT is(pg_temp.eseguibile('shop.fn_check_avviso_prezzo_ripartibile(bigint)'),
          't|f', '29) controprova: shop.fn_check_avviso_prezzo_ripartibile e'' dell''app, perche'' la legge shop.vw_richieste_prezzo_azioni');
SELECT is(pg_temp.eseguibile('shop.fn_check_conferma_mail_ripartibile(bigint)'),
          't|f', '30) controprova: shop.fn_check_conferma_mail_ripartibile e'' dell''app, perche'' la legge shop.vw_ordini_conferma_mail_azioni');
SELECT is(pg_temp.eseguibile('shop.fn_stato_invio(character varying, bigint)'),
          't|f', '31) controprova: shop.fn_stato_invio e'' dell''app, perche'' la leggono le due viste delle azioni');
SELECT is(pg_temp.eseguibile('vendite.fn_check_ordine_vendita_confermabile(bigint)'),
          't|f', '32) controprova: vendite.fn_check_ordine_vendita_confermabile e'' dell''app, perche'' la legge vendite.vw_ordini_vendita_azioni');
SELECT is(pg_temp.eseguibile('vendite.fn_check_ddt_vendita_confermabile(bigint)'),
          't|f', '33) controprova: vendite.fn_check_ddt_vendita_confermabile e'' dell''app, perche'' la legge vendite.vw_ddt_vendita_azioni');
SELECT is(pg_temp.eseguibile('config.fn_email_guard_autore(integer)'),
          't|f', '34) controprova: config.fn_email_guard_autore e'' dell''app, perche'' la chiamano i verbi INVOKER della bozza');
SELECT is(pg_temp.eseguibile('catalogo.fn_articolo_contenuti_blocca(uuid, text)'),
          't|f', '35) controprova: catalogo.fn_articolo_contenuti_blocca e'' dell''app, perche'' la chiamano i verbi INVOKER dei testi');

SELECT is(
    (SELECT string_agg(pg_temp.eseguibile(f::regprocedure), ' ' ORDER BY f)
       FROM unnest(ARRAY['shop.fn_clienti_negozio()', 'shop.fn_catalogo(bigint, text, bigint, integer, integer)',
                         'shop.fn_carrello(bigint)', 'shop.fn_carrello_metti(bigint, uuid, bigint, numeric)',
                         'shop.fn_carrello_conferma(bigint, bigint, integer, numeric)',
                         'shop.fn_ordini(integer, integer, date, date)', 'shop.fn_ordine(bigint)',
                         'shop.fn_immagine(bigint, bigint)', 'shop.fn_forniture()',
                         'shop.fn_consegna_abituale_scegli(bigint, text, bigint)',
                         'shop.fn_ordine_pdf(bigint)', 'shop.fn_fattura_pdf(bigint)']) f),
    't|f t|f t|f t|f t|f t|f t|f t|f t|f t|f t|f t|f',
    '36) i verbi e le letture del cliente sono dell''app, non di PUBLIC');

SELECT is(pg_temp.scrivibile('shop.consegne_abituali'), 't|f|f|f',
          '37) shop.consegne_abituali: l''app la legge e non la scrive');
SELECT is(pg_temp.eseguibile('shop.fn_consegna_abituale(bigint)'),
          'f|f', '38) fn_consegna_abituale: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_forniture_del_cliente(text, bigint)'),
          'f|f', '39) fn_forniture_del_cliente: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_stampa_scaricabile(character varying, bigint, character varying)'),
          'f|f', '40) fn_stampa_scaricabile: ne'' dell''app ne'' di PUBLIC');

-- Le fatture dell'area clienti
SELECT is(pg_temp.scrivibile('shop.fatture_mail_richieste'), 't|f|f|f',
          '41) shop.fatture_mail_richieste: l''app la legge e non la scrive');
SELECT is(pg_temp.eseguibile('shop.fn_stato_pagamento(numeric, numeric)'),
          'f|f', '42) fn_stato_pagamento: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_fatture_rate(bigint[])'),
          'f|f', '43) fn_fatture_rate: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_fatture_del_cliente(text, bigint)'),
          'f|f', '44) fn_fatture_del_cliente: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_check_fattura_mail_richiedibile(bigint)'),
          'f|f', '45) fn_check_fattura_mail_richiedibile: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_fattura_mail_stato(bigint)'),
          'f|f', '46) fn_fattura_mail_stato: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_fattura_componi(jsonb, boolean)'),
          'f|f', '47) fn_fattura_componi: ne'' dell''app ne'' di PUBLIC');
SELECT is(
    (SELECT string_agg(pg_temp.eseguibile(f::regprocedure), ' ' ORDER BY f)
       FROM unnest(ARRAY['shop.fn_fatture_totali()', 'shop.fn_fatture(integer, integer, text, date, date)',
                         'shop.fn_fattura(bigint)', 'shop.fn_fattura_chiedi_mail(bigint)']) f),
    't|f t|f t|f t|f',
    '48) le letture e il verbo delle fatture sono dell''app, non di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_invio_lavoro(integer)'),
          't|f', '49) shop.fn_invio_lavoro, ricreata, resta dell''app e non di PUBLIC');
SELECT is(pg_temp.eseguibile('shop.fn_stampa_scaricabile(character varying, bigint, character varying)'),
          'f|f', '50) shop.fn_stampa_scaricabile, ricreata, resta riservata');

SELECT * FROM finish();
ROLLBACK;
