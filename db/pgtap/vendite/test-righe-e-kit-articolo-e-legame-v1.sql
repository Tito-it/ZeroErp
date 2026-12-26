-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Test: tre regole delle righe e dei kit nei documenti di vendita.
--   · D-2, script.trgfn_qta_from_operativa: al cambio d'articolo la riga rilegge
--     unita' e fattore; il passaggio alla quantita' fissa la pretende; il guard
--     del reso oltre il consegnato vede ogni ingresso della quantita';
--   · D-6, script.trgfn_componenti_guard_coerenza_bom: il componente si chiede
--     alla distinta alla data solo quando il legame nasce o cambia;
--   · D-4, vendite.trgfn_componenti_guard_riga_con_prezzo: niente componenti
--     sotto una riga di adesione o di esclusione.
--   Brief: brief-db-revisione-script, Q-S-11.
--   ChangeSet 20261224-47 … -54.
--
-- Tutto costruito. Ogni prova di scrittura sta in un blocco annullato: la
--   successiva riparte dallo stesso stato.
--
-- Elenco test (plan 22):
--   D-2, cinque famiglie (preventivo, ordine, DDT, contratto, offerta)
--    1) la partenza: 3 cartoni da 6 = 18
--    2) cambia l'articolo: unita' base del nuovo, fattore 1, quantita' 3
--    3) cambiano articolo e unita': l'unita' scritta resta, col fattore del nuovo
--    4) cambiano articolo, unita' e fattore: resta anche il fattore scritto
--    5) controllo: un UPDATE che non tocca gli ingressi lascia unita' e fattore
--   D-2, la fonte (contratto)
--    6) da quantita' a valle a fissa senza quantita': E_QTA_MISSING
--    7) da quantita' a valle a fissa con la quantita': calcolata
--   D-2, il reso
--    8) cambia l'articolo: unita' e fattore riletti
--    9) la sola unita', da pezzi a cartoni, oltre il consegnato: rifiutata
--   10) articolo e unita' insieme, oltre il consegnato: rifiutati
--   D-6, cinque famiglie
--   11) controllo: col legame in vigore il componente si scrive
--   12) legame chiuso: il prezzo del componente si cambia
--   13) legame chiuso: la quantita' della riga si propaga
--   14) legame chiuso: un componente nuovo su quel legame e' rifiutato
--   15) il legame cambia verso uno chiuso: rifiutato
--   16) la riga cambia kit e quantita': i componenti di prima la fermano
--   17) il componente passa a un'altra riga dello stesso kit, legame chiuso:
--       rifiutato (preventivo, ordine e DDT; altrove il kit sta su una riga sola)
--   D-4
--   18) il building block, tipo per tipo, dice cio' che dicono i due CHECK
--   19) contratto e offerta: componente sotto ADESIONE rifiutato col suo codice
--   20) contratto e offerta: componente sotto ESCLUSIONE rifiutato col suo codice
--   21) un componente spostato sotto un'ADESIONE: rifiutato
--   22) gli init sotto ADESIONE ed ESCLUSIONE: 0 componenti, nessun errore
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(22);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP righe e kit');

-- Le unita': due basi diverse e il cartone.
CREATE FUNCTION pg_temp.unita(p_codice text)
RETURNS bigint LANGUAGE sql AS $fx$
    INSERT INTO catalogo.unita_misura (codice, descrizione, tipo_uom_id)
    SELECT p_codice, p_codice, t.id FROM catalogo.uom_tipi t WHERE t.codice_interno = 'IMBALLAGGIO'
    RETURNING id;
$fx$;
CREATE TEMP TABLE _u AS
SELECT pg_temp.unita('PGRK-P') AS pz, pg_temp.unita('PGRK-Q') AS qz, pg_temp.unita('PGRK-C') AS crt;

