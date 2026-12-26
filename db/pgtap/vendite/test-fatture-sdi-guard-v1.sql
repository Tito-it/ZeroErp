-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i guard dei tentativi SDI (vendite.fatture_sdi) intorno al recupero dei
--   numeri, lo stato «in invio» e i due predicati «partita» / «inviata».
--   vendite.trgfn_fatture_sdi_guard_fattura_numerata,
--   vendite.trgfn_fatture_sdi_guard_partito_non_torna,
--   i lucchetti di colonna su fattura_id e tentativo_num,
--   vendite.fn_fattura_inviata_sdi, vendite.fn_fattura_partita_sdi.
-- ChangeSet: 20261224-04, -08, -09; CSV stati_sdi, codici_errore,
--   messaggi_errore, automation_lock_columns
-- Brief: brief-db-fattura-numerata-non-inviata §12 (passo 4: D-13, S-6, T-2, T-4)
--
-- Elenco test (plan 24):
--   1) forma: il guard _a10_ e' montato BEFORE INSERT OR UPDATE, per riga
--   2) forma: e' SECURITY DEFINER con search_path fissato, non eseguibile
--      dall'applicazione ne' da PUBLIC
--   3) ⭐ forma: la lettura del numero chiede FOR KEY SHARE (la gara col recupero
--      non si prova in una sessione sola: si presidia la forma)
--   4) forma: il guard _a05_ e' montato BEFORE UPDATE OR DELETE, per riga
--   5) forma: il lucchetto di colonna e' montato, con le due colonne nel registro
--   6) catalogo: i due codici, CONFLITTO_STATO, con la frase
--   7) vocabolario: IN_INVIO esiste, acceso, fra DA_INVIARE e INVIATA
--   8) fattura SENZA numero: il tentativo da inviare nasce
--   9) ⭐ … e in ogni altro stato e' rifiutato (uno per stato del vocabolario)
--  10) ⭐ … e il tentativo da inviare non passa «in invio»
--  11) … ma cambia nelle altre colonne
--  12) … e si cancella
--  13) fattura numerata: il tentativo da inviare nasce; non e' partita ne' inviata
--  14) ⭐ passa «in invio»: e' partita, non e' inviata
--  15) ⭐ un tentativo partito non torna da inviare
--  16) ⭐ … e non si cancella
--  17) passa a inviata: e' inviata
--  18) scartata: non e' piu' inviata, resta partita
--  19) dopo lo scarto un tentativo NUOVO nasce gia' «in invio»; non e' inviata
--      finche' l'ultimo non lo e'
--  20) l'ultimo consegnato: e' inviata
--  21) ⭐ fattura_id non si cambia (lucchetto di colonna)
--  22) ⭐ tentativo_num non si cambia (lucchetto di colonna)
--  23) uno stato che non conta: un UPDATE che non tocca lo stato di un tentativo
--      partito passa
--  24) i predicati su una fattura senza tentativi e su NULL: falso
--
-- Scopo:
--  - ⭐ i casi sono COSTRUITI: un mondo, due fatture (una numerata come fa il
--    numeratore, una no). Dal DB si legge solo il vocabolario degli stati.
--  - ⚠️ Ogni scrittura e' UNA istruzione, come la fa l'applicazione: il test
--    gira dal runner come zeroerp_app, sotto RLS.
--  - ⛔ La gara fra l'INSERT di un tentativo «in invio» e il recupero in corso
--    chiede due sessioni: non sta qui. La chiude FOR KEY SHARE (test 3).
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP guard SDI');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(24);

