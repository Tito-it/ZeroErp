-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: le liste che mescolano piu' tipi di documento portano di che
--       ordinarsi per numero (20261225-22 … -33, 20261226-49 e -50)
--       Brief: brief-db-progressivo-numerico-sui-documenti §9, F4 (D-PN-7, D-PN-10, D-PN-11).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - Situazione aperta, Backlog e i loro rami portano anno, serie e progressivo
--     del documento della riga; vuoti dove il documento non ha un registro;
--   - nei gruppi della competenza le tre colonne parlano di cio' che
--     `riferimento` nomina: del documento se il testo e' il suo numero, della
--     commessa se il testo ripiega sul suo codice;
--   - le righe di una commessa ordinano l'«Origine» per tipo, poi per anno, serie e
--     progressivo, poi per il testo; chi non ha un numero in fondo nei due versi;
--   - le segnalazioni di un lotto ordinano il «Riferimento» allo stesso modo; chi non
--     ce l'ha (la critica del giro) in TESTA nei due versi;
--   - nessuna riga in piu' per le colonne nuove.
-- ------------------------------------------------------------
-- Elenco test (plan 17):
--  1) ogni vista ha le tre colonne, coi tipi del documento
--  2) le viste restano security_invoker
--  3) ⭐ ogni famiglia numerata su un registro che ha una pagina e' letta da
--     fn_get_documento_progressivo, che serve i gruppi e le righe di commessa
--  4) fatturazione: la bolla e il suo ordine, una riga ciascuno
--  5) fatturazione: la commessa ha anno e progressivo, la serie vuota
--  6) fatturazione: un preventivo numerato ha le tre colonne vuote
--  7) situazione aperta: l'ordine in bozza
--  8) backlog: il reso da riconsegnare
--  9) ⭐ gruppi: ogni documento di registro porta la SUA terna, non quella della commessa
-- 10) ⭐ gruppi: il preventivo nomina il suo numero, e la terna e' vuota (non quella
--     della commessa)
-- 11) gruppi: senza un documento da nominare il testo e' il codice della
--     commessa, e la terna e' la sua
-- 12) gruppi: una riga per gruppo
-- 13) ⭐ righe di una commessa, in su: 9 prima di 10, l'ordine numerato da fuori dopo
--     gli altri ordini, poi il preventivo, la riga senza numero in fondo
-- 14) ⭐ ...e in giu': rovesciate, ma l'ordine numerato da fuori resta dopo gli altri
--     ordini e la riga senza numero in fondo
-- 15) ⭐ fn_get_gruppo_fatturabile_riferimento dice cio' che dice la vista dei gruppi:
--     tipo, riferimento e terna, per tutti e cinque i gruppi
-- 16) ⭐ segnalazioni di un lotto, in su: la critica del giro in testa, 9 prima di 10,
--     l'ordine numerato da fuori dopo gli altri ordini, la chiave storta in fondo
-- 17) ⭐ ...e in giu': rovesciate, con il giro in testa e la chiave storta in fondo
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP progressivo miste');

SELECT plan(17);

-- ============================================================
-- 1-3) La forma
-- ============================================================
CREATE TEMP TABLE _attese (vista regclass, colonna text, tipo text) ON COMMIT DROP;
INSERT INTO _attese
SELECT ('vendite.' || v.vista)::regclass, v.prefisso || c.colonna, c.tipo
  FROM (VALUES
    ('vw_dash_fatturazione_preventivi', ''),
    ('vw_dash_fatturazione_ordini',     ''),
    ('vw_dash_fatturazione_offerte',    ''),
    ('vw_dash_fatturazione_contratti',  ''),
    ('vw_dash_fatturazione_commesse',   ''),
    ('vw_dash_fatturazione_ddt',        ''),
    ('vw_dash_fatturazione_documenti',  ''),
    ('vw_dash_aperto_documenti',        ''),
    ('vw_dash_backlog_documenti',       ''),
    ('vw_dash_competenza_gruppi',       'riferimento_')
  ) AS v(vista, prefisso)
  CROSS JOIN (VALUES
    ('anno', 'smallint'), ('serie', 'character varying(8)'), ('progressivo', 'bigint')
  ) AS c(colonna, tipo);

