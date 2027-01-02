-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: i tipi di listino di un'utility li configura il SUPER_ADMIN, dal verbo.
-- Riferimento: brief-db-be-fe-tipi-di-listino-per-utility §5 (DB-1 … DB-7; Q-1 … Q-4
--   di Tid, 2026-12-29); changeSet 20_code/config/20261229-01 (il verbo), -02 (la
--   vista del segno del seed), 20_code/vendite/20261229-03 (la frase del guard),
--   20_code/dbops/20261229-04 (il builder), 90_end/20261229-05 (la sola lettura),
--   -06 (il lucchetto); il mirror 80_data/changelog/20260413-04, sulla chiave
--   naturale.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - la matrice config.listini_tipologie_utilities e' in sola lettura per
--     l'app: la scrive il verbo config.fn_imposta_tipo_listino_utility, che
--     chiede il SUPER_ADMIN in prima riga;
--   - un'utility nuova, senza righe nella matrice, non puo' avere un listino,
--     e la frase del rifiuto la nomina per descrizione; dopo il verbo si';
--   - un verbo solo crea, accende e spegne la coppia, e la riga e' sempre la
--     stessa: utility e tipo sono la sua chiave, ferma per lucchetto;
--   - spegnere una coppia in uso e' ammesso (Q-3, strada A): il listino e la
--     riga di contratto che ci sono restano, quelli nuovi sono rifiutati, e la
--     check delle righe dice lo stesso per l'offerta;
--   - la matrice e' un seed di primo impianto per riga: la riga creata
--     dall'installazione non e' nata dal seed;
--   - Q-4: il codice interno di un'utility non si riscrive, nemmeno arrivando
--     sul suo id.
--
-- ⚠️ Che una riga modificata sopravviva al ricaricamento del CSV non si prova
--   qui: il ricaricamento e' una scrittura del SOFTWARE (la sessione del
--   migratore), che l'applicazione non sa fare. La regola e' del framework, e la
--   prova dbops/test-seed-primo-impianto-software-v1 (casi 3-6). Qui si prova che
--   la matrice e' iscritta e che il trigger e' montato (5, 6): e' cio' che le da'
--   quella garanzia.
-- ⚠️ Il lucchetto si prova sulla forma (4): nessuna strada dell'applicazione
--   scrive le due colonne di una riga che c'e', e il verbo non le tocca.
-- Gira come l'applicazione (runner di default). Da proprietario i privilegi non si
--   vedono e la sessione e' quella del migratore: 3 e 16 sono rossi per
--   costruzione.
--
-- Elenco test (plan 33):
--   forma
--    1) il verbo: SECURITY DEFINER, search_path fissato, non di PUBLIC, eseguibile dall'app
--    2) sulla matrice l'app ha SELECT e nessuna scrittura
--    3) un INSERT diretto: 42501
--    4) il lucchetto vivo sulle due colonne, col suo codice
--    5) la matrice e' iscritta al seed di primo impianto, per riga
--    6) … e il trigger del seed e' montato, uno solo
--    7) la vista del segno: una riga per riga della matrice
--   l'utility nuova
--    8) senza righe nella matrice il listino e' rifiutato: E_LISTINO_TIPOLOGIA_UTILITY
--    9) … e la frase nomina l'utility e il tipo per descrizione
--   il permesso del verbo
--   10) un operatore ammette un tipo: E_PERMESSO_NEGATO
--   11) … e la coppia non c'e'
--   12) senza utente in sessione il verbo rifiuta (fail-closed)
--   13) argomenti NULL, dal SUPER_ADMIN: E_SCRIPT_CHIAMATA_NON_VALIDA
--   14) un'utility che non esiste: la dice il trigger della tabella
--   dal SUPER_ADMIN
--   15) la coppia nasce accesa, e il verbo ne rende l'id
--   16) … la riga e' dell'installazione: non e' nata dal seed
--   17) dopo il builder il contesto e' di nuovo l'operatore
--   18) il listino adesso nasce
--   spegnere una coppia in uso (Q-3)
--   19) il verbo spegne: stessa riga, spenta
--   20) il listino che c'e' resta
--   21) un listino nuovo di quel tipo e' rifiutato
--   22) riaccesa: ancora la stessa riga, una sola
--   le righe di contratto e di offerta (Q-3)
--   23) coppia accesa: la riga di contratto con un articolo di quel tipo nasce
--   24) … e per l'offerta la check non ha il motivo della tipologia
--   25) coppia spenta: la riga di contratto scritta resta
--   26) … una riga nuova e' rifiutata: E_RIGA_TIPOLOGIA_FUORI_UTILITY, campo articolo_id
--   27) … e per l'offerta la check dice lo stesso motivo
--   il codice interno dell'utility (Q-4)
--   28) cambiare il codice interno di un'utility: E_CODICE_NON_MODIFICABILE
--   29) … e la riga resta com'era
--   30) i due codici del giro a catalogo, con la frase italiana
--   modificare un listino (DB-8)
--   31) tipo spento: correggere la descrizione rimandando la stessa coppia passa
--   32) … spostare li' un listino di un altro tipo e' rifiutato
--   33) … e portare il listino su un tipo mai ammesso anche
-- ------------------------------------------------------------

