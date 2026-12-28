-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la prima meta' prova il ramo SENZA sessione (il
--   provisioning, il builder da owner): nessun operatore, quindi il legame
--   BA -> emittente lo scrive il BB e non il trigger z90. Il contesto
--   operatore si apre a meta' file, per il ramo con la sessione. La lettura
--   sotto la RLS (la rilettura a istruzione finita) la provano i builder
--   riscritti, che girano come zeroerp_app in centotrenta file, e il test
--   26-27 di script/test-fn-scrivi-riga-da-jsonb-v1 sul caso costruito.
-- pgTAP test per Zero ERP
--
-- Il billing account e il cliente:
--   anagrafiche.fn_crea_billing_account   (20261018-35)
--   anagrafiche.fn_crea_cliente           (20261018-36)
--   e i due builder che diventano involucri:
--   dbops.fn_pgtap_crea_cliente_ba        (20261018-37)
--   dbops.fn_pgtap_crea_cliente           (20261018-38)
--   Brief: brief-db-processi-accensione-per-ambiente (§5-ter.2, 2b-1 lotto 5).
--
-- ⭐ Il caso si COSTRUISCE: soggetti PG dal builder, un emittente nuovo, due
--   utility diverse (la coppia istanza/utility e' unica).
-- ⭐ L'istanza vuole un satellite al commit (vincolo DIFFERITO): le scritture
--   girano DEFERRED, e SET CONSTRAINTS ALL IMMEDIATE fa da commit.
--
-- Elenco test (plan 39):
--   forma
--    1) il BB del BA e' INVOKER
--    2) la madre del cliente e' INVOKER
--   il BB del BA, senza sessione
--    3) l'istanza nasce fittizia, del soggetto del ruolo
--    4) il BA: codice generato, fatturazione_ordini al DEFAULT (CONFERMATO)
--    5) il legame chiesto e' scritto, is_default = false
--    6) senza emittente chiesto e senza sessione: il legame alla predefinita
--       (dal 2026-11-26, 20261126-27: ogni BA nasce collegato)
--    7) un'istanza esistente: un secondo BA, per un'altra utility, sulla stessa
--    8) istanza esistente piu' i campi di una nuova: E_SCRIPT_CHIAMATA_NON_VALIDA
--    9) chiave estranea fra i campi del BA: E_CAMPO_NON_AMMESSO
--   10) chiave estranea fra i campi dell'istanza, col campo sul canale COLUMN
--   11) ruolo inesistente: E_SOGGETTO_RUOLO_NON_TROVATO
--   la madre del cliente
--   12) soggetto senza ruolo: ruolo CL, BA e istanza nuovi
--   13) senza stato nasce AT, attivazione alla data operativa
--   14) contatto e indirizzi obbligatori del ruolo
--   14-bis) ... e i vincoli differiti reggono (il commit)
--   15) un BA esistente: il cliente e' suo, l'istanza letta dal BA
--   16) uno stato indicato (PR) senza date: PR, nessuna attivazione
--   17) BA esistente piu' i campi di uno nuovo: E_SCRIPT_CHIAMATA_NON_VALIDA
--   18) ne' BA ne' utility: E_SCRIPT_CHIAMATA_NON_VALIDA
--   19) la fornitura fra i campi: E_CAMPO_NON_AMMESSO
--   20) un secondo cliente sullo stesso BA: uq_clienti_billing_account
--   con un operatore in sessione
--   21) il BB senza emittente chiesto: il legame lo scrive z90
--   22) un emittente chiesto diverso da quello di chi agisce: E_SCRIPT_CHIAMATA_NON_VALIDA
--   i builder
--   23) nessuno dei due scrive piu' le tabelle della catena a mano
--   24) ... e chiamano i BB
--   gli indirizzi del secondo cliente dello stesso soggetto (20261227-60)
--   25) chi e' gia' cliente: gli indirizzi vanno sulla fornitura che nasce, anche di un
--       tipo che il ruolo non ha; quelli del ruolo restano com'erano
--   26) ... e ognuna delle due forniture risolve il suo
--   27) con un'altra azienda, anche uguale a quello del ruolo: la fornitura ne ha uno suo
--   27-bis) tutte_le_forniture: su ogni fornitura con la stessa azienda, mai sul ruolo
--   27-ter) ... e mai su quella con un'altra azienda
--   27-ter-bis) ... e anche su un attivo con la chiusura gia' scritta, mai su un chiuso
--   27-quater) stessa azienda, stesso indirizzo del ruolo: niente sulla fornitura
--   27-quinquies) tutte_le_forniture malformata: E_SCRIPT_CHIAMATA_NON_VALIDA
--   28) un elemento con l'istanza: E_CAMPO_NON_AMMESSO, l'istanza la decide la madre
--   29) un'istanza esistente che ha gia' un altro indirizzo di quel tipo:
--       E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE, non un indirizzo perso
--   30) ... se e' lo stesso il cliente nasce e non si scrive niente
--   31) una seconda utility sull'istanza di un cliente non chiuso, con un altro indirizzo:
--       E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE, l'indirizzo dell'istanza varrebbe anche per lui
--   32) ... anche di un tipo che nessuno dei due aveva
--   33) ... passa con tutte_le_forniture, se e' uguale, o se l'altro cliente e' chiuso
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(39);


