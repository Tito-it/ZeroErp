-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la fixture riscrive nella transazione la riga del
--   gestore in config.tipi_ruoli e la sua matrice, e toglie il requisito degli
--   indirizzi del reseller: e' configurazione, che l'applicazione non scrive.
-- pgTAP test per Zero ERP
--
-- Test: un privato non puo' essere reseller (D-R-32 di Tid, 2026-12-20).
--   «Privato» e' anagrafiche.fn_natura_e_privato: la persona fisica la cui natura
--   di dettaglio non ammette la partita IVA. La ditta individuale resta ammessa.
--   La regola sta in un flag del tipo di ruolo (config.tipi_ruoli.privato_ammesso,
--   D-R-33 (a)), e una funzione sola la compone con la matrice delle
--   macro-tipologie: anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo. La leggono
--   il guard della nascita del ruolo, la check del cambio di natura e la domanda
--   d'iscrizione.
-- Oggetti: config.tipi_ruoli.privato_ammesso,
--   anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo,
--   anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa,
--   anagrafiche.fn_check_cambio_natura_soggetto (motivo
--   E_CAMBIO_NATURA_RUOLI_NON_AMMESSI), anagrafiche.fn_nature_proponibili_soggetto,
--   anagrafiche.fn_registra_iscrizione.
-- ChangeSet: 20261219-66 … -71.
-- Brief: brief-db-reseller §6.6.7, §6.6.8.
--
-- Elenco test (plan 18):
--   La colonna e il seed
--    1) privato_ammesso: boolean, NOT NULL, default true
--    2) il seed: il reseller non ammette il privato
--   Il building block (costruito sul gestore, GE: flag e matrice riscritti qui)
--    3) SQL BEGIN ATOMIC, STABLE, INVOKER; l'app la esegue
--    4) flag acceso, nessuna matrice: ogni natura ammessa, il ruolo non vincolato
--    5) flag spento, nessuna matrice: tutte tranne il privato, il ruolo vincolato
--    6) flag spento e matrice della sola persona giuridica: solo le sue nature
--    7) flag spento e matrice della persona fisica: la ditta individuale si', il privato no
--    8) tipo di ruolo NULL: libero, come la matrice
--   La nascita del ruolo RE
--    9) un INSERT diretto su un privato -> E_RUOLO_NATURA_NON_AMMESSA
--   10) ... con la frase che nomina il ruolo e la natura di dettaglio
--   11) su una ditta individuale passa
--   12) dalla madre fn_crea_reseller, su un privato -> E_RUOLO_NATURA_NON_AMMESSA
--   13) da script.fn_get_or_create_soggetto_ruolo, su un privato -> lo stesso
--   Il cambio di natura
--   14) la ditta individuale reseller che diventa privato: il motivo
--       E_CAMBIO_NATURA_RUOLI_NON_AMMESSI, con la chiave e il ruolo nella frase
--   15) la ditta individuale senza ruoli che lo vietano: nessun motivo dei ruoli
--   16) fn_nature_proponibili_soggetto: il privato non e' proponibile al reseller,
--       e il motivo e' quello dei ruoli
--   Una sede sola (regola del 2)
--   17) il guard, la check e l'iscrizione chiamano il building block nuovo
--   18) il building block nuovo chiama la matrice e il privato dai loro BB
--       (pg_depend), senza rileggerne le tabelle
--
-- Scopo:
--   ogni caso si COSTRUISCE: i soggetti dal builder, colla natura del caso; il
--   gestore come ruolo di prova del building block, con la sua riga di catalogo e
--   la sua matrice riscritte nella transazione. Nessun caso dipende dalle righe di
--   oggi, tranne il 2, che legge il seed (il contratto).
--   ⚠️ Il cambio di natura si prova sulla check, non sull'UPDATE: la ditta
--     individuale ha la partita IVA, e il cambio verso il privato la rifiuta
--     prima (E_CAMBIO_NATURA_PIVA_NON_APPLICABILE, primo motivo). Che il guard
--     del cambio sollevi il primo motivo della check lo prova
--     test-cambio-natura-soggetto-v1.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre la fixture: un'azienda col suo
--   operatore, per la madre del reseller.
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(18);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _op AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _op));
END $ctx$;

