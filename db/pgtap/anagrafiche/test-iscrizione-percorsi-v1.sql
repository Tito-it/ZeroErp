-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file e' anonimo da cima a fondo: la domanda e
--   la conferma sono verbi senza utente in sessione.
-- pgtap-runner: owner
-- pgtap-runner-motivo: le fixture aprono l'utility all'iscrizione
--   (emittenti_fiscali_utilities), creano una natura estera
--   (config.tipi_soggetto_dettaglio e i suoi tipi d'indirizzo) e il cliente di
--   un soggetto che c'era sotto un'azienda scelta: non sono strade dell'app. I
--   verbi sono SECURITY DEFINER e girano come girano per l'app; la loro
--   postura la prova test-iscrizione-v1.
-- pgTAP test per Zero ERP
--
-- L'iscrizione da se': i rami che test-iscrizione-v1 non costruisce. Quel file
--   prova il percorso base (una porta, un privato italiano, gli esiti della
--   tabella del punto 8); questo prova le domande d'altra forma e gli esiti
--   che vengono da un soggetto d'altra forma.
--   anagrafiche.fn_registra_iscrizione            20261207-04 (la prova della nascita),
--                                                 20261207-52 (p_provincia_rea_id)
--   anagrafiche.fn_iscrizione_del_token           20261206-70
--   anagrafiche.fn_conferma_iscrizione            20261206-72
--   anagrafiche.fn_applica_conferma_iscrizione    20261206-71 (il cliente che c'e'),
--                                                 20261207-07 (il ruolo del soggetto nato, F-18)
--   anagrafiche.fn_esito_conferma_iscrizione      20261206-68 (la natura non PF)
--   anagrafiche.fn_crea_soggetto_da_iscrizione    20261206-67 (la societa'),
--                                                 20261207-53 (la provincia REA col nome nuovo)
--   anagrafiche.trgfn_soggetti_guard_cf_coerente  (lotto L1)
-- Brief: brief-db-accessi-area-clienti §5.6.5 punto 9, §5.15.15 (lotto L9),
--   P-1 … P-5, P-7; Q-L9-1; F-18, Q-L9-4.
--
-- ⭐ Il caso si COSTRUISCE (regola zero): un'azienda A con una porta e una
--   utility aperta; ogni domanda passa dal verbo vero, con gli indirizzi che
--   la sua natura vuole. Il privato estero ha una natura sua, creata qui: il
--   seed ha nature solo italiane, e il modello ne ammette di ogni stato.
--   Email, codici fiscali e partite IVA sono nuovi a ogni corsa; ogni domanda
--   ha la sua provenienza, perche' il freno non conti quelle degli altri casi.
--
-- ⚠️ I vincoli: le fixture escono IMMEDIATE, una transazione del backend e'
--   DEFERRED. pg_temp.codice e pg_temp.esegui chiamano ogni verbo fra DEFERRED
--   e IMMEDIATE, come un COMMIT (lo stesso patto di test-iscrizione-v1).
--
-- Elenco test (plan 13):
--   Il codice fiscale incoerente, dal verbo (P-1)
--    1) ⛔ il cognome non e' quello del codice: E_CF_INCOERENTE_COGNOME, dalla
--       prova della nascita (il guard del soggetto, la sessione anonima non e'
--       SUPER_ADMIN)
--    2) ... e la domanda non resta
--   La domanda dall'estero (P-2)
--    3) un privato francese: la domanda nasce IN_ATTESA con lo stato FR; il
--       codice fiscale non si confronta col nome (non e' italiano)
--    4) la conferma: CONFERMATA, il soggetto nasce francese, con la natura e il
--       codice della domanda, da verificare, cliente sotto A
--   Il token scaduto (P-3)
--    5) ⛔ la lettura del token scaduto: E_TOKEN
--    6) ⛔ la conferma col token scaduto: E_TOKEN, e la domanda resta IN_ATTESA
--   Il privato gia' cliente di A (P-4)
--    7) la conferma: CONFERMATA, nessun cliente nuovo (cliente_id vuoto, come
--       dice il COMMENT della colonna), la veste CLIENTE accesa su A
--    8) ... il soggetto resta con un solo cliente sotto A
--   La societa' che c'e' (P-5)
--    9) verificata, l'email fra i suoi contatti: RICHIESTA con PARTITA_IVA
--       (la natura non e' PF; il 31 di test-iscrizione-v1 prova il privato
--       con la partita IVA)
--   La societa' dal verbo (P-7)
--   10) la domanda di una societa' nasce IN_ATTESA coi dati societari e il
--       referente; il soggetto no
--   11) la conferma: CONFERMATA, la societa' nasce da verificare coi dati
--       societari della domanda
--   12) ... il contatto della societa' e' l'email confermata, col referente
--       come nome (Q-L8-6)
--   Il ruolo cliente del soggetto nato dalla domanda (F-18, Q-L9-4)
--   13) la societa' e il privato francese: il ruolo cliente ha la sola
--       Fatturazione, copiata dall'indirizzo del soggetto (la Sede legale
--       della societa', che il ruolo non ammette, resta al soggetto)
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(13);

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

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _k AS
SELECT substring(md5(clock_timestamp()::text || random()::text) from 1 for 10) AS k;