CREATE OR REPLACE FUNCTION pg_temp.colonna_errore(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_c text;
BEGIN
    EXECUTE p_sql;
    RETURN NULL;
EXCEPTION WHEN SQLSTATE 'P0001' THEN
    GET STACKED DIAGNOSTICS v_c = COLUMN_NAME;
    RETURN v_c;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.corpo(p regprocedure) RETURNS text
LANGUAGE sql AS $$
    SELECT regexp_replace(p2.prosrc, '--[^\n]*', '', 'g') FROM pg_proc p2 WHERE p2.oid = p
$$;

-- Il mondo, da owner e senza sessione.
CREATE TEMP TABLE t_m AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Cliente BA pgTAP')     AS s_ba,
       dbops.fn_pgtap_crea_soggetto_pg('Cliente madre pgTAP')  AS s_madre,
       -- Utility senza PDP: con il PDP il cliente lo rifiuta trgfn_clienti_sync_pdp.
       (SELECT u.id FROM config.utilities u WHERE NOT u.richiede_pdp ORDER BY u.id LIMIT 1)          AS u1,
       (SELECT u.id FROM config.utilities u WHERE NOT u.richiede_pdp ORDER BY u.id OFFSET 1 LIMIT 1) AS u2,
       (SELECT cc.id FROM anagrafiche.categorie_clienti cc ORDER BY cc.id LIMIT 1) AS cat,
       (SELECT t.id FROM config.tipi_contatti t ORDER BY t.id LIMIT 1) AS tipo_contatto_id;

CREATE TEMP TABLE t_ef AS SELECT * FROM dbops.fn_pgtap_crea_emittente('PGCLBA');

CREATE TEMP TABLE t_sr AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(m.s_ba, 'CL') AS sr_id FROM t_m m;

-- I tipi obbligatori del cliente, dalla matrice.
CREATE TEMP TABLE t_obbl AS
SELECT trti.tipo_indirizzo_id
  FROM config.tipi_ruolo_tipi_indirizzo trti
  JOIN config.tipi_ruoli tr ON tr.id = trti.tipo_ruolo_id
 WHERE tr.codice_interno = 'CL' AND trti.attivo AND trti.obbligatorio;

-- Il civico dell'istanza vera del caso 7 (un builder: prima della finestra).
CREATE TEMP TABLE t_civ AS
SELECT dbops.fn_pgtap_crea_indirizzo_dettaglio('crea cliente istanza vera') AS id;

-- ⚠️ DEFERRED dopo i builder: rimettono i vincoli IMMEDIATE.
SET CONSTRAINTS ALL DEFERRED;

-- Un BA senza legame (istanza nuova), un secondo sulla stessa istanza per
-- un'altra utility, e uno col legame chiesto su un'istanza sua.
-- ⚠️ Il secondo BA di un'istanza non chiede un emittente: il guard z95
--   (un'istanza ha i BA di una sola azienda) scatta all'INSERT, prima che il
--   BB scriva il legame. Senza sessione il primo BA risponde al default, e il
--   secondo pure: e' il caso che il modello ammette (limite dichiarato nel BB).
CREATE TEMP TABLE t_ba1 AS
SELECT b.*
  FROM t_m m, t_sr r,
       anagrafiche.fn_crea_billing_account(r.sr_id, m.u1, jsonb_build_object('categoria_cliente_id', m.cat)) b;

-- ⚠️ rev 2026-12-01 (brief-db-catena-istanze-pdp D-10): un'istanza FITTIZIA ha
--   billing account di una sola utility (E_ISTANZA_FITTIZIA_PIU_UTILITY), e il BB
--   fa nascere le istanze fittizie. Il secondo BA su un'istanza esistente si prova
--   su un'istanza vera: quella di t_ba0, che nasce dal BB e diventa vera col suo
--   civico. t_ba1 resta il caso 3 (l'istanza nasce fittizia).
CREATE TEMP TABLE t_ba0 AS
SELECT b.*
  FROM t_m m, t_sr r,
       anagrafiche.fn_crea_billing_account(r.sr_id, m.u1, jsonb_build_object('categoria_cliente_id', m.cat)) b;

UPDATE anagrafiche.istanze_utilities iu
   SET fittizia = false,
       indirizzo_dettaglio_id = (SELECT id FROM t_civ)
  FROM t_ba0 b0
 WHERE iu.id = b0.istanza_utility_id;

CREATE TEMP TABLE t_ba2 AS
SELECT b.*
  FROM t_m m, t_sr r, t_ba0 b0,
       anagrafiche.fn_crea_billing_account(
           r.sr_id, m.u2, jsonb_build_object('categoria_cliente_id', m.cat),
           p_istanza_utility_id := b0.istanza_utility_id) b;

CREATE TEMP TABLE t_bae AS
SELECT b.*
  FROM t_m m, t_sr r, t_ef e,
       anagrafiche.fn_crea_billing_account(
           r.sr_id, m.u1, jsonb_build_object('categoria_cliente_id', m.cat),
           p_emittente_soggetto_ruolo_id := e.soggetto_ruolo_id) b;

-- La madre: un soggetto senza ruolo, BA nuovo, contatto, un indirizzo.
CREATE TEMP TABLE t_c1 AS
SELECT c.*
  FROM t_m m,
       anagrafiche.fn_crea_cliente(
           p_soggetto_id     := m.s_madre,
           p_utility_id      := m.u1,
           p_billing_account := jsonb_build_object('categoria_cliente_id', m.cat),
           p_contatto        := jsonb_build_object('nominativo', 'Ufficio clienti',
                                                   'tipo_contatto_id', m.tipo_contatto_id),
           p_indirizzi       := jsonb_build_array(jsonb_build_object(
               'tipo_indirizzo_id',   (SELECT min(o.tipo_indirizzo_id) FROM t_obbl o),
               'indirizzo_libero',    'Via Clienti pgTAP 9',
               'stato_id',            1)
               -- rev 2026-10-18: la forma che il guard vuole per lo stato (Italia: comune e CAP)
               || (SELECT jsonb_strip_nulls(to_jsonb(frm)) FROM dbops.fn_pgtap_indirizzo_libero_forma(1) frm))) c;

-- La madre su un BA esistente (il secondo, che non ha cliente), stato PR.
CREATE TEMP TABLE t_c2 AS
SELECT c.*
  FROM t_m m, t_ba2 b,
       anagrafiche.fn_crea_cliente(
           p_soggetto_id        := m.s_ba,
           p_campi              := jsonb_build_object(
               'stato_cliente_id', (SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = 'PR')),
           p_billing_account_id := b.billing_account_id) c;

-- ============================================================
-- Forma
-- ============================================================
SELECT is(
    (SELECT p.prosecdef FROM pg_proc p
      WHERE p.oid = 'anagrafiche.fn_crea_billing_account(bigint, integer, jsonb, bigint, jsonb, bigint)'::regprocedure),
    false,
    '1. il BB del BA e'' INVOKER');

SELECT is(
    (SELECT p.prosecdef FROM pg_proc p
      WHERE p.oid = 'anagrafiche.fn_crea_cliente(uuid, integer, jsonb, jsonb, jsonb, jsonb, bigint, bigint, jsonb, bigint)'::regprocedure),
    false,
    '2. la madre del cliente e'' INVOKER');

-- ============================================================
-- Il BB del BA, senza sessione
-- ============================================================
SELECT is(
    (SELECT format('%s|%s', iu.fittizia, iu.soggetto_id = m.s_ba)
       FROM t_ba1 b JOIN anagrafiche.istanze_utilities iu ON iu.id = b.istanza_utility_id, t_m m),
    't|t',
    '3. l''istanza nasce fittizia, del soggetto del ruolo');

SELECT is(
    (SELECT format('%s|%s', NULLIF(btrim(ba.codice), '') IS NOT NULL, ba.fatturazione_ordini)
       FROM t_ba1 b JOIN anagrafiche.billing_account ba ON ba.id = b.billing_account_id),
    't|CONFERMATO',
    '4. il BA: codice generato, fatturazione_ordini al DEFAULT');

SELECT is(
    (SELECT format('%s|%s', efba.emittente_soggetto_ruolo_id = e.soggetto_ruolo_id, efba.is_default)
       FROM t_bae b
       JOIN anagrafiche.emittenti_fiscali_billing_account efba ON efba.billing_account_id = b.billing_account_id,
            t_ef e),
    't|f',
    '5. il legame chiesto e'' scritto, is_default = false');

-- ⭐ rev 2026-11-26 (brief-db-revisione-anagrafiche §24.5): ogni BA nasce
--   collegato; senza sessione, all'azienda predefinita. Prima: nessun legame.
SELECT is(
    (SELECT count(*)::int
       FROM t_ba1 b
       JOIN anagrafiche.emittenti_fiscali_billing_account efba ON efba.billing_account_id = b.billing_account_id
       JOIN anagrafiche.emittenti_fiscali_billing_account d    ON d.is_default
      WHERE efba.emittente_soggetto_ruolo_id = d.emittente_soggetto_ruolo_id),
    1,
    '6. senza emittente chiesto e senza sessione: il legame alla predefinita');

SELECT is(
    (SELECT format('%s|%s', b2.istanza_utility_id = b0.istanza_utility_id, ba.utility_id = m.u2)
       FROM t_ba0 b0, t_ba2 b2, t_m m, anagrafiche.billing_account ba
      WHERE ba.id = b2.billing_account_id),
    't|t',
    '7. un''istanza esistente: un secondo BA, per un''altra utility, sulla stessa');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_billing_account(
        (SELECT sr_id FROM t_sr), (SELECT u1 FROM t_m), '{}'::jsonb,
        (SELECT istanza_utility_id FROM t_ba1), '{"codice": "X"}'::jsonb)$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '8. istanza esistente piu'' i campi di una nuova: E_SCRIPT_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_billing_account(
        (SELECT sr_id FROM t_sr), (SELECT u1 FROM t_m), '{"utility_id": 1}'::jsonb)$$),
    'E_CAMPO_NON_AMMESSO',
    '9. chiave estranea fra i campi del BA: E_CAMPO_NON_AMMESSO');

