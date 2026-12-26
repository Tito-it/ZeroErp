-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Test: i due guard dei componenti dei kit, sulle cinque famiglie di documenti
--   di vendita (preventivo, ordine, DDT, contratto, eccezione d'offerta):
--   · script.trgfn_righe_guard_pending montato con COMPONENTE: col prezzo in
--     attesa di approvazione la struttura non cambia, provenienza compresa;
--   · script.trgfn_componenti_guard_obbligatorio: un obbligatorio non si spegne
--     e non si cancella da solo, la cascata dalla riga passa.
--   Brief: brief-db-revisione-script §4.4 (D-21, D-1, D-7, Q-S-14).
--   ChangeSet 20261221-35 … -39.
--
-- Tutto costruito: mondo, kit con un componente obbligatorio (O) e uno
--   facoltativo (F), una bozza per famiglia con la riga del kit. Ogni prova sta
--   in un blocco annullato: la successiva riparte dalla stessa bozza.
--
-- Elenco test (plan 13):
--   1) in attesa: ogni colonna di struttura e' ferma, sulle cinque famiglie
--   2) controllo: fuori dall'attesa le stesse colonne non le ferma questo guard
--   3) in attesa passano l'esito, la pratica e meta
--   4) esito e modifica nella stessa istruzione: ferma
--   5) l'obbligatorio non si spegne
--   6) l'obbligatorio non si cancella
--   7) il facoltativo si cancella
--   8) su un obbligatorio in attesa di prezzo parla l'obbligo, non l'attesa
--   9) la riga del kit si cancella, coi suoi componenti
--  10) i montaggi del guard del prezzo: cinque, con la loro colonna e COMPONENTE
--  11) i montaggi dell'obbligatorio: cinque, su DELETE e UPDATE OF attivo
--  12) un secondo argomento sconosciuto e' un errore di montaggio
--  13) su componenti ed eccezioni ogni trigger scritto a mano porta il nome
--      intero della tabella
-- ------------------------------------------------------------

BEGIN;

-- Contesto applicativo: il test gira come l'applicazione (RLS attiva).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(13);

-- ============================================================
-- FIXTURE
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP componenti in attesa');

CREATE TEMP TABLE _a AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-CPA-K', false, p_is_composito => true) AS kit,
       dbops.fn_pgtap_crea_articolo('PGT-CPA-O', false) AS obb,
       dbops.fn_pgtap_crea_articolo('PGT-CPA-F', false) AS fac;

INSERT INTO catalogo.articoli_componenti
    (prodotto_id, componente_id, coeff_qta, valido_dal, esposizione_in_fattura, obbligatorio)
SELECT a.kit, a.obb, 1, script.fn_data_operativa() - 30, 'DESCRITTIVO', true  FROM _a a UNION ALL
SELECT a.kit, a.fac, 1, script.fn_data_operativa() - 30, 'DESCRITTIVO', false FROM _a a;

-- Una versione e una riga di listino che esistono: con un id inventato
-- parlerebbe prima la chiave inesistente (a09).
CREATE TEMP TABLE _l AS
SELECT l.listino_versione_id AS versione_id, NULL::bigint AS riga_id
  FROM _m, LATERAL dbops.fn_pgtap_crea_listino(_m.utility_id, 'pgTAP CPA', p_in_bozza => true) l;
SELECT dbops.fn_pgtap_listino_aggiungi_articoli((SELECT versione_id FROM _l), ARRAY[(SELECT fac FROM _a)], 10);
UPDATE _l SET riga_id = (SELECT r.id FROM vendite.listini_righe r
                          WHERE r.listino_versione_id = _l.versione_id AND r.articolo_id = (SELECT fac FROM _a));

-- Le cinque famiglie: testata, tabella delle righe e tabella dei componenti.
CREATE TEMP TABLE _f (n int PRIMARY KEY, famiglia text, testata_id bigint, riga_id bigint,
                      tab_righe text, fk_testata text, tab_comp text, fk_riga text);