-- Esegue un'istruzione coi vincoli differiti e la annulla: 'ok' se passa, il
-- codice di dominio (o il vincolo, o lo SQLSTATE) se no. I controlli differiti
-- della nascita del ruolo non scattano: la prova si annulla prima del COMMIT.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_sqlstate text;  -- diagnostica, nessuna colonna
    v_vincolo  text;
BEGIN
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;
        EXECUTE p_sql;
        RAISE EXCEPTION 'prova: si annulla' USING ERRCODE = 'ZL801';
    EXCEPTION
        WHEN SQLSTATE 'ZL801' THEN
            SET CONSTRAINTS ALL IMMEDIATE;
            RETURN 'ok';
    END;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_sqlstate = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN COALESCE(script.fn_codice_dominio(v_sqlstate, v_vincolo), NULLIF(v_vincolo, ''), v_sqlstate);
END $$;

CREATE TEMP TABLE _f AS
SELECT (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'GE') AS ge,
       (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'RE') AS re,
       (SELECT COALESCE(tr.descrizione, tr.codice_interno) FROM config.tipi_ruoli tr
         WHERE tr.codice_interno = 'RE') AS re_nome,
       (SELECT min(d.id) FROM config.tipi_soggetto_dettaglio d WHERE d.codice_interno = 'PR') AS pr,
       (SELECT min(d.id) FROM config.tipi_soggetto_dettaglio d WHERE d.codice_interno = 'DI') AS di,
       script.fn_data_operativa() AS oggi;

-- Le nature di dettaglio che il ruolo ammette, in una stringa:
-- codice_interno:ammessa:vincolato, in ordine di id.
CREATE OR REPLACE FUNCTION pg_temp.nature(p_tipo_ruolo_id integer) RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(d.codice_interno || ':' || n.ammessa || ':' || n.vincolato, ',' ORDER BY d.id)
      FROM anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(p_tipo_ruolo_id, (SELECT oggi FROM _f)) n
      JOIN config.tipi_soggetto_dettaglio d ON d.id = n.tipo_soggetto_dettaglio_id
$$;

-- L'atteso, dal catalogo delle nature: p_ammessa dice quali, il ruolo e' vincolato o no.
-- Il booleano passa da ::text, come nella concatenazione di pg_temp.nature: 'true',
-- non il 'f' dell'output di format e concat_ws.
CREATE OR REPLACE FUNCTION pg_temp.atteso(p_ammessa text, p_vincolato boolean) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_out text;  -- la stringa attesa, nessuna colonna
BEGIN
    EXECUTE format(
        'SELECT string_agg(d.codice_interno || '':'' || (%s) || '':'' || %L, '','' ORDER BY d.id)
           FROM config.tipi_soggetto_dettaglio d', p_ammessa, p_vincolato::text)
       INTO v_out;
    RETURN v_out;
END $$;

-- Il gestore come ruolo di prova: la matrice tolta, il flag riscritto caso per caso.
DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ge FROM _f);

CREATE OR REPLACE FUNCTION pg_temp.riga(p_tipo_soggetto text) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO config.tipi_ruoli_nature_ammesse (id, tipo_ruolo_id, tipo_soggetto_id, attivo)
    SELECT (SELECT max(id) + 1000 FROM config.tipi_ruoli_nature_ammesse),
           (SELECT ge FROM _f), p_tipo_soggetto, true
$$;

-- Il requisito degli indirizzi del reseller, costruito VUOTO: e' configurazione
-- dell'amministratore, non l'oggetto del test (come test-reseller-billing-account-v1).
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT re FROM _f);

-- I soggetti: un privato, una ditta individuale col ruolo reseller, una senza ruoli.
CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Nonreseller', 'Privato', (SELECT pr FROM _f)) AS privato,
       dbops.fn_pgtap_crea_soggetto_pf('Nonreseller', 'Ditta',   (SELECT di FROM _f)) AS ditta,
       dbops.fn_pgtap_crea_soggetto_pf('Nonreseller', 'Libera',  (SELECT di FROM _f)) AS ditta_libera;