-- L'esito di un'istruzione: 'ok', il codice di dominio, oppure SQLSTATE e
-- messaggio per un errore che non e' di dominio.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- ⚠️ Scrittura e rilettura in DUE istruzioni: una lettura nella stessa
--   istruzione della scrittura non la vede (stessa fotografia). La rilettura
--   e' un'espressione SQL che rende un testo.
CREATE FUNCTION pg_temp.esito_poi(p_sql text, p_lettura text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_esito text := pg_temp.esito(p_sql);
    v_letto text;
BEGIN
    EXECUTE 'SELECT (' || p_lettura || ')::text' INTO v_letto;
    RETURN v_esito || ':' || COALESCE(v_letto, 'NULL');
END;
$f$;

CREATE FUNCTION pg_temp.stato(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$
    SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = p_codice;
$f$;

-- ============================================================
-- La fixture: SN senza numero, N numerata come fa il numeratore
-- ============================================================
CREATE TEMP TABLE t_f (k text PRIMARY KEY, fattura_id bigint);

INSERT INTO t_f
SELECT v.k, f.fattura_id
  FROM (VALUES ('SN', 'DRAFT'), ('N', 'EMESSA'), ('ALTRA', 'EMESSA')) v(k, stato)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'guard SDI ' || v.k, v.stato, (SELECT billing_account_id FROM t_mondo)) f;

-- Il numero dal MOTORE, poi anno e numero sulla fattura, da NULL.
CREATE FUNCTION pg_temp.numera(p_k text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_id     bigint := (SELECT fattura_id FROM t_f WHERE k = p_k);
    v_numero bigint;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = v_id;
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = v_id;
    RETURN v_numero;
END;
$f$;

SELECT pg_temp.numera(k) FROM t_f WHERE k IN ('N', 'ALTRA') ORDER BY k;

-- ============================================================
-- 1-5) La forma
-- ============================================================
SELECT is(
    (SELECT count(*)
       FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.fatture_sdi'::regclass
        AND t.tgfoid = 'vendite.trgfn_fatture_sdi_guard_fattura_numerata()'::regprocedure
        AND NOT t.tgisinternal
        AND t.tgname = 'trg_fatture_sdi_a10_guard_fattura_numerata_ins_upd'
        AND t.tgenabled = 'O'
        -- BEFORE (2), ROW (1), INSERT (4), UPDATE (16)
        AND t.tgtype = (1 | 2 | 4 | 16)
        AND t.tgattr = ''::int2vector
        AND t.tgqual IS NULL),
    1::bigint,
    '1) il guard _a10_ e'' montato BEFORE INSERT OR UPDATE per riga, senza UPDATE OF ne'' WHEN');

SELECT ok(
    (SELECT p.prosecdef
            AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
            AND NOT has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
            AND NOT has_function_privilege('public', p.oid, 'EXECUTE')
       FROM pg_proc p
      WHERE p.oid = 'vendite.trgfn_fatture_sdi_guard_fattura_numerata()'::regprocedure),
    '2) il guard e'' SECURITY DEFINER con search_path fissato, non eseguibile dall''app ne'' da PUBLIC');

SELECT ok(
    (SELECT p.prosrc ~ 'FROM vendite\.fatture f\s+WHERE f\.id = NEW\.fattura_id\s+FOR KEY SHARE'
       FROM pg_proc p
      WHERE p.oid = 'vendite.trgfn_fatture_sdi_guard_fattura_numerata()'::regprocedure),
    '3) in INSERT la lettura del numero chiede FOR KEY SHARE sulla fattura');

SELECT is(
    (SELECT count(*)
       FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.fatture_sdi'::regclass
        AND t.tgfoid = 'vendite.trgfn_fatture_sdi_guard_partito_non_torna()'::regprocedure
        AND NOT t.tgisinternal
        AND t.tgname = 'trg_fatture_sdi_a05_guard_partito_non_torna_upd_dlt'
        AND t.tgenabled = 'O'
        -- BEFORE (2), ROW (1), DELETE (8), UPDATE (16)
        AND t.tgtype = (1 | 2 | 8 | 16)
        AND t.tgattr = ''::int2vector
        AND t.tgqual IS NULL),
    1::bigint,
    '4) il guard _a05_ e'' montato BEFORE UPDATE OR DELETE per riga');

SELECT is(
    (SELECT array_agg(l.column_name ORDER BY l.column_name)
       FROM dbops.automation_lock_columns l
      WHERE l.target_schema = 'vendite' AND l.target_table = 'fatture_sdi'
        AND l.enabled AND l.error_code = 'E_COLONNA_NON_MODIFICABILE')
    || (SELECT array_agg(t.tgname::text)
          FROM pg_trigger t
         WHERE t.tgrelid = 'vendite.fatture_sdi'::regclass
           AND t.tgname = 'trg_fatture_sdi_a03_lock_columns_upd'
           AND t.tgenabled = 'O'),
    ARRAY['fattura_id', 'tentativo_num', 'trg_fatture_sdi_a03_lock_columns_upd'],
    '5) fattura_id e tentativo_num sono nel registro dei lucchetti, e il lucchetto e'' montato');

-- ============================================================
-- 6-7) Catalogo e vocabolario
-- ============================================================
SELECT is(
    (SELECT array_agg(c.codice || ':' || c.classe ORDER BY c.codice)
       FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice IN ('E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO', 'E_SDI_TENTATIVO_PARTITO_NON_TORNA')
        AND c.obsoleto_dal IS NULL),
    ARRAY['E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO:CONFLITTO_STATO',
          'E_SDI_TENTATIVO_PARTITO_NON_TORNA:CONFLITTO_STATO'],
    '6) i due codici sono nel catalogo, CONFLITTO_STATO, con la frase');

