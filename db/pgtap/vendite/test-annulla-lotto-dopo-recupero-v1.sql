-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: le porte del RESET dopo un recupero dei numeri — annulla il lotto,
--       riporta in lavorazione, togli la fattura, escludi il documento dal giro
--       (che compone la terza). La fattura che ha solo stampe
--       superate si svuota e resta; le altre si cancellano; ogni altro legame
--       continua a fermare.
-- ChangeSet: 20_code/vendite/20261224-65 (quali si conservano), -66 (lo sgancio),
--            -78 e -79 (ritorno in bozza e pulizia), 20_code/script/20261224-67 … -70
--            (le check), 20_code/vendite/20261224-72, -81, -82 (i tre verbi),
--            90_end/20261224-77 (le primitive riservate),
--            20_code/vendite/20261226-78 (il conto delle uscite vuote in «escludi»),
--            20_code/vendite/20261227-19 (il segno nella lista delle fatture)
-- Brief: brief-db-fattura-numerata-non-inviata, §13.8 (Tid, 2026-12-25);
--        brief-db-be-residui-fattura-numerata, §1 e §2.1
--
-- Gira come l'applicazione (runner di default).
--
-- Il mondo si FABBRICA: un'azienda col suo operatore e un cliente, sei lotti
--   portati a DEFINITIVA come li porta il giro e numerati dal motore su un
--   registro solo, poi liberati tutti da UN recupero:
--     LA  FA1 stampata, FA2 e FA3 no        si annulla
--     LB  FB1 stampata, poi con una stampa NUOVA non superata      resta fermo
--     LC  FC1 stampata, poi con un consumo di plafond              resta fermo
--     LD  FD1 stampata, FD2 no              si riporta in lavorazione, da EMESSA
--     LE  FE1 stampata, FE2 no              si toglie FE1
--     LF  FF1 stampata, FF2 no              si esclude un documento
--   La rigenerazione riempie le fatture (non FB1). In LA la riga di FA2 rettifica
--   quella di FA1 (la nota di credito nello stesso lotto), e FA3 e' andata avanti
--   da sola a EMESSA, marcata critica. In LF il documento «rotto» ha una riga in
--   FF1 e una in FF2; un secondo documento ha la sua in FF1, e viene trascinato.
--
-- Elenco test (plan 27):
--    1) fixture: dopo il recupero i sei lotti e le loro fatture
--    2) struttura: la domanda e' dell'app, le tre primitive del proprietario
--    3) quali fatture si conservano, lotto per lotto
--    4) l'annullo e il ritorno in bozza: liberi dove il fermo era il PDF superato
--    5) ⛔ «togli la fattura»: FE1 e' libera; FA1 no, la nota di credito del lotto
--       sta fuori dal gruppo di una fattura sola
--    6) ⛔ una stampa NON superata ferma: E_FATTURE_LEGAMI_FERMANO
--    7) ⛔ un secondo legame che ferma: E_FATTURE_PLAFOND_CONSUMATO
--    8) i due lotti fermi non sono cambiati
--    9) ⭐ LA si annulla: due fatture cancellate, tre righe
--   10) il lotto annullato e' chiuso e vuoto
--   11) FA1 resta: bozza, senza numero, vuota, senza importi, fuori dal lotto
--   12) FA1 tiene il suo PDF, superato
--   13) FA2 e FA3 non ci sono piu'
--   14) il giornale del lotto: LOTTO_TESTATE_SGANCIATE con la sola FA1
--   15) ⭐ LD torna in lavorazione: una fattura cancellata, due righe
--   16) FD1 resta NEL lotto, vuota, col ponte come alla nascita
--   17) il giornale dice quante svuotate, e niente e' uscito dal lotto
--   18) ⭐ FE1 si toglie: nessuna cancellata, esce vuota; FE2 non e' toccata
--   19) il giornale di LE: LOTTO_TESTATE_SGANCIATE con la sola FE1
--   20) la rigenerazione ritrova FD1, e il lotto riparte
--   21) ⭐ il documento esce: una bozza cancellata, una conservata, un trascinato
--   22) FF1 esce vuota da LF col suo PDF, FF2 non c'e' piu'
--   23) gli esiti: il documento ESCLUSO, il trascinato PENDING; nel giornale FF1
--   24) i verbi escono a porte chiuse
--   25) ⭐ la lista delle fatture segna FA1, FE1 e FF1 «uscite dal lotto»; non FB1,
--       vuota e recuperata ma ancora nel suo lotto
--   26) con una riga non e' piu' uscita dal lotto
--   27) con un numero nemmeno
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP annullo dopo recupero');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(27);

