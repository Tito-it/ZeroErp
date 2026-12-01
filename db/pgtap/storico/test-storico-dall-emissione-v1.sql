-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test fa DDL — una tabella nipote di prova in vendite con la
--   sua shadow e il suo trigger, e spegne per un caso il blocco delle righe fuori bozza
--   di vendite.ordini_righe —, e scrive una riga della matrice degli ordini (un ritorno
--   in bozza che nessuna matrice vera ammette). Tutto muore col ROLLBACK.
-- pgTAP test — lo storico dei documenti parte dall'emissione (classe E)
--   script.trgfn_storico_generic · dbops.fn_storico_appartenenze ·
--   dbops.fn_storico_emesso · dbops.fn_storico_segui_testata ·
--   script.fn_get_snapshot_as_of
--
-- La regola (guida storicizzazione-tabelle, «Un documento si storicizza
--   dall'emissione»): una tabella in classe E scrive una versione solo se il
--   documento era emesso o lo diventa. «Emesso» lo dice il vocabolario: per la
--   fattura il fiscale congelato (congela_fiscale), per gli altri ogni stato che
--   non e' l'iniziale. La testata che entra nell'emissione apre una versione per
--   se' e per ognuna delle sue righe, a ogni livello; quella che esce le chiude.
--   Una riga orfana (cancellazione a cascata) si scrive se l'archivio del padre si
--   chiude con una cancellazione. La lettura alla data, per una E, non ripiega
--   sulla riga di oggi.
--
-- ⭐ Il comportamento si prova su documenti COSTRUITI: ordini di vendita dal
--   builder (dbops.fn_pgtap_crea_ordine_con_righe), portati di stato dai verbi veri
--   (dbops.fn_pgtap_porta_a_stato), e una tabella nipote di prova sotto le righe.
--   ⚠️ Tutto succede in UNA transazione: CURRENT_TIMESTAMP e' lo stesso per ogni
--   versione, quindi i casi si leggono contando le versioni e il loro tipo, non
--   confrontando le date.
-- ⚠️ Il ritorno in bozza (emesso → bozza) nessuna matrice vera lo ammette: il test
--   aggiunge alla matrice degli ordini CONFERMATO → DRAFT, e lo percorre col verbo.
--
-- Elenco test (plan 22):
--   FORMA
--    1  : le tre funzioni del giro esistono
--    2  : ogni tabella E del registro risale a una testata del modello del documento
--    3  : gemello del 2: ci sono righe E con la loro appartenenza
--    4  : nessuna tabella E ha due appartenenze (una sola FK a cascata verso una E)
--   EMESSO, sui vocabolari veri
--    5  : la fattura EMESSA non e' emessa per lo storico, DEFINITIVA si' (congela_fiscale)
--    6  : l'ordine DRAFT no; CONFERMATO e ANNULLATO si'
--   L'ORDINE A: nascita, emissione, ritorno in bozza, riemissione, cancellazione
--    7  : bozza → bozza: niente versioni per testata, riga e nipote
--    8  : bozza → emesso: la testata ha UNA versione, aperta, tipo 1, emessa
--    9  : ...e la riga la sua, aperta, tipo 1 (D-E-8)
--   10  : ...e la nipote la sua, aperta, tipo 1 (D-E-8, a ogni livello)
--   11  : emesso → bozza: nessuna versione aperta su testata, riga, nipote
--   12  : in bozza la riga cambia e non scrive niente
--   13  : riemissione: una versione aperta per testata, riga e nipote
--   14  : ...e quella della riga porta il cambio fatto in bozza
--   15  : riga cancellata a documento emesso: la riga scrive la cancellazione
--   16  : ...e la nipote orfana pure, perche' l'archivio del padre si chiude con una
--         cancellazione (D-E-7)
--   L'ORDINE B: tornato in bozza, poi la riga cancellata
--   17  : la riga non scrive la cancellazione (era bozza), e la nipote orfana tace:
--         l'archivio del padre c'e', ma non si chiude con una cancellazione (D-E-7)
--   L'ORDINE C: mai emesso
--   18  : la riga cancellata in bozza e la sua nipote non lasciano niente
--   19  : bozza → annullato: la testata lascia una versione (D-E-4)
--   L'ORDINE D: vuoto, in bozza, cancellato
--   20  : la cancellazione di una bozza non lascia niente
--   LA LETTURA ALLA DATA (D-E-10)
--   21  : un documento in bozza, senza versioni: NULL, non la riga di oggi
--   22  : una tabella C senza versioni: la riga di oggi, come sempre
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto e' quello dell'azienda costruita qui sotto,
--   su cui il builder crea gli ordini.

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- Canale dblink spento: gli audit dei verbi devono morire col ROLLBACK.
SET LOCAL myapp.log_with_dblink = 'off';

-- ============================================================
-- FORMA
-- ============================================================
SELECT ok(to_regprocedure('dbops.fn_storico_appartenenze()') IS NOT NULL
          AND to_regprocedure('dbops.fn_storico_emesso(regclass, jsonb, integer)') IS NOT NULL
          AND to_regprocedure('dbops.fn_storico_segui_testata(regclass, text[], boolean, integer)') IS NOT NULL,
          '1. le tre funzioni del giro esistono');

-- Una tabella E e' una testata del modello, oppure ha UNA appartenenza che risale a
-- una testata. Si risale per catena (le nipoti puntano a una riga).
SELECT is((WITH RECURSIVE e AS (
               SELECT s.table_name::regclass AS tab
                 FROM config.storico_set_storicizza s
                WHERE s.classe = 'E' AND to_regclass(s.table_name) IS NOT NULL),
           su(tab, cima, passi) AS (
               SELECT e.tab, e.tab, 0 FROM e
               UNION ALL
               SELECT su.tab, a.padre, su.passi + 1
                 FROM su JOIN dbops.fn_storico_appartenenze() a ON a.figlia = su.cima
                WHERE su.passi < 8)
           SELECT string_agg(e.tab::text, ', ' ORDER BY e.tab::text)
             FROM e
            WHERE NOT EXISTS (SELECT 1 FROM su
                               WHERE su.tab = e.tab
                                 AND EXISTS (SELECT 1 FROM script.fn_doc_stato_modello(su.cima)))),
          NULL,
          '2. ogni tabella E del registro risale a una testata del modello del documento');

SELECT cmp_ok((SELECT count(*) FROM dbops.fn_storico_appartenenze()), '>', 0::bigint,
              '3. gemello del 2: ci sono righe E con la loro appartenenza');

SELECT is((SELECT string_agg(figlia::text, ', ') FROM (
             SELECT a.figlia FROM dbops.fn_storico_appartenenze() a
              GROUP BY a.figlia HAVING count(*) > 1) d),
          NULL,
          '4. nessuna tabella E ha due appartenenze');

-- ============================================================
-- EMESSO, sui vocabolari veri
-- ============================================================
SELECT ok(dbops.fn_storico_emesso('vendite.fatture',
             jsonb_build_object('stato_doc_fiscale_id',
                 (SELECT id FROM config.stati_doc_fiscale WHERE codice_interno = 'EMESSA'))) IS FALSE
          AND dbops.fn_storico_emesso('vendite.fatture',
             jsonb_build_object('stato_doc_fiscale_id',
                 (SELECT id FROM config.stati_doc_fiscale WHERE codice_interno = 'DEFINITIVA'))) IS TRUE,
          '5. la fattura EMESSA non e'' emessa per lo storico, DEFINITIVA si'' (congela_fiscale)');

SELECT ok(dbops.fn_storico_emesso('vendite.ordini', jsonb_build_object('stato_doc_ordine_id',
              (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'DRAFT'))) IS FALSE
          AND dbops.fn_storico_emesso('vendite.ordini', jsonb_build_object('stato_doc_ordine_id',
              (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'CONFERMATO'))) IS TRUE
          AND dbops.fn_storico_emesso('vendite.ordini', jsonb_build_object('stato_doc_ordine_id',
              (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'ANNULLATO'))) IS TRUE,
          '6. l''ordine DRAFT no; CONFERMATO e ANNULLATO si''');

-- ============================================================
-- Il mondo: un'azienda col suo operatore, la nipote di prova, il ritorno in bozza
-- ============================================================
CREATE TEMP TABLE _mondo ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondo));

