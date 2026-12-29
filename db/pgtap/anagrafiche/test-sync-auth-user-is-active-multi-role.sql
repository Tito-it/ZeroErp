-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: anagrafiche.fn_sync_auth_user_is_active (§7.1.2 WIP
-- multi-face-auth, post-cutover §13.3.4).
--
-- La funzione post-cutover legge SOLO da identita_digitali (niente
-- fallback legacy su risorse_umane_auth_user, niente doppia verifica
-- OPERATORE). Deve gestire correttamente i 5 ruoli applicativi
-- OPERATORE / CLIENTE / FORNITORE_PORTALE
-- (API_CLIENT escluso: non ha corrispondente auth_user nel modello
-- attuale).
-- ⚠️ Rev 2026-10-02 (brief-db-be-fe-area-accessi R-DB-1): DISABILITATO
-- non e' piu' un tipo di veste. Una veste si spegne con attivo = false
-- e tiene il tipo; la tabella viva rifiuta DISABILITATO. Il test 9, che
-- spegneva la veste cambiandone il tipo, ora prova il rifiuto.
--
-- Il test esistente test-sync-auth-user-is-active.sql copre OPERATORE
-- regression via RUA legacy (ora vista); questo file copre i 4 ruoli
-- nuovi + edge case guard/orfano.
--
-- Semantica attesa:
--   - NULL / <=0 p_auth_user_id -> raise E_PARAMETRO_INVALIDO
--   - Utente senza identita accesa -> spenta (nessuna veste utilizzabile)
--   - veste attiva con finestra valida + soggetto attivo ->
--     should_active = true
--   - veste con attivo=false -> should_active = false
--   - veste fuori finestra (valido_al < script.fn_data_operativa()) ->
--     should_active = false
--   - DISABILITATO non si scrive: E_RUOLO_APPLICATIVO_RITIRATO
--
-- Indice test (1..10, il 3 in due: plan 11):
--    1. Guard: p_auth_user_id NULL -> raise
--    2. Guard: p_auth_user_id = 0 -> raise
--    3. Utente orfano (nessuna identita) acceso -> la sync lo spegne (3a, 3b)
--    4. CLIENTE attiva + soggetto attivo -> auth_user.is_active=true
--    5. CLIENTE con identita attivo=false -> auth_user.is_active=false
--    6. CLIENTE fuori finestra temporale -> auth_user.is_active=false
--    7. FORNITORE_PORTALE attiva -> auth_user.is_active=true
--    8. una seconda veste CLIENTE, su un altro cliente, attiva -> auth_user.is_active=true
--    9. Cambio ruolo_applicativo a DISABILITATO -> rifiutato
--       (E_RUOLO_APPLICATIVO_RITIRATO, rev 2026-10-02)
--   10. Identita riattivata dopo disabilitazione -> auth_user.is_active=true
--
-- rev 2026-12-29: due clienti e un fornitore costruiti (guida pgTAP, «Il mondo si
--   costruisce»): prima si cercavano liberi nei dati e i casi 4-10 si saltavano.
--   Il 3a era rosso per il confronto ('t' contro 'true'), non per la funzione.
--   Ogni caso mette la credenziale al valore OPPOSTO all'atteso prima della sync.
--
-- BEGIN; + ROLLBACK a fine file (isolamento completo).
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(11);

