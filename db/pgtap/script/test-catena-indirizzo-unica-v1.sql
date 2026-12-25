-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la catena unica dell'indirizzo
--   script.fn_trova_indirizzo, script.fn_resolve_indirizzo_slot,
--   script.fn_get_search_detail (l'indirizzo mostrato)
-- ChangeSet: 20261224-55 ... -63
-- Brief: brief-db-revisione-script, Q-S-6 (D-IN-1 ... D-IN-4)
--
-- Elenco test (plan 20):
--   struttura
--    1) le funzioni che rendono una riga sola lo dichiarano (ROWS 1)
--    2) la catena delle matrici non c'e' piu'
--   la catena: prima il tipo, poi il livello
--    3) * il primo tipo sul SOGGETTO vince sul ripiego sul RUOLO
--    4) l'id del soggetto sta nella sua colonna, quella del ruolo e' vuota
--    5) il primo tipo manca ovunque: si passa al secondo
--    6) sul ruolo generico: vince sul soggetto
--    7) sull'istanza: vince sul generico
--    8) senza istanza quello dell'istanza non risponde
--    9) nessun tipo ha un indirizzo: zero righe
--   gli errori della catena
--   10) ruolo zero   11) istanza zero   12) elenco vuoto
--   13) codice vuoto nell'elenco   14) codice sconosciuto
--   lo slot
--   15) slot non ammesso nell'ambito -> E_CONFIG_MANCANTE
--   16) il tipo dello slot vince sul ripiego
--   il dettaglio della ricerca
--   17) * fornitore societa' con la sola sede legale: l'indirizzo c'e'
--   18) la sede operativa, se c'e', sta davanti
--   19) * cliente societa' senza indirizzo di fornitura: la sede legale
--   20) la forma delle righe del cliente non cambia: indirizzo e comune testo
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(20);

-- ============================================================
-- Struttura
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname || '=' || p.prorows::int, ', ' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname IN ('fn_trova_indirizzo', 'fn_resolve_indirizzo_documento',
                          'fn_resolve_indirizzo_slot')),
    'fn_resolve_indirizzo_documento=1, fn_resolve_indirizzo_slot=1, fn_trova_indirizzo=1',
    '1) le tre funzioni della catena dichiarano ROWS 1');

SELECT is(
    (SELECT count(*)::int FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND p.proname IN ('fn_get_indirizzo', 'fn_get_indirizzo_by_soggetto',
                          'fn_get_indirizzi_by_ruolo')),
    0,
    '2) la catena delle matrici e'' ritirata');

-- ============================================================
-- Fixture: un cliente societa' senza indirizzi di FATT, DOMFISC e RES
-- ============================================================
CREATE TEMP TABLE _cl ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('catena indirizzo');

CREATE TEMP TABLE _it ON COMMIT DROP AS
SELECT st.id FROM config.stati st WHERE st.codice_iso2 = 'IT';

-- Il ruolo resta senza la fatturazione finche' non nasce il ripiego.
SET CONSTRAINTS ALL DEFERRED;
DELETE FROM anagrafiche.indirizzi i USING _cl c
 WHERE i.soggetto_ruolo_id = c.soggetto_ruolo_id;
DELETE FROM anagrafiche.indirizzi_soggetti i USING _cl c, config.tipi_indirizzi t
 WHERE i.soggetto_id = c.soggetto_id AND t.id = i.tipo_indirizzo_id
   AND t.codice_interno IN ('FATT', 'DOMFISC', 'RES');

INSERT INTO anagrafiche.indirizzi (soggetto_ruolo_id, tipo_indirizzo_id, indirizzo_libero, stato_id,
                                   comune_id, codice_postale_id, locality, postal_code)
SELECT c.soggetto_ruolo_id, t.id, 'Via Domicilio Ruolo 1', s.id, (dbops.fn_pgtap_indirizzo_libero_forma(s.id)).*
  FROM _cl c, _it s, config.tipi_indirizzi t WHERE t.codice_interno = 'DOMFISC';
SET CONSTRAINTS ALL IMMEDIATE;

-- Il risultato in una riga di testo: livello, tipo, quale colonna porta l'id.
CREATE FUNCTION pg_temp.trova(p_con_istanza boolean, p_tipi character varying[]) RETURNS text
LANGUAGE sql AS $f$
    SELECT concat_ws('|', t.livello, ti.codice_interno,
                     CASE WHEN t.indirizzo_id IS NOT NULL THEN 'ruolo' END,
                     CASE WHEN t.indirizzo_soggetto_id IS NOT NULL THEN 'soggetto' END)
      FROM _cl c
     CROSS JOIN LATERAL script.fn_trova_indirizzo(
                    c.soggetto_ruolo_id,
                    CASE WHEN p_con_istanza THEN c.istanza_utility_id END, p_tipi) t
      JOIN config.tipi_indirizzi ti ON ti.id = t.tipo_indirizzo_id