BEGIN;

-- Il mondo si costruisce prima del contesto: azienda, operatore (non
-- SUPER_ADMIN) e cliente, sull'utility che il builder sceglie.
CREATE TEMP TABLE _m ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_mondo_cliente('tipi listino utility') m;

-- Contesto applicativo (preambolo, guardrail_pgtap_preambolo).
DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m));
END $ctx$;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(33);

-- ============================================================
-- Fixture
-- ============================================================
-- L'utility nuova, come la crea il pannello: senza id, e senza righe nella matrice.
CREATE TEMP TABLE _u ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO config.utilities (codice, codice_interno, descrizione)
    SELECT c.codice, c.codice, 'pgTAP mobilificio ' || c.codice
      FROM (SELECT 'TLU' || upper(substr(md5(clock_timestamp()::text), 1, 6)) AS codice) c
    RETURNING id, codice, codice_interno, descrizione)
SELECT * FROM ins;

-- Il resto della catena di un business nuovo, perche' a fermare il listino sia
-- la sola matrice dei tipi: l'utility e' ammessa per l'emittente fiscale, e
-- l'azienda del mondo la gestisce (fk_listini_utility_gestita).
INSERT INTO config.utilities_tipi_ruolo (utility_id, tipo_ruolo_id, attivo)
SELECT u.id, t.id, true FROM _u u, config.tipi_ruoli t WHERE t.codice_interno = 'EF';
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
SELECT m.emittente_soggetto_ruolo_id, u.id FROM _m m, _u u;

-- Un tipo del catalogo di seed che non e' una quota fissa: per l'utility
-- nuova, e per le righe di contratto e di offerta sull'utility del mondo.
CREATE TEMP TABLE _t ON COMMIT DROP AS
SELECT lt.id, lt.codice, lt.descrizione
  FROM config.listini_tipologie lt
 WHERE lt.codice = 'SERVIZI';

-- Scopo: l'INSERT di un listino dell'azienda del mondo, come testo.
CREATE OR REPLACE FUNCTION pg_temp.listino(p_utility integer, p_suffisso text)
RETURNS text LANGUAGE sql STABLE AS $fx$
    SELECT format($$INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
                    VALUES (%L, 'pgTAP tipi listino utility', %s, %s, %s)$$,
                  'PGTAP-TLU-' || p_suffisso, p_utility, (SELECT id FROM _t),
                  (SELECT emittente_soggetto_ruolo_id FROM _m));
$fx$;

-- Scopo: canali strutturati di uno statement che deve fallire: «codice / campo».
CREATE OR REPLACE FUNCTION pg_temp.canali(p_sql text)
RETURNS text LANGUAGE plpgsql AS $fx$
DECLARE v_cst text; v_col text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN 'NESSUN ERRORE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_cst = CONSTRAINT_NAME, v_col = COLUMN_NAME;
        RETURN coalesce(nullif(v_cst, ''), '-') || ' / ' || coalesce(nullif(v_col, ''), '-');
    END;
END;
$fx$;

