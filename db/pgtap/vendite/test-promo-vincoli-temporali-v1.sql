-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE vendite.promo_articoli DISABLE TRIGGER del guard delle date
--   (a10), per piantare le fixture INIZIATA e SCADUTA che il guard oggi vieta di creare.
--   Lo stesso motivo, e la stessa scorciatoia di fixture, di
--   test-promo-articoli-guard-data-driven-v1.
-- pgTAP test per Zero ERP
--
-- Test: la regola del tempo di una promo in una sede sola
--       (20261207-28 vendite.fn_promo_vincoli_temporali; la leggono -29 il
--       guard dei campi fermi, -30 quello delle date nel passato, -31 la
--       capability del form). brief-db-immutabilita-parla-per-prima §11.10, V5.
--
-- Che cosa prova:
--   * la regola: lo stato dalle date contro il giorno (bordi compresi), le
--     colonne ferme di ogni stato, le date minime;
--   * la capability rende, su una promo costruita in ogni stato, le colonne
--     ferme e le date minime della regola, col JSON di sempre (il BE lo passa
--     al form intatto);
--   * il guard rifiuta il cambio di OGNI colonna che la regola dice ferma, col
--     codice dello stato: l'elenco dei casi si confronta con quello della
--     regola, cosi' una colonna ferma aggiunta senza il suo caso fa rosso;
--   * i tre lettori leggono la regola, non una copia (prosrc: corpi plpgsql,
--     testo verbatim).
-- Il resto del comportamento delle date (INSERT, FUTURA, valido_al di una
-- INIZIATA) lo presidia test-promo-articoli-guard-data-driven-v1.
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(24);

-- ============================================================
-- 1. La regola, senza righe
-- ============================================================
CREATE TEMP TABLE tmp_oggi AS SELECT script.fn_data_operativa() AS d;

SELECT is(
    (SELECT stato_temporale FROM vendite.fn_promo_vincoli_temporali(NULL, NULL, (SELECT d FROM tmp_oggi))),
    'FUTURA',
    '1. Senza date (la promo che nasce): FUTURA');

SELECT is(
    (SELECT stato_temporale FROM vendite.fn_promo_vincoli_temporali(
         (SELECT d + 1 FROM tmp_oggi), (SELECT d + 9 FROM tmp_oggi), (SELECT d FROM tmp_oggi))),
    'FUTURA',
    '2. Inizio domani: FUTURA');

SELECT is(
    (SELECT stato_temporale FROM vendite.fn_promo_vincoli_temporali(
         (SELECT d FROM tmp_oggi), (SELECT d + 9 FROM tmp_oggi), (SELECT d FROM tmp_oggi))),
    'INIZIATA',
    '3. Inizio oggi: INIZIATA');

SELECT is(
    (SELECT stato_temporale FROM vendite.fn_promo_vincoli_temporali(
         (SELECT d - 9 FROM tmp_oggi), (SELECT d FROM tmp_oggi), (SELECT d FROM tmp_oggi))),
    'INIZIATA',
    '4. Fine oggi: ancora INIZIATA');

SELECT is(
    (SELECT stato_temporale FROM vendite.fn_promo_vincoli_temporali(
         (SELECT d - 9 FROM tmp_oggi), (SELECT d - 1 FROM tmp_oggi), (SELECT d FROM tmp_oggi))),
    'SCADUTA',
    '5. Fine ieri: SCADUTA');

SELECT is(
    (SELECT ROW(v.colonne_ferme, v.min_valido_dal, v.min_valido_al)::text
       FROM vendite.fn_promo_vincoli_temporali(NULL, NULL, (SELECT d FROM tmp_oggi)) v),
    (SELECT ROW(ARRAY[]::text[], d + 1, d)::text FROM tmp_oggi),
    '6. FUTURA: nessuna colonna ferma; inizio da domani, fine da oggi');

SELECT is(
    (SELECT ROW(v.colonne_ferme, v.min_valido_dal, v.min_valido_al)::text
       FROM vendite.fn_promo_vincoli_temporali(
            (SELECT d - 1 FROM tmp_oggi), (SELECT d + 1 FROM tmp_oggi), (SELECT d FROM tmp_oggi)) v),
    (SELECT ROW(ARRAY['codice', 'articolo_id', 'uom_id', 'tipo_variazione', 'valore_variazione',
                      'valido_dal', 'attivo']::text[], NULL::date, d)::text FROM tmp_oggi),
    '7. INIZIATA: ferme tutte tranne descrizione, fine e meta; nessun minimo sull''inizio, fine da oggi');