$f$;

-- ============================================================
-- La catena
-- ============================================================
-- Il 5 prima del 3: il primo tipo ancora non c'e' da nessuna parte.
SELECT is(pg_temp.trova(true, ARRAY['FATT', 'DOMFISC']), 'RUOLO|DOMFISC|ruolo',
    '5) il primo tipo manca ovunque: risponde il secondo');

INSERT INTO anagrafiche.indirizzi_soggetti (soggetto_id, tipo_indirizzo_id, indirizzo_libero, stato_id,
                                            comune_id, codice_postale_id, locality, postal_code)
SELECT c.soggetto_id, t.id, 'Via Fatturazione Soggetto 2', s.id, (dbops.fn_pgtap_indirizzo_libero_forma(s.id)).*
  FROM _cl c, _it s, config.tipi_indirizzi t WHERE t.codice_interno = 'FATT';

SELECT is(pg_temp.trova(true, ARRAY['FATT', 'DOMFISC']), 'SOGGETTO|FATT|soggetto',
    '3) * la fatturazione sul soggetto vince sul domicilio fiscale sul ruolo');

SELECT is(
    (SELECT s.indirizzo_libero || '|' || (t.indirizzo_id IS NULL)::text
       FROM _cl c
      CROSS JOIN LATERAL script.fn_trova_indirizzo(c.soggetto_ruolo_id, NULL, ARRAY['FATT']) t
       JOIN anagrafiche.indirizzi_soggetti s ON s.id = t.indirizzo_soggetto_id),
    'Via Fatturazione Soggetto 2|true',
    '4) indirizzo_soggetto_id e'' un id di indirizzi_soggetti; indirizzo_id e'' vuoto');

INSERT INTO anagrafiche.indirizzi (soggetto_ruolo_id, tipo_indirizzo_id, indirizzo_libero, stato_id,
                                   comune_id, codice_postale_id, locality, postal_code)
SELECT c.soggetto_ruolo_id, t.id, 'Via Fatturazione Ruolo 3', s.id, (dbops.fn_pgtap_indirizzo_libero_forma(s.id)).*
  FROM _cl c, _it s, config.tipi_indirizzi t WHERE t.codice_interno = 'FATT';

SELECT is(pg_temp.trova(true, ARRAY['FATT', 'DOMFISC']), 'RUOLO|FATT|ruolo',
    '6) sul ruolo generico: vince sul soggetto');

INSERT INTO anagrafiche.indirizzi (soggetto_ruolo_id, istanza_utility_id, tipo_indirizzo_id, indirizzo_libero, stato_id,
                                   comune_id, codice_postale_id, locality, postal_code)
SELECT c.soggetto_ruolo_id, c.istanza_utility_id, t.id, 'Via Fatturazione Istanza 4', s.id,
       (dbops.fn_pgtap_indirizzo_libero_forma(s.id)).*
  FROM _cl c, _it s, config.tipi_indirizzi t WHERE t.codice_interno = 'FATT';

SELECT is(pg_temp.trova(true, ARRAY['FATT', 'DOMFISC']), 'ISTANZA|FATT|ruolo',
    '7) sull''istanza: vince sul generico');

SELECT is(pg_temp.trova(false, ARRAY['FATT', 'DOMFISC']), 'RUOLO|FATT|ruolo',
    '8) senza istanza risponde il generico');

SELECT is(pg_temp.trova(true, ARRAY['RES']), NULL,
    '9) nessun tipo ha un indirizzo: zero righe');

-- ============================================================
-- Gli errori
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(
    $q$SELECT * FROM script.fn_trova_indirizzo(0, NULL, ARRAY['FATT'])$q$),
    'E_VALIDAZIONE', '10) ruolo zero');
SELECT is(dbops.fn_pgtap_codice_errore(format(
    $q$SELECT * FROM script.fn_trova_indirizzo(%s, 0, ARRAY['FATT'])$q$, (SELECT soggetto_ruolo_id FROM _cl))),
    'E_VALIDAZIONE', '11) istanza zero: non e'' «nessuna istanza»');
SELECT is(dbops.fn_pgtap_codice_errore(format(
    $q$SELECT * FROM script.fn_trova_indirizzo(%s, NULL, ARRAY[]::varchar[])$q$, (SELECT soggetto_ruolo_id FROM _cl))),
    'E_VALIDAZIONE', '12) elenco vuoto');
SELECT is(dbops.fn_pgtap_codice_errore(format(
    $q$SELECT * FROM script.fn_trova_indirizzo(%s, NULL, ARRAY['FATT', NULL])$q$, (SELECT soggetto_ruolo_id FROM _cl))),
    'E_VALIDAZIONE', '13) un codice vuoto nell''elenco');
