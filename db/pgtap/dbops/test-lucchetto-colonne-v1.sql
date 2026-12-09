-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test fa DDL (uno schema di prova con una tabella e un trigger di lock) e scrive nel registro dbops.lock_columns_conditional, che si scrive solo da migrazione
-- pgTAP test per Zero ERP
--
-- Il lucchetto di colonna di una riga in una sede sola: dbops.fn_lucchetto_colonne
-- (il lucchetto vivo della tabella piu' le regole condizionali che valgono per la
-- riga), letto dal form (dbops.fn_non_editable_fields) e dalle capability dei
-- documenti (script.fn_doc_testata_in_stato).
-- Dal 20261207-08 il lucchetto ha l'origine: dbops.fn_lucchetto_colonne_origine
-- da' le colonne con l'origine (LOCK col codice del trigger, REGOLA), e
-- fn_lucchetto_colonne ne e' la proiezione. Dal 20261207-09 il montaggio da solo
-- e' script.fn_doc_colonna_ferma_dal_montaggio, e la capability per colonna
-- (script.fn_doc_colonna_modificabile, che univa i due) e' ritirata.
-- Brief: brief-db-immutabilita-parla-per-prima §10.12 (giro 3-bis, D-IM-11), §10.17
--
-- Elenco test (plan 21):
--  1)    dbops.fn_lucchetto_colonne(regclass, text) esiste
--  2)    il building block, la sua origine e l'adattatore sono STABLE (D-IM-11-b)
--  3)    la funzione della testata: una firma sola, l'id del documento in coda; la
--        capability per colonna non c'e' piu'
--  4)    i due lettori chiamano il building block (pg_depend)
--  5)    ⭐ regola del 2: nessuno dei due legge piu' da se' dbops.vw_non_editable_fields
--  6-8)  il building block sulla riga che soddisfa la regola, sull'altra, e
--        senza riga (D-IM-11-c (a): la regola attiva conta come bloccata)
--  9)    una regola spenta non conta, nemmeno senza riga
--  10)   l'adattatore del form dice lo stesso; tabella o schema assenti: vuoto
--  11-13) ⭐ una regola condizionale su una testata di vendita (il contratto in
--        bozza): la testata la vede sul documento che la soddisfa, non sull'altro;
--        senza id la conta bloccata
--  14)   il lucchetto del contratto per colonna, sugli stessi tre casi
--  15)   le sei capability dei documenti passano l'id del documento
--  16-17) presidio: nessuna regola attiva chiama una funzione VOLATILE (una
--        scrittura la fermerebbe solo il presidio, non PostgreSQL), e il presidio
--        vede la regola che lo fa, col nome qualificato e senza schema
--  18)   l'origine sulla riga: LOCK col codice e il nome del trigger, REGOLA senza
--  19)   una colonna ferma due volte: due righe d'origine, una sola nell'array
--  20)   ⭐ l'array e' la proiezione dell'origine, sulla riga, sull'altra e senza riga
--  21)   ⭐ regola del 2 (pg_depend): l'array legge l'origine e non il registro;
--        la capability per colonna, che ricomponeva lucchetto e montaggio, e' ritirata
--
-- Scopo: i casi si COSTRUISCONO (una tabella di prova, regole nel registro dentro
--   la transazione, id di documento inventati: le due funzioni della testata non
--   leggono la riga, la regola si); non si cercano fra i dati di oggi.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

SELECT has_function('dbops', 'fn_lucchetto_colonne', ARRAY['regclass', 'text'],
    '1) dbops.fn_lucchetto_colonne(regclass, text) esiste');

