-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test fa DDL (madri in config con le loro gemelle in
--   storico, trigger montati a mano) e lancia l'automazione dello storico, che
--   smonta e monta trigger: e' il percorso delle migrazioni e di ci_apply, non
--   dell'applicazione.
--
-- Test: lo storico scrive DOPO la scrittura della riga (AFTER UPDATE OR DELETE)
--   script.trgfn_storico_generic · dbops.fn_run_automations_storico
--   ChangeSet: 20261130-01 · -02
--   Brief: brief-db-storico-continuo-versioni-e-tabelle (giro C, F-1 b, §9).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - una versione e' la riga com'e' salvata: le colonne generate ci sono, e
--     nessun BEFORE la cambia dopo che e' stata fotografata;
--   - il trigger dello storico e' uno per madre, AFTER UPDATE OR DELETE, per riga:
--     l'automazione lo monta cosi', e rimonta ogni altra forma senza perdere lo
--     stato di accensione;
--   - un trigger AFTER che riscrivesse la propria tabella farebbe scrivere allo
--     storico una versione intermedia come aperta (§9.2): non ce n'e', e la
--     regola e' scritta in linee-guida-trigger;
--   - una cancellazione a cascata storicizza la figlia con lo scope del padre
--     anche quando la cancellazione e' la prima scrittura del padre: le azioni
--     delle FK accodano i trigger AFTER della figlia dopo quello del padre.
--
-- Elenco test (plan 15):
--   CATALOGO — le madri vere
--    1  il presidio non gira a vuoto: il trigger dello storico e' montato
--    2  ogni montaggio di script.trgfn_storico_generic e' AFTER UPDATE OR DELETE, per riga
--    3  [forma] nessun trigger AFTER di una madre storicizzata riscrive la propria tabella
--   COMPORTAMENTO — madri costruite in config
--    4  l'automazione rimonta AFTER un trigger dello storico trovato BEFORE: uno solo, AFTER
--    5  ... e lo scrive nell'audit (REMOUNT_TRIGGER_UD)
--    6  la versione di una modifica ha la colonna generata piena, col valore salvato
--    7  ... e la versione iniziale, lo stato di prima, ha la sua
--    8  un salvataggio identico non aggiunge versioni (la generata e' nel confronto, e uguale)
--    9  la cancellazione lascia la versione 3 con la colonna generata piena
--   10  un trigger sospeso, rimontato, resta sospeso
--   11  un montaggio AFTER gia' giusto, con un BEFORE accanto: resta il solo AFTER
--   12  cascata con un padre mai modificato: la figlia ha le versioni 1 e 3 con lo scope del padre
--   13  ... e il padre le sue, con lo stesso scope
--   14  un rimontaggio il cui CREATE trova il nome del template preso da un altro
--       trigger si annulla tutto: la madre tiene il suo BEFORE, non resta senza storico
--   15  ... e il salto e' nell'audit (WARN, SKIP_EXISTS)
--
-- ⚠️ IL 2 E' ROSSO SU UN DATABASE DI SVILUPPO fra il migrate di 20261130-02 e il giro
--   delle automazioni (db-ci-apply, o il job notturno): i trigger sono ancora BEFORE,
--   e la funzione li regge come prima. In CI nascono AFTER nella passata ci_apply.
-- ⚠️ IL 3 E' UN PRESIDIO SULLA FORMA: legge il corpo della funzione del trigger
--   (UPDATE sulla tabella col suo nome, o su TG_TABLE_NAME), e non segue le funzioni
--   che chiama. Non vede nemmeno il giro lungo (un AFTER che aggiorna un'altra
--   tabella, il cui AFTER riscrive la prima). Il censimento del 2026-12-01 (§9.2 del
--   brief) li ha guardati sul corpo vivo: nessuno.
-- ⚠️ L'automazione scorre tutto lo schema config: sulle altre madri registrate
--   rimonta AFTER quelle ancora BEFORE. Il ROLLBACK rimette tutto.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(15);

-- ============================================================
-- CATALOGO — le madri vere
-- ============================================================

-- La forma come la scrive pg_trigger.tgtype: per riga (1), DELETE (8),
-- UPDATE (16), senza il bit BEFORE (2).
CREATE TEMP TABLE _storico AS
SELECT t.tgrelid, t.tgname, t.tgtype
  FROM pg_catalog.pg_trigger t
 WHERE t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
   AND NOT t.tgisinternal;

-- 1) Il presidio non gira a vuoto
SELECT ok(
    (SELECT count(*) FROM _storico) > 0,
    '1) il trigger dello storico e'' montato: il presidio ha madri da guardare'
);

