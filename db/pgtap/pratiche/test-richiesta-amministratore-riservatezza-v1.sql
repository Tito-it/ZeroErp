-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE … FORCE ROW LEVEL SECURITY, locale alla
--   transazione: e' il FORCE a rendere il proprietario soggetto alle policy. E
--   la fixture costruisce due aziende e tre persone, che un operatore dentro
--   un perimetro non potrebbe creare.
-- pgtap-contesto: escluso — il soggetto del test e' chi guarda: ogni caso apre
--   il contesto della sua persona.
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Una pratica riservata la legge chi l'ha aperta e il SUPER_ADMIN
--   20261227-37 … -41, -44, -54, -56, -57.
--   Brief: brief-db-richiesta-all-amministratore §7.3.
--
--   1-2   la pratica nasce col richiedente di sessione e la riservatezza del
--         tipo, qualunque valore passi chi scrive
--   3-7   chi ha chiesto legge pratica, step, giornale, richiesta e vista
--   8-10  e non modifica la pratica, non chiude lo step, non cancella il giornale
--   11-15 un collega della stessa azienda non vede niente di tutto questo, e
--         nessun operatore legge le richieste di tutte le aziende
--   16    ma vede una pratica normale della sua azienda: la policy toglie solo
--         le riservate
--   17-18 lo storico: il collega non legge la storia, chi ha chiesto si'
--   19    la storia di una pratica normale cancellata resta leggibile
--   20-22 il SUPER_ADMIN vede e modifica; con un'altra azienda scelta non la vede
--   23    ma la lettura di tutte le aziende gliela rende
--   24    le sei shadow delle pratiche hanno la policy riservata
--   25    una pratica riservata non si cancella, nemmeno dal SUPER_ADMIN
--   26-27 riservatezza e richiedente non cambiano
--   28-29 la postura: l'applicazione legge la tabella delle richieste e non la
--         scrive; i verbi non sono di PUBLIC
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(29);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
CREATE TEMP TABLE _altra AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _collega AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('collega', false);
DO $scope$ BEGIN
    PERFORM dbops.fn_pgtap_sposta_scope_operatore(
        (SELECT auth_user_id FROM _collega), (SELECT emittente_fiscale_id FROM _az));
END $scope$;

-- Le policy accese per il proprietario, su una delle due meta' alla volta.
--   testata    solo pratiche.pratiche;
--   satelliti  i satelliti, la richiesta e lo storico, con la testata SPENTA: le
--              funzioni di scope sono SECURITY DEFINER e trovano la pratica
--              leggendo oltre la row level security. Con la testata in FORCE
--              non la troverebbero, e il test misurerebbe un caso che
--              nell'applicazione non esiste;
--   spente     dove lavorano i verbi e il trigger dello storico.
CREATE FUNCTION pg_temp.policy(p_meta text) RETURNS void LANGUAGE plpgsql AS $f$
DECLARE v_t text;
BEGIN
    FOREACH v_t IN ARRAY ARRAY['pratiche.pratiche', 'pratiche.flussi', 'pratiche.giornale',
                               'pratiche.richieste_amministratore', 'storico.pratiche', 'storico.flussi',
                               'anagrafiche.identita_digitali']
    LOOP
        EXECUTE format('ALTER TABLE %s %s ROW LEVEL SECURITY', v_t,
                       CASE WHEN p_meta = CASE WHEN v_t = 'pratiche.pratiche' THEN 'testata' ELSE 'satelliti' END
                            THEN 'FORCE' ELSE 'NO FORCE' END);
    END LOOP;
END $f$;

-- Quello che ciascuno vede: caso -> valore. Lo scrive il blocco, lo leggono i test.
CREATE TEMP TABLE _visto (caso text PRIMARY KEY, valore text);

