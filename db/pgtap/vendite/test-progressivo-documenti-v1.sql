-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il progressivo di un documento e' un numero, la stringa e' il suo vestito
--       progressivo su vendite.ddt, ordini, resi, commesse e
--       pagamenti.vendite_contabili (20261225-01 … -09)
--       Brief: brief-db-progressivo-numerico-sui-documenti §9.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - ogni famiglia che si numera su un registro tiene il progressivo come
--     numero: in `numero` se e' gia' un numero (la fattura), o in `progressivo`;
--   - il DB lo scrive nello stesso gesto che compone la stringa, e la stringa
--     e' il progressivo vestito con la forma del registro;
--   - dopo un aumento delle cifre l'ordine lo da' il progressivo, non la stringa;
--   - un numero che non viene dal registro non ha progressivo;
--   - numero e progressivo non si scrivono da fuori con un UPDATE, nemmeno in
--     bozza; della commessa nemmeno registro e anno, dell'ordine nemmeno
--     registro, anno e serie: nasce numerato gia' in bozza.
-- ------------------------------------------------------------
-- Elenco test (plan 23):
--  1) ⭐ DERIVATO: ogni famiglia attiva ha il progressivo intero
--  2) la bolla in bozza ha numero e progressivo vuoti
--  3) la bolla emessa: la stringa si ricompone dal progressivo
--  4) l'ordine, alla creazione
--  5) il reso, alla conferma
--  6) la commessa, alla creazione
--  7) la distinta contabile, alla nascita
--  8) ⭐⭐ dopo l'aumento delle cifre l'ordine per progressivo e' quello di nascita
--  9) ...e quello per stringa no: il caso esiste
-- 10) un numero scritto da fuori alla nascita: progressivo vuoto, anche se passato
-- 11) il CHECK: un progressivo senza registro si rifiuta
-- 12-13) ⛔ bolla in bozza: numero e progressivo non si scrivono a mano
-- 14) ⛔ reso in bozza: il numero non si scrive a mano
-- 15) il progressivo dell'ordine non cambia
-- 16-18) ⛔ commessa: codice, anno e registro non cambiano
-- 19) la bolla fermata al 12 si emette e prende il numero dal registro
-- 20) il progressivo della distinta e' nel suo lucchetto di colonna
-- 21-23) ⛔ ordine in bozza: anno, serie e registro non cambiano
--
-- ⚠️ Il 20 guarda il montaggio: l'applicazione non ha l'UPDATE sulla distinta,
--   e il rifiuto del permesso arriverebbe prima del lucchetto.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- Un'azienda nuova coi suoi registri vergini, e il suo cliente.
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP progressivo');

SELECT plan(23);

-- La stringa che il progressivo deve dare, con la forma del registro che ha
-- numerato il documento: la compone la funzione del dominio.
CREATE FUNCTION pg_temp.ricomposto(p_registro bigint, p_anno smallint, p_progressivo bigint, p_con_sigla boolean)
RETURNS text LANGUAGE sql AS $f$
    SELECT vendite.fn_componi_numero_documento(
               r.prefisso,
               CASE WHEN p_con_sigla THEN ef.codice || '-' ELSE '' END
                   || CASE WHEN r.anno_nel_numero THEN p_anno::text || '-' ELSE '' END,
               p_progressivo, r.lunghezza_numero, r.suffisso)
      FROM vendite.registri_fatturazione r
      JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = r.emittente_soggetto_ruolo_id
     WHERE r.id = p_registro
$f$;

-- ============================================================
-- 1) DERIVATO dal catalogo delle famiglie: nessun elenco a mano
-- ============================================================
SELECT is(
    (SELECT string_agg(fd.codice_interno, ', ' ORDER BY fd.codice_interno)
       FROM vendite.famiglie_documento fd
       LEFT JOIN LATERAL config.fn_sorgente_tabella(fd.codice_interno) t ON true
      WHERE fd.attivo
        AND NOT EXISTS (
            SELECT 1 FROM pg_catalog.pg_attribute a
             WHERE a.attrelid = t.relid
               AND a.attnum > 0 AND NOT a.attisdropped
               AND a.atttypid = 'pg_catalog.int8'::regtype
               AND a.attname IN (fd.colonna_numero, 'progressivo'))),
    NULL,
    '1) Ogni famiglia attiva tiene il progressivo come numero: nella colonna del numero o in progressivo');

-- ============================================================
-- 2/3) La bolla: vuota in bozza, numerata all'emissione
-- ============================================================
CREATE TEMP TABLE _ddt AS
SELECT b.ddt_id
  FROM dbops.fn_pgtap_crea_ddt_senza_ordine('progressivo', 'DRAFT',
           (SELECT billing_account_id FROM _m), p_quantita => 3, p_prezzo => 10,
           p_articolo_id => dbops.fn_pgtap_crea_articolo('PGTAP-PROGRESSIVO', false)) b;

SELECT is(
    (SELECT num_nulls(d.numero, d.progressivo) FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _ddt)),
    2,
    '2) La bolla in bozza non ha ne'' numero ne'' progressivo');