CREATE OR REPLACE FUNCTION pg_temp.email(p_chi text) RETURNS text
LANGUAGE sql AS $$ SELECT p_chi || '-' || (SELECT k FROM _k) || '@pgtap.test' $$;

CREATE OR REPLACE FUNCTION pg_temp.token(p_chi text) RETURNS text
LANGUAGE sql AS $$ SELECT md5('percorsi-' || p_chi || (SELECT k FROM _k)) $$;

-- L'azienda A, la sua utility aperta, la sua porta.
CREATE TEMP TABLE _a AS
SELECT m.soggetto_ruolo_id AS azienda, m.emittente_fiscale_id AS ef,
       (SELECT u.id FROM config.utilities u WHERE NOT u.richiede_pdp ORDER BY u.id LIMIT 1) AS utility
  FROM dbops.fn_pgtap_crea_emittente_operatore() m;
INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id, aperta_iscrizione)
SELECT a.azienda, a.utility, true FROM _a a
ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE SET aperta_iscrizione = true;

-- Prima la porta, poi il suo indirizzo: in una sola istruzione la lettura
-- non vede la porta appena nata.
CREATE TEMP TABLE _pid AS SELECT dbops.fn_pgtap_crea_porta((SELECT azienda FROM _a)) AS id;
CREATE TEMP TABLE _porta AS
SELECT p.indirizzo
  FROM anagrafiche.emittenti_fiscali_porte p
 WHERE p.id = (SELECT id FROM _pid);

-- Le nature: il privato e la societa' italiani del seed, e un privato
-- francese col codice fiscale di tredici cifre (non obbligatorio), con gli
-- stessi tipi d'indirizzo del privato italiano.
CREATE TEMP TABLE _nat AS
SELECT d.codice_interno AS chi, d.id
  FROM config.tipi_soggetto_dettaglio d
 WHERE d.codice_interno IN ('PR', 'SC') AND d.stato_id = script.fn_stato_id_da_iso2('IT');
WITH n AS (
    INSERT INTO config.tipi_soggetto_dettaglio
        (tipo_soggetto_id, stato_iso2, stato_id, codice_interno, descrizione,
         formato_cf, formato_piva, sesso_policy)
    SELECT 'PF', 'FR', s.id, 'PGTAPIFR', 'pgTAP: privato francese dell''iscrizione',
           'NUM_13', 'NON_APPLICABILE', 'OPTIONAL'
      FROM config.stati s WHERE s.codice_iso2 = 'FR'
    RETURNING id)
INSERT INTO _nat SELECT 'FR', n.id FROM n;
INSERT INTO config.tipi_soggetto_dettaglio_tipi_indirizzo (tipo_soggetto_dettaglio_id, tipo_indirizzo_id, obbligatorio)
SELECT (SELECT id FROM _nat WHERE chi = 'FR'), m.tipo_indirizzo_id, m.obbligatorio
  FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
 WHERE m.tipo_soggetto_dettaglio_id = (SELECT id FROM _nat WHERE chi = 'PR')
   AND m.attivo;

