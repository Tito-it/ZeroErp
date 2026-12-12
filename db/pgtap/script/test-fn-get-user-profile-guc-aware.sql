-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_get_user_profile - il profilo e' della veste della sessione
-- Brief: brief-db-accessi-area-clienti §5.15.16, A, «R-PROFILO-1, la costruzione»
--
-- ⭐ IL PUNTO DI QUESTO FILE. Una credenziale porta piu' vesti, e il profilo
--   e' di quella con cui si e' entrati: il cliente riceve il suo soggetto e non
--   e' rifiutato perche' non e' un operatore; chi e' anche operatore, entrato
--   dal portale, non riceve i dati dell'operatore. Senza un'identita' di
--   sessione (psql, processi) resta la veste OPERATORE di riferimento, ma mai
--   da una sessione di portale.
--
-- ⛔ GIRA COME APPLICAZIONE: le vesti sono sotto la RLS, e la veste CLIENTE
--   della sessione si legge dalla policy della credenziale che la porta.
--
-- Persone: M e' operatore di un'azienda, SUPER_ADMIN, E cliente; P e' solo
--   cliente; F e' solo fornitore. ⚠️ M e' SUPER_ADMIN perche' i poteri che dal
--   portale non deve avere, da operatore li ha (test 2): senza, il 5 sarebbe
--   verde anche se la funzione non chiudesse niente.
--
-- Elenco test (plan 20):
--   M, operatore e cliente
--    1) gemello: dalla sua sessione di operatore, veste, soggetto, risorsa
--       umana ed emittente sono dell'operatore
--    2) gemello del 5: ...e i poteri ci sono tutti
--    3) ⭐ dalla sessione CLIENTE: ruolo e soggetto sono del cliente
--    4) ⭐ ...risorse_umane ed emittente ci sono come chiavi, e sono null
--    5) ⭐ ...nessun potere di operatore: super admin, aree, azioni, oggetti
--    6) senza sessione: la veste OPERATORE di riferimento
--    7) dalla sessione di un altro operatore: idem
--    8) ⛔ sessione di portale senza la sua identita': nessun ripiego
--   M, la veste della sessione e il suo tipo non concordano
--    9) ⛔ veste CLIENTE senza il tipo: rifiutata, non coi poteri dell'operatore
--   10) ⛔ veste CLIENTE col tipo OPERATORE: idem
--   11) ⛔ veste CLIENTE senza tipo ne' utente: nessun ripiego sull'operatore
--   P, solo cliente
--   12) ⭐ dalla sua sessione: il profilo c'e', col suo soggetto
--   13) ...con le stesse chiavi del profilo dell'operatore
--   14) ⛔ senza sessione: E_ADMIN_VALIDAZIONE, «nessuna veste»
--   15) ⛔ con in sessione la veste di un altro: E_ADMIN_VALIDAZIONE
--   16) ⛔ dalla sessione di P non si legge il profilo di M
--   F, solo fornitore
--   17) ⭐ dalla sua sessione: il profilo c'e', col suo soggetto
--   In coda, perche' cambiano lo stato delle vesti
--   18) ⭐ M con la veste di operatore spenta entra ancora come cliente
--   19) ...ma non come operatore: E_UTENTE_DISABILITATO
--   20) ⛔ P con la veste spenta: E_UTENTE_DISABILITATO
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(20);

-- ============================================================
-- Fixture
-- ============================================================
-- M: una PERSONA operatore, con la sua azienda configurata (senza, il blocco
-- emittente sarebbe NULL comunque e il 3 non proverebbe niente).
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m)); END $ctx$;

-- ⚠️ La fixture lascia un altro SUPER_ADMIN, quello che lega il profilo: M non e'
-- l'ultimo, e la sua veste si puo' spegnere (18-19).
DO $sa$ BEGIN PERFORM dbops.fn_pgtap_lega_profilo_identita(
    (SELECT pa.id FROM config.profili_accesso pa WHERE pa.codice = 'SUPER_ADMIN'), (SELECT identita_id FROM _m)); END $sa$;