-- 2) La forma, su ogni montaggio
SELECT is(
    (SELECT string_agg(s.tgrelid::regclass::text || ': ' || s.tgname, ', ' ORDER BY 1)
       FROM _storico s
      WHERE s.tgtype <> 25),
    NULL,
    '2) ogni trigger dello storico e'' AFTER UPDATE OR DELETE, per riga (dev: dopo il giro delle automazioni)'
);

-- 3) Nessun AFTER di una madre storicizzata riscrive la propria tabella (§9.2):
--    l'UPDATE col nome della tabella (qualificato o no) o su TG_TABLE_NAME.
SELECT is(
    (SELECT string_agg(DISTINCT t.tgrelid::regclass::text || ': ' || t.tgname, ', ')
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
       JOIN pg_catalog.pg_proc p ON p.oid = t.tgfoid
      WHERE NOT t.tgisinternal
        AND t.tgrelid IN (SELECT s.tgrelid FROM _storico s)
        AND (t.tgtype::int & 1) <> 0          -- per riga
        AND (t.tgtype::int & 2) = 0           -- AFTER
        AND (t.tgtype::int & 64) = 0          -- non INSTEAD OF
        AND t.tgfoid <> 'script.trgfn_storico_generic()'::regprocedure
        -- il nome della tabella, non quello di uno schema omonimo (pratiche.flussi)
        AND (p.prosrc ~* ('update\s+(only\s+)?([a-z_0-9]+\.)?' || c.relname || '(?![a-z_0-9.])')
             OR p.prosrc ~* 'update\s+%I\.%I[^;]*tg_table_name'
             OR p.prosrc ~* 'update[^;]*tg_relid')),
    NULL,
    '3) [forma] nessun trigger AFTER di una madre storicizzata riscrive la propria tabella'
);

-- ============================================================
-- COMPORTAMENTO — madri costruite
-- ============================================================

-- A: una colonna GENERATA (il caso del civico, indirizzo_normalizzato).
CREATE TABLE config.zz_pgtap_sto_after (
    id        bigint PRIMARY KEY,
    nome      text NOT NULL,
    nome_norm text GENERATED ALWAYS AS (upper(nome)) STORED
);
-- B: un trigger dello storico sospeso. C: uno giusto e uno BEFORE accanto.
CREATE TABLE config.zz_pgtap_sto_sospeso (id bigint PRIMARY KEY, nota text);
CREATE TABLE config.zz_pgtap_sto_doppio  (id bigint PRIMARY KEY, nota text);
-- D: lo storico BEFORE con un altro nome, e il nome del template preso da un
--    trigger su un'altra funzione: il rimontaggio non puo' creare il nuovo.
CREATE TABLE config.zz_pgtap_sto_bloccato (id bigint PRIMARY KEY, nota text);
-- P e F: padre e figlia a cascata, lo scope della figlia dal padre.
CREATE TABLE config.zz_pgtap_sto_padre (
    id                   bigint PRIMARY KEY,
    emittente_fiscale_id bigint NOT NULL,
    nota                 text);
CREATE TABLE config.zz_pgtap_sto_figlia (
    id                    bigint PRIMARY KEY,
    zz_pgtap_sto_padre_id bigint NOT NULL REFERENCES config.zz_pgtap_sto_padre (id) ON DELETE CASCADE,
    qta                   integer);

INSERT INTO config.storico_set_storicizza (table_name, classe) VALUES
    ('config.zz_pgtap_sto_after', 'C'), ('config.zz_pgtap_sto_sospeso', 'C'),
    ('config.zz_pgtap_sto_doppio', 'C'), ('config.zz_pgtap_sto_padre', 'C'),
    ('config.zz_pgtap_sto_figlia', 'C'), ('config.zz_pgtap_sto_bloccato', 'C');

INSERT INTO dbops.storico_scope_policy (id, schema_tabella, nome_tabella, modo, colonna, padre_schema, padre_tabella, ragione) VALUES
    (900301, 'config', 'zz_pgtap_sto_after',   'NESSUNO', NULL, NULL, NULL,
             'Madre di prova del pgTAP dello storico AFTER: nessun asse emittente.'),
    (900302, 'config', 'zz_pgtap_sto_sospeso', 'NESSUNO', NULL, NULL, NULL,
             'Madre di prova del pgTAP dello storico AFTER: nessun asse emittente.'),
    (900303, 'config', 'zz_pgtap_sto_doppio',  'NESSUNO', NULL, NULL, NULL,
             'Madre di prova del pgTAP dello storico AFTER: nessun asse emittente.'),
    (900304, 'config', 'zz_pgtap_sto_padre',   'EF', 'emittente_fiscale_id', NULL, NULL, NULL),
    (900305, 'config', 'zz_pgtap_sto_figlia',  'PADRE', 'zz_pgtap_sto_padre_id', 'config', 'zz_pgtap_sto_padre', NULL),
    (900306, 'config', 'zz_pgtap_sto_bloccato', 'NESSUNO', NULL, NULL, NULL,
             'Madre di prova del pgTAP dello storico AFTER: nessun asse emittente.');

SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_after',   'zz_pgtap_sto_after_id',   false, false);
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_sospeso', 'zz_pgtap_sto_sospeso_id', false, false);
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_doppio',  'zz_pgtap_sto_doppio_id',  false, false);
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_padre',   'zz_pgtap_sto_padre_id',   false, false);
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_figlia',  'zz_pgtap_sto_figlia_id',  false, false);
SELECT dbops.fn_ensure_storico_table('config', 'zz_pgtap_sto_bloccato', 'zz_pgtap_sto_bloccato_id', false, false);

-- La funzione dell'altro trigger di D: non e' quella dello storico.
CREATE FUNCTION dbops.pgtap_trgfn_sto_bloccato()
RETURNS trigger
LANGUAGE plpgsql
AS $f$
BEGIN
    RETURN NEW;
END
$f$;

-- I montaggi di prima del giro C, a mano: A col nome del template (lo stesso che
-- l'automazione dara' al nuovo), B sospeso, C giusto con un BEFORE accanto, D lo
-- storico BEFORE con un altro nome e il nome del template preso.
DO $fx$
DECLARE
    v_tmpl text;
BEGIN
    SELECT r.name_template
      INTO v_tmpl
      FROM dbops.automation_rules_tbl r
     WHERE r.enabled AND upper(btrim(r.rule_type)) = 'STORICO'
     ORDER BY r.priority, r.id
     LIMIT 1;
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE OR DELETE ON config.zz_pgtap_sto_after '
                   'FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic(%L)',
                   dbops.fn_name_from_template(v_tmpl, 'config', 'zz_pgtap_sto_after',
                                               NULL, NULL, NULL, 'upd_dlt'),
                   'zz_pgtap_sto_after_id');
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE OR DELETE ON config.zz_pgtap_sto_bloccato '
                   'FOR EACH ROW EXECUTE FUNCTION dbops.pgtap_trgfn_sto_bloccato()',
                   dbops.fn_name_from_template(v_tmpl, 'config', 'zz_pgtap_sto_bloccato',
                                               NULL, NULL, NULL, 'upd_dlt'));
END
$fx$;

CREATE TRIGGER zz_pgtap_bloccato_prima BEFORE UPDATE OR DELETE ON config.zz_pgtap_sto_bloccato
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_sto_bloccato_id');

CREATE TRIGGER zz_pgtap_sospeso_prima BEFORE UPDATE OR DELETE ON config.zz_pgtap_sto_sospeso
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_sto_sospeso_id');
ALTER TABLE config.zz_pgtap_sto_sospeso DISABLE TRIGGER zz_pgtap_sospeso_prima;

CREATE TRIGGER zz_pgtap_doppio_giusto AFTER UPDATE OR DELETE ON config.zz_pgtap_sto_doppio
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_sto_doppio_id');
CREATE TRIGGER zz_pgtap_doppio_prima BEFORE UPDATE OR DELETE ON config.zz_pgtap_sto_doppio
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_storico_generic('zz_pgtap_sto_doppio_id');

-- Il giro dell'automazione: monta P e F, rimonta A e B, ripulisce C, salta D.
SELECT dbops.fn_run_automations_storico('SCHEDULED', ARRAY['config'], false);

-- 4) A: un trigger dello storico solo, AFTER
SELECT is(
    (SELECT string_agg(t.tgtype::text, ',')
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'config.zz_pgtap_sto_after'::regclass
        AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
        AND NOT t.tgisinternal),
    '25',
    '4) il trigger dello storico trovato BEFORE e'' rimontato: uno solo, AFTER UPDATE OR DELETE per riga'
);

-- 5) ... e l'audit lo dice
SELECT ok(
    EXISTS (
        SELECT 1
          FROM dbops.audit_log a
         WHERE a.function_name       = 'dbops.fn_run_automations_storico'
           AND a.status              = 'OK'
           AND a.params ->> 'action' = 'REMOUNT_TRIGGER_UD'
           AND a.params ->> 'table'  = 'config.zz_pgtap_sto_after'),
    '5) il rimontaggio e'' nell''audit: OK, azione REMOUNT_TRIGGER_UD, la tabella nominata'
);

-- La riga di A: nasce, cambia, si salva identica, si cancella.
INSERT INTO config.zz_pgtap_sto_after (id, nome) VALUES (1, 'prima');
UPDATE config.zz_pgtap_sto_after SET nome = 'dopo' WHERE id = 1;

-- 6) La versione della modifica ha la generata piena
SELECT is(
    (SELECT s.snapshot ->> 'nome_norm'
       FROM storico.zz_pgtap_sto_after s
      WHERE s.zz_pgtap_sto_after_id = 1 AND s.tipo_operazione = 2),
    'DOPO',
    '6) la versione di una modifica porta la colonna generata col valore salvato'
);