SELECT is(
    pg_temp.colonna_errore($$SELECT * FROM anagrafiche.fn_crea_billing_account(
        (SELECT sr_id FROM t_sr), (SELECT u1 FROM t_m), '{}'::jsonb, NULL,
        '{"fittizia": false}'::jsonb)$$),
    'fittizia',
    '10. chiave estranea fra i campi dell''istanza, col campo sul canale COLUMN');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_billing_account(-1, 1)$$),
    'E_SOGGETTO_RUOLO_NON_TROVATO',
    '11. ruolo inesistente: E_SOGGETTO_RUOLO_NON_TROVATO');

-- ============================================================
-- La madre del cliente
-- ============================================================
SELECT is(
    (SELECT format('%s|%s|%s', tr.codice_interno, ba.istanza_utility_id = c.istanza_utility_id,
                   sr.soggetto_id = m.s_madre)
       FROM t_c1 c
       JOIN anagrafiche.soggetti_ruoli sr  ON sr.id = c.soggetto_ruolo_id
       JOIN config.tipi_ruoli tr           ON tr.id = sr.tipo_ruolo_id
       JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id, t_m m),
    'CL|t|t',
    '12. soggetto senza ruolo: ruolo CL, BA e istanza nuovi');

SELECT is(
    (SELECT format('%s|%s', sc.codice_interno, cl.data_attivazione = script.fn_data_operativa())
       FROM t_c1 c
       JOIN anagrafiche.clienti cl     ON cl.id = c.cliente_id
       JOIN config.stati_cliente sc    ON sc.id = cl.stato_cliente_id),
    'AT|t',
    '13. senza stato nasce AT, attivazione alla data operativa');

