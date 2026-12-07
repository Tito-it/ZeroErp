-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: emittente e utility di preventivo, offerta e contratto non si
--   cambiano, nemmeno in bozza: in bozza si cambia il cliente, dentro la
--   stessa utility (B-4 ed E-3 di Tid, brief-db-indirizzi-documento-seguono-il-
--   cliente §8.7, changeSet 20261018-65 … -68).
--   Dal 2026-12-06 la regola sta nel lucchetto di colonna (D-IM-2-bis), non piu'
--   nella terna '-' del montaggio dei documenti; il '-' e' un montaggio sbagliato
--   (D-IM-10); le capability leggono il lucchetto. Brief:
--   docs/it/dev/work-in-progress/brief-db-immutabilita-parla-per-prima.md (§10),
--   changeSet 20261206-27 … -35. Riscritti 1-4 e 14-18; aggiunti 19-21.
--
-- Elenco test (plan 21):
--  LA GRAMMATICA SENZA '-'
--   1) le terne diventano {colonna, codice, stati_ammessi}: nessuna chiave ferma_sempre
--   2) un '-' fra gli stati, da solo o con degli stati, e' un montaggio sbagliato
--   3) la decisione: in bozza tutto passa; fuori bozza la prima colonna non aperta
--      nell'ordine del montaggio; con lo stato NULL si ferma ogni colonna nominata
--  IL REGISTRO, NON IL MONTAGGIO
--   4) nessun montaggio del lock di testata porta un '-', e quelli di preventivo, offerta e
--      contratto non nominano utility ne' emittente; il lucchetto vivo le blocca, coi due codici
--  IN BOZZA, SUI DOCUMENTI VERI
--   5) preventivo: il cliente passa su un'altra utility -> E_DOC_UTILITY_IMMUTABILE
--   6) preventivo: un altro emittente -> E_DOC_EMITTENTE_IMMUTABILE, prima del guard emittente/BA
--   7) offerta: utility
--   8) offerta: emittente
--   9) contratto: utility
--  10) contratto: emittente
--  11) preventivo: il cliente cambia dentro la stessa utility, e passa
--  12) offerta: idem
--  13) contratto: idem, e riscrivere utility ed emittente allo stesso valore passa
--  LE CAPABILITY LEGGONO IL LUCCHETTO
--  14) preventivo in bozza: testata modificabile, utility ed emittente fra i non modificabili, il cliente no
--  15) offerta in bozza: idem
--  16) contratto in bozza: idem
--  17) le capability non ricopiano il registro: preventivo senza lista, ordine senza c_non_edit_cliente,
--      offerta senza codice e revisione_padre_id nella sua
--  18) i due codici sono a catalogo, CONFLITTO_STATO, col messaggio senza segnaposto
--  19) la capability per colonna: utility e numero del contratto non modificabili in bozza, il cliente si'
--  20) la frase che l'operatore legge e' quella del catalogo (il lucchetto passa il nome della colonna,
--      che la frase non usa)
--  21) il lucchetto parla prima del lock di testata: fuori bozza la utility riceve ancora
--      E_DOC_UTILITY_IMMUTABILE, non «fuori bozza»
--
-- Scopo:
--  - ⭐ i documenti si COSTRUISCONO (tre clienti fabbricati: A e B sulla stessa
--    utility, C su un'altra), non si cercano;
--  - i rifiuti si leggono dal canale CONSTRAINT (P0001 + codice);
--  - ⚠️ 6, 8, 10 usano un emittente che non esiste (-1): e' il punto. Se a
--    parlare fosse il guard emittente/BA (_a10_) o la FK, il codice sarebbe un
--    altro; il lucchetto _a03_ parla prima di tutti (anche della _a09_).
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(21);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m)); END $ctx$;

-- Due utility diverse dal catalogo, scelte per ordine.
CREATE TEMP TABLE _u AS
SELECT (SELECT u.id FROM config.utilities u ORDER BY u.id LIMIT 1)          AS prima,
       (SELECT u.id FROM config.utilities u ORDER BY u.id LIMIT 1 OFFSET 1) AS seconda;

