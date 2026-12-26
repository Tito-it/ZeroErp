-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la CORREZIONE di una fattura numerata, che tiene numero e data —
--       vendite.fn_apri_correzione_fattura, vendite.fn_correzione_riprendi_attivita,
--       vendite.fn_chiudi_correzione_fattura, e i lettori che la saltano
-- ChangeSet: 00_schema/vendite/20261226-21, 20_code/vendite/20261226-22 … -36,
--            20_code/anagrafiche/20261226-23, 20_code/script/20261226-26 e -27,
--            20_code/vendite/20261226-40, 90_end/20261226-37; l'azione correggi_fattura_numerata e i codici
--            E_CORREZIONE_* nei CSV
-- Brief: brief-db-be-correzione-fattura-numerata, §7 (V-1 … V-7)
--
-- Gira come l'applicazione (runner di default).
--
-- Il mondo si FABBRICA. Un lotto INVIATA con due fatture vere del motore:
--   F1  da un'attivita' di commessa, scartata dallo SDI (tentativo 1), con un
--       movimento di plafond, un PDF e una nota di testata: e' quella che si corregge
--   F2  consegnata: la sua compagna di lotto, che non si deve muovere
--
-- La rigenerazione delle righe e' del backend: qui la fa pg_temp.rigenera, coi
--   building block del database e sulle sole attivita' che il verbo rende.
--
-- ⚠️ Non provati qui, e dichiarati: la spezzatura di una riga a plafond
--   insufficiente (e' del backend); la gara fra due sessioni; la traccia
--   immutabile col comportamento, perche' l'applicazione non la scrive (test 3 la
--   legge dal catalogo).
-- ⚠️ Da proprietario (scripts/prova_changeset.py) il 38 e il 39 sono rossi per
--   costruzione: la RLS non si applica e la porta si apre, ed e' il disegno.
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, prima del mondo: con un contesto aperto il builder del mondo
-- riusa l'azienda di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP correzione');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(39);

-- L'esito di un'istruzione nell'unita' di lavoro di un verbo: i controlli
-- differiti scattano alla fine, come al COMMIT.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    SET CONSTRAINTS ALL IMMEDIATE;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- ============================================================
-- La fixture
-- ============================================================
CREATE TEMP TABLE t_comm AS
SELECT c.*
  FROM dbops.fn_pgtap_crea_commessa('correzione', 'PRONTA_FATTURAZIONE',
                                    (SELECT billing_account_id FROM t_mondo),
                                    p_con_sorgente_root => true) c;

-- La configurazione che il ricalcolo dei totali pretende.
INSERT INTO anagrafiche.emittenti_fiscali_utilities
    (emittente_soggetto_ruolo_id, utility_id, arrotondamento_importi_dec, metodo_arrotondamento_importi)
SELECT c.emittente_soggetto_ruolo_id, c.utility_id, 2, 'HALF_UP' FROM t_comm c
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE
   SET arrotondamento_importi_dec    = EXCLUDED.arrotondamento_importi_dec,
       metodo_arrotondamento_importi = EXCLUDED.metodo_arrotondamento_importi;

CREATE TEMP TABLE t_lotto AS
SELECT l.lotto_id, l.lock_batch_id
  FROM t_comm c
  JOIN vendite.commesse_attivita ca ON ca.id = c.attivita_id,
       dbops.fn_pgtap_crea_lotto('correzione', 'DRAFT', c.billing_account_id,
                                 ca.tipo_doc_fiscale_id, p_del_cliente => true) l;

CREATE TEMP TABLE t_att AS
SELECT * FROM dbops.fn_pgtap_fattura_attivita('correzione',
         ARRAY[(SELECT attivita_id FROM t_comm)], (SELECT lotto_id FROM t_lotto));

