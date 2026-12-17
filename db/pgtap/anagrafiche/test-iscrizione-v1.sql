-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file passa da anonimo a operatore e ritorno,
--   caso per caso: la strada del verbo la dice chi c'e' in sessione.
-- pgtap-runner: owner
-- pgtap-runner-motivo: le fixture aprono l'utility all'iscrizione
--   (emittenti_fiscali_utilities), scrivono un override per azienda
--   (config.parameter_overrides) e il livello d'area di un operatore
--   (config.user_override_aree): non sono strade dell'app. I verbi sono
--   SECURITY DEFINER e girano come girano per l'app; che l'app li esegua e non
--   esegua le interne lo dicono i test 1 e 2.
-- pgTAP test per Zero ERP
--
-- L'iscrizione da se': la domanda, la conferma col token, l'approvazione e il
-- rifiuto dell'operatore, il freno per provenienza.
--   anagrafiche.fn_registra_iscrizione            20261207-04; i vincoli della prova per nome 20261208-71;
--                                                 la natura dichiarata per il cliente 20261208-84
--   anagrafiche.fn_iscrizione_del_token           20261206-70
--   anagrafiche.fn_applica_conferma_iscrizione    20261206-71 (interna)
--   anagrafiche.fn_conferma_iscrizione            20261206-72
--   anagrafiche.fn_approva_iscrizione             20261206-73; il livello dei figli 20261211-09
--   anagrafiche.fn_rifiuta_iscrizione             20261206-74; il testo in motivo_rifiuto 20261208-02
--   anagrafiche.fn_esito_conferma_iscrizione      20261206-68 (interna); il privato dal BB 20261217-28
--   anagrafiche.fn_crea_soggetto_da_iscrizione    20261206-67 (interna)
--   anagrafiche.fn_iscrizione_cliente_proposto    20261207-05
--   anagrafiche.fn_crea_billing_account           20261207-06 (il canale)
--   anagrafiche.iscrizioni.indirizzi, chk_iscrizioni_motivo   20261206-69
--   config.iscrizioni_provenienze                 20261206-63, -64
--   la postura                                    90_end/20261206-75
--   CSV parameters id 66 … 74, parameter_fk_surrogate id 11 … 14, codici E_ISCRIZIONE_*
-- Brief: brief-db-accessi-area-clienti §5.6.5 punto 8, §5.15.14 (lotto L8);
--   Q-L8-1 … Q-L8-14.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): tre aziende. A apre all'iscrizione
--   una utility e ne gestisce un'altra chiusa; B gestisce la stessa ma non la
--   apre; C ne apre due. Ogni domanda passa dal verbo vero, con gli indirizzi
--   che la natura vuole. Le email e i codici fiscali sono nuovi a ogni corsa.
--
-- ⚠️ I vincoli: le fixture escono IMMEDIATE (dbops.fn_pgtap_crea_emittente_operatore),
--   una transazione del backend e' DEFERRED. pg_temp.codice e pg_temp.esegui
--   chiamano ogni verbo fra DEFERRED e IMMEDIATE, come un COMMIT: i guard
--   differiti dei soggetti parlano a creazione finita.
--
-- Elenco test (plan 56):
--   La postura
--    1) i cinque verbi sono SECURITY DEFINER, l'app li esegue, PUBLIC no
--    2) le tre interne: l'app non le esegue
--    3) il freno: l'app lo legge e non lo scrive
--   La domanda
--    4) ⛔ un utente in sessione: E_SCRIPT_CHIAMATA_NON_VALIDA (Q-L8-1)
--    5) ⛔ una porta che non c'e': E_PORTA_NON_TROVATA
--    6) ⛔ l'azienda non apre nessuna utility: E_ISCRIZIONE_CHIUSA
--    7) ⛔ un'utility non aperta: E_ISCRIZIONE_UTILITY_NON_APERTA
--    8) ⛔ due aperte e nessuna scelta: E_ISCRIZIONE_UTILITY_DA_SCEGLIERE
--    9) ⛔ senza indirizzi: il codice del guard degli indirizzi (prova della nascita)
--   10) la domanda nasce IN_ATTESA, col token ISCRIZIONE e gli indirizzi; il
--       soggetto no (la prova si annulla); la scadenza e' quella del token
--   11) la stessa domanda di nuovo la sostituisce (D-P7): stessa riga, un token
--   12) il token dice che serve la password; un token che non c'e': E_TOKEN
--   La conferma, soggetto nuovo (R-1)
--   13) ⛔ senza password: E_ISCRIZIONE_PASSWORD_MANCANTE, e il token resta da usare
--   14) la conferma: CONFERMATA, con la credenziale e la veste
--   15) il soggetto nasce da verificare, con gli indirizzi della domanda
--   16) il cliente sotto A, il conto PORTALE con la categoria e la fatturazione
--       dei parametri (Q-L8-12, Q-L8-13); la veste CLIENTE accesa su A
--   17) la domanda CONFERMATA scade 30 giorni dopo l'esito
--   18) ⛔ lo stesso token di nuovo: E_TOKEN
--   L'aggancio (R-2) e l'override dell'azienda
--   19) ⛔ un override con una categoria che non c'e': rifiutato alla scrittura
--   20) un privato verificato con l'email fra i contatti: AGGANCIA, cliente
--       nuovo sotto A con la categoria dell'override di A; il ruolo cliente
--       nuovo prende come Fatturazione l'indirizzo del soggetto (Q-L8-14)
--   La richiesta e l'approvazione (Q-L8-8, Q-L8-11)
--   21) un soggetto da verificare: la conferma lo manda all'operatore,
--       RICHIESTA col motivo DA_VERIFICARE, senza scadenza
--   22) ⛔ un operatore senza livello: E_PERMESSO_NEGATO
--   23) ⛔ un operatore di un'altra azienda: E_ISCRIZIONE_ALTRA_AZIENDA
--   24) ⛔ una domanda che non c'e': E_ISCRIZIONE_NON_TROVATA
--   25) l'approvazione: CONFERMATA, firmata, il motivo resta; credenziale
--       nuova, veste spenta, serve l'invito
--   26) ⛔ approvare di nuovo: E_ISCRIZIONE_NON_IN_RICHIESTA
--   Il rifiuto
--   27) l'email non fra i contatti: RICHIESTA, EMAIL_NON_TRA_I_CONTATTI
--   28) ⛔ rifiutare senza motivo: E_ISCRIZIONE_MOTIVO_OBBLIGATORIO
--   29) il rifiuto: RIFIUTATA, il codice della richiesta resta, il testo in
--       motivo_rifiuto (20261208-01, -02), firmata, con la scadenza
--   30) ⛔ rifiutare di nuovo: E_ISCRIZIONE_NON_IN_RICHIESTA
--   Gli altri esiti (la tabella del punto 8)
--   31) PARTITA_IVA: un privato con partita IVA va all'operatore
--   32) ALTRA_PERSONA: la credenziale ha una veste su un'altra persona fisica,
--       col soggetto e senza
--   33) una domanda di societa' senza soggetto con la stessa credenziale: NUOVO
--   34) VESTE_REVOCATA: la conferma chiude la domanda RIFIUTATA (R-4)
--   Il freno (Q-L8-2)
--   35) la quinta domanda nella finestra accende il freno
--   36) ⛔ la sesta: E_ISCRIZIONE_FRENATA
--   37) passata la finestra si riparte da uno
--   La scadenza della riga del freno (Q-L8-15), con finestra e blocco oltre il ttl
--   38) la riga nuova scade a fine finestra, non a ultima domanda + ttl
--   39) la riga frenata scade a fine freno
--   La forma
--   40) un'email di 254 caratteri passa la domanda e la conferma (Q-L8-7)
--   41) i dieci codici E_ISCRIZIONE_* sono a catalogo con la loro classe
--       (E_ISCRIZIONE_PASSWORD_NON_VALIDA, R-A-3, lo emette il backend)
--   42) i parametri dell'iscrizione: il valore di sistema e l'override
--   Una transazione sola (R-A-4)
--   43) domanda e conferma nella stessa transazione: la conferma passa, CONFERMATA
--   44) la domanda con un controllo differito di chi chiama gia' in coda: passa, e
--       il controllo resta di chi chiama, che lo sistema prima del COMMIT (la prova
--       della nascita fa scattare solo i vincoli delle tabelle che scrive)
--   Chi puo' decidere una domanda (R-B6-2)
--   45) la check: [] per la propria azienda in RICHIESTA; ALTRA_AZIENDA per un'altra
--       azienda; NON_IN_RICHIESTA per una chiusa; [] per una che non c'e'; NULL rifiutato
--   46) la vista delle azioni: le due coppie di colonne dicono il primo motivo, NULL se si decide
--   47) PRESIDIO: i due verbi non scrivono piu' il confronto con l'azienda ne' lo stato
--       (rifiuto): lo chiedono alla check (linee-guida-sql §12.5.2)
--   48) il rifiuto dall'operatore di un'altra azienda: E_ISCRIZIONE_ALTRA_AZIENDA, dalla check
--   49) l'ordine del rifiuto: una domanda gia' chiusa, senza motivo, dice lo stato
--       (E_ISCRIZIONE_NON_IN_RICHIESTA) e non il motivo mancante: azienda e stato prima del motivo
--   La natura dichiarata, per il ruolo cliente (R-A-2)
--   50) ⛔ la matrice del cliente costruita: la riga della natura dichiarata (persona fisica)
--       spenta, le altre accese: la domanda e' rifiutata,
--       E_RUOLO_NATURA_NON_AMMESSA sul campo tipo_soggetto_dettaglio_id, e non e' scritta;
--       per un soggetto che c'e' gia' la stessa risposta (il rifiuto non dice che esiste)
--   51) ⛔ tutte le righe del cliente spente (il controesempio del BE, Q-A2-a): il ruolo
--       resta vincolato, la domanda e' rifiutata
--   52) nessuna riga per il cliente: le nature sono libere, la domanda passa
--   Il livello dei figli che nascono col cliente
--   53) ⛔ TUTTO sull'area, indirizzo in LETTURA: non approva, E_PERMESSO_NEGATO
--   54) ⛔ TUTTO sull'area, contatto in LETTURA: non approva, E_PERMESSO_NEGATO
--   55) con tutti e due BLOCCATI il rifiuto passa: non fa nascere niente
--   La ditta individuale non e' un privato (20261217-28)
--   56) una ditta individuale senza partita IVA scritta: RICHIESTA, PARTITA_IVA
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(56);