SELECT is(
    (SELECT string_agg(a.vista::oid::regclass::text || '.' || a.colonna, ', ' ORDER BY a.vista::oid, a.colonna)
       FROM _attese a
      WHERE NOT EXISTS (
            SELECT 1 FROM pg_catalog.pg_attribute t
             WHERE t.attrelid = a.vista AND t.attname = a.colonna AND NOT t.attisdropped
               AND pg_catalog.format_type(t.atttypid, t.atttypmod) = a.tipo)),
    NULL,
    '1) Ogni vista delle liste miste porta anno, serie e progressivo, coi tipi del documento');

SELECT is(
    (SELECT count(*)::int
       FROM (SELECT DISTINCT a.vista FROM _attese a) x
       JOIN pg_catalog.pg_class c ON c.oid = x.vista
      WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_options_to_table(c.reloptions) o
                         WHERE o.option_name = 'security_invoker' AND o.option_value IN ('on', 'true'))),
    0,
    '2) Le viste restano security_invoker: chi legge vede il suo perimetro');

-- Una famiglia nuova sul registro, con una pagina, che la funzione non legge avrebbe
-- la terna vuota senza un errore: qui si vede.
SELECT is(
    (SELECT string_agg(f.codice_interno, ', ' ORDER BY f.codice_interno)
       FROM vendite.famiglie_documento f
       JOIN config.sorgenti s ON s.codice_interno = f.codice_interno
      WHERE f.attivo AND s.attivo AND s.apribile
        AND NOT EXISTS (
            SELECT 1 FROM pg_catalog.pg_depend d
             WHERE d.classid = 'pg_catalog.pg_proc'::regclass
               AND d.objid = (SELECT p.oid FROM pg_catalog.pg_proc p
                               WHERE p.pronamespace = 'vendite'::regnamespace
                                 AND p.proname = 'fn_get_documento_progressivo')
               AND d.refclassid = 'pg_catalog.pg_class'::regclass
               AND d.refobjid = s.target_table::oid)),
    NULL,
    '3) fn_get_documento_progressivo legge ogni famiglia di registro che ha una pagina');

-- ============================================================
-- Il mondo: un ordine evaso da una bolla, il suo reso, un ordine in bozza, un
-- preventivo, una commessa con una riga per ciascuno di loro e un consumo
-- ============================================================
-- ⚠️ I contatori si portano a punti DIVERSI (ordine 4, bolla 3, commessa 2, reso 1):
--   con tutti i progressivi a 1 la terna di un documento e quella di un altro
--   sarebbero uguali, e i casi 9-11 verdi anche scambiandole. Lo asserisce il 9.
CREATE TEMP TABLE _o AS
SELECT ordine_id
  FROM dbops.fn_pgtap_crea_ordine('progressivo miste', 'DRAFT', (SELECT billing_account_id FROM _m));

CREATE TEMP TABLE _prima AS
SELECT i, b.ddt_id
  FROM generate_series(1, 2) i,
       LATERAL dbops.fn_pgtap_crea_ddt_da_ordine('progressivo miste ' || i, 'CONSEGNATO',
           (SELECT billing_account_id FROM _m), 1, 10) b;

