-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2027 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: «questo business e' pronto?», anagrafiche.fn_business_pronto.
-- Riferimento: brief-db-be-fe-business-pronto §8; changeSet 20261230-44 … -56.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - una riga per azienda in uso (accesa e non ritirata) nel perimetro di chi chiama e per business che
--     l'azienda gestisce;
--   - pronto = nessun blocco; l'avviso non lo cambia;
--   - ogni blocco compare quando la configurazione manca e sparisce quando c'e':
--     qui si costruisce la mancanza, non si legge la configurazione di oggi.
--
-- Il business e' un'utility del test, accesa su due aziende del test.
--
-- Elenco test (plan 29):
--   un business appena creato
--    1) una riga sola per l'azienda dell'operatore, non supportato
--    2) … non pronto: ruolo cliente e tipi di listino, in quest'ordine
--    3) … e l'avviso del listino
--    4) ogni motivo porta reason, reason_key e dettaglio
--   il perimetro
--    5) l'operatore non vede l'altra azienda, nemmeno chiedendola per id
--    6) il super admin vede le due aziende
--    7) senza utente di sessione: nessuna riga
--    8) un business che l'azienda puo' accendere ma non gestisce non ha riga
--   il predicato dei tipi di listino
--    9) coppia assente, parametri NULL: false, mai NULL
--   si completa la configurazione
--   10) ammesso il ruolo cliente: resta il solo blocco dei tipi
--   11) ammesso un tipo: pronto, con l'avviso ancora acceso
--   12) … e il predicato risponde true; spenta la coppia, false
--   13) un listino in bozza non spegne l'avviso
--   14) un listino con la versione attiva si'
--   i registri dei documenti
--   15) registro dell'ordine spento: REGISTRO_DOCUMENTO_MANCANTE con la sola famiglia
--   16) … vale per il business, non per l'altra azienda
--   17) un registro del solo business lo copre
--   18) … ma non copre chi chiede senza utility
--   i registri delle fatture
--   19) una coppia scollegata: REGISTRO_FATTURE_MANCANTE con quella coppia
--   20) … la stessa che ferma vendite.fn_get_registro_id
--   21) … coperta da un registro del solo business: per il business non manca piu'
--   22) … e per chi provisiona (senza utility) manca ancora
--   i passi di fatturazione
--   23) un passo del business con due processi, uno senza regola: un avviso, che lo nomina
--   24) … lo stesso di cui vendite.fn_get_pipeline_task_policy non trova la regola
--   25) una regola spenta e' una regola che manca
--   26) accese le due regole: nessun avviso
--   i documenti che vengono dopo la fattura
--   27) spenti i registri di reso e distinta: un avviso, il business resta pronto
--   28) scollegata la nota di credito: un avviso, il business resta pronto
--   l'azienda
--   29) ritirata, non ha piu' righe; con una data futura si'
-- ------------------------------------------------------------

BEGIN;

-- Il mondo prima del contesto: l'azienda A col suo operatore, e B.
CREATE TEMP TABLE _e ON COMMIT DROP AS
SELECT ceo.soggetto_ruolo_id AS sr_a, ceo.auth_user_id
  FROM dbops.fn_pgtap_crea_emittente_operatore() ceo;
ALTER TABLE _e ADD COLUMN sr_b bigint;
UPDATE _e SET sr_b = (SELECT e.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_emittente('PGTBPRB'::varchar) e);

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _e)); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(29);

-- ============================================================
-- Fixture: un business nuovo, acceso sulle due aziende
-- ============================================================
CREATE TEMP TABLE _u ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO config.utilities (codice, codice_interno, descrizione)
    SELECT c.codice, c.codice, 'pgTAP business ' || c.codice
      FROM (SELECT 'BPR' || upper(substr(md5(clock_timestamp()::text), 1, 6)) AS codice) c
    RETURNING id)
SELECT id FROM ins;

