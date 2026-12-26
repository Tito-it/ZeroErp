-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la DOMANDA della procedura di recupero dei numeri di fattura — che
--       cosa si puo' liberare su un contatore, da dove, e che cosa lo ferma
-- ChangeSet: 20_code/vendite/20261223-64 (vendite.fn_fattura_partita_sdi),
--            20_code/script/20261223-65 (script.fn_motivo_fatture_legami_fermano),
--            -67 (script.fn_check_fatture_recuperabili),
--            -68 (script.fn_check_fatture_recupero_avvisi),
--            20_code/vendite/20261223-69 (vendite.fn_recupero_fatture_contatore),
--            -70 (vendite.fn_recupero_fatture_insieme),
--            -71 (vendite.fn_recupero_fatture_punti_di_partenza);
--            i nove codici E_RECUPERO_* dei CSV degli errori
-- Brief: brief-db-fattura-numerata-non-inviata, §2.2, D-7, D-8, §8 (P-1, P-2)
--
-- Gira come l'applicazione (runner di default). E' il punto del test 30: la
--   domanda legge sotto la RLS di chi chiede, e un operatore che non vede le
--   fatture di una sequenza non deve sentirsi dire «si puo'».
--
-- Il mondo si FABBRICA (regola zero): due aziende dal builder, coi loro
--   registri; i contatori li muove il MOTORE (vendite.fn_get_next_progressivo),
--   e sulla fattura si scrive cio' che scrive il numeratore (anno e numero da
--   NULL). Le fatture nascono dalla loro fixture, tutte sul registro delle
--   fatture dell'azienda, e l'aggancio al lotto e' la riga del ponte: la
--   domanda non guarda righe ne' attivita'.
--
--   La sequenza principale (registro delle fatture, serie vuota) e quella di
--   serie PGT, sullo stesso registro:
--     principale  1:F1(L1)  2:F2(L1)  3:F3(L2)  4:F5(L3)      [F4 in L2, senza numero]
--     PGT         1:F6(L3)  2:F7(L4)
--   L3 numera su DUE contatori: e' il caso P-1.
--
-- ⚠️ Non costruiti qui, e dichiarati: il motivo E_RECUPERO_FONDO_CONTABILIZZATO
--   (vuole un atto di fondo eseguito in contabilita') e l'avviso
--   PLAFOND_SOPRA_IL_TETTO (vuole un titolo IVA con movimenti). Per loro non c'e'
--   ancora una fixture.
--
-- Elenco test (plan 38):
--    1) fixture: sei numeri su due contatori dello stesso registro, F4 senza numero
--    2) le sette funzioni: STABLE, SECURITY INVOKER, eseguibili dall'app
--    3) il contatore: ultimo numero e seme
--    4) ⛔ contatore che non esiste: E_RECUPERO_CONTATORE_NON_TROVATO
--    5) ⛔ contatore di un registro che non e' di fatture: E_RECUPERO_REGISTRO_NON_DI_FATTURE,
--       e la check del registro (script.fn_check_registro_recuperabile)
--    6) ⭐ P-1: l'ultimo numero trascina il suo lotto e, dall'altro contatore, il lotto sopra
--    7) i contatori: dove sono, dove scenderebbero, e la data che resta
--    8) lotti interi: entra anche la fattura del lotto rimasta senza numero
--    9) ⭐ un numero a meta' lotto: si parte dal PRIMO numero del lotto
--   10) dall'altro contatore, l'ultimo numero: un lotto solo, un contatore solo
--   11) ⭐ P-1 al contrario: dal contatore di serie si trascina il principale
--   12) numero sopra l'ultimo consegnato: E_RECUPERO_NUMERO_FUORI_FASCIA, insieme vuoto
--   13) ⛔ numero zero: E_VENDITE_CHIAMATA_NON_VALIDA
--   14) i punti di partenza: i confini fra i lotti, dall'ultimo all'indietro
--   15) i punti di partenza dell'altro contatore
--   16) gruppo nullo o vuoto: nessun motivo, nessun avviso
--   17) una fattura che non esiste: E_FATTURA_NON_TROVATA, primo motivo
--   18) una fattura registrata: E_RECUPERO_FATTURA_FUORI_DAL_LOTTO, con lo stato
--   19) ⭐ P-2: un incasso ferma, col motivo dei legami e la chiave del recupero
--   20) ⛔ i punti di partenza: quello sopra resta, poi si fermano al primo non
--       liberabile e lo restituiscono
--   21) il motivo dei legami sollevato: la frase del catalogo
--   22) ⛔ la sede del motivo rifiuta una regola che non conosce
--   23) ⭐ un tentativo SDI ancora da inviare non ferma: vale la regola del
--       recupero, non quella della pulizia
--   24) ⭐ P-1: la fattura TRASCINATA partita per lo SDI ferma il punto di partenza
--   25) il motivo sollevato: la frase del catalogo col suo valore
--   26) ⛔ dal contatore della fattura partita: fermo anche da li'
--   27) avviso: un invio per mail fallito non e' un'uscita
--   28) ⭐ avviso: il PDF scaricato; avvisa e non ferma
--   29) un lotto nuovo in cima: si libera da solo, senza toccare quelli sotto
--   30) ⛔ RLS: chi non vede le fatture della sequenza riceve
--       E_RECUPERO_SEQUENZA_NON_INTERA, e nessuna fattura
--   31) una fattura numerata fuori da ogni lotto: E_RECUPERO_FATTURA_SENZA_LOTTO
--   32) un numero consegnato senza fattura: E_RECUPERO_SEQUENZA_NON_INTERA
--   33) D-7, fixture: il registro passa alla numerazione continua; il contatore
--       nuovo parte dal seme
--   34) ⭐ D-7: il lotto con una fattura numerata prima del cambio:
--       E_RECUPERO_FATTURA_SOTTO_IL_SEME
--   35) D-7: il numero al seme non si libera
--   36) D-7: il contatore d'anno, superato, non libera piu' niente
--   37) i nove codici sono vivi, con la loro classe e la frase italiana
--   38) ⭐ P-5: una fattura sta in UN lotto solo: il ponte rifiuta la seconda
--       riga (uq_fatturazione_lotti_fatture_fattura, 00_schema/20261223-73)
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, col suo operatore: serve solo al test 30. Si costruisce
-- PRIMA del mondo: con un contesto aperto il builder del mondo riusa l'azienda
-- di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Il mondo del test: azienda, operatore, cliente.
CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP recupero domanda');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(38);