SELECT is(
    (SELECT ROW(v.colonne_ferme, v.min_valido_dal, v.min_valido_al)::text
       FROM vendite.fn_promo_vincoli_temporali(
            (SELECT d - 9 FROM tmp_oggi), (SELECT d - 1 FROM tmp_oggi), (SELECT d FROM tmp_oggi)) v),
    ROW(ARRAY['codice', 'descrizione', 'articolo_id', 'uom_id', 'tipo_variazione', 'valore_variazione',
              'valido_dal', 'valido_al', 'attivo', 'meta']::text[], NULL::date, NULL::date)::text,
    '8. SCADUTA: ferma ogni colonna di dominio; nessun minimo');

-- Le colonne ferme sono colonne della tabella: un nome sbagliato nella regola
-- farebbe passare il guard su quella colonna senza che nulla se ne accorga.
SELECT is(
    (SELECT array_agg(c ORDER BY c)
       FROM unnest((SELECT colonne_ferme FROM vendite.fn_promo_vincoli_temporali(
                        (SELECT d - 9 FROM tmp_oggi), (SELECT d - 1 FROM tmp_oggi),
                        (SELECT d FROM tmp_oggi)))) AS u(c)
      WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                         WHERE a.attrelid = 'vendite.promo_articoli'::regclass
                           AND a.attname = u.c AND a.attnum > 0 AND NOT a.attisdropped)),
    NULL::text[],
    '9. Ogni colonna ferma della regola e'' una colonna di vendite.promo_articoli');

-- ============================================================
-- Fixture: una promo per stato, su articoli costruiti
-- ============================================================
CREATE TEMP TABLE tmp_ctx_articoli AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-PROMO-VT-' || g, false) AS articolo_id,
       NULL::bigint AS uom_id,
       g AS rn
  FROM generate_series(1, 3) AS g;
UPDATE tmp_ctx_articoli t SET uom_id = a.uom_id
  FROM catalogo.articoli a
 WHERE a.id = t.articolo_id;

ALTER TABLE vendite.promo_articoli
    DISABLE TRIGGER trg_promo_articoli_a10_guard_data_driven_ins_upd;

INSERT INTO vendite.promo_articoli(
    codice, descrizione, articolo_id, uom_id,
    tipo_variazione, valore_variazione, valido_dal, valido_al)
SELECT v.codice, 'Test vincoli temporali', a.articolo_id, a.uom_id,
       'PERCENTUALE', 10, (SELECT d FROM tmp_oggi) + v.dal, (SELECT d FROM tmp_oggi) + v.al
  FROM (VALUES (1, 'PGTAP_PROMO_VT_FUT',   30,  60),
               (2, 'PGTAP_PROMO_VT_INI',   -5,   5),
               (3, 'PGTAP_PROMO_VT_SCAD', -60, -30)) AS v(rn, codice, dal, al)
  JOIN tmp_ctx_articoli a ON a.rn = v.rn;

SET CONSTRAINTS ALL IMMEDIATE;

ALTER TABLE vendite.promo_articoli
    ENABLE TRIGGER trg_promo_articoli_a10_guard_data_driven_ins_upd;

-- ============================================================
-- 2. La capability rende la regola, col JSON di sempre
-- ============================================================
SELECT is(
    script.fn_capability_promo_articolo(
        (SELECT id FROM vendite.promo_articoli WHERE codice = 'PGTAP_PROMO_VT_FUT')),
    (SELECT jsonb_build_object(
        'stato_temporale', 'FUTURA', 'can_update', true, 'can_update_reason', NULL,
        'non_editable_fields', '[]'::jsonb,
        'min_valido_dal', (d + 1)::text, 'min_valido_al', d::text) FROM tmp_oggi),
    '10. Capability su una FUTURA: tutto si modifica, date minime domani e oggi');

SELECT is(
    script.fn_capability_promo_articolo(
        (SELECT id FROM vendite.promo_articoli WHERE codice = 'PGTAP_PROMO_VT_INI')),
    (SELECT jsonb_build_object(
        'stato_temporale', 'INIZIATA', 'can_update', true, 'can_update_reason', NULL,
        'non_editable_fields',
            '["codice","articolo_id","uom_id","tipo_variazione","valore_variazione","valido_dal","attivo"]'::jsonb,
        'min_valido_dal', NULL, 'min_valido_al', d::text) FROM tmp_oggi),
    '11. Capability su una INIZIATA: le colonne ferme nell''ordine di sempre, fine da oggi');