CREATE TEMP TABLE _c AS
SELECT 'A' AS lato, c.* FROM dbops.fn_pgtap_crea_cliente_ba('fermi A', (SELECT prima FROM _u), (SELECT soggetto_ruolo_id FROM _m)) c
UNION ALL
SELECT 'B' AS lato, c.* FROM dbops.fn_pgtap_crea_cliente_ba('fermi B', (SELECT prima FROM _u), (SELECT soggetto_ruolo_id FROM _m)) c
UNION ALL
SELECT 'C' AS lato, c.* FROM dbops.fn_pgtap_crea_cliente_ba('fermi C', (SELECT seconda FROM _u), (SELECT soggetto_ruolo_id FROM _m)) c;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _l AS
SELECT * FROM dbops.fn_pgtap_crea_listino((SELECT prima FROM _u), 'emittente e utility fermi');

CREATE TEMP TABLE _doc (chiave text PRIMARY KEY, id bigint);

DO $fixture$
DECLARE
    a    record;
    v_id bigint;
BEGIN
    SELECT * INTO a FROM _c WHERE lato = 'A';

    INSERT INTO vendite.preventivi
        (stato_doc_preventivo_id, utility_id, istanza_utility_id, billing_account_id,
         data, emittente_fiscale_id, valuta_id)
    VALUES
        ((SELECT s.id FROM config.stati_doc_preventivi s WHERE s.codice_interno = 'DRAFT'),
         a.utility_id, a.istanza_utility_id, a.billing_account_id,
         script.fn_data_operativa(), (SELECT emittente_fiscale_id FROM _m),
         (SELECT v.id FROM config.valute v ORDER BY v.id LIMIT 1))
    RETURNING id INTO v_id;
    INSERT INTO _doc VALUES ('PREV', v_id);

    INSERT INTO vendite.offerte_commerciali
        (emittente_fiscale_id, billing_account_id, istanza_utility_id, utility_id,
         listino_id, validita_dal, validita_al, stato_doc_offerta_id)
    VALUES
        ((SELECT emittente_fiscale_id FROM _m), a.billing_account_id, a.istanza_utility_id, a.utility_id,
         (SELECT listino_id FROM _l), script.fn_data_operativa(), script.fn_data_operativa() + 365,
         (SELECT s.id FROM config.stati_doc_offerte s WHERE s.codice_interno = 'BOZZA'))
    RETURNING id INTO v_id;
    INSERT INTO _doc VALUES ('OFF', v_id);

    SELECT k.contratto_id INTO v_id
      FROM vendite.fn_create_contratto(
             jsonb_build_object(
               'billing_account_id',   a.billing_account_id,
               'emittente_fiscale_id', (SELECT emittente_fiscale_id FROM _m),
               'istanza_utility_id',   a.istanza_utility_id,
               'utility_id',           a.utility_id,
               'valido_dal',           make_date(2063, 1, 1),
               'valido_al',            make_date(2063, 12, 31)),
             NULL) AS k;
    INSERT INTO _doc VALUES ('CON', v_id);
END
$fixture$;

CREATE FUNCTION pg_temp.doc(p text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT id FROM _doc WHERE chiave = p $f$;

-- Scopo: il codice di dominio di un'istruzione che fallisce (P0001 + CONSTRAINT),
--   'PASSA' se non fallisce. Il cambio si annulla in ogni caso: i test dopo
--   ripartono dallo stesso documento.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE v_s text; v_c text; v_esito text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        v_esito := 'PASSA';
        RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'annulla';
    EXCEPTION
        WHEN SQLSTATE 'P0099' THEN NULL;
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_s = RETURNED_SQLSTATE, v_c = CONSTRAINT_NAME;
            v_esito := CASE WHEN v_s = 'P0001' AND coalesce(v_c, '') <> '' THEN v_c
                            ELSE v_s || coalesce(' ' || nullif(v_c, ''), '') END;
    END;
    RETURN v_esito;
END
$f$;

-- Scopo: l'UPDATE che porta il documento sul cliente del lato (BA, istanza, utility).
CREATE FUNCTION pg_temp.sposta(p_tabella text, p_id bigint, p_lato text) RETURNS text
LANGUAGE sql STABLE AS $f$
  SELECT format('UPDATE vendite.%I SET billing_account_id = %s, istanza_utility_id = %s, utility_id = %s WHERE id = %s',
                p_tabella, c.billing_account_id, c.istanza_utility_id, c.utility_id, p_id)
    FROM _c c WHERE c.lato = p_lato;
$f$;

-- Scopo: la testata nella capability, in una forma confrontabile.
CREATE FUNCTION pg_temp.cap(p_cap jsonb) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
  SELECT concat_ws('|', p_cap ->> 'can_edit_testata',
                   (p_cap -> 'non_editable_fields' ? 'utility_id')::text,
                   (p_cap -> 'non_editable_fields' ? 'emittente_fiscale_id')::text,
                   (p_cap -> 'non_editable_fields' ? 'billing_account_id')::text,
                   (p_cap -> 'non_editable_fields' ? 'istanza_utility_id')::text);
$f$;

-- ============================================================
-- 1-3) LA GRAMMATICA SENZA '-'
-- ============================================================
-- Il tipo documento e' uno vero (PREVENTIVO): la regola ne legge la bozza dal
-- vocabolario, e l'argomento dello stato bozza ('B') non si legge. La
-- decisione «in bozza» si chiede quindi con lo stato_bozza della regola.
CREATE TEMP TABLE _r AS
SELECT script.fn_doc_lock_regola('TESTATA',
         ARRAY['PREVENTIVO', 'B', 'a', 'E_A', '', 'c', 'E_C', 'S1']) AS regola;