-- Gli indirizzi che una natura vuole: il primo tipo obbligatorio (la nascita
-- copia gli altri), nella forma del suo stato.
CREATE OR REPLACE FUNCTION pg_temp.indirizzi(p_natura bigint) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
               'tipo_indirizzo_id', (SELECT m.tipo_indirizzo_id
                                       FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
                                      WHERE m.tipo_soggetto_dettaglio_id = d.id
                                        AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
                                                d.id, m.tipo_indirizzo_id, script.fn_data_operativa())
                                      ORDER BY m.tipo_indirizzo_id LIMIT 1),
               'indirizzo_libero',  'Via pgTAP 9',
               'stato_id',          d.stato_id,
               'comune_id',         f.comune_id,
               'codice_postale_id', f.codice_postale_id,
               'locality',          f.locality,
               'postal_code',       f.postal_code)))
      FROM config.tipi_soggetto_dettaglio d
     CROSS JOIN LATERAL dbops.fn_pgtap_indirizzo_libero_forma(d.stato_id::integer) f
     WHERE d.id = p_natura
$$;

-- L'istruzione della domanda: la porta di A, la natura, e gli argomenti del
-- verbo per nome (i valori come letterali: il verbo li tipa).
CREATE OR REPLACE FUNCTION pg_temp.domanda(
    p_chi text, p_natura text, p_campi jsonb, p_email text DEFAULT NULL)