-- Esegue un'istruzione fra DEFERRED e IMMEDIATE e ne restituisce il nome del
-- vincolo (il codice d'errore del dominio), lo SQLSTATE per un altro errore,
-- 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome di vincolo, nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- Esegue un'istruzione che rende una riga, fra DEFERRED e IMMEDIATE.
CREATE OR REPLACE FUNCTION pg_temp.esegui(p_sql text) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v_riga jsonb;  -- la riga resa: nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE format('SELECT to_jsonb(x) FROM (%s) x', p_sql) INTO v_riga;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN v_riga;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.anonimo() RETURNS void
LANGUAGE sql AS $$ SELECT set_config('app.current_user_id', '', true) $$;

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) AS k;

CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'C' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- Le due utility senza PDP: la prima aperta da A e da C, gestita da B; la
-- seconda gestita da A chiusa, aperta da C.
CREATE TEMP TABLE _u AS
SELECT u.id, row_number() OVER (ORDER BY u.id) AS n
  FROM config.utilities u
 WHERE NOT u.richiede_pdp
 ORDER BY u.id
 LIMIT 2;
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id, aperta_iscrizione)
SELECT m.soggetto_ruolo_id, u.id,
       (m.lato = 'A' AND u.n = 1) OR m.lato = 'C'
  FROM _mondi m CROSS JOIN _u u
 WHERE m.lato <> 'B' OR u.n = 1
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id)
DO UPDATE SET aperta_iscrizione = EXCLUDED.aperta_iscrizione;

-- Una porta per azienda: prima la porta, poi il suo indirizzo.
CREATE TEMP TABLE _pid AS
SELECT m.lato, m.soggetto_ruolo_id AS azienda, m.emittente_fiscale_id AS ef, m.auth_user_id AS operatore,
       dbops.fn_pgtap_crea_porta(m.soggetto_ruolo_id) AS porta
  FROM _mondi m;
CREATE TEMP TABLE _porte AS
SELECT x.*, p.indirizzo
  FROM _pid x JOIN anagrafiche.emittenti_fiscali_porte p ON p.id = x.porta;

-- Il privato italiano: la natura, e gli indirizzi che vuole (il primo tipo
-- obbligatorio; la nascita copia gli altri).
CREATE TEMP TABLE _c AS
SELECT d.id AS natura,
       script.fn_stato_id_da_iso2('IT') AS stato,
       (SELECT id FROM _u WHERE n = 1) AS utility,
       jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
           'tipo_indirizzo_id', (SELECT m.tipo_indirizzo_id
                                   FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
                                  WHERE m.tipo_soggetto_dettaglio_id = d.id
                                    AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
                                            d.id, m.tipo_indirizzo_id, script.fn_data_operativa())
                                  ORDER BY m.tipo_indirizzo_id LIMIT 1),
           'indirizzo_libero',  'Via pgTAP 1',
           'stato_id',          d.stato_id,
           'comune_id',         f.comune_id,
           'codice_postale_id', f.codice_postale_id,
           'locality',          f.locality,
           'postal_code',       f.postal_code))) AS indirizzi
  FROM config.tipi_soggetto_dettaglio d
 CROSS JOIN LATERAL dbops.fn_pgtap_indirizzo_libero_forma(d.stato_id::integer) f
 WHERE d.codice_interno = 'PR' AND d.stato_id = script.fn_stato_id_da_iso2('IT');

-- L'istruzione della domanda di un privato.
CREATE OR REPLACE FUNCTION pg_temp.domanda(
    p_lato text, p_email text, p_cf text, p_cognome text, p_nome text, p_token text,
    p_provenienza text DEFAULT '192.0.2.1', p_utility integer DEFAULT NULL,
    p_indirizzi jsonb DEFAULT NULL, p_sesso text DEFAULT 'M', p_nascita date DEFAULT '1980-05-17',
    p_indirizzo text DEFAULT NULL, p_piva text DEFAULT NULL)
RETURNS text LANGUAGE sql AS $$
    SELECT format(
        'SELECT * FROM anagrafiche.fn_registra_iscrizione(p_indirizzo := %L, p_email := %L, '
        'p_tipo_soggetto_dettaglio_id := %s, p_token_hash := %L, p_provenienza := %L, p_utility_id := %s, '
        'p_stato_iso2 := ''IT'', p_codice_fiscale := %L, p_cognome := %L, p_nome := %L, p_sesso := %L, '
        'p_data_nascita := %L, p_indirizzi := %L, p_partita_iva := %L)',
        COALESCE(p_indirizzo, (SELECT indirizzo FROM _porte WHERE lato = p_lato)),
        p_email, (SELECT natura FROM _c), p_token, p_provenienza,
        COALESCE(p_utility::text, 'NULL'), p_cf, p_cognome, p_nome, p_sesso, p_nascita,
        COALESCE(p_indirizzi, (SELECT indirizzi FROM _c)), p_piva)
$$;

-- Un'email nuova a ogni corsa.
CREATE OR REPLACE FUNCTION pg_temp.email(p_chi text) RETURNS text
LANGUAGE sql AS $$ SELECT p_chi || '-' || (SELECT k FROM _k) || '@pgtap.test' $$;

-- Il livello TUTTO sull'area dei clienti, per l'operatore.
CREATE OR REPLACE FUNCTION pg_temp.livello_clienti(p_auth integer) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO config.user_override_aree (auth_user_id, area_id, livello)
    SELECT p_auth, af.id, 'TUTTO'
      FROM config.aree_funzionali af
     WHERE af.schema_db = script.fn_area_di_oggetto('anagrafiche', 'cliente')
    ON CONFLICT (auth_user_id, area_id) DO UPDATE SET livello = EXCLUDED.livello