-- A ha base PZ e cartone da 6; B ha base QZ e cartone da 20.
CREATE TEMP TABLE _a AS
SELECT dbops.fn_pgtap_crea_articolo('PGRK-A', false, p_uom_id => (SELECT pz FROM _u)) AS a,
       dbops.fn_pgtap_crea_articolo('PGRK-B', false, p_uom_id => (SELECT qz FROM _u)) AS b,
       dbops.fn_pgtap_crea_articolo('PGRK-F1', false) AS f1,
       dbops.fn_pgtap_crea_articolo('PGRK-F2', false) AS f2;
INSERT INTO catalogo.articoli_uom_operativa (articolo_id, uom_id, factor_to_base, valido_dal)
SELECT a.a, u.crt, 6,  script.fn_data_operativa() - 30 FROM _a a, _u u UNION ALL
SELECT a.b, u.crt, 20, script.fn_data_operativa() - 30 FROM _a a, _u u;

-- Il listino, coi kit KA e KE: un'adesione e un'esclusione vogliono il loro
-- articolo a listino. La tipologia e' la quota fissa: un kit si vende solo a
-- quantita' fissa. K e K2 sono i kit delle prove sulla distinta.
CREATE TEMP TABLE _l AS
WITH l AS (
    INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
    SELECT 'PGRK_' || substr(gen_random_uuid()::text, 1, 8), 'Fixture pgTAP: righe e kit', _m.utility_id,
           (SELECT t.id FROM config.listini_tipologie t WHERE t.codice = 'QUOTA_FISSA'),
           script.fn_pgtap_emittente_sr_operatore()
      FROM _m
    RETURNING id, tipologia_id)
SELECT id AS listino_id, tipologia_id, NULL::bigint AS listino_versione_id FROM l;
WITH v AS (
    INSERT INTO vendite.listini_versioni (listino_id, codice_versione, valido_dal)
    SELECT listino_id, 'PGRK_V1', script.fn_data_operativa() FROM _l
    RETURNING id)
UPDATE _l SET listino_versione_id = v.id FROM v;
CREATE TEMP TABLE _k AS
SELECT dbops.fn_pgtap_crea_articolo('PGRK-K',  false, p_is_composito => true) AS k,
       dbops.fn_pgtap_crea_articolo('PGRK-K2', false, p_is_composito => true) AS k2,
       dbops.fn_pgtap_crea_articolo('PGRK-KA', false, p_is_composito => true,
           p_listino_tipologia_id => (SELECT tipologia_id FROM _l)) AS ka,
       dbops.fn_pgtap_crea_articolo('PGRK-KE', false, p_is_composito => true,
           p_listino_tipologia_id => (SELECT tipologia_id FROM _l)) AS ke;

-- Facoltativi: l'obbligo del componente ha il suo guard e qui non c'entra.
INSERT INTO catalogo.articoli_componenti
    (prodotto_id, componente_id, coeff_qta, valido_dal, esposizione_in_fattura, obbligatorio)
SELECT p.id, c.id, 2, script.fn_data_operativa() - 30, 'DESCRITTIVO', false
  FROM _k k, _a a,
       LATERAL (VALUES (k.k), (k.k2), (k.ka), (k.ke)) AS p(id),
       LATERAL (VALUES (a.f1), (a.f2)) AS c(id);

CREATE FUNCTION pg_temp.legame(p_kit uuid, p_comp uuid)
RETURNS uuid LANGUAGE sql STABLE AS $fx$
    SELECT ac.id FROM catalogo.articoli_componenti ac
     WHERE ac.prodotto_id = p_kit AND ac.componente_id = p_comp;
$fx$;

-- Un kit sta a listino coi prezzi dei suoi componenti.
INSERT INTO vendite.listini_righe_componenti (listino_versione_id, articolo_componente_id,
       articolo_padre_id, articolo_figlio_id, prezzo, valido_dal)
SELECT v.id, ac.id, ac.prodotto_id, ac.componente_id, 10, v.valido_dal
  FROM _l JOIN vendite.listini_versioni v ON v.id = _l.listino_versione_id,
       _k k, catalogo.articoli_componenti ac
 WHERE ac.prodotto_id IN (k.ka, k.ke);