CREATE TEMP TABLE t_f (k text PRIMARY KEY, fattura_id bigint);
INSERT INTO t_f SELECT 'F1', fattura_id FROM t_att;
INSERT INTO t_f
SELECT 'F2', f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('correzione F2', 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;
INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT (SELECT lotto_id FROM t_lotto), f.id, f.stato_doc_fiscale_id
  FROM vendite.fatture f WHERE f.id = (SELECT fattura_id FROM t_f WHERE k = 'F2');

CREATE FUNCTION pg_temp.f(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT fattura_id FROM t_f WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.stato_id(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice $f$;

CREATE FUNCTION pg_temp.sdi_id(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = p_codice $f$;

CREATE FUNCTION pg_temp.porta_lotto(p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_lotto bigint := (SELECT lotto_id FROM t_lotto);
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    PERFORM vendite.fn_lotto_proietta_stato_step(v_lotto, pg_temp.stato_id(p_codice));
    PERFORM vendite.fn_sync_lotto_fatture_stato(v_lotto, pg_temp.stato_id(p_codice));
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

SELECT vendite.fn_snapshot_indirizzi_fattura(fattura_id), vendite.fn_snapshot_intestazione_fattura(fattura_id) FROM t_f;

INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo, posizione, testo, in_stampa, id_stile)
SELECT 'FATTURA', pg_temp.f('F1'), 'DOCUMENTO', 'HEADER', 'Nota scritta a mano', true, s.id
  FROM config.note_stili s ORDER BY s.id LIMIT 1;

SELECT pg_temp.porta_lotto('EMESSA');

-- F1 si calcola e si numera col motore vero.
SELECT vendite.fn_ricalcola_fattura(pg_temp.f('F1'));
SELECT vendite.fn_genera_scadenze_fattura(pg_temp.f('F1'));

CREATE TEMP TABLE t_titolo AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_titoli_iva
      (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
       ambito, valido_dal, valido_al, protocollo, plafond)
  SELECT (SELECT cliente_soggetto_id FROM t_mondo),
         (SELECT emittente_fiscale_id FROM t_mondo),
         (SELECT t.id FROM config.tipi_titolo_iva t WHERE t.codice_interno = 'INTENTO'),
         (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
         'TUTTO', DATE '2050-01-01', DATE '2050-12-31', 'PGTAP-CORR-2050', 1000.00
  RETURNING id)
SELECT id FROM ins;

INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
    (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
SELECT (SELECT id FROM t_titolo), 'FATTURA', 5.00, DATE '2050-06-15', fattura_id, fattura_riga_id
  FROM t_att;

SELECT * FROM vendite.fn_numera_fattura_opz_emessa(pg_temp.f('F1'), false);

-- F2: il numero dal motore, senza contenuto.
DO $num$
DECLARE v_numero bigint;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA') INTO v_numero
      FROM vendite.fatture f WHERE f.id = pg_temp.f('F2');
    UPDATE vendite.fatture f SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = pg_temp.f('F2');
END $num$;

SELECT pg_temp.porta_lotto('DEFINITIVA');

CREATE TEMP TABLE t_pdf AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', pg_temp.f('F1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;

SELECT pg_temp.porta_lotto('INVIATA');

INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
VALUES (pg_temp.f('F1'), 1, pg_temp.sdi_id('SCARTATA')),
       (pg_temp.f('F2'), 1, pg_temp.sdi_id('CONSEGNATA'));

CREATE TEMP TABLE t_prima AS
SELECT f.numero, f.data, f.registro_id, f.totale_a_pagare
  FROM vendite.fatture f WHERE f.id = pg_temp.f('F1');

CREATE FUNCTION pg_temp.classe(p_attivita bigint, p_lotto bigint DEFAULT NULL) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT vendite.fn_classe_emittibilita_per_giro(e.classe_emittibilita::text, e.trattenuta_da_lotti, p_lotto)
      FROM vendite.vw_commesse_attivita_emittibilita e
     WHERE e.commessa_attivita_id = p_attivita
$f$;

CREATE FUNCTION pg_temp.apri(p_k text, p_motivo text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format('SELECT vendite.fn_apri_correzione_fattura(%s, %L)', pg_temp.f(p_k), p_motivo)
$f$;

CREATE FUNCTION pg_temp.sdi(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(t.tentativo_num || '=' || s.codice_interno, ' ' ORDER BY t.tentativo_num)
      FROM vendite.fatture_sdi t JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = pg_temp.f(p_k)
$f$;

-- Cio' che fa il backend fra «riprendi» e «chiudi»: una riga per attivita',
-- l'aggancio, lo snapshot, EMESSA, il ricalcolo, le rate. p_ricalcola = false
-- salta i conti; p_salta e' un'attivita' di commessa che resta senza riga.
CREATE FUNCTION pg_temp.rigenera(p_ricalcola boolean DEFAULT true, p_salta bigint DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_f    bigint := pg_temp.f('F1');
    v_af   bigint;
    v_riga bigint;
BEGIN
    FOR v_af IN SELECT r.attivita_fatturabile_id FROM vendite.fn_correzione_riprendi_attivita(v_f) r LOOP
        CONTINUE WHEN EXISTS (SELECT 1 FROM vendite.attivita_fatturabili af
                               WHERE af.id = v_af AND af.commessa_attivita_id = p_salta);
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
    IF p_ricalcola THEN
        PERFORM vendite.fn_ricalcola_fattura(v_f);
        PERFORM vendite.fn_genera_scadenze_fattura(v_f);
    END IF;
    PERFORM * FROM vendite.fn_chiudi_correzione_fattura(v_f);
END $f$;

-- ============================================================
-- 1-3) La fixture e la struttura
-- ============================================================
SELECT is(
    (SELECT s.codice_interno || ' numerata=' || (f.numero IS NOT NULL) || ' righe='
            || (SELECT count(*) FROM vendite.fatture_righe r WHERE r.fattura_id = f.id)
            || ' rate>0=' || EXISTS (SELECT 1 FROM vendite.fatture_scadenze x WHERE x.fattura_id = f.id)
            || ' sdi=' || pg_temp.sdi('F1')
       FROM vendite.fatture f JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
      WHERE f.id = pg_temp.f('F1')),
    'INVIATA numerata=true righe=1 rate>0=true sdi=1=SCARTATA',
    '1) fixture: una fattura vera, numerata, in un lotto INVIATA, scartata dallo SDI');

SELECT is(
    (SELECT string_agg(p.proname || '=' || p.prosecdef || '/' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                       ' ' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'vendite'::regnamespace
        AND p.proname IN ('fn_apri_correzione_fattura', 'fn_chiudi_correzione_fattura', 'fn_correzione_riprendi_attivita'))
    || (SELECT string_agg(' ' || t || '=' || has_table_privilege('zeroerp_app', t, 'SELECT') || '/'
                          || has_table_privilege('zeroerp_app', t, 'INSERT, UPDATE, DELETE'), '' ORDER BY t)
          FROM unnest(ARRAY['vendite.correzioni_fatture', 'vendite.correzioni_fatture_attivita']) t),
    'fn_apri_correzione_fattura=true/true fn_chiudi_correzione_fattura=true/true fn_correzione_riprendi_attivita=true/true'
        || ' vendite.correzioni_fatture=true/false vendite.correzioni_fatture_attivita=true/false',
    '2) postura: tre verbi DEFINER eseguibili dall''app; la traccia in sola lettura');

SELECT is(
    (SELECT count(*)::int FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.correzioni_fatture'::regclass
        AND t.tgfoid = 'script.trgfn_prevent_modification_generic'::regproc),
    2,
    '3) la traccia: la modifica (salvo la chiusura) e la cancellazione le ferma il building block');

-- ============================================================
-- 4-8) I rifiuti dell'apertura
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.apri('F1', 'prova')), 'E_PERMESSO_NEGATO',
    '4) senza l''azione correggi_fattura_numerata: E_PERMESSO_NEGATO');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'correggi_fattura_numerata');

SELECT is(pg_temp.esito(pg_temp.apri('F1', '  ')), 'E_CORREZIONE_MOTIVO_OBBLIGATORIO',
    '5) un motivo di soli spazi: E_CORREZIONE_MOTIVO_OBBLIGATORIO');

SELECT is(pg_temp.esito(pg_temp.apri('F2', 'prova')), 'E_CORREZIONE_FATTURA_INVIATA_SDI',
    '6) la fattura consegnata non si corregge: E_CORREZIONE_FATTURA_INVIATA_SDI');

-- L'altra azienda, col permesso: la fattura «non c'e'».
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_altro), 'correggi_fattura_numerata');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;
SELECT is(pg_temp.esito(pg_temp.apri('F1', 'prova')), 'E_FATTURA_NON_TROVATA',
    '7) da un''altra azienda, col permesso: E_FATTURA_NON_TROVATA');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

-- V-3: un incasso ferma. La riga la scrive la fixture dei pagamenti, e il
-- savepoint la toglie.
SAVEPOINT incasso;
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',
           jsonb_build_object('fattura_id', pg_temp.f('F1'),
                              'billing_account_id', (SELECT billing_account_id FROM t_mondo),
                              'data_effettiva', script.fn_data_operativa(),
                              'data_registrazione', script.fn_data_operativa(),
                              'importo', 1)) IS NOT NULL AS scritto;
SELECT is(
    (SELECT string_agg(m ->> 'codice' || '/' || (m -> 'legami' -> 0 ->> 'tipo') || '/' || (m ->> 'reason_key'), ' ')
       FROM jsonb_array_elements(script.fn_check_fattura_correggibile(pg_temp.f('F1'))) m),
    'E_FATTURE_LEGAMI_FERMANO/INCASSO/vendite.fatture.correzione_reason.legami_fermano',
    '8) V-3: un incasso ferma, col suo legame');
ROLLBACK TO SAVEPOINT incasso;

-- ============================================================
-- 9-15) L'apertura
-- ============================================================
SELECT is(pg_temp.esito(pg_temp.apri('F1', ' prezzo sbagliato ')), 'ok', '9) la correzione si apre');