-- =========================================================
-- 1) Guard: p_auth_user_id NULL -> raise E_PARAMETRO_INVALIDO
-- =========================================================
SELECT throws_ok(
    $$ SELECT anagrafiche.fn_sync_auth_user_is_active(NULL::integer) $$,
    'P0001',
    NULL,
    '1. Guard: auth_user_id NULL -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 2) Guard: p_auth_user_id = 0 -> raise E_PARAMETRO_INVALIDO
-- =========================================================
SELECT throws_ok(
    $$ SELECT anagrafiche.fn_sync_auth_user_is_active(0::integer) $$,
    'P0001',
    NULL,
    '2. Guard: auth_user_id <= 0 -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 3) Utente orfano (auth_user esiste ma nessuna identita) -> false
-- =========================================================
DO $pgtap$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user
        (username, password, is_active, is_staff, is_superuser,
         first_name, last_name, email, date_joined)
    VALUES
        ('_pgtap_sync_orfano_' || substring(md5(clock_timestamp()::text) from 1 for 8),
         '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;

    CREATE TEMP TABLE _t_au_orfano (au_id int);
    INSERT INTO _t_au_orfano VALUES (v_au);
END
$pgtap$;

-- ⚠️ Rev 2026-11-26 (D-G2-1 di Tid, brief-db-accessi-area-clienti §5.1):
--   il caso chiedeva «nessuna modifica», ma la funzione SPEGNE una
--   credenziale accesa senza vesti (nessuna veste utilizzabile): il test
--   era rosso in baseline sulla scelta sbagliata. Il modello non ammette
--   una credenziale senza vesti accesa, e ora la spengono anche il trigger
--   e il job.
SELECT is(
    anagrafiche.fn_sync_auth_user_is_active((SELECT au_id FROM _t_au_orfano)),
    true,
    '3a. Utente orfano (nessuna identita) acceso -> la sync lo spegne (true)'
);
SELECT is(
    (SELECT is_active FROM django.auth_user WHERE id = (SELECT au_id FROM _t_au_orfano)),
    false,
    '3b. ... e la credenziale resta spenta'
);

-- =========================================================
-- Setup casi 4..10: tre credenziali, ciascuna con la sua veste.
--   CLI1, CLI2  due clienti diversi, veste CLIENTE
--   FORN        un fornitore, veste FORNITORE_PORTALE
-- =========================================================
CREATE TEMP TABLE _v (caso text, au_id int, veste_id bigint);
DO $vesti$
DECLARE
    k    record;
    v_au int;
BEGIN
    FOR k IN
        SELECT v.caso, 'CLIENTE'::config.ruolo_applicativo AS ruolo, c.soggetto_ruolo_id AS sr
          FROM (VALUES ('CLI1'), ('CLI2')) v(caso), dbops.fn_pgtap_crea_cliente('sync ' || v.caso) c
        UNION ALL
        SELECT 'FORN', 'FORNITORE_PORTALE', f.soggetto_ruolo_id
          FROM (SELECT dbops.fn_pgtap_crea_soggetto_pg('Fornitore sync') AS id) s,
               anagrafiche.fn_crea_fornitore(s.id) f
    LOOP
        INSERT INTO django.auth_user
            (username, password, is_active, is_staff, is_superuser, first_name, last_name, email, date_joined)
        VALUES ('_pgtap_sync_' || k.caso || '_' || substring(md5(clock_timestamp()::text) from 1 for 8),
                '!', true, false, false, '', '', '', now())
        RETURNING id INTO v_au;
        INSERT INTO _v VALUES (k.caso, v_au, dbops.fn_pgtap_crea_veste(v_au, k.sr, k.ruolo, NULL, true));
    END LOOP;
END
$vesti$;

-- La sync partendo da una credenziale messa a p_prima: rende com'e' dopo.
--   Lo stato finale e' il contratto; il valore di ritorno (true se ha scritto) lo prova il 3a.
CREATE FUNCTION pg_temp.sync(p_caso text, p_prima boolean) RETURNS boolean LANGUAGE plpgsql AS $f$
DECLARE v_au int := (SELECT au_id FROM _v WHERE caso = p_caso);
BEGIN
    UPDATE django.auth_user SET is_active = p_prima WHERE id = v_au;
    PERFORM anagrafiche.fn_sync_auth_user_is_active(v_au);
    RETURN (SELECT is_active FROM django.auth_user WHERE id = v_au);
END $f$;
CREATE FUNCTION pg_temp.veste(p_campi jsonb) RETURNS void LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_imposta_veste((SELECT veste_id FROM _v WHERE caso = 'CLI1'), p_campi)
$f$;

SELECT is(pg_temp.sync('CLI1', false), true,
    '4. CLIENTE attiva + soggetto attivo -> auth_user.is_active=true');

SELECT pg_temp.veste('{"attivo": false}');
SELECT is(pg_temp.sync('CLI1', true), false,
    '5. CLIENTE con identita.attivo=false -> auth_user.is_active=false');

-- Tutte e due le date nel passato: chk_identita_digitali_date vuole valido_dal <= valido_al.
SELECT pg_temp.veste(jsonb_build_object('attivo', true, 'valido_dal', script.fn_data_operativa() - 2,
                                        'valido_al', script.fn_data_operativa() - 1));
SELECT is(pg_temp.sync('CLI1', true), false,
    '6. CLIENTE fuori finestra temporale (valido_al ieri) -> auth_user.is_active=false');
SELECT pg_temp.veste(jsonb_build_object('valido_dal', script.fn_data_operativa(), 'valido_al', NULL));

SELECT is(pg_temp.sync('FORN', false), true,
    '7. FORNITORE_PORTALE attiva -> auth_user.is_active=true');
SELECT is(pg_temp.sync('CLI2', false), true,
    '8. la seconda veste CLIENTE attiva -> auth_user.is_active=true');

-- =========================================================
-- 9) Cambio ruolo_applicativo a DISABILITATO -> rifiutato
--    (rev 2026-10-02, R-DB-1): spegnere una veste e' attivo = false,
--    il tipo resta. Il guard di coerenza parla prima del CHECK
--    chk_identita_digitali_ruolo_non_ritirato.
-- =========================================================
SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT pg_temp.veste('{"ruolo_applicativo": "DISABILITATO"}')$$),
    'E_RUOLO_APPLICATIVO_RITIRATO',
    '9. ruolo_applicativo=DISABILITATO -> rifiutato (E_RUOLO_APPLICATIVO_RITIRATO)');

-- =========================================================
-- 10) Riattivazione: spenta, la credenziale segue; riaccesa, torna
-- =========================================================
SELECT pg_temp.veste('{"attivo": false}');
CREATE TEMP TABLE _spenta AS SELECT pg_temp.sync('CLI1', true) AS accesa;
SELECT pg_temp.veste('{"attivo": true}');
SELECT is((SELECT accesa FROM _spenta)::text || ' -> ' || pg_temp.sync('CLI1', false)::text, 'false -> true',
    '10. Veste spenta e poi riaccesa -> auth_user.is_active la segue');

SELECT * FROM finish();
ROLLBACK;
