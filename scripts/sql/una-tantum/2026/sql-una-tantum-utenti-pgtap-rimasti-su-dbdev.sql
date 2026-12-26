-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- SQL una tantum per Zero ERP — NON e' un changeSet
--
-- Toglie da dbdev i SUPER_ADMIN di fixture lasciati dallo smoke dei preventivi, e
-- l'eccezione di permesso che la stessa fixture ha scritto a dev.smoke
-- (brief-db-fattura-numerata-non-inviata §13.7 B; Tid, 2026-12-25).
--
-- QUANDO: dopo l'apply di 20261224-83, che ferma la causa. Senza, lo smoke ne lascia
--   altri due alla corsa dopo: con esegui=1 lo script si ferma se quel changeSet manca.
-- COME:  set -a; . db/internal.env; set +a
--        PROVA (il default): fa tutto, conta, e ANNULLA
--          psql -X -v ON_ERROR_STOP=1 -f <questo file>
--        DAVVERO:
--          psql -X -v ON_ERROR_STOP=1 -v esegui=1 -f <questo file>
--
-- COSA TOGLIE (per criterio, non per id; rilanciato non trova piu' niente):
--   gli utenti pgtap_... col nome della fixture («pgTAP», «Operatore override»), mai
--   entrati, e cio' che ognuno si porta dietro: legame al profilo, identita', risorsa
--   umana, indirizzi, contatti, ruolo, soggetto. E la riga emetti_preventivo di
--   dev.smoke, col motivo della fixture: dev.smoke e' SUPER_ADMIN e non ne ha bisogno.
--
-- COSA NON TOCCA: l'utente dev.smoke; i preventivi SMOKE_GUIDA (scelta di Tid); la riga
--   dell'indirizzario anagrafiche.indirizzi_dettaglio, che e' un elenco di indirizzi e
--   non appartiene a un soggetto; lo storico, che anzi registra queste cancellazioni.
--
-- SI FERMA, senza scrivere niente, se:
--   un utente pgtap_... non ha la forma della fixture; un soggetto o un ruolo e' di piu'
--   persone; una tabella fuori dall'elenco punta a una delle righe da togliere, qualunque
--   sia l'azione della chiave (anche CASCADE e SET NULL, che non darebbero errore).
--
-- ⚠️ LA PORTA: la risorsa umana non si cancella (guard di DELETE). Il file accende
--   zeroerp.maintenance_ruoli_delete solo per quella istruzione; il passaggio resta in
--   dbops.porte_manutenzione_passaggi. Vuole la sessione del proprietario.
--
-- ESEGUITO su dbdev il 2026-12-25: 140 utenti, 280 indirizzi, 1 eccezione. Il pager
--   spento e' stato aggiunto dopo.
-- ------------------------------------------------------------

-- Senza, psql apre il visualizzatore a meta' transazione e aspetta un tasto.
\pset pager off

\if :{?esegui}
\else
  \set esegui 0
\endif

BEGIN;
SET LOCAL lock_timeout = '5s';
SELECT set_config('una_tantum.esegui', :'esegui', true) AS esegui \gset _

CREATE TEMP TABLE ut_utenti ON COMMIT DROP AS
SELECT u.id AS auth_user_id, i.id AS identita_id, i.soggetto_ruolo_id, sr.soggetto_id,
       (u.first_name = 'pgTAP' AND u.last_name = 'Operatore override' AND u.last_login IS NULL
        AND i.id IS NOT NULL AND sr.id IS NOT NULL) AS di_fixture
  FROM django.auth_user u
  LEFT JOIN anagrafiche.identita_digitali i ON i.auth_user_id = u.id
  LEFT JOIN anagrafiche.soggetti_ruoli sr   ON sr.id = i.soggetto_ruolo_id
 WHERE u.username LIKE 'pgtap\_%';

-- ── I controlli, prima di toccare qualcosa ─────────────────────────────────
DO $$
DECLARE
    v_n      bigint;
    v_fk     record;
    v_fuori  text := '';
BEGIN
    IF current_setting('una_tantum.esegui') = '1'
       AND NOT EXISTS (SELECT 1 FROM public.databasechangelog
                        WHERE id = '20261224-83-update-fn-pgtap-porta-a-stato-concede-solo-se-manca') THEN
        RAISE EXCEPTION 'Il changeSet 20261224-83 non e'' applicato: lo smoke ricreerebbe gli utenti. Niente cancellato.';
    END IF;

    SELECT count(*) INTO v_n FROM ut_utenti WHERE NOT di_fixture;
    IF v_n > 0 THEN
        RAISE EXCEPTION '% utenti pgtap_ non hanno la forma della fixture: da guardare a mano. Niente cancellato.', v_n;
    END IF;

    -- Un utente, un'identita', un ruolo, un soggetto: e nessuno in comune.
    SELECT count(*) INTO v_n
      FROM (SELECT 1 FROM ut_utenti GROUP BY auth_user_id      HAVING count(*) > 1
            UNION ALL SELECT 1 FROM ut_utenti GROUP BY soggetto_ruolo_id HAVING count(*) > 1
            UNION ALL SELECT 1 FROM ut_utenti GROUP BY soggetto_id       HAVING count(*) > 1
            UNION ALL SELECT 1 FROM anagrafiche.identita_digitali i
                       WHERE i.soggetto_ruolo_id IN (SELECT soggetto_ruolo_id FROM ut_utenti)
                         AND i.id NOT IN (SELECT identita_id FROM ut_utenti)
            UNION ALL SELECT 1 FROM anagrafiche.soggetti_ruoli sr
                       WHERE sr.soggetto_id IN (SELECT soggetto_id FROM ut_utenti)
                         AND sr.id NOT IN (SELECT soggetto_ruolo_id FROM ut_utenti)) x;
    IF v_n > 0 THEN
        RAISE EXCEPTION '% legami in comune fra persone diverse: da guardare a mano. Niente cancellato.', v_n;
    END IF;

    -- Chi altro punta a queste righe: ogni chiave esterna del catalogo, tranne le
    -- tabelle che questo file svuota da se'.
    FOR v_fk IN
        SELECT c.conrelid::regclass AS tabella, a.attname AS colonna,
               CASE c.confrelid
                    WHEN 'django.auth_user'::regclass              THEN 'SELECT auth_user_id FROM ut_utenti'
                    WHEN 'anagrafiche.identita_digitali'::regclass THEN 'SELECT identita_id FROM ut_utenti'
                    WHEN 'anagrafiche.soggetti_ruoli'::regclass    THEN 'SELECT soggetto_ruolo_id FROM ut_utenti'
                    WHEN 'anagrafiche.soggetti'::regclass          THEN 'SELECT soggetto_id FROM ut_utenti'
                    ELSE 'SELECT ru.id FROM anagrafiche.risorse_umane ru JOIN ut_utenti t ON t.soggetto_ruolo_id = ru.soggetto_ruolo_id'
               END AS righe
          FROM pg_constraint c
          -- ogni colonna della chiave che punta all'id: anche nelle chiavi composte
          CROSS JOIN LATERAL unnest(c.conkey, c.confkey) AS k(da, a)
          JOIN pg_attribute a  ON a.attrelid = c.conrelid  AND a.attnum = k.da
          JOIN pg_attribute ra ON ra.attrelid = c.confrelid AND ra.attnum = k.a AND ra.attname = 'id'
         WHERE c.contype = 'f'
           AND c.conparentid = 0
           AND c.confrelid IN ('django.auth_user'::regclass, 'anagrafiche.identita_digitali'::regclass,
                               'anagrafiche.soggetti_ruoli'::regclass, 'anagrafiche.soggetti'::regclass,
                               'anagrafiche.risorse_umane'::regclass)
           AND c.conrelid NOT IN ('anagrafiche.identita_digitali'::regclass, 'anagrafiche.soggetti_ruoli'::regclass,
                                  'anagrafiche.risorse_umane'::regclass, 'anagrafiche.contatti'::regclass,
                                  'anagrafiche.indirizzi_soggetti'::regclass, 'config.profili_accesso_bindings'::regclass)
    LOOP
        EXECUTE format('SELECT count(*) FROM %s t WHERE t.%I IN (%s)', v_fk.tabella, v_fk.colonna, v_fk.righe)
           INTO v_n;
        IF v_n > 0 THEN
            v_fuori := v_fuori || format(' %s.%s=%s', v_fk.tabella, v_fk.colonna, v_n);
        END IF;
    END LOOP;
    IF v_fuori <> '' THEN
        RAISE EXCEPTION 'Altre tabelle puntano a questi utenti:%. Niente cancellato.', v_fuori;
    END IF;
END $$;

CREATE TEMP TABLE ut_riepilogo (n integer, che_cosa text, righe bigint) ON COMMIT DROP;

-- ── Le cancellazioni, dai figli alla radice ────────────────────────────────
WITH d AS (DELETE FROM config.profili_accesso_bindings
            WHERE identita_digitale_id IN (SELECT identita_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 1, 'legami al profilo', count(*) FROM d;

WITH d AS (DELETE FROM anagrafiche.identita_digitali
            WHERE id IN (SELECT identita_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 2, 'identita''', count(*) FROM d;

SELECT set_config('zeroerp.maintenance_ruoli_delete', 'on', true) AS porta \gset _
WITH d AS (DELETE FROM anagrafiche.risorse_umane
            WHERE soggetto_ruolo_id IN (SELECT soggetto_ruolo_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 3, 'risorse umane', count(*) FROM d;
SELECT set_config('zeroerp.maintenance_ruoli_delete', '', true) AS porta \gset _

WITH d AS (DELETE FROM anagrafiche.indirizzi_soggetti
            WHERE soggetto_id IN (SELECT soggetto_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 4, 'indirizzi', count(*) FROM d;

WITH d AS (DELETE FROM anagrafiche.contatti
            WHERE soggetto_id IN (SELECT soggetto_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 5, 'contatti', count(*) FROM d;

WITH d AS (DELETE FROM anagrafiche.soggetti_ruoli
            WHERE id IN (SELECT soggetto_ruolo_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 6, 'ruoli', count(*) FROM d;

WITH d AS (DELETE FROM anagrafiche.soggetti
            WHERE id IN (SELECT soggetto_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 7, 'soggetti', count(*) FROM d;

WITH d AS (DELETE FROM django.auth_user
            WHERE id IN (SELECT auth_user_id FROM ut_utenti) RETURNING 1)
INSERT INTO ut_riepilogo SELECT 8, 'utenti', count(*) FROM d;

WITH d AS (DELETE FROM config.user_override_azioni o
            USING django.auth_user u, config.azioni_processo a
            WHERE u.id = o.auth_user_id AND a.id = o.azione_id
              AND u.username = 'dev.smoke' AND a.permission_codename = 'emetti_preventivo'
              AND o.motivo = 'Fixture pgTAP' RETURNING 1)
INSERT INTO ut_riepilogo SELECT 9, 'eccezione emetti_preventivo di dev.smoke', count(*) FROM d;

-- I vincoli differiti qui, non al COMMIT: un rifiuto si vede anche in prova.
SET CONSTRAINTS ALL IMMEDIATE;

\echo 'Riepilogo:'
SELECT n, che_cosa, righe FROM ut_riepilogo ORDER BY n;

\echo 'Controllo: utenti pgtap_ rimasti (zero), e dev.smoke che puo'' ancora emettere un preventivo (t):'
SELECT (SELECT count(*) FROM django.auth_user WHERE username LIKE 'pgtap\_%') AS rimasti,
       (SELECT count(*) FROM django.auth_user WHERE username = 'dev.smoke' AND is_active) AS dev_smoke_attivo;
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true) AS r,
       set_config('app.current_user_id', (SELECT id::text FROM django.auth_user WHERE username = 'dev.smoke'), true) AS u \gset _
SELECT script.fn_check_azione_processo(current_setting('app.current_user_id')::integer, 'emetti_preventivo')
       AS dev_smoke_emette_preventivi;

\if :esegui
  COMMIT;
  \echo 'FATTO: cancellazioni confermate.'
\else
  ROLLBACK;
  \echo 'PROVA: tutto annullato. Per cancellare davvero: -v esegui=1'
\endif
