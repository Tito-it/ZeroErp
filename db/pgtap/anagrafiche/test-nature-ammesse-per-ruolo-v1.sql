-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Le nature che un ruolo ammette: la matrice config.tipi_ruoli_nature_ammesse
-- letta in un posto solo.
--   anagrafiche.fn_nature_ammesse_per_ruolo                    20261208-82
--   anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa       20261208-83 (la legge dal BB)
--   anagrafiche.fn_registra_iscrizione                          20261208-84 (la natura dichiarata)
-- Brief: brief-db-accessi-area-clienti §5.15.16 (R-A-2, Q-A2-a).
--
-- ⭐ I casi si COSTRUISCONO (regola zero): le righe di matrice del gestore (GE)
--   si tolgono nella transazione e si riscrivono caso per caso, con id espliciti
--   alti (il seed carica id espliciti senza far avanzare l'identity). Nessun
--   caso dipende dalle righe di oggi.
-- ⭐ Il controesempio del BE (Q-A2-a): il ruolo con le righe tutte spente e'
--   VINCOLATO, non libero. «Basta una riga, anche spenta» (guida
--   soggetti-e-ruoli-anagrafici, «La compatibilita' natura ↔ ruolo»).
--
-- Elenco test (plan 12):
--   La forma
--    1) SQL BEGIN ATOMIC, STABLE, INVOKER; l'app la esegue
--   Il building block
--    2) il ruolo senza righe: ogni macro-tipologia ammessa, non vincolato, una riga per macro-tipologia
--    3) una riga attiva e valida: ammessa solo la sua natura, il ruolo vincolato su ogni riga
--    4) la sola riga spenta: vincolato, nessuna natura ammessa (il controesempio del BE)
--    5) una riga che vale da domani: oggi no, domani si'
--    6) una riga scaduta ieri: oggi no, ieri si'
--    7) tipo di ruolo NULL: libero
--   Una sede sola (regola del 2)
--    8) PRESIDIO: l'unico lettore della matrice nel database e' il building block
--       (pg_depend per le BEGIN ATOMIC e le viste, il testo per le altre)
--    9) PRESIDIO: lo chiama solo anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo,
--       che lo compone col privato; guard e iscrizione leggono quello
--       (test-reseller-non-privato-v1, 17-18)
--   Il guard, dal building block
--   10) la sola riga spenta: un ruolo GE a una persona fisica e' rifiutato, E_RUOLO_NATURA_NON_AMMESSA
--   11) nessuna riga: il ruolo GE a una persona fisica passa il guard
--   12) la riga della persona fisica attiva: passa; la persona giuridica senza riga: rifiutata
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(12);