-- L'esito di un'istruzione: 'ok', oppure il codice di dominio (canale
-- CONSTRAINT di script.fn_log_and_raise_error), oppure SQLSTATE e messaggio per
-- un errore che non e' di dominio.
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

-- ============================================================
-- La fixture
-- ============================================================
CREATE TEMP TABLE t_l AS
SELECT v.k, l.lotto_id
  FROM (VALUES ('L1'), ('L2'), ('L3'), ('L4'), ('L5')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto(
           'recupero ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) l;

-- Le fatture, col lotto a cui vanno (F8 non ne ha).
CREATE TEMP TABLE t_f AS
SELECT v.k, v.l, f.fattura_id, f.registro_id
  FROM (VALUES ('F1', 'L1'), ('F2', 'L1'), ('F3', 'L2'), ('F4', 'L2'), ('F5', 'L3'), ('F6', 'L3'),
               ('F7', 'L4'), ('F9', 'L5'), ('F10', 'L5'), ('F8', NULL)) v(k, l)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'recupero ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id)
SELECT l.lotto_id, f.fattura_id
  FROM t_f f
  JOIN t_l l ON l.k = f.l;

-- Il registro delle fatture del mondo e l'anno dei contatori.
CREATE TEMP TABLE t_r AS
SELECT (SELECT registro_id FROM t_f WHERE k = 'F1') AS registro_id,
       EXTRACT(YEAR FROM script.fn_data_operativa())::smallint AS anno;

-- Numera come il numeratore: il numero dal MOTORE, che muove il contatore, poi
-- anno e numero sulla fattura, da NULL. La serie si scrive prima, sulla bozza.
CREATE FUNCTION pg_temp.numera(p_k text, p_serie text DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_id     bigint := (SELECT fattura_id FROM t_f WHERE k = p_k);
    v_numero bigint;
BEGIN
    IF p_serie IS NOT NULL THEN
        UPDATE vendite.fatture SET serie = p_serie WHERE id = v_id;
    END IF;
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, COALESCE(p_serie, ''), NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = v_id;
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = v_id;
    RETURN v_numero;
END;
$f$;

SELECT pg_temp.numera(v.k, v.serie)
  FROM (VALUES (1, 'F1', NULL), (2, 'F2', NULL), (3, 'F3', NULL), (4, 'F5', NULL),
               (5, 'F6', 'PGT'), (6, 'F7', 'PGT')) v(ord, k, serie)
 ORDER BY v.ord;

-- I nomi della fixture al posto degli id, per asserzioni che si leggono.
CREATE FUNCTION pg_temp.fatture(p_ids bigint[]) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(COALESCE(f.k, '?' || u.id), ',' ORDER BY length(f.k), f.k), '-')
      FROM unnest(p_ids) AS u(id)
      LEFT JOIN t_f f ON f.fattura_id = u.id
$f$;

CREATE FUNCTION pg_temp.lotti(p_ids bigint[]) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(COALESCE(l.k, '?' || u.id), ',' ORDER BY l.k), '-')
      FROM unnest(p_ids) AS u(id)
      LEFT JOIN t_l l ON l.lotto_id = u.id
$f$;

CREATE FUNCTION pg_temp.codici(p_motivi jsonb) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT COALESCE(string_agg(m ->> 'codice', ',' ORDER BY ord), '-')
      FROM jsonb_array_elements(p_motivi) WITH ORDINALITY AS x(m, ord)
$f$;

-- L'insieme di un punto in una riga confrontabile.
CREATE FUNCTION pg_temp.insieme(p_anno smallint, p_serie text, p_numero bigint) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT 'da=' || i.numero_da || ' liberabile=' || i.liberabile
           || ' lotti=' || pg_temp.lotti(i.lotti_ids)
           || ' fatture=' || pg_temp.fatture(i.fatture_ids)
           || ' contatori=' || jsonb_array_length(i.contatori)
           || ' motivi=' || pg_temp.codici(i.motivi)
      FROM vendite.fn_recupero_fatture_insieme(
               (SELECT registro_id FROM t_r), p_anno, p_serie, p_numero) i
$f$;

-- I punti di partenza di un contatore: numero e risposta, nell'ordine in cui escono.
CREATE FUNCTION pg_temp.punti(p_anno smallint, p_serie text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(p.numero_da || ':' || p.liberabile, ',' ORDER BY ord), '-')
      FROM vendite.fn_recupero_fatture_punti_di_partenza(
               (SELECT registro_id FROM t_r), p_anno, p_serie) WITH ORDINALITY AS p(
               numero_da, liberabile, lotti_ids, fatture_ids, contatori, motivi, avvisi, ord)
$f$;

SELECT is(
    (SELECT string_agg(t.k || '=' || COALESCE(f.serie, '') || COALESCE(f.numero::text, '-'), ','
                       ORDER BY length(t.k), t.k)
            || '|registri=' || count(DISTINCT f.registro_id)
       FROM t_f t
       JOIN vendite.fatture f ON f.id = t.fattura_id
      WHERE t.k IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7')),
    'F1=1,F2=2,F3=3,F4=-,F5=4,F6=PGT1,F7=PGT2|registri=1',
    '1) fixture: sei numeri su due contatori dello stesso registro, F4 senza numero');

-- ============================================================
-- 2) Struttura
-- ============================================================
SELECT is(
    (SELECT count(*)
       FROM pg_proc p
      WHERE p.oid IN (to_regprocedure('vendite.fn_fattura_partita_sdi(bigint)'),
                      to_regprocedure('script.fn_motivo_fatture_legami_fermano(bigint[],text,text[],text,bigint[])'),
                      to_regprocedure('script.fn_check_fatture_recuperabili(bigint[])'),
                      to_regprocedure('script.fn_check_registro_recuperabile(bigint)'),
                      to_regprocedure('script.fn_check_fatture_recupero_avvisi(bigint[])'),
                      to_regprocedure('vendite.fn_recupero_fatture_contatore(bigint,smallint,character varying)'),
                      to_regprocedure('vendite.fn_recupero_fatture_insieme(bigint,smallint,character varying,bigint)'),
                      to_regprocedure('vendite.fn_recupero_fatture_punti_di_partenza(bigint,smallint,character varying)'))
        AND p.provolatile = 's'
        AND NOT p.prosecdef
        AND has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')),
    8::bigint,
    '2) le otto funzioni della domanda: STABLE, SECURITY INVOKER, eseguibili dall''app');

-- ============================================================
-- 3-5) Il contatore
-- ============================================================
SELECT is(
    (SELECT 'ultimo=' || c.last_numero || ' seme=' || c.seme
       FROM vendite.fn_recupero_fatture_contatore(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '') c),
    'ultimo=4 seme=0',
    '3) il contatore: ultimo numero consegnato e seme');

SELECT is(
    pg_temp.esito(format(
        'SELECT * FROM vendite.fn_recupero_fatture_contatore(%s, 1999::smallint, %L)',
        (SELECT registro_id FROM t_r), '')),
    'E_RECUPERO_CONTATORE_NON_TROVATO',
    '4) un contatore che non esiste: E_RECUPERO_CONTATORE_NON_TROVATO');

-- Il registro dei DDT della stessa azienda, col suo contatore dal motore.
CREATE TEMP TABLE t_ddt AS
SELECT r.id AS registro_id
  FROM vendite.registri_fatturazione r
 WHERE r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo)
   AND r.famiglia_documento = 'DDT_VENDITA'
   AND r.utility_id IS NULL AND r.attivo
 ORDER BY r.id
 LIMIT 1;