SELECT is(
    (SELECT format('%s|%s',
                   (SELECT string_agg(ct.nominativo, ',') FROM anagrafiche.contatti ct
                     WHERE ct.soggetto_ruolo_id = c.soggetto_ruolo_id),
                   (SELECT count(*) FROM t_obbl o
                     WHERE EXISTS (SELECT 1 FROM anagrafiche.indirizzi i
                                    WHERE i.soggetto_ruolo_id = c.soggetto_ruolo_id
                                      AND i.tipo_indirizzo_id = o.tipo_indirizzo_id))
                   = (SELECT count(*) FROM t_obbl))
       FROM t_c1 c),
    'Ufficio clienti|t',
    '14. contatto e indirizzi obbligatori del ruolo');

SELECT lives_ok($$SET CONSTRAINTS ALL IMMEDIATE$$,
                '14-bis. ... e i vincoli differiti reggono (il commit)');

SET CONSTRAINTS ALL DEFERRED;

-- ============================================================
-- Gli indirizzi del secondo cliente
-- ============================================================
-- p_tipo: un codice interno di config.tipi_indirizzi; p_via: il testo libero.
CREATE FUNCTION pg_temp.ind(p_tipo text, p_via text) RETURNS jsonb
LANGUAGE sql AS $f$
    SELECT jsonb_build_object('tipo_indirizzo_codice_interno', p_tipo,
                              'indirizzo_libero', p_via, 'stato_id', 1)
           || (SELECT jsonb_strip_nulls(to_jsonb(frm)) FROM dbops.fn_pgtap_indirizzo_libero_forma(1) frm)
$f$;
-- Gli indirizzi di un ruolo: «R» del ruolo, «I» di quell'istanza.
CREATE FUNCTION pg_temp.scritti(p_sr   anagrafiche.indirizzi.soggetto_ruolo_id%TYPE,
                                p_ist  anagrafiche.indirizzi.istanza_utility_id%TYPE) RETURNS text
