-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il caso di comportamento scrive una riga di catalogo (config.lingue)
--   con un UPDATE diretto: l'applicazione la scrive solo dal verbo del pannello, e qui si
--   prova il trigger dello storico, non il verbo.
-- pgtap-contesto: escluso — discende dal marcatore qui sopra.
--
-- Test: le tabelle del pannello di configurazione hanno lo storico continuo
--   config.tabelle_gestibili (pannello = true), config.storico_set_storicizza,
--   dbops.storico_scope_policy; le colonne di audit di 20261129-67 e -68.
--   Brief: brief-db-storico-continuo-versioni-e-tabelle (blocco B, D-S-12, D-S-13).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - un catalogo che l'utente modifica dal pannello e' un dato deciso: e' nel
--     registro dello storico, classe C (continuo), e la sua mappa dello scope e'
--     dichiarata;
--   - la versione dice chi e quando: la tabella ha le colonne di audit;
--   - dopo il giro delle automazioni ha la sua tabella di storico e il trigger;
--   - un cambio lascia la versione, un salvataggio identico no.
--
-- Elenco test (plan 7):
--   1) il presidio non gira a vuoto: il pannello ha tabelle
--   2) ogni tabella del pannello e' nel registro dello storico, classe C
--   3) ogni tabella del pannello ha la sua riga nella mappa dello scope
--   4) ogni tabella del pannello ha le quattro colonne di audit
--   5) ogni tabella del pannello ha la tabella di storico e il trigger dello storico
--   6) config.lingue: due cambi lasciano la versione di partenza e due versioni
--   7) config.lingue: un salvataggio identico non ne aggiunge
--
-- ⚠️ I test 2-5 sono presidi sulla regola (D-S-13): una tabella che entra nel pannello
--   entra anche nel registro, nella mappa e, se non le ha, prende le colonne di
--   audit. Il test 5 dipende dal giro delle automazioni (ci_apply; su sviluppo
--   db-ci-apply dopo il migrate): prima di quel giro e' rosso per costruzione.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

CREATE TEMP TABLE _p AS
SELECT g.schema_tabella, g.nome_tabella, g.schema_tabella || '.' || g.nome_tabella AS fq
  FROM config.tabelle_gestibili g
 WHERE g.pannello;

-- 1) Il presidio non gira a vuoto
SELECT ok((SELECT count(*) FROM _p) > 0,
    '1) il pannello ha tabelle: i presidi hanno qualcosa da guardare');

-- 2) Nel registro, classe C
SELECT is(
    (SELECT string_agg(p.fq || COALESCE(' (' || s.classe || ')', ' (assente)'), ', ' ORDER BY p.fq)
       FROM _p p
       LEFT JOIN config.storico_set_storicizza s ON s.table_name = p.fq
      WHERE s.classe IS DISTINCT FROM 'C'),
    NULL,
    '2) ogni tabella del pannello e'' nel registro dello storico, classe C'
);

-- 3) Nella mappa dello scope
SELECT is(
    (SELECT string_agg(p.fq, ', ' ORDER BY p.fq)
       FROM _p p
      WHERE NOT EXISTS (SELECT 1 FROM dbops.storico_scope_policy m
                         WHERE m.schema_tabella = p.schema_tabella AND m.nome_tabella = p.nome_tabella)),
    NULL,
    '3) ogni tabella del pannello ha la sua riga in dbops.storico_scope_policy'
);

-- 4) Le colonne di audit
SELECT is(
    (SELECT string_agg(p.fq, ', ' ORDER BY p.fq)
       FROM _p p
      WHERE (SELECT count(*)
               FROM pg_attribute a
              WHERE a.attrelid = to_regclass(p.fq)
                AND a.attname IN ('data_insert', 'user_insert', 'data_update', 'user_update')
                AND a.attnum > 0 AND NOT a.attisdropped) <> 4),
    NULL,
    '4) ogni tabella del pannello ha data_insert, user_insert, data_update, user_update'
);

-- 5) Tabella di storico e trigger
SELECT is(
    (SELECT string_agg(p.fq, ', ' ORDER BY p.fq)
       FROM _p p
      WHERE to_regclass('storico.' || p.nome_tabella) IS NULL
         OR NOT EXISTS (SELECT 1 FROM pg_trigger t
                         WHERE t.tgrelid = to_regclass(p.fq)
                           AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
                           AND NOT t.tgisinternal)),
    NULL,
    '5) ogni tabella del pannello ha la tabella di storico e il trigger dello storico (dopo il giro delle automazioni)'
);

-- 6-7) Il comportamento, su un catalogo vero
CREATE TEMP TABLE _l AS
WITH ins AS (
    INSERT INTO config.lingue (codice_iso, descrizione, descrizione_locale)
    VALUES ('zz', 'pgTAP storico pannello', 'pgTAP')
    RETURNING id)
SELECT id FROM ins;

UPDATE config.lingue SET descrizione = 'pgTAP storico pannello 1' WHERE id = (SELECT id FROM _l);
UPDATE config.lingue SET descrizione = 'pgTAP storico pannello 2' WHERE id = (SELECT id FROM _l);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.lingue h
      WHERE h.lingue_id = (SELECT id FROM _l) AND h.origine_schema = 'config'),
    '1,2,2',
    '6) config.lingue: due cambi lasciano la versione di partenza e due versioni'
);

UPDATE config.lingue SET descrizione = descrizione, attivo = attivo WHERE id = (SELECT id FROM _l);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.lingue h
      WHERE h.lingue_id = (SELECT id FROM _l) AND h.origine_schema = 'config'),
    '1,2,2',
    '7) config.lingue: un salvataggio identico non aggiunge versioni'
);

SELECT * FROM finish();
ROLLBACK;
