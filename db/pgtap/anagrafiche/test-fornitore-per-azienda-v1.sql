-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: le asserzioni di perimetro (8-16) girano dopo
--   `ALTER TABLE anagrafiche.fornitori FORCE ROW LEVEL SECURITY`, dentro
--   questa transazione: cosi' l'owner subisce le policy come l'applicazione,
--   e il ROLLBACK la spegne. Il 17 lo rispegne per provare il guard del
--   soggetto, che in esercizio e' DEFINER e non ne e' toccato.
-- pgTAP test per Zero ERP
--
-- Test: il fornitore e' una riga per azienda (D-R-27 di Tid, 2026-12-19;
--   D-F-1 … D-F-6, 2026-12-27). Lo stesso soggetto, con lo stesso ruolo FO, ha
--   un fornitore per ogni azienda che compra da lui: codice, stato e condizioni
--   sono di quella azienda; contatti e indirizzi sono del ruolo, comuni.
-- Oggetti: anagrafiche.fornitori (emittente_soggetto_ruolo_id, l'unicita' per
--   ruolo e azienda, le policy rls_fornitori_ef_whitelist e
--   rls_fornitori_self_ownership), anagrafiche.fn_crea_fornitore,
--   anagrafiche.vw_fornitori_dettaglio, anagrafiche.vw_soggetti_ruoli_stato,
--   anagrafiche.vw_accessi_altri, anagrafiche.trgfn_soggetti_guard_ruoli_accesi,
--   anagrafiche.fn_guard_fornitore_attivo, script.fn_get_search_detail,
--   anagrafiche.trgfn_conti_legami_guard_ruolo_acceso,
--   script.fn_guard_azienda_di_lavoro,
--   anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce.
-- ChangeSet: 20261227-20 … -35, -61.
-- Brief: brief-db-fornitore-per-azienda §7.2.
--
-- Elenco test (plan 26):
--   1) fn_crea_fornitore, dall'operatore di A e da quello di B: due fornitori
--      sullo stesso ruolo, uno per azienda, con due codici
--   2) gli indirizzi sono del ruolo: B, che non ne passa, usa quelli scritti da A,
--      e il ruolo resta completo
--   3) un secondo fornitore per la stessa azienda e' rifiutato
--   4) l'azienda di un fornitore non cambia -> E_COLONNA_NON_MODIFICABILE
--   5) senza un'azienda di lavoro il fornitore non nasce -> E_EMITTENTE_NON_RISOLTO
--   6) un'azienda ritirata non prende un fornitore nuovo
--   7) vw_soggetti_ruoli_stato: una riga per ruolo; acceso finche' un suo
--      fornitore lo e', spento quando lo sono tutti
--   Chi vede che cosa
--   8) l'operatore di A vede il fornitore di A, non quello di B
--   9) vw_fornitori_dettaglio, per l'operatore di A: la riga di A con la sua
--      azienda, non quella di B
--  10) la ricerca di A: il dettaglio ha il solo fornitore di A; per il fornitore
--      solo di B nessun dettaglio
--  10-bis) chi vede A e B trova le due righe, ognuna con la sua azienda
--  11) fn_guard_fornitore_attivo sul fornitore di B, per A -> non trovato
--  12) l'operatore di A non scrive un fornitore per B -> E_SCOPE_EMITTENTE
--  13) la veste CLIENTE e la sessione senza veste non vedono fornitori
--  14) il fornitore, dal portale, vede tutte le righe del suo ruolo e nessun'altra
--  15) ... e non le modifica
--  16) «Altri accessi»: fornitore_ids ha tutte e due le righe per il SUPER_ADMIN,
--      la sola di A per l'operatore di A, e nessuna sulla veste di un fornitore
--      solo di B
--   Lo spegnimento del soggetto
--  17) il soggetto non si spegne col fornitore acceso presso B, e l'operatore di A
--      non legge perche'
--  18) con un fornitore acceso anche presso A il motivo e' il suo
--   La forma
--  19) vw_fornitori_dettaglio e' security_invoker (leggeva da proprietario)
--  20) le due policy: la scrittura e' della sola veste OPERATORE
--  21) lo storico del fornitore ha il perimetro della sua azienda (modo SR)
--   Il conto del ruolo, e i due building block
--  22) il guard del legame col conto e' SECURITY DEFINER: sotto la row level security
--      vedrebbe spento il ruolo acceso solo presso un'altra azienda
--  23) l'operatore di A lega un conto al ruolo del fornitore del solo B
--      ⚠️ da owner il 23 passa anche col guard INVOKER: il presidio e' il 22
--  24) fn_ruolo_per_azienda_visibile_a_chi_agisce: si' per il fornitore di A, no per
--      quello del solo B, si' per tutti e due senza una veste
--  25) fn_guard_azienda_di_lavoro rende l'azienda di chi agisce (il rifiuto e' il 5)
--
-- Scopo:
--   ogni caso si COSTRUISCE: due aziende coi loro operatori, i fornitori dalla
--   madre nel contesto dell'operatore di ciascuna.
--   ⚠️ Il 4 lo fa un trigger generato (il lucchetto della colonna) e il 21 un
--     registro: ci sono solo dopo i CSV di 80_data e i giri di 90_end.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre la fixture: due aziende, e
--   l'operatore di ciascuna crea il suo fornitore.
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(26);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'C' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- p_lato: 'A', 'B' o 'C', l'etichetta della fixture, nessuna colonna dietro.
CREATE OR REPLACE FUNCTION pg_temp.az(p_lato text)
RETURNS anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE
LANGUAGE sql AS $f$ SELECT soggetto_ruolo_id FROM _mondi WHERE lato = p_lato $f$;