-- ============================================================
-- 12/13) ⛔ In bozza non si scrivono a mano
-- ============================================================
SELECT throws_ok(
    format($q$UPDATE vendite.ddt SET numero = 'DDT2026-0000099' WHERE id = %s$q$, (SELECT ddt_id FROM _ddt)),
    'P0001', 'Impossibile modificare il valore interno della colonna numero',
    '12) Il numero di una bolla in bozza non si scrive a mano: uscirebbe senza registro');

SELECT throws_ok(
    format($q$UPDATE vendite.ddt SET progressivo = 99 WHERE id = %s$q$, (SELECT ddt_id FROM _ddt)),
    'P0001', 'Impossibile modificare il valore interno della colonna progressivo',
    '13) ...e nemmeno il progressivo');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.ddt', (SELECT ddt_id FROM _ddt), 'EMESSO');

SELECT ok(
    (SELECT d.numero = pg_temp.ricomposto(d.registro_id, d.anno, d.progressivo, false)
       FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _ddt)),
    '3) La bolla emessa: il numero e'' il progressivo con la forma del registro');

SELECT is(
    (SELECT num_nulls(d.numero, d.progressivo, d.registro_id, d.anno)
       FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _ddt)),
    0,
    '19) ...e il lucchetto non ferma il generatore: numero, progressivo, registro e anno insieme');

-- ============================================================
-- 5/14) Il reso
-- ============================================================
SELECT dbops.fn_pgtap_porta_a_stato('vendite.ddt', (SELECT ddt_id FROM _ddt), 'CONSEGNATO');

CREATE TEMP TABLE _reso AS
SELECT reso_id
  FROM dbops.fn_pgtap_crea_reso('progressivo', (SELECT ddt_id FROM _ddt), 1, 'RESO_PER_RICONSEGNA', 'DRAFT');

SELECT throws_ok(
    format($q$UPDATE vendite.resi SET numero = 'RESO2026-0000099' WHERE id = %s$q$, (SELECT reso_id FROM _reso)),
    'P0001', 'Impossibile modificare il valore interno della colonna numero',
    '14) Il numero di un reso in bozza non si scrive a mano');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.resi', (SELECT reso_id FROM _reso), 'CONFERMATO');

SELECT ok(
    (SELECT r.numero = pg_temp.ricomposto(r.registro_id, r.anno, r.progressivo, false)
       FROM vendite.resi r WHERE r.id = (SELECT reso_id FROM _reso)),
    '5) Il reso confermato: il numero e'' il progressivo con la forma del registro');

-- ============================================================
-- 4/8/9/15) L'ordine, e l'aumento delle cifre
-- ============================================================
-- Il registro degli ordini dell'azienda nuova non ha ancora numerato: nasce
-- con una cifra sola, consegna i numeri da 1 a 9, poi le cifre aumentano.
UPDATE vendite.registri_fatturazione r
   SET lunghezza_numero = 1
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m);

CREATE TEMP TABLE _ord (nascita integer, ordine_id bigint);
DO $do$
BEGIN
    FOR i IN 1 .. 9 LOOP
        INSERT INTO _ord SELECT i, o.ordine_id
          FROM dbops.fn_pgtap_crea_ordine('progressivo', 'DRAFT', (SELECT billing_account_id FROM _m)) o;
    END LOOP;
END;
$do$;

SELECT ok(
    (SELECT bool_and(o.numero = pg_temp.ricomposto(o.registro_id, o.anno, o.progressivo, false))
       FROM _ord x JOIN vendite.ordini o ON o.id = x.ordine_id),
    '4) L''ordine nasce col numero e col progressivo, e il primo e'' il secondo con la forma del registro');

UPDATE vendite.registri_fatturazione r
   SET lunghezza_numero = 2
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m);

INSERT INTO _ord SELECT 10, o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine('progressivo', 'DRAFT', (SELECT billing_account_id FROM _m)) o;

SELECT is(
    (SELECT array_agg(x.nascita ORDER BY o.progressivo)
       FROM _ord x JOIN vendite.ordini o ON o.id = x.ordine_id),
    ARRAY[1,2,3,4,5,6,7,8,9,10],
    '8) Dopo l''aumento delle cifre il progressivo segue l''ordine in cui i numeri sono usciti');

SELECT isnt(
    (SELECT array_agg(x.nascita ORDER BY o.numero)
       FROM _ord x JOIN vendite.ordini o ON o.id = x.ordine_id),
    ARRAY[1,2,3,4,5,6,7,8,9,10],
    '9) ...e la stringa no: e'' il caso per cui il progressivo esiste');

SELECT throws_ok(
    format($q$UPDATE vendite.ordini SET progressivo = 99 WHERE id = %s$q$,
           (SELECT ordine_id FROM _ord WHERE nascita = 1)),
    'P0001', 'Impossibile modificare il valore interno della colonna progressivo',
    '15) Il progressivo di un ordine non cambia');

SELECT throws_ok(
    format($q$UPDATE vendite.ordini SET anno = 2020 WHERE id = %s$q$,
           (SELECT ordine_id FROM _ord WHERE nascita = 1)),
    'P0001', 'Impossibile modificare il valore interno della colonna anno',
    '21) L''anno di un ordine in bozza non cambia: e'' gia'' numerato');