-- L'esito di un'istruzione nell'unita' di lavoro del verbo: i controlli
-- differiti scattano alla fine della chiamata, come al COMMIT. 'ok', il codice
-- di dominio, oppure SQLSTATE e messaggio.
CREATE FUNCTION pg_temp.esito_del_verbo(p_sql text) RETURNS text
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
CREATE TEMP TABLE t_f AS
SELECT v.k, v.l, f.fattura_id, f.tipo_doc_fiscale_id
  FROM (VALUES ('FA1', 'LA'), ('FA2', 'LA'), ('FA3', 'LA'), ('FB1', 'LB'), ('FC1', 'LC'),
               ('FD1', 'LD'), ('FD2', 'LD'), ('FE1', 'LE'), ('FE2', 'LE'),
               ('FF1', 'LF'), ('FF2', 'LF')) v(k, l)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'annullo ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

CREATE TEMP TABLE t_l AS
SELECT v.k, l.lotto_id
  FROM (VALUES ('LA'), ('LB'), ('LC'), ('LD'), ('LE'), ('LF')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto(
           'annullo ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo),
           (SELECT tipo_doc_fiscale_id FROM t_f WHERE k = 'FA1'),
           p_del_cliente => true) l;

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT l.lotto_id, f.id, f.stato_doc_fiscale_id
  FROM t_f t
  JOIN t_l l ON l.k = t.l
  JOIN vendite.fatture f ON f.id = t.fattura_id;

CREATE FUNCTION pg_temp.lotto(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT lotto_id FROM t_l WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.fattura(p_k text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT fattura_id FROM t_f WHERE k = p_k $f$;

CREATE FUNCTION pg_temp.stato(p_codice text) RETURNS bigint
LANGUAGE sql STABLE AS $f$ SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice $f$;

-- Le fatture per nome, da un elenco di id.
CREATE FUNCTION pg_temp.nomi(p_ids bigint[]) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(COALESCE(f.k, '?' || u.id), ',' ORDER BY f.k), '-')
      FROM unnest(p_ids) AS u(id)
      LEFT JOIN t_f f ON f.fattura_id = u.id
$f$;

-- Indirizzi e intestazione dai building block, come la pipeline: senza, una
-- fattura non esce dalla bozza.
CREATE FUNCTION pg_temp.completa(p_k text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
    PERFORM vendite.fn_snapshot_indirizzi_fattura(pg_temp.fattura(p_k)),
            vendite.fn_snapshot_intestazione_fattura(pg_temp.fattura(p_k));
END $f$;

-- Il lotto avanza come nel giro: lotto e fatture nella stessa unita' di lavoro.
CREATE FUNCTION pg_temp.porta_lotto(p_k text, p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    PERFORM vendite.fn_lotto_proietta_stato_step(pg_temp.lotto(p_k), pg_temp.stato(p_codice));
    PERFORM vendite.fn_sync_lotto_fatture_stato(pg_temp.lotto(p_k), pg_temp.stato(p_codice));
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

-- Il numero dal MOTORE, che muove il contatore; poi anno e numero sulla fattura.
CREATE FUNCTION pg_temp.numera(p_k text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_numero bigint;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = pg_temp.fattura(p_k);
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = pg_temp.fattura(p_k);
END $f$;

SELECT pg_temp.completa(k) FROM t_f ORDER BY k;
SELECT pg_temp.porta_lotto(k, 'EMESSA') FROM t_l ORDER BY k;
SELECT pg_temp.numera(k) FROM (SELECT k FROM t_f ORDER BY k) x;
SELECT pg_temp.porta_lotto(k, 'DEFINITIVA') FROM t_l ORDER BY k;

CREATE TEMP TABLE t_pdf AS
SELECT v.k, s.documento_generato_id
  FROM (VALUES ('FA1'), ('FB1'), ('FC1'), ('FD1'), ('FE1'), ('FF1')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_stampa('FATTURA', pg_temp.fattura(v.k), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;

-- UN recupero dal numero 1: tutte le fatture, tutti i lotti.
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'recupera_numeri_fatture');
-- I permessi delle tre porte: il livello sull'area per l'annullo, l'azione della
-- riga della matrice per il ritorno in bozza, quella dell'endpoint per la fattura.
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), v.a)
  FROM (VALUES ('numera_fatture_lotti'), ('reset_lotto_fattura_draft')) v(a);
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_mondo), 'vendite', 'TUTTO');

CREATE TEMP TABLE t_rec AS
SELECT pg_temp.esito_del_verbo(format(
           'SELECT * FROM vendite.fn_recupera_numeri_fatture(%s, %s::smallint, %L, 1, %L, %L::bigint[])',
           f.registro_id, f.anno, '', 'pgTAP: numerate per errore',
           ARRAY(SELECT fattura_id FROM t_f ORDER BY 1))) AS e
  FROM vendite.fatture f
 WHERE f.id = pg_temp.fattura('FA1');

-- ── La rigenerazione riempie di nuovo le fatture, tranne FB1 ──────────────
CREATE TEMP TABLE t_art AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-ALR-ART') AS id;

CREATE FUNCTION pg_temp.riga(p_k text, p_qta numeric, p_rettificata bigint DEFAULT NULL) RETURNS bigint
LANGUAGE sql AS $f$
    INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
           qta, prezzo_unitario, iva_id, competenza_dal, competenza_al, riga_rettificata_id)
    SELECT pg_temp.fattura(p_k), 1, (SELECT id FROM t_art), 'Riga rigenerata ' || p_k,
           (SELECT u.id FROM catalogo.unita_misura u WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1),
           p_qta, 100,
           (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
           script.fn_data_operativa(), script.fn_data_operativa(), p_rettificata
    RETURNING id
$f$;

CREATE TEMP TABLE t_riga (k text, id bigint);
INSERT INTO t_riga SELECT 'FA1', pg_temp.riga('FA1', 1);
INSERT INTO t_riga SELECT 'FA2', pg_temp.riga('FA2', -1, (SELECT id FROM t_riga WHERE k = 'FA1'));
INSERT INTO t_riga SELECT 'FA3', pg_temp.riga('FA3', 1);
INSERT INTO t_riga SELECT 'FC1', pg_temp.riga('FC1', 1);
INSERT INTO t_riga SELECT v.k, pg_temp.riga(v.k, 1) FROM (VALUES ('FD1'), ('FD2'), ('FE1'), ('FE2')) v(k);

-- LD e' andato avanti: lotto e fatture EMESSA.
SELECT pg_temp.completa(v.k) FROM (VALUES ('FD1'), ('FD2')) v(k);
SELECT pg_temp.porta_lotto('LD', 'EMESSA');

-- FA3 e' andata avanti da sola: marcata critica, il controllo di coerenza col
-- lotto la ammette.
SELECT pg_temp.completa('FA3');
UPDATE vendite.fatture SET critical = true
 WHERE id = pg_temp.fattura('FA3');
SELECT vendite.fn_fattura_proietta_stato(pg_temp.fattura('FA3'), pg_temp.stato('EMESSA'));

-- FB1: una stampa nuova, che nessun recupero ha superato.
SELECT dbops.fn_pgtap_crea_stampa('FATTURA', pg_temp.fattura('FB1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo));

-- FC1: un consumo di plafond sulla riga rigenerata.
CREATE TEMP TABLE t_titolo AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_titoli_iva
      (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
       ambito, valido_dal, valido_al, protocollo, plafond)
  SELECT (SELECT cliente_soggetto_id FROM t_mondo),
         (SELECT emittente_fiscale_id FROM t_mondo),
         (SELECT t.id FROM config.tipi_titolo_iva t WHERE t.codice_interno = 'INTENTO'),
         (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
         'TUTTO', DATE '2050-01-01', DATE '2050-12-31', 'PGTAP-ALR-2050', 1000.00
  RETURNING id)
SELECT id FROM ins;

INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
    (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
SELECT (SELECT id FROM t_titolo), 'FATTURA', 100.00, DATE '2050-06-15',
       pg_temp.fattura('FC1'), (SELECT id FROM t_riga WHERE k = 'FC1');

-- Un'attivita' emessa dal giro di LA e non ancora bloccata: porta il marchio del
-- giro (emit_batch_id), che la liberazione non toglie. Chi libera il giro due
-- volte la conta due volte.
CREATE TEMP TABLE t_comm AS
SELECT commessa_id FROM dbops.fn_pgtap_crea_commessa('annullo dopo recupero',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo));
SELECT dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM t_comm), 25);
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(
           p_commessa_id   => (SELECT commessa_id FROM t_comm),
           p_emit_batch_id => (SELECT l.lock_batch_id FROM vendite.fatturazione_lotti l
                                WHERE l.id = pg_temp.lotto('LA')));

-- LF: due documenti (due consumi) su una commessa. Il primo ha due attivita', in
-- due bozze diverse; il secondo una sola, nella bozza stampata.
CREATE TEMP TABLE t_comm_f AS
SELECT commessa_id FROM dbops.fn_pgtap_crea_commessa('escludi dopo recupero',
           p_billing_account_id => (SELECT billing_account_id FROM t_mondo));
-- ⚠️ Il meta nomina il documento: senza un riferimento alla riga esterna il LATERAL
-- si calcola una volta sola, e i due documenti sarebbero lo stesso consumo.
CREATE TEMP TABLE t_doc AS
SELECT v.doc, c.consumo_id
  FROM (VALUES ('rotto'), ('sano')) v(doc)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_consumo((SELECT billing_account_id FROM t_mondo),
           script.fn_mese_di(script.fn_data_operativa()),
           jsonb_build_object('documento', v.doc)) c;
CREATE TEMP TABLE t_att AS
SELECT v.doc, v.k, v.nr, a.attivita_id
  FROM (VALUES ('rotto', 'FF1', 1), ('rotto', 'FF2', 1), ('sano', 'FF1', 2)) v(doc, k, nr)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_commessa_attivita(
           (SELECT commessa_id FROM t_comm_f), 25,
           p_sorgente_codice  => 'ATTIVITA_CONSUMI',
           p_sorgente_chiave  => (SELECT d.consumo_id::text FROM t_doc d WHERE d.doc = v.doc),
           p_chiave_etichetta => v.k) a;
SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(
           p_commessa_id   => (SELECT commessa_id FROM t_comm_f),
           p_emit_batch_id => (SELECT l.lock_batch_id FROM vendite.fatturazione_lotti l
                                WHERE l.id = pg_temp.lotto('LF')));

-- Le righe rigenerate e l'aggancio, in istruzioni separate, col lucchetto del lotto.
INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
       qta, prezzo_unitario, iva_id, competenza_dal, competenza_al)
SELECT pg_temp.fattura(t.k), t.nr, af.articolo_id, 'Riga rigenerata ' || t.k || ' ' || t.doc, af.uom_id,
       af.quantita, af.prezzo_unitario,
       (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
       af.competenza_dal, af.competenza_al
  FROM t_att t
  JOIN vendite.attivita_fatturabili af ON af.commessa_attivita_id = t.attivita_id;
UPDATE vendite.attivita_fatturabili af
   SET fattura_riga_id      = r.id,
       lock_in_fatturazione = true,
       lock_batch_id        = (SELECT l.lock_batch_id FROM vendite.fatturazione_lotti l
                                WHERE l.id = pg_temp.lotto('LF'))
  FROM t_att t
  JOIN vendite.fatture_righe r ON r.fattura_id = pg_temp.fattura(t.k) AND r.riga_nr = t.nr
 WHERE af.commessa_attivita_id = t.attivita_id;

-- La chiave di ogni documento, come la compone il dominio; poi il perimetro del
-- giro e gli esiti: il primo documento e' fallito, il secondo e' riuscito.
CREATE TEMP TABLE t_gruppo AS
SELECT DISTINCT t.doc,
       vendite.fn_gruppo_fatturabile_key_di_attivita(ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id) AS gruppo_key
  FROM t_att t
  JOIN vendite.commesse_attivita ca ON ca.id = t.attivita_id;
INSERT INTO vendite.fatturazione_lotti_gruppi (lotto_id, gruppo_key)
SELECT pg_temp.lotto('LF'), gruppo_key FROM t_gruppo;
INSERT INTO vendite.fatturazione_lotti_esiti
       (lotto_id, gruppo_key, stato_esecuzione, errore_codice, errore_messaggio)
SELECT pg_temp.lotto('LF'), gruppo_key,
       CASE doc WHEN 'rotto' THEN 'ERRORE' ELSE 'COMPLETED' END,
       CASE doc WHEN 'rotto' THEN 'E_PULL_COMMESSA' END,
       CASE doc WHEN 'rotto' THEN 'rotto per la prova' END
  FROM t_gruppo;

-- Le fatture in una riga che si legge: numero, stato, lotto, righe.
CREATE FUNCTION pg_temp.foto(p_l text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(t.k || '=' || COALESCE(f.numero::text, '-') || '/' || s.codice_interno
                      || '/' || COALESCE((SELECT l.k FROM vendite.fatturazione_lotti_fatture lf
                                            JOIN t_l l ON l.lotto_id = lf.lotto_id
                                           WHERE lf.fattura_id = f.id), '-')
                      || '/righe=' || (SELECT count(*) FROM vendite.fatture_righe r WHERE r.fattura_id = f.id),
                      ' ' ORDER BY t.k)
      FROM t_f t
      JOIN vendite.fatture f ON f.id = t.fattura_id
      JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE t.l = p_l
$f$;

CREATE FUNCTION pg_temp.foto_lotto(p_k text) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT s.codice_interno || '/' || l.stato_operativo || '/fatture='
           || (SELECT count(*) FROM vendite.fatturazione_lotti_fatture lf WHERE lf.lotto_id = l.id)
      FROM vendite.fatturazione_lotti l
      JOIN config.stati_doc_fiscale s ON s.id = l.stato_doc_fiscale_id
     WHERE l.id = pg_temp.lotto(p_k)
$f$;

-- I codici dei motivi di una check, nell'ordine.
CREATE FUNCTION pg_temp.codici(p_motivi jsonb) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT COALESCE(string_agg(m.m ->> 'codice', ',' ORDER BY m.n), '-')
      FROM jsonb_array_elements(p_motivi) WITH ORDINALITY AS m(m, n)
$f$;

SELECT is(
    (SELECT e FROM t_rec) || ' | ' || (SELECT string_agg(pg_temp.foto(k), ' | ' ORDER BY k) FROM t_l)
        || ' | ' || (SELECT string_agg(k || '=' || pg_temp.foto_lotto(k), ' ' ORDER BY k) FROM t_l)
        || ' | rettifica=' || (SELECT count(*) FROM vendite.fatture_righe r
                                WHERE r.fattura_id = pg_temp.fattura('FA2')
                                  AND r.riga_rettificata_id = (SELECT id FROM t_riga WHERE k = 'FA1')),
    'ok | FA1=-/DRAFT/LA/righe=1 FA2=-/DRAFT/LA/righe=1 FA3=-/EMESSA/LA/righe=1'
        || ' | FB1=-/DRAFT/LB/righe=0 | FC1=-/DRAFT/LC/righe=1'
        || ' | FD1=-/EMESSA/LD/righe=1 FD2=-/EMESSA/LD/righe=1'
        || ' | FE1=-/DRAFT/LE/righe=1 FE2=-/DRAFT/LE/righe=1'
        || ' | FF1=-/DRAFT/LF/righe=2 FF2=-/DRAFT/LF/righe=1'
        || ' | LA=DRAFT/APERTO/fatture=3 LB=DRAFT/APERTO/fatture=1 LC=DRAFT/APERTO/fatture=1'
        || ' LD=EMESSA/APERTO/fatture=2 LE=DRAFT/APERTO/fatture=2 LF=DRAFT/APERTO/fatture=2 | rettifica=1',
    '1) fixture: recupero riuscito, fatture rigenerate; FA2 rettifica FA1, FA3 e'' EMESSA in un lotto in bozza, LD e'' EMESSA');

SELECT is(
    (SELECT string_agg(p.proname || '=' || p.prosecdef || '/' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                       ' ' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN (to_regprocedure('vendite.fn_fatture_da_conservare(bigint[])'),
                      to_regprocedure('vendite.fn_lotto_sgancia_fatture(bigint,bigint[])'),
                      to_regprocedure('vendite.fn_riporta_fatture_in_bozza(bigint[],uuid[])'),
                      to_regprocedure('vendite.fn_cleanup_fatture_conservando(bigint[],uuid,bigint[])'))),
    'fn_cleanup_fatture_conservando=false/false fn_fatture_da_conservare=false/true'
        || ' fn_lotto_sgancia_fatture=false/false fn_riporta_fatture_in_bozza=false/false',
    '2) la domanda e'' dell''app, le tre primitive sono riservate al proprietario; nessuna e'' DEFINER');

SELECT is(
    (SELECT string_agg(l.k || '=' || pg_temp.nomi(vendite.fn_fatture_da_conservare(
                ARRAY(SELECT t.fattura_id FROM t_f t WHERE t.l = l.k))), ' ' ORDER BY l.k) FROM t_l l)
        || ' vuoto=' || cardinality(vendite.fn_fatture_da_conservare(NULL)),
    'LA=FA1 LB=- LC=- LD=FD1 LE=FE1 LF=FF1 vuoto=0',
    '3) si conservano solo le fatture recuperate con soli PDF superati: non chi non ha stampe, ne'' chi ha una stampa valida o un altro fermo');

SELECT is(
    (SELECT string_agg(t.k || '=' || (a.a ->> 'key') || ':' || (a.a ->> 'enabled'), ' ' ORDER BY t.k, a.a ->> 'key')
       FROM t_l t
      CROSS JOIN LATERAL jsonb_path_query(script.fn_available_actions_lotto(t.lotto_id),
                                          'strict $.** ? (@.key == "annulla" || @.key == "riporta_a_draft")') AS a(a))
        || ' | ' || (SELECT string_agg(k || '=' || pg_temp.codici(script.fn_check_lotto_riportabile_a_draft(lotto_id)), ' ' ORDER BY k)
                       FROM t_l),
    'LA=annulla:true LB=annulla:false LC=annulla:false LD=riporta_a_draft:true LE=annulla:true LF=annulla:true'
        || ' | LA=- LB=E_FATTURE_LEGAMI_FERMANO LC=E_FATTURE_PLAFOND_CONSUMATO,E_FATTURE_LEGAMI_FERMANO LD=- LE=- LF=-',
    '4) annullo e ritorno in bozza sono liberi dove il solo fermo era il PDF superato, e i pulsanti lo dicono');

SELECT is(
    pg_temp.codici(script.fn_check_fattura_eliminabile_da_lotto(pg_temp.lotto('LE'), pg_temp.fattura('FE1')))
        || ' | ' || pg_temp.codici(script.fn_check_fattura_eliminabile_da_lotto(pg_temp.lotto('LA'), pg_temp.fattura('FA1'))),
    '- | E_FATTURE_RIGHE_RETTIFICATE,E_FATTURE_LEGAMI_FERMANO',
    '5) una fattura sola: FE1 si puo'' togliere; FA1 no, la sua nota di credito resterebbe nel lotto');

SELECT is(
    pg_temp.codici(script.fn_check_lotto_annullabile(pg_temp.lotto('LB'))) || ' | '
        || pg_temp.esito_del_verbo(format('SELECT * FROM vendite.fn_annulla_lotto_da_draft(%s)', pg_temp.lotto('LB'))),
    'E_FATTURE_LEGAMI_FERMANO | E_FATTURE_LEGAMI_FERMANO',
    '6) una stampa non superata accanto a quella superata: il lotto non si annulla');

SELECT is(
    pg_temp.codici(script.fn_check_lotto_annullabile(pg_temp.lotto('LC'))) || ' | '
        || pg_temp.esito_del_verbo(format('SELECT * FROM vendite.fn_annulla_lotto_da_draft(%s)', pg_temp.lotto('LC'))),
    'E_FATTURE_PLAFOND_CONSUMATO,E_FATTURE_LEGAMI_FERMANO | E_FATTURE_PLAFOND_CONSUMATO',
    '7) un consumo di plafond accanto alla stampa superata: il lotto non si annulla');

SELECT is(
    pg_temp.foto('LB') || ' | ' || pg_temp.foto('LC') || ' | ' || pg_temp.foto_lotto('LB') || ' ' || pg_temp.foto_lotto('LC'),
    'FB1=-/DRAFT/LB/righe=0 | FC1=-/DRAFT/LC/righe=1 | DRAFT/APERTO/fatture=1 DRAFT/APERTO/fatture=1',
    '8) i due lotti fermi sono com''erano');

-- ============================================================
-- 9-14) L'annullo di LA
-- ============================================================
CREATE TEMP TABLE t_ann (updated_lotti integer, updated_attivita integer, deleted_fatture integer,
                         deleted_righe integer, annullati_task_run integer);

-- L'esito in un'istruzione sua: nella stessa istruzione le letture vedrebbero i
-- dati di prima della chiamata.
CREATE TEMP TABLE t_e9 AS
SELECT pg_temp.esito_del_verbo(format('INSERT INTO t_ann SELECT * FROM vendite.fn_annulla_lotto_da_draft(%s)',
                                      pg_temp.lotto('LA'))) AS e;

SELECT is(
    (SELECT e FROM t_e9) || (SELECT ' lotti=' || updated_lotti || ' fatture=' || deleted_fatture
                                    || ' righe=' || deleted_righe || ' attivita=' || updated_attivita FROM t_ann)
        || ' marcate=' || (SELECT count(*) FROM vendite.attivita_fatturabili af
                            WHERE af.emit_batch_id = (SELECT l.lock_batch_id FROM vendite.fatturazione_lotti l
                                                       WHERE l.id = pg_temp.lotto('LA'))),
    'ok lotti=1 fatture=2 righe=3 attivita=1 marcate=1',
    '9) il lotto misto si annulla: due fatture cancellate, le righe di tutte e tre, e l''attivita'' del giro contata una volta sola');

SELECT is(pg_temp.foto_lotto('LA'), 'ANNULLATA/CHIUSO/fatture=0',
    '10) il lotto annullato e'' chiuso e vuoto');

SELECT is(
    pg_temp.foto('LA')
        || (SELECT ' importi=' || num_nonnulls(f.imponibile_tot, f.imposta_tot, f.totale_doc, f.totale_a_pagare,
                                               f.arrotondamento_attuale)
              FROM vendite.fatture f WHERE f.id = pg_temp.fattura('FA1'))
        || ' riepiloghi=' || (SELECT count(*) FROM vendite.fatture_riepiloghi_iva i WHERE i.fattura_id = pg_temp.fattura('FA1')),
    'FA1=-/DRAFT/-/righe=0 importi=0 riepiloghi=0',
    '11) la fattura stampata resta: bozza vuota, senza numero e senza importi, fuori da ogni lotto');

SELECT is(
    (SELECT count(*) || '/' || bool_and(documenti.fn_documento_generato_superato(d.id))
       FROM documenti.documenti_generati d
      WHERE d.id = (SELECT documento_generato_id FROM t_pdf WHERE k = 'FA1')
        AND d.sorgente_id = pg_temp.fattura('FA1')),
    '1/true',
    '12) il suo PDF resta, superato');

SELECT is(
    (SELECT count(*) FROM vendite.fatture f WHERE f.id IN (pg_temp.fattura('FA2'), pg_temp.fattura('FA3'))),
    0::bigint,
    '13) le altre due, mai stampate, sono cancellate');

SELECT is(
    (SELECT string_agg(e.severity || '/' || (e.payload ->> 'quante') || '/'
                       || pg_temp.nomi(ARRAY(SELECT jsonb_array_elements_text(e.payload -> 'fatture_ids')::bigint)), ',')
       FROM vendite.event_log e
      WHERE e.entity_type = 'LOTTO'
        AND e.entity_id = pg_temp.lotto('LA')
        AND e.event_code = 'LOTTO_TESTATE_SGANCIATE'),
    'WARN/1/FA1',
    '14) l''uscita e'' nel giornale del lotto, una volta e con la sola fattura uscita');

-- ============================================================
-- 15-17) LD torna in lavorazione
-- ============================================================
CREATE TEMP TABLE t_rip (updated_lotti integer, updated_attivita integer, deleted_fatture integer,
                         deleted_righe integer, riemesse_attivita integer, annullati_task_run integer);
CREATE TEMP TABLE t_e15 AS
SELECT pg_temp.esito_del_verbo(format('INSERT INTO t_rip SELECT * FROM vendite.fn_riporta_lotto_a_draft(%s)',
                                      pg_temp.lotto('LD'))) AS e;

SELECT is(
    (SELECT e FROM t_e15) || COALESCE((SELECT ' lotti=' || updated_lotti || ' fatture=' || deleted_fatture
                                              || ' righe=' || deleted_righe FROM t_rip), ''),
    'ok lotti=1 fatture=1 righe=2',
    '15) il lotto EMESSA torna in lavorazione: la fattura mai stampata si cancella, le righe di tutte e due');

SELECT is(
    pg_temp.foto('LD') || ' | ' || pg_temp.foto_lotto('LD')
        || ' | ponte=' || (SELECT lf.stato_esecuzione || '/' || COALESCE(lf.stato_doc_fiscale_id::text, '-')
                             FROM vendite.fatturazione_lotti_fatture lf WHERE lf.fattura_id = pg_temp.fattura('FD1')),
    'FD1=-/DRAFT/LD/righe=0 | DRAFT/APERTO/fatture=1 | ponte=PENDING/-',
    '16) la fattura stampata resta NEL lotto: bozza vuota, col ponte come alla nascita');

SELECT is(
    (SELECT string_agg(e.event_code || ':' || COALESCE(e.payload ->> 'fatture_svuotate', '-'), ',' ORDER BY e.event_code)
       FROM vendite.event_log e
      WHERE e.entity_type = 'LOTTO'
        AND e.entity_id = pg_temp.lotto('LD')
        AND e.event_code IN ('LOTTO_RIAPERTO', 'LOTTO_TESTATE_SGANCIATE')),
    'LOTTO_RIAPERTO:1',
    '17) il giornale: riaperto, una fattura svuotata, nessuna uscita dal lotto');

-- ============================================================
-- 18-19) FE1 si toglie dal suo lotto
-- ============================================================
CREATE TEMP TABLE t_eli (updated_attivita integer, deleted_fatture integer, deleted_righe integer,
                         riemesse_attivita integer);
CREATE TEMP TABLE t_e18 AS
SELECT pg_temp.esito_del_verbo(format('INSERT INTO t_eli SELECT * FROM vendite.fn_elimina_fattura_da_lotto(%s, %s)',
                                      pg_temp.lotto('LE'), pg_temp.fattura('FE1'))) AS e;

SELECT is(
    (SELECT e FROM t_e18) || COALESCE((SELECT ' fatture=' || deleted_fatture || ' righe=' || deleted_righe FROM t_eli), '')
        || ' | ' || pg_temp.foto('LE') || ' | ' || pg_temp.foto_lotto('LE'),
    'ok fatture=0 righe=1 | FE1=-/DRAFT/-/righe=0 FE2=-/DRAFT/LE/righe=1 | DRAFT/APERTO/fatture=1',
    '18) la fattura stampata esce dal lotto, vuota e non cancellata; l''altra e il lotto non sono toccati');

SELECT is(
    (SELECT string_agg(pg_temp.nomi(ARRAY(SELECT jsonb_array_elements_text(e.payload -> 'fatture_ids')::bigint)), ',')
       FROM vendite.event_log e
      WHERE e.entity_type = 'LOTTO'
        AND e.entity_id = pg_temp.lotto('LE')
        AND e.event_code = 'LOTTO_TESTATE_SGANCIATE'),
    'FE1',
    '19) l''uscita e'' nel giornale del suo lotto');

-- ============================================================
-- 20) LD riparte: la rigenerazione ritrova FD1 e la riempie
-- ============================================================
SELECT pg_temp.riga('FD1', 1);
SELECT pg_temp.completa('FD1');
CREATE TEMP TABLE t_e20 AS SELECT pg_temp.esito_del_verbo($$SELECT pg_temp.porta_lotto('LD', 'EMESSA')$$) AS e;