-- 7) ... e la versione iniziale la sua
SELECT is(
    (SELECT s.snapshot ->> 'nome_norm'
       FROM storico.zz_pgtap_sto_after s
      WHERE s.zz_pgtap_sto_after_id = 1 AND s.tipo_operazione = 1),
    'PRIMA',
    '7) la versione iniziale, lo stato di prima, porta la sua colonna generata'
);

-- 8) Il salvataggio identico
UPDATE config.zz_pgtap_sto_after SET nome = nome WHERE id = 1;
SELECT is(
    (SELECT string_agg(s.tipo_operazione::text, ',' ORDER BY s.id)
       FROM storico.zz_pgtap_sto_after s WHERE s.zz_pgtap_sto_after_id = 1),
    '1,2',
    '8) un salvataggio identico non aggiunge versioni: la generata e'' nel confronto, e uguale'
);

-- 9) La cancellazione
DELETE FROM config.zz_pgtap_sto_after WHERE id = 1;
SELECT is(
    (SELECT s.snapshot ->> 'nome_norm'
       FROM storico.zz_pgtap_sto_after s
      WHERE s.zz_pgtap_sto_after_id = 1 AND s.tipo_operazione = 3),
    'DOPO',
    '9) la cancellazione lascia la versione 3, con la colonna generata piena'
);

-- 10) B: rimontato AFTER, sospeso com'era
SELECT is(
    (SELECT string_agg(t.tgtype::text || ':' || t.tgenabled::text, ',')
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'config.zz_pgtap_sto_sospeso'::regclass
        AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
        AND NOT t.tgisinternal),
    '25:D',
    '10) un trigger dello storico sospeso, rimontato AFTER, resta sospeso'
);

-- 11) C: resta il solo montaggio giusto
SELECT is(
    (SELECT string_agg(t.tgname || ':' || t.tgtype, ',')
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'config.zz_pgtap_sto_doppio'::regclass
        AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
        AND NOT t.tgisinternal),
    'zz_pgtap_doppio_giusto:25',
    '11) un montaggio AFTER gia'' giusto, con un BEFORE accanto: il BEFORE si smonta, l''AFTER resta'
);

-- 12-13) La cascata: il padre non ha mai avuto una modifica, quindi non ha
--   archivio prima della cancellazione. Lo scope della figlia viene da li'.
INSERT INTO config.zz_pgtap_sto_padre (id, emittente_fiscale_id, nota) VALUES (1, 4242, 'p');
INSERT INTO config.zz_pgtap_sto_figlia (id, zz_pgtap_sto_padre_id, qta) VALUES (10, 1, 1);

DELETE FROM config.zz_pgtap_sto_padre WHERE id = 1;

SELECT is(
    (SELECT string_agg(s.tipo_operazione || ':' || coalesce(s.scope_emittente_fiscale_id::text, 'NULL'), ',' ORDER BY s.id)
       FROM storico.zz_pgtap_sto_figlia s WHERE s.zz_pgtap_sto_figlia_id = 10),
    '1:4242,3:4242',
    '12) cascata da un padre mai modificato: la figlia ha le versioni 1 e 3 con lo scope del padre'
);

SELECT is(
    (SELECT string_agg(s.tipo_operazione || ':' || coalesce(s.scope_emittente_fiscale_id::text, 'NULL'), ',' ORDER BY s.id)
       FROM storico.zz_pgtap_sto_padre s WHERE s.zz_pgtap_sto_padre_id = 1),
    '1:4242,3:4242',
    '13) ... e il padre le sue, con lo stesso scope'
);

-- 14-15) D: il CREATE trova il nome preso (duplicate_object), e il blocco si
--   annulla con lo smontaggio del BEFORE, che e' nello stesso blocco.
SELECT is(
    (SELECT string_agg(t.tgname || ':' || t.tgtype, ',')
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'config.zz_pgtap_sto_bloccato'::regclass
        AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
        AND NOT t.tgisinternal),
    'zz_pgtap_bloccato_prima:27',
    '14) rimontaggio con il nome del template preso: si annulla, la madre tiene il suo BEFORE'
);

SELECT ok(
    EXISTS (
        SELECT 1
          FROM dbops.audit_log a
         WHERE a.function_name       = 'dbops.fn_run_automations_storico'
           AND a.status              = 'WARN'
           AND a.params ->> 'action' = 'SKIP_EXISTS'
           AND a.params ->> 'table'  = 'config.zz_pgtap_sto_bloccato'),
    '15) ... e il salto e'' nell''audit: WARN, azione SKIP_EXISTS, la tabella nominata'
);

SELECT * FROM finish();
ROLLBACK;