SELECT is(
    (SELECT string_agg(p.proname || '=' || p.provolatile::text, ',' ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'dbops' AND p.proname IN ('fn_lucchetto_colonne', 'fn_lucchetto_colonne_origine', 'fn_non_editable_fields')),
    'fn_lucchetto_colonne=s,fn_lucchetto_colonne_origine=s,fn_non_editable_fields=s',
    '2) il building block, la sua origine e l''adattatore del form sono STABLE');

SELECT is(
    (SELECT string_agg(p.proname || '(' || array_to_string(p.proargtypes::regtype[], ',') || ')', ' ' ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script' AND p.proname IN ('fn_doc_testata_in_stato', 'fn_doc_colonna_modificabile')),
    'fn_doc_testata_in_stato(regclass,text,jsonb,text)',
    '3) la funzione della testata: una firma sola, l''id del documento in coda; la capability per colonna non c''e'' piu''');

SELECT is(
    (SELECT count(DISTINCT d.objid)::int
       FROM pg_catalog.pg_depend d
      WHERE d.classid = 'pg_catalog.pg_proc'::regclass
        AND d.refclassid = 'pg_catalog.pg_proc'::regclass
        AND d.refobjid = 'dbops.fn_lucchetto_colonne(regclass, text)'::regprocedure
        AND d.objid IN ('dbops.fn_non_editable_fields(text, text, text)'::regprocedure,
                        'script.fn_doc_testata_in_stato(regclass, text, jsonb, text)'::regprocedure)),
    2,
    '4) il form e la funzione della testata chiamano il building block (pg_depend)');

SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_depend d
      WHERE d.classid = 'pg_catalog.pg_proc'::regclass
        AND d.refclassid = 'pg_catalog.pg_class'::regclass
        AND d.refobjid IN ('dbops.vw_non_editable_fields'::regclass, 'dbops.lock_columns_conditional'::regclass)
        AND d.objid IN ('dbops.fn_non_editable_fields(text, text, text)'::regprocedure,
                        'script.fn_doc_testata_in_stato(regclass, text, jsonb, text)'::regprocedure)),
    0,
    '5) nessuno dei due legge da se'' il lucchetto o le regole condizionali: la copia del filtro e'' ritirata');

-- ============================================================
-- Fixture: una tabella con un lock su a; b ferma sulla riga 1, c sulla riga 99
-- ============================================================
CREATE SCHEMA pgtap_lcc;
CREATE TABLE pgtap_lcc.t (id bigint PRIMARY KEY, codice_interno text, a int, b int, c int);
INSERT INTO pgtap_lcc.t VALUES (1, 'X', 1, 1, 1), (2, 'Y', 2, 2, 2);

CREATE TRIGGER trg_t_a03_lock_columns_upd
    BEFORE UPDATE OF a ON pgtap_lcc.t
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_lock_columns('a', 'E_COLONNA_NON_MODIFICABILE');

INSERT INTO dbops.lock_columns_conditional (schema_name, table_name, column_name, condition_expr, descrizione, enabled)
VALUES ('pgtap_lcc', 't', 'b', '$1::bigint = 1',  'pgTAP: b ferma sulla riga 1',  true),
       ('pgtap_lcc', 't', 'c', '$1::bigint = 99', 'pgTAP: c ferma sulla riga 99', true);

SELECT is(dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '1'), ARRAY['a', 'b'],
    '6) sulla riga che soddisfa la regola: il lucchetto e la colonna della regola');

SELECT is(dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '2'), ARRAY['a'],
    '7) sull''altra riga: il solo lucchetto');

SELECT is(dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, NULL), ARRAY['a', 'b', 'c'],
    '8) senza riga: ogni regola attiva conta come bloccata (D-IM-11-c (a))');

UPDATE dbops.lock_columns_conditional SET enabled = false
 WHERE schema_name = 'pgtap_lcc' AND table_name = 't' AND column_name = 'c';

SELECT is(dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, NULL), ARRAY['a', 'b'],
    '9) una regola spenta non conta, nemmeno senza riga');

SELECT is(
    ARRAY[dbops.fn_non_editable_fields('pgtap_lcc', 't', '1')::text,
          dbops.fn_non_editable_fields('pgtap_lcc', 'non_c_e', '1')::text,
          dbops.fn_non_editable_fields('pgtap_lcc_assente', 't', '1')::text],
    ARRAY[dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '1')::text, '{}', '{}'],
    '10) l''adattatore del form dice cio'' che dice il building block; una tabella o uno schema assenti danno l''array vuoto');