INSERT INTO config.utilities_tipi_ruolo (utility_id, tipo_ruolo_id, attivo)
SELECT u.id, t.id, true FROM _u u, config.tipi_ruoli t WHERE t.codice_interno = 'EF';
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
SELECT e.sr_a, u.id FROM _e e, _u u
UNION ALL
SELECT e.sr_b, u.id FROM _e e, _u u;

-- Un tipo di listino che non e' una quota fissa (il builder del listino la scarta).
CREATE TEMP TABLE _t ON COMMIT DROP AS
SELECT lt.id FROM config.listini_tipologie lt
 WHERE lt.attivo AND lt.e_quota_fissa IS NOT TRUE
 ORDER BY lt.ordinamento, lt.id LIMIT 1;

-- La coppia (tipo documento, natura FATTURA) che il test scollega.
CREATE TEMP TABLE _c ON COMMIT DROP AS
SELECT t.id AS tipo_id, n.id AS natura_id
  FROM config.tipi_doc_fiscale t CROSS JOIN config.nature_doc_fiscale n
 WHERE t.attivo IS TRUE AND n.attivo IS TRUE AND n.codice_interno = 'FATTURA'
 ORDER BY t.id, n.id LIMIT 1;

-- Il codice dell'errore che uno statement solleva, 'ok' se passa.
CREATE FUNCTION pg_temp.codice(p_sql text) RETURNS text LANGUAGE plpgsql AS $f$
DECLARE v_codice text;  -- un nome d'errore, nessuna colonna
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $f$;

-- L'esito per un'azienda, in una riga di testo: pronto | blocchi | avvisi.
CREATE FUNCTION pg_temp.esito(p_sr bigint) RETURNS text LANGUAGE sql AS $f$
    SELECT b.pronto::text
           || '|' || coalesce((SELECT string_agg(m ->> 'reason', ',' ORDER BY o)
                                 FROM jsonb_array_elements(b.blocchi) WITH ORDINALITY x(m, o)), '')
           || '|' || coalesce((SELECT string_agg(m ->> 'reason', ',' ORDER BY o)
                                 FROM jsonb_array_elements(b.avvisi) WITH ORDINALITY x(m, o)), '')
      FROM anagrafiche.fn_business_pronto(p_sr) b
     WHERE b.utility_id = (SELECT id FROM _u)
$f$;

-- Il dettaglio di un blocco o di un avviso.
CREATE FUNCTION pg_temp.dettaglio(p_sr bigint, p_reason text) RETURNS jsonb LANGUAGE sql AS $f$
    SELECT m -> 'dettaglio'
      FROM anagrafiche.fn_business_pronto(p_sr) b, jsonb_array_elements(b.blocchi || b.avvisi) m
     WHERE b.utility_id = (SELECT id FROM _u) AND m ->> 'reason' = p_reason
$f$;

-- ============================================================
-- 1-4) Un business appena creato
-- ============================================================
SELECT is(
    (SELECT count(*)::text || '/' || bool_or(b.supportato)::text
       FROM anagrafiche.fn_business_pronto() b
      WHERE b.utility_id = (SELECT id FROM _u)),
    '1/false',
    '1) una riga sola, quella dell''azienda dell''operatore, e il business non e'' supportato');

SELECT is(
    (SELECT split_part(pg_temp.esito(sr_a), '|', 1) || '|' || split_part(pg_temp.esito(sr_a), '|', 2) FROM _e),
    'false|RUOLO_CLIENTE_NON_AMMESSO,NESSUN_TIPO_LISTINO',
    '2) un business appena creato non e'' pronto: ruolo cliente e tipi di listino, in quest''ordine');

SELECT is(
    (SELECT split_part(pg_temp.esito(sr_a), '|', 3) FROM _e),
    'NESSUN_LISTINO_CON_PREZZO',
    '3) … e ha l''avviso del listino');

