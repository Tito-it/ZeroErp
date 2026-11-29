-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il requisito degli indirizzi obbligatori della natura
--       (anagrafiche.fn_indirizzi_obbligatori_natura), e i due lettori che
--       ci si appoggiano: i mancanti del soggetto e «questo tipo e'
--       obbligatorio per la natura?».
-- Oggetti: anagrafiche.fn_indirizzi_obbligatori_natura,
--   anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto,
--   anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura (20261128-36 … -38).
-- Riferimento: brief-db-revisione-anagrafiche §29 (Q-BE-4, D-QBE4-1 … -3).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - una riga per ogni riga obbligatoria della natura il cui tipo la natura
--     ammette il giorno dato (attiva e valida);
--   - il ripiego vale se e' un tipo diverso che la natura ammette quel giorno,
--     altrimenti NULL;
--   - una riga spenta o scaduta non chiede niente, nemmeno il ripiego;
--   - natura NULL, o natura senza righe di matrice: nessuna richiesta;
--   - i mancanti e il booleano leggono il requisito, non la matrice.
--
-- Elenco test (plan 8):
--   1) la funzione c'e', con la sua firma
--   2) i mancanti del soggetto leggono il requisito, non la matrice
--   3) il booleano della natura legge il requisito, non la matrice
--   4) il requisito della natura costruita: tipo e ripiego, riga per riga
--   5) natura NULL: nessuna riga
--   6) natura senza righe di matrice: nessuna riga
--   7) il booleano dice si' ai soli tipi del requisito, su ogni tipo di indirizzo
--   8) i mancanti di un soggetto che non esiste: nessuna riga
--
-- Scopo: la natura e la sua matrice si COSTRUISCONO qui (regola zero). Casi
-- della matrice (giorno = data operativa):
--   SEDELEG  obbligatoria, ripiego DOMFISC ammesso         -> SEDELEG>DOMFISC
--   DOMFISC  non obbligatoria (ammette il ripiego sopra)    -> niente
--   POSTA    obbligatoria, senza ripiego                    -> POSTA>-
--   (il ripiego uguale al tipo non si costruisce: lo vieta il CHECK
--    chk_tsd_tipi_indirizzo_fallback_not_self)
--   FATT     obbligatoria, ripiego SPED senza riga          -> FATT>-
--   FORNITURA obbligatoria, ripiego RES (riga spenta)       -> FORNITURA>-
--   RES      obbligatoria ma spenta                         -> niente
--   CON      obbligatoria ma scaduta ieri                   -> niente
--   SEDEOP   non obbligatoria                               -> niente
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- ============================================================
-- Fixture
-- ============================================================
CREATE FUNCTION pg_temp.tipo(p_codice config.tipi_indirizzi.codice_interno%TYPE)
RETURNS config.tipi_indirizzi.id%TYPE LANGUAGE sql AS
$f$ SELECT id FROM config.tipi_indirizzi WHERE codice_interno = p_codice $f$;

-- Due nature nuove, una con la matrice del test e una senza righe.
CREATE TEMP TABLE _n AS
WITH base AS (SELECT COALESCE(max(id), 0) AS m FROM config.tipi_soggetto_dettaglio),
ins AS (
  INSERT INTO config.tipi_soggetto_dettaglio
         (id, tipo_soggetto_id, stato_id, stato_iso2, codice_interno, descrizione, formato_cf, formato_piva)
  SELECT b.m + v.k, 'PG', script.fn_stato_id_da_iso2('IT'), 'IT', v.cod, v.descr, 'NON_APPLICABILE', 'NON_APPLICABILE'
    FROM base b
   CROSS JOIN (VALUES (1, 'PGTQ4A', 'Natura pgTAP Q-BE-4 con matrice'),
                      (2, 'PGTQ4B', 'Natura pgTAP Q-BE-4 senza righe')) v(k, cod, descr)
  RETURNING id, codice_interno
)
SELECT (SELECT id FROM ins WHERE codice_interno = 'PGTQ4A') AS con_matrice,
       (SELECT id FROM ins WHERE codice_interno = 'PGTQ4B') AS senza_righe;