$$;

-- I codici fiscali dei privati nuovi: liberi e coerenti con nome, sesso e nascita.
CREATE TEMP TABLE _cf AS
SELECT x.chi, dbops.fn_pgtap_cf_libero(x.cognome, x.nome, 'M', DATE '1980-05-17') AS cf, x.cognome, x.nome
  FROM (VALUES ('nuovo', 'Iscritto', 'Primo'), ('lungo', 'Lunghi', 'Secondo'),
               ('freno', 'Frenati', 'Terzo'), ('altra', 'Altri', 'Quarto'),
               ('stessa', 'Stessi', 'Quinto'), ('coda', 'Codati', 'Sesto')) x(chi, cognome, nome);

-- I soggetti che ci sono gia': verificato, da verificare, senza l'email, con
-- partita IVA, un altro privato. L'email della domanda sta fra i contatti di tutti, tranne l'estraneo.
CREATE TEMP TABLE _s AS
SELECT x.chi, dbops.fn_pgtap_crea_soggetto_pf(x.cognome, 'Esistente', NULL, script.fn_stato_id_da_iso2('IT'), x.piva) AS id
  FROM (VALUES ('aggancia', 'Agganciati', NULL::text), ('verifica', 'Verificandi', NULL),
               ('estraneo', 'Estranei', NULL), ('piva', 'Partiteiva', dbops.fn_pgtap_piva_libera()),
               ('altro', 'Altrimenti', NULL)) x(chi, cognome, piva);
UPDATE anagrafiche.contatti c
   SET email = pg_temp.email(s.chi)
  FROM _s s
 WHERE c.soggetto_id = s.id AND s.chi IN ('aggancia', 'verifica', 'piva', 'altro');
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT id FROM _s WHERE chi = 'verifica'));

-- Il codice fiscale, il cognome e il nome di un soggetto che c'e'.
CREATE OR REPLACE FUNCTION pg_temp.del_soggetto(p_chi text, p_email text, p_token text, p_lato text DEFAULT 'A')
RETURNS text LANGUAGE sql AS $$
    SELECT pg_temp.domanda(p_lato, p_email, s.codice_fiscale, s.cognome, s.nome, p_token,
                           '192.0.2.' || (10 + length(p_chi)), p_sesso := s.sesso, p_nascita := s.data_nascita,
                           p_piva := s.partita_iva)
      FROM anagrafiche.soggetti s WHERE s.id = (SELECT id FROM _s WHERE chi = p_chi)
$$;

SELECT pg_temp.anonimo();

-- ============================================================
-- La postura
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname || ':' || p.prosecdef || ':' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
                       || ':' || COALESCE((SELECT bool_or(a.grantee = 0) FROM aclexplode(p.proacl) a), false),
                       ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'anagrafiche'::regnamespace
        AND p.proname IN ('fn_registra_iscrizione', 'fn_iscrizione_del_token', 'fn_conferma_iscrizione',
                          'fn_approva_iscrizione', 'fn_rifiuta_iscrizione')),
    'fn_approva_iscrizione:true:true:false,fn_conferma_iscrizione:true:true:false,'
    'fn_iscrizione_del_token:true:true:false,fn_registra_iscrizione:true:true:false,'
    'fn_rifiuta_iscrizione:true:true:false',
    '1. i cinque verbi sono DEFINER, l''app li esegue, PUBLIC no');

SELECT is(
    (SELECT string_agg(p.proname || ':' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'), ','
                       ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'anagrafiche'::regnamespace
        AND p.proname IN ('fn_applica_conferma_iscrizione', 'fn_esito_conferma_iscrizione',
                          'fn_crea_soggetto_da_iscrizione')),
    'fn_applica_conferma_iscrizione:false,fn_crea_soggetto_da_iscrizione:false,fn_esito_conferma_iscrizione:false',
    '2. le tre interne: l''app non le esegue');

SELECT is(
    concat_ws('|',
        has_table_privilege('zeroerp_app', 'config.iscrizioni_provenienze', 'SELECT'),
        has_table_privilege('zeroerp_app', 'config.iscrizioni_provenienze', 'INSERT'),
        has_table_privilege('zeroerp_app', 'config.iscrizioni_provenienze', 'UPDATE'),
        has_table_privilege('zeroerp_app', 'config.iscrizioni_provenienze', 'DELETE')),
    't|f|f|f',
    '3. il freno: l''app lo legge e non lo scrive');

-- ============================================================
-- La domanda
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-sessione'))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '4. un utente in sessione: la domanda e'' anonima');
SELECT pg_temp.anonimo();

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-porta'),
                                   p_indirizzo := 'https://nessuna-porta-' || (SELECT k FROM _k) || '.test')),
    'E_PORTA_NON_TROVATA',
    '5. una porta che non c''e''');

SELECT is(
    pg_temp.codice(pg_temp.domanda('B', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-chiusa'))),
    'E_ISCRIZIONE_CHIUSA',
    '6. l''azienda non apre nessuna utility all''iscrizione');

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-non-aperta'),
                                   p_utility := (SELECT id FROM _u WHERE n = 2))),
    'E_ISCRIZIONE_UTILITY_NON_APERTA',
    '7. un''utility che l''azienda gestisce ma non apre');

SELECT is(
    pg_temp.codice(pg_temp.domanda('C', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-da-scegliere'))),
    'E_ISCRIZIONE_UTILITY_DA_SCEGLIERE',
    '8. due utility aperte e nessuna scelta');

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                   'Iscritto', 'Primo', md5('t-senza-indirizzi'), p_indirizzi := '[]')),
    'E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO',
    '9. senza indirizzi la prova della nascita risponde col guard degli indirizzi');

CREATE TEMP TABLE _r1 AS
SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                      'Iscritto', 'Primo', md5('t-nuovo-1' || (SELECT k FROM _k)))) AS r;
SELECT is(
    (SELECT i.stato || '|' || (i.indirizzi = (SELECT indirizzi FROM _c)) || '|' || t.tipo || '|'
            || (t.scadenza = (r.r ->> 'scadenza')::timestamptz) || '|' || (i.cleanup_at = t.scadenza) || '|'
            || (SELECT count(*) FROM anagrafiche.soggetti s WHERE s.codice_fiscale = i.codice_fiscale)
       FROM _r1 r
       JOIN anagrafiche.iscrizioni i ON i.id = (r.r ->> 'iscrizione_id')::bigint
       JOIN config.token_monouso t ON t.iscrizione_id = i.id),
    'IN_ATTESA|true|ISCRIZIONE|true|true|0',
    '10. la domanda nasce IN_ATTESA col token e gli indirizzi; il soggetto no');

CREATE TEMP TABLE _r1b AS
SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('nuovo'), (SELECT cf FROM _cf WHERE chi = 'nuovo'),
                                      'Iscritto', 'Primo', md5('t-nuovo-2' || (SELECT k FROM _k)))) AS r;
SELECT is(
    (SELECT ((SELECT r ->> 'iscrizione_id' FROM _r1b) = (SELECT r ->> 'iscrizione_id' FROM _r1)) || '|'
            || (SELECT string_agg((t.token_hash = md5('t-nuovo-2' || (SELECT k FROM _k)))::text, ',')
                  FROM config.token_monouso t WHERE t.iscrizione_id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r1))),
    'true|true',
    '11. la stessa domanda la sostituisce: stessa riga, un token solo, il nuovo');

SELECT is(
    concat_ws('|',
        anagrafiche.fn_iscrizione_del_token(md5('t-nuovo-2' || (SELECT k FROM _k)))::text,
        pg_temp.codice(format('SELECT anagrafiche.fn_iscrizione_del_token(%L)', md5('nessuno' || (SELECT k FROM _k))))),
    'true|E_TOKEN',
    '12. il token dice che serve la password; un token che non c''e'': E_TOKEN');