SELECT vendite.fn_get_next_progressivo(
           (SELECT registro_id FROM t_ddt), script.fn_data_operativa(), NULL, '', NULL, 'DDT_VENDITA');

SELECT is(
    pg_temp.esito(format(
        'SELECT * FROM vendite.fn_recupero_fatture_contatore(%s, %s::smallint, %L)',
        (SELECT registro_id FROM t_ddt), (SELECT anno FROM t_r), ''))
        || ' | fatture=' || pg_temp.codici(script.fn_check_registro_recuperabile((SELECT registro_id FROM t_r)))
        || ' ddt=' || (SELECT string_agg((m ->> 'codice') || '/' || (m ->> 'reason_key') || '/' || (m -> 'valori' ->> 0), ',')
                         FROM jsonb_array_elements(script.fn_check_registro_recuperabile((SELECT registro_id FROM t_ddt))) m)
        || ' inesistente=' || pg_temp.esito('SELECT script.fn_check_registro_recuperabile(-1)'),
    'E_RECUPERO_REGISTRO_NON_DI_FATTURE | fatture=- ddt=E_RECUPERO_REGISTRO_NON_DI_FATTURE'
        || '/amministrazione.registri_fatturazione.recupero_blocco.non_di_fatture/'
        || (SELECT r.codice FROM vendite.registri_fatturazione r WHERE r.id = (SELECT registro_id FROM t_ddt))
        || ' inesistente=E_VENDITE_CHIAMATA_NON_VALIDA',
    '5) un registro che non e'' di fatture: il contatore rifiuta col motivo della check del registro, che su un registro di fatture tace');

