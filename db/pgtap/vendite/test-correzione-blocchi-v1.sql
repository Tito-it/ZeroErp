-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: che cosa chiude una fattura numerata, e che cosa la scartata o la
--       correzione di una fattura ferma intorno a lei
-- ChangeSet: 00_schema/documenti/20261226-52, 20_code/vendite/20261226-53, -54, -56, -57,
--            -58, -60, 20_code/script/20261226-55, 20_code/pagamenti/20261226-59,
--            20_code/documenti/20261226-61 … -63; i codici nei CSV
-- Brief: brief-db-be-correzione-fattura-numerata, §7.14
--
-- Gira come l'applicazione (runner di default).
--
-- Tre clienti della stessa azienda:
--   Rossi    R100 e poi R120, R130: fatture vere, rigenerabili
--   Bianchi  B102, numerata dopo R100: un altro cliente non conta
--   Verdi    le coppie dei fondi, con la chiave uguale per costruzione
--
-- ⚠️ R100, B102, R120 sono nomi: i numeri li da' il motore. Quelli da 900000 li
--   scrive il test, dove serve un ordine preciso.
-- ⚠️ Non provata, e dichiarata: la gara fra due sessioni. Il 21 ne asserisce la
--   forma (il lucchetto e la fila). La fattura liberata da un recupero la prova
--   vendite/test-annulla-lotto-dopo-recupero-v1, che la ristampa.
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP blocchi');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

DO $perm$ BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'correggi_fattura_numerata');
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_mondo), 'pagamenti', 'TUTTO');
END $perm$;

SELECT plan(29);

-- ============================================================
-- La fixture
-- ============================================================
CREATE TEMP TABLE t_ba (k text PRIMARY KEY, ba bigint);
INSERT INTO t_ba SELECT 'R', billing_account_id FROM t_mondo;
INSERT INTO t_ba SELECT 'B', billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('pgTAP blocchi Bianchi');
INSERT INTO t_ba SELECT 'V', billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('pgTAP blocchi Verdi');

CREATE TEMP TABLE t_f (k text PRIMARY KEY, fattura_id bigint, lotto_id bigint, attivita_id bigint);