RETURNS text LANGUAGE sql AS $$
    SELECT format(
        'SELECT * FROM anagrafiche.fn_registra_iscrizione(p_indirizzo := %L, p_email := %L, '
        'p_tipo_soggetto_dettaglio_id := %s, p_token_hash := %L, p_provenienza := %L, p_indirizzi := %L%s)',
        (SELECT indirizzo FROM _porta),
        COALESCE(p_email, pg_temp.email(p_chi)),
        (SELECT id FROM _nat WHERE chi = p_natura),
        pg_temp.token(p_chi),
        '198.51.100.' || (1 + abs(hashtext(p_chi)) % 250),
        pg_temp.indirizzi((SELECT id FROM _nat WHERE chi = p_natura)),
        (SELECT string_agg(format(', p_%s := %L', e.key, e.value #>> '{}'), '' ORDER BY e.key)
           FROM jsonb_each(p_campi) e))
$$;

CREATE OR REPLACE FUNCTION pg_temp.conferma(p_chi text) RETURNS text
LANGUAGE sql AS $$
    SELECT format('SELECT * FROM anagrafiche.fn_conferma_iscrizione(%L, %L, ''198.51.100.251'')',
                  pg_temp.token(p_chi), 'pbkdf2_sha256$pgtap$percorsi')
$$;

-- La domanda di un token.
CREATE OR REPLACE FUNCTION pg_temp.domanda_del(p_chi text) RETURNS bigint
LANGUAGE sql AS $$
    SELECT t.iscrizione_id FROM config.token_monouso t WHERE t.token_hash = pg_temp.token(p_chi)
$$;

-- Il privato italiano coerente: un codice libero per cognome, nome, sesso e nascita.
CREATE OR REPLACE FUNCTION pg_temp.privato(p_cognome text, p_nome text) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT jsonb_build_object(
        'stato_iso2', 'IT',
        'codice_fiscale', dbops.fn_pgtap_cf_libero(p_cognome, p_nome, 'M', DATE '1979-03-11'),
        'cognome', p_cognome, 'nome', p_nome, 'sesso', 'M', 'data_nascita', '1979-03-11')
$$;

SELECT set_config('app.current_user_id', '', true);

-- ============================================================
-- P-1. Il codice fiscale incoerente, dal verbo
-- ============================================================
SELECT is(
    pg_temp.codice(pg_temp.domanda('incoerente', 'PR',
        pg_temp.privato('Coerenti', 'Primo') || jsonb_build_object('cognome', 'Diversi'))),
    'E_CF_INCOERENTE_COGNOME',
    '1. il cognome non e'' quello del codice: la prova della nascita risponde col guard del soggetto');

SELECT is(
    (SELECT count(*) FROM anagrafiche.iscrizioni i WHERE i.email = pg_temp.email('incoerente')),
    0::bigint,
    '2. la domanda coi dati incoerenti non resta');

-- ============================================================
-- P-2. La domanda dall'estero
-- ============================================================
CREATE TEMP TABLE _cf_fr AS
SELECT lpad((floor(random() * 1e12))::bigint::text, 12, '0') || (floor(random() * 10))::int::text AS cf;

-- Il cognome e il nome non c'entrano col codice: in Francia il codice non
-- li porta, e il guard non lo giudica.
CREATE TEMP TABLE _r_fr AS
SELECT pg_temp.esegui(pg_temp.domanda('francese', 'FR', jsonb_build_object(
           'stato_iso2', 'FR', 'codice_fiscale', (SELECT cf FROM _cf_fr),
           'cognome', 'Dupont', 'nome', 'Zoe', 'data_nascita', '1985-02-01'))) AS r;

SELECT is(
    (SELECT i.stato || '|' || st.codice_iso2 || '|' || i.codice_fiscale
       FROM anagrafiche.iscrizioni i
       JOIN config.stati st ON st.id = i.stato_id
      WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r_fr)),
    'IN_ATTESA|FR|' || (SELECT cf FROM _cf_fr),
    '3. un privato francese: la domanda nasce IN_ATTESA con lo stato FR e il suo codice');

CREATE TEMP TABLE _c_fr AS SELECT pg_temp.esegui(pg_temp.conferma('francese')) AS r;

SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c_fr) || '|' || st.codice_iso2 || '|'
            || (s.tipo_soggetto_dettaglio_id = (SELECT id FROM _nat WHERE chi = 'FR')) || '|'
            || s.codice_fiscale || '|' || s.da_verificare || '|'
            || (SELECT count(*)
                  FROM anagrafiche.clienti c
                  JOIN anagrafiche.emittenti_fiscali_billing_account e ON e.billing_account_id = c.billing_account_id
                 WHERE c.id = i.cliente_id AND e.emittente_soggetto_ruolo_id = (SELECT azienda FROM _a))
       FROM anagrafiche.iscrizioni i
       JOIN anagrafiche.soggetti s ON s.id = i.soggetto_id
       JOIN config.stati st ON st.id = s.stato_id
      WHERE i.id = pg_temp.domanda_del('francese')),
    'CONFERMATA|FR|true|' || (SELECT cf FROM _cf_fr) || '|true|1',
    '4. la conferma: il soggetto nasce francese, con la natura e il codice della domanda, da verificare, cliente sotto A');

-- ============================================================
-- P-3. Il token scaduto
-- ============================================================
SELECT pg_temp.esegui(pg_temp.domanda('scaduto', 'PR', pg_temp.privato('Scaduti', 'Quinto')));
UPDATE config.token_monouso t
   SET scadenza = now() - interval '1 minute'
 WHERE t.token_hash = pg_temp.token('scaduto');

SELECT is(
    pg_temp.codice(format('SELECT anagrafiche.fn_iscrizione_del_token(%L)', pg_temp.token('scaduto'))),
    'E_TOKEN',
    '5. la lettura del token scaduto: E_TOKEN, come per l''usato e l''inesistente');

SELECT is(
    pg_temp.codice(pg_temp.conferma('scaduto')) || '|'
        || (SELECT i.stato FROM anagrafiche.iscrizioni i WHERE i.id = pg_temp.domanda_del('scaduto')),
    'E_TOKEN|IN_ATTESA',
    '6. la conferma col token scaduto: E_TOKEN, e la domanda resta in attesa');