SET CONSTRAINTS ALL DEFERRED;
INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id)
SELECT (SELECT ditta FROM _s), (SELECT re FROM _f);
SET CONSTRAINTS ALL IMMEDIATE;

-- ============================================================
-- 1-2. La colonna e il seed
-- ============================================================
SELECT is(
    (SELECT concat_ws('|', format_type(a.atttypid, a.atttypmod), a.attnotnull,
                      pg_get_expr(d.adbin, d.adrelid))
       FROM pg_attribute a
       LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
      WHERE a.attrelid = 'config.tipi_ruoli'::regclass
        AND a.attname = 'privato_ammesso' AND NOT a.attisdropped),
    'boolean|t|true',
    '1) privato_ammesso: boolean, NOT NULL, default true');

SELECT is(
    (SELECT tr.privato_ammesso FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'RE'),
    false,
    '2) il seed: il reseller non ammette il privato');

-- ============================================================
-- 3-8. Il building block
-- ============================================================
SELECT is(
    (SELECT concat_ws('|', l.lanname, p.prosqlbody IS NOT NULL, p.provolatile, p.prosecdef,
                      has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))
       FROM pg_proc p JOIN pg_language l ON l.oid = p.prolang
      WHERE p.oid = 'anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(integer, date)'::regprocedure),
    'sql|t|s|f|t',
    '3) SQL BEGIN ATOMIC, STABLE, INVOKER, eseguibile dall''app');

UPDATE config.tipi_ruoli SET privato_ammesso = true WHERE id = (SELECT ge FROM _f);
SELECT is(pg_temp.nature((SELECT ge FROM _f)), pg_temp.atteso('true', false),
    '4) flag acceso, nessuna matrice: ogni natura ammessa, il ruolo non vincolato');

UPDATE config.tipi_ruoli SET privato_ammesso = false WHERE id = (SELECT ge FROM _f);
SELECT is(pg_temp.nature((SELECT ge FROM _f)),
    pg_temp.atteso('NOT anagrafiche.fn_natura_e_privato(d.id)', true),
    '5) flag spento, nessuna matrice: tutte le nature tranne il privato, il ruolo vincolato');

SELECT pg_temp.riga('PG');
SELECT is(pg_temp.nature((SELECT ge FROM _f)), pg_temp.atteso($$d.tipo_soggetto_id = 'PG'$$, true),
    '6) flag spento e matrice della sola persona giuridica: solo le sue nature');

DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ge FROM _f);
SELECT pg_temp.riga('PF');
SELECT is(pg_temp.nature((SELECT ge FROM _f)),
    pg_temp.atteso($$d.tipo_soggetto_id = 'PF' AND NOT anagrafiche.fn_natura_e_privato(d.id)$$, true),
    '7) flag spento e matrice della persona fisica: la ditta individuale si'', il privato no');

SELECT is(pg_temp.nature(NULL), pg_temp.atteso('true', false),
    '8) tipo di ruolo NULL: libero, come la matrice');

-- ============================================================
-- 9-13. La nascita del ruolo RE
-- ============================================================
SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                          (SELECT privato FROM _s), (SELECT re FROM _f))),
    'E_RUOLO_NATURA_NON_AMMESSA',
    '9) il ruolo reseller su un privato, da un INSERT diretto: rifiutato');

SELECT throws_like(
    format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
           (SELECT privato FROM _s), (SELECT re FROM _f)),
    (SELECT format('%%%s%%%s%%', f.re_nome, d.descrizione)
       FROM _f f JOIN config.tipi_soggetto_dettaglio d ON d.id = f.pr),
    '10) la frase nomina il ruolo e la natura di dettaglio (il privato), non la sola macro-tipologia');

SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                          (SELECT ditta_libera FROM _s), (SELECT re FROM _f))),
    'ok',
    '11) il ruolo reseller su una ditta individuale passa');

SELECT is(
    pg_temp.codice(format($q$SELECT * FROM anagrafiche.fn_crea_reseller(%L, '{"descrizione": "Privato pgTAP"}'::jsonb)$q$,
                          (SELECT privato FROM _s))),
    'E_RUOLO_NATURA_NON_AMMESSA',
    '12) dalla madre fn_crea_reseller, su un privato: rifiutato');