SELECT ok(
    (SELECT s.attivo
            AND s.ordine > (SELECT d.ordine FROM config.stati_sdi d WHERE d.codice_interno = 'DA_INVIARE')
            AND s.ordine < (SELECT i.ordine FROM config.stati_sdi i WHERE i.codice_interno = 'INVIATA')
       FROM config.stati_sdi s
      WHERE s.codice_interno = 'IN_INVIO'),
    '7) lo stato IN_INVIO esiste, acceso, fra DA_INVIARE e INVIATA');

-- ============================================================
-- 8-12) La fattura SENZA numero
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id) VALUES (%s, 1, %s)',
        (SELECT fattura_id FROM t_f WHERE k = 'SN'), pg_temp.stato('DA_INVIARE'))),
    'ok',
    '8) senza numero: il tentativo da inviare nasce');

-- ⭐ Uno per stato del vocabolario: la regola e' «diverso da DA_INVIARE», e uno
--   stato aggiunto domani entra nel conto da se'.
SELECT is(
    (SELECT array_agg(DISTINCT pg_temp.esito(format(
                'INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id) VALUES (%s, 2, %s)',
                (SELECT fattura_id FROM t_f WHERE k = 'SN'), s.id)))
            || count(*)::text
       FROM config.stati_sdi s
      WHERE s.codice_interno <> 'DA_INVIARE'),
    ARRAY['E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO',
          (SELECT count(*)::text FROM config.stati_sdi s WHERE s.codice_interno <> 'DA_INVIARE')],
    '9) senza numero: in ogni altro stato il tentativo e'' rifiutato');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.fatture_sdi SET stato_sdi_id = %s WHERE fattura_id = %s AND tentativo_num = 1',
        pg_temp.stato('IN_INVIO'), (SELECT fattura_id FROM t_f WHERE k = 'SN'))),
    'E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO',
    '10) senza numero: il tentativo da inviare non passa «in invio»');

SELECT is(
    pg_temp.esito_poi(
        format('UPDATE vendite.fatture_sdi SET nome_file = ''pgtap.xml'' WHERE fattura_id = %s AND tentativo_num = 1',
               (SELECT fattura_id FROM t_f WHERE k = 'SN')),
        format('SELECT t.nome_file FROM vendite.fatture_sdi t WHERE t.fattura_id = %s',
               (SELECT fattura_id FROM t_f WHERE k = 'SN'))),
    'ok:pgtap.xml',
    '11) senza numero: il tentativo da inviare cambia nelle altre colonne');

SELECT is(
    pg_temp.esito_poi(
        format('DELETE FROM vendite.fatture_sdi WHERE fattura_id = %s',
               (SELECT fattura_id FROM t_f WHERE k = 'SN')),
        format('SELECT count(*) FROM vendite.fatture_sdi t WHERE t.fattura_id = %s',
               (SELECT fattura_id FROM t_f WHERE k = 'SN'))),
    'ok:0',
    '12) il tentativo da inviare si cancella');

-- ============================================================
-- 13-20) La fattura numerata
-- ============================================================
-- La rilettura dei due predicati sulla fattura N: «partita:inviata».
CREATE FUNCTION pg_temp.partita_inviata() RETURNS text
LANGUAGE sql AS $f$
    SELECT format('SELECT vendite.fn_fattura_partita_sdi(%1$s)::text || '':'' || vendite.fn_fattura_inviata_sdi(%1$s)::text',
                  (SELECT fattura_id FROM t_f WHERE k = 'N'));
$f$;