-- ⚠️ Trigger CONSEGNATO: una bolla di un ordine che si fattura alla conferma non sta
--   nella vista della fatturazione (la fattura l'ordine).
CREATE TEMP TABLE _d AS
SELECT b.ddt_id, b.ddt_uid, b.ordine_id, b.ordine_uid
  FROM dbops.fn_pgtap_crea_ddt_da_ordine('progressivo miste', 'CONSEGNATO',
           (SELECT billing_account_id FROM _m), 3, 10,
           dbops.fn_pgtap_crea_articolo('PGTAP-PROGR-MISTE', false),
           p_fatturazione_trigger => 'CONSEGNATO') b;

CREATE TEMP TABLE _r AS
SELECT reso_id, reso_uid
  FROM dbops.fn_pgtap_crea_reso('progressivo miste', (SELECT ddt_id FROM _d), 1, 'RESO_PER_RICONSEGNA');

CREATE TEMP TABLE _p AS
SELECT preventivo_id, preventivo_uid
  FROM dbops.fn_pgtap_crea_preventivo_con_righe('progressivo miste', 'EMESSO');

CREATE TEMP TABLE _c_prima AS
SELECT commessa_id
  FROM dbops.fn_pgtap_crea_commessa('progressivo miste prima', NULL, (SELECT billing_account_id FROM _m));

CREATE TEMP TABLE _c AS
SELECT commessa_id
  FROM dbops.fn_pgtap_crea_commessa('progressivo miste', NULL, (SELECT billing_account_id FROM _m),
                                    p_con_attivita => true);

CREATE TEMP TABLE _righe AS
SELECT s.tipo, a.attivita_id
  FROM (VALUES
         ('ORDINE_VENDITA', (SELECT ordine_uid::text FROM _d)),
         ('DDT_VENDITA',    (SELECT ddt_uid::text FROM _d)),
         ('RESO_VENDITA',   (SELECT reso_uid::text FROM _r)),
         ('PREVENTIVO',     (SELECT preventivo_uid::text FROM _p))
       ) AS s(tipo, chiave)
  CROSS JOIN LATERAL dbops.fn_pgtap_crea_commessa_attivita(
         (SELECT commessa_id FROM _c), p_sorgente_codice => s.tipo::varchar, p_sorgente_chiave => s.chiave) a;

-- ============================================================
-- 4-8) Fatturazione, Situazione aperta, Backlog
-- ============================================================
SELECT is(
    (SELECT string_agg(ROW(v.area, v.anno, v.serie, v.progressivo)::text, ' + ' ORDER BY v.area)
       FROM vendite.vw_dash_fatturazione_documenti v
      WHERE (v.area = 'DDT_VENDITA'    AND v.documento_id = (SELECT ddt_id FROM _d))
         OR (v.area = 'ORDINE_VENDITA' AND v.documento_id = (SELECT ordine_id FROM _d))),
    (SELECT ROW('DDT_VENDITA', d.anno, d.serie, d.progressivo)::text || ' + '
            || ROW('ORDINE_VENDITA', o.anno, o.serie, o.progressivo)::text
       FROM vendite.ddt d, vendite.ordini o
      WHERE d.id = (SELECT ddt_id FROM _d) AND o.id = (SELECT ordine_id FROM _d)
        AND num_nulls(d.anno, d.progressivo, o.anno, o.progressivo) = 0),
    '4) Fatturazione: bolla e ordine portano la loro terna, una riga ciascuno');

SELECT is(
    (SELECT string_agg(ROW(v.anno, v.serie, v.progressivo)::text, ' + ')
       FROM vendite.vw_dash_fatturazione_documenti v
      WHERE v.area = 'COMMESSA' AND v.documento_id = (SELECT commessa_id FROM _c)),
    (SELECT ROW(c.anno, NULL::varchar, c.progressivo)::text
       FROM vendite.commesse c
      WHERE c.id = (SELECT commessa_id FROM _c) AND num_nulls(c.anno, c.progressivo) = 0),
    '5) Fatturazione: la commessa porta anno e progressivo, senza serie');

SELECT is(
    (SELECT ROW(v.codice, num_nonnulls(v.anno, v.serie, v.progressivo))::text
       FROM vendite.vw_dash_fatturazione_documenti v
      WHERE v.area = 'PREVENTIVO' AND v.documento_id = (SELECT preventivo_id FROM _p)),
    (SELECT ROW(p.numero, 0)::text FROM vendite.preventivi p
      WHERE p.id = (SELECT preventivo_id FROM _p) AND p.numero IS NOT NULL),
    '6) Fatturazione: il preventivo ha il numero e le tre colonne vuote');

SELECT is(
    (SELECT ROW(v.anno, v.serie, v.progressivo)::text
       FROM vendite.vw_dash_aperto_documenti v
      WHERE v.area = 'ORDINE_VENDITA' AND v.documento_id = (SELECT ordine_id FROM _o)),
    (SELECT ROW(o.anno, o.serie, o.progressivo)::text FROM vendite.ordini o
      WHERE o.id = (SELECT ordine_id FROM _o) AND num_nulls(o.anno, o.progressivo) = 0),
    '7) Situazione aperta: l''ordine in bozza porta la sua terna');