-- Esegue un'istruzione coi vincoli differiti e la annulla: 'ok' se passa, il
-- nome del vincolo (il codice d'errore del dominio) o lo SQLSTATE se no.
-- I guard BEFORE parlano; i controlli differiti della nascita del ruolo non
-- scattano, perche' la prova si annulla prima del COMMIT.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_codice text;  -- un nome di vincolo, nessuna colonna
BEGIN
    BEGIN
        SET CONSTRAINTS ALL DEFERRED;
        EXECUTE p_sql;
        RAISE EXCEPTION 'prova: si annulla' USING ERRCODE = 'ZL801';
    EXCEPTION
        WHEN SQLSTATE 'ZL801' THEN
            RETURN 'ok';
    END;
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME;
    RETURN COALESCE(NULLIF(v_codice, ''), SQLSTATE);
END $$;

-- Le nature del gestore, in una stringa: natura:ammessa:vincolato, in ordine.
CREATE OR REPLACE FUNCTION pg_temp.nature(p_tipo_ruolo_id integer, p_oggi date) RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(n.tipo_soggetto_id || ':' || n.ammessa || ':' || n.vincolato, ',' ORDER BY n.tipo_soggetto_id)
      FROM anagrafiche.fn_nature_ammesse_per_ruolo(p_tipo_ruolo_id, p_oggi) n
$$;

CREATE TEMP TABLE _f AS
SELECT (SELECT tr.id FROM config.tipi_ruoli tr WHERE tr.codice_interno = 'GE') AS ruolo,
       script.fn_data_operativa() AS oggi,
       (SELECT string_agg(ts.id || ':true:false', ',' ORDER BY ts.id) FROM config.tipi_soggetto ts) AS tutte_libere,
       (SELECT string_agg(ts.id || ':false:true', ',' ORDER BY ts.id) FROM config.tipi_soggetto ts) AS nessuna,
       (SELECT string_agg(ts.id || ':' || (ts.id = 'PF') || ':true', ',' ORDER BY ts.id)
          FROM config.tipi_soggetto ts) AS solo_pf;

-- Una riga di matrice del gestore, con un id esplicito alto.
CREATE OR REPLACE FUNCTION pg_temp.riga(p_tipo_soggetto text, p_attivo boolean,
                                        p_dal date DEFAULT NULL, p_al date DEFAULT NULL) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO config.tipi_ruoli_nature_ammesse (id, tipo_ruolo_id, tipo_soggetto_id, attivo, valido_dal, valido_al)
    SELECT (SELECT max(id) + 1000 FROM config.tipi_ruoli_nature_ammesse),
           (SELECT ruolo FROM _f), p_tipo_soggetto, p_attivo, p_dal, p_al
$$;

-- Due soggetti: una persona fisica, una persona giuridica.
CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_pf('Naturati', 'Primo', NULL, script.fn_stato_id_da_iso2('IT'), NULL) AS pf,
       dbops.fn_pgtap_crea_soggetto_pg('Naturati SRL ' || md5(clock_timestamp()::text)) AS pg;

-- La matrice del gestore si toglie: ogni caso la riscrive.
DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _f);

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    (SELECT concat_ws('|', l.lanname, p.prosqlbody IS NOT NULL, p.provolatile, p.prosecdef,
                      has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'))
       FROM pg_proc p JOIN pg_language l ON l.oid = p.prolang
      WHERE p.oid = 'anagrafiche.fn_nature_ammesse_per_ruolo(integer, date)'::regprocedure),
    'sql|t|s|f|t',
    '1. SQL BEGIN ATOMIC, STABLE, INVOKER, eseguibile dall''app');

-- ============================================================
-- Il building block
-- ============================================================
SELECT is(
    pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi FROM _f)),
    (SELECT tutte_libere FROM _f),
    '2. il ruolo senza righe: ogni macro-tipologia ammessa, il ruolo non vincolato');

SELECT pg_temp.riga('PF', true);
SELECT is(
    pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi FROM _f)),
    (SELECT solo_pf FROM _f),
    '3. una riga attiva e valida: ammessa solo la sua natura, il ruolo vincolato');

UPDATE config.tipi_ruoli_nature_ammesse SET attivo = false WHERE tipo_ruolo_id = (SELECT ruolo FROM _f);
SELECT is(
    pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi FROM _f)),
    (SELECT nessuna FROM _f),
    '4. la sola riga spenta: il ruolo resta vincolato e non ammette nessuna natura');

UPDATE config.tipi_ruoli_nature_ammesse
   SET attivo = true, valido_dal = (SELECT oggi + 1 FROM _f)
 WHERE tipo_ruolo_id = (SELECT ruolo FROM _f);
SELECT is(
    pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi FROM _f)) || ' / '
    || pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi + 1 FROM _f)),
    (SELECT nessuna || ' / ' || solo_pf FROM _f),
    '5. una riga che vale da domani: oggi nessuna natura, domani la sua');

UPDATE config.tipi_ruoli_nature_ammesse
   SET valido_dal = (SELECT oggi - 30 FROM _f), valido_al = (SELECT oggi - 1 FROM _f)
 WHERE tipo_ruolo_id = (SELECT ruolo FROM _f);
SELECT is(
    pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi FROM _f)) || ' / '
    || pg_temp.nature((SELECT ruolo FROM _f), (SELECT oggi - 1 FROM _f)),
    (SELECT nessuna || ' / ' || solo_pf FROM _f),
    '6. una riga scaduta ieri: oggi nessuna natura, ieri la sua');

SELECT is(
    pg_temp.nature(NULL, (SELECT oggi FROM _f)),
    (SELECT tutte_libere FROM _f),
    '7. tipo di ruolo NULL: libero');