-- ============================================================
-- La conferma, soggetto nuovo
-- ============================================================
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, NULL, ''192.0.2.1'')',
                          md5('t-nuovo-2' || (SELECT k FROM _k))))
    || '|' || (SELECT COALESCE(t.utilizzato_at::text, 'da usare') FROM config.token_monouso t
                WHERE t.token_hash = md5('t-nuovo-2' || (SELECT k FROM _k))),
    'E_ISCRIZIONE_PASSWORD_MANCANTE|da usare',
    '13. senza password la conferma si ferma, e il token resta da usare');

CREATE TEMP TABLE _c1 AS
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.1'')',
                             md5('t-nuovo-2' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$x')) AS r;
SELECT is(
    (SELECT (r ->> 'esito') || '|' || (r ->> 'auth_user_id' IS NOT NULL) || '|' || (r ->> 'identita_id' IS NOT NULL)
       FROM _c1),
    'CONFERMATA|true|true',
    '14. la conferma: CONFERMATA, con la credenziale e la veste');

CREATE TEMP TABLE _i1 AS
SELECT i.* FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r1);
SELECT is(
    (SELECT s.da_verificare || '|' || (SELECT count(*) > 0 FROM anagrafiche.indirizzi_soggetti x WHERE x.soggetto_id = s.id)
            || '|' || (SELECT count(*) FROM anagrafiche.contatti c WHERE c.soggetto_id = s.id
                                                                     AND c.email = pg_temp.email('nuovo'))
       FROM anagrafiche.soggetti s WHERE s.id = (SELECT soggetto_id FROM _i1)),
    'true|true|1',
    '15. il soggetto nasce da verificare, con gli indirizzi e l''email della domanda');

SELECT is(
    (SELECT ba.canale_origine::text || '|' || cc.codice_interno || '|' || ba.fatturazione_ordini || '|'
            || (e.emittente_soggetto_ruolo_id = (SELECT azienda FROM _porte WHERE lato = 'A')) || '|'
            || (SELECT idg.attivo || ':' || idg.ruolo_applicativo
                  FROM anagrafiche.identita_digitali idg WHERE idg.id = (SELECT (r ->> 'identita_id')::bigint FROM _c1))
       FROM anagrafiche.clienti c
       JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id
       JOIN anagrafiche.categorie_clienti cc ON cc.id = ba.categoria_cliente_id
       JOIN anagrafiche.emittenti_fiscali_billing_account e ON e.billing_account_id = ba.id
      WHERE c.id = (SELECT cliente_id FROM _i1)),
    'PORTALE|' || (SELECT default_value FROM config.parameters WHERE code = 'iscrizione_categoria_cliente')
    || '|' || (SELECT default_value FROM config.parameters WHERE code = 'iscrizione_fatturazione_ordini')
    || '|true|true:CLIENTE',
    '16. il cliente sotto A, il conto PORTALE coi parametri, la veste CLIENTE accesa');

SELECT is(
    (SELECT stato || '|' || (cleanup_at = esito_at + interval '30 days') || '|' || COALESCE(esito_da_user_id::text, 'nessuno')
       FROM _i1),
    'CONFERMATA|true|nessuno',
    '17. la domanda CONFERMATA, senza firma, scade 30 giorni dopo l''esito');

SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.1'')',
                          md5('t-nuovo-2' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$x')),
    'E_TOKEN',
    '18. lo stesso token di nuovo: E_TOKEN');

-- ============================================================
-- L'aggancio e l'override dell'azienda
-- ============================================================
SELECT is(
    pg_temp.codice(format(
        'INSERT INTO config.parameter_overrides (parameter_id, overridden_value, emittente_fiscale_id) '
        'VALUES ((SELECT id FROM config.parameters WHERE code = ''iscrizione_categoria_cliente''), %L, %s)',
        'NESSUNA-' || (SELECT k FROM _k), (SELECT ef FROM _porte WHERE lato = 'A'))),
    'E_PARAMETER_OVERRIDE_VALUE_INVALID',
    '19. un override con una categoria che non c''e'' e'' rifiutato alla scrittura');

-- La categoria di A: un'altra da quella di sistema.
CREATE TEMP TABLE _cat AS
SELECT cc.codice_interno
  FROM anagrafiche.categorie_clienti cc
 WHERE cc.attivo
   AND cc.codice_interno <> (SELECT default_value FROM config.parameters WHERE code = 'iscrizione_categoria_cliente')
 ORDER BY cc.ordinamento
 LIMIT 1;
INSERT INTO config.parameter_overrides (parameter_id, overridden_value, emittente_fiscale_id)
VALUES ((SELECT id FROM config.parameters WHERE code = 'iscrizione_categoria_cliente'),
        (SELECT codice_interno FROM _cat), (SELECT ef FROM _porte WHERE lato = 'A'));

CREATE TEMP TABLE _r2 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('aggancia', pg_temp.email('aggancia'), md5('t-aggancia' || (SELECT k FROM _k)))) AS r;
CREATE TEMP TABLE _c2 AS
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.2'')',
                             md5('t-aggancia' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$y')) AS r;
SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c2) || '|' || (i.soggetto_id = (SELECT id FROM _s WHERE chi = 'aggancia'))
            || '|' || cc.codice_interno || '|' || ba.canale_origine || '|'
            || (SELECT string_agg(t.codice_interno, ',')
                  FROM anagrafiche.indirizzi ir JOIN config.tipi_indirizzi t ON t.id = ir.tipo_indirizzo_id
                 WHERE ir.soggetto_ruolo_id = c.soggetto_ruolo_id)
       FROM anagrafiche.iscrizioni i
       JOIN anagrafiche.clienti c ON c.id = i.cliente_id
       JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id
       JOIN anagrafiche.categorie_clienti cc ON cc.id = ba.categoria_cliente_id
      WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r2)),
    'CONFERMATA|true|' || (SELECT codice_interno FROM _cat) || '|PORTALE|FATT',
    '20. AGGANCIA: il soggetto che c''era, cliente nuovo sotto A con la categoria dell''override; il ruolo '
    'prende come Fatturazione l''indirizzo del soggetto');

-- ============================================================
-- La richiesta e l'approvazione
-- ============================================================
CREATE TEMP TABLE _r3 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('verifica', pg_temp.email('verifica'), md5('t-verifica' || (SELECT k FROM _k)))) AS r;
CREATE TEMP TABLE _c3 AS
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.3'')',
                             md5('t-verifica' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$z')) AS r;
SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c3) || '|' || COALESCE((SELECT r ->> 'auth_user_id' FROM _c3), 'nessuno')
            || '|' || i.stato || '|' || i.motivo || '|' || COALESCE(i.cleanup_at::text, 'nessuna')
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r3)),
    'RICHIESTA|nessuno|RICHIESTA|DA_VERIFICARE|nessuna',
    '21. un soggetto da verificare: RICHIESTA col motivo, senza scadenza');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)',
                          (SELECT r ->> 'iscrizione_id' FROM _r3))),
    'E_PERMESSO_NEGATO',
    '22. un operatore senza livello sui clienti non approva');

SELECT pg_temp.livello_clienti((SELECT operatore FROM _porte WHERE lato = 'A'));
SELECT pg_temp.livello_clienti((SELECT operatore FROM _porte WHERE lato = 'B'));

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'B')); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)',
                          (SELECT r ->> 'iscrizione_id' FROM _r3))),
    'E_ISCRIZIONE_ALTRA_AZIENDA',
    '23. l''operatore di un''altra azienda non approva');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice('SELECT * FROM anagrafiche.fn_approva_iscrizione(-1)'),
    'E_ISCRIZIONE_NON_TROVATA',
    '24. una domanda che non c''e''');

CREATE TEMP TABLE _a3 AS
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)',
                             (SELECT r ->> 'iscrizione_id' FROM _r3))) AS r;
SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _a3) || '|' || (SELECT r ->> 'serve_invito' FROM _a3) || '|'
            || i.motivo || '|' || (i.esito_da_user_id = (SELECT operatore FROM _porte WHERE lato = 'A')) || '|'
            || (SELECT idg.attivo FROM anagrafiche.identita_digitali idg
                 WHERE idg.id = (SELECT (r ->> 'identita_id')::bigint FROM _a3))
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r3)),
    'CONFERMATA|true|DA_VERIFICARE|true|false',
    '25. l''approvazione: CONFERMATA, firmata, il motivo resta; la veste nasce spenta e serve l''invito');

SELECT is(
    pg_temp.codice(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)',
                          (SELECT r ->> 'iscrizione_id' FROM _r3))),
    'E_ISCRIZIONE_NON_IN_RICHIESTA',
    '26. approvare di nuovo: la domanda non e'' piu'' in richiesta');

-- ============================================================
-- Il rifiuto
-- ============================================================
SELECT pg_temp.anonimo();
CREATE TEMP TABLE _r4 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('estraneo', pg_temp.email('estraneo'), md5('t-estraneo' || (SELECT k FROM _k)))) AS r;
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.4'')',
                             md5('t-estraneo' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$w'));
SELECT is(
    (SELECT i.stato || '|' || i.motivo
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r4)),
    'RICHIESTA|EMAIL_NON_TRA_I_CONTATTI',
    '27. l''email non fra i contatti del soggetto: all''operatore');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''  '')',
                          (SELECT r ->> 'iscrizione_id' FROM _r4))),
    'E_ISCRIZIONE_MOTIVO_OBBLIGATORIO',
    '28. rifiutare senza motivo');