SELECT is(
    (SELECT count(*) FILTER (WHERE m ->> 'reason_key' ~ '^anagrafiche\.business_pronto\.(blocco_reason|controllo_avviso)\.'
                               AND right(m ->> 'reason_key', length(m ->> 'reason')) = lower(m ->> 'reason')
                               AND jsonb_typeof(m -> 'dettaglio') = 'object')::int
       FROM _e, anagrafiche.fn_business_pronto(_e.sr_a) b,
            jsonb_array_elements(b.blocchi || b.avvisi) m
      WHERE b.utility_id = (SELECT id FROM _u)),
    3,
    '4) ogni motivo porta reason, la sua reason_key e un dettaglio');

-- ============================================================
-- 5-8) Il perimetro
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM _e, anagrafiche.fn_business_pronto(_e.sr_b)),
    0,
    '5) l''operatore non vede l''altra azienda, nemmeno chiedendola per id');

CREATE TEMP TABLE _prima ON COMMIT DROP AS
SELECT dbops.fn_pgtap_entra_come_super_admin('business-pronto') AS ctx;

SELECT is(
    (SELECT array_agg(b.emittente_soggetto_ruolo_id ORDER BY b.emittente_soggetto_ruolo_id)
       FROM anagrafiche.fn_business_pronto() b
      WHERE b.utility_id = (SELECT id FROM _u)),
    (SELECT ARRAY[least(sr_a, sr_b), greatest(sr_a, sr_b)] FROM _e),
    '6) il super admin vede le due aziende');

DO $ctx$ BEGIN PERFORM set_config('app.current_user_id', '', false); END $ctx$;
SELECT is(
    (SELECT count(*)::int FROM anagrafiche.fn_business_pronto()),
    0,
    '7) senza utente di sessione: nessuna riga');
DO $ctx$ BEGIN PERFORM dbops.fn_pgtap_rimetti_contesto((SELECT ctx FROM _prima)); END $ctx$;

-- Un secondo business, ammesso per l'azienda e per il cliente ma non acceso su nessuna.
CREATE TEMP TABLE _u2 ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO config.utilities (codice, codice_interno, descrizione)
    SELECT c.codice, c.codice, 'pgTAP business non acceso ' || c.codice
      FROM (SELECT 'BPN' || upper(substr(md5(clock_timestamp()::text), 1, 6)) AS codice) c
    RETURNING id)
SELECT id FROM ins;
INSERT INTO config.utilities_tipi_ruolo (utility_id, tipo_ruolo_id, attivo)
SELECT u.id, t.id, true FROM _u2 u, config.tipi_ruoli t WHERE t.codice_interno IN ('EF', 'CL');
SELECT is(
    (SELECT concat_ws('/',
            (SELECT count(*) FROM anagrafiche.fn_utilities_emittente(_e.sr_a) x WHERE x.utility_id = _u2.id),
            (SELECT count(*) FROM anagrafiche.fn_business_pronto(_e.sr_a) b WHERE b.utility_id = _u2.id))
       FROM _e, _u2),
    '1/0',
    '8) un business che l''azienda puo'' accendere ma non gestisce non ha riga');

-- ============================================================
-- 9-14) Si completa la configurazione
-- ============================================================
SELECT is(
    (SELECT concat_ws('/', config.fn_tipologia_listino_ammessa(_u.id, _t.id),
                           config.fn_tipologia_listino_ammessa(NULL, _t.id),
                           config.fn_tipologia_listino_ammessa(_u.id, NULL)) FROM _u, _t),
    'f/f/f',
    '9) coppia assente o parametro NULL: il predicato dice false, mai NULL');

INSERT INTO config.utilities_tipi_ruolo (utility_id, tipo_ruolo_id, attivo)
SELECT u.id, t.id, true FROM _u u, config.tipi_ruoli t WHERE t.codice_interno = 'CL';
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'false|NESSUN_TIPO_LISTINO|NESSUN_LISTINO_CON_PREZZO',
    '10) ammesso il ruolo cliente, resta il solo blocco dei tipi di listino');

DO $f$ BEGIN PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), true); END $f$;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||NESSUN_LISTINO_CON_PREZZO',
    '11) ammesso un tipo il business e'' pronto: l''avviso non lo ferma');