-- ============================================================
-- 1-7 La forma
-- ============================================================
SELECT is(
  (SELECT p.prosecdef::text || '|'
          || EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search\_path=%')::text || '|'
          || has_function_privilege('public', p.oid, 'EXECUTE')::text || '|'
          || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')::text
     FROM pg_catalog.pg_proc p
    WHERE p.oid = 'config.fn_imposta_tipo_listino_utility(integer, smallint, boolean)'::regprocedure),
  'true|true|false|true',
  '1) il verbo: SECURITY DEFINER, search_path fissato, non di PUBLIC, eseguibile dall''app');

SELECT is(
  has_table_privilege('zeroerp_app', 'config.listini_tipologie_utilities', 'SELECT')::text || '|'
  || has_table_privilege('zeroerp_app', 'config.listini_tipologie_utilities', 'INSERT')::text || '|'
  || has_table_privilege('zeroerp_app', 'config.listini_tipologie_utilities', 'UPDATE')::text || '|'
  || has_table_privilege('zeroerp_app', 'config.listini_tipologie_utilities', 'DELETE')::text,
  'true|false|false|false',
  '2) sulla matrice l''app ha SELECT e nessuna scrittura');

SELECT is(
  dbops.fn_pgtap_codice_errore(
    $q$INSERT INTO config.listini_tipologie_utilities (utility_id, tipologia_id)
       SELECT ltu.utility_id, ltu.tipologia_id FROM config.listini_tipologie_utilities ltu WHERE false$q$),
  '42501',
  '3) un INSERT diretto nella matrice: 42501');

SELECT is(
  (SELECT array_agg(v.column_name || '=' || v.error_code ORDER BY v.column_name COLLATE "C")
     FROM dbops.vw_non_editable_fields v
    WHERE v.target_schema = 'config'
      AND v.target_table = 'listini_tipologie_utilities'),
  ARRAY['tipologia_id=E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE',
        'utility_id=E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE'],
  '4) il lucchetto vivo: utility e tipo, e solo loro, col codice della matrice');

SELECT is(
  (SELECT s.enabled::text || '|' || s.solo_inserimento::text || '|'
          || (s.colonne_software IS NULL)::text || '|' || (s.tabella_padre IS NULL)::text
     FROM dbops.automazione_seed_primo_impianto s
    WHERE s.schema_name = 'config' AND s.table_name = 'listini_tipologie_utilities'),
  'true|false|true|true',
  '5) la matrice e'' iscritta al seed di primo impianto, per riga');

SELECT is(
  (SELECT count(*)::int
     FROM pg_trigger tg
    WHERE NOT tg.tgisinternal
      AND tg.tgfoid = 'script.trgfn_seed_primo_impianto()'::regprocedure
      AND tg.tgrelid = 'config.listini_tipologie_utilities'::regclass),
  1,
  '6) … e il trigger del seed e'' montato, uno solo');

SELECT is(
  (SELECT count(*)::int FROM config.vw_listini_tipologie_utilities_seed),
  (SELECT count(*)::int FROM config.listini_tipologie_utilities),
  '7) la vista del segno: una riga per riga della matrice');

-- ============================================================
-- 8-9 L'utility nuova
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.listino((SELECT id FROM _u), 'A')),
  'E_LISTINO_TIPOLOGIA_UTILITY',
  '8) utility nuova senza righe nella matrice: il listino e'' rifiutato');

-- Il pattern non attraversa i segnaposto: un pezzo per valore.
SELECT throws_like(
  pg_temp.listino((SELECT id FROM _u), 'A'),
  '%' || (SELECT descrizione FROM _u) || '%non ammette listini di tipo%' || (SELECT descrizione FROM _t) || '%',
  '9) … e la frase nomina l''utility e il tipo per descrizione, non per id');

-- ============================================================
-- 10-14 Il permesso del verbo
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT config.fn_imposta_tipo_listino_utility(%s, %s::smallint, true)',
                                      (SELECT id FROM _u), (SELECT id FROM _t))),
  'E_PERMESSO_NEGATO',
  '10) un operatore ammette un tipo di listino: E_PERMESSO_NEGATO');

SELECT is(
  (SELECT count(*)::int FROM config.listini_tipologie_utilities ltu
    WHERE ltu.utility_id = (SELECT id FROM _u)),
  0,
  '11) … e la coppia non c''e''');