CREATE OR REPLACE FUNCTION pg_temp.utente(p_lato text)
RETURNS integer   -- django.auth_user.id, a cui il DB non si lega
LANGUAGE sql AS $f$ SELECT auth_user_id FROM _mondi WHERE lato = p_lato $f$;

-- s1 e s2: fornitori di A e di B. s3: solo di B. s4: nessuno (i rifiuti).
CREATE TEMP TABLE _sogg AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Fornitore per azienda uno pgTAP')     AS s1,
       dbops.fn_pgtap_crea_soggetto_pg('Fornitore per azienda due pgTAP')     AS s2,
       dbops.fn_pgtap_crea_soggetto_pg('Fornitore per azienda tre pgTAP')     AS s3,
       dbops.fn_pgtap_crea_soggetto_pg('Fornitore per azienda quattro pgTAP') AS s4;

-- Il requisito degli indirizzi del fornitore, fissato dal test: un solo tipo
-- obbligatorio, la fatturazione. E' configurazione dell'amministratore.
DELETE FROM config.tipi_ruolo_tipi_indirizzo
 WHERE tipo_ruolo_id = (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO');
INSERT INTO config.tipi_ruolo_tipi_indirizzo (id, tipo_ruolo_id, tipo_indirizzo_id, obbligatorio, attivo)
SELECT (SELECT COALESCE(max(m.id), 0) + 1 FROM config.tipi_ruolo_tipi_indirizzo m), tr.id, ti.id, true, true
  FROM config.tipi_ruoli tr, config.tipi_indirizzi ti
 WHERE tr.codice_interno = 'FO' AND ti.codice_interno = 'FATT';

CREATE TEMP TABLE _for (etichetta text PRIMARY KEY, fornitore_id bigint, sr_id bigint);

-- p_etichetta: il nome del caso nel test; p_con_indirizzo: la madre riceve un
-- indirizzo, o conta su quelli che il ruolo ha gia'.
CREATE OR REPLACE FUNCTION pg_temp.crea_fornitore(
    p_etichetta text, p_lato text, p_soggetto anagrafiche.soggetti.id%TYPE, p_con_indirizzo boolean)
RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(pg_temp.utente(p_lato));
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO _for
    SELECT p_etichetta, f.fornitore_id, f.soggetto_ruolo_id
      FROM anagrafiche.fn_crea_fornitore(
               p_soggetto,
               jsonb_build_object('note', 'Fornitore ' || p_etichetta || ' pgTAP'),
               NULL,
               CASE WHEN p_con_indirizzo THEN
                   jsonb_build_array(
                       jsonb_build_object(
                           'tipo_indirizzo_id', (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'FATT'),
                           'indirizzo_libero',  'Via Fornitori per azienda pgTAP 1',
                           'stato_id',          1)
                       || (SELECT jsonb_strip_nulls(to_jsonb(frm))
                             FROM dbops.fn_pgtap_indirizzo_libero_forma(1) frm))
               ELSE '[]'::jsonb END) f;
    SET CONSTRAINTS ALL IMMEDIATE;
END
$f$;

SELECT pg_temp.crea_fornitore('FA',  'A', (SELECT s1 FROM _sogg), true);
SELECT pg_temp.crea_fornitore('FB',  'B', (SELECT s1 FROM _sogg), false);
SELECT pg_temp.crea_fornitore('FA2', 'A', (SELECT s2 FROM _sogg), true);
SELECT pg_temp.crea_fornitore('FB2', 'B', (SELECT s2 FROM _sogg), false);
SELECT pg_temp.crea_fornitore('FB3', 'B', (SELECT s3 FROM _sogg), true);

CREATE OR REPLACE FUNCTION pg_temp.f(p_etichetta text)
RETURNS anagrafiche.fornitori.id%TYPE
LANGUAGE sql AS $f$ SELECT fornitore_id FROM _for WHERE etichetta = p_etichetta $f$;

CREATE OR REPLACE FUNCTION pg_temp.sr(p_etichetta text)
RETURNS anagrafiche.soggetti_ruoli.id%TYPE
LANGUAGE sql AS $f$ SELECT sr_id FROM _for WHERE etichetta = p_etichetta $f$;

-- Due persone entrano dal portale: una per s1 (di A e di B), una per s3 (solo B).
CREATE OR REPLACE FUNCTION pg_temp.credenziale(p_nome text) RETURNS integer
LANGUAGE plpgsql AS $$
DECLARE v_id integer;  -- ⚠️ niente %TYPE su django.*
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_forn_az_' || p_nome || '_' || substring(md5(clock_timestamp()::text) FROM 1 FOR 8),
            '!', false, false, false, '', '', '', now())
    RETURNING id INTO v_id;
    RETURN v_id;