SELECT is(
    (SELECT s.codice_interno || ' stesso_numero=' || (f.numero = p.numero AND f.data = p.data AND f.registro_id = p.registro_id)
            || ' righe=' || (SELECT count(*) FROM vendite.fatture_righe r WHERE r.fattura_id = f.id)
            || ' iva=' || (SELECT count(*) FROM vendite.fatture_riepiloghi_iva r WHERE r.fattura_id = f.id)
            || ' rate=' || (SELECT count(*) FROM vendite.fatture_scadenze r WHERE r.fattura_id = f.id)
            || ' totale=' || COALESCE(f.totale_a_pagare::text, '-')
            || ' nel_lotto=' || EXISTS (SELECT 1 FROM vendite.fatturazione_lotti_fatture lf WHERE lf.fattura_id = f.id)
       FROM vendite.fatture f JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id, t_prima p
      WHERE f.id = pg_temp.f('F1')),
    'DRAFT stesso_numero=true righe=0 iva=0 rate=0 totale=- nel_lotto=true',
    '10) la fattura e'' vuota, in bozza, nel suo lotto, col suo numero e la sua data');

SELECT is(
    (SELECT c.motivo || ' numero=' || (c.numero = p.numero) || ' righe=' || jsonb_array_length(c.contenuto_prima -> 'righe')
            || ' rate>0=' || (jsonb_array_length(c.contenuto_prima -> 'scadenze') > 0)
            || ' totale=' || ((c.contenuto_prima -> 'testata' ->> 'totale_a_pagare')::numeric = p.totale_a_pagare)
            || ' plafond=' || jsonb_array_length(c.plafond_movimenti)
            || ' riservate=' || (SELECT count(*) FROM vendite.correzioni_fatture_attivita a WHERE a.correzione_id = c.id)
       FROM vendite.correzioni_fatture c, t_prima p WHERE c.fattura_id = pg_temp.f('F1')),
    'prezzo sbagliato numero=true righe=1 rate>0=true totale=true plafond=1 riservate=1',
    '11) la traccia: motivo, contenuto di prima, movimenti di plafond, attivita'' riservate');