-- La nipote: una tabella sotto le righe d'ordine, a cascata, in classe E.
CREATE TABLE vendite.zz_pgtap_e_nipote (
    id               bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ordini_riga_id   bigint NOT NULL REFERENCES vendite.ordini_righe (id) ON DELETE CASCADE,
    nota             text,
    data_insert      timestamptz NOT NULL DEFAULT now()
);
INSERT INTO dbops.storico_scope_policy (id, schema_tabella, nome_tabella, modo, colonna, padre_schema, padre_tabella, ragione)
VALUES (900201, 'vendite', 'zz_pgtap_e_nipote', 'PADRE', 'ordini_riga_id', 'vendite', 'ordini_righe', NULL);
INSERT INTO config.storico_set_storicizza (table_name, classe) VALUES ('vendite.zz_pgtap_e_nipote', 'E');
SELECT dbops.fn_ensure_storico_table('vendite', 'zz_pgtap_e_nipote', 'zz_pgtap_e_nipote_id', false, false);
CREATE TRIGGER trg_zz_pgtap_e_nipote_z90_storico_upd_dlt AFTER UPDATE OR DELETE ON vendite.zz_pgtap_e_nipote
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_e_nipote_id');

-- Il ritorno in bozza dell'ordine, che nessuna matrice vera ammette.
INSERT INTO config.transizioni_stati_ordini (stato_da_id, stato_a_id, meta)
SELECT (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'CONFERMATO'),
       (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'DRAFT'),
       t.meta
  FROM config.transizioni_stati_ordini t
 WHERE t.stato_da_id = (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'DRAFT')
   AND t.stato_a_id  = (SELECT id FROM config.stati_doc_ordini WHERE codice_interno = 'CONFERMATO');