LANGUAGE sql AS $f$
    SELECT string_agg(format('%s:%s:%s', CASE WHEN i.istanza_utility_id IS NULL THEN 'R' ELSE 'I' END,
                             ti.codice_interno, i.indirizzo_libero), ' ; '
                      ORDER BY i.istanza_utility_id NULLS FIRST, ti.codice_interno)
      FROM anagrafiche.indirizzi i JOIN config.tipi_indirizzi ti ON ti.id = i.tipo_indirizzo_id
     WHERE i.soggetto_ruolo_id = p_sr
       AND (i.istanza_utility_id IS NULL OR i.istanza_utility_id = p_ist)
$f$;

-- Il secondo cliente di s_madre, sull'altra utility: un'altra fatturazione, e un
-- tipo che il ruolo non ha.
CREATE TEMP TABLE t_c3 AS
SELECT c.*
  FROM t_m m,
       anagrafiche.fn_crea_cliente(
           p_soggetto_id     := m.s_madre,
           p_utility_id      := m.u2,
           p_billing_account := jsonb_build_object('categoria_cliente_id', m.cat),
           p_indirizzi       := jsonb_build_array(
               pg_temp.ind('FATT', 'Via Seconda fornitura pgTAP 1'),
               pg_temp.ind('POSTA', 'Via Posta pgTAP 3'))) c;
SELECT is(
    (SELECT pg_temp.scritti(c.soggetto_ruolo_id, c.istanza_utility_id) FROM t_c3 c),
    'R:FATT:Via Clienti pgTAP 9 ; I:FATT:Via Seconda fornitura pgTAP 1 ; I:POSTA:Via Posta pgTAP 3',
    '25. chi e'' gia'' cliente: i due indirizzi sulla fornitura nuova, il ruolo non cambia');

SELECT is(
    (SELECT string_agg(f.livello || ':' || i.indirizzo_libero, ' ; ' ORDER BY x.n)
       FROM (SELECT 1 AS n, c.* FROM t_c1 c UNION ALL SELECT 2, c.* FROM t_c3 c) x
      CROSS JOIN LATERAL script.fn_trova_indirizzo(x.soggetto_ruolo_id, x.istanza_utility_id, ARRAY['FATT']) f
       JOIN anagrafiche.indirizzi i ON i.id = f.indirizzo_id),
    'RUOLO:Via Clienti pgTAP 9 ; ISTANZA:Via Seconda fornitura pgTAP 1',
    '26. ... e ognuna delle due forniture risolve il suo');

-- Mario: cliente dell'azienda predefinita per u1, di un'altra azienda per u1, e poi
-- della predefinita per u2. p_ind: gli indirizzi, nessuna colonna dietro.
CREATE TEMP TABLE t_mario AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Cliente Mario pgTAP') AS s1,
       dbops.fn_pgtap_crea_soggetto_pg('Cliente Uguale pgTAP') AS s2;
-- ⚠️ Una seconda azienda: su un database vuoto la prima (t_ef) e' la predefinita, e
--   «un'altra azienda» sarebbe la stessa.
CREATE TEMP TABLE t_ef2 AS SELECT * FROM dbops.fn_pgtap_crea_emittente('PGCLB2');
SET CONSTRAINTS ALL DEFERRED;
CREATE FUNCTION pg_temp.cliente(p_sogg anagrafiche.soggetti.id%TYPE, p_utility config.utilities.id%TYPE,
                                p_ind jsonb, p_az anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE)
RETURNS TABLE(sr anagrafiche.clienti.soggetto_ruolo_id%TYPE, ist anagrafiche.clienti.istanza_utility_id%TYPE)
LANGUAGE sql AS $f$
    SELECT c.soggetto_ruolo_id, c.istanza_utility_id
      FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id := p_sogg, p_utility_id := p_utility, p_indirizzi := p_ind,
               p_billing_account := jsonb_build_object('categoria_cliente_id', (SELECT cat FROM t_m)),
               p_emittente_soggetto_ruolo_id := p_az) c
$f$;
CREATE TEMP TABLE t_g AS SELECT c.* FROM t_m m, t_mario s,
    pg_temp.cliente(s.s1, m.u1, jsonb_build_array(pg_temp.ind('FATT', 'Via Roma pgTAP 1')), NULL) c;
CREATE TEMP TABLE t_x AS SELECT c.* FROM t_m m, t_mario s, t_ef2 e,
    pg_temp.cliente(s.s1, m.u1, jsonb_build_array(pg_temp.ind('FATT', 'Via Roma pgTAP 1')), e.soggetto_ruolo_id) c;
SELECT is(
    (SELECT pg_temp.scritti(x.sr, x.ist) FROM t_x x),
    'R:FATT:Via Roma pgTAP 1 ; I:FATT:Via Roma pgTAP 1',
    '27. con un''altra azienda, uguale a quello del ruolo: la fornitura ne ha uno suo');