-- ============================================================
-- P-4. Il privato gia' cliente di A
-- ============================================================
-- Il soggetto c'e', verificato, con l'email fra i contatti, ed e' gia' cliente
-- di A (come lo crea un operatore): i passi della madre, senza la veste.
CREATE TEMP TABLE _gia AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Giaclienti', 'Sesto', (SELECT id FROM _nat WHERE chi = 'PR')) AS id;
UPDATE anagrafiche.contatti c SET email = pg_temp.email('gia') WHERE c.soggetto_id = (SELECT id FROM _gia);

CREATE TEMP TABLE _gia_sr (sr bigint);
DO $gia$
DECLARE
    v_sr bigint;  -- il ruolo cliente del soggetto
BEGIN
    -- Il ruolo, il suo indirizzo e il cliente nella stessa finestra DEFERRED:
    -- il ruolo cliente nasce senza indirizzo, e il guard differito parla a
    -- creazione finita, come al COMMIT del backend.
    SET CONSTRAINTS ALL DEFERRED;
    v_sr := script.fn_get_or_create_soggetto_ruolo((SELECT id FROM _gia), 'CL');
    PERFORM anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo(
                v_sr,
                (SELECT x.id FROM anagrafiche.indirizzi_soggetti x WHERE x.soggetto_id = (SELECT id FROM _gia)
                  ORDER BY x.id LIMIT 1),
                ARRAY['FATT'], NULL);
    PERFORM anagrafiche.fn_crea_cliente(
                p_soggetto_id                 := (SELECT id FROM _gia),
                p_utility_id                  := (SELECT utility FROM _a),
                p_billing_account             := jsonb_build_object('categoria_cliente_id',
                    (SELECT cc.id FROM anagrafiche.categorie_clienti cc
                      WHERE cc.codice_interno = (SELECT p.default_value FROM config.parameters p
                                                  WHERE p.code = 'iscrizione_categoria_cliente'))),
                p_emittente_soggetto_ruolo_id := (SELECT azienda FROM _a));
    SET CONSTRAINTS ALL IMMEDIATE;
    INSERT INTO _gia_sr VALUES (v_sr);
END
$gia$;

SELECT pg_temp.esegui((SELECT pg_temp.domanda('gia', 'PR', jsonb_build_object(
           'stato_iso2', 'IT', 'codice_fiscale', s.codice_fiscale, 'cognome', s.cognome, 'nome', s.nome,
           'sesso', s.sesso, 'data_nascita', s.data_nascita))
                         FROM anagrafiche.soggetti s WHERE s.id = (SELECT id FROM _gia)));
CREATE TEMP TABLE _c_gia AS SELECT pg_temp.esegui(pg_temp.conferma('gia')) AS r;

SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c_gia) || '|' || (i.cliente_id IS NULL) || '|'
            || (SELECT string_agg(idg.ruolo_applicativo || ':' || idg.attivo, ',')
                  FROM anagrafiche.identita_digitali idg
                 WHERE idg.id = (SELECT (r ->> 'identita_id')::bigint FROM _c_gia)
                   AND idg.soggetto_ruolo_id = (SELECT sr FROM _gia_sr)
                   AND idg.emittente_soggetto_ruolo_id = (SELECT azienda FROM _a))
       FROM anagrafiche.iscrizioni i WHERE i.id = pg_temp.domanda_del('gia')),
    'CONFERMATA|true|CLIENTE:true',
    '7. gia'' cliente di A: CONFERMATA, nessun cliente nuovo sulla domanda, la veste CLIENTE accesa su A');

SELECT is(
    (SELECT count(*)
       FROM anagrafiche.clienti c
       JOIN anagrafiche.emittenti_fiscali_billing_account e ON e.billing_account_id = c.billing_account_id
      WHERE c.soggetto_ruolo_id = (SELECT sr FROM _gia_sr)
        AND e.emittente_soggetto_ruolo_id = (SELECT azienda FROM _a)),
    1::bigint,
    '8. il soggetto resta con un solo cliente sotto A');

-- ============================================================
-- P-5. La societa' che c'e'
-- ============================================================
CREATE TEMP TABLE _soc AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Societa'' Esistente pgTAP',
                                       (SELECT id FROM _nat WHERE chi = 'SC')::integer,
                                       script.fn_stato_id_da_iso2('IT')) AS id;