INSERT INTO _f (n, famiglia, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 1, 'preventivo', p.preventivo_id, 'preventivi_righe', 'preventivo_id',
       'preventivi_righe_componenti', 'riga_preventivo_id'
  FROM dbops.fn_pgtap_crea_preventivo('pgTAP CPA') p;
INSERT INTO _f (n, famiglia, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 2, 'ordine', o.ordine_id, 'ordini_righe', 'ordine_id',
       'ordini_righe_componenti', 'riga_ordine_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_ordine('pgTAP CPA', 'DRAFT', _m.billing_account_id) o;
INSERT INTO _f (n, famiglia, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 3, 'ddt', dbops.fn_pgtap_crea_ddt(_m.billing_account_id, _m.cliente_soggetto_ruolo_id, 'CONTO_VISIONE'),
       'ddt_righe', 'ddt_id', 'ddt_righe_componenti', 'riga_ddt_id'
  FROM _m;
INSERT INTO _f (n, famiglia, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 4, 'contratto', c.contratto_id, 'contratti_righe', 'contratto_id',
       'contratti_righe_componenti', 'riga_contratto_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_contratto('pgTAP CPA', 'DRAFT', _m.billing_account_id) c;
INSERT INTO _f (n, famiglia, testata_id, tab_righe, fk_testata, tab_comp, fk_riga)
SELECT 5, 'offerta', o.offerta_id, 'offerte_commerciali_eccezioni', 'offerta_id',
       'offerte_commerciali_eccezioni_componenti', 'eccezione_offerta_id'
  FROM _m, LATERAL dbops.fn_pgtap_crea_offerta('pgTAP CPA', 'BOZZA', _m.billing_account_id) o;

-- La riga del kit e, in un'altra istruzione, i suoi due componenti: la policy
-- del figlio risolve il perimetro passando dalla riga.
DO $righe$
DECLARE
    f      _f%ROWTYPE;
    v_riga bigint;
    v_iva  config.iva.id%TYPE := (SELECT i.id FROM config.iva i
                                   WHERE i.attivo AND i.aliquota_iva > 0 ORDER BY i.id LIMIT 1);
BEGIN
    FOR f IN SELECT * FROM _f ORDER BY n LOOP
        IF f.famiglia IN ('contratto', 'offerta') THEN
            EXECUTE format(
                $q$INSERT INTO vendite.%I (%I, articolo_id, tipo_eccezione, prezzo_unitario, tipo_erogazione,
                                           fonte_quantita_attesa, quantita, qta_operativa, uom_operativa_id)
                   SELECT $1, a.id, 'AGGIUNTA', 1, 'UNA_TANTUM', 'FISSA', 1, 1, a.uom_id
                     FROM catalogo.articoli a WHERE a.id = (SELECT kit FROM _a)
                   RETURNING id$q$, f.tab_righe, f.fk_testata)
               INTO v_riga USING f.testata_id;
        ELSE
            EXECUTE format(
                $q$INSERT INTO vendite.%I (%I, articolo_id, descrizione, quantita, qta_operativa,
                                           uom_operativa_id, prezzo_unitario, iva_id)
                   SELECT $1, a.id, 'Kit pgTAP', 1, 1, a.uom_id, 1, $2
                     FROM catalogo.articoli a WHERE a.id = (SELECT kit FROM _a)
                   RETURNING id$q$, f.tab_righe, f.fk_testata)
               INTO v_riga USING f.testata_id, v_iva;
        END IF;
        UPDATE _f SET riga_id = v_riga WHERE n = f.n;

        EXECUTE format(
            $q$INSERT INTO vendite.%I (%I, articolo_componente_id, componente_id, coeff_qta_snapshot,
                                       quantita, uom_operativa_id, prezzo_unitario, origine_prezzo, ordine)
               SELECT $1, ac.id, ac.componente_id, 1, 1, a.uom_id, 10, 'MANUALE',
                      CASE WHEN ac.obbligatorio THEN 1 ELSE 2 END
                 FROM catalogo.articoli_componenti ac
                 JOIN catalogo.articoli a ON a.id = ac.componente_id
                WHERE ac.prodotto_id = (SELECT kit FROM _a)$q$, f.tab_comp, f.fk_riga)
           USING v_riga;
    END LOOP;
END
$righe$;

-- ============================================================
-- HELPER
-- ============================================================
-- Scopo: esegue un'istruzione su un componente (O obbligatorio, F facoltativo) di
--   una famiglia e la annulla sempre. Rende il codice dell'errore, oppure quante
--   righe ha toccato. Con p_attesa il componente e' prima messo in attesa.
--   In p_sql: %1$s tabella dei componenti, %2$s id del componente.
CREATE FUNCTION pg_temp.esito(p_n int, p_quale text, p_sql text, p_attesa boolean DEFAULT false)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE
    f       _f%ROWTYPE;
    v_id    bigint;
    v_righe bigint;
    v_cod   text;
    v_msg   text;
BEGIN
    SELECT * INTO STRICT f FROM _f WHERE n = p_n;
    EXECUTE format('SELECT id FROM vendite.%I WHERE %I = $1 AND componente_id = $2', f.tab_comp, f.fk_riga)
       INTO STRICT v_id
      USING f.riga_id, (SELECT CASE p_quale WHEN 'O' THEN obb ELSE fac END FROM _a);
    BEGIN
        IF p_attesa THEN
            EXECUTE format($q$UPDATE vendite.%I SET stato_approvazione_prezzo = 'PENDING' WHERE id = $1$q$, f.tab_comp)
              USING v_id;
        END IF;
        EXECUTE format(p_sql, 'vendite.' || f.tab_comp, v_id);
        GET DIAGNOSTICS v_righe = ROW_COUNT;
        RAISE EXCEPTION USING ERRCODE = 'ZZ001', MESSAGE = v_righe::text;
    EXCEPTION
        WHEN SQLSTATE 'ZZ001' THEN
            GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
            RETURN 'righe ' || v_msg;
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
            RETURN coalesce(nullif(v_cod, ''), SQLSTATE);
    END;
END
$fx$;

-- Le colonne di struttura e un cambio per ciascuna.
CREATE TEMP TABLE _c (colonna text PRIMARY KEY, espressione text);
INSERT INTO _c VALUES
    ('prezzo_unitario',         'prezzo_unitario + 1'),
    ('quantita',                'quantita + 1'),
    ('coeff_qta_snapshot',      'coeff_qta_snapshot + 1'),
    ('iva_id',                  '(SELECT max(i.id) FROM config.iva i WHERE i.attivo)'),
    ('qta_operativa',           'coalesce(qta_operativa, 0) + 1'),
    ('factor_to_base',          'coalesce(factor_to_base, 0) + 1'),
    ('origine_prezzo',          $$'CATEGORIA'$$),
    ('listino_versione_id',     '(SELECT versione_id FROM _l)'),
    ('listino_riga_id',         '(SELECT riga_id FROM _l)'),
    ('prezzo_resolver_context', $${"pgtap": 1}$$),
    ('ordine',                  'ordine + 7'),
    ('attivo',                  'false');
UPDATE _c SET espressione = quote_literal(espressione) || '::jsonb' WHERE colonna = 'prezzo_resolver_context';

-- ============================================================
-- 1-4) Il prezzo in attesa
-- ============================================================
SELECT is(
    (SELECT string_agg(f.famiglia || '.' || c.colonna || '=' || e.esito, ', ' ORDER BY f.n, c.colonna)
       FROM _f f CROSS JOIN _c c
       CROSS JOIN LATERAL (SELECT pg_temp.esito(f.n, 'F', 'UPDATE %1$s SET ' || c.colonna || ' = '
                                  || c.espressione || ' WHERE id = %2$s', true) AS esito) e
      WHERE e.esito <> 'E_COMPONENTE_PREZZO_PENDENTE'),
    NULL,
    '1) in attesa di prezzo ogni colonna di struttura e'' ferma, provenienza compresa, sulle cinque famiglie');

SELECT is(
    (SELECT count(*)::int
       FROM _f f CROSS JOIN _c c
      WHERE pg_temp.esito(f.n, 'F', 'UPDATE %1$s SET ' || c.colonna || ' = '
                          || c.espressione || ' WHERE id = %2$s') = 'E_COMPONENTE_PREZZO_PENDENTE'),
    0,
    '2) controllo: fuori dall''attesa il guard tace sulle stesse colonne');

SELECT is(
    (SELECT string_agg(pg_temp.esito(f.n, 'F',
                $$UPDATE %1$s SET stato_approvazione_prezzo = 'APPROVED', pratica_approvazione_prezzo_id = NULL,
                                  meta = '{"pgtap": 1}' WHERE id = %2$s$$, true), ', ' ORDER BY f.n)
       FROM _f f),
    'righe 1, righe 1, righe 1, righe 1, righe 1',
    '3) in attesa passano l''esito, la pratica e meta');

SELECT is(
    (SELECT string_agg(pg_temp.esito(f.n, 'F',
                $$UPDATE %1$s SET stato_approvazione_prezzo = 'APPROVED', prezzo_unitario = 1
                   WHERE id = %2$s$$, true), ', ' ORDER BY f.n)
       FROM _f f),
    concat_ws(', ', 'E_COMPONENTE_PREZZO_PENDENTE', 'E_COMPONENTE_PREZZO_PENDENTE', 'E_COMPONENTE_PREZZO_PENDENTE',
                    'E_COMPONENTE_PREZZO_PENDENTE', 'E_COMPONENTE_PREZZO_PENDENTE'),
    '4) l''esito non si mescola a una modifica del prezzo');

-- ============================================================
-- 5-9) L'obbligatorio
-- ============================================================
SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.esito(f.n, 'O', 'UPDATE %1$s SET attivo = false WHERE id = %2$s'), ', ')
       FROM _f f),
    'E_DOC_COMPONENTE_OBBLIGATORIO',
    '5) un obbligatorio non si spegne, sulle cinque famiglie');

SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.esito(f.n, 'O', 'DELETE FROM %1$s WHERE id = %2$s'), ', ')
       FROM _f f),
    'E_DOC_COMPONENTE_OBBLIGATORIO',
    '6) un obbligatorio non si cancella da solo, sulle cinque famiglie');

SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.esito(f.n, 'F', 'DELETE FROM %1$s WHERE id = %2$s'), ', ')
       FROM _f f),
    'righe 1',
    '7) un facoltativo si cancella');

SELECT is(
    (SELECT string_agg(DISTINCT pg_temp.esito(f.n, 'O', 'UPDATE %1$s SET attivo = false WHERE id = %2$s', true), ', ')
       FROM _f f),
    'E_DOC_COMPONENTE_OBBLIGATORIO',
    '8) un obbligatorio in attesa: parla la regola che vale sempre, sulle cinque famiglie');

-- La cascata: si cancella la riga del kit, e i componenti se ne vanno con lei.
CREATE FUNCTION pg_temp.cancella_riga(p_n int) RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE
    f       _f%ROWTYPE;
    v_righe bigint;
    v_resto bigint;
    v_cod   text;
BEGIN
    SELECT * INTO STRICT f FROM _f WHERE n = p_n;
    EXECUTE format('DELETE FROM vendite.%I WHERE id = $1', f.tab_righe) USING f.riga_id;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    EXECUTE format('SELECT count(*) FROM vendite.%I WHERE %I = $1', f.tab_comp, f.fk_riga)
       INTO v_resto USING f.riga_id;
    RETURN v_righe || '/' || v_resto;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
    RETURN coalesce(nullif(v_cod, ''), SQLSTATE) || ' ' || SQLERRM;