-- ============================================================
-- 6-13) L'insieme di un punto di partenza
-- ============================================================
SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 4),
    'da=4 liberabile=true lotti=L3,L4 fatture=F5,F6,F7 contatori=2 motivi=-',
    '6) P-1: l''ultimo numero trascina il suo lotto L3 e, dal contatore di serie, il lotto L4 che gli sta sopra');

SELECT is(
    (SELECT string_agg('serie=' || (c ->> 'serie') || ' ' || (c ->> 'last_numero') || '>' || (c ->> 'last_numero_nuovo')
                       || ' data=' || COALESCE(c ->> 'ultima_data_nuova', '-'), ' | ' ORDER BY ord)
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 4) i
      CROSS JOIN jsonb_array_elements(i.contatori) WITH ORDINALITY AS x(c, ord)),
    format('serie= 4>3 data=%s | serie=PGT 2>0 data=-',
           (SELECT f.data FROM vendite.fatture f WHERE f.id = (SELECT fattura_id FROM t_f WHERE k = 'F3'))),
    '7) i contatori: il principale scende a 3 con la data della fattura che resta, quello di serie a 0 senza data');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 3),
    'da=3 liberabile=true lotti=L2,L3,L4 fatture=F3,F4,F5,F6,F7 contatori=2 motivi=-',
    '8) lotti interi: col lotto L2 entra anche F4, rimasta senza numero');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 2),
    'da=1 liberabile=true lotti=L1,L2,L3,L4 fatture=F1,F2,F3,F4,F5,F6,F7 contatori=2 motivi=-',
    '9) un numero a meta'' del lotto L1: si parte dal primo numero del lotto');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), 'PGT', 2),
    'da=2 liberabile=true lotti=L4 fatture=F7 contatori=1 motivi=-',
    '10) dal contatore di serie, l''ultimo numero: un lotto solo e un contatore solo');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), 'PGT', 1),
    'da=1 liberabile=true lotti=L3,L4 fatture=F5,F6,F7 contatori=2 motivi=-',
    '11) P-1 al contrario: dal contatore di serie il lotto L3 trascina il contatore principale');

SELECT is(
    (SELECT pg_temp.insieme((SELECT anno FROM t_r), '', 5)
            || ' valori=' || (i.motivi -> 0 -> 'valori')::text
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 5) i),
    'da=5 liberabile=false lotti=- fatture=- contatori=0 motivi=E_RECUPERO_NUMERO_FUORI_FASCIA valori=["5", "0", "4"]',
    '12) un numero sopra l''ultimo consegnato: E_RECUPERO_NUMERO_FUORI_FASCIA, col numero, il seme e l''ultimo; insieme vuoto');