DO $vuoto$ BEGIN PERFORM set_config('app.current_user_id', '', false); END $vuoto$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT config.fn_imposta_tipo_listino_utility(%s, %s::smallint, true)',
                                      (SELECT id FROM _u), (SELECT id FROM _t))),
  'E_PERMESSO_NEGATO',
  '12) senza utente in sessione il verbo rifiuta (fail-closed)');

DO $ctx$ BEGIN
  PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m));
END $ctx$;

SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT dbops.fn_pgtap_imposta_tipo_listino_utility(%s, NULL::smallint)',
                                      (SELECT id FROM _u))),
  'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '13) tipo NULL, dal SUPER_ADMIN: E_SCRIPT_CHIAMATA_NON_VALIDA');

-- Il verbo non ricopia l'esistenza del padre: la dice il trigger generato.
SELECT is(
  dbops.fn_pgtap_codice_errore(format('SELECT dbops.fn_pgtap_imposta_tipo_listino_utility(2147483647, %s::smallint)',
                                      (SELECT id FROM _t))),
  'E_PADRE_INESISTENTE',
  '14) un''utility che non esiste: E_PADRE_INESISTENTE, dal trigger della tabella');

-- ============================================================
-- 15-18 Dal SUPER_ADMIN
-- ============================================================
CREATE TEMP TABLE _c ON COMMIT DROP AS
SELECT dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t)) AS id;

SELECT is(
  (SELECT ltu.attivo::text || '|' || (ltu.id = (SELECT id FROM _c))::text
     FROM config.listini_tipologie_utilities ltu
    WHERE ltu.utility_id = (SELECT id FROM _u) AND ltu.tipologia_id = (SELECT id FROM _t)),
  'true|true',
  '15) dal builder la coppia nasce accesa, e il verbo ne rende l''id');

SELECT is(
  (SELECT s.nata_dal_seed::text || '|' || (s.campi_del_software = ARRAY[]::text[])::text
     FROM config.vw_listini_tipologie_utilities_seed s
    WHERE s.listini_tipologie_utilities_id = (SELECT id FROM _c)),
  'false|true',
  '16) … la riga e'' dell''installazione: non e'' nata dal seed, e non ha campi del software');

SELECT is(
  script.fn_utente_di_sessione('pgtap'),
  (SELECT auth_user_id FROM _m),
  '17) dopo il builder il contesto e'' di nuovo l''operatore');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.listino((SELECT id FROM _u), 'A')),
  NULL,
  '18) il listino adesso nasce');

-- ============================================================
-- 19-22 Spegnere una coppia in uso (Q-3)
-- ============================================================
-- Chiamare prima, asserire dopo: nella stessa istruzione la lettura non vede la scrittura.
CREATE TEMP TABLE _spenta ON COMMIT DROP AS
SELECT dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), false) AS id;

SELECT is(
  (SELECT id FROM _spenta)::text || '|'
  || (SELECT ltu.attivo::text FROM config.listini_tipologie_utilities ltu WHERE ltu.id = (SELECT id FROM _c)),
  (SELECT id FROM _c)::text || '|false',
  '19) il verbo spegne: la stessa riga, spenta');

SELECT is(
  (SELECT count(*)::int FROM vendite.listini l
    WHERE l.utility_id = (SELECT id FROM _u) AND l.codice = 'PGTAP-TLU-A' AND l.attivo),
  1,
  '20) il listino che c''e'' resta, acceso');

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.listino((SELECT id FROM _u), 'B')),
  'E_LISTINO_TIPOLOGIA_UTILITY',
  '21) un listino nuovo di quel tipo e'' rifiutato');

CREATE TEMP TABLE _riaccesa ON COMMIT DROP AS
SELECT dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), true) AS id;

SELECT is(
  (SELECT id FROM _riaccesa)::text || '|'
  || (SELECT count(*)::text || '|' || bool_and(ltu.attivo)::text
        FROM config.listini_tipologie_utilities ltu
       WHERE ltu.utility_id = (SELECT id FROM _u) AND ltu.tipologia_id = (SELECT id FROM _t)),
  (SELECT id FROM _c)::text || '|1|true',
  '22) riaccesa: ancora la stessa riga, una sola');

-- ============================================================
-- 23-27 Le righe di contratto e di offerta (Q-3)
-- ============================================================
-- Sull'utility del mondo il tipo si ammette qui, qualunque cosa dica il seed.
DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT utility_id FROM _m), (SELECT id FROM _t));
END $fx$;

