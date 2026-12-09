-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il building block della riga di documento che nasce in coda, e senza
--   descrizione prende quella dell'articolo.
--   script.trgfn_righe_default_posizione_descrizione (BEFORE INSERT, a01) e la
--   sua lettura script.fn_riga_posizione_in_coda (DEFINER, sotto il lucchetto
--   della testata).
--   Brief: brief-db-righe-documento-posizione-descrizione-note, giro 1
--   (D-RD-2, D-RD-18, D-RD-26; §9.5). ChangeSet 20261208-13.
--   Giro 2, lotto C (D-RD-3, D-RD-23; 20261208-34): il building block si monta
--   anche sulle righe senza posizione (le attivita' di commessa e fatturabili),
--   senza argomento; resta la sola descrizione.
--
-- Elenco test (plan 16):
--   1) la lettura e' SECURITY DEFINER col search_path fissato
--   2) ⭐ PRESIDIO: il building block e' montato su ESATTAMENTE le cinque righe
--      di vendita con la posizione, BEFORE INSERT FOR EACH ROW, fase a01, con
--      la colonna FK verso la testata come argomento, e sulle due righe di
--      attivita' (commessa e fatturabile), senza argomento
--   3) ⭐ tre righe in un INSERT solo, ciascuna con un numero passato (7): il
--      database le numera 1, 2, 3, nell'ordine in cui entrano
--   4) la riga dopo va in coda: 4, anche se chi scrive passa 1
--   5) descrizione NULL, vuota o di soli spazi: quella dell'articolo
--   6) descrizione scritta: resta
--   7) ⭐ un altro documento ha la sua coda: la prima riga dell'ordine e' 1
--   8) ...e la seconda 2, anche se passa lo stesso numero della prima
--   9) la descrizione dell'articolo anche sulla riga d'ordine
--  10) la lettura risponde solo al trigger del building block:
--      E_DBOPS_CHIAMATA_NON_VALIDA
--  11) montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI
--  12) montato senza argomento: E_TRIGGER_ARGOMENTI_INVALIDI
--  13) l'argomento non e' una colonna della tabella: E_TRIGGER_ARGOMENTI_INVALIDI
--  14) la tabella non ha articolo_id: E_TRIGGER_ARGOMENTI_INVALIDI
--  15) ⭐ tabella senza riga_nr, montaggio senza argomento: la descrizione
--      vuota prende quella dell'articolo, quella scritta resta
--  16) tabella senza riga_nr con un argomento: E_TRIGGER_ARGOMENTI_INVALIDI
--
-- ⚠️ Non provato qui: due inserimenti CONCORRENTI sullo stesso documento (il
--   lucchetto della testata li mette in fila). Serve una seconda sessione, e
--   pgTAP ne ha una.
-- ⚠️ Non provato qui: la coda che tace sotto FORCE ROW LEVEL SECURITY. La
--   provano i quattro rls/test-rls-*-satelliti, il cui test di scrittura
--   appende una riga al documento dell'altra azienda e si aspetta il rifiuto
--   del WITH CHECK.
--
-- ⛔ LA FIXTURE SI COSTRUISCE: il preventivo dal builder
--   dbops.fn_pgtap_crea_preventivo (mondo, operatore, cliente), l'ordine dal
--   builder dbops.fn_pgtap_crea_ordine sullo stesso conto, l'articolo da
--   dbops.fn_pgtap_crea_articolo. Si legge solo il seed delle aliquote.
-- ------------------------------------------------------------

BEGIN;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- Il contesto applicativo: il test gira come l'applicazione (RLS attiva). Il
-- builder del preventivo apre poi quello del suo mondo.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ============================================================
-- 1-2) Gli oggetti e il montaggio
-- ============================================================
SELECT ok(
    (SELECT p.prosecdef AND p.proconfig IS NOT NULL
       FROM pg_catalog.pg_proc p
      WHERE p.oid = 'script.fn_riga_posizione_in_coda(oid, name, bigint)'::regprocedure),
    '1) script.fn_riga_posizione_in_coda e'' SECURITY DEFINER col search_path fissato');