SELECT is(
    (SELECT e FROM t_e20) || ' | ' || pg_temp.foto('LD') || ' | ' || pg_temp.foto_lotto('LD'),
    'ok | FD1=-/EMESSA/LD/righe=1 | EMESSA/APERTO/fatture=1',
    '20) la testata svuotata si riempie di nuovo e il lotto riparte');

-- ============================================================
-- 21-23) Il documento «rotto» esce dal giro di LF
-- ============================================================
CREATE TEMP TABLE t_esc (r jsonb);
CREATE TEMP TABLE t_e21 AS
SELECT pg_temp.esito_del_verbo(format(
           'INSERT INTO t_esc SELECT vendite.fn_escludi_documento_da_giro(%s, %L, %L)',
           pg_temp.lotto('LF'), (SELECT gruppo_key FROM t_gruppo WHERE doc = 'rotto'),
           'pgTAP: esce per la prova')) AS e;

SELECT is(
    (SELECT e FROM t_e21)
        || COALESCE((SELECT ' cancellate=' || (r ->> 'fatture_cancellate')
                            || ' conservate=' || COALESCE(r ->> 'fatture_conservate', '-')
                            || ' riemesse=' || (r ->> 'attivita_riemesse')
                            || ' riaperti=' || (r ->> 'n_gruppi_riaperti')
                            || '/' || ((r -> 'gruppi_riaperti')
                                       = jsonb_build_array((SELECT gruppo_key FROM t_gruppo WHERE doc = 'sano')))
                       FROM t_esc), ''),
    'ok cancellate=1 conservate=1 riemesse=3 riaperti=1/true',
    '21) il documento esce: la bozza mai stampata si cancella, quella stampata si conta a parte, l''altro documento e'' trascinato');