-- ============================================================
-- Una regola condizionale su una testata di vendita: codice_cig del contratto,
-- ferma sul documento 424242 (inventato: la regola legge solo l'id).
-- In bozza il montaggio lascia aperte le sue colonne.
-- ============================================================
INSERT INTO dbops.lock_columns_conditional (schema_name, table_name, column_name, condition_expr, descrizione, enabled)
VALUES ('vendite', 'contratti', 'codice_cig', '$1::bigint = 424242', 'pgTAP: codice_cig ferma sul documento 424242', true);

SELECT ok(
    jsonb_exists(script.fn_doc_testata_in_stato('vendite.contratti'::regclass, 'DRAFT', '[]'::jsonb, '424242')
                   -> 'non_modificabili', 'codice_cig'),
    '11) la testata vede la regola condizionale sul documento che la soddisfa');

SELECT ok(
    NOT jsonb_exists(script.fn_doc_testata_in_stato('vendite.contratti'::regclass, 'DRAFT', '[]'::jsonb, '424243')
                       -> 'non_modificabili', 'codice_cig'),
    '12) e non sull''altro documento');

SELECT ok(
    jsonb_exists(script.fn_doc_testata_in_stato('vendite.contratti'::regclass, 'DRAFT', '[]'::jsonb)
                   -> 'non_modificabili', 'codice_cig'),
    '13) senza l''id del documento la regola attiva conta come bloccata');

SELECT is(
    ARRAY['codice_cig' = ANY (dbops.fn_lucchetto_colonne('vendite.contratti'::regclass, '424242')),
          'codice_cig' = ANY (dbops.fn_lucchetto_colonne('vendite.contratti'::regclass, '424243')),
          'codice_cig' = ANY (dbops.fn_lucchetto_colonne('vendite.contratti'::regclass, NULL))],
    ARRAY[true, false, true],
    '14) il lucchetto del contratto per colonna: ferma sul documento della regola, libera sull''altro, ferma senza riga');

-- Presidio sulla forma: la capability che non passa l'id spegnerebbe le colonne
-- di ogni regola condizionale (13).
SELECT is(
    (SELECT string_agg(p.proname, ',' ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'script'
        AND p.proname ~ '^fn_available_actions_(ordine|offerta|contratto|preventivo|reso|ddt)$'
        AND regexp_replace(p.prosrc, '--[^\n]*', '', 'g')
            ~ ('fn_doc_testata_in_stato\([^;]*, p_' || substr(p.proname, 22) || '_id::text\);')),
    'fn_available_actions_contratto,fn_available_actions_ddt,fn_available_actions_offerta,fn_available_actions_ordine,fn_available_actions_preventivo,fn_available_actions_reso',
    '15) le sei capability dei documenti passano l''id del documento alla testata');

-- ============================================================
-- Presidio: una condition_expr legge e non scrive. Il motore e' STABLE, ma una
-- funzione VOLATILE chiamata dall'espressione scriverebbe lo stesso: la regola la
-- tiene questo controllo sul registro, non PostgreSQL.
-- Un nome senza schema si cerca in OGNI schema: a runtime lo risolve il
-- search_path di chi chiama, e un omonimo VOLATILE conta. Limite dichiarato:
-- il controllo vede le chiamate dirette; una STABLE che chiama una VOLATILE e'
-- un difetto di quella STABLE, e da qui non si vede.
-- ============================================================
CREATE FUNCTION pgtap_lcc.regole_con_volatili() RETURNS SETOF text
LANGUAGE sql STABLE AS $f$
    SELECT DISTINCT l.schema_name || '.' || l.table_name || '.' || l.column_name
      FROM dbops.lock_columns_conditional l
      CROSS JOIN LATERAL regexp_matches(lower(l.condition_expr),
                                        '(?:([a-z_][a-z0-9_]*)\.)?([a-z_][a-z0-9_]*)\s*\(', 'g') AS m
      JOIN pg_catalog.pg_proc p ON p.proname = m[2]
      JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
                                    AND (m[1] IS NULL OR n.nspname = m[1])
     WHERE l.enabled IS TRUE
       AND p.provolatile = 'v'
$f$;

SELECT is(
    (SELECT string_agg(r, ',') FROM pgtap_lcc.regole_con_volatili() AS r),
    NULL,
    '16) nessuna regola condizionale attiva chiama una funzione VOLATILE');

CREATE FUNCTION pgtap_lcc.scrive(p_id text) RETURNS boolean
LANGUAGE plpgsql VOLATILE AS $f$
BEGIN
    INSERT INTO pgtap_lcc.t VALUES (p_id::bigint + 1000, 'Z', 0, 0, 0);
    RETURN true;
END
$f$;

INSERT INTO dbops.lock_columns_conditional (schema_name, table_name, column_name, condition_expr, descrizione, enabled)
VALUES ('pgtap_lcc', 't', 'codice_interno', 'pgtap_lcc.scrive($1)', 'pgTAP: una regola che scrive', true),
       ('pgtap_lcc', 't', 'c',              'scrive($1)',           'pgTAP: la stessa, senza schema', true);

SELECT is(
    (SELECT string_agg(r, ',' ORDER BY r) FROM pgtap_lcc.regole_con_volatili() AS r),
    'pgtap_lcc.t.c,pgtap_lcc.t.codice_interno',
    '17) il presidio vede la regola che chiama una funzione VOLATILE, con lo schema e senza');

-- ============================================================
-- L'origine. Le due regole che scrivono si spengono: da qui si valutano.
-- Restano: il lock su a (vivo), la regola su b per la riga 1.
-- ============================================================
UPDATE dbops.lock_columns_conditional SET enabled = false
 WHERE schema_name = 'pgtap_lcc' AND table_name = 't'
   AND descrizione IN ('pgTAP: una regola che scrive', 'pgTAP: la stessa, senza schema');

CREATE FUNCTION pg_temp.origine(p_id text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(o.colonna || '|' || o.origine || '|' || COALESCE(o.codice_errore, '') || '|'
                      || COALESCE(o.trigger_nome, ''), ',' ORDER BY o.colonna, o.origine)
      FROM dbops.fn_lucchetto_colonne_origine('pgtap_lcc.t'::regclass, p_id) AS o
$f$;

SELECT is(
    pg_temp.origine('1') || ' ; ' || pg_temp.origine('2'),
    'a|LOCK|E_COLONNA_NON_MODIFICABILE|trg_t_a03_lock_columns_upd,b|REGOLA|| ; a|LOCK|E_COLONNA_NON_MODIFICABILE|trg_t_a03_lock_columns_upd',
    '18) l''origine sulla riga: LOCK col codice e il nome del trigger, REGOLA senza; l''altra riga il solo lock');

INSERT INTO dbops.lock_columns_conditional (schema_name, table_name, column_name, condition_expr, descrizione, enabled)
VALUES ('pgtap_lcc', 't', 'a', '$1::bigint = 2', 'pgTAP: a ferma anche per regola sulla riga 2', true);

SELECT is(
    pg_temp.origine('2') || ' ; ' || dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '2')::text,
    'a|LOCK|E_COLONNA_NON_MODIFICABILE|trg_t_a03_lock_columns_upd,a|REGOLA|| ; {a}',
    '19) una colonna ferma dal lock e da una regola: due righe d''origine, una sola nell''array');

SELECT is(
    ARRAY[dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '1')::text,
          dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '2')::text,
          dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, NULL)::text,
          dbops.fn_lucchetto_colonne('pgtap_lcc.t'::regclass, '3')::text],
    ARRAY(SELECT COALESCE(array_agg(DISTINCT o.colonna ORDER BY o.colonna)
                            FILTER (WHERE o.colonna IS NOT NULL), ARRAY[]::text[])::text
            FROM unnest(ARRAY['1', '2', NULL, '3']) WITH ORDINALITY AS k(id, n)
            LEFT JOIN LATERAL dbops.fn_lucchetto_colonne_origine('pgtap_lcc.t'::regclass, k.id) AS o ON true
           GROUP BY k.n
           ORDER BY k.n),
    '20) l''array del lucchetto e'' la proiezione dell''origine: sulla riga, sull''altra, senza riga, su una riga senza regole');