SELECT is(
    (SELECT count(*)::int FROM anagrafiche.soggetti_titoli_iva_movimenti m WHERE m.fattura_id = pg_temp.f('F1')),
    0, '12) S-7: i movimenti di plafond della fattura sono cancellati');

SELECT is(
    (SELECT count(*)::text || '/' || bool_and(e.detail ? 'correzione_id')
       FROM documenti.documenti_generati_eventi e
      WHERE e.documento_generato_id = (SELECT documento_generato_id FROM t_pdf) AND e.evento_tipo = 'SUPERATO'),
    '1/true', '13) il PDF resta, segnato superato dalla correzione');

SELECT is(
    pg_temp.sdi('F1') || ' note=' || (SELECT count(*) FROM vendite.note n
                                       WHERE n.target_tipo = 'FATTURA' AND n.target_id = pg_temp.f('F1')),
    '1=SCARTATA note=1',
    '14) il tentativo scartato e la nota di testata restano');

SELECT is(pg_temp.esito(pg_temp.apri('F1', 'ancora')), 'E_CORREZIONE_GIA_APERTA',
    '15) una seconda apertura: E_CORREZIONE_GIA_APERTA');

-- ============================================================
-- 16-21) Mentre e' aperta
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM vendite.vw_lotti_fatture_incoerenti i WHERE i.lotto_id = (SELECT lotto_id FROM t_lotto)),
    0, '16) V-1: la fattura in correzione non e'' incoerente col suo lotto');