SELECT pg_temp.esegui(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''Non e'''' il titolare'')',
                             (SELECT r ->> 'iscrizione_id' FROM _r4)));
SELECT is(
    (SELECT i.stato || '|' || i.motivo || '|' || i.motivo_rifiuto
            || '|' || (i.esito_da_user_id = (SELECT operatore FROM _porte WHERE lato = 'A'))
            || '|' || (i.cleanup_at = i.esito_at + interval '30 days')
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r4)),
    'RIFIUTATA|EMAIL_NON_TRA_I_CONTATTI|Non e'' il titolare|true|true',
    '29. il rifiuto: RIFIUTATA, il codice della richiesta resta e il testo va in motivo_rifiuto, firmata, con la scadenza');

SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''di nuovo'')',
                          (SELECT r ->> 'iscrizione_id' FROM _r4))),
    'E_ISCRIZIONE_NON_IN_RICHIESTA',
    '30. rifiutare di nuovo');

-- ============================================================
-- Gli altri esiti
-- ============================================================
SELECT pg_temp.anonimo();
CREATE TEMP TABLE _r5 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('piva', pg_temp.email('piva'), md5('t-piva' || (SELECT k FROM _k)))) AS r;
SELECT is(
    (SELECT d.esito || '|' || d.motivo
       FROM anagrafiche.fn_esito_conferma_iscrizione((SELECT (r ->> 'iscrizione_id')::bigint FROM _r5)) d),
    'RICHIESTA|PARTITA_IVA',
    '31. un privato con partita IVA va all''operatore');

-- La credenziale dell'aggancio ha la veste su «aggancia»: domandare con la
-- stessa email per un'altra persona, che c'e' o che non c'e'.
CREATE TEMP TABLE _r6 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('altro', pg_temp.email('aggancia'), md5('t-altro' || (SELECT k FROM _k)))) AS r1,
       pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('aggancia'), (SELECT cf FROM _cf WHERE chi = 'altra'),
                                      'Altri', 'Quarto', md5('t-altra' || (SELECT k FROM _k)), '192.0.2.6')) AS r2;
SELECT is(
    (SELECT string_agg(d.esito || ':' || d.motivo, '|' ORDER BY x.n)
       FROM (VALUES (1, (SELECT (r1 ->> 'iscrizione_id')::bigint FROM _r6)),
                    (2, (SELECT (r2 ->> 'iscrizione_id')::bigint FROM _r6))) x(n, id)
      CROSS JOIN LATERAL anagrafiche.fn_esito_conferma_iscrizione(x.id) d),
    'RICHIESTA:ALTRA_PERSONA|RICHIESTA:ALTRA_PERSONA',
    '32. la credenziale ha una veste su un''altra persona: col soggetto e senza');

-- Una societa' senza soggetto, con la stessa credenziale: la domanda nasce
-- dal proprietario (la natura SC vuole i dati societari, fuori da qui).
INSERT INTO anagrafiche.iscrizioni (porta_id, emittente_soggetto_ruolo_id, utility_id, email,
                                    tipo_soggetto_dettaglio_id, stato_id, partita_iva, ragione_sociale,
                                    stato, cleanup_at)
SELECT p.porta, p.azienda, (SELECT utility FROM _c), pg_temp.email('aggancia'),
       (SELECT d.id FROM config.tipi_soggetto_dettaglio d
         WHERE d.codice_interno = 'SC' AND d.stato_id = (SELECT stato FROM _c)),
       (SELECT stato FROM _c), dbops.fn_pgtap_piva_libera(), 'Societa'' pgTAP', 'IN_ATTESA', now() + interval '1 day'
  FROM _porte p WHERE p.lato = 'A';
SELECT is(
    (SELECT d.esito
       FROM anagrafiche.iscrizioni i
      CROSS JOIN LATERAL anagrafiche.fn_esito_conferma_iscrizione(i.id) d
      WHERE i.email = pg_temp.email('aggancia') AND i.ragione_sociale = 'Societa'' pgTAP'),
    'NUOVO',
    '33. una societa'' senza soggetto con la stessa credenziale: NUOVO (altra persona e'' solo fra privati)');

-- La veste di «aggancia» su A revocata: la conferma chiude la domanda.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT anagrafiche.fn_revoca_veste((SELECT (r ->> 'identita_id')::bigint FROM _c2));
SELECT pg_temp.anonimo();
CREATE TEMP TABLE _r7 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('aggancia', pg_temp.email('aggancia'), md5('t-revocata' || (SELECT k FROM _k)))) AS r;
CREATE TEMP TABLE _c7 AS
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, NULL, ''192.0.2.7'')',
                             md5('t-revocata' || (SELECT k FROM _k)))) AS r;
SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c7) || '|' || i.stato || '|' || i.motivo
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r7)),
    'RIFIUTATA|RIFIUTATA|VESTE_REVOCATA',
    '34. la veste revocata: la conferma chiude la domanda (la revoca tiene)');

-- ============================================================
-- Il freno
-- ============================================================
INSERT INTO config.iscrizioni_provenienze (provenienza, domande, ultima_domanda_at)
VALUES ('198.51.100.77', (SELECT script.fn_intero_positivo_da_testo(default_value, code, 'pgtap') - 1
                            FROM config.parameters WHERE code = 'iscrizione_freno_max_domande'), now());
SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('freno'), (SELECT cf FROM _cf WHERE chi = 'freno'),
                                      'Frenati', 'Terzo', md5('t-freno-1' || (SELECT k FROM _k)), '198.51.100.77'));
SELECT is(
    (SELECT (pr.domande = (SELECT default_value::int FROM config.parameters WHERE code = 'iscrizione_freno_max_domande'))
            || '|' || (pr.bloccato_fino_a > now())
       FROM config.iscrizioni_provenienze pr WHERE pr.provenienza = '198.51.100.77'),
    'true|true',
    '35. la domanda che arriva alla soglia accende il freno');

SELECT is(
    pg_temp.codice(pg_temp.domanda('A', pg_temp.email('freno'), (SELECT cf FROM _cf WHERE chi = 'freno'),
                                   'Frenati', 'Terzo', md5('t-freno-2' || (SELECT k FROM _k)), '198.51.100.77')),
    'E_ISCRIZIONE_FRENATA',
    '36. la domanda dopo: frenata');

UPDATE config.iscrizioni_provenienze
   SET ultima_domanda_at = now() - interval '1 day', bloccato_fino_a = now() - interval '1 hour'
 WHERE provenienza = '198.51.100.77';
SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('freno'), (SELECT cf FROM _cf WHERE chi = 'freno'),
                                      'Frenati', 'Terzo', md5('t-freno-3' || (SELECT k FROM _k)), '198.51.100.77'));
SELECT is(
    (SELECT pr.domande || '|' || COALESCE(pr.bloccato_fino_a::text, 'libero')
       FROM config.iscrizioni_provenienze pr WHERE pr.provenienza = '198.51.100.77'),
    '1|libero',
    '37. passata la finestra si riparte da uno');

-- La scadenza della riga (Q-L8-15): finestra e blocco piu' lunghi del ttl della
-- regola CLEANUP_AT (un giorno). I parametri tornano come erano dopo i due test.
CREATE TEMP TABLE _par_freno AS
SELECT code, default_value FROM config.parameters
 WHERE code IN ('iscrizione_freno_finestra_minuti', 'iscrizione_freno_blocco_minuti');
UPDATE config.parameters SET default_value = '2000' WHERE code = 'iscrizione_freno_finestra_minuti';
UPDATE config.parameters SET default_value = '3000' WHERE code = 'iscrizione_freno_blocco_minuti';

SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('freno'), (SELECT cf FROM _cf WHERE chi = 'freno'),
                                      'Frenati', 'Terzo', md5('t-freno-4' || (SELECT k FROM _k)), '198.51.100.78'));
SELECT is(
    (SELECT pr.cleanup_at FROM config.iscrizioni_provenienze pr WHERE pr.provenienza = '198.51.100.78'),
    now() + interval '2000 minutes',
    '38. la riga nuova scade a fine finestra (2000 minuti), non a ultima domanda + ttl');

INSERT INTO config.iscrizioni_provenienze (provenienza, domande, ultima_domanda_at)
VALUES ('198.51.100.79', (SELECT script.fn_intero_positivo_da_testo(default_value, code, 'pgtap') - 1
                            FROM config.parameters WHERE code = 'iscrizione_freno_max_domande'), now());
SELECT pg_temp.esegui(pg_temp.domanda('A', pg_temp.email('freno'), (SELECT cf FROM _cf WHERE chi = 'freno'),
                                      'Frenati', 'Terzo', md5('t-freno-5' || (SELECT k FROM _k)), '198.51.100.79'));
SELECT is(
    (SELECT (pr.bloccato_fino_a = now() + interval '3000 minutes') || '|' || (pr.cleanup_at = pr.bloccato_fino_a)
       FROM config.iscrizioni_provenienze pr WHERE pr.provenienza = '198.51.100.79'),
    'true|true',
    '39. la riga frenata scade a fine freno (3000 minuti)');

UPDATE config.parameters p SET default_value = v.default_value FROM _par_freno v WHERE p.code = v.code;

-- ============================================================
-- La forma
-- ============================================================
CREATE TEMP TABLE _lunga AS
SELECT repeat('l', 254 - length('@pgtap.test') - 11) || (SELECT k FROM _k) || '-' || '@pgtap.test' AS email;
SELECT is(
    (SELECT length(email) FROM _lunga) || '|'
    || pg_temp.codice(pg_temp.domanda('A', (SELECT email FROM _lunga), (SELECT cf FROM _cf WHERE chi = 'lungo'),
                                      'Lunghi', 'Secondo', md5('t-lunga' || (SELECT k FROM _k)), '192.0.2.8'))
    || '|' || pg_temp.codice(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.8'')',
                                    md5('t-lunga' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$l')),
    '254|ok|ok',
    '40. un''email di 254 caratteri passa la domanda e la conferma');

SELECT is(
    (SELECT string_agg(codice || '=' || classe, ' | ' ORDER BY codice COLLATE "C")
       FROM config.codici_errore WHERE codice LIKE 'E\_ISCRIZIONE\_%'),
    'E_ISCRIZIONE_ALTRA_AZIENDA=NON_PERMESSO | E_ISCRIZIONE_CHIUSA=NON_DISPONIBILE | '
    'E_ISCRIZIONE_FRENATA=NON_PERMESSO | E_ISCRIZIONE_MOTIVO_OBBLIGATORIO=DATO_ERRATO | '
    'E_ISCRIZIONE_NON_IN_RICHIESTA=CONFLITTO_STATO | E_ISCRIZIONE_NON_TROVATA=NON_TROVATO | '
    'E_ISCRIZIONE_PASSWORD_MANCANTE=DATO_ERRATO | E_ISCRIZIONE_PASSWORD_NON_VALIDA=DATO_ERRATO | '
    'E_ISCRIZIONE_UTILITY_DA_SCEGLIERE=DATO_ERRATO | '
    'E_ISCRIZIONE_UTILITY_NON_APERTA=DATO_ERRATO',
    '41. i dieci codici sono a catalogo con la loro classe');

SELECT is(
    (SELECT string_agg(r::text, '|')
       FROM (SELECT p.categoria_cliente_id = (SELECT id FROM anagrafiche.categorie_clienti
                                                WHERE codice_interno = (SELECT codice_interno FROM _cat)) AS r
               FROM anagrafiche.fn_iscrizione_cliente_proposto((SELECT azienda FROM _porte WHERE lato = 'A')) p
             UNION ALL
             SELECT p.categoria_cliente_id = (SELECT id FROM anagrafiche.categorie_clienti
                                                WHERE codice_interno = (SELECT default_value FROM config.parameters
                                                                         WHERE code = 'iscrizione_categoria_cliente'))
               FROM anagrafiche.fn_iscrizione_cliente_proposto((SELECT azienda FROM _porte WHERE lato = 'B')) p) x),
    'true|true',
    '42. le condizioni di partenza: l''override di A, il valore di sistema per B');

-- ============================================================
-- Una transazione sola (R-A-4)
-- ============================================================
-- Le istruzioni in un solo tratto DEFERRED, come una transazione del backend fino al COMMIT:
--   l'IMMEDIATE finale e' il COMMIT. Rende 'ok', o il nome del vincolo (lo SQLSTATE) del primo rifiuto.
CREATE OR REPLACE FUNCTION pg_temp.in_una_transazione(p_sql text[]) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_sql    text;  -- un'istruzione dell'elenco: nessuna colonna
    v_codice text;  -- un nome di vincolo, nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    FOREACH v_sql IN ARRAY p_sql LOOP
        EXECUTE v_sql;
    END LOOP;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

SELECT pg_temp.anonimo();

-- La domanda e la conferma una dopo l'altra, senza COMMIT in mezzo: la prova della nascita non
--   lascia i vincoli IMMEDIATE a chi viene dopo (il blocco annullato rimette il modo di prima).
-- ⚠️ L'esito si scrive prima e si legge dopo: una lettura nella stessa istruzione della chiamata
--   vede la fotografia di prima, senza le righe che la funzione scrive.
CREATE TEMP TABLE _t43 AS
SELECT pg_temp.in_una_transazione(ARRAY[
        pg_temp.domanda('A', pg_temp.email('stessa'), (SELECT cf FROM _cf WHERE chi = 'stessa'),
                        'Stessi', 'Quinto', md5('t-stessa' || (SELECT k FROM _k)), '192.0.2.20'),
        format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.20'')',
               md5('t-stessa' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$s')]) AS esito;
SELECT is(
    (SELECT esito FROM _t43)
    || '|' || COALESCE((SELECT string_agg(i.stato, ',') FROM anagrafiche.iscrizioni i
                         WHERE i.email = pg_temp.email('stessa')), 'nessuna'),
    'ok|CONFERMATA',
    '43. domanda e conferma nella stessa transazione: la conferma passa');

-- Chi chiama ha gia' in coda un controllo differito (una figlia senza il padre, che scrive dopo):
--   la domanda non lo giudica, e non lo consuma. Il contatore dice quante volte il controllo e'
--   scattato davvero: una sola, al COMMIT. Lo scatto dentro la prova della nascita, se c'e', si
--   annulla con lei, e il controllo deve restare in coda.
CREATE TEMP TABLE _coda_padre (id integer PRIMARY KEY);
CREATE TEMP TABLE _coda_figlia (
    id       integer PRIMARY KEY,
    padre_id integer CONSTRAINT fk_coda_figlia_padre REFERENCES _coda_padre (id) DEFERRABLE INITIALLY DEFERRED);
CREATE TEMP TABLE _coda_scatti (figlia_id integer);
CREATE OR REPLACE FUNCTION pg_temp.trgfn_coda_conta() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO _coda_scatti (figlia_id) VALUES (NEW.id);
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_coda_conta AFTER INSERT ON _coda_figlia
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION pg_temp.trgfn_coda_conta();
CREATE TEMP TABLE _t44 AS
SELECT pg_temp.in_una_transazione(ARRAY[
        'INSERT INTO _coda_figlia (id, padre_id) VALUES (1, 1)',
        pg_temp.domanda('A', pg_temp.email('coda'), (SELECT cf FROM _cf WHERE chi = 'coda'),
                        'Codati', 'Sesto', md5('t-coda' || (SELECT k FROM _k)), '192.0.2.21'),
        'INSERT INTO _coda_padre (id) VALUES (1)']) AS esito;
SELECT is(
    (SELECT esito FROM _t44) || '|' || (SELECT count(*) FROM _coda_scatti WHERE figlia_id = 1),
    'ok|1',
    '44. un controllo differito di chi chiama: la domanda passa, e il controllo scatta una volta, al COMMIT');

-- ============================================================
-- Chi puo' decidere una domanda (R-B6-2)
-- ============================================================
-- La domanda del privato con partita IVA (31), confermata: va all'operatore, RICHIESTA.
SELECT pg_temp.anonimo();
SELECT pg_temp.esegui(format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''192.0.2.5'')',
                             md5('t-piva' || (SELECT k FROM _k)), 'pbkdf2_sha256$pgtap$p'));
CREATE TEMP TABLE _dec AS
SELECT (SELECT (r ->> 'iscrizione_id')::bigint FROM _r5) AS richiesta,
       (SELECT (r ->> 'iscrizione_id')::bigint FROM _r3) AS chiusa;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
CREATE TEMP TABLE _chk_a AS
SELECT (SELECT stato FROM anagrafiche.iscrizioni WHERE id = (SELECT richiesta FROM _dec)) AS stato,
       anagrafiche.fn_check_decisione_iscrizione((SELECT richiesta FROM _dec)) AS richiesta,
       anagrafiche.fn_check_decisione_iscrizione((SELECT chiusa FROM _dec)) -> 0 ->> 'reason' AS chiusa,
       anagrafiche.fn_check_decisione_iscrizione(-1) AS assente,
       pg_temp.codice('SELECT anagrafiche.fn_check_decisione_iscrizione(NULL)') AS nulla;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'B')); END $ctx$;
CREATE TEMP TABLE _chk_b AS
SELECT anagrafiche.fn_check_decisione_iscrizione((SELECT richiesta FROM _dec)) -> 0 AS motivo;
SELECT is(
    (SELECT concat_ws('|', a.stato, a.richiesta, a.chiusa, a.assente, a.nulla,
                      b.motivo ->> 'codice', b.motivo ->> 'reason', b.motivo ->> 'reason_key')
       FROM _chk_a a CROSS JOIN _chk_b b),
    'RICHIESTA|[]|NON_IN_RICHIESTA|[]|E_SCRIPT_CHIAMATA_NON_VALIDA|'
    'E_ISCRIZIONE_ALTRA_AZIENDA|ALTRA_AZIENDA|anagrafiche.iscrizioni.decisione_blocco.altra_azienda',
    '45. la check: decide la propria azienda in richiesta; un''altra azienda, una chiusa, una assente, NULL');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    (SELECT string_agg(concat_ws(':', CASE v.iscrizione_id WHEN d.richiesta THEN 'richiesta' ELSE 'chiusa' END,
                                 COALESCE(v.approvazione_blocco_reason, '-'), COALESCE(v.approvazione_blocco_reason_key, '-'),
                                 COALESCE(v.rifiuto_blocco_reason, '-'), COALESCE(v.rifiuto_blocco_reason_key, '-')),
                       ' | ' ORDER BY v.iscrizione_id = d.richiesta)
       FROM anagrafiche.vw_iscrizioni_azioni v CROSS JOIN _dec d
      WHERE v.iscrizione_id IN (d.richiesta, d.chiusa)),
    'chiusa:NON_IN_RICHIESTA:anagrafiche.iscrizioni.decisione_blocco.non_in_richiesta:'
    'NON_IN_RICHIESTA:anagrafiche.iscrizioni.decisione_blocco.non_in_richiesta | richiesta:-:-:-:-',
    '46. la vista delle azioni: il primo motivo nelle due coppie di colonne, niente dove si decide');

SELECT is(
    (SELECT string_agg(p.proname || ':'
                       || (pg_get_functiondef(p.oid) LIKE '%fn_get_ba_nuovo_emittente_sr_id%') || ':'
                       || (pg_get_functiondef(p.oid) LIKE '%<> ''RICHIESTA''%') || ':'
                       || (pg_get_functiondef(p.oid) LIKE '%fn_check_decisione_iscrizione%'),
                       ',' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'anagrafiche'::regnamespace
        AND p.proname IN ('fn_approva_iscrizione', 'fn_rifiuta_iscrizione')),
    'fn_approva_iscrizione:false:false:true,fn_rifiuta_iscrizione:false:false:true',
    '47. i due verbi non scrivono il predicato: lo chiedono alla check');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'B')); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''Non e'''' nostra'')',
                          (SELECT richiesta FROM _dec)))
    || '|' || (SELECT stato FROM anagrafiche.iscrizioni WHERE id = (SELECT richiesta FROM _dec)),
    'E_ISCRIZIONE_ALTRA_AZIENDA|RICHIESTA',
    '48. il rifiuto dall''operatore di un''altra azienda: il primo motivo della check, la domanda resta');