SELECT is(
    pg_temp.esito(format(
        'SELECT * FROM vendite.fn_recupero_fatture_insieme(%s, %s::smallint, %L, 0)',
        (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '')),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '13) numero zero: E_VENDITE_CHIAMATA_NON_VALIDA');

-- ============================================================
-- 14-15) I punti di partenza
-- ============================================================
SELECT is(
    pg_temp.punti((SELECT anno FROM t_r), ''),
    '4:true,3:true,1:true',
    '14) i punti di partenza: i confini fra i lotti, dall''ultimo numero all''indietro');

SELECT is(
    pg_temp.punti((SELECT anno FROM t_r), 'PGT'),
    '2:true,1:true',
    '15) i punti di partenza del contatore di serie');

-- ============================================================
-- 16-18) Le due check da sole
-- ============================================================
SELECT is(
    script.fn_check_fatture_recuperabili(NULL)
        || script.fn_check_fatture_recuperabili(ARRAY[]::bigint[])
        || script.fn_check_fatture_recupero_avvisi(NULL)
        || script.fn_check_fatture_recupero_avvisi(ARRAY[NULL]::bigint[]),
    '[]'::jsonb,
    '16) gruppo nullo, vuoto o di soli NULL: nessun motivo e nessun avviso');

SELECT is(
    (SELECT (m -> 0 ->> 'codice') || '/' || (m -> 0 -> 'valori' ->> 0)
       FROM script.fn_check_fatture_recuperabili(
                ARRAY[(SELECT fattura_id FROM t_f WHERE k = 'F1'), -1]) m),
    'E_FATTURA_NON_TROVATA/-1',
    '17) una fattura che non esiste, o che chi chiede non vede: E_FATTURA_NON_TROVATA, primo motivo');

-- Una fattura registrata in contabilita': il lotto non la governa piu'.
CREATE TEMP TABLE t_reg AS
SELECT f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('recupero REG', 'REGISTRATA',
           (SELECT billing_account_id FROM t_mondo)) f;

SELECT is(
    (SELECT pg_temp.codici(m) || '/' || (m -> 0 -> 'valori' ->> 0) || '/' || (m -> 0 -> 'valori' ->> 1)
       FROM script.fn_check_fatture_recuperabili(ARRAY[(SELECT fattura_id FROM t_reg)]) m),
    'E_RECUPERO_FATTURA_FUORI_DAL_LOTTO/1/'
        || (SELECT s.descrizione FROM config.stati_doc_fiscale s WHERE s.codice_interno = 'REGISTRATA'),
    '18) una fattura registrata: E_RECUPERO_FATTURA_FUORI_DAL_LOTTO, con quante e in che stato');

-- ============================================================
-- 19-22) P-2: i legami che fermano il recupero
-- ============================================================
-- Un incasso su F3. L'applicazione i movimenti li legge soltanto: la riga la
-- scrive la fixture dei pagamenti.
CREATE TEMP TABLE t_incasso AS
SELECT (dbops.fn_pgtap_scrivi_pagamenti(
            'pagamenti.vendite_movimenti',
            jsonb_build_object(
                'fattura_id',         (SELECT fattura_id FROM t_f WHERE k = 'F3'),
                'billing_account_id', (SELECT billing_account_id FROM t_mondo),
                'data_effettiva',     script.fn_data_operativa(),
                'data_registrazione', script.fn_data_operativa(),
                'importo',            1,
                'meta',               jsonb_build_object('test_scope', 'pgtap_recupero_domanda'))) ->> 'id')::bigint AS id;

-- Il vocabolario, per non ricopiare qui la sua frase.
CREATE TEMP TABLE t_voc AS
SELECT v.descrizione
  FROM vendite.tipi_legami_fattura v
 WHERE v.codice_interno = 'INCASSO';

SELECT is(
    (SELECT pg_temp.insieme((SELECT anno FROM t_r), '', 3)
            || ' chiave=' || (i.motivi -> 0 ->> 'reason_key')
            || ' legami=' || (i.motivi -> 0 -> 'legami' -> 0 ->> 'tipo')
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 3) i),
    'da=3 liberabile=false lotti=L2,L3,L4 fatture=F3,F4,F5,F6,F7 contatori=2 motivi=E_FATTURE_LEGAMI_FERMANO'
        || ' chiave=vendite.fatture.recupero_reason.legami_fermano legami=INCASSO',
    '19) P-2: l''incasso su F3 ferma, col motivo dei legami, la chiave del recupero e il tipo dal vocabolario');