CREATE TEMP TABLE _pred ON COMMIT DROP AS
SELECT config.fn_tipologia_listino_ammessa(_u.id, _t.id) AS accesa, NULL::boolean AS spenta FROM _u, _t;
DO $f$ BEGIN PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), false); END $f$;
UPDATE _pred SET spenta = (SELECT config.fn_tipologia_listino_ammessa(_u.id, _t.id) FROM _u, _t);
DO $f$ BEGIN PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), true); END $f$;
SELECT is(
    (SELECT accesa::text || '/' || spenta::text FROM _pred),
    'true/false',
    '12) … il predicato risponde true sulla coppia accesa e false su quella spenta');

CREATE TEMP TABLE _bozza ON COMMIT DROP AS
SELECT l.* FROM _u, dbops.fn_pgtap_crea_listino(_u.id, 'bozza', p_in_bozza => true) l;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||NESSUN_LISTINO_CON_PREZZO',
    '13) un listino in bozza non spegne l''avviso');

CREATE TEMP TABLE _listino ON COMMIT DROP AS
SELECT l.* FROM _u, dbops.fn_pgtap_crea_listino(_u.id, 'attivo') l;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||',
    '14) un listino con la versione attiva lo spegne');

-- ============================================================
-- 15-18) I registri dei documenti
-- ============================================================
UPDATE vendite.registri_fatturazione r SET attivo = false
  FROM _e WHERE r.emittente_soggetto_ruolo_id = _e.sr_a AND r.famiglia_documento = 'ORDINE_VENDITA';
SELECT is(
    (SELECT pg_temp.esito(sr_a) || ' ' ||
            (SELECT string_agg(f ->> 'famiglia_documento', ',')
               FROM jsonb_array_elements(pg_temp.dettaglio(sr_a, 'REGISTRO_DOCUMENTO_MANCANTE') -> 'famiglie') f)
       FROM _e),
    'false|REGISTRO_DOCUMENTO_MANCANTE| ORDINE_VENDITA',
    '15) spento il registro dell''ordine: un blocco, che nomina la sola famiglia scoperta');

SELECT is(
    (SELECT count(*)::int FROM _e, _u, vendite.fn_famiglie_senza_registro(_e.sr_b, _u.id)),
    0,
    '16) … e l''altra azienda, col suo registro acceso, non ne ha');

INSERT INTO vendite.registri_fatturazione (codice, descrizione, famiglia_documento,
        emittente_soggetto_ruolo_id, utility_id, reset_policy, attivo)
SELECT 'PGTBP-ORD', 'pgTAP ordini del business', 'ORDINE_VENDITA', _e.sr_a, _u.id, 'ANNUALE', true FROM _e, _u;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||',
    '17) un registro del solo business copre il business');

SELECT is(
    (SELECT string_agg(k.famiglia_documento, ',') FROM _e, vendite.fn_famiglie_senza_registro(_e.sr_a) k),
    'ORDINE_VENDITA',
    '18) … ma non chi chiede senza utility');

-- ============================================================
-- 19-22) I registri delle fatture
-- ============================================================
DELETE FROM vendite.tipi_doc_fiscale_registri m
 USING _c, _e, vendite.registri_fatturazione r
 WHERE m.tipo_doc_fiscale_id = _c.tipo_id AND m.natura_doc_id = _c.natura_id
   AND r.id = m.registro_id AND r.emittente_soggetto_ruolo_id = _e.sr_a;
SELECT is(
    (SELECT pg_temp.esito(sr_a) || ' ' ||
            (SELECT string_agg(concat_ws('-', k ->> 'tipo_doc_fiscale_id', k ->> 'natura_doc_id'), ',')
               FROM jsonb_array_elements(pg_temp.dettaglio(sr_a, 'REGISTRO_FATTURE_MANCANTE') -> 'coppie') k)
       FROM _e),
    (SELECT 'false|REGISTRO_FATTURE_MANCANTE| ' || tipo_id || '-' || natura_id FROM _c),
    '19) scollegata una coppia (tipo documento, natura): un blocco, che nomina quella coppia');