SELECT is(
    (SELECT string_agg(n.nspname || '.' || c.relname || ':' || t.tgname || ':'
                       || dbops.fn_trigger_argomenti(t.tgargs)::text,
                       ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
       JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
      WHERE t.tgfoid = 'script.trgfn_righe_default_posizione_descrizione()'::regprocedure
        AND NOT t.tgisinternal
        -- BEFORE (2) INSERT (4) ROW (1), e nessun altro evento
        AND t.tgtype::integer = 7),
    'vendite.attivita_fatturabili:trg_attivita_fatturabili_a01_default_descrizione_ins:{} '
    'vendite.commesse_attivita:trg_commesse_attivita_a01_default_descrizione_ins:{} '
    'vendite.ddt_righe:trg_ddt_righe_a01_default_posizione_descrizione_ins:{ddt_id} '
    'vendite.fatture_righe:trg_fatture_righe_a01_default_posizione_descrizione_ins:{fattura_id} '
    'vendite.ordini_righe:trg_ordini_righe_a01_default_posizione_descrizione_ins:{ordine_id} '
    'vendite.preventivi_righe:trg_preventivi_righe_a01_default_posizione_descrizione_ins:{preventivo_id} '
    'vendite.resi_righe:trg_resi_righe_a01_default_posizione_descrizione_ins:{reso_id}',
    '2) PRESIDIO: montato sulle cinque righe di vendita, con la FK verso la testata, e sulle due di attivita'', senza argomento; BEFORE INSERT FOR EACH ROW, a01');

-- ============================================================
-- La fixture
-- ============================================================
CREATE TEMP TABLE _prev AS
SELECT p.preventivo_id, p.billing_account_id
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP righe in coda', 'DRAFT') p;

CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-RPC-MERCE', false) AS articolo_id;

CREATE TEMP TABLE _iva AS
SELECT i.id AS iva_id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1;

-- ============================================================
-- 3-6) Il preventivo
-- ============================================================
-- Tre righe in un INSERT solo, tutte col numero 7: entrano nell'ordine di pos.
INSERT INTO vendite.preventivi_righe
    (preventivo_id, riga_nr, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
SELECT p.preventivo_id, 7, a.articolo_id, x.descrizione, 10.00, 1, i.iva_id
  FROM _prev p, _art a, _iva i,
       (VALUES (1, 'Prima'), (2, NULL), (3, '')) AS x(pos, descrizione)
 ORDER BY x.pos;

SELECT is(
    (SELECT string_agg(pr.riga_nr::text, ',' ORDER BY pr.id)
       FROM vendite.preventivi_righe pr
      WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev)),
    '1,2,3',
    '3) tre righe in un INSERT solo, tutte col numero 7: il database le numera 1, 2, 3');

INSERT INTO vendite.preventivi_righe
    (preventivo_id, riga_nr, articolo_id, descrizione, prezzo_unitario, qta_operativa, iva_id)
SELECT p.preventivo_id, 1, a.articolo_id, '   ', 10.00, 1, i.iva_id
  FROM _prev p, _art a, _iva i;

SELECT is(
    (SELECT max(pr.riga_nr) || '/' || count(*)
       FROM vendite.preventivi_righe pr
      WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev)),
    '4/4',
    '4) la riga dopo va in coda, 4, anche se chi scrive passa 1');

SELECT is(
    (SELECT string_agg(pr.riga_nr::text, ',' ORDER BY pr.riga_nr)
       FROM vendite.preventivi_righe pr
       JOIN catalogo.articoli a ON a.id = pr.articolo_id
      WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev)
        AND pr.descrizione = a.descrizione),
    '2,3,4',
    '5) descrizione NULL, vuota o di soli spazi: prende quella dell''articolo');

SELECT is(
    (SELECT pr.descrizione
       FROM vendite.preventivi_righe pr
      WHERE pr.preventivo_id = (SELECT preventivo_id FROM _prev) AND pr.riga_nr = 1),
    'Prima',
    '6) la descrizione scritta resta');

-- ============================================================
-- 7-9) L'ordine: un altro documento, la sua coda
-- ============================================================
CREATE TEMP TABLE _ord AS
SELECT o.ordine_id
  FROM dbops.fn_pgtap_crea_ordine('pgTAP righe in coda', 'DRAFT',
                                  (SELECT billing_account_id FROM _prev)) o;