SELECT is(
    script.fn_capability_promo_articolo(
        (SELECT id FROM vendite.promo_articoli WHERE codice = 'PGTAP_PROMO_VT_SCAD')),
    jsonb_build_object(
        'stato_temporale', 'SCADUTA', 'can_update', false, 'can_update_reason', 'PROMO_SCADUTA_IMMUTABILE',
        'non_editable_fields',
            '["codice","descrizione","articolo_id","uom_id","tipo_variazione","valore_variazione","valido_dal","valido_al","attivo","meta"]'::jsonb,
        'min_valido_dal', NULL, 'min_valido_al', NULL),
    '12. Capability su una SCADUTA: non si modifica, col motivo');

SELECT is(
    (SELECT count(*)::int
       FROM vendite.promo_articoli pa,
            LATERAL vendite.fn_promo_vincoli_temporali(pa.valido_dal, pa.valido_al, (SELECT d FROM tmp_oggi)) v
      WHERE pa.codice LIKE 'PGTAP\_PROMO\_VT\_%'
        AND script.fn_capability_promo_articolo(pa.id) -> 'non_editable_fields'
            = to_jsonb(v.colonne_ferme)),
    3,
    '13. Su ogni stato le colonne ferme della capability sono quelle della regola');

SELECT ok(
    script.fn_capability_promo_articolo(-1) IS NULL,
    '14. Capability di una promo che non esiste: NULL');

-- ============================================================
-- 3. Il guard rifiuta il cambio di ogni colonna ferma
-- ============================================================
-- Un cambio per colonna di dominio. Il guard parla in a03, prima della chiave
-- inesistente e dei vincoli: il valore nuovo non deve essere valido.
CREATE TEMP TABLE tmp_cambi(colonna text PRIMARY KEY, set_sql text NOT NULL);
INSERT INTO tmp_cambi VALUES
    ('codice',            $$codice = codice || '_X'$$),
    ('descrizione',       $$descrizione = descrizione || ' X'$$),
    ('articolo_id',       $$articolo_id = '00000000-0000-0000-0000-000000000001'::uuid$$),
    ('uom_id',            $$uom_id = -1$$),
    ('tipo_variazione',   $$tipo_variazione = 'VALORE_FISSO'$$),
    ('valore_variazione', $$valore_variazione = valore_variazione + 1$$),
    ('valido_dal',        $$valido_dal = valido_dal + 1$$),
    ('valido_al',         $$valido_al = valido_al + 1$$),
    ('attivo',            $$attivo = NOT attivo$$),
    ('meta',              $$meta = coalesce(meta, '{}'::jsonb) || '{"pgtap": 1}'::jsonb$$);

CREATE TEMP TABLE tmp_esiti(stato text, colonna text, codice text);

DO $esiti$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT s.stato, s.codice_promo, c.colonna, c.set_sql
          FROM (VALUES ('INIZIATA', 'PGTAP_PROMO_VT_INI'),
                       ('SCADUTA',  'PGTAP_PROMO_VT_SCAD')) AS s(stato, codice_promo)
          JOIN vendite.promo_articoli pa ON pa.codice = s.codice_promo
          CROSS JOIN LATERAL vendite.fn_promo_vincoli_temporali(
                pa.valido_dal, pa.valido_al, script.fn_data_operativa()) v
          JOIN tmp_cambi c ON c.colonna = ANY (v.colonne_ferme)
    LOOP
        INSERT INTO tmp_esiti VALUES (
            r.stato, r.colonna,
            dbops.fn_pgtap_codice_errore(format(
                'UPDATE vendite.promo_articoli SET %s WHERE codice = %L', r.set_sql, r.codice_promo)));
    END LOOP;
END
$esiti$;

-- L'elenco dei casi copre l'elenco della regola: una colonna ferma senza il
-- suo cambio in tmp_cambi resta fuori dal giro, e qui fa rosso.
SELECT is(
    (SELECT array_agg(c ORDER BY c)
       FROM unnest((SELECT colonne_ferme FROM vendite.fn_promo_vincoli_temporali(
                        (SELECT d - 9 FROM tmp_oggi), (SELECT d - 1 FROM tmp_oggi),
                        (SELECT d FROM tmp_oggi)))) AS u(c)
      WHERE NOT EXISTS (SELECT 1 FROM tmp_cambi t WHERE t.colonna = u.c)),
    NULL::text[],
    '15. Ogni colonna ferma ha il suo caso di cambio');