SELECT is(
    pg_temp.punti((SELECT anno FROM t_r), ''),
    '4:true,3:false',
    '20) i punti di partenza: quello sopra resta, poi si fermano al primo non liberabile e lo restituiscono');

SELECT throws_like(
    format($q$SELECT script.fn_raise_primo_motivo_se_presente(
                  'vendite', 'pgtap_recupero_domanda',
                  script.fn_check_fatture_recuperabili(ARRAY[%s::bigint]))$q$,
           (SELECT fattura_id FROM t_f WHERE k = 'F3')),
    '%1 fattura/e%' || (SELECT descrizione FROM t_voc) || '%',
    '21) il motivo dei legami sollevato: la frase del catalogo, con quante fatture e il tipo di legame');

SELECT is(
    pg_temp.esito(format(
        'SELECT script.fn_motivo_fatture_legami_fermano(ARRAY[%s::bigint], %L, NULL, %L)',
        (SELECT fattura_id FROM t_f WHERE k = 'F3'), 'ALTRO', 'vendite.fatture.recupero_reason.legami_fermano')),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '22) la sede del motivo rifiuta una regola che non conosce: E_SCRIPT_CHIAMATA_NON_VALIDA');

-- ============================================================
-- 23-26) Lo SDI
-- ============================================================
INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
SELECT (SELECT fattura_id FROM t_f WHERE k = 'F7'), 1, s.id
  FROM config.stati_sdi s
 WHERE s.codice_interno = 'DA_INVIARE';

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 4),
    'da=4 liberabile=true lotti=L3,L4 fatture=F5,F6,F7 contatori=2 motivi=-',
    '23) un tentativo SDI ancora da inviare non ferma: vale la regola del recupero, non quella della pulizia');

UPDATE vendite.fatture_sdi t
   SET stato_sdi_id = (SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = 'INVIATA')
 WHERE t.fattura_id = (SELECT fattura_id FROM t_f WHERE k = 'F7');

SELECT is(
    (SELECT pg_temp.insieme((SELECT anno FROM t_r), '', 4)
            || ' partite=' || pg_temp.fatture(ARRAY(SELECT jsonb_array_elements_text(i.motivi -> 0 -> 'fatture')::bigint))
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 4) i),
    'da=4 liberabile=false lotti=L3,L4 fatture=F5,F6,F7 contatori=2 motivi=E_RECUPERO_FATTURA_PARTITA_SDI partite=F7',
    '24) P-1: F7, trascinata dall''altro contatore e partita per lo SDI, ferma il punto di partenza del principale');

SELECT throws_like(
    format($q$SELECT script.fn_raise_primo_motivo_se_presente(
                  'vendite', 'pgtap_recupero_domanda',
                  (SELECT i.motivi FROM vendite.fn_recupero_fatture_insieme(%s, %s::smallint, '', 4) i))$q$,
           (SELECT registro_id FROM t_r), (SELECT anno FROM t_r)),
    '%1 fattura/e sono gia'' partite verso lo SDI%',
    '25) il motivo sollevato: la frase del catalogo col suo valore');

SELECT is(
    pg_temp.punti((SELECT anno FROM t_r), 'PGT'),
    '2:false',
    '26) dal contatore della fattura partita: fermo anche da li''');

-- ============================================================
-- 27-28) Gli avvisi
-- ============================================================
CREATE TEMP TABLE t_pdf AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', (SELECT fattura_id FROM t_f WHERE k = 'F1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio)
SELECT documento_generato_id, 'INVIATO_EMAIL', 'KO', 'Fixture pgTAP: invio fallito' FROM t_pdf;

SELECT is(
    script.fn_check_fatture_recupero_avvisi(ARRAY(SELECT fattura_id FROM t_f WHERE k IN ('F1', 'F2'))),
    '[]'::jsonb,
    '27) il PDF c''e'' e l''invio per mail e'' fallito: non e'' un''uscita, nessun avviso');

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio)
SELECT documento_generato_id, 'SCARICATO', 'OK', 'Fixture pgTAP: scaricato' FROM t_pdf;

