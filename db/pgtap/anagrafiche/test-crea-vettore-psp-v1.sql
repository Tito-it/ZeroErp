-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Come nascono il vettore e il PSP, e il building block comune:
--   anagrafiche.fn_crea_specializzazione_ruolo  (20261128-54)
--   anagrafiche.fn_crea_fornitore, involucro    (20261128-55)
--   anagrafiche.fn_crea_vettore                 (20261128-56)
--   anagrafiche.fn_crea_psp                     (20261128-57)
--   anagrafiche.vw_vettori_dettaglio, vw_psp_dettaglio (20261128-58, -59)
--   il ritiro di trgfn_vettori_normalize        (20261128-53)
--   ix_psp_codice_trgm                          (20261128-52)
--   Brief: brief-db-revisione-anagrafiche §31.5 (T13, D-T13-3 … -9).
--
-- ⭐ Il caso si COSTRUISCE: soggetti PG e PF dai builder, un ruolo VT gia'
--   presente senza la sua riga. Il requisito degli indirizzi del vettore lo
--   scrive il test (nel seed VT non ne ha): un tipo ammesso e uno obbligatorio,
--   perche' la copia dell'obbligatorio si eserciti invece di passare a vuoto.
-- ⭐ Come nel test del fornitore, le scritture girano DEFERRED (la completezza
--   del ruolo e' un guard differito) e il test 9 chiude la finestra: e' il commit.
-- ⭐ La regressione del fornitore sul building block sta nel suo pgTAP
--   (test-fn-crea-fornitore-v1), che resta com'e'.
--
-- Elenco test (plan 22):
--   forma
--    1) le quattro funzioni sono INVOKER
--    2) le tre madri passano dal building block
--   il vettore
--    3) nasce col ruolo VT e la riga accesa, con la descrizione data
--    4) il codice lo genera il trigger
--    5) il ruolo e' utilizzabile (vw_soggetti_ruoli_stato)
--    6) un ruolo VT gia' presente senza riga: la madre lo riusa
--    7) l'indirizzo passato c'e' ...
--    8) ... e il tipo obbligatorio del requisito e' copiato dal primo
--    9) ... e la completezza del ruolo regge al controllo (il commit)
--   il PSP
--   10) nasce col ruolo PSP e la riga accesa
--   11) il codice dato si scrive, in maiuscolo
--   i rifiuti
--   12) una chiave fuori elenco (attivo): E_CAMPO_NON_AMMESSO
--   13) la descrizione assente: la rifiuta il NOT NULL (23502)
--   14) un secondo vettore sullo stesso soggetto: uq_vettori_ruolo
--   15) un secondo PSP sullo stesso soggetto: uq_psp_ruolo
--   16) un PSP su una persona fisica: E_RUOLO_NATURA_NON_AMMESSA
--   17) soggetto NULL: E_SCRIPT_CHIAMATA_NON_VALIDA
--   18) il building block senza tabella: E_SCRIPT_CHIAMATA_NON_VALIDA
--   le viste e la simmetria delle tabelle
--   19) vw_vettori_dettaglio: il vettore col suo soggetto
--   20) vw_psp_dettaglio: il PSP nuovo ha zero canali accesi
--   21) la normalizzazione vuota dei vettori non c'e' piu'
--   22) il codice del PSP ha l'indice trigram
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL DEFERRED;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(22);


-- Il requisito del vettore, costruito: SPED ammesso, POSTA obbligatorio.
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'VT');
INSERT INTO config.tipi_ruolo_tipi_indirizzo (id, tipo_ruolo_id, tipo_indirizzo_id, obbligatorio, attivo)
SELECT (SELECT COALESCE(max(m.id), 0) FROM config.tipi_ruolo_tipi_indirizzo m)
       + row_number() OVER (ORDER BY ti.codice_interno),
       tr.id, ti.id, ti.codice_interno = 'POSTA', true
  FROM config.tipi_ruoli tr, config.tipi_indirizzi ti
 WHERE tr.codice_interno = 'VT' AND ti.codice_interno IN ('SPED', 'POSTA');

CREATE TEMP TABLE t_ti AS
SELECT (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'SPED')  AS sped,
       (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'POSTA') AS posta;

CREATE TEMP TABLE t_s AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Vettore madre pgTAP')    AS s_vt,
       dbops.fn_pgtap_crea_soggetto_pg('Vettore ruolo pgTAP')    AS s_vt_ruolo,
       dbops.fn_pgtap_crea_soggetto_pg('PSP madre pgTAP')        AS s_psp,
       dbops.fn_pgtap_crea_soggetto_pg('Senza descrizione pgTAP') AS s_altro,
       dbops.fn_pgtap_crea_soggetto_pf('PSP persona pgTAP')      AS s_pf;