SELECT is(
    pg_temp.classe((SELECT attivita_id FROM t_comm))
        || ' ' || pg_temp.classe((SELECT attivita_id FROM t_comm), -1)
        || ' ' || pg_temp.classe((SELECT attivita_id FROM t_comm), (SELECT lotto_id FROM t_lotto)),
    'TRATTENUTA TRATTENUTA PRONTA',
    '17) ⭐ V-2: l''attivita'' e'' trattenuta per tutti, e pronta per il lotto della fattura');

SELECT is(
    (SELECT string_agg(m ->> 'codice', ' ')
       FROM jsonb_array_elements(script.fn_check_fatture_recuperabili(ARRAY[pg_temp.f('F1')])) m
      WHERE m ->> 'codice' LIKE '%CORREZIONE%'),
    'E_RECUPERO_CORREZIONE_APERTA', '18) il recupero dei numeri si ferma');

SELECT is(
    (SELECT count(*)::int FROM vendite.fn_prepare_sdi_payload((SELECT lotto_id FROM t_lotto), 'DA_INVIARE', true)),
    0, '19) ⭐ il tentativo forzato non si apre sulla fattura in correzione ne'' sulla consegnata');

SELECT is(
    vendite.fn_accoda_stampe_lotto((SELECT lotto_id FROM t_lotto)), 1,
    '20) si accoda la stampa della sola compagna di lotto');

SELECT is(
    pg_temp.esito(format('SELECT vendite.fn_sync_lotto_fatture_stato(%s, %s)',
                         (SELECT lotto_id FROM t_lotto), pg_temp.stato_id('INVIATA'))),
    'ok', '21) V-6: l''allineamento del lotto salta la fattura in correzione e non si ferma');

-- ============================================================
-- 22-29) La sorgente si corregge, e si chiude
-- ============================================================
SELECT is(
    pg_temp.esito(format('SELECT * FROM vendite.fn_chiudi_correzione_fattura(%s)', pg_temp.f('F1'))),
    'E_VENDITE_CHIAMATA_NON_VALIDA', '22) non si chiude una fattura non rigenerata');

SELECT is(
    pg_temp.esito(format('UPDATE vendite.commesse_attivita SET quantita = 3 WHERE id = %s', (SELECT attivita_id FROM t_comm))),
    'ok', '23) la quantita'' dell''attivita'' ora si corregge');

-- V-5: una riga che mancava, dallo stesso documento; e una dello stesso
-- documento ma di una competenza successiva, che non e' di questa fattura.
CREATE TEMP TABLE t_doc AS
SELECT ca.commessa_id, ca.sorgente_id, ca.competenza_dal
  FROM vendite.commesse_attivita ca WHERE ca.id = (SELECT attivita_id FROM t_comm);

CREATE TEMP TABLE t_nuove AS
SELECT v.k, a.attivita_id
  FROM t_doc d
 CROSS JOIN (VALUES ('N1', 0), ('N2', 1)) v(k, mesi)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_commessa_attivita(
        d.commessa_id, 7, p_sorgente_codice => 'ATTIVITA_CONSUMI', p_sorgente_chiave => d.sorgente_id::text,
        p_competenza_dal => (script.fn_mese_di(d.competenza_dal) + make_interval(months => v.mesi))::date,
        p_competenza_al  => (script.fn_mese_di(d.competenza_dal) + make_interval(months => v.mesi + 1) - interval '1 day')::date,
        p_chiave_etichetta => v.k) a;

SELECT is(
    (SELECT string_agg(k || '=' || pg_temp.classe(attivita_id), ' ' ORDER BY k) FROM t_nuove),
    'N1=TRATTENUTA N2=PRONTA',
    '24) V-5: trattenuta anche la riga nuova dello stesso documento entro la competenza, non quella oltre');

SELECT is(pg_temp.esito('SELECT pg_temp.rigenera(false)'), 'E_CORREZIONE_DOCUMENTO_INCOERENTE',
    '25) ⛔ rigenerata senza ricalcolo: le condizioni della numerazione valgono anche qui');

SELECT is(pg_temp.esito('SELECT pg_temp.rigenera()'), 'ok', '26) ⭐ rigenerata per intero: la correzione si chiude');