CREATE TEMP TABLE t_l AS SELECT c.* FROM t_m m, t_mario s,
    pg_temp.cliente(s.s1, m.u2, jsonb_build_array(
        pg_temp.ind('FATT', 'Via Milano pgTAP 2') || '{"tutte_le_forniture": true}',
        pg_temp.ind('POSTA', 'Via Posta pgTAP 4') || '{"tutte_le_forniture": false}'), NULL) c;
SELECT is(
    (SELECT pg_temp.scritti(l.sr, l.ist) || ' | ' || pg_temp.scritti(g.sr, g.ist) FROM t_l l, t_g g),
    'R:FATT:Via Roma pgTAP 1 ; I:FATT:Via Milano pgTAP 2 ; I:POSTA:Via Posta pgTAP 4'
    || ' | R:FATT:Via Roma pgTAP 1 ; I:FATT:Via Milano pgTAP 2',
    '27-bis. tutte_le_forniture: anche su quella che c''era; senza, solo sulla nuova; il ruolo non cambia');
SELECT is(
    (SELECT pg_temp.scritti(x.sr, x.ist) FROM t_x x),
    'R:FATT:Via Roma pgTAP 1 ; I:FATT:Via Roma pgTAP 1',
    '27-ter. ... e la fornitura con l''altra azienda non e'' toccata');

-- «Chiusa» la dice lo stato: un attivo con la chiusura futura si fattura ancora.
-- I builder prima, e poi i vincoli di nuovo DEFERRED.
CREATE TEMP TABLE t_chiusure_s AS
SELECT x.stato, dbops.fn_pgtap_crea_soggetto_pg('Cliente chiusura ' || x.stato || ' pgTAP') AS id
  FROM (VALUES ('AT'), ('CH')) AS x(stato);
SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE t_chiusure AS
SELECT x.stato, c.soggetto_ruolo_id AS sr, c.istanza_utility_id AS ist
  FROM t_m m, t_chiusure_s x,
       LATERAL anagrafiche.fn_crea_cliente(
           p_soggetto_id     := x.id,
           p_utility_id      := m.u1,
           p_campi           := jsonb_build_object(
               'stato_cliente_id', (SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = x.stato),
               'data_attivazione', script.fn_data_operativa(),
               'data_chiusura',    script.fn_data_operativa() + 30),
           p_billing_account := jsonb_build_object('categoria_cliente_id', m.cat),
           p_indirizzi       := jsonb_build_array(pg_temp.ind('FATT', 'Via Vecchia pgTAP 1'))) c;
CREATE TEMP TABLE t_chiusure_dopo AS
SELECT k.stato, c.ist
  FROM t_m m, t_chiusure k JOIN t_chiusure_s s ON s.stato = k.stato,
       LATERAL pg_temp.cliente(s.id, m.u2, jsonb_build_array(
           pg_temp.ind('FATT', 'Via Nuova pgTAP 2') || '{"tutte_le_forniture": true}'), NULL) c;
SELECT is(
    (SELECT string_agg(k.stato || '=' || pg_temp.scritti(k.sr, k.ist), ' | ' ORDER BY k.stato) FROM t_chiusure k),
    'AT=R:FATT:Via Vecchia pgTAP 1 ; I:FATT:Via Nuova pgTAP 2 | CH=R:FATT:Via Vecchia pgTAP 1',
    '27-ter-bis. tutte_le_forniture: l''attivo con la chiusura futura si'', il chiuso no');

CREATE TEMP TABLE t_u1 AS SELECT c.* FROM t_m m, t_mario s,
    pg_temp.cliente(s.s2, m.u1, jsonb_build_array(pg_temp.ind('FATT', 'Via Uguale pgTAP 1')), NULL) c;
CREATE TEMP TABLE t_u2 AS SELECT c.* FROM t_m m, t_mario s,
    pg_temp.cliente(s.s2, m.u2, jsonb_build_array(pg_temp.ind('FATT', '  Via Uguale pgTAP 1 ')), NULL) c;
SELECT is(
    (SELECT pg_temp.scritti(u.sr, u.ist) FROM t_u2 u),
    'R:FATT:Via Uguale pgTAP 1',
    '27-quater. stessa azienda e stesso indirizzo del ruolo: sulla fornitura niente');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_indirizzi          := jsonb_build_array(
            pg_temp.ind('FATT', 'Via Quarta pgTAP 6') || '{"tutte_le_forniture": "si"}'),
        p_billing_account_id := (SELECT billing_account_id FROM t_ba0))$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '27-quinquies. tutte_le_forniture che non e'' vero o falso');

CREATE TEMP TABLE t_n AS
SELECT count(*) AS n FROM anagrafiche.indirizzi i, t_sr r WHERE i.soggetto_ruolo_id = r.sr_id;

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_indirizzi          := jsonb_build_array(
            pg_temp.ind('FATT', 'Via Quarta pgTAP 6') || '{"istanza_utility_id": 1}'::jsonb),
        p_billing_account_id := (SELECT billing_account_id FROM t_ba0))$$),
    'E_CAMPO_NON_AMMESSO',
    '28. un elemento con l''istanza: la decide la madre');