DO $casi$
DECLARE
    v_io       integer := (SELECT auth_user_id FROM _az);
    v_collega  integer := (SELECT auth_user_id FROM _collega);
    v_ef       bigint  := (SELECT emittente_fiscale_id FROM _az);
    v_altra    bigint  := (SELECT emittente_fiscale_id FROM _altra);
    v_tipo     integer := (SELECT id FROM pratiche.tipi_prestazione WHERE codice_interno = 'RICHIESTA_AMMINISTRATORE');
    v_normale  integer := (SELECT id FROM pratiche.tipi_prestazione WHERE codice_interno = 'PREVENTIVI');
    v_p        bigint;
    v_n        bigint;
    v_canc     bigint;
    v_f        bigint;
    v_prima    jsonb;
    v_righe    integer;
BEGIN
    -- Chi chiede. La pratica col verbo del dominio, passando valori falsi.
    PERFORM script.fn_pgtap_set_contesto_operatore(v_io);
    INSERT INTO pratiche.pratiche (emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id,
                                   riservata, richiedente_auth_user_id)
    SELECT v_ef, v_tipo, sp.id, pp.id, false, v_collega
      FROM config.stati_pratiche sp, config.priorita_pratiche pp
     WHERE sp.codice_interno = 'APERTA' AND pp.codice_interno = 'NORMALE'
    RETURNING id INTO v_p;
    INSERT INTO _visto SELECT 'nasce', p.riservata || ' ' || (p.richiedente_auth_user_id = v_io)
      FROM pratiche.pratiche p WHERE p.id = v_p;

    v_n := pratiche.fn_crea_pratica(v_ef, v_normale);
    INSERT INTO _visto SELECT 'nasce normale', p.riservata || ' ' || (p.richiedente_auth_user_id = v_io)
      FROM pratiche.pratiche p WHERE p.id = v_n;

    -- La richiesta vera, dal verbo: e' quella che i casi guardano.
    SELECT i.pratica_id INTO v_p
      FROM pratiche.fn_invia_richiesta_amministratore(
               'SOGGETTO', gen_random_uuid()::text, 'E_MODIFICA_RISERVATA_AMMINISTRATORE') i;
    SELECT f.id INTO v_f FROM pratiche.flussi f WHERE f.pratica_id = v_p;

    -- Chi ha chiesto: la testata.
    PERFORM pg_temp.policy('testata');
    INSERT INTO _visto VALUES
        ('io pratica', (SELECT count(*) FROM pratiche.pratiche WHERE id = v_p)::text);
    UPDATE pratiche.pratiche SET descrizione = 'x' WHERE id = v_p;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    INSERT INTO _visto VALUES ('io modifica pratica', v_righe::text);

    -- E i satelliti.
    PERFORM pg_temp.policy('satelliti');
    INSERT INTO _visto VALUES
        ('io flusso',    (SELECT count(*) FROM pratiche.flussi WHERE pratica_id = v_p)::text),
        ('io giornale',  (SELECT count(*) > 0 FROM pratiche.giornale WHERE pratica_id = v_p)::text),
        ('io richiesta', (SELECT count(*) FROM pratiche.richieste_amministratore WHERE pratica_id = v_p)::text),
        ('io vista',     (SELECT string_agg((v.richiedente = script.fn_denominazione_della_credenziale(v_io))::text, ',')
                            FROM pratiche.vw_richieste_amministratore v WHERE v.pratica_id = v_p));
    UPDATE pratiche.flussi SET note_esito = 'x' WHERE id = v_f;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    INSERT INTO _visto VALUES ('io modifica flusso', v_righe::text);
    DELETE FROM pratiche.giornale WHERE pratica_id = v_p;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    INSERT INTO _visto VALUES ('io cancella giornale', v_righe::text);

    -- Una pratica normale cancellata, per la sua storia.
    PERFORM pg_temp.policy('spente');
    v_canc := pratiche.fn_crea_pratica(v_ef, v_normale);
    DELETE FROM pratiche.giornale WHERE pratica_id = v_canc;
    DELETE FROM pratiche.pratiche WHERE id = v_canc;

    -- Il SUPER_ADMIN, senza un'azienda scelta e poi con un'altra.
    PERFORM set_config('app.current_emittente_id', '', true);
    v_prima := dbops.fn_pgtap_entra_come_super_admin('riservatezza');
    PERFORM pg_temp.policy('testata');
    INSERT INTO _visto VALUES
        ('sa pratica', (SELECT count(*) FROM pratiche.pratiche WHERE id = v_p)::text);
    DELETE FROM pratiche.pratiche WHERE id = v_p;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    INSERT INTO _visto VALUES ('sa cancella', v_righe::text);
    PERFORM set_config('app.current_emittente_id', v_altra::text, true);
    INSERT INTO _visto VALUES
        ('sa altra azienda', (SELECT count(*) FROM pratiche.pratiche WHERE id = v_p)::text);
    PERFORM pg_temp.policy('satelliti');
    ALTER TABLE storico.flussi NO FORCE ROW LEVEL SECURITY;  -- la scrive il trigger, da proprietario
    PERFORM set_config('app.current_emittente_id', '', true);
    UPDATE pratiche.flussi SET note_esito = 'y' WHERE id = v_f;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    INSERT INTO _visto VALUES ('sa modifica flusso', v_righe::text);
    PERFORM pg_temp.policy('spente');
    PERFORM set_config('app.current_emittente_id', v_altra::text, true);
    INSERT INTO _visto VALUES
        ('sa tutte', (SELECT count(*) FROM pratiche.fn_richieste_amministratore_di_tutte_le_aziende()
                       WHERE pratica_id = v_p)::text);
    PERFORM set_config('app.current_emittente_id', '', true);

    -- Il collega.
    PERFORM script.fn_pgtap_set_contesto_operatore(v_collega);
    PERFORM pg_temp.policy('testata');
    INSERT INTO _visto VALUES
        ('collega pratica',   (SELECT count(*) FROM pratiche.pratiche WHERE id = v_p)::text),
        ('collega normale',   (SELECT count(*) FROM pratiche.pratiche WHERE id = v_n)::text);
    PERFORM pg_temp.policy('satelliti');
    INSERT INTO _visto VALUES
        ('collega flusso',    (SELECT count(*) FROM pratiche.flussi WHERE pratica_id = v_p)::text),
        ('collega giornale',  (SELECT count(*) FROM pratiche.giornale WHERE pratica_id = v_p)::text),
        ('collega giornale normale', (SELECT count(*) > 0 FROM pratiche.giornale WHERE pratica_id = v_n)::text),
        ('collega vista',     (SELECT count(*) FROM pratiche.vw_richieste_amministratore WHERE pratica_id = v_p)::text),
        ('collega storico',   ((SELECT count(*) FROM storico.flussi WHERE (snapshot ->> 'pratica_id')::bigint = v_p)
                             + (SELECT count(*) FROM storico.pratiche WHERE pratiche_id = v_p))::text),
        ('collega cancellata',(SELECT count(*) > 0 FROM storico.pratiche WHERE pratiche_id = v_canc)::text);

    PERFORM script.fn_pgtap_set_contesto_operatore(v_io);
    INSERT INTO _visto VALUES
        ('io storico', (SELECT count(*) > 0 FROM storico.flussi
                         WHERE (snapshot ->> 'pratica_id')::bigint = v_p)::text);
    PERFORM pg_temp.policy('spente');
    PERFORM set_config('pgtap.pratica', v_p::text, true);