UPDATE anagrafiche.contatti c SET email = pg_temp.email('societa') WHERE c.soggetto_id = (SELECT id FROM _soc);

SELECT pg_temp.esegui((SELECT pg_temp.domanda('societa', 'SC', jsonb_build_object(
           'stato_iso2', 'IT', 'partita_iva', s.partita_iva, 'codice_fiscale', s.codice_fiscale,
           'ragione_sociale', s.ragione_sociale, 'referente', 'Rita Referente'))
                         FROM anagrafiche.soggetti s WHERE s.id = (SELECT id FROM _soc)));
CREATE TEMP TABLE _c_soc AS SELECT pg_temp.esegui(pg_temp.conferma('societa')) AS r;

SELECT is(
    (SELECT (SELECT r ->> 'esito' FROM _c_soc) || '|' || i.stato || '|' || i.motivo || '|'
            || (d.soggetto_id = (SELECT id FROM _soc))
       FROM anagrafiche.iscrizioni i
      CROSS JOIN LATERAL anagrafiche.fn_esito_conferma_iscrizione(i.id) d
      WHERE i.id = pg_temp.domanda_del('societa')),
    'RICHIESTA|RICHIESTA|PARTITA_IVA|true',
    '9. la societa'' che c''e'', verificata, con l''email fra i contatti: all''operatore con PARTITA_IVA');

-- ============================================================
-- P-7. La societa' dal verbo
-- ============================================================
-- I dati societari che la natura e la sua prima forma giuridica vogliono,
-- come li sceglie dbops.fn_pgtap_crea_soggetto_pg. La provincia REA passa
-- dalla domanda (provincia_rea_id, 20261207-51) al soggetto
-- (dati_societari.id_prov_iscri_rea, il nome storico): il 10 e l'11 la
-- asseriscono ai due capi. Una societa' di capitali ha il REA: una forma
-- senza REA darebbe NULL, e il confronto sarebbe rosso, non verde a vuoto.
CREATE TEMP TABLE _ds AS
SELECT dbops.fn_pgtap_piva_libera() AS piva, m.forma_giuridica_id AS forma, fg.rea_policy, fg.capitale_sociale_policy,
       (SELECT p.id FROM config.province p ORDER BY p.id LIMIT 1) AS provincia
  FROM config.forme_giuridiche_tipi_soggetto_dettaglio m
  JOIN config.forme_giuridiche fg ON fg.id = m.forma_giuridica_id
 WHERE m.tipo_soggetto_dettaglio_id = (SELECT id FROM _nat WHERE chi = 'SC')
   AND fg.attivo
   AND fg.stato_id = script.fn_stato_id_da_iso2('IT')
   AND anagrafiche.fn_forma_giuridica_ammessa(m.forma_giuridica_id, m.tipo_soggetto_dettaglio_id,
                                              script.fn_giorno_operativo(now()))
 ORDER BY m.forma_giuridica_id
 LIMIT 1;

CREATE TEMP TABLE _r_nuova AS
SELECT pg_temp.esegui(pg_temp.domanda('nuova', 'SC', jsonb_strip_nulls(jsonb_build_object(
           'stato_iso2', 'IT', 'partita_iva', d.piva, 'codice_fiscale', d.piva,
           'ragione_sociale', 'Societa'' Nuova pgTAP ' || (SELECT k FROM _k), 'referente', 'Nino Referente',
           'forma_giuridica_id', d.forma,
           'provincia_rea_id', CASE WHEN d.rea_policy <> 'NONE' THEN d.provincia END,
           'iscrizione_rea', CASE WHEN d.rea_policy <> 'NONE' THEN 'REA-' || d.piva END,
           'capitale_sociale', CASE WHEN d.capitale_sociale_policy <> 'NONE' THEN 10000.00 END,
           'socio_unico', 'SM', 'liquidazione', 'LN'))))
       AS r
  FROM _ds d;