CREATE TEMP TABLE _art ON COMMIT DROP AS
SELECT v.sigla, dbops.fn_pgtap_crea_articolo('PGTAP-TLU-' || v.sigla,
           p_listino_tipologia_id => (SELECT id FROM _t),
           p_natura_vendita_id    => (SELECT n.id FROM config.nature_vendita n
                                       WHERE n.codice_interno = 'SERVIZIO_RICORRENTE')) AS id
  FROM (VALUES ('R1'), ('R2')) AS v(sigla);

-- L'offerta nasce prima dello spegnimento: il suo listino lo pretende.
CREATE TEMP TABLE _off ON COMMIT DROP AS
SELECT o.offerta_id FROM dbops.fn_pgtap_crea_offerta('tipi listino utility', 'BOZZA',
                                                     (SELECT billing_account_id FROM _m)) o;

-- Contratto DRAFT senza listino: ogni AGGIUNTA e' ammessa dal guard del listino.
CREATE TEMP TABLE _ctr ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO vendite.contratti (numero, billing_account_id, istanza_utility_id, utility_id,
           stato_doc_contratto_id, emittente_fiscale_id)
    SELECT 'PGT-TLU-' || substr(md5(clock_timestamp()::text), 1, 6),
           m.billing_account_id, m.istanza_utility_id, m.utility_id,
           (SELECT id FROM config.stati_doc_contratti WHERE codice_interno = 'DRAFT'),
           m.emittente_fiscale_id
      FROM _m m
    RETURNING id)
SELECT id FROM ins;

-- Scopo: l'INSERT di un'AGGIUNTA sul contratto, come testo. Erogazione e fonte
--   le eredita dall'articolo: qui si giudica la sola tipologia.
CREATE OR REPLACE FUNCTION pg_temp.agg(p_sigla text)
RETURNS text LANGUAGE sql STABLE AS $fx$
    SELECT format($$INSERT INTO vendite.contratti_righe (contratto_id, articolo_id, tipo_eccezione,
                           prezzo_unitario, qta_operativa, periodicita)
                    VALUES (%s, %L, 'AGGIUNTA', 10, 1, 'MENSILE')$$,
                  (SELECT id FROM _ctr), (SELECT id FROM _art WHERE sigla = p_sigla));
$fx$;

-- Scopo: la check delle righe dice il motivo della tipologia per l'offerta?
CREATE OR REPLACE FUNCTION pg_temp.offerta_fuori_utility(p_sigla text)
RETURNS boolean LANGUAGE sql STABLE AS $fx$
    SELECT EXISTS (
        SELECT 1
          FROM jsonb_array_elements(script.fn_check_riga_erogazione(
                   'OFFERTA_COMMERCIALE', (SELECT offerta_id FROM _off),
                   (SELECT id FROM _art WHERE sigla = p_sigla),
                   'AGGIUNTA'::vendite.tipo_eccezione_contratto, NULL, NULL)) AS m
         WHERE m ->> 'codice' = 'E_RIGA_TIPOLOGIA_FUORI_UTILITY');
$fx$;

SELECT is(pg_temp.canali(pg_temp.agg('R1')), 'NESSUN ERRORE',
  '23) coppia accesa: la riga di contratto con un articolo di quel tipo nasce');

SELECT is(pg_temp.offerta_fuori_utility('R2'), false,
  '24) … e per l''offerta la check non ha il motivo della tipologia');

DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT utility_id FROM _m), (SELECT id FROM _t), false);
END $fx$;

SELECT is(
  (SELECT count(*)::int FROM vendite.contratti_righe r
    WHERE r.contratto_id = (SELECT id FROM _ctr)
      AND r.articolo_id = (SELECT id FROM _art WHERE sigla = 'R1')),
  1,
  '25) coppia spenta: la riga di contratto gia'' scritta resta');

SELECT is(pg_temp.canali(pg_temp.agg('R2')), 'E_RIGA_TIPOLOGIA_FUORI_UTILITY / articolo_id',
  '26) … una riga nuova con un articolo di quel tipo e'' rifiutata, campo articolo_id');

SELECT is(pg_temp.offerta_fuori_utility('R2'), true,
  '27) … e per l''offerta la check dice lo stesso motivo');

