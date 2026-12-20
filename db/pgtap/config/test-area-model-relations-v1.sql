-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture fabbrica oggetti nel catalogo dei permessi e collauda col
--   DML diretto le FK, i vincoli e il guard delle relazioni: le due tabelle le scrive solo il
--   seed, e per l'app sono in sola lettura (la postura la prova, come app,
--   config/test-porta-override-permessi-v1).
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: le relazioni padre/figlio fra gli oggetti del catalogo dei permessi
--   (config.area_model_relations).
-- Riferimento: brief-db-be-fe-permessi-sotto-oggetti §5.3 e §5.5 (D-SO-1 b, D-SO-2 B,
--   D-SO-10 a, D-SO-11); changeSet 00_schema/config/20261211-01 e -02,
--   20_code/config/20261211-03, 80_data/changelog/20261211-08.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - padre e figlio sono a catalogo, non riservati e della stessa area, all'INSERT, in
--     modifica e anche quando a cambiare e' il catalogo;
--   - un figlio puo' avere piu' padri, e un padre piu' figli;
--   - i livelli sono due: chi e' figlio non e' padre, da tutti e due i lati;
--   - una relazione non cambia il livello di nessuno: un padre BLOCCATO lascia il figlio
--     al livello della sua area.
--
-- ⚠️ Nessun caso «due emittenti»: il catalogo e' globale, senza RLS.
-- Gli oggetti dei casi 1-21 sono COSTRUITI (app_label 'pgtap_rel'). Il caso 22 e' il contratto del
--   seed: nomina le relazioni che il software vuole, e non ne conta altre.
--
-- Elenco test (plan 22):
--   a catalogo, non riservati, stessa area
--    1) una relazione fra due oggetti della stessa area: passa
--    2) lo stesso figlio sotto un secondo padre: passa
--    3) il padre fuori catalogo: 23503 sulla FK del padre
--    4) il figlio fuori catalogo: 23503 sulla FK del figlio
--    5) il padre riservato: 23503
--    6) il figlio riservato: 23503
--    7) riservato scritto da chi inserisce: 428C9
--    8) aree diverse, con l'area del padre: 23503 sulla FK del figlio
--    9) aree diverse, con l'area del figlio: 23503 sulla FK del padre
--   la coppia
--   10) un oggetto padre di se stesso: 23514
--   11) la stessa coppia due volte: 23505
--   i due livelli
--   12) un figlio che diventa padre: E_OGGETTO_PADRE_E_FIGLIO
--   13) un padre che diventa figlio: E_OGGETTO_PADRE_E_FIGLIO
--   14) la frase nomina l'oggetto che farebbe le due parti
--   15) due righe nella stessa istruzione che fanno tre livelli: rifiutate
--   16) in modifica il guard vale come all'inserimento
--   17) in modifica una relazione si gira: la riga non si confronta con se stessa
--   il catalogo che cambia sotto una relazione
--   18) un oggetto con relazioni esce dal catalogo: 23503
--   19) un oggetto con relazioni diventa riservato: 23503
--   20) un oggetto con relazioni cambia area: 23503
--   il padre raggruppa, non limita
--   21) il padre BLOCCATO e il figlio senza override: il figlio resta al livello dell'area
--   il seed
--   22) indirizzo, contatto e conto bancario sotto soggetto, cliente, fornitore, reseller e vettore
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE _e ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _e));
END $ctx$;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- Due aree attive, e gli oggetti di fixture: sei in area_1, uno in area_2, uno riservato.
CREATE TEMP TABLE _a ON COMMIT DROP AS
SELECT (SELECT af.id FROM config.aree_funzionali af WHERE af.schema_db = 'anagrafiche') AS area_1,
       (SELECT af.id FROM config.aree_funzionali af WHERE af.schema_db = 'pagamenti')   AS area_2;

INSERT INTO config.area_model_overrides (app_label, model_name, area_id, riservato)
SELECT 'pgtap_rel', o.nome, CASE WHEN o.altra_area THEN a.area_2 ELSE a.area_1 END, o.riservato
  FROM _a a,
       (VALUES ('padre_1', false, false), ('padre_2', false, false), ('figlio', false, false),
               ('terzo', false, false), ('solo_1', false, false), ('solo_2', false, false),
               ('altrove', true, false), ('kernel', false, true)) o(nome, altra_area, riservato);