-- Il primo tipo risponderebbe: il codice sbagliato si dice lo stesso.
SELECT is(dbops.fn_pgtap_codice_errore(format(
    $q$SELECT * FROM script.fn_trova_indirizzo(%s, NULL, ARRAY['FATT', 'NON_ESISTE'])$q$, (SELECT soggetto_ruolo_id FROM _cl))),
    'E_CONFIG_MANCANTE', '14) un codice sconosciuto, anche se il primo risponde');

-- ============================================================
-- Lo slot (il ripiego sulla fattura: vendite/test-snapshot-indirizzi-fattura-v1)
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(
    $q$SELECT * FROM script.fn_resolve_indirizzo_slot('FATTURA',
         (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'DOMFISC'), %s, NULL)$q$,
    (SELECT soggetto_ruolo_id FROM _cl))),
    'E_CONFIG_MANCANTE', '15) uno slot che l''ambito non ammette e'' un errore, non zero righe');

SELECT is(
    (SELECT r.snapshot ->> 'via'
       FROM _cl c
      CROSS JOIN LATERAL script.fn_resolve_indirizzo_slot('FATTURA',
            (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'FATT'),
            c.soggetto_ruolo_id, c.istanza_utility_id) r),
    'Via Fatturazione Istanza 4',
    '16) il tipo dello slot vince sul ripiego');

-- ============================================================
-- Il dettaglio della ricerca
-- ============================================================
CREATE TEMP TABLE _fo ON COMMIT DROP AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('ZQCATENA fornitore pgTAP') AS soggetto_id;
ALTER TABLE _fo ADD COLUMN sr_id bigint;
UPDATE _fo SET sr_id = dbops.fn_pgtap_crea_soggetto_ruolo(soggetto_id, 'FO');
DO $fo$ BEGIN PERFORM anagrafiche.fn_crea_fornitore(soggetto_id) FROM _fo; END $fo$;

-- Atteso: la sede legale scritta in anagrafica, dal ruolo e poi dal soggetto.
CREATE FUNCTION pg_temp.sede(p_soggetto_id uuid) RETURNS text
LANGUAGE sql AS $f$
    SELECT b.indirizzo_display
      FROM anagrafiche.vw_indirizzi_resolved_base b
     WHERE b.soggetto_id = p_soggetto_id
       AND b.tipo_indirizzo_codice_interno = 'SEDELEG'
     ORDER BY b.scope LIMIT 1
$f$;

SELECT ok(
    (SELECT d.riga ->> 'indirizzo' = pg_temp.sede(f.soggetto_id) AND d.riga ->> 'indirizzo' <> ''
       FROM _fo f
      CROSS JOIN LATERAL (SELECT script.fn_get_search_detail(f.soggetto_id,
             (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO')) #> '{righe,0}' AS riga) d),
    '17) * fornitore societa'' con la sola sede legale: il dettaglio la mostra');

INSERT INTO anagrafiche.indirizzi_soggetti (soggetto_id, tipo_indirizzo_id, indirizzo_libero, stato_id,
                                            comune_id, codice_postale_id, locality, postal_code)
SELECT f.soggetto_id, t.id, 'Via Operativa Soggetto 5', s.id, (dbops.fn_pgtap_indirizzo_libero_forma(s.id)).*
  FROM _fo f, _it s, config.tipi_indirizzi t WHERE t.codice_interno = 'SEDEOP';

SELECT matches(
    (SELECT script.fn_get_search_detail(f.soggetto_id,
             (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO')) #>> '{righe,0,indirizzo}' FROM _fo f),
    'Via Operativa Soggetto 5',
    '18) la sede operativa sta davanti alla sede legale');

CREATE TEMP TABLE _cd ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente('ZQCATENA cliente',
           (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'BASE'));

CREATE TEMP TABLE _det ON COMMIT DROP AS
SELECT c.soggetto_id, script.fn_get_search_detail(c.soggetto_id,
         (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'CL')) #> '{righe,0}' AS riga
  FROM _cd c;

SELECT ok(
    (SELECT d.riga ->> 'indirizzo' = pg_temp.sede(d.soggetto_id) AND d.riga ->> 'indirizzo' <> '' FROM _det d),
    '19) * cliente societa'' senza indirizzo di fornitura: il dettaglio mostra la sede legale');

SELECT is(
    (SELECT jsonb_typeof(d.riga -> 'indirizzo') || '|' || jsonb_typeof(d.riga -> 'comune')
            || '|' || (SELECT count(*) FROM jsonb_object_keys(d.riga)) FROM _det d),
    'string|string|19',
    '20) la forma delle righe del cliente non cambia');

SELECT * FROM finish();
ROLLBACK;