END
$casi$;

CREATE FUNCTION pg_temp.v(p text) RETURNS text LANGUAGE sql AS 'SELECT valore FROM _visto WHERE caso = p';

SELECT is(pg_temp.v('nasce'), 'true true', '1. riservatezza dal tipo e richiedente dalla sessione, non dai valori passati');
SELECT is(pg_temp.v('nasce normale'), 'false true', '2. una pratica normale nasce non riservata, col suo richiedente');
SELECT is(pg_temp.v('io pratica'), '1', '3. chi ha chiesto vede la pratica');
SELECT is(pg_temp.v('io flusso'), '1', '4. e il suo step');
SELECT is(pg_temp.v('io giornale'), 'true', '5. e il giornale');
SELECT is(pg_temp.v('io richiesta'), '1', '6. e la richiesta');
SELECT is(pg_temp.v('io vista'), 'true', '7. e la riga della vista, una sola, col suo nome');
SELECT is(pg_temp.v('io modifica pratica'), '0', '8. ma non modifica la pratica');
SELECT is(pg_temp.v('io modifica flusso'), '0', '9. ne'' lo step: non se la chiude da se''');
SELECT is(pg_temp.v('io cancella giornale'), '0', '10. ne'' cancella il giornale');
SELECT is(pg_temp.v('collega pratica'), '0', '11. il collega non vede la pratica');
SELECT is(pg_temp.v('collega flusso'), '0', '12. ne'' lo step');
SELECT is(pg_temp.v('collega giornale'), '0', '13. ne'' il giornale');
SELECT is(pg_temp.v('collega vista'), '0', '14. ne'' la richiesta');
SELECT throws_like(
    'SELECT * FROM pratiche.fn_richieste_amministratore_di_tutte_le_aziende()',
    '%Non hai i permessi%',
    '15. e nessun operatore legge le richieste di tutte le aziende');