SELECT is(
    (SELECT (a -> 0 ->> 'avviso') || '/' || (a -> 0 ->> 'avviso_key') || '/' || (a -> 0 -> 'valori' ->> 0)
            || '/' || pg_temp.fatture(ARRAY(SELECT jsonb_array_elements_text(a -> 0 -> 'fatture')::bigint))
            || '/motivi=' || pg_temp.codici(script.fn_check_fatture_recuperabili(g.ids))
       FROM (SELECT ARRAY(SELECT fattura_id FROM t_f WHERE k IN ('F1', 'F2')) AS ids) g
      CROSS JOIN LATERAL script.fn_check_fatture_recupero_avvisi(g.ids) a),
    'PDF_USCITO/vendite.fatture.recupero_avviso.pdf_uscito/1/F1/motivi=-',
    '28) il PDF di F1 e'' stato scaricato: l''avviso dice quale fattura, e non e'' un motivo');

-- ============================================================
-- 29-32) La cima della sequenza
-- ============================================================
-- Il lotto L5: F10 prende il numero 5, F9 resta in bozza.
SELECT pg_temp.numera('F10');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 5),
    'da=5 liberabile=true lotti=L5 fatture=F9,F10 contatori=1 motivi=-',
    '29) un lotto nuovo in cima: si libera da solo, senza toccare i lotti sotto');

-- ⛔ L'operatore dell'ALTRA azienda: il contatore lo legge (non ha row security),
--   le fatture no. Non deve sentirsi dire «si puo'».
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;

CREATE TEMP TABLE t_cieco AS
SELECT i.liberabile, cardinality(i.fatture_ids) AS fatture, i.motivi
  FROM vendite.fn_recupero_fatture_insieme(
           (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 5) i;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT is(
    (SELECT 'liberabile=' || c.liberabile || ' fatture=' || c.fatture || ' motivi=' || pg_temp.codici(c.motivi)
            || ' valori=' || (c.motivi -> 0 -> 'valori' ->> 0)
       FROM t_cieco c),
    'liberabile=false fatture=0 motivi=E_RECUPERO_SEQUENZA_NON_INTERA valori=1',
    '30) RLS: chi non vede le fatture della sequenza riceve E_RECUPERO_SEQUENZA_NON_INTERA, e nessuna fattura');

-- F8 prende il numero 6 e non sta in nessun lotto.
SELECT pg_temp.numera('F8');

SELECT is(
    pg_temp.insieme((SELECT anno FROM t_r), '', 6),
    'da=6 liberabile=false lotti=- fatture=F8 contatori=1 motivi=E_RECUPERO_FATTURA_SENZA_LOTTO',
    '31) una fattura numerata fuori da ogni lotto: E_RECUPERO_FATTURA_SENZA_LOTTO');

-- Il numero 7 esce dal motore e nessuna fattura lo prende: un buco.
SELECT vendite.fn_get_next_progressivo(
           (SELECT registro_id FROM t_r), script.fn_data_operativa(), NULL, '', NULL, 'FATTURA');

SELECT is(
    (SELECT pg_temp.insieme((SELECT anno FROM t_r), '', 7)
            || ' valori=' || (i.motivi -> 0 -> 'valori' ->> 0)
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 7) i),
    'da=7 liberabile=false lotti=- fatture=- contatori=1 motivi=E_RECUPERO_SEQUENZA_NON_INTERA valori=1',
    '32) un numero consegnato che nessuna fattura porta: E_RECUPERO_SEQUENZA_NON_INTERA');

-- ============================================================
-- 33-36) D-7: il registro cambia politica di azzeramento
-- ============================================================
-- Da annuale a continua: il contatore continuo (anno 0) nasce dal seme, cioe'
-- dall'ultimo numero del contatore d'anno, e F9 prende il numero dopo.
UPDATE vendite.registri_fatturazione SET reset_policy = 'NESSUNA'
 WHERE id = (SELECT registro_id FROM t_r);

SELECT pg_temp.numera('F9');

SELECT is(
    (SELECT 'ultimo=' || c.last_numero || ' seme=' || c.seme
       FROM vendite.fn_recupero_fatture_contatore((SELECT registro_id FROM t_r), 0::smallint, '') c),
    'ultimo=8 seme=7',
    '33) D-7, fixture: il contatore continuo parte dal seme 7, e F9 ha il numero 8');

SELECT is(
    (SELECT pg_temp.insieme(0::smallint, '', 8) || ' valori=' || (i.motivi -> 0 -> 'valori' ->> 0)
       FROM vendite.fn_recupero_fatture_insieme((SELECT registro_id FROM t_r), 0::smallint, '', 8) i),
    'da=8 liberabile=false lotti=L5 fatture=F9,F10 contatori=1 motivi=E_RECUPERO_FATTURA_SOTTO_IL_SEME valori=1',
    '34) D-7: il lotto L5 porta F10, numerata prima del cambio: E_RECUPERO_FATTURA_SOTTO_IL_SEME');