-- Tre soggetti: il cliente di M, quello di P, e il fornitore F (lo stesso
-- soggetto del cliente di P, con un altro ruolo anagrafico).
CREATE TEMP TABLE _cm AS
SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('Profilo M', NULL, (SELECT soggetto_ruolo_id FROM _m)) c;
CREATE TEMP TABLE _cp AS
SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('Profilo P', NULL, (SELECT soggetto_ruolo_id FROM _m)) c;
CREATE TEMP TABLE _cf AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(
           (SELECT sr.soggetto_id FROM anagrafiche.soggetti_ruoli sr
             WHERE sr.id = (SELECT soggetto_ruolo_id FROM _cp)), 'FO') AS soggetto_ruolo_id;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _cred (chi text, auth_user_id int);
INSERT INTO _cred SELECT 'M', auth_user_id FROM _m;
DO $cred$
DECLARE
    v_chi text;
    v_au  int;
BEGIN
    FOREACH v_chi IN ARRAY ARRAY['P', 'F'] LOOP
        INSERT INTO django.auth_user (
            username, password, is_active, is_staff, is_superuser,
            first_name, last_name, email, date_joined)
        VALUES ('_pgtap_profilo_' || v_chi || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _cred VALUES (v_chi, v_au);
    END LOOP;
END
$cred$;

CREATE OR REPLACE FUNCTION pg_temp.u(p_chi text) RETURNS int
LANGUAGE sql AS $$ SELECT auth_user_id FROM _cred WHERE chi = p_chi $$;

-- Le vesti: MO e' l'operatore di M, MC il suo cliente; P e F una sola.
CREATE TEMP TABLE _vesti AS
SELECT 'MO' AS veste, (SELECT identita_id FROM _m) AS id, 'OPERATORE' AS ruolo,
       (SELECT idg.soggetto_ruolo_id FROM anagrafiche.identita_digitali idg
         WHERE idg.id = (SELECT identita_id FROM _m)) AS soggetto_ruolo_id
UNION ALL
SELECT 'MC', dbops.fn_pgtap_crea_veste(pg_temp.u('M'), (SELECT soggetto_ruolo_id FROM _cm), 'CLIENTE',
                                       (SELECT soggetto_ruolo_id FROM _m), true),
       'CLIENTE', (SELECT soggetto_ruolo_id FROM _cm)
UNION ALL
SELECT 'P', dbops.fn_pgtap_crea_veste(pg_temp.u('P'), (SELECT soggetto_ruolo_id FROM _cp), 'CLIENTE',
                                      (SELECT soggetto_ruolo_id FROM _m), true),
       'CLIENTE', (SELECT soggetto_ruolo_id FROM _cp)
UNION ALL
SELECT 'F', dbops.fn_pgtap_crea_veste(pg_temp.u('F'), (SELECT soggetto_ruolo_id FROM _cf), 'FORNITORE_PORTALE',
                                      NULL, true),
       'FORNITORE_PORTALE', (SELECT soggetto_ruolo_id FROM _cf);

-- La sessione come la scrive il backend: le GUC d'identita' insieme. Senza
-- argomenti e' la sessione vuota.
CREATE OR REPLACE FUNCTION pg_temp.sessione(p_chi text DEFAULT NULL, p_veste text DEFAULT NULL) RETURNS void
LANGUAGE sql AS $$
    SELECT set_config('app.current_user_id',     COALESCE(pg_temp.u(p_chi)::text, ''), true),
           set_config('app.current_identita_id', COALESCE((SELECT id::text FROM _vesti WHERE veste = p_veste), ''), true),
           set_config('app.ruolo_applicativo',   COALESCE((SELECT ruolo FROM _vesti WHERE veste = p_veste), ''), true),
           set_config('app.soggetto_ruolo_id',   COALESCE((SELECT soggetto_ruolo_id::text FROM _vesti WHERE veste = p_veste), ''), true)
$$;

-- Di chi e' il profilo, in testo: tipo della veste e ruolo anagrafico del soggetto.
CREATE OR REPLACE FUNCTION pg_temp.di_chi(p jsonb) RETURNS text
LANGUAGE sql AS $$ SELECT format('%s|%s', p ->> 'ruolo_applicativo', p -> 'soggetto' ->> 'soggetto_ruolo_id') $$;
CREATE OR REPLACE FUNCTION pg_temp.atteso(p_veste text) RETURNS text
LANGUAGE sql AS $$ SELECT format('%s|%s', ruolo, soggetto_ruolo_id) FROM _vesti WHERE veste = p_veste $$;

-- I poteri del profilo: super admin, e i valori distinti delle tre mappe.
CREATE OR REPLACE FUNCTION pg_temp.poteri(p jsonb) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s|%s|%s', p ->> 'is_super_admin',
                  (SELECT string_agg(DISTINCT v, ',') FROM jsonb_each_text(p -> 'permessi_area') e(k, v)),
                  (SELECT string_agg(DISTINCT v, ',') FROM jsonb_each_text(p -> 'azioni_abilitate') e(k, v)),
                  (SELECT string_agg(DISTINCT v, ',') FROM jsonb_each_text(p -> 'permessi_oggetto') e(k, v)))