-- L'istanza vera di t_ba0 ha gia' la sua fatturazione, sul suo civico.
SELECT anagrafiche.fn_crea_indirizzo_ruolo(r.sr_id, jsonb_build_object(
           'tipo_indirizzo_codice_interno', 'FATT', 'indirizzo_dettaglio_id', v.id,
           'istanza_utility_id', b0.istanza_utility_id))
  FROM t_sr r, t_civ v, t_ba0 b0;
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_indirizzi          := jsonb_build_array(pg_temp.ind('FATT', 'Via Terza pgTAP 5')),
        p_billing_account_id := (SELECT billing_account_id FROM t_ba0))$$),
    'E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE',
    '29. l''istanza esistente ha gia'' un altro indirizzo di quel tipo: rifiutato, non perso');

CREATE TEMP TABLE t_c5 AS
SELECT c.*
  FROM t_m m, t_ba0 b, t_civ v,
       anagrafiche.fn_crea_cliente(
           p_soggetto_id        := m.s_ba,
           p_indirizzi          := jsonb_build_array(jsonb_build_object(
               'tipo_indirizzo_codice_interno', 'FATT', 'indirizzo_dettaglio_id', v.id)),
           p_billing_account_id := b.billing_account_id) c;
SELECT is(
    (SELECT format('%s|%s', (SELECT count(*) FROM t_c5),
                   (SELECT count(*) FROM anagrafiche.indirizzi i, t_sr r
                     WHERE i.soggetto_ruolo_id = r.sr_id) - (SELECT n FROM t_n))),
    '1|1',
    '30. ... se e'' lo stesso civico il cliente nasce, e resta il solo indirizzo che l''istanza aveva');

-- Una seconda utility sulla stessa istanza (vera: una fittizia ne ha una sola).
CREATE TEMP TABLE t_ist_s AS
SELECT x.caso, dbops.fn_pgtap_crea_soggetto_pg('Istanza condivisa ' || x.caso || ' pgTAP') AS id,
       dbops.fn_pgtap_crea_indirizzo_dettaglio('istanza condivisa ' || x.caso) AS civ
  FROM (VALUES ('chiusa'), ('rifiuto'), ('tutte'), ('uguale')) AS x(caso);
SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE t_ist AS
SELECT x.caso, x.id, x.civ, c.soggetto_ruolo_id AS sr, c.istanza_utility_id AS ist
  FROM t_m m, t_ist_s x,
       LATERAL anagrafiche.fn_crea_cliente(
           p_soggetto_id     := x.id,
           p_utility_id      := m.u1,
           p_campi           := CASE WHEN x.caso = 'chiusa' THEN jsonb_build_object(
               'stato_cliente_id', (SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = 'CH'),
               'data_attivazione', script.fn_data_operativa(),
               'data_chiusura',    script.fn_data_operativa()) ELSE '{}'::jsonb END,
           p_billing_account := jsonb_build_object('categoria_cliente_id', m.cat),
           p_indirizzi       := jsonb_build_array(pg_temp.ind('FATT', 'Via Prima pgTAP 1'))) c;
UPDATE anagrafiche.istanze_utilities iu
   SET fittizia = false, indirizzo_dettaglio_id = t.civ
  FROM t_ist t WHERE iu.id = t.ist;
CREATE FUNCTION pg_temp.seconda(p_caso text, p_ind jsonb) RETURNS bigint
LANGUAGE sql AS $f$
    SELECT c.istanza_utility_id
      FROM t_m m, t_ist t,
           anagrafiche.fn_crea_cliente(
               p_soggetto_id        := t.id,
               p_utility_id         := m.u2,
               p_istanza_utility_id := t.ist,
               p_billing_account    := jsonb_build_object('categoria_cliente_id', m.cat),
               p_indirizzi          := jsonb_build_array(p_ind)) c
     WHERE t.caso = p_caso
$f$;
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.seconda('rifiuto', pg_temp.ind('FATT', 'Via Seconda pgTAP 2'))$$),
    'E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE',
    '31. sull''istanza di un cliente non chiuso un altro indirizzo e'' rifiutato: varrebbe anche per lui');
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.seconda('rifiuto', pg_temp.ind('POSTA', 'Via Seconda pgTAP 2'))$$),
    'E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE',
    '32. ... anche di un tipo che nessuno aveva');
CREATE TEMP TABLE t_ist_dopo AS
SELECT pg_temp.seconda('tutte', pg_temp.ind('FATT', 'Via Seconda pgTAP 2') || '{"tutte_le_forniture": true}') AS a,
       pg_temp.seconda('uguale', pg_temp.ind('FATT', 'Via Prima pgTAP 1')) AS b,
       pg_temp.seconda('chiusa', pg_temp.ind('FATT', 'Via Seconda pgTAP 2')) AS c;