SELECT is(
    (SELECT string_agg(ROW(v.anno, v.serie, v.progressivo)::text, ' + ')
       FROM vendite.vw_dash_backlog_documenti v
      WHERE v.area = 'RESO_VENDITA' AND v.documento_id = (SELECT reso_id FROM _r)),
    (SELECT ROW(r.anno, NULL::varchar, r.progressivo)::text FROM vendite.resi r
      WHERE r.id = (SELECT reso_id FROM _r) AND num_nulls(r.anno, r.progressivo) = 0),
    '8) Backlog: il reso da riconsegnare porta anno e progressivo, in una riga');

-- ============================================================
-- 9-12) I gruppi della competenza: la terna segue il riferimento
-- ============================================================
CREATE TEMP TABLE _g AS
SELECT v.tipo_gruppo, v.gruppo_key, v.riferimento,
       ROW(v.riferimento_anno, v.riferimento_serie, v.riferimento_progressivo)::text AS terna
  FROM vendite.vw_dash_competenza_gruppi v
 WHERE v.commessa_id = (SELECT commessa_id FROM _c);

SELECT is(
    (SELECT string_agg(ROW(g.tipo_gruppo, g.riferimento, g.terna)::text, ' + ' ORDER BY g.tipo_gruppo)
       FROM _g g WHERE g.tipo_gruppo IN ('ORDINE_VENDITA', 'DDT_VENDITA', 'RESO_VENDITA')),
    (SELECT string_agg(ROW(x.tipo, x.numero, x.terna)::text, ' + ' ORDER BY x.tipo)
       FROM (SELECT 'DDT_VENDITA' AS tipo, d.numero::text, ROW(d.anno, d.serie, d.progressivo)::text AS terna
               FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _d) AND d.progressivo IS NOT NULL
             UNION ALL
             SELECT 'ORDINE_VENDITA', o.numero::text, ROW(o.anno, o.serie, o.progressivo)::text
               FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _d) AND o.progressivo IS NOT NULL
             UNION ALL
             SELECT 'RESO_VENDITA', r.numero::text, ROW(r.anno, NULL::varchar, r.progressivo)::text
               FROM vendite.resi r WHERE r.id = (SELECT reso_id FROM _r) AND r.progressivo IS NOT NULL) x
      WHERE (SELECT count(DISTINCT n.p)
               FROM (SELECT d.progressivo AS p FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM _d)
                     UNION ALL SELECT o.progressivo FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _d)
                     UNION ALL SELECT r.progressivo FROM vendite.resi r WHERE r.id = (SELECT reso_id FROM _r)
                     UNION ALL SELECT c.progressivo FROM vendite.commesse c WHERE c.id = (SELECT commessa_id FROM _c)) n) = 4),
    '9) Gruppi: ordine, bolla e reso portano la terna del documento che il riferimento nomina');

SELECT is(
    (SELECT ROW(g.riferimento, g.terna)::text FROM _g g WHERE g.tipo_gruppo = 'PREVENTIVO'),
    (SELECT ROW(p.numero, ROW(NULL::smallint, NULL::varchar, NULL::bigint)::text)::text
       FROM vendite.preventivi p WHERE p.id = (SELECT preventivo_id FROM _p) AND p.numero IS NOT NULL),
    '10) Gruppi: il preventivo ha la terna vuota, non quella della commessa');

SELECT is(
    (SELECT ROW(g.riferimento, g.terna)::text FROM _g g WHERE g.tipo_gruppo = 'ATTIVITA_CONSUMI'),
    (SELECT ROW(c.codice, ROW(c.anno, NULL::varchar, c.progressivo)::text)::text
       FROM vendite.commesse c
      WHERE c.id = (SELECT commessa_id FROM _c) AND num_nulls(c.anno, c.progressivo) = 0),
    '11) Gruppi: quando il testo ripiega sul codice della commessa, la terna e'' della commessa');

SELECT is(
    (SELECT ROW(count(*), count(DISTINCT g.gruppo_key))::text FROM _g g),
    '(5,5)',
    '12) Gruppi: una riga per gruppo, nessun raddoppio');

-- ============================================================
-- 13/14) Le righe di una commessa, ordinate per «Origine»
-- ============================================================
-- Una seconda azienda: il suo registro degli ordini non ha ancora numerato, e le
-- cifre si possono ancora scegliere (una sola, poi due).
CREATE TEMP TABLE _az2 AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az2)); END $ctx$;
CREATE TEMP TABLE _m2 AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP progressivo origine');

UPDATE vendite.registri_fatturazione r SET lunghezza_numero = 1
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m2);