SELECT is(
    (SELECT pg_temp.codici(i.motivi) || ' valori=' || (i.motivi -> 0 -> 'valori')::text
       FROM vendite.fn_recupero_fatture_insieme((SELECT registro_id FROM t_r), 0::smallint, '', 7) i),
    'E_RECUPERO_NUMERO_FUORI_FASCIA valori=["7", "7", "8"]',
    '35) D-7: il numero al seme l''ha dato un altro contatore, e questo non lo libera');

SELECT is(
    (SELECT pg_temp.codici(i.motivi) || ' valori=' || (i.motivi -> 0 -> 'valori')::text
       FROM vendite.fn_recupero_fatture_insieme(
                (SELECT registro_id FROM t_r), (SELECT anno FROM t_r), '', 7) i),
    'E_RECUPERO_NUMERO_FUORI_FASCIA valori=["7", "8", "7"]',
    '36) D-7: il contatore d''anno, superato da quello continuo, non libera piu'' niente');

-- ============================================================
-- 37) Il catalogo dei codici
-- ============================================================
SELECT is(
    (SELECT string_agg(ce.codice || ':' || ce.classe, ',' ORDER BY ce.codice)
       FROM config.codici_errore ce
       JOIN config.messaggi_errore me ON me.codice = ce.codice AND me.lingua = 'it'
      -- I nove della domanda, per nome: la procedura ne aggiunge altri (la traccia, il verbo).
      WHERE ce.codice = ANY (ARRAY[
                'E_RECUPERO_CONTATORE_NON_TROVATO', 'E_RECUPERO_FATTURA_FUORI_DAL_LOTTO',
                'E_RECUPERO_FATTURA_PARTITA_SDI', 'E_RECUPERO_FATTURA_SENZA_LOTTO',
                'E_RECUPERO_FATTURA_SOTTO_IL_SEME', 'E_RECUPERO_FONDO_CONTABILIZZATO',
                'E_RECUPERO_NUMERO_FUORI_FASCIA', 'E_RECUPERO_REGISTRO_NON_DI_FATTURE',
                'E_RECUPERO_SEQUENZA_NON_INTERA'])
        AND ce.obsoleto_dal IS NULL),
    'E_RECUPERO_CONTATORE_NON_TROVATO:NON_TROVATO,'
        || 'E_RECUPERO_FATTURA_FUORI_DAL_LOTTO:CONFLITTO_STATO,'
        || 'E_RECUPERO_FATTURA_PARTITA_SDI:CONFLITTO_STATO,'
        || 'E_RECUPERO_FATTURA_SENZA_LOTTO:CONFLITTO_STATO,'
        || 'E_RECUPERO_FATTURA_SOTTO_IL_SEME:CONFLITTO_STATO,'
        || 'E_RECUPERO_FONDO_CONTABILIZZATO:CONFLITTO_STATO,'
        || 'E_RECUPERO_NUMERO_FUORI_FASCIA:CONFLITTO_STATO,'
        || 'E_RECUPERO_REGISTRO_NON_DI_FATTURE:DATO_ERRATO,'
        || 'E_RECUPERO_SEQUENZA_NON_INTERA:CONFLITTO_STATO',
    '37) i nove codici del recupero sono vivi, con la loro classe e la frase italiana');

-- ============================================================
-- 38) P-5: una fattura sta in un lotto solo
-- ============================================================
-- F9 sta in L5. Un secondo lotto non la puo' prendere: lo rifiuta l'unicita'
-- del ponte su fattura_id. La domanda conta su questo quando libera lotti
-- interi: i lotti di una fattura sono uno.
INSERT INTO t_l (k, lotto_id)
SELECT 'L6', l.lotto_id
  FROM dbops.fn_pgtap_crea_lotto(
           'recupero L6', 'DRAFT', (SELECT billing_account_id FROM t_mondo)) l;

SELECT matches(
    pg_temp.esito(format(
        'INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id) VALUES (%s, %s)',
        (SELECT lotto_id FROM t_l WHERE k = 'L6'),
        (SELECT fattura_id FROM t_f WHERE k = 'F9'))),
    '^23505: .*uq_fatturazione_lotti_fatture_fattura',
    '38) P-5: F9 sta gia'' in L5, e il ponte non la lascia entrare in L6');

SELECT * FROM finish();
ROLLBACK;