$$;

-- ============================================================
-- 1-8 M, operatore e cliente
-- ============================================================
SELECT pg_temp.sessione('M', 'MO');
CREATE TEMP TABLE _prof_operatore AS SELECT script.fn_get_user_profile(pg_temp.u('M')) AS p;

SELECT is(
    (SELECT format('%s|%s|%s', pg_temp.di_chi(p), p -> 'risorse_umane' ->> 'soggetto_ruolo_id',
                   p -> 'emittente' ->> 'emittente_fiscale_id') FROM _prof_operatore),
    format('%s|%s|%s', pg_temp.atteso('MO'), (SELECT soggetto_ruolo_id FROM _vesti WHERE veste = 'MO'),
           (SELECT emittente_fiscale_id FROM _m)),
    '1. dalla sessione di operatore: veste, soggetto, risorsa umana ed emittente dell''operatore');

SELECT is(
    (SELECT pg_temp.poteri(p) FROM _prof_operatore),
    'true|TUTTO|true|TUTTO',
    '2. ...coi poteri del super admin: sono quelli che dal portale non devono esserci');

SELECT pg_temp.sessione('M', 'MC');
CREATE TEMP TABLE _prof_cliente AS SELECT script.fn_get_user_profile(pg_temp.u('M')) AS p;

SELECT is(
    (SELECT pg_temp.di_chi(p) FROM _prof_cliente), pg_temp.atteso('MC'),
    '3. lo stesso utente dalla sessione CLIENTE: ruolo e soggetto sono del cliente');

SELECT is(
    (SELECT format('%s|%s', jsonb_typeof(p -> 'risorse_umane'), jsonb_typeof(p -> 'emittente')) FROM _prof_cliente),
    'null|null',
    '4. ...risorse_umane ed emittente: chiavi presenti, valore null');

SELECT is(
    (SELECT pg_temp.poteri(p) FROM _prof_cliente),
    'false|BLOCCATO|false|BLOCCATO',
    '5. ...nessun potere di operatore: super admin, aree, azioni, oggetti');

SELECT pg_temp.sessione();
SELECT is(
    pg_temp.di_chi(script.fn_get_user_profile(pg_temp.u('M'))), pg_temp.atteso('MO'),
    '6. senza sessione: la veste OPERATORE di riferimento');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(
    (SELECT auth_user_id FROM dbops.fn_pgtap_crea_emittente_operatore())); END $ctx$;
SELECT is(
    pg_temp.di_chi(script.fn_get_user_profile(pg_temp.u('M'))), pg_temp.atteso('MO'),
    '7. dalla sessione di un altro operatore: la veste OPERATORE di riferimento di M');

SELECT pg_temp.sessione('M', 'MC');
SELECT set_config('app.current_identita_id', '', true);
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M'))),
    'E_ADMIN_VALIDAZIONE',
    '8. sessione di portale senza la sua identita'': rifiutata, nessun ripiego sull''operatore');