END
$fx$;

SELECT is(
    (SELECT string_agg(pg_temp.cancella_riga(f.n), ', ' ORDER BY f.n) FROM _f f),
    '1/0, 1/0, 1/0, 1/0, 1/0',
    '9) la riga del kit si cancella coi suoi componenti, obbligatorio compreso');

-- ============================================================
-- 10-13) La forma
-- ============================================================
SELECT is(
    (SELECT string_agg(c.relname || ':' || encode(t.tgargs, 'escape'), ' ' ORDER BY c.relname COLLATE "C")
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE t.tgfoid = 'script.trgfn_righe_guard_pending()'::regprocedure
        AND t.tgnargs = 2),
    concat_ws(' ',
        'contratti_righe_componenti:riga_contratto_id\000COMPONENTE\000',
        'ddt_righe_componenti:riga_ddt_id\000COMPONENTE\000',
        'offerte_commerciali_eccezioni_componenti:eccezione_offerta_id\000COMPONENTE\000',
        'ordini_righe_componenti:riga_ordine_id\000COMPONENTE\000',
        'preventivi_righe_componenti:riga_preventivo_id\000COMPONENTE\000'),
    '10) il guard del prezzo in attesa sulle cinque tabelle, con la loro colonna e COMPONENTE');

-- tgtype: 1 ROW, 2 BEFORE, 8 DELETE, 16 UPDATE -> 27.
SELECT is(
    (SELECT string_agg(concat_ws(':', encode(t.tgargs, 'escape'), t.tgtype, a.attname), ' ' ORDER BY c.relname COLLATE "C")
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
       JOIN pg_catalog.pg_attribute a ON a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr)
      WHERE t.tgfoid = 'script.trgfn_componenti_guard_obbligatorio()'::regprocedure),
    concat_ws(' ',
        'CONTRATTO\000riga_contratto_id\000:27:attivo',
        'DDT_VENDITA\000riga_ddt_id\000:27:attivo',
        'OFFERTA_COMMERCIALE\000eccezione_offerta_id\000:27:attivo',
        'ORDINE_VENDITA\000riga_ordine_id\000:27:attivo',
        'PREVENTIVO\000riga_preventivo_id\000:27:attivo'),
    '11) il guard dell''obbligatorio sulle cinque tabelle, BEFORE DELETE e UPDATE OF attivo');