END $$;
CREATE TEMP TABLE _porta AS
SELECT n AS nome, pg_temp.credenziale(n) AS auth_user_id FROM unnest(ARRAY['p1', 'p3']) n;
CREATE TEMP TABLE _vesti AS
SELECT p.nome, p.auth_user_id,
       dbops.fn_pgtap_crea_veste(p.auth_user_id,
                                 CASE p.nome WHEN 'p1' THEN pg_temp.sr('FA') ELSE pg_temp.sr('FB3') END,
                                 'FORNITORE_PORTALE', NULL, true) AS identita_id
  FROM _porta p;

-- Da qui agisce l'operatore di A.
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('A'));

-- ============================================================
-- 1-7. Il fornitore e' una riga per azienda
-- ============================================================
SELECT ok(
    (SELECT fa.soggetto_ruolo_id = fb.soggetto_ruolo_id
            AND fa.emittente_soggetto_ruolo_id = pg_temp.az('A')
            AND fb.emittente_soggetto_ruolo_id = pg_temp.az('B')
            AND fa.codice <> fb.codice
       FROM anagrafiche.fornitori fa, anagrafiche.fornitori fb
      WHERE fa.id = pg_temp.f('FA') AND fb.id = pg_temp.f('FB')),
    '1) lo stesso ruolo ha un fornitore per A e uno per B, con due codici');

SELECT is(
    (SELECT count(*) FROM anagrafiche.indirizzi i WHERE i.soggetto_ruolo_id = pg_temp.sr('FB')),
    1::bigint,
    '2) gli indirizzi sono del ruolo: il fornitore di B nasce su quelli scritti da A');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_crea_fornitore((SELECT s1 FROM _sogg))$$),
    'uq_fornitori_ruolo_emittente',
    '3) un secondo fornitore per la stessa azienda e'' rifiutato');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.fornitori
                                      SET emittente_soggetto_ruolo_id = pg_temp.az('B')
                                    WHERE id = pg_temp.f('FA')$$),
    'E_COLONNA_NON_MODIFICABILE',
    '4) l''azienda di un fornitore non cambia');

SELECT set_config('app.current_user_id', '', false);
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_crea_fornitore((SELECT s4 FROM _sogg))$$),
    'E_EMITTENTE_NON_RISOLTO',
    '5) senza un''azienda di lavoro il fornitore non nasce');

-- La terza azienda si ritira, e il suo operatore prova a creare un fornitore.
UPDATE anagrafiche.emittenti_fiscali SET obsoleto_dal = script.fn_data_operativa()
 WHERE soggetto_ruolo_id = pg_temp.az('C');
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('C'));
-- Il ruolo di s4 nasce qui, senza indirizzi: la sua completezza si giudica alla
-- conferma, e il rifiuto dell'azienda deve arrivare prima.
SET CONSTRAINTS ALL DEFERRED;
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_crea_fornitore((SELECT s4 FROM _sogg))$$),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '6) un''azienda ritirata non prende un fornitore nuovo');
SET CONSTRAINTS ALL IMMEDIATE;