-- Le righe di matrice della prima natura (l'id non ha default).
INSERT INTO config.tipi_soggetto_dettaglio_tipi_indirizzo
       (id, tipo_soggetto_dettaglio_id, tipo_indirizzo_id, obbligatorio, fallback_tipo_indirizzo_id,
        attivo, valido_dal, valido_al)
SELECT (SELECT COALESCE(max(id), 0) FROM config.tipi_soggetto_dettaglio_tipi_indirizzo) + v.k,
       n.con_matrice, pg_temp.tipo(v.tipo), v.obbl, pg_temp.tipo(v.ripiego), v.attivo,
       CASE WHEN v.scaduta THEN script.fn_data_operativa() - 10 END,
       CASE WHEN v.scaduta THEN script.fn_data_operativa() - 1 END
  FROM _n n
 CROSS JOIN (VALUES (1, 'SEDELEG',   true,  'DOMFISC', true,  false),
                    (2, 'DOMFISC',   false, NULL,      true,  false),
                    (3, 'POSTA',     true,  NULL,      true,  false),
                    (4, 'FATT',      true,  'SPED',    true,  false),
                    (5, 'FORNITURA', true,  'RES',     true,  false),
                    (6, 'RES',       true,  NULL,      false, false),
                    (7, 'CON',       true,  NULL,      true,  true),
                    (8, 'SEDEOP',    false, NULL,      true,  false))
       v(k, tipo, obbl, ripiego, attivo, scaduta);

-- Il requisito come testo, nel suo ordine: «TIPO>RIPIEGO».
CREATE FUNCTION pg_temp.requisito(p_natura anagrafiche.soggetti.tipo_soggetto_dettaglio_id%TYPE)
RETURNS text LANGUAGE sql AS $f$  -- un testo composto, non il riflesso di una colonna
    SELECT COALESCE(string_agg(t.codice_interno || '>' || COALESCE(r.codice_interno, '-'), ',' ORDER BY o.n), '')
      FROM anagrafiche.fn_indirizzi_obbligatori_natura(p_natura, script.fn_data_operativa())
           WITH ORDINALITY AS o(tipo_indirizzo_id, ripiego_tipo_indirizzo_id, n)
      JOIN config.tipi_indirizzi t ON t.id = o.tipo_indirizzo_id
      LEFT JOIN config.tipi_indirizzi r ON r.id = o.ripiego_tipo_indirizzo_id
$f$;

-- Le dipendenze di una funzione BEGIN ATOMIC: per OID, mai dal testo del corpo.
CREATE FUNCTION pg_temp.dipende_da(p_fn regprocedure, p_classe regclass, p_oggetto oid)
RETURNS boolean LANGUAGE sql AS $f$
    SELECT EXISTS (SELECT 1 FROM pg_depend d
                    WHERE d.classid = 'pg_proc'::regclass AND d.objid = p_fn
                      AND d.refclassid = p_classe AND d.refobjid = p_oggetto)
$f$;

-- ============================================================
-- 1-3) La forma
-- ============================================================
SELECT has_function('anagrafiche', 'fn_indirizzi_obbligatori_natura', ARRAY['bigint', 'date'],
    '1) anagrafiche.fn_indirizzi_obbligatori_natura(natura, giorno) c''e''');

SELECT ok(
    pg_temp.dipende_da('anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto(uuid, bigint, date)'::regprocedure,
                       'pg_proc'::regclass,
                       'anagrafiche.fn_indirizzi_obbligatori_natura(bigint, date)'::regprocedure)
    AND NOT pg_temp.dipende_da('anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto(uuid, bigint, date)'::regprocedure,
                               'pg_class'::regclass,
                               'config.tipi_soggetto_dettaglio_tipi_indirizzo'::regclass),
    '2) i mancanti del soggetto leggono il requisito, non la matrice');

SELECT ok(
    pg_temp.dipende_da('anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(bigint, integer, date)'::regprocedure,
                       'pg_proc'::regclass,
                       'anagrafiche.fn_indirizzi_obbligatori_natura(bigint, date)'::regprocedure)
    AND NOT pg_temp.dipende_da('anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(bigint, integer, date)'::regprocedure,
                               'pg_class'::regclass,
                               'config.tipi_soggetto_dettaglio_tipi_indirizzo'::regclass),
    '3) il booleano della natura legge il requisito, non la matrice');

-- ============================================================
-- 4-8) Il comportamento
-- ============================================================
SELECT is(
    pg_temp.requisito((SELECT con_matrice FROM _n)),
    'SEDELEG>DOMFISC,POSTA>-,FATT>-,FORNITURA>-',
    '4) il requisito della natura costruita: il ripiego solo se diverso e ammesso; spenta, scaduta e non obbligatoria non chiedono');

SELECT is(pg_temp.requisito(NULL), '',
    '5) natura NULL: nessuna riga');

SELECT is(pg_temp.requisito((SELECT senza_righe FROM _n)), '',
    '6) natura senza righe di matrice: nessuna riga');

SELECT is_empty(
    $$SELECT t.codice_interno
        FROM config.tipi_indirizzi t, _n n
       WHERE anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(n.con_matrice, t.id, script.fn_data_operativa())
             IS DISTINCT FROM (t.codice_interno IN ('SEDELEG', 'POSTA', 'FATT', 'FORNITURA'))$$,
    '7) il booleano dice si'' ai soli tipi del requisito, su ogni tipo di indirizzo');

SELECT is_empty(
    $$SELECT * FROM anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto(
          '00000000-0000-0000-0000-000000000000'::uuid, (SELECT con_matrice FROM _n), script.fn_data_operativa())$$,
    '8) i mancanti di un soggetto che non esiste: nessuna riga');

SELECT * FROM finish();
ROLLBACK;