SELECT is(
    (SELECT regola -> 'colonne' FROM _r),
    jsonb_build_array(
        jsonb_build_object('colonna', 'a', 'codice', 'E_A', 'stati_ammessi', '[]'::jsonb),
        jsonb_build_object('colonna', 'c', 'codice', 'E_C', 'stati_ammessi', jsonb_build_array('S1'))),
    '1) le terne diventano {colonna, codice, stati_ammessi}: la chiave ferma_sempre non c''e'' piu''');

-- ⛔ Il caso che il ritiro non deve aprire: un '-' rimasto, letto come lo stato
--   '-', lascerebbe la colonna ferma fuori bozza e aperta in bozza senza errore.
SELECT is(
    ARRAY[(script.fn_doc_lock_regola('TESTATA', ARRAY['PREVENTIVO', 'B', 'a', 'E_A', '-'])    ->> 'errore') IS NOT NULL,
          (script.fn_doc_lock_regola('TESTATA', ARRAY['PREVENTIVO', 'B', 'a', 'E_A', ' - '])  ->> 'errore') IS NOT NULL,
          (script.fn_doc_lock_regola('TESTATA', ARRAY['PREVENTIVO', 'B', 'a', 'E_A', '-,S1']) ->> 'errore') IS NOT NULL,
          (script.fn_doc_lock_regola('TESTATA', ARRAY['PREVENTIVO', 'B', 'a', 'E_A', 'S1, -']) ->> 'errore') IS NOT NULL,
          script.fn_doc_lock_colonna_bloccata(
              script.fn_doc_lock_regola('TESTATA', ARRAY['PREVENTIVO', 'B', 'a', 'E_A', '-']),
              'DRAFT', ARRAY['a']) = '*'],
    ARRAY[true, true, true, true, true],
    '2) un ''-'' fra gli stati, da solo o con degli stati, e'' un montaggio sbagliato: la decisione non lascia passare niente');

SELECT is(
    (SELECT concat_ws(' ; ',
              coalesce(script.fn_doc_lock_colonna_bloccata(regola, regola ->> 'stato_bozza', ARRAY['a', 'c']), 'NULL'),
              coalesce(script.fn_doc_lock_colonna_bloccata(regola, 'S1', ARRAY['c']),      'NULL'),
              coalesce(script.fn_doc_lock_colonna_bloccata(regola, 'S1', ARRAY['a', 'c']), 'NULL'),
              coalesce(script.fn_doc_lock_colonna_bloccata(regola, 'S2', ARRAY['c', 'a']), 'NULL'),
              coalesce(script.fn_doc_lock_colonna_bloccata(regola, NULL, ARRAY['c']),      'NULL'))
       FROM _r),
    'NULL ; NULL ; a ; a ; c',
    '3) in bozza tutto passa; fuori bozza la prima colonna non aperta, nell''ordine del montaggio; lo stato NULL ferma tutto');