-- ============================================================
-- 28-30 Il codice interno dell'utility (Q-4), e i codici
-- ============================================================
-- E' la scrittura che farebbe un caricamento arrivato sull'id di un'utility
-- dell'installazione con un altro codice interno.
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$UPDATE config.utilities SET codice_interno = 'PGTAPALTRA', descrizione = 'pgTAP: un''altra utility' WHERE id = %s$q$,
    (SELECT id FROM _u))),
  'E_CODICE_NON_MODIFICABILE',
  '28) cambiare il codice interno di un''utility, arrivando sul suo id: E_CODICE_NON_MODIFICABILE');

SELECT is(
  (SELECT u.codice_interno || '|' || u.descrizione FROM config.utilities u WHERE u.id = (SELECT id FROM _u)),
  (SELECT codice_interno || '|' || descrizione FROM _u),
  '29) … e la riga resta com''era, descrizione compresa');

SELECT is(
  (SELECT string_agg(ce.codice || '=' || ce.classe || '/'
                     || EXISTS (SELECT 1 FROM config.messaggi_errore m
                                 WHERE m.codice = ce.codice AND m.lingua = 'it')::text,
                     ' ' ORDER BY ce.codice)
     FROM config.codici_errore ce
    WHERE ce.codice IN ('E_LISTINO_TIPOLOGIA_UTILITY', 'E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE')
      AND ce.obsoleto_dal IS NULL),
  'E_LISTINO_TIPOLOGIA_UTILITY=DATO_ERRATO/true E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE=CONFLITTO_STATO/true',
  '30) i due codici del giro a catalogo, con la classe e la frase italiana');

-- ============================================================
-- 31-33 Modificare un listino (DB-8)
-- ============================================================
-- Due altri tipi: uno si ammette per l'utility nuova e da' il listino C, l'altro no.
CREATE TEMP TABLE _altri ON COMMIT DROP AS
SELECT lt.id, row_number() OVER (ORDER BY lt.id) AS n
  FROM config.listini_tipologie lt
 WHERE lt.attivo AND lt.id <> (SELECT id FROM _t);
DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _altri WHERE n = 1));
END $fx$;
INSERT INTO vendite.listini (codice, descrizione, utility_id, tipologia_id, emittente_soggetto_ruolo_id)
SELECT 'PGTAP-TLU-C', 'pgTAP tipi listino utility', _u.id, a.id, _m.emittente_soggetto_ruolo_id
  FROM _u, _m, _altri a WHERE a.n = 1;
DO $fx$ BEGIN
  PERFORM dbops.fn_pgtap_imposta_tipo_listino_utility((SELECT id FROM _u), (SELECT id FROM _t), false);
END $fx$;

-- L'esito si scrive prima e si asserisce dopo, insieme alla descrizione salvata.
CREATE TEMP TABLE _salvato ON COMMIT DROP AS
SELECT dbops.fn_pgtap_codice_errore(format(
    $q$UPDATE vendite.listini SET descrizione = 'pgTAP corretta', utility_id = %s, tipologia_id = %s
        WHERE codice = 'PGTAP-TLU-A'$q$, (SELECT id FROM _u), (SELECT id FROM _t))) AS errore;
SELECT is(
  (SELECT coalesce(s.errore, 'passa') || '|' || l.descrizione
     FROM _salvato s, vendite.listini l WHERE l.codice = 'PGTAP-TLU-A'),
  'passa|pgTAP corretta',
  '31) tipo spento: correggere la descrizione del listino rimandando la stessa coppia passa');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$UPDATE vendite.listini SET tipologia_id = %s WHERE codice = 'PGTAP-TLU-C'$q$, (SELECT id FROM _t))),
  'E_LISTINO_TIPOLOGIA_UTILITY',
  '32) … spostare sul tipo spento un listino di un altro tipo e'' rifiutato');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $q$UPDATE vendite.listini SET tipologia_id = %s WHERE codice = 'PGTAP-TLU-A'$q$, (SELECT id FROM _altri WHERE n = 2))),
  'E_LISTINO_TIPOLOGIA_UTILITY',
  '33) … e portare il listino su un tipo mai ammesso per l''utility anche');

SELECT * FROM finish();

ROLLBACK;