CREATE TEMP TABLE _o2 (nascita integer, ordine_id bigint, ordine_uid uuid) ON COMMIT DROP;
INSERT INTO _o2
SELECT i, x.ordine_id, x.ordine_uid
  FROM generate_series(1, 9) i,
       LATERAL dbops.fn_pgtap_crea_ordine('progr origine ' || i, 'DRAFT', (SELECT billing_account_id FROM _m2)) x;

UPDATE vendite.registri_fatturazione r SET lunghezza_numero = 2
 WHERE r.famiglia_documento = 'ORDINE_VENDITA'
   AND r.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM _m2);

INSERT INTO _o2
SELECT 10, x.ordine_id, x.ordine_uid
  FROM dbops.fn_pgtap_crea_ordine('progr origine 10', 'DRAFT', (SELECT billing_account_id FROM _m2)) x;

-- Un ordine col numero scritto da fuori: non ha progressivo, e per testo sarebbe il primo.
WITH x AS (
    INSERT INTO vendite.ordini (soggetto_ruolo_id, billing_account_id, utility_id, valuta_id,
                                emittente_fiscale_id, numero)
    SELECT o.soggetto_ruolo_id, o.billing_account_id, o.utility_id, o.valuta_id,
           o.emittente_fiscale_id, '0-DA-FUORI'
      FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM _o2 WHERE nascita = 1)
    RETURNING id, uid)
INSERT INTO _o2 SELECT 0, x.id, x.uid FROM x;

CREATE TEMP TABLE _p2 AS
SELECT preventivo_uid FROM dbops.fn_pgtap_crea_preventivo_con_righe('progr origine', 'EMESSO');

CREATE TEMP TABLE _c2 AS
SELECT commessa_id
  FROM dbops.fn_pgtap_crea_commessa('progr origine', NULL, (SELECT billing_account_id FROM _m2));

-- ⚠️ L'ordine di nascita delle righe non e' quello atteso: lo spareggio per id non
--   deve poter fare verde il test al posto dell'ordinamento.
CREATE TEMP TABLE _r2 (nome text, attivita_id bigint) ON COMMIT DROP;
INSERT INTO _r2 SELECT 'consumo', a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM _c2)) a;
INSERT INTO _r2 SELECT 'ordine da fuori', a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM _c2),
         p_sorgente_codice => 'ORDINE_VENDITA', p_sorgente_chiave => (SELECT ordine_uid::text FROM _o2 WHERE nascita = 0)) a;
INSERT INTO _r2 SELECT 'preventivo', a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM _c2),
         p_sorgente_codice => 'PREVENTIVO', p_sorgente_chiave => (SELECT preventivo_uid::text FROM _p2)) a;
INSERT INTO _r2 SELECT 'ordine 10', a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM _c2),
         p_sorgente_codice => 'ORDINE_VENDITA', p_sorgente_chiave => (SELECT ordine_uid::text FROM _o2 WHERE nascita = 10)) a;
INSERT INTO _r2 SELECT 'ordine 9', a.attivita_id
  FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM _c2),
         p_sorgente_codice => 'ORDINE_VENDITA', p_sorgente_chiave => (SELECT ordine_uid::text FROM _o2 WHERE nascita = 9)) a;

SELECT is(
    (SELECT array_agg(r.nome ORDER BY l.ordinality)
       FROM vendite.fn_list_commessa_attivita(p_commessa_id => (SELECT commessa_id FROM _c2),
                p_order_by => 'sorgente_documento_numero', p_order_dir => 'asc') WITH ORDINALITY l
       JOIN _r2 r ON r.attivita_id = l.id
      -- il caso esiste: per testo il decimo ordine verrebbe prima del nono
      WHERE (SELECT a.numero > b.numero FROM vendite.ordini a, vendite.ordini b
              WHERE a.id = (SELECT ordine_id FROM _o2 WHERE nascita = 9)
                AND b.id = (SELECT ordine_id FROM _o2 WHERE nascita = 10))),
    ARRAY['ordine 9', 'ordine 10', 'ordine da fuori', 'preventivo', 'consumo'],
    '13) Righe di commessa per origine: tipo, poi progressivo, la riga senza numero in fondo');