-- Il ruolo VT gia' presente, senza la riga di vettori (builder).
CREATE TEMP TABLE t_sr AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(s.s_vt_ruolo, 'VT') AS sr_id FROM t_s s;

-- ⚠️ DEFERRED qui, dopo i builder: dbops.fn_pgtap_crea_soggetto_ruolo chiude
--   la sua finestra e rimette i vincoli IMMEDIATE.
SET CONSTRAINTS ALL DEFERRED;

CREATE TEMP TABLE t_v1 AS
SELECT v.*
  FROM t_s s, t_ti t,
       anagrafiche.fn_crea_vettore(
           s.s_vt,
           '{"descrizione": "Trasporti pgTAP"}'::jsonb,
           NULL,
           jsonb_build_array(jsonb_build_object(
               'tipo_indirizzo_id', t.sped,
               'indirizzo_libero',  'Via Vettori pgTAP 7',
               'stato_id',          1)
               || (SELECT jsonb_strip_nulls(to_jsonb(frm)) FROM dbops.fn_pgtap_indirizzo_libero_forma(1) frm))) v;

CREATE TEMP TABLE t_v2 AS
SELECT v.*
  FROM t_s s,
       anagrafiche.fn_crea_vettore(s.s_vt_ruolo, '{"descrizione": "Vettore sul ruolo pgTAP"}'::jsonb) v;

CREATE TEMP TABLE t_p1 AS
SELECT p.*
  FROM t_s s,
       anagrafiche.fn_crea_psp(s.s_psp, '{"codice": "pgt-psp-1", "descrizione": "Pagamenti pgTAP"}'::jsonb) p;

-- ============================================================
-- Forma
-- ============================================================
SELECT is(
    (SELECT count(*)::integer FROM pg_proc p
      WHERE p.oid IN ('anagrafiche.fn_crea_specializzazione_ruolo(uuid, character varying, regclass, jsonb, text[], jsonb, jsonb, jsonb, text)'::regprocedure,
                      'anagrafiche.fn_crea_fornitore(uuid, jsonb, jsonb, jsonb)'::regprocedure,
                      'anagrafiche.fn_crea_vettore(uuid, jsonb, jsonb, jsonb)'::regprocedure,
                      'anagrafiche.fn_crea_psp(uuid, jsonb, jsonb, jsonb)'::regprocedure)
        AND NOT p.prosecdef),
    4,
    '1. il building block e le tre madri sono INVOKER');

SELECT is(
    (SELECT COALESCE(array_agg(f ORDER BY f), '{}'::text[])
       FROM unnest(ARRAY['anagrafiche.fn_crea_fornitore(uuid, jsonb, jsonb, jsonb)',
                         'anagrafiche.fn_crea_vettore(uuid, jsonb, jsonb, jsonb)',
                         'anagrafiche.fn_crea_psp(uuid, jsonb, jsonb, jsonb)']) AS f
      WHERE pg_get_functiondef(f::regprocedure) !~ 'anagrafiche\.fn_crea_specializzazione_ruolo\('),
    '{}'::text[],
    '2. le tre madri passano dal building block (nessuna ricopia i passi)');

-- ============================================================
-- Il vettore
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s|%s', v.soggetto_ruolo_id = t.soggetto_ruolo_id, tr.codice_interno,
                   v.attivo, v.descrizione)
       FROM t_v1 t
       JOIN anagrafiche.vettori v         ON v.id = t.vettore_id
       JOIN anagrafiche.soggetti_ruoli sr ON sr.id = t.soggetto_ruolo_id
       JOIN config.tipi_ruoli tr          ON tr.id = sr.tipo_ruolo_id
       JOIN t_s s                         ON s.s_vt = sr.soggetto_id),
    't|VT|t|Trasporti pgTAP',   -- format() di un boolean: t
    '3. il vettore nasce col ruolo VT e la riga accesa, con la descrizione data');

SELECT ok(
    (SELECT NULLIF(btrim(v.codice), '') IS NOT NULL
       FROM t_v1 t JOIN anagrafiche.vettori v ON v.id = t.vettore_id),
    '4. il codice del vettore lo genera il trigger');

SELECT is(
    (SELECT st.utilizzabile
       FROM t_v1 t JOIN anagrafiche.vw_soggetti_ruoli_stato st ON st.soggetto_ruolo_id = t.soggetto_ruolo_id),
    true,
    '5. il ruolo del vettore nuovo e'' utilizzabile');

SELECT is(
    (SELECT t.soggetto_ruolo_id FROM t_v2 t),
    (SELECT r.sr_id FROM t_sr r),
    '6. un ruolo VT gia'' presente senza riga: la madre lo riusa');