-- L'istruzione che lega due oggetti di fixture, nell'area 1 o nella 2.
CREATE FUNCTION pg_temp.lega(
    p_padre  config.area_model_relations.padre_model_name%TYPE,
    p_figlio config.area_model_relations.figlio_model_name%TYPE,
    p_area   text DEFAULT 'area_1'  -- il nome di una colonna di _a
) RETURNS text LANGUAGE sql AS $f$
  SELECT format('INSERT INTO config.area_model_relations
                        (padre_app_label, padre_model_name, figlio_app_label, figlio_model_name, area_id)
                 SELECT ''pgtap_rel'', %L, ''pgtap_rel'', %L, a.%I FROM _a a', p_padre, p_figlio, p_area);
$f$;

-- Il vincolo che ha rifiutato un'istruzione: lo SQLSTATE da solo non dice quale delle due FK.
CREATE FUNCTION pg_temp.vincolo(p_sql text) RETURNS text LANGUAGE plpgsql AS $f$
DECLARE
    v_stato   text;  -- diagnostica dell'errore: nessuna colonna
    v_vincolo text;  -- idem
BEGIN
    EXECUTE p_sql;
    RETURN 'nessun errore';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_stato = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME;
    RETURN v_stato || '|' || v_vincolo;
END $f$;

-- ============================================================
-- 1-9 A catalogo, non riservati, stessa area
-- ============================================================
SELECT lives_ok(pg_temp.lega('padre_1', 'figlio'),
  '1) una relazione fra due oggetti della stessa area: passa');

SELECT lives_ok(pg_temp.lega('padre_2', 'figlio'),
  '2) ⭐ lo stesso figlio sotto un secondo padre: passa');

SELECT is(pg_temp.vincolo(pg_temp.lega('fuori_catalogo', 'terzo')),
  '23503|fk_area_model_relations_padre',
  '3) il padre fuori catalogo: rifiutato dalla FK del padre');

SELECT is(pg_temp.vincolo(pg_temp.lega('padre_1', 'fuori_catalogo')),
  '23503|fk_area_model_relations_figlio',
  '4) il figlio fuori catalogo: rifiutato dalla FK del figlio');

SELECT is(pg_temp.vincolo(pg_temp.lega('kernel', 'terzo')),
  '23503|fk_area_model_relations_padre',
  '5) il padre riservato: rifiutato');

SELECT is(pg_temp.vincolo(pg_temp.lega('padre_1', 'kernel')),
  '23503|fk_area_model_relations_figlio',
  '6) il figlio riservato: rifiutato');

SELECT throws_ok(
  $q$INSERT INTO config.area_model_relations
            (padre_app_label, padre_model_name, figlio_app_label, figlio_model_name, area_id, riservato)
     SELECT 'pgtap_rel', 'kernel', 'pgtap_rel', 'terzo', a.area_1, true FROM _a a$q$,
  '428C9', NULL,
  '7) riservato scritto da chi inserisce: la colonna e'' generata');

SELECT is(pg_temp.vincolo(pg_temp.lega('padre_1', 'altrove', 'area_1')),
  '23503|fk_area_model_relations_figlio',
  '8) ⭐ aree diverse, con l''area del padre: rifiutata dalla FK del figlio');

SELECT is(pg_temp.vincolo(pg_temp.lega('padre_1', 'altrove', 'area_2')),
  '23503|fk_area_model_relations_padre',
  '9) ⭐ aree diverse, con l''area del figlio: rifiutata dalla FK del padre');

-- ============================================================
-- 10-11 La coppia
-- ============================================================
SELECT is(pg_temp.vincolo(pg_temp.lega('solo_1', 'solo_1')),
  '23514|chk_area_model_relations_padre_diverso_da_figlio',
  '10) un oggetto padre di se stesso: rifiutato');

SELECT is(pg_temp.vincolo(pg_temp.lega('padre_1', 'figlio')),
  '23505|uq_area_model_relations_padre_figlio',
  '11) la stessa coppia due volte: rifiutata');

-- ============================================================
-- 12-17 I due livelli
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.lega('figlio', 'terzo')),
  'E_OGGETTO_PADRE_E_FIGLIO',
  '12) ⭐ un figlio che diventa padre: rifiutato');

SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.lega('terzo', 'padre_1')),
  'E_OGGETTO_PADRE_E_FIGLIO',
  '13) ⭐ un padre che diventa figlio: rifiutato');

SELECT throws_like(pg_temp.lega('terzo', 'padre_1'),
  '%pgtap_rel.padre_1%padre e figlio%',
  '14) la frase nomina l''oggetto che farebbe le due parti');

SELECT is(dbops.fn_pgtap_codice_errore(
  $q$INSERT INTO config.area_model_relations
            (padre_app_label, padre_model_name, figlio_app_label, figlio_model_name, area_id)
     SELECT 'pgtap_rel', v.padre, 'pgtap_rel', v.figlio, a.area_1
       FROM _a a, (VALUES ('solo_1', 'solo_2'), ('solo_2', 'terzo')) v(padre, figlio)$q$),
  'E_OGGETTO_PADRE_E_FIGLIO',
  '15) due righe nella stessa istruzione che fanno tre livelli: rifiutate');