SELECT is(
    (SELECT pg_temp.codice(format('SELECT * FROM vendite.fn_get_registro_id(%s, %s, %s, %s)', _c.tipo_id, _c.natura_id, _u.id, _e.sr_a))
       FROM _c, _u, _e),
    'E_CONFIG_MANCANTE',
    '20) … la stessa coppia su cui chi emette si ferma');

WITH reg AS (
    INSERT INTO vendite.registri_fatturazione (codice, descrizione, famiglia_documento,
            emittente_soggetto_ruolo_id, utility_id, reset_policy, attivo)
    SELECT 'PGTBP-FAT', 'pgTAP fatture del business', 'FATTURA', _e.sr_a, _u.id, 'ANNUALE', true FROM _e, _u
    RETURNING id)
SELECT id INTO TEMP TABLE _reg FROM reg;
INSERT INTO vendite.tipi_doc_fiscale_registri (tipo_doc_fiscale_id, natura_doc_id, registro_id)
SELECT _c.tipo_id, _c.natura_id, _reg.id FROM _c, _reg;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||',
    '21) … coperta da un registro del solo business, per il business non manca piu''');

SELECT is(
    (SELECT string_agg(k.tipo_doc_fiscale_id || '-' || k.natura_doc_id, ',')
       FROM _e, vendite.fn_coppie_fattura_scoperte(_e.sr_a) k),
    (SELECT tipo_id || '-' || natura_id FROM _c),
    '22) … e per chi provisiona, senza utility, manca ancora');

-- ============================================================
-- 23-26) I passi di fatturazione scritti per il business
-- ============================================================
WITH p AS (
    INSERT INTO vendite.fatturazione_pipeline (descrizione, stato_doc_fiscale_id, tipo_lotto, utility_id, processi)
    SELECT 'pgTAP passo del business', fp.stato_doc_fiscale_id, fp.tipo_lotto, _u.id,
           '[{"fase": 1, "task": "pgtap_con_regola"}, {"fase": 2, "task": "pgtap_senza_regola"}, {"fase": 3, "task": "pgtap_senza_regola"}]'::jsonb
      FROM _u, (SELECT x.stato_doc_fiscale_id, x.tipo_lotto
                  FROM vendite.fatturazione_pipeline x
                 WHERE x.attivo IS TRUE ORDER BY x.id LIMIT 1) fp
    RETURNING id)
SELECT id INTO TEMP TABLE _p FROM p;
INSERT INTO vendite.fatturazione_pipeline_task_policy (pipeline_id, task_code)
SELECT _p.id, 'pgtap_con_regola' FROM _p;
SELECT is(
    (SELECT pg_temp.esito(sr_a) || ' ' ||
            (SELECT string_agg(concat_ws('-', k ->> 'pipeline_id', k ->> 'task_code'), ',')
               FROM jsonb_array_elements(pg_temp.dettaglio(sr_a, 'PASSO_FATTURAZIONE_SENZA_REGOLA') -> 'processi') k)
       FROM _e),
    (SELECT 'true||PASSO_FATTURAZIONE_SENZA_REGOLA ' || _p.id || '-pgtap_senza_regola' FROM _p),
    '23) un passo del business con un processo senza regola: un avviso, che lo nomina una volta');

SELECT is(
    (SELECT pg_temp.codice(format('SELECT * FROM vendite.fn_get_pipeline_task_policy(%s, %L)', _p.id, 'pgtap_senza_regola')) FROM _p),
    'E_CONFIG_MANCANTE',
    '24) … lo stesso di cui vendite.fn_get_pipeline_task_policy non trova la regola');

INSERT INTO vendite.fatturazione_pipeline_task_policy (pipeline_id, task_code, attivo)
SELECT _p.id, 'pgtap_senza_regola', false FROM _p;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||PASSO_FATTURAZIONE_SENZA_REGOLA',
    '25) una regola spenta e'' una regola che manca');