-- La domanda del caso 29, gia' RIFIUTATA dall'operatore A: rifiutata di nuovo senza motivo. Prima
--   di 20261208-63 il motivo si giudicava prima dello stato, e l'esito era MOTIVO_OBBLIGATORIO.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;
SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''  '')',
                          (SELECT r ->> 'iscrizione_id' FROM _r4))),
    'E_ISCRIZIONE_NON_IN_RICHIESTA',
    '49. una domanda gia'' chiusa, rifiutata senza motivo: lo stato prima del motivo');
SELECT pg_temp.anonimo();

-- ============================================================
-- La natura dichiarata, per il ruolo cliente (R-A-2)
-- ============================================================
-- Come pg_temp.codice, col campo che l'errore accende (il canale COLUMN).
CREATE OR REPLACE FUNCTION pg_temp.codice_campo(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_codice text;  -- un nome di vincolo, nessuna colonna
    v_campo  text;  -- un nome di colonna, nessuna colonna
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME, v_campo = COLUMN_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE) || ':' || COALESCE(NULLIF(v_campo, ''), '-');
END $$;

-- La matrice del cliente si cambia qui, in fondo: i casi sopra l'hanno letta com'e'.
CREATE TEMP TABLE _nat AS
SELECT (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'CL') AS ruolo,
       dbops.fn_pgtap_cf_libero('Naturali', 'Settimo', 'M', DATE '1980-05-17') AS cf;

-- Le domande della natura, tutte di un privato nuovo con la stessa email.
CREATE OR REPLACE FUNCTION pg_temp.domanda_natura(p_token text, p_provenienza text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.domanda('A', pg_temp.email('natura'), (SELECT cf FROM _nat), 'Naturali', 'Settimo',
                           md5(p_token || (SELECT k FROM _k)), p_provenienza)
$$;

-- La matrice del cliente si costruisce (regola zero): la riga della natura
-- dichiarata spenta, una riga accesa per ogni altra macro-tipologia. Id
-- espliciti alti: il seed carica id espliciti senza far avanzare l'identity.
DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _nat);
INSERT INTO config.tipi_ruoli_nature_ammesse (id, tipo_ruolo_id, tipo_soggetto_id, attivo)
SELECT (SELECT COALESCE(max(id), 0) + 1000 FROM config.tipi_ruoli_nature_ammesse)
       + row_number() OVER (ORDER BY ts.id),
       (SELECT ruolo FROM _nat), ts.id,
       ts.id <> (SELECT tsd.tipo_soggetto_id FROM config.tipi_soggetto_dettaglio tsd
                  WHERE tsd.id = (SELECT natura FROM _c))
  FROM config.tipi_soggetto ts;