DO $fx$ BEGIN EXECUTE pg_temp.lega('solo_1', 'solo_2'); END $fx$;

SELECT is(dbops.fn_pgtap_codice_errore(
  $q$UPDATE config.area_model_relations SET figlio_model_name = 'padre_1'
      WHERE padre_app_label = 'pgtap_rel' AND padre_model_name = 'solo_1'$q$),
  'E_OGGETTO_PADRE_E_FIGLIO',
  '16) in modifica il guard vale come all''inserimento');

SELECT lives_ok(
  $q$UPDATE config.area_model_relations SET padre_model_name = 'solo_2', figlio_model_name = 'solo_1'
      WHERE padre_app_label = 'pgtap_rel' AND padre_model_name = 'solo_1'$q$,
  '17) ⭐ in modifica una relazione si gira: la riga non si confronta con se stessa');

-- ============================================================
-- 18-20 Il catalogo che cambia sotto una relazione
-- ============================================================
SELECT throws_ok(
  $q$DELETE FROM config.area_model_overrides WHERE app_label = 'pgtap_rel' AND model_name = 'figlio'$q$,
  '23503', NULL,
  '18) un oggetto con relazioni esce dal catalogo: fermo sulla FK');

SELECT throws_ok(
  $q$UPDATE config.area_model_overrides SET riservato = true
      WHERE app_label = 'pgtap_rel' AND model_name = 'padre_1'$q$,
  '23503', NULL,
  '19) un oggetto con relazioni diventa riservato: fermo sulla FK');

SELECT throws_ok(
  $q$UPDATE config.area_model_overrides SET area_id = (SELECT area_2 FROM _a)
      WHERE app_label = 'pgtap_rel' AND model_name = 'figlio'$q$,
  '23503', NULL,
  '20) ⭐ un oggetto con relazioni cambia area: fermo sulla FK');

-- ============================================================
-- 21 Il padre raggruppa, non limita
-- ============================================================
INSERT INTO config.user_override_aree (auth_user_id, area_id, livello, motivo)
SELECT e.auth_user_id, a.area_1, 'TUTTO', 'Fixture pgTAP' FROM _e e, _a a
ON CONFLICT (auth_user_id, area_id) DO UPDATE SET livello = EXCLUDED.livello;

INSERT INTO config.user_override_oggetti (auth_user_id, app_label, model_name, livello, motivo)
SELECT e.auth_user_id, 'pgtap_rel', p.nome, 'BLOCCATO', 'Fixture pgTAP'
  FROM _e e, (VALUES ('padre_1'), ('padre_2')) p(nome);

SELECT is(
  (SELECT script.fn_resolve_livello_oggetto(e.auth_user_id, 'pgtap_rel', 'padre_1', 'anagrafiche')::text || '|' ||
          script.fn_resolve_livello_oggetto(e.auth_user_id, 'pgtap_rel', 'figlio', 'anagrafiche')::text
     FROM _e e),
  'BLOCCATO|TUTTO',
  '21) ⭐ i padri BLOCCATI e il figlio senza override: il figlio resta al livello dell''area');

-- ============================================================
-- 22 Il seed
-- ============================================================
SELECT is(
  (SELECT string_agg(x.figlio || ': ' || x.padri, ' | ' ORDER BY x.figlio)
     FROM (SELECT r.figlio_model_name AS figlio,
                  string_agg(r.padre_app_label || '.' || r.padre_model_name, ',' ORDER BY r.padre_model_name) AS padri
             FROM config.area_model_relations r
            WHERE r.figlio_app_label = 'anagrafiche'
              AND r.figlio_model_name IN ('indirizzo', 'contatto', 'conto_bancario')
            GROUP BY r.figlio_model_name) x),
  'contatto: anagrafiche.cliente,anagrafiche.fornitore,anagrafiche.reseller,anagrafiche.soggetto,anagrafiche.vettore | '
  'conto_bancario: anagrafiche.cliente,anagrafiche.fornitore,anagrafiche.reseller,anagrafiche.soggetto,anagrafiche.vettore | '
  'indirizzo: anagrafiche.cliente,anagrafiche.fornitore,anagrafiche.reseller,anagrafiche.soggetto,anagrafiche.vettore',
  '22) i tre sotto-oggetti di Anagrafiche, ognuno sotto il soggetto e i suoi ruoli');

SELECT * FROM finish();
ROLLBACK;
