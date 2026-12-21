-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: la data del documento sull'offerta commerciale (vendite.offerte_commerciali.data).
--   ChangeSet 20261220-16 ... -21.
-- Brief: brief-db-email-documenti-stampati §7-ter (D-40)
--
-- Elenco test (plan 8):
--   1) la colonna e' un date, NOT NULL, col default degli altri documenti
--   2) chi crea l'offerta senza dirla prende il giorno di oggi dell'azienda
--   3) in bozza si cambia
--   4) l'emissione scrive l'istante e lascia la data com'era
--   5) emessa, non si cambia piu': E_DOC_IDENTITA_FUORI_BOZZA
--   6) la revisione nasce col giorno di oggi, non con la data del padre
--   7) la vista della lista porta la data accanto all'istante di emissione
--   8) la dashboard conta l'anzianita' dalla data del documento, e la competenza dalla validita'
-- ------------------------------------------------------------
BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(8);

-- Le due offerte del mondo: A segue il giro (bozza, emessa, revisionata), B resta in bozza.
CREATE TEMP TABLE _a AS
SELECT * FROM dbops.fn_pgtap_crea_offerta('data documento A');

CREATE TEMP TABLE _b AS
SELECT * FROM dbops.fn_pgtap_crea_offerta('data documento B', 'BOZZA',
                                          (SELECT billing_account_id FROM _a));

DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _a));
END $ctx$;

SELECT is(
    (SELECT format_type(a.atttypid, a.atttypmod) || '|' || a.attnotnull::text || '|'
            || (SELECT count(*) FROM pg_depend d
                 WHERE d.classid = 'pg_attrdef'::regclass AND d.objid = ad.oid
                   AND d.refobjid = 'script.fn_data_operativa()'::regprocedure)::text
       FROM pg_attribute a
       JOIN pg_attrdef ad ON ad.adrelid = a.attrelid AND ad.adnum = a.attnum
      WHERE a.attrelid = 'vendite.offerte_commerciali'::regclass AND a.attname = 'data'),
    'date|true|1',
    '1) data e'' un date, NOT NULL, col default di script.fn_data_operativa()');

SELECT is(
    (SELECT o.data FROM vendite.offerte_commerciali o JOIN _a ON _a.offerta_id = o.id),
    script.fn_data_operativa(),
    '2) l''offerta creata senza dirla prende il giorno di oggi dell''azienda');

UPDATE vendite.offerte_commerciali o SET data = script.fn_data_operativa() - 40
  FROM _a WHERE o.id = _a.offerta_id;

SELECT is(
    (SELECT o.data FROM vendite.offerte_commerciali o JOIN _a ON _a.offerta_id = o.id),
    script.fn_data_operativa() - 40,
    '3) in bozza la data si cambia');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.offerte_commerciali'::regclass,
                                    (SELECT offerta_id FROM _a), 'EMESSA');

SELECT is(
    (SELECT o.data::text || '|' || (o.data_emissione IS NOT NULL)::text
       FROM vendite.offerte_commerciali o JOIN _a ON _a.offerta_id = o.id),
    (script.fn_data_operativa() - 40)::text || '|true',
    '4) l''emissione scrive data_emissione e lascia la data del documento com''era');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.offerte_commerciali SET data = script.fn_data_operativa() WHERE id = %s',
        (SELECT offerta_id FROM _a))),
    'E_DOC_IDENTITA_FUORI_BOZZA',
    '5) emessa, la data non si cambia piu''');

CREATE TEMP TABLE _rev AS
SELECT vendite.fn_crea_revisione_offerta((SELECT offerta_id FROM _a)) AS id;

SELECT is(
    (SELECT o.data FROM vendite.offerte_commerciali o JOIN _rev ON _rev.id = o.id),
    script.fn_data_operativa(),
    '6) la revisione nasce col giorno di oggi, non con la data del padre');

SELECT is(
    (SELECT v.data::text || '|' || (v.data_emissione IS NULL)::text
       FROM vendite.vw_offerte_commerciali_lista v JOIN _b ON _b.offerta_id = v.id),
    script.fn_data_operativa()::text || '|true',
    '7) la vista della lista porta la data anche in bozza, dove l''emissione non c''e'' ancora');

-- B: la data e l'inizio della validita' in due mesi diversi.
UPDATE vendite.offerte_commerciali o
   SET data = DATE '2080-03-20', validita_dal = DATE '2080-05-01'
  FROM _b WHERE o.id = _b.offerta_id;

SELECT is(
    (SELECT v.data_riferimento::text || '|' || v.competenza_mese::text
       FROM vendite.vw_dash_fatturazione_offerte v JOIN _b ON _b.offerta_id = v.documento_id),
    '2080-03-20|2080-05-01',
    '8) la dashboard: anzianita'' dalla data del documento, competenza dall''inizio della validita''');

SELECT * FROM finish();
ROLLBACK;