SELECT is(
    pg_temp.foto('LF') || ' | ' || pg_temp.foto_lotto('LF')
        || ' | pdf=' || (SELECT count(*) FROM documenti.documenti_generati d
                          WHERE d.id = (SELECT documento_generato_id FROM t_pdf WHERE k = 'FF1')
                            AND d.sorgente_id = pg_temp.fattura('FF1')),
    'FF1=-/DRAFT/-/righe=0 | DRAFT/APERTO/fatture=0 | pdf=1',
    '22) la fattura stampata resta, vuota, fuori dal lotto e col suo PDF; l''altra non c''e'' piu''');

SELECT is(
    (SELECT string_agg(g.doc || '=' || e.stato_esecuzione, ' ' ORDER BY g.doc)
       FROM t_gruppo g
       JOIN vendite.fatturazione_lotti_esiti e
         ON e.lotto_id = pg_temp.lotto('LF') AND e.gruppo_key = g.gruppo_key)
        || ' | ' || (SELECT string_agg(pg_temp.nomi(ARRAY(
                                SELECT jsonb_array_elements_text(e.payload -> 'fatture_ids')::bigint)), ',')
                       FROM vendite.event_log e
                      WHERE e.entity_type = 'LOTTO'
                        AND e.entity_id = pg_temp.lotto('LF')
                        AND e.event_code = 'LOTTO_TESTATE_SGANCIATE'),
    'rotto=ESCLUSO sano=PENDING | FF1',
    '23) il documento e'' ESCLUSO, il trascinato torna PENDING, e il giornale nomina la sola fattura uscita');