CREATE FUNCTION pg_temp.riga_ordine(p_nr integer, p_descrizione text) RETURNS integer
LANGUAGE sql AS $f$
    INSERT INTO vendite.ordini_righe
        (ordine_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT o.ordine_id, p_nr, a.articolo_id, p_descrizione, 1, 1, 10.00, i.iva_id
      FROM _ord o, _art a, _iva i
    RETURNING riga_nr;
$f$;

SELECT is(pg_temp.riga_ordine(5, 'Riga d''ordine'), 1,
    '7) un altro documento ha la sua coda: la prima riga dell''ordine e'' 1, non 5');

SELECT is(pg_temp.riga_ordine(5, NULL), 2,
    '8) la seconda e'' 2, anche se passa lo stesso numero della prima');

SELECT is(
    (SELECT r.descrizione FROM vendite.ordini_righe r
      WHERE r.ordine_id = (SELECT ordine_id FROM _ord) AND r.riga_nr = 2),
    (SELECT a.descrizione FROM catalogo.articoli a WHERE a.id = (SELECT articolo_id FROM _art)),
    '9) la descrizione dell''articolo anche sulla riga d''ordine');

-- ============================================================
-- 10) La lettura risponde solo al trigger del building block
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT script.fn_riga_posizione_in_coda(%L::regclass, %L, %s)',
        'vendite.preventivi_righe',
        (SELECT t.tgname FROM pg_catalog.pg_trigger t
          WHERE t.tgrelid = 'vendite.preventivi_righe'::regclass
            AND NOT t.tgisinternal
            AND t.tgfoid <> 'script.trgfn_righe_default_posizione_descrizione()'::regprocedure
          ORDER BY t.tgname LIMIT 1),
        (SELECT preventivo_id FROM _prev))),
    'E_DBOPS_CHIAMATA_NON_VALIDA',
    '10) la lettura risponde solo al trigger del building block');

-- ============================================================
-- 11-14) Il montaggio sbagliato, su tabelle di prova
-- ============================================================
CREATE TEMP TABLE _t_after (testata_id bigint, riga_nr integer, descrizione text, articolo_id uuid)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_after AFTER INSERT ON _t_after
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione('testata_id');
SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO _t_after VALUES (1, NULL, NULL, NULL)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '11) montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI');

CREATE TEMP TABLE _t_senza_arg (testata_id bigint, riga_nr integer, descrizione text, articolo_id uuid)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_senza_arg BEFORE INSERT ON _t_senza_arg
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione();
SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO _t_senza_arg VALUES (1, NULL, NULL, NULL)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '12) montato senza argomento: E_TRIGGER_ARGOMENTI_INVALIDI');

CREATE TEMP TABLE _t_arg_sbagliato (testata_id bigint, riga_nr integer, descrizione text, articolo_id uuid)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_arg_sbagliato BEFORE INSERT ON _t_arg_sbagliato
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione('documento_id');
SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO _t_arg_sbagliato VALUES (1, NULL, NULL, NULL)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '13) l''argomento non e'' una colonna della tabella: E_TRIGGER_ARGOMENTI_INVALIDI');

CREATE TEMP TABLE _t_senza_articolo (testata_id bigint, riga_nr integer, descrizione text)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_senza_articolo BEFORE INSERT ON _t_senza_articolo
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione('testata_id');
SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO _t_senza_articolo VALUES (1, NULL, NULL)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '14) la tabella non ha articolo_id: E_TRIGGER_ARGOMENTI_INVALIDI');

-- ============================================================
-- 15-16) Le righe senza posizione (le attivita'): la sola descrizione
-- ============================================================
CREATE TEMP TABLE _t_senza_pos (k integer, descrizione text, articolo_id uuid)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_senza_pos BEFORE INSERT ON _t_senza_pos
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione();
INSERT INTO _t_senza_pos
SELECT x.k, x.descrizione, a.articolo_id
  FROM _art a, (VALUES (1, NULL), (2, '  '), (3, 'Scritta')) AS x(k, descrizione);
SELECT is(
    (SELECT string_agg(t.k || '=' || (t.descrizione = ar.descrizione)::text, ',' ORDER BY t.k)
       FROM _t_senza_pos t JOIN catalogo.articoli ar ON ar.id = t.articolo_id),
    '1=true,2=true,3=false',
    '15) senza riga_nr e senza argomento: la descrizione vuota e'' quella dell''articolo, la scritta resta');

CREATE TEMP TABLE _t_senza_pos_arg (testata_id bigint, descrizione text, articolo_id uuid)
    ON COMMIT DROP;
CREATE TRIGGER trg_t_senza_pos_arg BEFORE INSERT ON _t_senza_pos_arg
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_default_posizione_descrizione('testata_id');
SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO _t_senza_pos_arg VALUES (1, NULL, NULL)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI',
    '16) senza riga_nr con un argomento: E_TRIGGER_ARGOMENTI_INVALIDI');

SELECT * FROM finish();
ROLLBACK;