SELECT is(
    (SELECT string_agg(x, ' ' ORDER BY x) FROM (
        SELECT 'array->origine' AS x
          FROM pg_catalog.pg_depend d
         WHERE d.classid = 'pg_catalog.pg_proc'::regclass
           AND d.objid = 'dbops.fn_lucchetto_colonne(regclass, text)'::regprocedure
           AND d.refobjid = 'dbops.fn_lucchetto_colonne_origine(regclass, text)'::regprocedure
        UNION ALL
        SELECT 'array->registro'
          FROM pg_catalog.pg_depend d
         WHERE d.classid = 'pg_catalog.pg_proc'::regclass
           AND d.objid = 'dbops.fn_lucchetto_colonne(regclass, text)'::regprocedure
           AND d.refclassid = 'pg_catalog.pg_class'::regclass
           AND d.refobjid IN ('dbops.vw_non_editable_fields'::regclass, 'dbops.lock_columns_conditional'::regclass)
        UNION ALL
        SELECT 'colonna_ritirata'
         WHERE to_regprocedure('script.fn_doc_colonna_modificabile(regclass, name, text, text)') IS NULL) AS t),
    'array->origine colonna_ritirata',
    '21) regola del 2: l''array legge l''origine e non il registro; la capability per colonna, che ricomponeva lucchetto e montaggio, e'' ritirata');

SELECT * FROM finish();
ROLLBACK;