CREATE TEMP TABLE _montaggio (id int, stato_approvazione_prezzo config.stato_approvazione_prezzo);
CREATE TRIGGER trg_montaggio_a10_guard_pending_upd BEFORE UPDATE ON _montaggio
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_righe_guard_pending('id', 'SBAGLIATO');
INSERT INTO _montaggio VALUES (1, NULL);
CREATE FUNCTION pg_temp.montaggio() RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v_cod text;
BEGIN
    UPDATE _montaggio SET id = 2;
    RETURN 'NESSUN ERRORE';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_cod = CONSTRAINT_NAME;
    RETURN v_cod;
END
$fx$;
SELECT is(pg_temp.montaggio(), 'E_TRIGGER_ARGOMENTI_INVALIDI',
    '12) un secondo argomento sconosciuto e'' un errore di montaggio, anche fuori dall''attesa');

SELECT is(
    (SELECT string_agg(c.relname || ':' || t.tgname, ', ' ORDER BY c.relname, t.tgname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
       JOIN pg_catalog.pg_proc p ON p.oid = t.tgfoid
      WHERE NOT t.tgisinternal
        AND t.tgrelid IN ('vendite.preventivi_righe_componenti'::regclass,
                          'vendite.ordini_righe_componenti'::regclass,
                          'vendite.ddt_righe_componenti'::regclass,
                          'vendite.contratti_righe_componenti'::regclass,
                          'vendite.offerte_commerciali_eccezioni'::regclass,
                          'vendite.offerte_commerciali_eccezioni_componenti'::regclass)
        -- Audit e tx_id sono generati: il nome lo decide il framework.
        AND p.proname NOT IN ('trgfn_audit_data_user_generic', 'trgfn_tx_id_managed')
        AND NOT starts_with(t.tgname::text, 'trg_' || c.relname || '_')),
    NULL,
    '13) ogni trigger scritto a mano porta il nome intero della tabella: la fase ordina');

SELECT * FROM finish();
ROLLBACK;