SELECT is(
    (SELECT i.stato || '|' || i.referente || '|' || (i.forma_giuridica_id = (SELECT forma FROM _ds)) || '|'
            || (i.provincia_rea_id = (SELECT provincia FROM _ds)) || '|'
            || (SELECT count(*) FROM anagrafiche.soggetti s WHERE s.partita_iva = (SELECT piva FROM _ds))
       FROM anagrafiche.iscrizioni i WHERE i.id = (SELECT (r ->> 'iscrizione_id')::bigint FROM _r_nuova)),
    'IN_ATTESA|Nino Referente|true|true|0',
    '10. la domanda di una societa'' nasce IN_ATTESA coi dati societari (forma e provincia REA) e il referente; il soggetto no');

-- La conferma rende la riga, o il codice che la ferma: un rifiuto e' un rosso
-- del 11, non un file interrotto.
CREATE OR REPLACE FUNCTION pg_temp.esegui_o_codice(p_sql text) RETURNS jsonb
LANGUAGE plpgsql AS $$
BEGIN
    RETURN pg_temp.esegui(p_sql);
EXCEPTION WHEN OTHERS THEN
    RETURN jsonb_build_object('esito', pg_temp.codice(p_sql));
END $$;

CREATE TEMP TABLE _c_nuova AS SELECT pg_temp.esegui_o_codice(pg_temp.conferma('nuova')) AS r;

SELECT is(
    (SELECT concat_ws('|', (SELECT r ->> 'esito' FROM _c_nuova), td.tipo_soggetto_id, s.da_verificare::text,
                      (ds.forma_giuridica_id = (SELECT forma FROM _ds))::text,
                      (ds.id_prov_iscri_rea = (SELECT provincia FROM _ds))::text)
       FROM anagrafiche.iscrizioni i
       LEFT JOIN anagrafiche.soggetti s ON s.id = i.soggetto_id
       LEFT JOIN config.tipi_soggetto_dettaglio td ON td.id = s.tipo_soggetto_dettaglio_id
       LEFT JOIN anagrafiche.dati_societari ds ON ds.soggetto_id = s.id
      WHERE i.id = pg_temp.domanda_del('nuova')),
    'CONFERMATA|PG|true|true|true',
    '11. la conferma: la societa'' nasce da verificare, coi dati societari della domanda (forma e provincia REA)');

SELECT is(
    (SELECT string_agg(c.nominativo || '|' || c.email, ',')
       FROM anagrafiche.contatti c
      WHERE c.soggetto_id = (SELECT i.soggetto_id FROM anagrafiche.iscrizioni i
                              WHERE i.id = pg_temp.domanda_del('nuova'))),
    'Nino Referente|' || pg_temp.email('nuova'),
    '12. il contatto della societa'' e'' l''email confermata, col referente come nome');

-- ============================================================
-- F-18. Il ruolo cliente del soggetto nato dalla domanda
-- ============================================================
-- Gli indirizzi della domanda vanno al soggetto; il ruolo cliente riceve come
-- Fatturazione l'indirizzo del soggetto. Prima di Q-L9-4 la societa' non
-- arrivava qui (E_TIPO_INDIRIZZO_NON_PERMESSO: la Sede legale passata al ruolo).
SELECT is(
    (SELECT string_agg(x.chi || ':' || COALESCE(
                (SELECT string_agg(t.codice_interno, ',' ORDER BY t.codice_interno)
                   FROM anagrafiche.indirizzi ir
                   JOIN config.tipi_indirizzi t ON t.id = ir.tipo_indirizzo_id
                  WHERE ir.soggetto_ruolo_id = c.soggetto_ruolo_id), '-'), '|' ORDER BY x.chi)
       FROM (VALUES ('francese'), ('nuova')) x(chi)
       JOIN anagrafiche.iscrizioni i ON i.id = pg_temp.domanda_del(x.chi)
       LEFT JOIN anagrafiche.clienti c ON c.id = i.cliente_id),
    'francese:FATT|nuova:FATT',
    '13. il ruolo cliente del soggetto nato dalla domanda ha la sola Fatturazione, dal soggetto');

SELECT * FROM finish();
ROLLBACK;