CREATE FUNCTION pg_temp.f(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT fattura_id FROM t_f WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.stato_id(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice $f$;

-- L'esito di un'istruzione nell'unita' di lavoro di un verbo.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE v_codice text; v_stato text; v_msg text;
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME, v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN CASE WHEN v_stato = 'P0001' AND v_codice <> '' THEN v_codice ELSE v_stato || ': ' || v_msg END;
END $f$;

CREATE FUNCTION pg_temp.porta(p_k text, p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE v_lotto bigint := (SELECT lotto_id FROM t_f WHERE k = p_k);
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    PERFORM vendite.fn_lotto_proietta_stato_step(v_lotto, pg_temp.stato_id(p_codice));
    PERFORM vendite.fn_sync_lotto_fatture_stato(v_lotto, pg_temp.stato_id(p_codice));
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

-- Una fattura vera, sola nel suo lotto, calcolata e in EMESSA: manca il numero.
CREATE FUNCTION pg_temp.vera(p_k text, p_cliente text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_ba bigint := (SELECT ba FROM t_ba WHERE k = p_cliente);
    v_c record; v_l bigint; v_fat bigint;
BEGIN
    SELECT * INTO v_c FROM dbops.fn_pgtap_crea_commessa('blocchi ' || p_k, 'PRONTA_FATTURAZIONE', v_ba,
                                                        p_con_sorgente_root => true);
    INSERT INTO anagrafiche.emittenti_fiscali_utilities
        (emittente_soggetto_ruolo_id, utility_id, arrotondamento_importi_dec, metodo_arrotondamento_importi)
    VALUES (v_c.emittente_soggetto_ruolo_id, v_c.utility_id, 2, 'HALF_UP')
    ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE
       SET arrotondamento_importi_dec = EXCLUDED.arrotondamento_importi_dec,
           metodo_arrotondamento_importi = EXCLUDED.metodo_arrotondamento_importi;
    SELECT l.lotto_id INTO v_l
      FROM vendite.commesse_attivita ca,
           dbops.fn_pgtap_crea_lotto('blocchi ' || p_k, 'DRAFT', v_ba, ca.tipo_doc_fiscale_id, p_del_cliente => true) l
     WHERE ca.id = v_c.attivita_id;
    SELECT a.fattura_id INTO v_fat
      FROM dbops.fn_pgtap_fattura_attivita('blocchi ' || p_k, ARRAY[v_c.attivita_id], v_l) a;
    INSERT INTO t_f VALUES (p_k, v_fat, v_l, v_c.attivita_id);
    PERFORM vendite.fn_snapshot_indirizzi_fattura(v_fat), vendite.fn_snapshot_intestazione_fattura(v_fat);
    PERFORM pg_temp.porta(p_k, 'EMESSA');
    PERFORM vendite.fn_ricalcola_fattura(v_fat);
    PERFORM vendite.fn_genera_scadenze_fattura(v_fat);
END $f$;

CREATE FUNCTION pg_temp.scrivi_numero(p_k text, p_numero bigint) RETURNS void
LANGUAGE sql AS $f$
    UPDATE vendite.fatture f SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = p_numero WHERE f.id = pg_temp.f(p_k)
$f$;

CREATE FUNCTION pg_temp.n(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$ SELECT f.numero::text FROM vendite.fatture f WHERE f.id = pg_temp.f(p_k) $f$;

CREATE FUNCTION pg_temp.motivi(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg((m ->> 'codice') || COALESCE(' ' || (m ->> 'valori'), ''), ' ; '), '-')
      FROM jsonb_array_elements(script.fn_check_fattura_correggibile(pg_temp.f(p_k))) m
$f$;

CREATE FUNCTION pg_temp.da_risolvere(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(d.numero || ' ' || d.motivo, ', '), '-')
      FROM vendite.fn_fatture_cliente_da_risolvere(pg_temp.f(p_k)) d
$f$;

CREATE FUNCTION pg_temp.apri(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format('SELECT vendite.fn_apri_correzione_fattura(%s, %L)', pg_temp.f(p_k), 'prova')
$f$;

CREATE FUNCTION pg_temp.numera(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format('SELECT * FROM vendite.fn_numera_fattura_opz_emessa(%s, false)', pg_temp.f(p_k))
$f$;

CREATE FUNCTION pg_temp.stampa(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format('SELECT * FROM dbops.fn_pgtap_crea_stampa(%L, %s, NULL, %s)', 'FATTURA', pg_temp.f(p_k),
                  (SELECT emittente_fiscale_id FROM t_mondo))
$f$;

-- Cio' che fa il backend fra «riprendi» e «chiudi».
CREATE FUNCTION pg_temp.rigenera(p_k text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE v_f bigint := pg_temp.f(p_k); v_af bigint; v_riga bigint;
BEGIN
    FOR v_af IN SELECT r.attivita_fatturabile_id FROM vendite.fn_correzione_riprendi_attivita(v_f) r LOOP
        INSERT INTO vendite.fatture_righe (fattura_id, articolo_id, descrizione, uom_id, qta, prezzo_unitario,
               iva_id, imponibile_riga, competenza_dal, competenza_al)
        SELECT v_f, af.articolo_id, 'Riga rigenerata', af.uom_id, af.quantita, af.prezzo_unitario,
               (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
               af.quantita * af.prezzo_unitario, af.competenza_dal, af.competenza_al
          FROM vendite.attivita_fatturabili af WHERE af.id = v_af
        RETURNING id INTO v_riga;
        UPDATE vendite.attivita_fatturabili af SET fattura_riga_id = v_riga WHERE af.id = v_af;
    END LOOP;
    PERFORM vendite.fn_snapshot_indirizzi_fattura(v_f), vendite.fn_snapshot_intestazione_fattura(v_f);
    PERFORM vendite.fn_fattura_proietta_stato(v_f, pg_temp.stato_id('EMESSA'));
    PERFORM vendite.fn_ricalcola_fattura(v_f);
    PERFORM vendite.fn_genera_scadenze_fattura(v_f);
    PERFORM * FROM vendite.fn_chiudi_correzione_fattura(v_f);
END $f$;

-- ============================================================
-- 1) Quale viene prima
-- ============================================================
SELECT is(
    (SELECT string_agg(vendite.fn_fattura_precede(DATE '2050-03-05', s1, n1, d2, s2, n2)::text, ' ' ORDER BY ord)
       FROM (VALUES (1, NULL::text, 100::bigint, DATE '2050-03-15', NULL::text, 120::bigint),
                    (2, NULL,       100,         DATE '2050-03-05', '',         101),
                    (3, NULL,       100,         DATE '2050-03-05', NULL,       99),
                    (4, 'A',        100,         DATE '2050-03-05', 'B',        101),
                    (5, 'A',        100,         DATE '2050-03-15', 'B',        1),
                    (6, NULL,       100,         DATE '2050-03-04', NULL,       120),
                    (7, NULL,       100,         DATE '2050-03-05', NULL,       100),
                    (8, NULL,       100,         DATE '2050-03-05', NULL,       NULL)) v(ord, s1, n1, d2, s2, n2)),
    'true true false false true false false false',
    '1) prima la data; nello stesso giorno il numero, solo nella stessa serie; nel dubbio no');

-- ============================================================
-- 2-4) Chi chiude una fattura numerata
-- ============================================================
SELECT pg_temp.vera('R100', 'R');
SELECT * FROM vendite.fn_numera_fattura_opz_emessa(pg_temp.f('R100'), false);
SELECT pg_temp.porta('R100', 'DEFINITIVA');
CREATE TEMP TABLE t_pdf AS SELECT * FROM dbops.fn_pgtap_crea_stampa('FATTURA', pg_temp.f('R100'), NULL,
                                                                    (SELECT emittente_fiscale_id FROM t_mondo));

SELECT pg_temp.vera('B102', 'B');
SELECT * FROM vendite.fn_numera_fattura_opz_emessa(pg_temp.f('B102'), false);
SELECT is(pg_temp.motivi('R100'), '-',
    '2) una successiva di un ALTRO cliente non blocca: la 100 si corregge');

SELECT pg_temp.vera('R120', 'R');
SELECT is(pg_temp.motivi('R100'), '-',
    '3) una successiva dello stesso cliente NON numerata non blocca');

SAVEPOINT numerata;
SELECT pg_temp.scrivi_numero('R120', 900120);
SELECT is(pg_temp.motivi('R100') || ' | ' || pg_temp.esito(pg_temp.apri('R100')),
    'E_CORREZIONE_ESISTE_SUCCESSIVA ["' || pg_temp.n('R100') || '", "900120"] | E_CORREZIONE_ESISTE_SUCCESSIVA',
    '4) ⭐ numerata, anche nello stesso giorno, la chiude: nella frase i due numeri');
ROLLBACK TO SAVEPOINT numerata;

-- ============================================================
-- 5-13) Con la correzione della 100 aperta
-- ============================================================
-- Un registro emette anche su piu' serie, e ogni serie ha la sua fila: l'apertura le
-- prende tutte quelle in cui il cliente ha una fattura, o chi numera la 120 sulla
-- serie ZZ non aspetterebbe nessuno.
SAVEPOINT serie;
UPDATE vendite.fatture SET serie = 'ZZ' WHERE id = pg_temp.f('R120');
CREATE FUNCTION pg_temp.fila(p_serie text) RETURNS boolean
LANGUAGE sql STABLE AS $f$
    SELECT EXISTS (SELECT 1 FROM pg_locks l
                     JOIN vendite.fatture f ON f.id = pg_temp.f('R120')
                    WHERE l.locktype = 'advisory' AND l.pid = pg_backend_pid() AND l.objsubid = 2
                      AND l.classid = (hashtext('registri_fatturazione_progressivi')::bigint & 4294967295)::oid
                      AND l.objid = (hashtext(f.registro_id::text || '|' || p_serie)::bigint & 4294967295)::oid)
$f$;
SELECT is(pg_temp.fila('ZZ')::text || ' ' || pg_temp.esito(pg_temp.apri('R100')) || ' ' || pg_temp.fila('ZZ')::text,
    'false ok true', '4b) ⭐ l''apertura prende anche la fila della serie su cui sta l''altra fattura del cliente');
ROLLBACK TO SAVEPOINT serie;

SELECT is(pg_temp.esito(pg_temp.apri('R100')), 'ok', '5) la 100 si apre');
-- La versione che legge una stampa cominciata ADESSO, a fattura svuotata.
CREATE TEMP TABLE t_aperta AS
SELECT documenti.fn_versione_sorgente(s.id, pg_temp.f('R100')) AS versione
  FROM config.sorgenti s WHERE s.codice_interno = 'FATTURA';

SELECT is(pg_temp.da_risolvere('R120') || ' | ' || pg_temp.da_risolvere('B102'), pg_temp.n('R100') || ' in correzione | -',
    '6) ferma le altre del suo cliente, non quelle di un altro');

SELECT is(pg_temp.esito(pg_temp.numera('R120')), 'E_FATTURA_CLIENTE_DA_RISOLVERE',
    '7) ⭐ la 120 non si numera: la 100 cambierebbe con una successiva gia'' emessa');

CREATE FUNCTION pg_temp.avviso(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT count(*) FILTER (WHERE NOT fl.disabilitato) || ' attivo, ' || count(*) FILTER (WHERE fl.disabilitato)
           || ' ritirati, bersaglio ' || COALESCE(string_agg(DISTINCT fl.meta -> 'bersagli' ->> 0, ''), '-')
      FROM vendite.fatture_log fl
     WHERE fl.fattura_id = pg_temp.f(p_k) AND fl.meta ->> 'error_code' = 'W_FATTURA_CLIENTE_DA_RISOLVERE'
$f$;
SELECT * FROM vendite.fn_snapshot_fattura_lotto((SELECT lotto_id FROM t_f WHERE k = 'R120'));
SELECT * FROM vendite.fn_snapshot_fattura_lotto((SELECT lotto_id FROM t_f WHERE k = 'R120'));
SELECT is(pg_temp.avviso('R120'),
    '1 attivo, 1 ritirati, bersaglio {"id": "' || pg_temp.f('R100') || '", "type": "FATTURA"}',
    '8) la bozza lo segnala, e un secondo giro riscrive l''avviso senza raddoppiarlo');

SELECT is(pg_temp.esito(pg_temp.stampa('R100')), 'E_CORREZIONE_GIA_APERTA',
    '9) in correzione non si salva nessuna stampa');

-- Il riporto: un'eccedenza vera dello stesso cliente, verso la 100 aperta. Il
-- savepoint lo toglie: un atto di riporto, anche in bozza, lega la fattura.
SAVEPOINT riporto;
CREATE TEMP TABLE t_ori AS
SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura('blocchi origine', 'DEFINITIVA', (SELECT ba FROM t_ba WHERE k = 'R'));
UPDATE vendite.fatture SET minimo = false, totale_a_pagare = 100 WHERE id = (SELECT fattura_id FROM t_ori);
DO $inc$ BEGIN PERFORM dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
    jsonb_build_object('fattura_id', (SELECT fattura_id FROM t_ori), 'billing_account_id', (SELECT ba FROM t_ba WHERE k = 'R'),
                       'data_effettiva', script.fn_data_operativa(), 'data_registrazione', script.fn_data_operativa(),
                       'importo', 200)); END $inc$;
CREATE TEMP TABLE t_atti AS
SELECT v.k, pagamenti.fn_crea_sistemazione((SELECT fattura_id FROM t_ori), 'RIPORTO', 10, pg_temp.f(v.k), 'prova') AS atto
  FROM (VALUES ('R100'), ('R120')) v(k);
SELECT is(
    (SELECT string_agg(k || '=' || pg_temp.esito(format('SELECT * FROM pagamenti.fn_conferma_sistemazione(%s)', atto)), ' ' ORDER BY k)
       FROM t_atti),
    'R100=E_CORREZIONE_GIA_APERTA R120=ok',
    '10) V-11: niente riporto sulla fattura in correzione; sulla bozza di un''altra si''');
ROLLBACK TO SAVEPOINT riporto;

-- Il salvataggio di una stampa della 100, copia di t_pdf, con la versione letta all'inizio.
CREATE FUNCTION pg_temp.salva(p_versione integer) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format($i$SELECT dbops.fn_pgtap_stampa_con_pdf($s$
        INSERT INTO documenti.documenti_generati (tipo_documento_output_id, template_documento_id, template_versione_id,
               sorgente_tipo_id, sorgente_id, progressivo_sorgente, titolo, nome_file, context_json, context_hash,
               template_hash, pdf_hash, emittente_fiscale_id %1$s)
        SELECT d.tipo_documento_output_id, d.template_documento_id, d.template_versione_id, d.sorgente_tipo_id,
               d.sorgente_id, 50, d.titolo, 'pgtap-versione.pdf', d.context_json, d.context_hash, d.template_hash,
               d.pdf_hash, d.emittente_fiscale_id %2$s
          FROM documenti.documenti_generati d WHERE d.id = %3$s $s$)$i$,
        CASE WHEN p_versione IS NOT NULL THEN ', versione_sorgente' ELSE '' END,
        COALESCE(', ' || p_versione, ''), (SELECT documento_generato_id FROM t_pdf))
$f$;
SELECT is(pg_temp.esito('SELECT pg_temp.rigenera(''R100'')'), 'ok', '11) la 100 si chiude');
SELECT is(pg_temp.esito(pg_temp.salva((SELECT versione FROM t_aperta))), 'E_DOCUMENTI_SORGENTE_CAMBIATA',
    '11b) ⭐ una stampa cominciata a correzione aperta e salvata dopo la chiusura si rifiuta: ha letto la fattura vuota');
SELECT is(pg_temp.da_risolvere('R120') || ' ' || pg_temp.esito(pg_temp.numera('R120')), '- ok',
    '12) ⭐ chiusa, il blocco cade da solo e la 120 prende il numero');
SELECT is(pg_temp.avviso('R120'),
    '0 attivo, 2 ritirati, bersaglio {"id": "' || pg_temp.f('R100') || '", "type": "FATTURA"}',
    '12b) col numero l''avviso si ritira: direbbe che non si puo'' numerare');
SELECT is(pg_temp.esito(pg_temp.apri('R100')), 'E_CORREZIONE_ESISTE_SUCCESSIVA',
    '13) e da adesso la 100 non si riapre');

-- ============================================================
-- 14-18) La scartata
-- ============================================================
SELECT pg_temp.porta('R100', 'INVIATA');
INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
SELECT pg_temp.f('R100'), 1, s.id FROM config.stati_sdi s WHERE s.codice_interno = 'SCARTATA';
SELECT is(pg_temp.motivi('R100'), '-',
    '14) ⭐ la scartata e'' la sola eccezione: si corregge anche con una successiva');

SELECT pg_temp.vera('R130', 'R');
SELECT is(pg_temp.da_risolvere('R130') || ' | ' || pg_temp.esito(pg_temp.numera('R130')),
    pg_temp.n('R100') || ' scartata dallo SDI | E_FATTURA_CLIENTE_DA_RISOLVERE',
    '15) finche'' lo scarto non e'' risolto la fattura nuova non si numera');

SELECT is(pg_temp.esito(pg_temp.apri('R100')) || ' ' || pg_temp.esito('SELECT pg_temp.rigenera(''R100'')'), 'ok ok',
    '16) la scartata si corregge e si chiude');
SELECT is(pg_temp.da_risolvere('R130') || ' ' || pg_temp.motivi('R100'), '- -',
    '17) chiusa: la nuova e'' libera, e lei si riapre ancora finche'' non e'' rispedita');
SELECT is(pg_temp.esito(pg_temp.numera('R130')), 'ok', '18) la 130 prende il numero');

-- ============================================================
-- 19-22) La stampa e la versione del documento
-- ============================================================
CREATE TEMP TABLE t_sorg AS
SELECT s.codice_interno AS k, s.id FROM config.sorgenti s WHERE s.codice_interno IN ('FATTURA', 'DDT');
SELECT is(
    documenti.fn_versione_sorgente((SELECT id FROM t_sorg WHERE k = 'FATTURA'), pg_temp.f('R100'))
        || '/' || documenti.fn_versione_sorgente((SELECT id FROM t_sorg WHERE k = 'FATTURA'), pg_temp.f('R120'))
        || '/' || documenti.fn_versione_sorgente((SELECT id FROM t_sorg WHERE k = 'DDT'), pg_temp.f('R100'))
        || '/' || documenti.fn_versione_sorgente((SELECT id FROM t_sorg WHERE k = 'FATTURA'), NULL),
    '4/0/0/0', '19) la versione: due correzioni, aperte e chiuse; mai corretta; un altro tipo di documento; nessun id');

SELECT is(
    (SELECT string_agg(COALESCE(v.v::text, '-') || '=' || pg_temp.esito(pg_temp.salva(v.v)), ' ' ORDER BY v.ord)
       FROM (VALUES (1, 0), (2, 1), (3, 2), (4, 3), (5, NULL), (6, 4)) v(ord, v)),
    '0=E_DOCUMENTI_SORGENTE_CAMBIATA 1=E_DOCUMENTI_SORGENTE_CAMBIATA 2=E_DOCUMENTI_SORGENTE_CAMBIATA '
        || '3=E_DOCUMENTI_SORGENTE_CAMBIATA -=E_DOCUMENTI_SORGENTE_CAMBIATA 4=ok',
    '20) ⭐ iniziata prima, durante o fra le due correzioni, o senza versione: rifiutata; quella giusta passa');

SELECT is(
    (SELECT (p.prosecdef AND p.prosrc ~ 'FOR KEY SHARE OF f')::text FROM pg_proc p
      WHERE p.oid = 'documenti.trgfn_documenti_generati_guard_versione_sorgente()'::regprocedure)
    || (SELECT string_agg(' ' || (p.prosrc ~ 'fn_blocca_sequenza_progressivo'
                                  AND strpos(p.prosrc, 'fn_blocca_sequenza_progressivo') < strpos(p.prosrc, l.lettura))::text,
                          '' ORDER BY p.proname)
          FROM (VALUES ('fn_apri_correzione_fattura', 'fn_check_fattura_correggibile(p_fattura_id)'),
                       ('fn_assign_numero_fattura', 'fn_fatture_cliente_da_risolvere(p_fattura_id)')) l(nome, lettura)
          JOIN pg_proc p ON p.proname = l.nome AND p.pronamespace = 'vendite'::regnamespace),
    'true true true',
    '21) la forma della gara: la stampa blocca la fattura; apertura e numerazione prendono la fila prima di leggere');

SELECT is(
    pg_temp.esito(format('UPDATE documenti.documenti_generati SET versione_sorgente = 9 WHERE id = %s',
                         (SELECT documento_generato_id FROM t_pdf))),
    'E_DOCUMENTI_GENERATO_SNAPSHOT_IMMUTABILE', '22) la versione di una stampa non cambia piu''');

-- ============================================================
-- 23-25) Il fondo va alla successiva
-- ============================================================
-- La sorgente di minimo, numerata 900200 dieci giorni fa. La figlia cambia per
-- data, serie e numero: la chiave e' la stessa, la fa il builder.
CREATE TEMP TABLE t_v AS
SELECT v.k, f.* FROM (VALUES ('S', true, 5.00), ('G', false, NULL)) v(k, minimo, totale)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura('blocchi ' || v.k, 'DRAFT', (SELECT ba FROM t_ba WHERE k = 'V'),
                                                p_minimo => v.minimo, p_totale_a_pagare => v.totale) f;
INSERT INTO t_f (k, fattura_id) SELECT k, fattura_id FROM t_v;
UPDATE vendite.fatture SET data = script.fn_data_operativa() - 10 WHERE id = pg_temp.f('S');
SELECT pg_temp.scrivi_numero('S', 900200);
SELECT vendite.fn_snapshot_indirizzi_fattura(pg_temp.f('S')), vendite.fn_snapshot_intestazione_fattura(pg_temp.f('S'));
SELECT dbops.fn_pgtap_porta_a_stato('vendite.fatture'::regclass, pg_temp.f('S'), 'DEFINITIVA');

CREATE FUNCTION pg_temp.tipo_fondo() RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT t.id FROM vendite.tipi_fondi_fattura t WHERE t.codice_interno = 'F_F_ADD_ACC' AND t.attivo $f$;

SELECT is(
    (SELECT vendite.fn_genera_fondi_fattura_source(g.billing_account_id, g.utility_id, g.tipo_doc_fiscale_id,
                g.emittente_soggetto_ruolo_id, g.valuta_id, pg_temp.tipo_fondo()) FROM t_v g WHERE g.k = 'G'),
    1, '23) fixture: il fondo della sorgente di minimo esiste');

-- Applica alla figlia con quella data, serie e numero, e disfa.
CREATE FUNCTION pg_temp.applica(p_giorni integer, p_serie text, p_numero bigint) RETURNS integer
LANGUAGE plpgsql AS $f$
DECLARE v_n integer;
BEGIN
    BEGIN
        UPDATE vendite.fatture
           SET data = script.fn_data_operativa() - 10 + p_giorni, serie = p_serie, numero = p_numero,
               anno = EXTRACT(YEAR FROM script.fn_data_operativa() - 10 + p_giorni)::smallint
         WHERE id = pg_temp.f('G');
        SELECT vendite.fn_applica_fondi_fattura(g.billing_account_id, g.utility_id, g.tipo_doc_fiscale_id,
                   g.emittente_soggetto_ruolo_id, g.valuta_id, g.fattura_id, pg_temp.tipo_fondo())
          INTO v_n FROM t_v g WHERE g.k = 'G';
        RAISE EXCEPTION 'disfa' USING ERRCODE = 'ZZ001';
    EXCEPTION WHEN SQLSTATE 'ZZ001' THEN
        RETURN v_n;
    END;
END $f$;
SELECT is(
    concat_ws(' ', pg_temp.applica(0, NULL, NULL), pg_temp.applica(5, NULL, 900201), pg_temp.applica(0, NULL, 900201)),
    '1 1 1', '24) il fondo si applica: figlia senza numero, di un giorno dopo, dello stesso giorno col numero piu'' alto');
SELECT is(
    concat_ws(' ', pg_temp.applica(-5, NULL, 900199), pg_temp.applica(0, NULL, 900199), pg_temp.applica(0, 'X', 900201))
        || ' ' || (SELECT s.stato FROM vendite.fatture_fondi_fattura_source s WHERE s.fattura_sorgente_id = pg_temp.f('S')),
    '0 0 0 DISPONIBILE',
    '25) ⭐ non si applica se la sorgente viene dopo, o se non si puo'' dire: resta disponibile');

SELECT is(
    (SELECT count(*)::int FROM config.codici_errore c
      WHERE c.codice IN ('E_CORREZIONE_ESISTE_SUCCESSIVA', 'E_FATTURA_CLIENTE_DA_RISOLVERE',
                         'E_DOCUMENTI_SORGENTE_CAMBIATA', 'W_FATTURA_CLIENTE_DA_RISOLVERE'))
    + (SELECT count(*)::int FROM config.messaggi_errore m
        WHERE m.lingua = 'it'
          AND m.codice IN ('E_CORREZIONE_ESISTE_SUCCESSIVA', 'E_FATTURA_CLIENTE_DA_RISOLVERE', 'E_DOCUMENTI_SORGENTE_CAMBIATA')),
    7, '26) i codici sono a catalogo, e i tre che si sollevano hanno la frase');

SELECT * FROM finish();
ROLLBACK;