SELECT is(
    (SELECT s.codice_interno || ' stesso_numero=' || (f.numero = p.numero AND f.data = p.data AND f.registro_id = p.registro_id)
            || ' righe=' || (SELECT count(*) || '/' || sum(r.qta)::int FROM vendite.fatture_righe r WHERE r.fattura_id = f.id)
            || ' totale_nuovo=' || (f.totale_a_pagare > p.totale_a_pagare)
       FROM vendite.fatture f JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id, t_prima p
      WHERE f.id = pg_temp.f('F1')),
    'INVIATA stesso_numero=true righe=2/4 totale_nuovo=true',
    '27) stesso numero e stessa data, contenuto nuovo con la riga aggiunta, allo stato del lotto');

SELECT is(pg_temp.sdi('F1') || ' | ' || pg_temp.sdi('F2'), '1=SCARTATA 2=DA_INVIARE | 1=CONSEGNATA',
    '28) un tentativo SDI nuovo per lei sola');

SELECT is(
    (SELECT (c.chiusa_il IS NOT NULL) || '/' || (c.chiusa_da_auth_user_id = (SELECT auth_user_id FROM t_mondo))
       FROM vendite.correzioni_fatture c WHERE c.fattura_id = pg_temp.f('F1'))
    || ' ' || (SELECT string_agg(k || '=' || pg_temp.classe(attivita_id), ' ' ORDER BY k) FROM t_nuove),
    'true/true N1=EMESSA N2=PRONTA',
    '29) la correzione e'' chiusa, e la riga oltre la competenza e'' rimasta libera');

-- ============================================================
-- 30-34) Una seconda correzione, e la testata che cambierebbe
-- ============================================================
-- ⚠️ In due istruzioni: una funzione STABLE legge lo stato di prima di quella
-- in cui sta.
CREATE TEMP TABLE t_seconda AS SELECT pg_temp.esito(pg_temp.apri('F1', 'seconda')) AS esito;
SELECT is((SELECT esito FROM t_seconda) || ' ' || pg_temp.sdi('F1'), 'ok 1=SCARTATA',
    '30) si riapre: il tentativo ancora da inviare e'' cancellato, quello scartato resta');

SAVEPOINT testata;
UPDATE vendite.commesse_attivita ca
   SET valuta_id = (SELECT v.id FROM config.valute v
                     WHERE v.id IS DISTINCT FROM (SELECT f.valuta_id FROM vendite.fatture f
                                                 WHERE f.id = pg_temp.f('F1'))
                     ORDER BY v.id LIMIT 1)
 WHERE ca.id = (SELECT attivita_id FROM t_comm);
SELECT is(pg_temp.esito('SELECT pg_temp.rigenera()'), 'E_CORREZIONE_TESTATA_DIVERSA',
    '31) ⛔ S-7: un''attivita'' che porterebbe a un''altra testata ferma la chiusura');
ROLLBACK TO SAVEPOINT testata;

SAVEPOINT non_pronta;
UPDATE vendite.commesse_attivita SET stato_approvazione = 'BOZZA' WHERE id = (SELECT attivita_id FROM t_comm);
SELECT is(pg_temp.esito('SELECT pg_temp.rigenera()'), 'E_CORREZIONE_ATTIVITA_NON_PRONTE',
    '32) un''attivita'' riservata e non approvata ferma: non sparisce in silenzio');
ROLLBACK TO SAVEPOINT non_pronta;

-- Posticipata a domani: e' una scelta dell'operatore. Resta fuori, e non ferma.
SAVEPOINT posticipata;
UPDATE vendite.commesse_attivita SET posticipa_al = script.fn_data_operativa() + 1
 WHERE id = (SELECT attivita_id FROM t_comm);
CREATE TEMP TABLE t_posticipata AS SELECT pg_temp.esito('SELECT pg_temp.rigenera()') AS esito;
SELECT is(
    (SELECT esito FROM t_posticipata) || ' righe=' || (SELECT count(*) FROM vendite.fatture_righe r WHERE r.fattura_id = pg_temp.f('F1'))
        || ' ' || pg_temp.classe((SELECT attivita_id FROM t_comm)),
    'ok righe=1 PRONTA',
    '33) un''attivita'' ancora posticipata resta fuori, non ferma, e torna libera');
ROLLBACK TO SAVEPOINT posticipata;

SELECT is(
    (SELECT count(*)::int FROM config.codici_errore c
       JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice LIKE 'E\_CORREZIONE\_%' OR c.codice = 'E_RECUPERO_CORREZIONE_APERTA'),
    13, '34) i tredici codici sono a catalogo, con la loro frase');