-- ============================================================
-- Una sede sola (regola del 2)
-- ============================================================
-- Le BEGIN ATOMIC e le viste dichiarano la matrice in pg_depend; le funzioni
-- a stringa (plpgsql, sql) la nominano nel testo. I test non sono lettori.
SELECT is(
    (SELECT string_agg(DISTINCT lettore, ',' ORDER BY lettore)
       FROM (SELECT n.nspname || '.' || p.proname AS lettore
               FROM pg_depend d
               JOIN pg_proc p ON p.oid = d.objid
               JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE d.classid = 'pg_proc'::regclass
                AND d.refclassid = 'pg_class'::regclass
                AND d.refobjid = 'config.tipi_ruoli_nature_ammesse'::regclass
             UNION ALL
             SELECT n.nspname || '.' || c.relname
               FROM pg_depend d
               JOIN pg_rewrite r ON r.oid = d.objid
               JOIN pg_class c ON c.oid = r.ev_class
               JOIN pg_namespace n ON n.oid = c.relnamespace
              WHERE d.classid = 'pg_rewrite'::regclass
                AND d.refclassid = 'pg_class'::regclass
                AND d.refobjid = 'config.tipi_ruoli_nature_ammesse'::regclass
                AND r.ev_class <> 'config.tipi_ruoli_nature_ammesse'::regclass
             UNION ALL
             SELECT n.nspname || '.' || p.proname
               FROM pg_proc p
               JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE p.prosrc LIKE '%tipi\_ruoli\_nature\_ammesse%'
                AND n.nspname NOT LIKE 'pg\_temp%') x),
    'anagrafiche.fn_nature_ammesse_per_ruolo',
    '8. PRESIDIO: la matrice delle nature la legge solo il building block');

-- ⭐ Dal giro del reseller non privato (D-R-33) la matrice non si legge piu'
--   da sola: il building block delle nature di dettaglio la compone col flag
--   privato_ammesso, e guard e iscrizione chiamano quello. Il BB della matrice ha
--   un chiamante solo; le BEGIN ATOMIC lo dichiarano in pg_depend, le altre nel testo.
SELECT is(
    (SELECT string_agg(DISTINCT chiamante, ',' ORDER BY chiamante)
       FROM (SELECT n.nspname || '.' || p.proname AS chiamante
               FROM pg_depend d
               JOIN pg_proc p ON p.oid = d.objid
               JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE d.classid = 'pg_proc'::regclass
                AND d.refclassid = 'pg_proc'::regclass
                AND d.refobjid = 'anagrafiche.fn_nature_ammesse_per_ruolo(integer, date)'::regprocedure
             UNION ALL
             SELECT n.nspname || '.' || p.proname
               FROM pg_proc p
               JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE p.prosrc LIKE '%fn\_nature\_ammesse\_per\_ruolo(%'
                AND n.nspname NOT LIKE 'pg\_temp%') x),
    'anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo',
    '9. PRESIDIO: la matrice la compone solo il building block delle nature di dettaglio');

-- ============================================================
-- Il guard, dal building block
-- ============================================================
DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _f);
SELECT pg_temp.riga('PF', false);
SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                          (SELECT pf FROM _s), (SELECT ruolo FROM _f))),
    'E_RUOLO_NATURA_NON_AMMESSA',
    '10. la sola riga spenta: il ruolo a una persona fisica e'' rifiutato, il ruolo e'' vincolato');

DELETE FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = (SELECT ruolo FROM _f);
SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                          (SELECT pf FROM _s), (SELECT ruolo FROM _f))),
    'ok',
    '11. nessuna riga: il ruolo a una persona fisica passa il guard');

SELECT pg_temp.riga('PF', true);
SELECT is(
    pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                          (SELECT pf FROM _s), (SELECT ruolo FROM _f))) || '|'
    || pg_temp.codice(format('INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id) VALUES (%L, %s)',
                             (SELECT pg FROM _s), (SELECT ruolo FROM _f))),
    'ok|E_RUOLO_NATURA_NON_AMMESSA',
    '12. la riga della persona fisica: la persona fisica passa, la persona giuridica no');

SELECT * FROM finish();
ROLLBACK;
