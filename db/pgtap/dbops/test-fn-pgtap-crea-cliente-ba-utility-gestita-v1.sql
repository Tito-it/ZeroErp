-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: l'azienda a cui nasce legato un billing account
--   (script.fn_get_ba_nuovo_emittente_sr_id, sede unica) e il cliente di prova
--   che nasce su un'utility che la sua azienda gestisce
--   (dbops.fn_pgtap_crea_cliente_ba).
--   Brief: brief-db-utility-gestite-dall-emittente §11.6 (Q-DB-4), §12.4 (D-U-16 a), §8-bis (U5).
--   ChangeSet: 20261128-01 (il BB), -02 (il trigger z90), -03 (la risoluzione del BA),
--   -04 (il builder).
-- ------------------------------------------------------------
-- Elenco test (plan 8):
--  Il building block
--   1) esiste, con la sua firma
--   2) il trigger z90 e la risoluzione del BA lo leggono, e non ricopiano piu' la
--      predefinita
--   3) in sessione risponde l'azienda di chi agisce
--   4) la risoluzione di un BA non collegato risponde come lui
--  Il builder
--   5) col terzo parametro, senza utility: l'unica utility che l'azienda gestisce,
--      diversa dalla prima a catalogo
--   6) senza terzo parametro: la stessa, con l'azienda di chi agisce, e il BA le e'
--      legato
--   7) un'azienda che non gestisce nessuna utility: errore del builder, prima del BA
--   8) con p_utility_id su un'utility non gestita decide il chiamante, e la FK lo
--      rifiuta
--
-- Scopo:
--  - format('%s', boolean) stampa t e f: le attese sono scritte cosi'.
--  - i casi si COSTRUISCONO: un'azienda nuova (gestisce ogni utility ammessa per
--    EF, dbops.fn_pgtap_crea_emittente_operatore) a cui si tolgono tutte le righe
--    tranne l'ultima utility ammessa per il cliente; una seconda azienda a cui si
--    tolgono tutte. Le righe si cancellano senza billing account ne' documenti.
--  - il test 5 pretende anche che l'utility scelta NON sia la prima a catalogo: e'
--    il caso che la scelta di prima sbagliava. Se il catalogo ha una sola utility
--    ammessa per EF e per il cliente il caso non si costruisce, e il test lo dice.
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE _mondo AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM _mondo)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- L'utility che l'azienda tiene: l'ultima, in ordine di catalogo, fra le gestite
-- ammesse per il cliente. Le altre righe si tolgono.
CREATE TEMP TABLE _u AS
SELECT max(a.utility_id) AS tenuta,
       min(a.utility_id) AS prima_gestita,
       (SELECT min(u.id) FROM config.utilities u) AS prima_a_catalogo
  FROM anagrafiche.fn_utilities_emittente((SELECT soggetto_ruolo_id FROM _mondo), 'CL') a
 WHERE a.gestita;

DELETE FROM anagrafiche.emittenti_fiscali_utilities r
 USING _mondo m, _u
 WHERE r.emittente_soggetto_ruolo_id = m.soggetto_ruolo_id
   AND r.utility_id <> _u.tenuta;

-- ============================================================
-- Il building block
-- ============================================================
SELECT has_function('script', 'fn_get_ba_nuovo_emittente_sr_id', ARRAY['text'],
  '1) script.fn_get_ba_nuovo_emittente_sr_id(text) esiste');

SELECT is(
  -- Il nome da pg_namespace, non da regprocedure::text: quello dipende dal
  -- search_path di chi legge. Il corpo di una plpgsql e di una sql a stringa e'
  -- il testo scritto, e nomina la funzione come l'ha scritta il changeSet.
  (SELECT string_agg(format('%I.%I %s %s', n.nspname, p.proname,
                            pg_get_functiondef(p.oid) ~ 'fn_get_ba_nuovo_emittente_sr_id',
                            -- la lettura della predefinita, «<alias>.is_default»: il
                            -- trigger nomina is_default anche nell'INSERT del collegamento
                            pg_get_functiondef(p.oid) ~ '\.is_default'), ' | ' ORDER BY n.nspname, p.proname)
     FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE p.oid IN ('anagrafiche.trgfn_billing_account_link_ef()'::regprocedure,
                    'script.fn_get_ba_emittente_sr_id(bigint)'::regprocedure)),
  'anagrafiche.trgfn_billing_account_link_ef t f | script.fn_get_ba_emittente_sr_id t f',
  '2) il trigger z90 e la risoluzione del BA leggono il BB, e la predefinita non e'' piu'' ricopiata');

SELECT is(
  script.fn_get_ba_nuovo_emittente_sr_id('presidio'),
  (SELECT soggetto_ruolo_id FROM _mondo),
  '3) in sessione: l''azienda di chi agisce');

SELECT is(
  script.fn_get_ba_emittente_sr_id(-1),
  script.fn_get_ba_nuovo_emittente_sr_id('presidio'),
  '4) un billing account non collegato si risolve come il BB');

-- ============================================================
-- Il builder
-- ============================================================
CREATE TEMP TABLE _ba1 AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('utility gestita 1', NULL,
                                             (SELECT soggetto_ruolo_id FROM _mondo));

SELECT is(
  (SELECT format('%s %s', b.utility_id = u.tenuta, b.utility_id <> u.prima_a_catalogo)
     FROM _ba1 b, _u u),
  't t',
  '5) col terzo parametro: l''unica utility che l''azienda gestisce, non la prima a catalogo');

CREATE TEMP TABLE _ba2 AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('utility gestita 2');

SELECT is(
  (SELECT format('%s %s', b.utility_id = u.tenuta,
                 script.fn_get_ba_emittente_sr_id(b.billing_account_id) = m.soggetto_ruolo_id)
     FROM _ba2 b, _u u, _mondo m),
  't t',
  '6) senza terzo parametro: la stessa utility, con l''azienda di chi agisce, e il BA le e'' legato');

CREATE TEMP TABLE _vuota AS
SELECT e.* FROM dbops.fn_pgtap_crea_emittente('PGTUGV') e;

DELETE FROM anagrafiche.emittenti_fiscali_utilities r
 USING _vuota v
 WHERE r.emittente_soggetto_ruolo_id = v.soggetto_ruolo_id;

SELECT throws_like(
  format($$SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('utility gestita 3', NULL, %s)$$,
         (SELECT soggetto_ruolo_id FROM _vuota)),
  '%non gestisce nessuna utility%',
  '7) un''azienda che non gestisce nessuna utility: errore del builder, prima del billing account');

SELECT throws_like(
  format($$SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('utility gestita 4', %s, %s)$$,
         (SELECT prima_gestita FROM _u), (SELECT soggetto_ruolo_id FROM _mondo)),
  '%fk_emittenti_fiscali_ba_utility_gestita%',
  '8) con p_utility_id non gestita decide il chiamante, e la FK lo rifiuta');

SELECT * FROM finish();

ROLLBACK;