-- ============================================================
-- 35-39) Con la seconda correzione ancora aperta
-- ============================================================
SAVEPOINT chiusura_giornaliera;
UPDATE vendite.fatturazione_lotti SET tipo_lotto = 'GIORNALIERO'
 WHERE id = (SELECT lotto_id FROM t_lotto) AND tipo_lotto <> 'GIORNALIERO';
SELECT is(
    pg_temp.esito(format('SELECT * FROM vendite.fn_close_giornaliero_lotto(%s, %s)',
                         (SELECT lotto_id FROM t_lotto), pg_temp.stato_id('INVIATA'))),
    'ok', '35) V-6: anche la chiusura del lotto giornaliero salta la fattura in correzione');
ROLLBACK TO SAVEPOINT chiusura_giornaliera;

-- Un'attivita' non approvata non e' mai TRATTENUTA: chi emette anche il non
-- approvato la prende, e la riserva da sola non basta.
SAVEPOINT emessa_altrove;
UPDATE vendite.commesse_attivita SET stato_approvazione = 'BOZZA' WHERE id = (SELECT attivita_id FROM t_comm);
SELECT * FROM vendite.fn_emit_attivita_fatturabili_da_commessa((SELECT commessa_id FROM t_doc), false);
SELECT is(
    (SELECT ca.stato_emissione FROM vendite.commesse_attivita ca WHERE ca.id = (SELECT attivita_id FROM t_comm))
        || ' ' || pg_temp.esito('SELECT pg_temp.rigenera()'),
    'EMESSA E_CORREZIONE_ATTIVITA_NON_PRONTE',
    '36) ⛔ una riservata gia'' emessa da un''altra strada ferma: non sparisce in silenzio');
ROLLBACK TO SAVEPOINT emessa_altrove;

-- Una riga nuova (V-5) presa da «riprendi» e lasciata senza riga di fattura.
SAVEPOINT senza_riga;
CREATE TEMP TABLE t_n3 AS
SELECT a.attivita_id
  FROM t_doc d
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_commessa_attivita(
        d.commessa_id, 9, p_sorgente_codice => 'ATTIVITA_CONSUMI', p_sorgente_chiave => d.sorgente_id::text,
        p_competenza_dal => script.fn_mese_di(d.competenza_dal),
        p_competenza_al  => (script.fn_mese_di(d.competenza_dal) + interval '1 month' - interval '1 day')::date,
        p_chiave_etichetta => 'N3') a;
SELECT is(
    pg_temp.esito(format('SELECT pg_temp.rigenera(true, %s)', (SELECT attivita_id FROM t_n3))),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '37) ⛔ un''attivita'' nuova ripresa e rimasta senza riga ferma la chiusura: sarebbe emessa e mai fatturata');
ROLLBACK TO SAVEPOINT senza_riga;

-- Il perimetro della traccia: la sua azienda, un'altra, nessuna veste.
CREATE FUNCTION pg_temp.visti() RETURNS text
LANGUAGE sql AS $f$
    SELECT (SELECT count(*) FROM vendite.correzioni_fatture c WHERE c.fattura_id = pg_temp.f('F1'))
        || '/' || (SELECT count(*) > 0 FROM vendite.correzioni_fatture_attivita a
                    WHERE a.commessa_attivita_id = (SELECT attivita_id FROM t_comm))
$f$;
CREATE TEMP TABLE t_visti (chi text, visti text);
INSERT INTO t_visti SELECT '1 sua', pg_temp.visti();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;
INSERT INTO t_visti SELECT '2 altra', pg_temp.visti();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;
SELECT set_config('app.ruolo_applicativo', '', true);
INSERT INTO t_visti SELECT '3 senza veste', pg_temp.visti();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;
SELECT is(
    (SELECT string_agg(chi || '=' || visti, ' ' ORDER BY chi) FROM t_visti),
    '1 sua=2/true 2 altra=0/false 3 senza veste=0/false',
    '38) RLS: la traccia e la riserva le vede la sua azienda, non un''altra, ne'' chi non ha veste');

SELECT set_config('zeroerp.correzione_fattura', 'on', true);
SELECT is(
    vendite.fn_porta_correzione_fattura_aperta('anagrafiche.soggetti_titoli_iva_movimenti'::regclass), false,
    '39) la porta del plafond resta chiusa per l''applicazione, anche se accende la GUC da se''');
SELECT set_config('zeroerp.correzione_fattura', '', true);

SELECT * FROM finish();
ROLLBACK;