SELECT is(
    (SELECT count(*)::int FROM tmp_esiti WHERE stato = 'INIZIATA'),
    7,
    '16. INIZIATA: provate le sette colonne ferme');

SELECT is(
    (SELECT array_agg(colonna || '=' || coalesce(codice, '(passa)') ORDER BY colonna)
       FROM tmp_esiti WHERE stato = 'INIZIATA' AND codice IS DISTINCT FROM 'E_PROMO_INIZIATA_CAMPI_RISTRETTI'),
    NULL::text[],
    '17. INIZIATA: ogni colonna ferma -> E_PROMO_INIZIATA_CAMPI_RISTRETTI');

SELECT is(
    (SELECT count(*)::int FROM tmp_esiti WHERE stato = 'SCADUTA'),
    10,
    '18. SCADUTA: provate le dieci colonne ferme');

SELECT is(
    (SELECT array_agg(colonna || '=' || coalesce(codice, '(passa)') ORDER BY colonna)
       FROM tmp_esiti WHERE stato = 'SCADUTA' AND codice IS DISTINCT FROM 'E_PROMO_SCADUTA_IMMUTABILE'),
    NULL::text[],
    '19. SCADUTA: ogni colonna ferma -> E_PROMO_SCADUTA_IMMUTABILE');

-- Le colonne fuori dall'elenco della regola passano sulla INIZIATA.
SELECT lives_ok(
    $$UPDATE vendite.promo_articoli
         SET descrizione = 'Descr nuova',
             valido_al   = valido_al + 1,
             meta        = coalesce(meta, '{}'::jsonb) || '{"pgtap": 2}'::jsonb
       WHERE codice = 'PGTAP_PROMO_VT_INI'$$,
    '20. INIZIATA: descrizione, fine e meta, fuori dalle ferme, si cambiano');

-- Le date minime della regola sono quelle del guard delle date: l'inizio di
-- una FUTURA a domani passa, a oggi no.
SELECT lives_ok(
    $$UPDATE vendite.promo_articoli
         SET valido_dal = script.fn_data_operativa() + 1
       WHERE codice = 'PGTAP_PROMO_VT_FUT'$$,
    '21. FUTURA: l''inizio alla data minima della regola (domani) passa');

-- ============================================================
-- 4. I tre lettori leggono la regola
-- ============================================================
-- prosrc di una plpgsql e' il testo com'e' scritto: il nome qualificato c'e'
-- per chiunque legga.
SELECT is(
    (SELECT array_agg(p.oid::regprocedure::text ORDER BY p.oid)
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('vendite.trgfn_promo_articoli_guard_campi_fermi()'::regprocedure,
                      'vendite.trgfn_promo_articoli_guard_data_driven()'::regprocedure,
                      'script.fn_capability_promo_articolo(bigint)'::regprocedure)
        AND p.prosrc NOT LIKE '%vendite.fn_promo_vincoli_temporali(%'),
    NULL::text[],
    '22. I due guard e la capability chiamano vendite.fn_promo_vincoli_temporali');

-- Nessuna copia dell'elenco nei lettori: il primo nome che la sola INIZIATA
-- ferma non compare piu' come letterale nei loro corpi.
SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('vendite.trgfn_promo_articoli_guard_campi_fermi()'::regprocedure,
                      'script.fn_capability_promo_articolo(bigint)'::regprocedure)
        AND p.prosrc LIKE '%"tipo_variazione"%' OR p.oid IN (
                      'vendite.trgfn_promo_articoli_guard_campi_fermi()'::regprocedure)
        AND p.prosrc LIKE '%NEW.tipo_variazione%'),
    0,
    '23. Nessun elenco di colonne ferme ricopiato nei lettori');

SELECT is(
    (SELECT provolatile::text FROM pg_catalog.pg_proc
      WHERE oid = 'vendite.fn_promo_vincoli_temporali(date,date,date)'::regprocedure),
    'i',
    '24. La regola e'' IMMUTABLE: il giorno lo passa chi chiama');

SELECT * FROM finish();
ROLLBACK;