-- Quattro ordini in bozza, ciascuno con la sua riga (D senza) e la nipote.
CREATE TEMP TABLE _doc (lato text PRIMARY KEY, ordine_id bigint, riga_id bigint, nipote_id bigint) ON COMMIT DROP;
INSERT INTO _doc (lato, ordine_id, riga_id)
SELECT l, o.ordine_id, o.ordine_riga_id
  FROM unnest(ARRAY['A', 'B', 'C', 'E']) l
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_ordine_con_righe('storico dall''emissione ' || l, 'DRAFT') o;
INSERT INTO _doc (lato, ordine_id)
SELECT 'D', o.ordine_id FROM dbops.fn_pgtap_crea_ordine('storico dall''emissione D', 'DRAFT') o;
WITH n AS (
    INSERT INTO vendite.zz_pgtap_e_nipote (ordini_riga_id, nota)
    SELECT d.riga_id, 'nipote ' || d.lato FROM _doc d WHERE d.riga_id IS NOT NULL
    RETURNING id, ordini_riga_id)
UPDATE _doc d SET nipote_id = n.id FROM n WHERE n.ordini_riga_id = d.riga_id;

-- Le versioni di un ordine, della sua riga, della sua nipote: (totali, aperte, tipo 1, tipo 3).
CREATE FUNCTION pg_temp.versioni(p_lato text, p_chi text)
RETURNS integer[] LANGUAGE sql AS $$
    SELECT ARRAY[count(*), count(*) FILTER (WHERE v.valid_to IS NULL),
                 count(*) FILTER (WHERE v.tipo_operazione = 1),
                 count(*) FILTER (WHERE v.tipo_operazione = 3)]::integer[]
      FROM _doc d
      JOIN LATERAL (
          SELECT s.valid_to, s.tipo_operazione FROM storico.ordini s
           WHERE p_chi = 'testata' AND s.ordini_id = d.ordine_id AND s.origine_schema = 'vendite'
          UNION ALL
          SELECT s.valid_to, s.tipo_operazione FROM storico.ordini_righe s
           WHERE p_chi = 'riga' AND s.ordini_righe_id = d.riga_id AND s.origine_schema = 'vendite'
          UNION ALL
          SELECT s.valid_to, s.tipo_operazione FROM storico.zz_pgtap_e_nipote s
           WHERE p_chi = 'nipote' AND s.zz_pgtap_e_nipote_id = d.nipote_id) v ON true
     WHERE d.lato = p_lato