SELECT is(
    (SELECT count(*)::integer
       FROM t_v1 t, t_ti ti, anagrafiche.indirizzi i
      WHERE i.soggetto_ruolo_id = t.soggetto_ruolo_id
        AND i.istanza_utility_id IS NULL
        AND i.tipo_indirizzo_id = ti.sped),
    1,
    '7. l''indirizzo passato (SPED) c''e''');

SELECT is(
    (SELECT count(*)::integer
       FROM t_v1 t, t_ti ti, anagrafiche.indirizzi i
      WHERE i.soggetto_ruolo_id = t.soggetto_ruolo_id
        AND i.istanza_utility_id IS NULL
        AND i.tipo_indirizzo_id = ti.posta),
    1,
    '8. ... e il tipo obbligatorio del requisito (POSTA) e'' copiato dal primo');

SELECT lives_ok(
    $$SET CONSTRAINTS ALL IMMEDIATE$$,
    '9. ... e la completezza del ruolo regge al controllo (il commit)');

-- I rifiuti creano un ruolo prima di fallire: la finestra si riapre.
SET CONSTRAINTS ALL DEFERRED;

-- ============================================================
-- Il PSP
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s', tr.codice_interno, p.attivo, p.descrizione)
       FROM t_p1 t
       JOIN anagrafiche.psp p             ON p.id = t.psp_id
       JOIN anagrafiche.soggetti_ruoli sr ON sr.id = t.soggetto_ruolo_id
       JOIN config.tipi_ruoli tr          ON tr.id = sr.tipo_ruolo_id),
    'PSP|t|Pagamenti pgTAP',
    '10. il PSP nasce col ruolo PSP e la riga accesa');

SELECT is(
    (SELECT p.codice::text FROM t_p1 t JOIN anagrafiche.psp p ON p.id = t.psp_id),
    'PGT-PSP-1',
    '11. il codice dato si scrive, in maiuscolo');

-- ============================================================
-- I rifiuti
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_vettore(
        (SELECT s_altro FROM t_s), '{"descrizione": "x", "attivo": false}'::jsonb)$$),
    'E_CAMPO_NON_AMMESSO',
    '12. una chiave fuori elenco (attivo): E_CAMPO_NON_AMMESSO');

SELECT throws_ok(
    $$SELECT * FROM anagrafiche.fn_crea_vettore((SELECT s_altro FROM t_s))$$,
    '23502',
    NULL,
    '13. la descrizione assente: la rifiuta il NOT NULL');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_vettore(
        (SELECT s_vt FROM t_s), '{"descrizione": "Doppio"}'::jsonb)$$),
    'uq_vettori_ruolo',
    '14. un secondo vettore sullo stesso soggetto: uq_vettori_ruolo');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_psp(
        (SELECT s_psp FROM t_s), '{"descrizione": "Doppio"}'::jsonb)$$),
    'uq_psp_ruolo',
    '15. un secondo PSP sullo stesso soggetto: uq_psp_ruolo');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_psp(
        (SELECT s_pf FROM t_s), '{"descrizione": "PSP persona"}'::jsonb)$$),
    'E_RUOLO_NATURA_NON_AMMESSA',
    '16. un PSP su una persona fisica: E_RUOLO_NATURA_NON_AMMESSA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_vettore(NULL)$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '17. soggetto NULL: E_SCRIPT_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_specializzazione_ruolo(
        (SELECT s_altro FROM t_s), 'VT', NULL, '{}'::jsonb, ARRAY['descrizione'], NULL, NULL, '[]'::jsonb,
        'pgtap')$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '18. il building block senza tabella: E_SCRIPT_CHIAMATA_NON_VALIDA');

-- ============================================================
-- Le viste e la simmetria delle tabelle
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', d.descrizione, d.ragione_sociale_completa IS NOT NULL)
       FROM t_v1 t JOIN anagrafiche.vw_vettori_dettaglio d ON d.id = t.vettore_id),
    'Trasporti pgTAP|t',
    '19. vw_vettori_dettaglio: il vettore col suo soggetto');

SELECT is(
    (SELECT d.canali_attivi::integer
       FROM t_p1 t JOIN anagrafiche.vw_psp_dettaglio d ON d.id = t.psp_id),
    0,
    '20. vw_psp_dettaglio: il PSP nuovo ha zero canali accesi');

SELECT hasnt_function('anagrafiche', 'trgfn_vettori_normalize',
    '21. la normalizzazione vuota dei vettori non c''e'' piu''');

SELECT has_index('anagrafiche', 'psp', 'ix_psp_codice_trgm',
    '22. il codice del PSP ha l''indice trigram, come vettori e fornitori');

SELECT * FROM finish();

ROLLBACK;