SELECT is(
    pg_temp.codice(format($q$SELECT script.fn_get_or_create_soggetto_ruolo(%L, 'RE')$q$,
                          (SELECT privato FROM _s))),
    'E_RUOLO_NATURA_NON_AMMESSA',
    '13) da script.fn_get_or_create_soggetto_ruolo, su un privato: rifiutato');

-- ============================================================
-- 14-16. Il cambio di natura
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT x.k, m.motivo
  FROM (VALUES ('ditta'), ('ditta_libera')) x(k)
  CROSS JOIN LATERAL (
      SELECT s.* FROM anagrafiche.soggetti s
       WHERE s.id = CASE x.k WHEN 'ditta' THEN (SELECT ditta FROM _s) ELSE (SELECT ditta_libera FROM _s) END) s
  CROSS JOIN LATERAL jsonb_array_elements(
      anagrafiche.fn_check_cambio_natura_soggetto(s.id, (SELECT pr FROM _f), NULL, s.cliente_pa, s.split_payment)) m(motivo);

SELECT is(
    (SELECT concat_ws('|', m.motivo ->> 'reason', m.motivo ->> 'reason_key',
                      m.motivo -> 'valori' ->> 1, m.motivo -> 'dettaglio' ->> 'campo')
       FROM _m m
      WHERE m.k = 'ditta' AND m.motivo ->> 'codice' = 'E_CAMBIO_NATURA_RUOLI_NON_AMMESSI'),
    (SELECT concat_ws('|', 'RUOLI', 'anagrafiche.soggetti.cambio_natura_blocco.ruoli', re_nome,
                      'tipo_soggetto_dettaglio_id') FROM _f),
    '14) la ditta individuale reseller che diventa privato: il motivo dei ruoli, con la chiave e il ruolo');

SELECT is(
    (SELECT count(*) FROM _m m
      WHERE m.k = 'ditta_libera' AND m.motivo ->> 'codice' = 'E_CAMBIO_NATURA_RUOLI_NON_AMMESSI'),
    0::bigint,
    '15) la ditta individuale senza ruoli che lo vietano: nessun motivo dei ruoli');

SELECT is(
    (SELECT concat_ws('|', n.ammessa::text,
                      (EXISTS (SELECT 1 FROM jsonb_array_elements(n.motivi) e
                                WHERE e ->> 'codice' = 'E_CAMBIO_NATURA_RUOLI_NON_AMMESSI'))::text)
       FROM anagrafiche.fn_nature_proponibili_soggetto((SELECT ditta FROM _s)) n
      WHERE n.tipo_soggetto_dettaglio_id = (SELECT pr FROM _f)),
    'false|true',
    '16) fn_nature_proponibili_soggetto: il privato non e'' proponibile al reseller, per il motivo dei ruoli');

-- ============================================================
-- 17-18. Una sede sola
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname || ':'
                       || (p.prosrc LIKE '%anagrafiche.fn\_nature\_dettaglio\_ammesse\_per\_ruolo(%'),
                       ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'anagrafiche'::regnamespace
        AND p.proname IN ('trgfn_soggetti_ruoli_guard_natura_ammessa', 'fn_check_cambio_natura_soggetto',
                          'fn_registra_iscrizione')),
    'fn_check_cambio_natura_soggetto:true,fn_registra_iscrizione:true,trgfn_soggetti_ruoli_guard_natura_ammessa:true',
    '17) il guard della nascita, la check del cambio di natura e l''iscrizione chiamano il building block');

SELECT is(
    -- Il nome si compone dal catalogo, non da ::regprocedure::text, che dipende dal search_path.
    (SELECT string_agg(n.nspname || '.' || p.proname, ',' ORDER BY n.nspname, p.proname)
       FROM pg_depend d
       JOIN pg_proc p ON p.oid = d.refobjid
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE d.classid = 'pg_proc'::regclass
        AND d.objid = 'anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(integer, date)'::regprocedure
        AND d.refclassid = 'pg_proc'::regclass),
    'anagrafiche.fn_natura_e_privato,anagrafiche.fn_nature_ammesse_per_ruolo',
    '18) il building block compone la matrice e il privato dai loro building block');

SELECT * FROM finish();
ROLLBACK;