$$;

-- ============================================================
-- L'ORDINE A
-- ============================================================
UPDATE vendite.ordini_righe SET descrizione = coalesce(descrizione, '') || ' (in bozza)'
 WHERE id = (SELECT riga_id FROM _doc WHERE lato = 'A');
UPDATE vendite.zz_pgtap_e_nipote SET nota = nota || ' (in bozza)'
 WHERE id = (SELECT nipote_id FROM _doc WHERE lato = 'A');

SELECT is(ARRAY[pg_temp.versioni('A', 'testata'), pg_temp.versioni('A', 'riga'), pg_temp.versioni('A', 'nipote')],
          ARRAY[ARRAY[0,0,0,0], ARRAY[0,0,0,0], ARRAY[0,0,0,0]],
          '7. bozza → bozza: niente versioni per testata, riga e nipote');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'A'), 'CONFERMATO');

SELECT ok(pg_temp.versioni('A', 'testata') = ARRAY[1,1,1,0]
          AND (SELECT dbops.fn_storico_emesso('vendite.ordini', s.snapshot)
                 FROM storico.ordini s
                WHERE s.ordini_id = (SELECT ordine_id FROM _doc WHERE lato = 'A') AND s.valid_to IS NULL),
          '8. bozza → emesso: la testata ha una versione, aperta, tipo 1, emessa');
SELECT is(pg_temp.versioni('A', 'riga'), ARRAY[1,1,1,0],
          '9. ...e la riga la sua, aperta, tipo 1 (D-E-8)');
SELECT is(pg_temp.versioni('A', 'nipote'), ARRAY[1,1,1,0],
          '10. ...e la nipote la sua, aperta, tipo 1 (D-E-8, a ogni livello)');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'A'), 'DRAFT');

SELECT is(ARRAY[(pg_temp.versioni('A', 'testata'))[2], (pg_temp.versioni('A', 'riga'))[2], (pg_temp.versioni('A', 'nipote'))[2]],
          ARRAY[0, 0, 0],
          '11. emesso → bozza: nessuna versione aperta su testata, riga, nipote');

UPDATE vendite.ordini_righe SET descrizione = coalesce(descrizione, '') || ' (nel vuoto)'
 WHERE id = (SELECT riga_id FROM _doc WHERE lato = 'A');

SELECT is((pg_temp.versioni('A', 'riga'))[1], 1,
          '12. in bozza la riga cambia e non scrive niente');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'A'), 'CONFERMATO');

SELECT is(ARRAY[(pg_temp.versioni('A', 'testata'))[2], (pg_temp.versioni('A', 'riga'))[2], (pg_temp.versioni('A', 'nipote'))[2]],
          ARRAY[1, 1, 1],
          '13. riemissione: una versione aperta per testata, riga e nipote');
SELECT ok((SELECT s.snapshot ->> 'descrizione' FROM storico.ordini_righe s
            WHERE s.ordini_righe_id = (SELECT riga_id FROM _doc WHERE lato = 'A') AND s.valid_to IS NULL)
          LIKE '%(nel vuoto)',
          '14. ...e quella della riga porta il cambio fatto in bozza');