-- s2: si spegne prima il fornitore di A, poi quello di B; poi B si riaccende
-- (serve al 17).
CREATE TEMP TABLE _stati (passo integer, righe bigint, acceso boolean);
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('A'));
UPDATE anagrafiche.fornitori SET attivo = false WHERE id = pg_temp.f('FA2');
INSERT INTO _stati SELECT 1, count(*), bool_and(v.acceso)
  FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = pg_temp.sr('FA2');
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('B'));
UPDATE anagrafiche.fornitori SET attivo = false WHERE id = pg_temp.f('FB2');
INSERT INTO _stati SELECT 2, count(*), bool_and(v.acceso)
  FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = pg_temp.sr('FA2');
UPDATE anagrafiche.fornitori SET attivo = true WHERE id = pg_temp.f('FB2');
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('A'));

SELECT is(
    (SELECT string_agg(concat_ws('|', s.righe, s.acceso), ' ; ' ORDER BY s.passo) FROM _stati s),
    '1|t ; 1|f',
    '7) una riga per ruolo: acceso finche'' un fornitore lo e'', spento quando lo sono tutti');

-- ============================================================
-- 8-16. Chi vede che cosa
-- ⭐ Da qui l'owner subisce la RLS di anagrafiche.fornitori, come l'app.
-- ⚠️ lock_timeout: e' DDL su una tabella condivisa, meglio un errore leggibile
--   che un'attesa muta dietro un'altra sessione.
-- ============================================================
SET LOCAL lock_timeout = '5s';
ALTER TABLE anagrafiche.fornitori FORCE ROW LEVEL SECURITY;
RESET lock_timeout;

SELECT is(
    (SELECT array_agg(f.id ORDER BY f.id) FROM anagrafiche.fornitori f
      WHERE f.id IN (pg_temp.f('FA'), pg_temp.f('FB'))),
    ARRAY[pg_temp.f('FA')],
    '8) l''operatore di A vede il fornitore di A, non quello di B');

SELECT is(
    (SELECT string_agg(format('%s|%s|%s', v.id, v.emittente_soggetto_ruolo_id, v.emittente_ragione_sociale), ' ; ')
       FROM anagrafiche.vw_fornitori_dettaglio v
      WHERE v.id IN (pg_temp.f('FA'), pg_temp.f('FB'))),
    (SELECT format('%s|%s|%s', pg_temp.f('FA'), pg_temp.az('A'), s_ef.ragione_sociale_completa)
       FROM anagrafiche.soggetti_ruoli sr_ef
       JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
      WHERE sr_ef.id = pg_temp.az('A')),
    '9) vw_fornitori_dettaglio: l''operatore di A vede la riga di A con la sua azienda, non quella di B');

