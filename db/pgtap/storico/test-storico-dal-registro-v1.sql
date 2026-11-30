-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test fa DDL — crea tre madri di prova in config, la shadow
--   di una a mano, monta un trigger col nome sbagliato, e lancia le due automazioni
--   dello storico, che fanno DDL su tutto lo schema config: e' il percorso di
--   ci_apply e del proprietario, non dell'applicazione. La postura dell'app sul
--   registro si legge con has_table_privilege, che non dipende dal ruolo connesso.
-- pgTAP test — la classe dello storico la dice il REGISTRO
--   config.storico_set_storicizza · script.trgfn_storico_generic ·
--   dbops.fn_run_automations_storico · dbops.fn_run_automations_storico_provision
--
-- Brief: brief-db-storico-scrivibile-dall-app (giro 2, blocco 2a: R-1, R-2 b, R-3;
--   D-S-2, D-S-3, D-S-4)
-- ChangeSet: 00_schema 20261128-60 · 20_code -61 · -62 · -63 · -64 ·
--            80_data -66 · -67 · -71 · 85_pgagent -68 · 90_end -69 · -72 ·
--            90_end/ci_apply/20260205-41 (v_tabelle_sola_lettura_app) ·
--            scripts/sql/provision_zeroerp.sql ·
--            blocco 2b (test 23): 20_code 20261129-08 … -11 · 90_end 20261129-14
--
-- ⭐ UN MARCATORE SOLO. Una madre e' storicizzata se e solo se ha una riga nel
--   registro: lo leggono il provisioning della shadow, il montaggio del trigger
--   (che smonta dalle madri fuori registro) e il trigger, che fuori registro tace.
--   Nessuna colonna della riga spegne lo storico: l'app non ha piu' un flag da
--   scrivere (D-S-4) e non c'e' piu' il reset «una tantum» (D-S-3).
--
-- ⭐ IL COMPORTAMENTO SI PROVA SU MADRI COSTRUITE, in config:
--   * zz_pgtap_reg_si   — registrata, SENZA colonna storicizza: il trigger non
--     la chiede (pronta per il blocco 2b, che toglie la colonna dalle madri);
--   * zz_pgtap_reg_flag — registrata, CON storicizza: un UPDATE che la spegne
--     lascia comunque la versione, e la successiva pure;
--   * zz_pgtap_reg_no   — non registrata: il provisioning non le da' la shadow;
--     gliela si crea a mano e le si monta il trigger con un nome qualunque (la
--     finestra fra l'uscita dal registro e il giro delle automazioni): il trigger
--     tace, e il giro dopo lo smonta per funzione.
--   La mappa dello scope le dichiara NESSUNO dentro la transazione. Il ROLLBACK
--   pulisce tutto, compresi i trigger che le automazioni tolgono alle madri N di
--   config (test 14).
--
-- ⚠️ I TEST 6 E 7 SONO PRESIDI SULLE MADRI VERE e dipendono dal giro delle
--   automazioni: su dev, fra il migrate e il primo giro, le madri uscite dal
--   registro hanno ancora il trigger (che tace). In CI ci_apply gira prima.
--
-- Elenco test (plan 22):
--   IL REGISTRO
--    1  : classe NOT NULL
--    2  : classe ammette solo C ed E (23514)
--    3  : insert_manuale non c'e' piu'
--    4  : zeroerp_app legge il registro
--    5  : ⛔ zeroerp_app non ha INSERT, UPDATE ne' DELETE sul registro
--    6  : presidio: ogni madre registrata ha la shadow e il trigger
--    7  : presidio: nessuna madre col trigger e' fuori dal registro
--    8  : le madri senza storico del §6 non sono registrate (campione per specie)
--   I RITIRI
--    9  : le quattro routine della sync e dell'apply non esistono piu'
--   10  : i due processi sono ritirati: spenti, con la data, senza job ne' CI
--   LA CONVERGENZA — madri costruite
--   11  : il provisioning da' la shadow alla registrata
--   12  : …e non alla non registrata
--   13  : il montaggio mette il trigger sulla registrata
--   14  : ⭐ e lo toglie alle madri di config fuori registro (config.comuni)
--   15  : la loro shadow resta: lo storico sopravvive alla fonte
--   16  : ⭐ il trigger montato su una non registrata tace: nessuna versione
--   17  : ⭐ il giro dopo lo smonta, per funzione e non per nome
--   18  : …e lo scrive nell'audit (DROP_TRIGGER_UD)
--   IL COMPORTAMENTO
--   19  : registrata senza colonna: il primo UPDATE scrive la versione iniziale e la nuova
--   20  : il secondo UPDATE scrive ancora: memoria continua, nessun reset
--   21  : ⭐ storicizza = false non spegne niente: la versione c'e' (D-S-4)
--   22  : ⭐ e la modifica dopo scrive ancora (D-S-3: niente «una tantum»)
--   23  : ⭐ PRESIDIO del blocco 2b (20261129-08 … -14): nessuna tabella ne' vista
--         ha la colonna storicizza, tranne la madre costruita qui apposta (R-2 b)
--
-- ⚠️ Dal blocco 2b (2026-11-30: 20261129-12, -13, -14) le madri vere non hanno
--   piu' la colonna, STORICIZZA_COL e' uscito dal vocabolario degli override e il
--   marcatore di dbops.vw_marcatori_automazione_senza_esecutore legge il registro.
--   zz_pgtap_reg_flag tiene apposta una colonna con quel nome: prova che il
--   trigger non la guarda.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(23);

-- Canale dblink spento: audit e versioni di prova muoiono col ROLLBACK.
SET LOCAL myapp.log_with_dblink = 'off';

-- ============================================================
-- 1-8. Il registro
-- ============================================================
SELECT ok((SELECT a.attnotnull FROM pg_attribute a
            WHERE a.attrelid = 'config.storico_set_storicizza'::regclass AND a.attname = 'classe'),
          '1. classe e'' obbligatoria: ogni riga del registro dice come si storicizza la madre');

SELECT throws_ok(
    $$ INSERT INTO config.storico_set_storicizza (table_name, classe) VALUES ('config.zz_pgtap_classe', 'X') $$,
    '23514', NULL,
    '2. classe ammette solo C (continuo) ed E (dall''emissione)');

SELECT hasnt_column('config', 'storico_set_storicizza', 'insert_manuale',
                    '3. insert_manuale non c''e'' piu'': ogni riga e'' una decisione scritta nel CSV');

SELECT ok(has_table_privilege('zeroerp_app', 'config.storico_set_storicizza', 'SELECT'),
          '4. zeroerp_app legge il registro');

-- has_table_privilege con piu' privilegi risponde vero se ce n'e' UNO.
SELECT is(has_table_privilege('zeroerp_app', 'config.storico_set_storicizza', 'INSERT, UPDATE, DELETE'), false,
          '5. zeroerp_app non scrive il registro: togliendo una riga spegnerebbe lo storico di una tabella (D-S-4)');

SELECT is((SELECT count(*) FROM config.storico_set_storicizza s
            WHERE pg_catalog.to_regclass(format('storico.%I', split_part(s.table_name, '.', 2))) IS NULL
               OR NOT EXISTS (SELECT 1 FROM pg_trigger t
                               WHERE t.tgrelid = pg_catalog.to_regclass(s.table_name)
                                 AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
                                 AND NOT t.tgisinternal)),
          0::bigint,
          '6. presidio: ogni madre registrata ha la shadow e il trigger (dopo il giro delle automazioni)');

SELECT is((SELECT count(*) FROM pg_trigger t
             JOIN pg_class c ON c.oid = t.tgrelid
             JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure AND NOT t.tgisinternal
              AND NOT EXISTS (SELECT 1 FROM config.storico_set_storicizza s
                               WHERE s.table_name = n.nspname || '.' || c.relname)),
          0::bigint,
          '7. presidio: nessuna madre col trigger e'' fuori dal registro (dopo il giro delle automazioni)');

-- Un campione per specie di N (§6 del brief): calcolata, registro append-only,
-- catalogo solo di seed, lavoro del lotto. Non e' l'elenco: e' la decisione che
-- un CSV riscritto per sbaglio rimetterebbe in discussione.
SELECT is((SELECT count(*) FROM config.storico_set_storicizza
            WHERE table_name IN ('vendite.fatture_righe', 'magazzino.movimenti',
                                 'config.comuni', 'vendite.fatturazione_lotti_fatture')),
          0::bigint,
          '8. le madri senza storico non sono registrate: calcolate, registri, cataloghi di seed, lavoro del lotto');

-- ============================================================
-- 9-10. I ritiri
-- ============================================================
SELECT is((SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'maintenance'
              AND p.proname IN ('proc_sync_storico_set_storicizza', 'proc_sync_storico_set_storicizza_job',
                                'fn_apply_storicizza_defaults', 'proc_apply_storicizza_defaults_job')),
          0::bigint,
          '9. ritirate la sync del registro e l''apply del DEFAULT: il registro e'' un seed dichiarato');

SELECT is((SELECT count(*) FROM dbops.processi p
            WHERE p.codice IN ('sync_storico_set_storicizza', 'apply_storicizza_weekly')
              AND NOT p.attivo AND p.obsoleto_dal IS NOT NULL
              AND p.jobname_pgagent IS NULL AND p.ci_procedura IS NULL),
          2::bigint,
          '10. i due processi sono ritirati: spenti, con la data, senza job ne'' convergenza CI');

-- ============================================================
-- Fixture — tre madri di prova in config
-- ============================================================
CREATE TABLE config.zz_pgtap_reg_si   (id bigint PRIMARY KEY, nota text);
CREATE TABLE config.zz_pgtap_reg_flag (id bigint PRIMARY KEY, nota text, storicizza boolean NOT NULL DEFAULT true);
CREATE TABLE config.zz_pgtap_reg_no   (id bigint PRIMARY KEY, nota text);

INSERT INTO dbops.storico_scope_policy (id, schema_tabella, nome_tabella, modo, ragione) VALUES
    (900201, 'config', 'zz_pgtap_reg_si',   'NESSUNO', 'Madre di prova del pgTAP del registro dello storico.'),
    (900202, 'config', 'zz_pgtap_reg_flag', 'NESSUNO', 'Madre di prova del pgTAP del registro dello storico.'),
    (900203, 'config', 'zz_pgtap_reg_no',   'NESSUNO', 'Madre di prova del pgTAP del registro dello storico.');

INSERT INTO config.storico_set_storicizza (table_name, classe) VALUES
    ('config.zz_pgtap_reg_si', 'C'), ('config.zz_pgtap_reg_flag', 'C');

INSERT INTO config.zz_pgtap_reg_si   (id, nota) VALUES (1, 'prima');
INSERT INTO config.zz_pgtap_reg_flag (id, nota) VALUES (1, 'prima');
INSERT INTO config.zz_pgtap_reg_no   (id, nota) VALUES (1, 'prima');

-- ============================================================
-- 11-18. La convergenza
-- ============================================================
SELECT dbops.fn_run_automations_storico_provision('SCHEDULED', ARRAY['config'], false);

SELECT ok(pg_catalog.to_regclass('storico.zz_pgtap_reg_si') IS NOT NULL,
          '11. il provisioning da'' la shadow alla madre registrata');

SELECT ok(pg_catalog.to_regclass('storico.zz_pgtap_reg_no') IS NULL,
          '12. …e non alla madre fuori registro, anche se ha la forma giusta');

SELECT dbops.fn_run_automations_storico('SCHEDULED', ARRAY['config'], false);

SELECT ok(EXISTS (SELECT 1 FROM pg_trigger t
                   WHERE t.tgrelid = 'config.zz_pgtap_reg_si'::regclass
                     AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure),
          '13. il montaggio mette il trigger sulla madre registrata');

SELECT ok(NOT EXISTS (SELECT 1 FROM pg_trigger t
                       WHERE t.tgrelid = 'config.comuni'::regclass
                         AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure),
          '14. e lo toglie alle madri di config fuori registro: config.comuni, catalogo di seed');

SELECT ok(pg_catalog.to_regclass('storico.comuni') IS NOT NULL,
          '15. la shadow di config.comuni resta, con le sue versioni: lo storico sopravvive alla fonte');

-- La finestra: la madre e' fuori dal registro ma ha ancora il trigger, qui con
-- un nome che non e' quello del template (un montaggio storico).
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_reg_no', 'zz_pgtap_reg_no_id', false, false);
CREATE TRIGGER trg_zz_pgtap_reg_no_storico_nome_storico BEFORE UPDATE OR DELETE ON config.zz_pgtap_reg_no
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_reg_no_id');

UPDATE config.zz_pgtap_reg_no SET nota = 'dopo' WHERE id = 1;

SELECT is((SELECT count(*) FROM storico.zz_pgtap_reg_no), 0::bigint,
          '16. il trigger montato su una madre fuori registro tace: nessuna versione');

SELECT dbops.fn_run_automations_storico('SCHEDULED', ARRAY['config'], false);

SELECT ok(NOT EXISTS (SELECT 1 FROM pg_trigger t
                       WHERE t.tgrelid = 'config.zz_pgtap_reg_no'::regclass
                         AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure),
          '17. il giro dopo lo smonta, riconoscendolo dalla funzione e non dal nome');

SELECT ok(EXISTS (SELECT 1 FROM dbops.audit_log a
                   WHERE a.function_name = 'dbops.fn_run_automations_storico'
                     AND a.status = 'OK'
                     AND a.params ->> 'action' = 'DROP_TRIGGER_UD'
                     AND a.params ->> 'table'  = 'config.zz_pgtap_reg_no'
                     AND a.params ->> 'trigger' = 'trg_zz_pgtap_reg_no_storico_nome_storico'),
          '18. lo smontaggio e'' nell''audit: OK, azione DROP_TRIGGER_UD, tabella e trigger nominati');

-- ============================================================
-- 19-22. Il comportamento
-- ============================================================
UPDATE config.zz_pgtap_reg_si SET nota = 'seconda' WHERE id = 1;

SELECT is((SELECT count(*) FROM storico.zz_pgtap_reg_si WHERE zz_pgtap_reg_si_id = 1), 2::bigint,
          '19. registrata senza colonna storicizza: il primo UPDATE scrive lo stato di prima e quello nuovo');

UPDATE config.zz_pgtap_reg_si SET nota = 'terza' WHERE id = 1;

SELECT is((SELECT count(*) FROM storico.zz_pgtap_reg_si WHERE zz_pgtap_reg_si_id = 1), 3::bigint,
          '20. il secondo UPDATE scrive ancora: memoria continua, nessun reset');

-- La shadow della madre col flag la crea e la arma il giro, come per le altre.
UPDATE config.zz_pgtap_reg_flag SET nota = 'seconda', storicizza = false WHERE id = 1;

SELECT is((SELECT count(*) FROM storico.zz_pgtap_reg_flag WHERE zz_pgtap_reg_flag_id = 1), 2::bigint,
          '21. storicizza = false non spegne lo storico: la versione c''e'' (D-S-4)');

UPDATE config.zz_pgtap_reg_flag SET nota = 'terza' WHERE id = 1;

SELECT is((SELECT count(*) FROM storico.zz_pgtap_reg_flag WHERE zz_pgtap_reg_flag_id = 1), 3::bigint,
          '22. e la modifica dopo scrive ancora: niente storicizzazione «una tantum» (D-S-3)');

-- ============================================================
-- 23. La colonna e' uscita (blocco 2b)
-- ============================================================
SELECT is_empty(
    $q$SELECT c.oid::regclass::text
         FROM pg_catalog.pg_attribute a
         JOIN pg_catalog.pg_class c     ON c.oid = a.attrelid
         JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
        WHERE a.attname = 'storicizza' AND a.attnum > 0 AND NOT a.attisdropped
          AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
          AND n.nspname NOT IN ('pg_catalog', 'information_schema')
          AND c.oid <> 'config.zz_pgtap_reg_flag'::regclass$q$,
    '23. nessuna tabella ne'' vista ha la colonna storicizza: la classe la dice solo il registro (R-2 b)');

SELECT * FROM finish();
ROLLBACK;