-- La domanda e il conteggio in due istruzioni: nella stessa, il conteggio vedrebbe la tabella di prima.
CREATE TEMP TABLE _t50 AS
SELECT pg_temp.codice_campo(pg_temp.domanda_natura('t-natura-pf', '192.0.2.50')) AS nuovo,
       pg_temp.codice_campo(pg_temp.del_soggetto('aggancia', pg_temp.email('aggancia'),
                                                 md5('t-natura-c' || (SELECT k FROM _k)))) AS esistente;
SELECT is(
    (SELECT nuovo FROM _t50) || '|'
    || (SELECT count(*) FROM anagrafiche.iscrizioni WHERE email = pg_temp.email('natura')) || '|'
    || (SELECT esistente FROM _t50),
    'E_RUOLO_NATURA_NON_AMMESSA:tipo_soggetto_dettaglio_id|0|E_RUOLO_NATURA_NON_AMMESSA:tipo_soggetto_dettaglio_id',
    '50. la persona fisica spenta per il cliente: la domanda e'' rifiutata sul campo della natura, non scritta; '
    'per un soggetto che c''e'' gia'' la stessa risposta');

UPDATE config.tipi_ruoli_nature_ammesse m SET attivo = false WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _nat);
SELECT is(
    pg_temp.codice_campo(pg_temp.domanda_natura('t-natura-spente', '192.0.2.51')),
    'E_RUOLO_NATURA_NON_AMMESSA:tipo_soggetto_dettaglio_id',
    '51. tutte le righe del cliente spente: il ruolo resta vincolato, la domanda e'' rifiutata');

DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _nat);
CREATE TEMP TABLE _t52 AS
SELECT pg_temp.codice_campo(pg_temp.domanda_natura('t-natura-libere', '192.0.2.52')) AS esito;
SELECT is(
    (SELECT esito FROM _t52) || '|'
    || (SELECT count(*) FROM anagrafiche.iscrizioni WHERE email = pg_temp.email('natura')),
    'ok|1',
    '52. nessuna riga per il cliente: le nature sono libere, la domanda passa');

-- ============================================================
-- Il livello dei figli che nascono col cliente
-- ============================================================
-- La domanda del caso 45, ancora in RICHIESTA, e l'operatore A con TUTTO sull'area. Un'eccezione
--   per volta, cosi' ogni caso prova il suo figlio: l'altro resta al livello dell'area.
CREATE OR REPLACE FUNCTION pg_temp.solo_eccezioni(
    p_figli text[],  -- nomi di oggetto, un elenco: nessuna colonna
    p_livello config.user_override_oggetti.livello%TYPE)
RETURNS void LANGUAGE sql AS $$
    DELETE FROM config.user_override_oggetti o
     WHERE o.auth_user_id = (SELECT operatore FROM _porte WHERE lato = 'A') AND o.app_label = 'anagrafiche';
    INSERT INTO config.user_override_oggetti (auth_user_id, app_label, model_name, livello, motivo)
    SELECT (SELECT operatore FROM _porte WHERE lato = 'A'), 'anagrafiche', f.nome, p_livello, 'Fixture pgTAP'
      FROM unnest(p_figli) f(nome);
$$;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore FROM _porte WHERE lato = 'A')); END $ctx$;

SELECT pg_temp.solo_eccezioni(ARRAY['indirizzo'], 'LETTURA');
CREATE TEMP TABLE _t53 AS
SELECT pg_temp.codice(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)', (SELECT richiesta FROM _dec))) AS esito;
SELECT is(
    (SELECT esito FROM _t53) || '|' || (SELECT stato FROM anagrafiche.iscrizioni WHERE id = (SELECT richiesta FROM _dec)),
    'E_PERMESSO_NEGATO|RICHIESTA',
    '53. chi non scrive gli indirizzi non approva: la domanda resta');

SELECT pg_temp.solo_eccezioni(ARRAY['contatto'], 'LETTURA');
CREATE TEMP TABLE _t54 AS
SELECT pg_temp.codice(format('SELECT * FROM anagrafiche.fn_approva_iscrizione(%s)', (SELECT richiesta FROM _dec))) AS esito;
SELECT is(
    (SELECT esito FROM _t54) || '|' || (SELECT stato FROM anagrafiche.iscrizioni WHERE id = (SELECT richiesta FROM _dec)),
    'E_PERMESSO_NEGATO|RICHIESTA',
    '54. chi non scrive i contatti non approva: la domanda resta');

SELECT pg_temp.solo_eccezioni(ARRAY['indirizzo', 'contatto'], 'BLOCCATO');
CREATE TEMP TABLE _t55 AS
SELECT pg_temp.codice(format('SELECT anagrafiche.fn_rifiuta_iscrizione(%s, ''Non e'''' il titolare'')',
                             (SELECT richiesta FROM _dec))) AS esito;
SELECT is(
    (SELECT esito FROM _t55) || '|' || (SELECT stato FROM anagrafiche.iscrizioni WHERE id = (SELECT richiesta FROM _dec)),
    'ok|RIFIUTATA',
    '55. il rifiuto chiede il solo cliente: passa anche con i figli bloccati');

-- ============================================================
-- La ditta individuale non e' un privato
-- ============================================================
-- Una natura di persona fisica che ammette la partita IVA e non la pretende: cosi' il
-- soggetto la puo' non avere ancora scritta. La configurazione di partenza non ne ha una,
-- il modello la ammette.
INSERT INTO config.tipi_soggetto_dettaglio
       (id, tipo_soggetto_id, stato_iso2, stato_id, codice_interno, descrizione, formato_cf, formato_piva,
        dati_societari_policy, piva_obbligatoria, cf_obbligatorio, sesso_policy)
SELECT (SELECT max(id) FROM config.tipi_soggetto_dettaglio) + 100000,
       d.tipo_soggetto_id, d.stato_iso2, d.stato_id, 'PGTAPDIFAC', 'Ditta individuale pgTAP, partita IVA facoltativa',
       d.formato_cf, d.formato_piva, d.dati_societari_policy, false, d.cf_obbligatorio, d.sesso_policy
  FROM config.tipi_soggetto_dettaglio d
 WHERE d.codice_interno = 'DI';
INSERT INTO _s
SELECT 'ditta', dbops.fn_pgtap_crea_soggetto_pf('Dittaindividuale', 'Esistente', d.id, script.fn_stato_id_da_iso2('IT'))
  FROM config.tipi_soggetto_dettaglio d WHERE d.codice_interno = 'PGTAPDIFAC';
UPDATE anagrafiche.contatti c
   SET email = pg_temp.email('ditta')
 WHERE c.soggetto_id = (SELECT id FROM _s WHERE chi = 'ditta');

SELECT pg_temp.anonimo();
CREATE TEMP TABLE _r56 AS
SELECT pg_temp.esegui(pg_temp.del_soggetto('ditta', pg_temp.email('ditta'), md5('t-ditta' || (SELECT k FROM _k)))) AS r;
SELECT is(
    (SELECT COALESCE(s.partita_iva, 'senza partita IVA') FROM anagrafiche.soggetti s
      WHERE s.id = (SELECT id FROM _s WHERE chi = 'ditta'))
    || '|' ||
    (SELECT d.esito || '|' || COALESCE(d.motivo, '-')
       FROM anagrafiche.fn_esito_conferma_iscrizione((SELECT (r ->> 'iscrizione_id')::bigint FROM _r56)) d),
    'senza partita IVA|RICHIESTA|PARTITA_IVA',
    '56. una ditta individuale senza partita IVA scritta va all''operatore: non e'' un privato');

SELECT * FROM finish();
ROLLBACK;