-- La riga di un documento emesso non si cancella (il blocco fuori bozza e quello
-- della cancellazione): il caso si costruisce spegnendoli, per il solo storico.
ALTER TABLE vendite.ordini_righe DISABLE TRIGGER trg_ordini_righe_a05_doc_righe_lock_fuori_bozza_ins_upd_dlt;
ALTER TABLE vendite.ordini_righe DISABLE TRIGGER trg_ordini_righe_a10_block_dlt;
DELETE FROM vendite.ordini_righe WHERE id = (SELECT riga_id FROM _doc WHERE lato = 'A');
ALTER TABLE vendite.ordini_righe ENABLE TRIGGER trg_ordini_righe_a05_doc_righe_lock_fuori_bozza_ins_upd_dlt;
ALTER TABLE vendite.ordini_righe ENABLE TRIGGER trg_ordini_righe_a10_block_dlt;

SELECT is((pg_temp.versioni('A', 'riga'))[4], 1,
          '15. riga cancellata a documento emesso: la riga scrive la cancellazione');
SELECT is((pg_temp.versioni('A', 'nipote'))[4], 1,
          '16. ...e la nipote orfana pure: l''archivio del padre si chiude con una cancellazione (D-E-7)');

-- ============================================================
-- L'ORDINE B: emesso, tornato in bozza, la riga cancellata
-- ============================================================
SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'B'), 'CONFERMATO');
SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'B'), 'DRAFT');
DELETE FROM vendite.ordini_righe WHERE id = (SELECT riga_id FROM _doc WHERE lato = 'B');

SELECT is(ARRAY[pg_temp.versioni('B', 'riga'), pg_temp.versioni('B', 'nipote')],
          ARRAY[ARRAY[1,0,1,0], ARRAY[1,0,1,0]],
          '17. tornato in bozza, la riga cancellata non scrive e la nipote orfana tace (D-E-7)');

-- ============================================================
-- L'ORDINE C: mai emesso
-- ============================================================
DELETE FROM vendite.ordini_righe WHERE id = (SELECT riga_id FROM _doc WHERE lato = 'C');

SELECT is(ARRAY[pg_temp.versioni('C', 'riga'), pg_temp.versioni('C', 'nipote')],
          ARRAY[ARRAY[0,0,0,0], ARRAY[0,0,0,0]],
          '18. la riga cancellata in bozza e la sua nipote non lasciano niente');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.ordini', (SELECT ordine_id FROM _doc WHERE lato = 'C'), 'ANNULLATO');

SELECT is(pg_temp.versioni('C', 'testata'), ARRAY[1,1,1,0],
          '19. bozza → annullato: la testata lascia una versione (D-E-4)');

-- ============================================================
-- L'ORDINE D: vuoto, in bozza, cancellato
-- ============================================================
DELETE FROM vendite.ordini WHERE id = (SELECT ordine_id FROM _doc WHERE lato = 'D');

SELECT is(pg_temp.versioni('D', 'testata'), ARRAY[0,0,0,0],
          '20. la cancellazione di una bozza non lascia niente');

-- ============================================================
-- LA LETTURA ALLA DATA (D-E-10)
-- ============================================================
SELECT is(script.fn_get_snapshot_as_of('vendite', 'ordini', (SELECT ordine_id FROM _doc WHERE lato = 'E')::text,
                                       'ordini_id', now()),
          NULL,
          '21. un documento in bozza, senza versioni: NULL, non la riga di oggi');

CREATE TABLE vendite.zz_pgtap_c_madre (id bigint PRIMARY KEY, nota text);
INSERT INTO config.storico_set_storicizza (table_name, classe) VALUES ('vendite.zz_pgtap_c_madre', 'C');
SELECT dbops.fn_ensure_storico_table('vendite', 'zz_pgtap_c_madre', 'zz_pgtap_c_madre_id', false, false);
INSERT INTO vendite.zz_pgtap_c_madre VALUES (1, 'di oggi');

SELECT is(script.fn_get_snapshot_as_of('vendite', 'zz_pgtap_c_madre', '1', 'zz_pgtap_c_madre_id', now()) ->> 'nota',
          'di oggi',
          '22. una tabella C senza versioni: la riga di oggi, come sempre');

SELECT * FROM finish();
ROLLBACK;