-- ============================================================
-- 4) IL REGISTRO, NON IL MONTAGGIO
-- ============================================================
SELECT is(
    (SELECT count(*)::integer
       FROM pg_trigger t
      WHERE t.tgfoid = 'vendite.trgfn_doc_testata_lock_fuori_bozza()'::regprocedure
        AND '-' = ANY (SELECT btrim(x)
                         FROM unnest(dbops.fn_trigger_argomenti(t.tgargs)) a,
                              unnest(string_to_array(a, ',')) x))
    || '|' ||
    coalesce((SELECT string_agg(x.tabella || '.' || (e ->> 'colonna'), ', ' ORDER BY 1)
                FROM (VALUES ('preventivi'), ('offerte_commerciali'), ('contratti')) AS x(tabella)
                CROSS JOIN LATERAL script.fn_doc_lock_montaggi(('vendite.' || x.tabella)::regclass) AS m
                CROSS JOIN LATERAL jsonb_array_elements(m.regola -> 'colonne') AS e
               WHERE m.regola ->> 'building_block' = 'TESTATA'
                 AND e ->> 'colonna' IN ('utility_id', 'emittente_fiscale_id')), '-')
    || '|' ||
    (SELECT string_agg(f.target_table || '.' || f.column_name || '=' || f.error_code, ', '
                       ORDER BY f.target_table, f.column_name)
       FROM dbops.vw_non_editable_fields f
      WHERE f.target_schema = 'vendite'
        AND f.target_table IN ('preventivi', 'offerte_commerciali', 'contratti')
        AND f.column_name IN ('utility_id', 'emittente_fiscale_id')),
    '0|-|'
    'contratti.emittente_fiscale_id=E_DOC_EMITTENTE_IMMUTABILE, contratti.utility_id=E_DOC_UTILITY_IMMUTABILE, '
    'offerte_commerciali.emittente_fiscale_id=E_DOC_EMITTENTE_IMMUTABILE, offerte_commerciali.utility_id=E_DOC_UTILITY_IMMUTABILE, '
    'preventivi.emittente_fiscale_id=E_DOC_EMITTENTE_IMMUTABILE, preventivi.utility_id=E_DOC_UTILITY_IMMUTABILE',
    '4) nessun montaggio porta un ''-''; utility ed emittente delle tre testate non sono nel montaggio e il lucchetto vivo le blocca, coi due codici');

-- ============================================================
-- 5-13) IN BOZZA, SUI DOCUMENTI VERI
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.sposta('preventivi', pg_temp.doc('PREV'), 'C')),
          'E_DOC_UTILITY_IMMUTABILE',
          '5) preventivo in bozza: il cliente di un''altra utility non passa, la utility e'' ferma');

SELECT is(pg_temp.esito(format('UPDATE vendite.preventivi SET emittente_fiscale_id = -1 WHERE id = %s', pg_temp.doc('PREV'))),
          'E_DOC_EMITTENTE_IMMUTABILE',
          '6) preventivo in bozza: l''emittente e'' fermo, e il lock parla prima del guard emittente/BA');

SELECT is(pg_temp.esito(pg_temp.sposta('offerte_commerciali', pg_temp.doc('OFF'), 'C')),
          'E_DOC_UTILITY_IMMUTABILE',
          '7) offerta in bozza: la utility e'' ferma');

SELECT is(pg_temp.esito(format('UPDATE vendite.offerte_commerciali SET emittente_fiscale_id = -1 WHERE id = %s', pg_temp.doc('OFF'))),
          'E_DOC_EMITTENTE_IMMUTABILE',
          '8) offerta in bozza: l''emittente e'' fermo');

SELECT is(pg_temp.esito(pg_temp.sposta('contratti', pg_temp.doc('CON'), 'C')),
          'E_DOC_UTILITY_IMMUTABILE',
          '9) contratto in bozza: la utility e'' ferma');

SELECT is(pg_temp.esito(format('UPDATE vendite.contratti SET emittente_fiscale_id = -1 WHERE id = %s', pg_temp.doc('CON'))),
          'E_DOC_EMITTENTE_IMMUTABILE',
          '10) contratto in bozza: l''emittente e'' fermo');

SELECT is(pg_temp.esito(pg_temp.sposta('preventivi', pg_temp.doc('PREV'), 'B')),
          'PASSA',
          '11) preventivo in bozza: il cliente cambia dentro la stessa utility');

SELECT is(pg_temp.esito(pg_temp.sposta('offerte_commerciali', pg_temp.doc('OFF'), 'B')),
          'PASSA',
          '12) offerta in bozza: il cliente cambia dentro la stessa utility');

SELECT is(pg_temp.esito(pg_temp.sposta('contratti', pg_temp.doc('CON'), 'B'))
          || ' ' ||
          pg_temp.esito(format('UPDATE vendite.contratti SET utility_id = utility_id, emittente_fiscale_id = emittente_fiscale_id WHERE id = %s',
                               pg_temp.doc('CON'))),
          'PASSA PASSA',
          '13) contratto in bozza: il cliente cambia dentro la stessa utility; utility ed emittente riscritti uguali passano (il lock guarda il cambio)');