SELECT is(
    (SELECT string_agg(t.caso || '=' || pg_temp.scritti(t.sr, t.ist), ' | ' ORDER BY t.caso)
       FROM t_ist t WHERE t.caso <> 'rifiuto'),
    'chiusa=R:FATT:Via Prima pgTAP 1 ; I:FATT:Via Seconda pgTAP 2'
    || ' | tutte=R:FATT:Via Prima pgTAP 1 ; I:FATT:Via Seconda pgTAP 2'
    || ' | uguale=R:FATT:Via Prima pgTAP 1',
    '33. ... passa con tutte_le_forniture, se e'' uguale, o se l''altro cliente e'' chiuso');

SELECT is(
    (SELECT format('%s|%s', c.billing_account_id = b.billing_account_id,
                   c.istanza_utility_id = b.istanza_utility_id)
       FROM t_c2 c, t_ba2 b),
    't|t',
    '15. un BA esistente: il cliente e'' suo, l''istanza letta dal BA');

SELECT is(
    (SELECT format('%s|%s', sc.codice_interno, cl.data_attivazione IS NULL)
       FROM t_c2 c
       JOIN anagrafiche.clienti cl  ON cl.id = c.cliente_id
       JOIN config.stati_cliente sc ON sc.id = cl.stato_cliente_id),
    'PR|t',
    '16. uno stato indicato (PR) senza date: PR, nessuna attivazione');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_billing_account    := '{"codice": "X"}'::jsonb,
        p_billing_account_id := (SELECT billing_account_id FROM t_ba1))$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '17. BA esistente piu'' i campi di uno nuovo: E_SCRIPT_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente((SELECT s_ba FROM t_m))$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '18. ne'' BA ne'' utility: E_SCRIPT_CHIAMATA_NON_VALIDA');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_campi              := '{"billing_account_id": 1}'::jsonb,
        p_billing_account_id := (SELECT billing_account_id FROM t_ba1))$$),
    'E_CAMPO_NON_AMMESSO',
    '19. la fornitura fra i campi: E_CAMPO_NON_AMMESSO');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_cliente(
        p_soggetto_id        := (SELECT s_ba FROM t_m),
        p_billing_account_id := (SELECT billing_account_id FROM t_ba2))$$),
    'uq_clienti_billing_account',
    '20. un secondo cliente sullo stesso BA: uq_clienti_billing_account');

-- ============================================================
-- Con un operatore in sessione
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

CREATE TEMP TABLE t_sr3 AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('Cliente sessione pgTAP'), 'CL') AS sr_id;

SET CONSTRAINTS ALL DEFERRED;

CREATE TEMP TABLE t_ba3 AS
SELECT b.*
  FROM t_m m, t_sr3 r,
       anagrafiche.fn_crea_billing_account(r.sr_id, m.u1, jsonb_build_object('categoria_cliente_id', m.cat)) b;

SELECT is(
    (SELECT count(*)::int
       FROM t_ba3 b
       JOIN anagrafiche.emittenti_fiscali_billing_account efba ON efba.billing_account_id = b.billing_account_id),
    1,
    '21. il BB senza emittente chiesto: il legame lo scrive z90 verso l''emittente di chi agisce');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT * FROM anagrafiche.fn_crea_billing_account(
        (SELECT sr_id FROM t_sr3), (SELECT u2 FROM t_m),
        jsonb_build_object('categoria_cliente_id', (SELECT cat FROM t_m)),
        p_emittente_soggetto_ruolo_id := (SELECT soggetto_ruolo_id FROM t_ef))$$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '22. un emittente chiesto diverso da quello di chi agisce: E_SCRIPT_CHIAMATA_NON_VALIDA');

-- ============================================================
-- I builder (sul corpo, senza commenti)
-- ============================================================
SELECT is(
    (SELECT count(*)::int
       FROM unnest(ARRAY['dbops.fn_pgtap_crea_cliente_ba(text, integer, bigint, bigint)'::regprocedure,
                         'dbops.fn_pgtap_crea_cliente(text, integer, bigint, character varying, bigint)'::regprocedure]) AS f
      WHERE pg_temp.corpo(f) ~* 'INSERT\s+INTO\s+anagrafiche\.'),
    0,
    '23. nessuno dei due builder scrive piu'' le tabelle della catena a mano');

SELECT ok(
    pg_temp.corpo('dbops.fn_pgtap_crea_cliente_ba(text, integer, bigint, bigint)'::regprocedure) ~ 'anagrafiche\.fn_crea_billing_account\('
    AND pg_temp.corpo('dbops.fn_pgtap_crea_cliente(text, integer, bigint, character varying, bigint)'::regprocedure) ~ 'anagrafiche\.fn_crea_cliente\(',
    '24. ... e chiamano i BB');

SELECT * FROM finish();

ROLLBACK;