-- ============================================================
-- 9-11 M: la veste della sessione e il suo tipo non concordano
-- ============================================================
-- ⚠️ I permessi leggono app.ruolo_applicativo e non la veste: senza il rifiuto,
--   il profilo direbbe CLIENTE coi poteri del test 2.
SELECT pg_temp.sessione('M', 'MC');
SELECT set_config('app.ruolo_applicativo', '', true);
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M')),
    '%non dichiara il tipo della sua veste%',
    '9. la veste CLIENTE senza il suo tipo: rifiutata');

SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M')),
    '%non dichiara il tipo della sua veste%',
    '10. la veste CLIENTE col tipo OPERATORE: rifiutata');

SELECT set_config('app.ruolo_applicativo', '', true);
SELECT set_config('app.current_user_id', '', true);
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M')),
    '%Nessuna veste per il profilo%',
    '11. una veste in sessione senza tipo ne'' utente: nessun ripiego sull''operatore');

-- ============================================================
-- 12-16 P, solo cliente
-- ============================================================
SELECT pg_temp.sessione('P', 'P');
CREATE TEMP TABLE _prof_p AS SELECT script.fn_get_user_profile(pg_temp.u('P')) AS p;

SELECT is(
    (SELECT pg_temp.di_chi(p) FROM _prof_p), pg_temp.atteso('P'),
    '12. chi e'' solo cliente, dalla sua sessione: il profilo c''e'', col suo soggetto');

SELECT is(
    (SELECT array_agg(k ORDER BY k) FROM _prof_p, jsonb_object_keys(p) k),
    (SELECT array_agg(k ORDER BY k) FROM _prof_operatore, jsonb_object_keys(p) k),
    '13. ...con le stesse chiavi del profilo dell''operatore');

SELECT pg_temp.sessione();
-- ⚠️ Il frammento della frase e non il codice: E_ADMIN_VALIDAZIONE esce anche
--   per «auth_user non trovato».
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('P')),
    '%Nessuna veste per il profilo%',
    '14. senza sessione chi e'' solo cliente non ha una veste da guardare');

SELECT pg_temp.sessione('P', 'MC');
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('P')),
    '%Nessuna veste per il profilo%',
    '15. con in sessione la veste di un''altra credenziale: rifiutato');

SELECT pg_temp.sessione('P', 'P');
SELECT throws_like(
    format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M')),
    '%Nessuna veste per il profilo%',
    '16. dalla sessione di un cliente non si legge il profilo di un operatore');

-- ============================================================
-- 17 F, solo fornitore
-- ============================================================
SELECT pg_temp.sessione('F', 'F');
SELECT is(
    pg_temp.di_chi(script.fn_get_user_profile(pg_temp.u('F'))), pg_temp.atteso('F'),
    '17. chi e'' solo fornitore, dalla sua sessione: il profilo c''e'', col suo soggetto');

-- ============================================================
-- 18-20 Le vesti spente
-- ============================================================
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _m)); END $ctx$;
-- ⚠️ P per prima: la spegne M, che con la sua veste spenta non vedrebbe piu' niente.
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _vesti WHERE veste = 'P'), '{"attivo": false}');
SELECT dbops.fn_pgtap_imposta_veste((SELECT id FROM _vesti WHERE veste = 'MO'), '{"attivo": false}');

SELECT pg_temp.sessione('M', 'MC');
SELECT is(
    pg_temp.di_chi(script.fn_get_user_profile(pg_temp.u('M'))), pg_temp.atteso('MC'),
    '18. con la veste di operatore spenta si entra ancora come cliente');

SELECT pg_temp.sessione('M', 'MO');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('M'))),
    'E_UTENTE_DISABILITATO',
    '19. ...ma non come operatore');

SELECT pg_temp.sessione('P', 'P');
SELECT is(
    dbops.fn_pgtap_codice_errore(format('SELECT script.fn_get_user_profile(%s)', pg_temp.u('P'))),
    'E_UTENTE_DISABILITATO',
    '20. la veste CLIENTE della sessione spenta: rifiutata');

SELECT * FROM finish();
ROLLBACK;