SELECT throws_ok(
    format($q$UPDATE vendite.ordini SET serie = 'ZZ' WHERE id = %s$q$,
           (SELECT ordine_id FROM _ord WHERE nascita = 1)),
    'P0001', 'Impossibile modificare il valore interno della colonna serie',
    '22) ...ne'' la serie');

-- Un registro vero e diverso: NULL lo fermerebbe gia' il CHECK del progressivo.
SELECT throws_ok(
    format($q$UPDATE vendite.ordini SET registro_id = %s WHERE id = %s$q$,
           (SELECT r.id FROM vendite.registri_fatturazione r
             WHERE r.famiglia_documento = 'DDT_VENDITA'
               AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m)),
           (SELECT ordine_id FROM _ord WHERE nascita = 1)),
    'P0001', 'Impossibile modificare il valore interno della colonna registro_id',
    '23) ...ne'' il registro');

-- ============================================================
-- 10) Il numero scritto da fuori non viene dal registro
-- ============================================================
CREATE TEMP TABLE _fuori AS
WITH i AS (
    INSERT INTO vendite.ordini (soggetto_ruolo_id, billing_account_id, utility_id, valuta_id,
                                emittente_fiscale_id, numero, progressivo)
    SELECT o.soggetto_ruolo_id, o.billing_account_id, o.utility_id, o.valuta_id,
           o.emittente_fiscale_id, 'PGTAP-DA-FUORI', 77
      FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _ord WHERE nascita = 1)
    RETURNING numero, progressivo)
SELECT * FROM i;

SELECT is(
    (SELECT f.numero::text || '|' || COALESCE(f.progressivo::text, 'vuoto') FROM _fuori f),
    'PGTAP-DA-FUORI|vuoto',
    '10) Un numero scritto da chi crea il documento resta, e il progressivo e'' vuoto anche se passato');

-- ============================================================
-- 6/11/16-18) La commessa
-- ============================================================
CREATE TEMP TABLE _cmm AS
SELECT vendite.fn_get_or_create_commessa(
           p_billing_account_id => (SELECT billing_account_id FROM _m),
           p_utility_id         => (SELECT utility_id FROM _m),
           p_force_new          => true) AS commessa_id;

SELECT ok(
    (SELECT c.codice = pg_temp.ricomposto(c.registro_id, c.anno, c.progressivo, true)
       FROM vendite.commesse c WHERE c.id = (SELECT commessa_id FROM _cmm)),
    '6) La commessa: il codice e'' sigla, anno e progressivo con la forma del registro');

SELECT throws_ok(
    $q$INSERT INTO vendite.commesse (codice, progressivo, billing_account_id, utility_id)
       SELECT 'PGTAP-SENZA-REGISTRO', 5, billing_account_id, utility_id FROM _m$q$,
    '23514', NULL,
    '11) Un progressivo senza registro ne'' anno si rifiuta');

SELECT throws_ok(
    format($q$UPDATE vendite.commesse SET codice = 'CMM-ALTRO-2026-000000777' WHERE id = %s$q$,
           (SELECT commessa_id FROM _cmm)),
    'P0001', 'Impossibile modificare il valore interno della colonna codice',
    '16) Il codice della commessa non cambia');

SELECT throws_ok(
    format($q$UPDATE vendite.commesse SET anno = 2020 WHERE id = %s$q$, (SELECT commessa_id FROM _cmm)),
    'P0001', 'Impossibile modificare il valore interno della colonna anno',
    '17) L''anno della commessa non cambia: il codice lo porta dentro');

SELECT throws_ok(
    format($q$UPDATE vendite.commesse SET registro_id = NULL WHERE id = %s$q$, (SELECT commessa_id FROM _cmm)),
    'P0001', 'Impossibile modificare il valore interno della colonna registro_id',
    '18) Il registro della commessa non cambia');

-- ============================================================
-- 7/20) La distinta contabile
-- ============================================================
CREATE TEMP TABLE _dis AS
SELECT dbops.fn_pgtap_apri_distinta(
           p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                        WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                        ORDER BY c.id LIMIT 1),
           p_data_contabile        => script.fn_data_operativa(),
           p_origine               => 'MANUALE',
           p_emittente_fiscale_id  => (SELECT emittente_fiscale_id FROM _m)) AS contabile_id;

SELECT ok(
    (SELECT v.codice = pg_temp.ricomposto(v.registro_id, v.anno, v.progressivo, true)
       FROM pagamenti.vendite_contabili v WHERE v.id = (SELECT contabile_id FROM _dis)),
    '7) La distinta: il codice e'' sigla, anno e progressivo con la forma del registro');

SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_attribute a ON a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr::smallint[])
      WHERE t.tgrelid = 'pagamenti.vendite_contabili'::regclass
        AND t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
        AND t.tgenabled <> 'D'
        AND a.attname = 'progressivo'),
    1,
    '20) Il progressivo della distinta e'' nel suo lucchetto di colonna');

SELECT * FROM finish();

ROLLBACK;