-- ============================================================
-- 14-21) LE CAPABILITY LEGGONO IL LUCCHETTO
-- ============================================================
SELECT is(pg_temp.cap(script.fn_available_actions_preventivo(pg_temp.doc('PREV'))),
          'true|true|true|false|false',
          '14) preventivo in bozza: testata modificabile; utility ed emittente non modificabili (dal lucchetto), il cliente si''');

SELECT is(pg_temp.cap(script.fn_available_actions_offerta(pg_temp.doc('OFF'))),
          'true|true|true|false|false',
          '15) offerta in bozza: idem');

SELECT is(pg_temp.cap(script.fn_available_actions_contratto(pg_temp.doc('CON'))),
          'true|true|true|false|false',
          '16) contratto in bozza: idem');

-- I commenti si tolgono: le note nel corpo nominano le liste ritirate.
SELECT is(
    (SELECT string_agg(p.proname || '=' || (regexp_replace(p.prosrc, '--[^\n]*', '', 'g')
                                            ~ CASE p.proname
                                                WHEN 'fn_available_actions_preventivo' THEN 'c_sempre_non_edit'
                                                WHEN 'fn_available_actions_ordine'     THEN 'c_non_edit_cliente'
                                                ELSE '"(codice|revisione_padre_id)"'
                                              END)::text, ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN ('script.fn_available_actions_preventivo'::regproc,
                      'script.fn_available_actions_ordine'::regproc,
                      'script.fn_available_actions_offerta'::regproc)),
    'fn_available_actions_offerta=false,fn_available_actions_ordine=false,fn_available_actions_preventivo=false',
    '17) le capability non ricopiano il registro dei lucchetti: le colonne ferme sempre le legge script.fn_doc_testata_in_stato');

SELECT is(
    (SELECT string_agg(c.codice || ':' || c.classe || ':' || (m.messaggio IS NOT NULL)::text
                       || ':' || (m.messaggio ~ '%')::text, ',' ORDER BY c.codice)
       FROM config.codici_errore c
       LEFT JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice IN ('E_DOC_EMITTENTE_IMMUTABILE', 'E_DOC_UTILITY_IMMUTABILE')),
    'E_DOC_EMITTENTE_IMMUTABILE:CONFLITTO_STATO:true:false,E_DOC_UTILITY_IMMUTABILE:CONFLITTO_STATO:true:false',
    '18) i due codici sono a catalogo, CONFLITTO_STATO, col messaggio senza segnaposto');

SELECT is(
    ARRAY[script.fn_doc_colonna_modificabile('vendite.contratti'::regclass, 'utility_id', 'DRAFT', NULL),
          script.fn_doc_colonna_modificabile('vendite.contratti'::regclass, 'emittente_fiscale_id', 'DRAFT', NULL),
          script.fn_doc_colonna_modificabile('vendite.contratti'::regclass, 'numero', 'DRAFT', NULL),
          script.fn_doc_colonna_modificabile('vendite.contratti'::regclass, 'billing_account_id', 'DRAFT', NULL)],
    ARRAY[false, false, false, true],
    '19) la capability per colonna legge anche il lucchetto: utility, emittente e numero del contratto fermi in bozza, il cliente no');

-- La frase resa: il lucchetto passa il nome della colonna, la frase non lo usa.
CREATE FUNCTION pg_temp.frase(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE v_m text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN 'PASSA';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_m = MESSAGE_TEXT;
        RETURN v_m;
    END;
END
$f$;

SELECT is(
    pg_temp.frase(format('UPDATE vendite.preventivi SET utility_id = %s WHERE id = %s',
                         (SELECT seconda FROM _u), pg_temp.doc('PREV'))),
    (SELECT m.messaggio FROM config.messaggi_errore m
      WHERE m.codice = 'E_DOC_UTILITY_IMMUTABILE' AND m.lingua = 'it'),
    '20) la frase che l''operatore legge e'' quella del catalogo, intera');

-- Fuori bozza: due blocchi possibili sulla stessa colonna; parla il lucchetto.
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.contratti SET stato_doc_contratto_id = (SELECT s.id FROM config.stati_doc_contratti s '
        'WHERE s.codice_interno = ''ANNULLATO''), utility_id = %s WHERE id = %s',
        (SELECT seconda FROM _u), pg_temp.doc('CON'))),
    'E_DOC_UTILITY_IMMUTABILE',
    '21) il lucchetto (_a03_) parla prima di ogni altro guard: la utility riceve «non si cambia» anche in un UPDATE che cambia lo stato');

SELECT * FROM finish();
ROLLBACK;