SELECT is(pg_temp.v('collega normale') || ' ' || pg_temp.v('collega giornale normale'), '1 true',
    '16. una pratica normale il collega la vede, col suo giornale');
SELECT is(pg_temp.v('collega storico'), '0', '17. il collega non legge la storia della riservata');
SELECT is(pg_temp.v('io storico'), 'true', '18. chi ha chiesto si''');
SELECT is(pg_temp.v('collega cancellata'), 'true', '19. la storia di una pratica normale cancellata resta leggibile');
SELECT is(pg_temp.v('sa pratica'), '1', '20. il SUPER_ADMIN vede la pratica');
SELECT is(pg_temp.v('sa modifica flusso'), '1', '21. e ne modifica lo step');
SELECT is(pg_temp.v('sa altra azienda'), '0', '22. con un''altra azienda scelta non la vede');
SELECT is(pg_temp.v('sa tutte'), '1', '23. ma la lettura di tutte le aziende gliela rende');
SELECT is(
    (SELECT count(*)::int FROM pg_policy p
      WHERE p.polname IN ('rls_sto_pratiche_riservata', 'rls_sto_flussi_riservata', 'rls_sto_sospensioni_riservata',
                          'rls_sto_note_pratiche_riservata', 'rls_sto_note_flussi_riservata',
                          'rls_sto_pratiche_sorgenti_riservata')
        AND NOT p.polpermissive),
    6, '24. le sei shadow delle pratiche hanno la policy RESTRICTIVE');
SELECT is(pg_temp.v('sa cancella'), '0', '25. una pratica riservata non si cancella, nemmeno dal SUPER_ADMIN');

SELECT throws_like(
    format('UPDATE pratiche.pratiche SET riservata = false WHERE id = %s', current_setting('pgtap.pratica')),
    '%non modificabile%',
    '26. la riservatezza non cambia dopo la nascita');
SELECT throws_like(
    format('UPDATE pratiche.pratiche SET richiedente_auth_user_id = %s WHERE id = %s',
           (SELECT auth_user_id FROM _collega), current_setting('pgtap.pratica')),
    '%non modificabile%',
    '27. e nemmeno il richiedente');

SELECT is(
    ARRAY[has_table_privilege('zeroerp_app', 'pratiche.richieste_amministratore', 'SELECT'),
          has_table_privilege('zeroerp_app', 'pratiche.richieste_amministratore', 'INSERT, UPDATE, DELETE')],
    ARRAY[true, false],
    '28. l''applicazione legge la tabella delle richieste e non la scrive');
SELECT is_empty(
    $$SELECT p.proname FROM pg_proc p
       WHERE p.pronamespace = 'pratiche'::regnamespace
         AND p.proname IN ('fn_invia_richiesta_amministratore', 'fn_chiudi_richiesta_amministratore',
                           'fn_ritira_richiesta_amministratore', 'fn_segna_letta_risposta_amministratore',
                           'fn_richieste_amministratore_di_tutte_le_aziende')
         AND (NOT has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
              OR EXISTS (SELECT 1 FROM aclexplode(p.proacl) a WHERE a.grantee = 0))$$,
    '29. i verbi li esegue l''applicazione, e non sono di PUBLIC');

SELECT * FROM finish();

ROLLBACK;