SELECT is(
    COALESCE(current_setting('zeroerp.maintenance_reset_lotto_draft', true), ''),
    '',
    '24) i verbi escono a porte chiuse');

-- ============================================================
-- 25-27) Il segno nella lista: ogni caso falso manca di UNA condizione sola
-- ============================================================
SELECT is(
    (SELECT string_agg(t.k || '=' || v.uscita_dal_lotto, ' ' ORDER BY t.k)
       FROM t_f t
       JOIN vendite.vw_fatture_lista v ON v.id = t.fattura_id),
    'FA1=true FB1=false FC1=false FD1=false FE1=true FE2=false FF1=true',
    '25) uscite dal lotto sono le tre testate vuote fuori da ogni lotto; FB1, vuota ma nel suo lotto, no');

SELECT pg_temp.riga('FE1', 1);
SELECT is(
    (SELECT v.uscita_dal_lotto FROM vendite.vw_fatture_lista v WHERE v.id = pg_temp.fattura('FE1')),
    false,
    '26) con una riga la fattura non e'' uscita dal lotto');

UPDATE vendite.fatture SET numero = 4242, anno = 2026 WHERE id = pg_temp.fattura('FA1');
SELECT is(
    (SELECT v.uscita_dal_lotto FROM vendite.vw_fatture_lista v WHERE v.id = pg_temp.fattura('FA1')),
    false,
    '27) con un numero la fattura non e'' uscita dal lotto');

SELECT * FROM finish();
ROLLBACK;