UPDATE vendite.fatturazione_pipeline_task_policy t SET attivo = true FROM _p WHERE t.pipeline_id = _p.id;
SELECT is(
    (SELECT pg_temp.esito(sr_a) FROM _e),
    'true||',
    '26) accese le due regole l''avviso sparisce');

-- ============================================================
-- 27-28) I documenti che vengono dopo la prima fattura
-- ============================================================
UPDATE vendite.registri_fatturazione r SET attivo = false
  FROM _e WHERE r.emittente_soggetto_ruolo_id = _e.sr_a
   AND r.famiglia_documento IN ('RESO_VENDITA', 'DISTINTA_INCASSO');
SELECT is(
    (SELECT pg_temp.esito(sr_a) || ' ' ||
            (SELECT string_agg(f ->> 'famiglia_documento', ',' ORDER BY f ->> 'famiglia_documento')
               FROM jsonb_array_elements(pg_temp.dettaglio(sr_a, 'REGISTRO_SUCCESSIVO_MANCANTE') -> 'famiglie') f)
       FROM _e),
    'true||REGISTRO_SUCCESSIVO_MANCANTE DISTINTA_INCASSO,RESO_VENDITA',
    '27) spenti i registri di reso e distinta: un avviso che li nomina, e il business resta pronto');

DELETE FROM vendite.tipi_doc_fiscale_registri m
 USING _c, _e, vendite.registri_fatturazione r, config.nature_doc_fiscale n
 WHERE m.tipo_doc_fiscale_id = _c.tipo_id AND n.codice_interno = 'NOTA_CREDITO' AND m.natura_doc_id = n.id
   AND r.id = m.registro_id AND r.emittente_soggetto_ruolo_id = _e.sr_a;
SELECT is(
    (SELECT pg_temp.esito(sr_a) || ' ' ||
            (SELECT string_agg(concat_ws('-', k ->> 'tipo_doc_fiscale_id', k ->> 'natura_doc_id'), ',')
               FROM jsonb_array_elements(pg_temp.dettaglio(sr_a, 'REGISTRO_NOTE_MANCANTE') -> 'coppie') k)
       FROM _e),
    (SELECT 'true||REGISTRO_NOTE_MANCANTE,REGISTRO_SUCCESSIVO_MANCANTE ' || _c.tipo_id || '-' || n.id
       FROM _c, config.nature_doc_fiscale n WHERE n.codice_interno = 'NOTA_CREDITO'),
    '28) scollegata la nota di credito: un avviso che la nomina, e il business resta pronto');

-- ============================================================
-- 29) L'azienda ritirata (un'azienda con dei business non si spegne: si ritira)
-- ============================================================
DO $ctx$ BEGIN PERFORM dbops.fn_pgtap_entra_come_super_admin('business-pronto'); END $ctx$;
CREATE TEMP TABLE _b ON COMMIT DROP AS
SELECT NULL::bigint AS futura, NULL::bigint AS oggi;
UPDATE anagrafiche.emittenti_fiscali SET obsoleto_dal = script.fn_data_operativa() + 30
 WHERE soggetto_ruolo_id = (SELECT sr_b FROM _e);
UPDATE _b SET futura = (SELECT count(*) FROM anagrafiche.fn_business_pronto((SELECT sr_b FROM _e)) b
                         WHERE b.utility_id = (SELECT id FROM _u));
UPDATE anagrafiche.emittenti_fiscali SET obsoleto_dal = script.fn_data_operativa()
 WHERE soggetto_ruolo_id = (SELECT sr_b FROM _e);
UPDATE _b SET oggi = (SELECT count(*) FROM anagrafiche.fn_business_pronto((SELECT sr_b FROM _e)));
SELECT is(
    (SELECT futura || '/' || oggi FROM _b),
    '1/0',
    '29) l''azienda ha le sue righe fino al giorno del ritiro, poi nessuna');

SELECT * FROM finish();
ROLLBACK;