SELECT is(
    ARRAY[(SELECT string_agg(e ->> 'fornitore_id', ',')
             FROM jsonb_array_elements(
                      script.fn_get_search_detail((SELECT s1 FROM _sogg),
                          (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO')) -> 'righe') e),
          COALESCE(script.fn_get_search_detail((SELECT s3 FROM _sogg),
                       (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO'))::text, 'NULL')],
    ARRAY[pg_temp.f('FA')::text, 'NULL'],
    '10) la ricerca di A: il solo fornitore di A; per il fornitore solo di B nessun dettaglio');

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_guard_fornitore_attivo(pg_temp.f('FB'))$$),
    'E_FORNITORE_NON_TROVATO',
    '11) per l''operatore di A il fornitore di B non c''e''');

SELECT is(
    dbops.fn_pgtap_codice_errore($$INSERT INTO anagrafiche.fornitori
                                          (soggetto_ruolo_id, stato_fornitore_id, emittente_soggetto_ruolo_id)
                                   VALUES (pg_temp.sr('FA'),
                                           (SELECT id FROM config.stati_fornitore WHERE codice_interno = 'VE'),
                                           pg_temp.az('B'))$$),
    'E_SCOPE_EMITTENTE',
    '12) l''operatore di A non scrive un fornitore per B: lo ferma il guard del perimetro');

CREATE TEMP TABLE _nessuno (chi text, n bigint);
SELECT set_config('app.ruolo_applicativo', 'CLIENTE', false);
INSERT INTO _nessuno SELECT 'cliente', count(*) FROM anagrafiche.fornitori f
 WHERE f.id IN (SELECT fornitore_id FROM _for);
SELECT set_config('app.ruolo_applicativo', '', false);
INSERT INTO _nessuno SELECT 'senza veste', count(*) FROM anagrafiche.fornitori f
 WHERE f.id IN (SELECT fornitore_id FROM _for);
SELECT is(
    (SELECT string_agg(chi || '=' || n, ',' ORDER BY chi) FROM _nessuno),
    'cliente=0,senza veste=0',
    '13) la veste CLIENTE e la sessione senza veste non vedono fornitori');

-- La sessione del portale, come la apre il backend: veste, identita', utente.
SELECT set_config('app.ruolo_applicativo', 'FORNITORE_PORTALE', false),
       set_config('app.current_identita_id', v.identita_id::text, false),
       set_config('app.current_user_id', v.auth_user_id::text, false)
  FROM _vesti v WHERE v.nome = 'p1';

SELECT is(
    (SELECT array_agg(f.id ORDER BY f.id) FROM anagrafiche.fornitori f),
    (SELECT array_agg(x ORDER BY x) FROM unnest(ARRAY[pg_temp.f('FA'), pg_temp.f('FB')]) x),
    '14) il fornitore, dal portale, vede tutte le righe del suo ruolo e nessun''altra');

WITH m AS (UPDATE anagrafiche.fornitori SET note = 'dal portale' RETURNING 1)
SELECT is((SELECT count(*) FROM m), 0::bigint,
    '15) ... e non le modifica');

SELECT set_config('app.current_identita_id', '', false);

CREATE TEMP TABLE _accessi (chi text, nome text, ids jsonb);
CREATE OR REPLACE FUNCTION pg_temp.leggi_accessi(p_chi text) RETURNS void
LANGUAGE sql AS $f$
    INSERT INTO _accessi
    SELECT p_chi, p.nome, e -> 'fornitore_ids'
      FROM _porta p
      JOIN anagrafiche.vw_accessi_altri v ON v.auth_user_id = p.auth_user_id
      CROSS JOIN LATERAL jsonb_array_elements(v.vesti) e
$f$;
SELECT dbops.fn_pgtap_entra_come_super_admin('fornitore per azienda');
SELECT set_config('app.current_emittente_id', '', false);
SELECT results_eq(
    $$SELECT (e ->> 'fornitore_id')::bigint, (e ->> 'emittente_soggetto_ruolo_id')::bigint,
             e ->> 'emittente_ragione_sociale'
        FROM jsonb_array_elements(
                 script.fn_get_search_detail((SELECT s1 FROM _sogg),
                     (SELECT id FROM config.tipi_ruoli WHERE codice_interno = 'FO')) -> 'righe') e
       ORDER BY 1$$,
    $$SELECT v.id::bigint, v.emittente_soggetto_ruolo_id::bigint, v.emittente_ragione_sociale::text
        FROM anagrafiche.vw_fornitori_dettaglio v
       WHERE v.id IN (pg_temp.f('FA'), pg_temp.f('FB')) ORDER BY 1$$,
    '10-bis) chi vede A e B trova le due righe, ognuna con la sua azienda');
SELECT pg_temp.leggi_accessi('SA');
SELECT script.fn_pgtap_set_contesto_operatore(pg_temp.utente('A'));
SELECT pg_temp.leggi_accessi('A');

SELECT is(
    (SELECT jsonb_object_agg(chi || ' ' || nome, ids) FROM _accessi),
    jsonb_build_object(
        'SA p1', (SELECT jsonb_agg(x ORDER BY x) FROM unnest(ARRAY[pg_temp.f('FA'), pg_temp.f('FB')]) x),
        'SA p3', jsonb_build_array(pg_temp.f('FB3')),
        'A p1',  jsonb_build_array(pg_temp.f('FA')),
        'A p3',  '[]'::jsonb),
    '16) «Altri accessi»: i fornitori della veste sono un elenco, ciascuno vede i suoi');

-- ============================================================
-- 17-18. Lo spegnimento del soggetto
-- ⚠️ Il guard e' SECURITY DEFINER del proprietario, e in esercizio nessuna
--   tabella ha il FORCE: vede i fornitori di tutte le aziende. Il FORCE del
--   test lo accecherebbe: si spegne qui. Che sia DEFINER lo fissa
--   test-reseller-per-azienda-v1 (16).
-- ============================================================
SET LOCAL lock_timeout = '5s';
ALTER TABLE anagrafiche.fornitori NO FORCE ROW LEVEL SECURITY;
RESET lock_timeout;

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.soggetti SET attivo = false
                                    WHERE id = (SELECT s2 FROM _sogg)$$),
    'E_MODIFICA_RISERVATA_AMMINISTRATORE',
    '17) il soggetto non si spegne col fornitore acceso presso B, e l''operatore di A non legge perche''');

SELECT is(
    dbops.fn_pgtap_codice_errore($$UPDATE anagrafiche.soggetti SET attivo = false
                                    WHERE id = (SELECT s1 FROM _sogg)$$),
    'E_SOGGETTO_RUOLI_ACCESI',
    '18) col fornitore acceso anche presso A il motivo e'' il suo');

-- ============================================================
-- 19-21. La forma
-- ============================================================
SELECT ok(
    COALESCE((SELECT 'security_invoker=true' = ANY (c.reloptions)
                FROM pg_class c
               WHERE c.oid = 'anagrafiche.vw_fornitori_dettaglio'::regclass), false),
    '19) vw_fornitori_dettaglio e'' security_invoker');

SELECT is(
    (SELECT string_agg(p.polname || '=' || p.polcmd::text, ',' ORDER BY p.polname)
       FROM pg_policy p WHERE p.polrelid = 'anagrafiche.fornitori'::regclass),
    'rls_fornitori_ef_whitelist=*,rls_fornitori_self_ownership=r',
    '20) due policy: l''operatore legge e scrive, il fornitore del portale legge');

SELECT is(
    (SELECT concat_ws('|', sp.modo, sp.colonna)
       FROM dbops.storico_scope_policy sp
      WHERE sp.schema_tabella = 'anagrafiche' AND sp.nome_tabella = 'fornitori'),
    'SR|emittente_soggetto_ruolo_id',
    '21) lo storico del fornitore ha il perimetro della sua azienda');

-- ============================================================
-- 22-25. Il conto del ruolo, e i due building block
-- Agisce ancora l'operatore di A; il FORCE e' spento (vedi 17).
-- ============================================================
SELECT is(
    (SELECT row(p.prosecdef, p.proconfig)::text FROM pg_proc p
      WHERE p.oid = 'anagrafiche.trgfn_conti_legami_guard_ruolo_acceso'::regproc),
    row(true, ARRAY['search_path=pg_catalog, public, pg_temp'])::text,
    '22) il guard del legame col conto legge i ruoli di tutte le aziende');

CREATE TEMP TABLE _banca AS
SELECT * FROM dbops.fn_pgtap_crea_filiale_bancaria('fornitore per azienda');
CREATE TEMP TABLE _conto (id bigint);
WITH c AS (
    INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo)
    SELECT dbops.fn_pgtap_iban(b.bank_branch_id, 'FORNAZIENDA1'), b.bank_branch_id, true FROM _banca b
    RETURNING id)
INSERT INTO _conto SELECT id FROM c;

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito)
      SELECT pg_temp.sr('FB3'), c.id, 'PAGAMENTO', false FROM _conto c$$,
    '23) l''operatore di A lega un conto al ruolo del fornitore del solo B');

CREATE TEMP TABLE _visibile (passo integer, uno boolean, tre boolean);
INSERT INTO _visibile
SELECT 1, anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(pg_temp.sr('FA')),
          anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(pg_temp.sr('FB3'));

SELECT is(
    script.fn_guard_azienda_di_lavoro('test-fornitore-per-azienda-v1', 'anagrafiche.fornitori'),
    pg_temp.az('A'),
    '25) l''azienda di lavoro e'' quella di chi agisce');

SELECT set_config('app.ruolo_applicativo', '', false);
INSERT INTO _visibile
SELECT 2, anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(pg_temp.sr('FA')),
          anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(pg_temp.sr('FB3'));
SELECT is(
    (SELECT string_agg(concat_ws('|', v.uno, v.tre), ' ; ' ORDER BY v.passo) FROM _visibile v),
    't|f ; t|t',
    '24) chi agisce vede il ruolo se una riga accesa e'' della sua azienda; senza veste, sempre');

SELECT * FROM finish();
ROLLBACK;