SELECT is(
    pg_temp.esito_poi(
        format('INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id) VALUES (%s, 1, %s)',
               (SELECT fattura_id FROM t_f WHERE k = 'N'), pg_temp.stato('DA_INVIARE')),
        pg_temp.partita_inviata()),
    'ok:false:false',
    '13) numerata: il tentativo da inviare nasce; non e'' partita ne'' inviata');

CREATE FUNCTION pg_temp.passa(p_tentativo integer, p_codice text) RETURNS text
LANGUAGE sql AS $f$
    SELECT pg_temp.esito_poi(
               format('UPDATE vendite.fatture_sdi SET stato_sdi_id = %s WHERE fattura_id = %s AND tentativo_num = %s',
                      pg_temp.stato(p_codice), (SELECT fattura_id FROM t_f WHERE k = 'N'), p_tentativo),
               pg_temp.partita_inviata());
$f$;

SELECT is(pg_temp.passa(1, 'IN_INVIO'), 'ok:true:false',
    '14) numerata: passa «in invio»; e'' partita, non e'' inviata');

SELECT is(pg_temp.passa(1, 'DA_INVIARE'), 'E_SDI_TENTATIVO_PARTITO_NON_TORNA:true:false',
    '15) un tentativo partito non torna da inviare');

SELECT is(
    pg_temp.esito_poi(
        format('DELETE FROM vendite.fatture_sdi WHERE fattura_id = %s',
               (SELECT fattura_id FROM t_f WHERE k = 'N')),
        format('SELECT count(*) FROM vendite.fatture_sdi t WHERE t.fattura_id = %s',
               (SELECT fattura_id FROM t_f WHERE k = 'N'))),
    'E_SDI_TENTATIVO_PARTITO_NON_TORNA:1',
    '16) un tentativo partito non si cancella');

SELECT is(pg_temp.passa(1, 'INVIATA'), 'ok:true:true',
    '17) passa a inviata: e'' inviata');

SELECT is(pg_temp.passa(1, 'SCARTATA'), 'ok:true:false',
    '18) scartata: non e'' piu'' inviata, e resta partita');

SELECT is(
    pg_temp.esito_poi(
        format('INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id) VALUES (%s, 2, %s)',
               (SELECT fattura_id FROM t_f WHERE k = 'N'), pg_temp.stato('IN_INVIO')),
        pg_temp.partita_inviata()),
    'ok:true:false',
    '19) dopo lo scarto un tentativo nuovo nasce gia'' «in invio»; la fattura non e'' ancora inviata');

SELECT is(pg_temp.passa(2, 'CONSEGNATA'), 'ok:true:true',
    '20) l''ultimo tentativo consegnato: e'' inviata');

-- ============================================================
-- 21-23) L'identita' del tentativo
-- ============================================================
SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.fatture_sdi SET fattura_id = %s WHERE fattura_id = %s AND tentativo_num = 2',
        (SELECT fattura_id FROM t_f WHERE k = 'ALTRA'), (SELECT fattura_id FROM t_f WHERE k = 'N'))),
    'E_COLONNA_NON_MODIFICABILE',
    '21) fattura_id non si cambia');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.fatture_sdi SET tentativo_num = 9 WHERE fattura_id = %s AND tentativo_num = 2',
        (SELECT fattura_id FROM t_f WHERE k = 'N'))),
    'E_COLONNA_NON_MODIFICABILE',
    '22) tentativo_num non si cambia');

SELECT is(
    pg_temp.esito(format(
        'UPDATE vendite.fatture_sdi SET identificativo_sdi = ''PGTAP-1'' WHERE fattura_id = %s AND tentativo_num = 2',
        (SELECT fattura_id FROM t_f WHERE k = 'N'))),
    'ok',
    '23) un UPDATE che non tocca lo stato di un tentativo partito passa');

-- ============================================================
-- 24) I bordi dei predicati
-- ============================================================
SELECT is(
    ARRAY[vendite.fn_fattura_inviata_sdi((SELECT fattura_id FROM t_f WHERE k = 'ALTRA')),
          vendite.fn_fattura_inviata_sdi(NULL),
          vendite.fn_fattura_partita_sdi((SELECT fattura_id FROM t_f WHERE k = 'ALTRA'))],
    ARRAY[false, false, false],
    '24) fattura senza tentativi, o NULL: non inviata e non partita');

SELECT * FROM finish();
ROLLBACK;