SELECT is(
    (SELECT array_agg(r.nome ORDER BY l.ordinality)
       FROM vendite.fn_list_commessa_attivita(p_commessa_id => (SELECT commessa_id FROM _c2),
                p_order_by => 'sorgente_documento_numero', p_order_dir => 'desc') WITH ORDINALITY l
       JOIN _r2 r ON r.attivita_id = l.id),
    ARRAY['preventivo', 'ordine 10', 'ordine 9', 'ordine da fuori', 'consumo'],
    '14) ...in giu'' si rovesciano, e la riga senza numero resta in fondo');

-- ============================================================
-- 15) La funzione del riferimento e la vista: una scala sola, scritta due volte
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;

SELECT is(
    (SELECT string_agg(ROW(r.tipo_gruppo, r.riferimento, ROW(r.anno, r.serie, r.progressivo)::text)::text, ' + ' ORDER BY g.gruppo_key)
       FROM _g g
      CROSS JOIN LATERAL vendite.fn_get_gruppo_fatturabile_riferimento(g.gruppo_key, (SELECT commessa_id FROM _c)) r),
    (SELECT string_agg(ROW(g.tipo_gruppo, g.riferimento, g.terna)::text, ' + ' ORDER BY g.gruppo_key)
       FROM _g g HAVING count(*) = 5),
    '15) Il riferimento di un gruppo: tipo, testo e terna come nella vista dei gruppi');

-- ============================================================
-- 16/17) Le segnalazioni di un lotto, ordinate per «Riferimento»
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az2)); END $ctx$;

CREATE TEMP TABLE _l2 AS SELECT l.lotto_id FROM dbops.fn_pgtap_crea_lotto('progr riferimento') l;

-- Gli stessi documenti dei casi 13 e 14, piu' la critica del giro e una chiave che non
-- si riconosce. ⚠️ Nascono in un ordine diverso da quello atteso: lo spareggio per id
-- non deve poter fare verde il test.
DO $log$
DECLARE
    v_nome   text;
    v_chiave vendite.fatturazione_lotti_log.gruppo_key%TYPE;
BEGIN
    FOR v_nome, v_chiave IN
        SELECT x.nome, x.chiave
          FROM (SELECT r.nome, l.gruppo_key AS chiave
                  FROM vendite.fn_list_commessa_attivita(p_commessa_id => (SELECT commessa_id FROM _c2)) l
                  JOIN _r2 r ON r.attivita_id = l.id
                UNION ALL SELECT 'giro', NULL
                UNION ALL SELECT 'chiave storta', '0-STORTA:x') x
         ORDER BY array_position(ARRAY['chiave storta', 'ordine 10', 'preventivo', 'ordine da fuori',
                                       'consumo', 'giro', 'ordine 9'], x.nome)
    LOOP
        PERFORM vendite.fn_log_pipeline_fase((SELECT lotto_id FROM _l2), NULL, v_nome, 'C',
            'progr riferimento', '{}'::jsonb, 'E_PULL_COMMESSA', v_chiave, (SELECT commessa_id FROM _c2));
    END LOOP;
END;
$log$;

SELECT is(
    (SELECT array_agg(l.fase ORDER BY l.ordinality)
       FROM vendite.fn_list_lotto_segnalazioni(p_lotto_id => (SELECT lotto_id FROM _l2),
                p_order_by => 'riferimento', p_order_dir => 'asc') WITH ORDINALITY l
      WHERE l.messaggio = 'progr riferimento'),
    ARRAY['giro', 'consumo', 'ordine 9', 'ordine 10', 'ordine da fuori', 'preventivo', 'chiave storta'],
    '16) Segnalazioni per riferimento: il giro in testa, poi tipo e progressivo');

SELECT is(
    (SELECT array_agg(l.fase ORDER BY l.ordinality)
       FROM vendite.fn_list_lotto_segnalazioni(p_lotto_id => (SELECT lotto_id FROM _l2),
                p_order_by => 'riferimento', p_order_dir => 'desc') WITH ORDINALITY l
      WHERE l.messaggio = 'progr riferimento'),
    ARRAY['giro', 'preventivo', 'ordine 10', 'ordine 9', 'ordine da fuori', 'consumo', 'chiave storta'],
    '17) ...in giu'' si rovesciano, e il giro resta in testa');

SELECT * FROM finish();

ROLLBACK;