INSERT INTO vendite.listini_kit (listino_versione_id, articolo_padre_id, periodicita)
SELECT _l.listino_versione_id, x.id, 'MENSILE' FROM _l, _k k, LATERAL (VALUES (k.ka), (k.ke)) x(id);
SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', (SELECT listino_versione_id FROM _l), 'ATTIVA');

-- Le cinque famiglie. Contratto e offerta 4 e 5 senza listino, per le AGGIUNTE.
CREATE TEMP TABLE _f (n int PRIMARY KEY, testata_id bigint, tab_righe text, fk_testata text,
                      tab_comp text, fk_riga text, riga_a bigint, riga_k bigint, comp_id bigint,
                      riga_kb bigint);
INSERT INTO _f (n, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 1, p.preventivo_id, 'preventivi_righe', 'preventivo_id', 'preventivi_righe_componenti', 'riga_preventivo_id'
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP PGRK') p;
INSERT INTO _f (n, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 2, o.ordine_id, 'ordini_righe', 'ordine_id', 'ordini_righe_componenti', 'riga_ordine_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_ordine('pgTAP PGRK', 'DRAFT', _m.billing_account_id) o;
INSERT INTO _f (n, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 3, dbops.fn_pgtap_crea_ddt(_m.billing_account_id, _m.cliente_soggetto_ruolo_id, 'CONTO_VISIONE'),
       'ddt_righe', 'ddt_id', 'ddt_righe_componenti', 'riga_ddt_id'
  FROM _m;
INSERT INTO _f (n, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 4, c.contratto_id, 'contratti_righe', 'contratto_id', 'contratti_righe_componenti', 'riga_contratto_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_contratto('pgTAP PGRK', 'DRAFT', _m.billing_account_id) c;
INSERT INTO _f (n, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 5, o.offerta_id, 'offerte_commerciali_eccezioni', 'offerta_id',
       'offerte_commerciali_eccezioni_componenti', 'eccezione_offerta_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_offerta('pgTAP PGRK', 'BOZZA', _m.billing_account_id) o;

-- Una riga di vendita, con la quantita' nell'unita' data.
CREATE FUNCTION pg_temp.riga(p_n int, p_articolo uuid, p_uom bigint, p_qta numeric)
RETURNS bigint LANGUAGE plpgsql AS $fx$
DECLARE
    f     _f%ROWTYPE;
    v_id  bigint;
    v_iva config.iva.id%TYPE := (SELECT i.id FROM config.iva i
                                  WHERE i.attivo AND i.aliquota_iva > 0 ORDER BY i.id LIMIT 1);
BEGIN
    SELECT * INTO STRICT f FROM _f WHERE n = p_n;
    IF p_n >= 4 THEN
        EXECUTE format($q$INSERT INTO vendite.%I (%I, articolo_id, tipo_eccezione, prezzo_unitario,
                                 tipo_erogazione, fonte_quantita_attesa, qta_operativa, uom_operativa_id)
                          VALUES ($1, $2, 'AGGIUNTA', 1, 'UNA_TANTUM', 'FISSA', $3, $4) RETURNING id$q$,
                       f.tab_righe, f.fk_testata)
           INTO STRICT v_id USING f.testata_id, p_articolo, p_qta, p_uom;
    ELSE
        EXECUTE format($q$INSERT INTO vendite.%I (%I, articolo_id, descrizione, prezzo_unitario, iva_id,
                                 qta_operativa, uom_operativa_id)
                          VALUES ($1, $2, 'riga pgTAP', 1, $5, $3, $4) RETURNING id$q$,
                       f.tab_righe, f.fk_testata)
           INTO STRICT v_id USING f.testata_id, p_articolo, p_qta, p_uom, v_iva;
    END IF;
    RETURN v_id;
END
$fx$;

-- L'INSERT di un componente del kit sulla riga, come testo.
CREATE FUNCTION pg_temp.ins_comp(p_tab text, p_fk text, p_riga bigint, p_kit uuid, p_comp uuid)
RETURNS text LANGUAGE sql STABLE AS $fx$
    SELECT format($q$INSERT INTO vendite.%I (%I, articolo_componente_id, componente_id, coeff_qta_snapshot,
                            quantita, uom_operativa_id, prezzo_unitario, origine_prezzo, ordine)
                     SELECT %s, %L, a.id, 2, 2, a.uom_id, 10, 'MANUALE', 1
                       FROM catalogo.articoli a WHERE a.id = %L RETURNING id$q$,
                  p_tab, p_fk, p_riga, pg_temp.legame(p_kit, p_comp), p_comp);
$fx$;

DO $righe$
DECLARE
    f      _f%ROWTYPE;
    v_a    bigint;
    v_k    bigint;
    v_c    bigint;
    v_kb   bigint;
BEGIN
    FOR f IN SELECT * FROM _f ORDER BY n LOOP
        v_a := pg_temp.riga(f.n, (SELECT a FROM _a), (SELECT crt FROM _u), 3);
        v_k := pg_temp.riga(f.n, (SELECT k FROM _k), NULL, 1);
        -- Una seconda riga dello stesso kit, senza componenti: contratto e offerta non
        -- la ammettono (un'AGGIUNTA sola per articolo).
        v_kb := CASE WHEN f.n <= 3 THEN pg_temp.riga(f.n, (SELECT k FROM _k), NULL, 1) END;
        EXECUTE pg_temp.ins_comp(f.tab_comp, f.fk_riga, v_k, (SELECT k FROM _k), (SELECT f1 FROM _a)) INTO v_c;
        UPDATE _f SET riga_a = v_a, riga_k = v_k, comp_id = v_c, riga_kb = v_kb WHERE n = f.n;
    END LOOP;
END
$righe$;

-- Scopo: esegue p_sql e poi legge p_lettura (un testo), e annulla sempre tutto.
--   Rende il codice dell'errore, oppure cio' che ha letto.
CREATE FUNCTION pg_temp.prova(p_sql text, p_lettura text DEFAULT $$SELECT 'passa'$$)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE
    v_out text;
    v_cod text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        EXECUTE p_lettura INTO v_out;
        RAISE EXCEPTION USING ERRCODE = 'ZZ001', MESSAGE = coalesce(v_out, 'NULL');
    EXCEPTION
        WHEN SQLSTATE 'ZZ001' THEN
            RETURN SQLERRM;
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
            RETURN coalesce(nullif(v_cod, ''), SQLSTATE || ' ' || SQLERRM);
    END;
END
$fx$;

-- La fotografia di una riga: unita' / fattore / quantita' base.
CREATE FUNCTION pg_temp.foto(p_tab text, p_id bigint)
RETURNS text LANGUAGE sql STABLE AS $fx$
    SELECT format($q$SELECT concat_ws('/', u.codice, trim_scale(r.factor_to_base), trim_scale(r.quantita))
                       FROM vendite.%I r LEFT JOIN catalogo.unita_misura u ON u.id = r.uom_operativa_id
                      WHERE r.id = %s$q$, p_tab, p_id);
$fx$;

-- L'esito di un UPDATE sulla riga dell'articolo A, uguale sulle cinque famiglie.
CREATE FUNCTION pg_temp.su_righe(p_set text)
RETURNS text LANGUAGE sql AS $fx$
    SELECT string_agg(DISTINCT e.esito, ' | ')  || ' #' || count(*)
      FROM _f f,
           LATERAL (SELECT pg_temp.prova(
                        format('UPDATE vendite.%I SET %s WHERE id = %s', f.tab_righe, p_set, f.riga_a),
                        pg_temp.foto(f.tab_righe, f.riga_a)) AS esito) e;
$fx$;

-- ============================================================
-- 1-5) D-2: il cambio d'articolo
-- ============================================================
SELECT is(pg_temp.su_righe('meta = meta'), 'PGRK-C/6/18 #5',
    '1) la partenza: 3 cartoni da 6 fanno 18, sulle cinque famiglie');

SELECT is(pg_temp.su_righe(format('articolo_id = %L', (SELECT b FROM _a))), 'PGRK-Q/1/3 #5',
    '2) cambia l''articolo: unita'' base del nuovo, fattore 1, quantita'' ricalcolata');

-- La riga riparte dall'unita' base di A, cosi' il cartone e' un'unita' cambiata.
SELECT is(
    (SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
       FROM _f f,
            LATERAL (SELECT pg_temp.prova(
                format($q$DO $d$ BEGIN
                            UPDATE vendite.%1$I SET uom_operativa_id = %3$s WHERE id = %2$s;
                            UPDATE vendite.%1$I SET articolo_id = %4$L, uom_operativa_id = %5$s WHERE id = %2$s;
                          END $d$$q$, f.tab_righe, f.riga_a,
                       (SELECT pz FROM _u), (SELECT b FROM _a), (SELECT crt FROM _u)),
                pg_temp.foto(f.tab_righe, f.riga_a)) AS esito) e),
    'PGRK-C/20/60 #5',
    '3) cambiano articolo e unita'': l''unita'' scritta resta, col fattore dell''articolo nuovo');

SELECT is(
    (SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
       FROM _f f,
            LATERAL (SELECT pg_temp.prova(
                format($q$DO $d$ BEGIN
                            UPDATE vendite.%1$I SET uom_operativa_id = %3$s WHERE id = %2$s;
                            UPDATE vendite.%1$I SET articolo_id = %4$L, uom_operativa_id = %5$s,
                                                    factor_to_base = 19 WHERE id = %2$s;
                          END $d$$q$, f.tab_righe, f.riga_a,
                       (SELECT pz FROM _u), (SELECT b FROM _a), (SELECT crt FROM _u)),
                pg_temp.foto(f.tab_righe, f.riga_a)) AS esito) e),
    'PGRK-C/19/57 #5',
    '4) cambiano articolo, unita'' e fattore: il fattore scritto con l''unita'' resta');

SELECT is(
    (SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
       FROM _f f,
            LATERAL (SELECT pg_temp.prova(
                format($q$UPDATE vendite.%I SET prezzo_unitario = 7, articolo_id = articolo_id WHERE id = %s$q$,
                       f.tab_righe, f.riga_a),
                pg_temp.foto(f.tab_righe, f.riga_a)) AS esito) e),
    'PGRK-C/6/18 #5',
    '5) controllo: lo stesso articolo riscritto non rilegge niente');

-- ============================================================
-- 6-7) D-2: il passaggio alla quantita' fissa
-- ============================================================
CREATE FUNCTION pg_temp.da_valle(p_set text)
RETURNS text LANGUAGE sql AS $fx$
    SELECT pg_temp.prova(
        format($q$DO $d$ BEGIN
                    UPDATE vendite.contratti_righe SET fonte_quantita_attesa = 'MANUALE', qta_operativa = NULL
                     WHERE id = %1$s;
                    UPDATE vendite.contratti_righe SET fonte_quantita_attesa = 'FISSA' %2$s WHERE id = %1$s;
                  END $d$$q$, f.riga_a, p_set),
        pg_temp.foto(f.tab_righe, f.riga_a))
      FROM _f f WHERE f.n = 4;
$fx$;

SELECT is(pg_temp.da_valle(''), 'E_QTA_MISSING',
    '6) da quantita'' a valle a fissa senza scriverla: rifiutata, come in inserimento');
SELECT is(pg_temp.da_valle(', qta_operativa = 4'), 'PGRK-C/6/24',
    '7) da quantita'' a valle a fissa con la quantita'': calcolata');

-- ============================================================
-- 8-10) D-2: il reso (bolla da 10 pezzi, resi 3)
-- ============================================================
CREATE TEMP TABLE _r AS
SELECT r.resi_riga_id AS id
  FROM _m,
       LATERAL dbops.fn_pgtap_crea_ddt_da_ordine('pgTAP PGRK',
           p_billing_account_id => _m.billing_account_id, p_quantita => 10, p_prezzo => 5,
           p_articolo_id => (SELECT a FROM _a), p_fatturazione_trigger => 'SPEDITO') d,
       LATERAL dbops.fn_pgtap_crea_reso('pgTAP PGRK', d.ddt_id, 3, 'RESO_PER_RICONSEGNA', 'DRAFT') r;

CREATE FUNCTION pg_temp.su_reso(p_set text)
RETURNS text LANGUAGE sql AS $fx$
    SELECT pg_temp.prova(format('UPDATE vendite.resi_righe SET %s WHERE id = %s', p_set, r.id),
                         pg_temp.foto('resi_righe', r.id))
      FROM _r r;
$fx$;

SELECT is(pg_temp.su_reso(format('articolo_id = %L', (SELECT b FROM _a))), 'PGRK-Q/1/3',
    '8) reso: cambia l''articolo, unita'' e fattore riletti');
SELECT is(pg_temp.su_reso(format('uom_operativa_id = %s', (SELECT crt FROM _u))), 'E_RESO_QTA_SUPERA_CONSEGNATO',
    '9) reso: 3 pezzi che diventano 3 cartoni (18) superano i 10 consegnati');
SELECT is(pg_temp.su_reso(format('articolo_id = %L, uom_operativa_id = %s', (SELECT b FROM _a), (SELECT crt FROM _u))),
    'E_RESO_QTA_SUPERA_CONSEGNATO',
    '10) reso: articolo e unita'' insieme, 60 oltre i 10 consegnati');

-- ============================================================
-- 11-17) D-6: il legame con la distinta
-- ============================================================
-- L'esito di un'istruzione per famiglia. In p_sql: %1$s tabella dei componenti,
-- %2$s id del componente, %3$s tabella delle righe, %4$s id della riga del kit.
CREATE FUNCTION pg_temp.su_kit(p_sql text)
RETURNS text LANGUAGE sql AS $fx$
    SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
      FROM _f f,
           LATERAL (SELECT pg_temp.prova(
                        format(p_sql, 'vendite.' || f.tab_comp, f.comp_id, 'vendite.' || f.tab_righe, f.riga_k),
                        format($q$SELECT concat_ws('/', trim_scale(c.prezzo_unitario), trim_scale(c.quantita))
                                    FROM vendite.%I c WHERE c.id = %s$q$, f.tab_comp, f.comp_id)) AS esito) e;
$fx$;
CREATE FUNCTION pg_temp.nuovo_comp()
RETURNS text LANGUAGE sql AS $fx$
    SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
      FROM _f f,
           LATERAL (SELECT pg_temp.prova(pg_temp.ins_comp(f.tab_comp, f.fk_riga, f.riga_k,
                                         (SELECT k FROM _k), (SELECT f2 FROM _a))) AS esito) e;
$fx$;

SELECT is(pg_temp.nuovo_comp(), 'passa #5',
    '11) controllo: col legame in vigore il secondo componente si scrive');

-- Il catalogo cambia dopo che il documento e' scritto: i due legami di K finiscono
-- ieri, prima della data dei documenti.
UPDATE catalogo.articoli_componenti SET valido_al = script.fn_data_operativa() - 1
 WHERE prodotto_id = (SELECT k FROM _k);

SELECT is(pg_temp.su_kit('UPDATE %1$s SET prezzo_unitario = 12 WHERE id = %2$s'), '12/2 #5',
    '12) legame chiuso nel catalogo: il prezzo del componente si cambia');

SELECT is(pg_temp.su_kit('UPDATE %3$s SET qta_operativa = 5 WHERE id = %4$s'), '10/10 #5',
    '13) legame chiuso: la quantita'' della riga si propaga al componente');

SELECT is(pg_temp.nuovo_comp(), 'E_DOC_COMPONENTE_BOM_NON_VALIDA #5',
    '14) legame chiuso: un componente nuovo su quel legame e'' rifiutato');

SELECT is(
    pg_temp.su_kit(format('UPDATE %%1$s SET articolo_componente_id = %L, componente_id = %L WHERE id = %%2$s',
                          pg_temp.legame((SELECT k FROM _k), (SELECT f2 FROM _a)), (SELECT f2 FROM _a))),
    'E_DOC_COMPONENTE_BOM_NON_VALIDA #5',
    '15) il legame cambia verso uno chiuso: rifiutato');

SELECT is(
    pg_temp.su_kit(format('UPDATE %%3$s SET articolo_id = %L, qta_operativa = 5 WHERE id = %%4$s', (SELECT k2 FROM _k))),
    'E_DOC_COMPONENTE_NON_BOM #5',
    '16) la riga passa a un altro kit: i componenti del kit di prima la fermano');

-- Voce e componente restano: cambia solo la riga padre, e il legame e' nuovo.
SELECT is(
    (SELECT string_agg(DISTINCT e.esito, ' | ') || ' #' || count(*)
       FROM _f f,
            LATERAL (SELECT pg_temp.prova(format('UPDATE vendite.%I SET %I = %s WHERE id = %s',
                                                 f.tab_comp, f.fk_riga, f.riga_kb, f.comp_id)) AS esito) e
      WHERE f.riga_kb IS NOT NULL),
    'E_DOC_COMPONENTE_BOM_NON_VALIDA #3',
    '17) legame chiuso: il componente non passa a un''altra riga dello stesso kit (preventivo, ordine, DDT)');

-- ============================================================
-- 18-22) D-4: niente componenti senza prezzo proprio
-- ============================================================
-- La rete valutata, non letta: ogni tipo con un prezzo, contro l'espressione del CHECK.
CREATE FUNCTION pg_temp.check_ammette(p_tab regclass, p_vincolo name, p_tipo text)
RETURNS boolean LANGUAGE plpgsql AS $fx$
DECLARE v_ok boolean;
BEGIN
    EXECUTE format('SELECT %s FROM (SELECT %L::vendite.tipo_eccezione_contratto AS tipo_eccezione, 1::numeric AS prezzo_unitario) r',
                   (SELECT pg_get_expr(c.conbin, c.conrelid) FROM pg_constraint c
                     WHERE c.conrelid = p_tab AND c.conname = p_vincolo AND c.convalidated), p_tipo)
       INTO STRICT v_ok;
    RETURN v_ok;
END
$fx$;
SELECT is(
    (SELECT string_agg(concat_ws('=', t.tipo,
                 vendite.fn_tipo_eccezione_porta_prezzo(t.tipo)::text,
                 pg_temp.check_ammette('vendite.contratti_righe', 'chk_contrighe_prezzo_per_tipo_eccezione', t.tipo::text)::text,
                 pg_temp.check_ammette('vendite.offerte_commerciali_eccezioni', 'chk_offerte_eccezioni_prezzo_per_tipo_eccezione', t.tipo::text)::text),
             ' ' ORDER BY t.tipo::text COLLATE "C")
       FROM unnest(enum_range(NULL::vendite.tipo_eccezione_contratto)) AS t(tipo)),
    'ADESIONE=false=false=false AGGIUNTA=true=true=true ESCLUSIONE=false=false=false OVERRIDE=true=true=true',
    '18) fn_tipo_eccezione_porta_prezzo e i due CHECK dicono la stessa cosa, tipo per tipo');

-- Contratto e offerta col listino: KA aderito, KE escluso.
CREATE TEMP TABLE _d (n int PRIMARY KEY, testata_id bigint, ade bigint, esc bigint);
INSERT INTO _d (n, testata_id)
SELECT 4, c.contratto_id
  FROM _m, _l, LATERAL dbops.fn_pgtap_crea_contratto('pgTAP PGRK L', 'DRAFT', _m.billing_account_id,
                                                     p_listino_id => _l.listino_id) c;
INSERT INTO _d (n, testata_id)
SELECT 5, o.offerta_id
  FROM _m, _l, LATERAL dbops.fn_pgtap_crea_offerta('pgTAP PGRK L', 'BOZZA', _m.billing_account_id, _l.listino_id) o;
DO $ade$
DECLARE d record; v_ade bigint; v_esc bigint;
BEGIN
    FOR d IN SELECT x.n, x.testata_id, f.tab_righe, f.fk_testata FROM _d x JOIN _f f ON f.n = x.n LOOP
        EXECUTE format($q$INSERT INTO vendite.%I (%I, articolo_id, tipo_eccezione, tipo_erogazione,
                                 fonte_quantita_attesa, qta_operativa)
                          VALUES ($1, $2, 'ADESIONE', 'CANONE', 'FISSA', 1) RETURNING id$q$, d.tab_righe, d.fk_testata)
           INTO STRICT v_ade USING d.testata_id, (SELECT ka FROM _k);
        EXECUTE format($q$INSERT INTO vendite.%I (%I, articolo_id, tipo_eccezione)
                          VALUES ($1, $2, 'ESCLUSIONE') RETURNING id$q$, d.tab_righe, d.fk_testata)
           INTO STRICT v_esc USING d.testata_id, (SELECT ke FROM _k);
        UPDATE _d SET ade = v_ade, esc = v_esc WHERE n = d.n;
    END LOOP;
END
$ade$;

SELECT is(
    (SELECT string_agg(pg_temp.prova(pg_temp.ins_comp(f.tab_comp, f.fk_riga, d.ade, (SELECT ka FROM _k), (SELECT f1 FROM _a))),
                       ', ' ORDER BY d.n)
       FROM _d d JOIN _f f ON f.n = d.n),
    'E_DOC_COMPONENTE_RIGA_SENZA_PREZZO, E_DOC_COMPONENTE_RIGA_SENZA_PREZZO',
    '19) contratto e offerta: un componente sotto un''ADESIONE e'' rifiutato col suo codice');

SELECT is(
    (SELECT string_agg(pg_temp.prova(pg_temp.ins_comp(f.tab_comp, f.fk_riga, d.esc, (SELECT ke FROM _k), (SELECT f1 FROM _a))),
                       ', ' ORDER BY d.n)
       FROM _d d JOIN _f f ON f.n = d.n),
    'E_DOC_COMPONENTE_RIGA_SENZA_PREZZO, E_DOC_COMPONENTE_RIGA_SENZA_PREZZO',
    '20) contratto e offerta: un componente sotto un''ESCLUSIONE e'' rifiutato col suo codice');

SELECT is(
    (SELECT string_agg(pg_temp.prova(format('UPDATE vendite.%I SET %I = %s WHERE id = %s',
                                            f.tab_comp, f.fk_riga, d.ade, f.comp_id)), ', ' ORDER BY d.n)
       FROM _d d JOIN _f f ON f.n = d.n),
    'E_DOC_COMPONENTE_RIGA_SENZA_PREZZO, E_DOC_COMPONENTE_RIGA_SENZA_PREZZO',
    '21) un componente spostato sotto un''ADESIONE: rifiutato');

SELECT is(
    (SELECT concat_ws(',',
                vendite.fn_contratto_riga_componenti_init(c.ade, m.emittente_soggetto_ruolo_id, script.fn_data_operativa()),
                vendite.fn_contratto_riga_componenti_init(c.esc, m.emittente_soggetto_ruolo_id, script.fn_data_operativa()),
                vendite.fn_offerta_eccezione_componenti_init(o.ade, m.emittente_soggetto_ruolo_id, script.fn_data_operativa()),
                vendite.fn_offerta_eccezione_componenti_init(o.esc, m.emittente_soggetto_ruolo_id, script.fn_data_operativa()))
       FROM _m m, _d c, _d o WHERE c.n = 4 AND o.n = 5),
    '0,0,0,0',
    '22) gli init sotto ADESIONE ed ESCLUSIONE non creano componenti e non sollevano');

SELECT * FROM finish();
ROLLBACK;
