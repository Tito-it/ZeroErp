{% include-markdown "it/dbzero/dbops/manual/fn_run_automations_storico.md" %}
# ⚙️ Funzione `fn_run_automations_storico`

```sql
CREATE FUNCTION fn_run_automations_storico(p_exec_mode text, p_schemas text[], p_dry_run boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_run_automations_storico(p_exec_mode text, p_schemas text[], p_dry_run boolean)
 RETURNS void
 LANGUAGE plpgsql
AS $function$

DECLARE
  -- ⭐ Rev 2026-10-16: il contesto dell'errore, costruito una volta e usato
  --   dalle due chiamate del gestore (registro e involucro).
  v_ctx_errore dbops.error_log.context%TYPE;
  v_schemas dbops.automation_scope.schema_name%TYPE[];
  rtab record;
  rrule record;
  -- la tabella del giro come OID: nessuna colonna la porta
  rel  regclass;
  -- esiti calcolati qui: nessuna colonna ne e' il riflesso
  has_sto boolean;
  v_registrata boolean;
  -- i montaggi del trigger sulla tabella, per nome: si smontano per funzione
  v_trg pg_catalog.pg_trigger.tgname%TYPE;
  fk_col   dbops.automation_overrides_cols.col_name%TYPE;
  tmpl     dbops.automation_rules_tbl.name_template%TYPE;
  trg_name pg_catalog.pg_trigger.tgname%TYPE;
  -- rev 2026-11-30 (giro C, F-1 b): la forma del trigger dello storico, come
  --   pg_trigger.tgtype la scrive: per riga (1), DELETE (8), UPDATE (16), e
  --   senza il bit BEFORE (2), cioe' AFTER. Una sola sede: il montaggio sotto
  --   la scrive in SQL, il confronto la legge da qui.
  c_forma_after CONSTANT pg_catalog.pg_trigger.tgtype%TYPE := 25;
  -- esito calcolato qui: «la madre ha un montaggio nella forma giusta»,
  --   nessuna colonna ne e' il riflesso
  v_ha_giusto boolean;
  -- i montaggi in un'altra forma: i nomi da smontare, e lo stato di
  --   accensione da riportare sul nuovo
  v_altri pg_catalog.pg_trigger.tgname%TYPE[];
  v_stato pg_catalog.pg_trigger.tgenabled%TYPE;
BEGIN

      /*
        Scopo
        -----
        Esegue l'automazione di provisioning dei trigger di storico sulle tabelle "in scope",
        applicando le regole abilitate in dbops.automation_rules_tbl di tipo 'STORICO'.

        La funzione:
        1) risolve lo scope degli schemi (dbops.fn_resolve_scope),
        2) scorre tutte le tabelle (relkind='r') degli schemi target (escluso 'storico'),
          filtrate da dbops.fn_table_in_scope(schema, table),
        3) per ogni tabella applica le regole STORICO compatibili con:
          - enabled = true
          - exec_mode = 'AUTO' oppure exec_mode = p_exec_mode
          - match su schema (dbops.fn_schema_match)
          - match su tabella: '*all' oppure il nome esatto (r.target_table = tabella)
        4) se la tabella e' registrata in config.storico_set_storicizza ed esiste la
          tabella storico corrispondente (storico.<table_name>), assicura la presenza
          del trigger AFTER UPDATE OR DELETE, per riga, sulla tabella base usando:
          - nome trigger derivato da template (rrule.name_template, obbligatorio per STORICO)
          - funzione trigger generica script.trgfn_storico_generic(fk_col)
        5) se la tabella NON e' registrata, smonta ogni trigger che chiama
          script.trgfn_storico_generic, qualunque nome abbia (rev 2026-11-30).

        Il registro decide (rev 2026-11-30)
        -----------------------------------
        La classe di una madre la dice config.storico_set_storicizza, l'unico
        marcatore: lo leggono anche il provisioning della shadow e il trigger
        (brief-db-storico-scrivibile-dall-app, R-1). Prima il trigger si montava
        dove la gemella esisteva: una madre uscita dallo storico, che tiene la
        sua gemella («lo storico sopravvive alla fonte»), se lo vedeva rimontare
        a ogni giro. La convergenza va nei due sensi, come quella dei lucchetti:
        monta sulle registrate, smonta dalle altre. La gemella resta.
        ⚠️ Smonta solo dentro l'ambito delle automazioni (fn_table_in_scope) e
        dove una regola STORICO vale: un trigger montato a mano fuori ambito
        non e' suo.

        Esistenza del trigger
        ---------------------
        Il trigger si riconosce dalla FUNZIONE (script.trgfn_storico_generic),
        qualunque nome abbia: il nome serve solo a crearlo.

        La forma: AFTER UPDATE OR DELETE, per riga (rev 2026-11-30)
        ------------------------------------------------------------
        Lo storico e' AFTER (brief-db-storico-continuo-versioni-e-tabelle, giro C,
        F-1 b): la versione e' la riga salvata, colonne generate comprese, finita da
        tutti i BEFORE. Un montaggio della funzione in un'altra forma (il BEFORE di
        prima del giro C, uno a mano) si smonta e si rimonta AFTER, nello stesso
        blocco: se il CREATE trova il nome preso (duplicate_object) il blocco si
        annulla, smontaggio compreso, e la madre tiene il trigger che aveva. Lo
        stato di accensione (tgenabled) passa al trigger nuovo: un trigger sospeso
        resta sospeso. Con un montaggio giusto gia' presente, gli altri si smontano
        e basta: due trigger dello storico scriverebbero due versioni.
        Azioni d'audit: REMOUNT_TRIGGER_UD e DROP_TRIGGER_UD (DRYRUN_… in dry run).

        Colonna FK logica (fk_col)
        --------------------------
        Determina la colonna FK logica passata alla funzione trigger tramite:
        - override (dbops.fn_get_override_col) con chiave 'STORICO_FK'
        - fallback: <table_name>_id
        ⛔ rev 2026-09-25: prima di montare il trigger si verifica che fk_col sia
        una colonna della gemella; se non lo e' si solleva E_STORICO_FK_COL_ASSENTE.
        Un trigger montato con una colonna che non c'e' muore alla prima chiusura
        di uno snapshot, cioe' su ogni UPDATE/DELETE di una riga storicizzata
        (brief-db-storico-colonna-fk-dei-trigger).

        Modalità DRY RUN
        ---------------
        Se p_dry_run=true non esegue DDL (CREATE TRIGGER/DROP TRIGGER) e registra invece
        un audit con dbops.fn_audit_log_once indicando cosa verrebbe creato.

        Error handling
        --------------
        - duplicate_object: logga SKIP_EXISTS su audit (trigger già presente)
        - altri errori: log strutturato e rilancio tramite script.fn_log_and_raise_error
          includendo tabella e messaggio SQLERRM.
      */




v_schemas := dbops.fn_resolve_scope(p_schemas);

FOR rtab IN
  SELECT n.nspname AS schema_name,
        c.relname  AS table_name,
        (quote_ident(n.nspname)||'.'||quote_ident(c.relname))::regclass AS rel
  FROM pg_class c
  JOIN pg_namespace n ON n.oid=c.relnamespace
  WHERE c.relkind='r'
    AND n.nspname = ANY(v_schemas)
    AND n.nspname <> 'storico'
    AND dbops.fn_table_in_scope(n.nspname, c.relname)
LOOP
  FOR rrule IN
    SELECT *
    FROM dbops.automation_rules_tbl r
    WHERE r.enabled
      AND upper(btrim(r.rule_type))='STORICO'
      AND (upper(btrim(r.exec_mode)) = 'AUTO' OR r.exec_mode = p_exec_mode)
      AND dbops.fn_schema_match(r.target_schema, rtab.schema_name)
      AND (r.target_table = '*all' OR rtab.table_name = r.target_table)

      ORDER BY r.priority, r.id
    LOOP

      SELECT EXISTS (
        SELECT 1
          FROM config.storico_set_storicizza s
         WHERE s.table_name = rtab.schema_name || '.' || rtab.table_name
      ) INTO v_registrata;

      -- rev 2026-11-30 — la madre fuori dal registro perde il trigger, per
      --   funzione (qualunque nome abbia: linee-guida-trigger, «Un trigger si
      --   rimonta per funzione, non per nome»). La gemella resta.
      IF NOT v_registrata THEN
        FOR v_trg IN
          SELECT t.tgname
            FROM pg_catalog.pg_trigger t
           WHERE t.tgrelid = rtab.rel
             AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
             AND NOT t.tgisinternal
           ORDER BY t.tgname
        LOOP
          IF p_dry_run THEN
            PERFORM dbops.fn_audit_log_once(
              p_function_name => 'dbops.fn_run_automations_storico',
              p_status => 'DRYRUN', p_rule_type => 'STORICO', p_dry_run => true,
              p_params => jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'trigger', v_trg::text,'action','DRYRUN_DROP_TRIGGER_UD'),
              p_message => 'Storico UPDATE+DELETE trigger would be dropped: table not in config.storico_set_storicizza');
          ELSE
            BEGIN
              EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I.%I',
                             v_trg, rtab.schema_name, rtab.table_name);
              PERFORM dbops.fn_audit_log_once(
                p_function_name => 'dbops.fn_run_automations_storico',
                p_status        => 'OK',
                p_rule_type     => 'STORICO',
                p_params        => jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'trigger', v_trg::text,'action','DROP_TRIGGER_UD'),
                p_message       => 'Storico trigger dropped: table not in config.storico_set_storicizza');
            EXCEPTION WHEN OTHERS THEN
              -- Lo stesso gestore del montaggio: l'ambiente si rilancia col suo
              -- SQLSTATE, un difetto di struttura esce col codice dell'automazione.
              v_ctx_errore := jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'trigger', v_trg::text,'error',SQLERRM);
              IF script.fn_sqlstate_di_ambiente(SQLSTATE) THEN
                PERFORM script.fn_log_error_only(
                    'dbops', 'run_automations', 'E_STORICO_UD',
                    v_ctx_errore, NULL::uuid, SQLERRM);
                RAISE;
              END IF;
              PERFORM script.fn_log_and_raise_error(
                  'dbops', 'run_automations', 'E_STORICO_UD',
                  v_ctx_errore, NULL::uuid, SQLERRM);
            END;
          END IF;
        END LOOP;
        CONTINUE;
      END IF;

      SELECT EXISTS(
        SELECT 1 FROM pg_class c2
        JOIN pg_namespace n2 ON n2.oid=c2.relnamespace
      WHERE n2.nspname='storico'
        AND c2.relkind='r'
        AND c2.relname=rtab.table_name
      ) INTO has_sto;

      IF has_sto THEN
        fk_col := dbops.fn_get_override_col(rtab.schema_name, rtab.table_name, 'STORICO_FK', rtab.table_name||'_id');

        tmpl     := rrule.name_template;
        trg_name := dbops.fn_name_from_template(tmpl, rtab.schema_name, rtab.table_name, NULL,NULL,NULL, 'upd_dlt');

        -- rev 2026-11-30: i montaggi della funzione, separati per forma.
        SELECT coalesce(bool_or(t.tgtype = c_forma_after), false),
               coalesce(array_agg(t.tgname ORDER BY t.tgname)
                          FILTER (WHERE t.tgtype <> c_forma_after), '{}'),
               (array_agg(t.tgenabled ORDER BY t.tgname)
                  FILTER (WHERE t.tgtype <> c_forma_after))[1]
          INTO v_ha_giusto, v_altri, v_stato
          FROM pg_catalog.pg_trigger t
         WHERE t.tgrelid = rtab.rel
           AND t.tgfoid = 'script.trgfn_storico_generic()'::regprocedure
           AND NOT t.tgisinternal;

        IF NOT v_ha_giusto OR cardinality(v_altri) > 0
        THEN
          -- rev 2026-09-25 ⛔ Il rubinetto: l'argomento del trigger deve essere
          --   una colonna della gemella. Il trigger lo scoprirebbe solo alla
          --   prima chiusura di uno snapshot, respingendo la scrittura della
          --   madre (E_SNAPSHOT_CLOSE_ERROR). Cinque gemelle del 2025 erano
          --   nate col nome al singolare e senza eccezione STORICO_FK: qui si
          --   sarebbero fermate alla nascita. Vale anche in dry run: un «verrebbe
          --   creato» su un trigger rotto e' una risposta sbagliata.
          --   Fuori dal blocco BEGIN/EXCEPTION sotto, che lo ribattezzerebbe
          --   E_STORICO_UD.
          IF NOT v_ha_giusto AND NOT EXISTS (
            SELECT 1
              FROM pg_attribute a
             WHERE a.attrelid = format('storico.%I', rtab.table_name)::regclass
               AND a.attname  = fk_col
               AND a.attnum   > 0
               AND NOT a.attisdropped
          ) THEN
            PERFORM script.fn_log_and_raise_error(
              'database', 'dbops.fn_run_automations_storico', 'E_STORICO_FK_COL_ASSENTE',
              jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,
                                 'storico', 'storico.'||rtab.table_name,
                                 'fk_col', fk_col),
              NULL::uuid,
              fk_col, 'storico.'||rtab.table_name, rtab.schema_name||'.'||rtab.table_name);
          END IF;

          IF p_dry_run THEN
            PERFORM dbops.fn_audit_log_once(
              p_function_name => 'dbops.fn_run_automations_storico',
              p_status => 'DRYRUN', p_rule_type => 'STORICO', p_dry_run => true,
              p_params => jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'trigger', trg_name,
                                             'smontati', to_jsonb(v_altri),
                                             'action', CASE WHEN v_ha_giusto THEN 'DRYRUN_DROP_TRIGGER_UD'
                                                            WHEN cardinality(v_altri) > 0 THEN 'DRYRUN_REMOUNT_TRIGGER_UD'
                                                            ELSE 'DRYRUN_CREATE_TRIGGER_UD' END),
              p_message => 'Storico AFTER UPDATE+DELETE trigger would be created, or the other mountings dropped'
            );
          ELSE
            BEGIN
              -- I montaggi in un'altra forma, per nome: nello stesso blocco del
              -- CREATE, cosi' un CREATE che fallisce li rimette.
              FOREACH v_trg IN ARRAY v_altri LOOP
                EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I.%I',
                               v_trg, rtab.schema_name, rtab.table_name);
              END LOOP;

              IF NOT v_ha_giusto THEN
                EXECUTE format($f$
                  CREATE TRIGGER %I
                  AFTER UPDATE OR DELETE ON %I.%I
                  FOR EACH ROW
                  EXECUTE FUNCTION script.trgfn_storico_generic(%L)
                $f$, trg_name, rtab.schema_name, rtab.table_name, fk_col);

                -- Lo stato di accensione del montaggio che sostituisce ('O', il
                -- default, non chiede niente).
                IF v_stato = 'D' THEN
                  EXECUTE format('ALTER TABLE %I.%I DISABLE TRIGGER %I', rtab.schema_name, rtab.table_name, trg_name);
                ELSIF v_stato = 'R' THEN
                  EXECUTE format('ALTER TABLE %I.%I ENABLE REPLICA TRIGGER %I', rtab.schema_name, rtab.table_name, trg_name);
                ELSIF v_stato = 'A' THEN
                  EXECUTE format('ALTER TABLE %I.%I ENABLE ALWAYS TRIGGER %I', rtab.schema_name, rtab.table_name, trg_name);
                END IF;
              END IF;

              IF cardinality(v_altri) > 0 THEN
                PERFORM dbops.fn_audit_log_once(
                  p_function_name => 'dbops.fn_run_automations_storico',
                  p_status        => 'OK',
                  p_rule_type     => 'STORICO',
                  p_params        => jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,
                                                    'trigger', CASE WHEN v_ha_giusto THEN NULL ELSE trg_name::text END,
                                                    'smontati', to_jsonb(v_altri),
                                                    'action', CASE WHEN v_ha_giusto THEN 'DROP_TRIGGER_UD'
                                                                   ELSE 'REMOUNT_TRIGGER_UD' END),
                  p_message       => 'Storico trigger not AFTER UPDATE OR DELETE FOR EACH ROW: dropped, and mounted AFTER where missing');
              END IF;
            EXCEPTION WHEN duplicate_object THEN
              -- rev 2026-08-04 (bonifica F3): la chiamata era posizionale con
              --   il 3o e 4o argomento invertiti (rule_type al posto di
              --   p_params jsonb, e il jsonb al posto di p_message). Resa a
              --   nomi, come la sorella in DRYRUN qui sopra.
              PERFORM dbops.fn_audit_log_once(
                p_function_name => 'dbops.fn_run_automations_storico',
                -- ⛔ Rev 2026-11-03 (brief-db-revisione-maintenance R4): lo status
                --   e' un ESITO del vocabolario di chk_audit_status. SKIP_EXISTS
                --   veniva rifiutato (23514) e il ramo che doveva saltare un
                --   trigger gia' presente fermava il runner. Il salto e' un
                --   fatto da vedere: WARN, con l'azione nei params.
                p_status        => 'WARN',
                p_rule_type     => 'STORICO',
                p_params        => jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'trigger', trg_name::text,'action','SKIP_EXISTS'),
                p_message       => 'Trigger already present');
            WHEN OTHERS THEN
              -- ⭐ Rev 2026-10-16 (brief-db-presidio-job-run-a-chi-tocca D8, D10, D11):
              --   un guasto dell'AMBIENTE (script.fn_sqlstate_di_ambiente: connessione,
              --   risorse, arresto, sistema, privilegio, lock) si rilancia COM'E', col suo
              --   SQLSTATE: l'involucro lo faceva diventare P0001, e il presidio dei job lo
              --   mandava allo sviluppo. Prima si scrive nel registro errori, col contesto.
              v_ctx_errore := jsonb_build_object('table', rtab.schema_name||'.'||rtab.table_name,'error',SQLERRM);
              IF script.fn_sqlstate_di_ambiente(SQLSTATE) THEN
                PERFORM script.fn_log_error_only(
                    'dbops', 'run_automations', 'E_STORICO_UD',
                    v_ctx_errore, NULL::uuid, SQLERRM);
                RAISE;
              END IF;
              PERFORM script.fn_log_and_raise_error(
                  'dbops', 'run_automations', 'E_STORICO_UD',
                  v_ctx_errore, NULL::uuid, SQLERRM);
            END;
          END IF;
        END IF;

      END IF;
    END LOOP;
  END LOOP;
END;


$function$

COMMENT ON FUNCTION dbops.fn_run_automations_storico(p_exec_mode text, p_schemas text[], p_dry_run boolean)
IS 'Automazione STORICO: monta il trigger generico di storicizzazione (script.trgfn_storico_generic), AFTER UPDATE OR DELETE per riga, sulle tabelle registrate in config.storico_set_storicizza che hanno la gemella nello schema storico, e lo smonta (per funzione, qualunque nome abbia) da quelle fuori dal registro, che tengono la gemella: il registro è l''unico marcatore della classe, letto anche dal provisioning e dal trigger; passandogli la colonna FK della gemella (override STORICO_FK, altrimenti <tabella>_id). Prima di montarlo verifica che quella colonna esista nella gemella, e se no solleva E_STORICO_FK_COL_ASSENTE: un trigger con una colonna che non c''e'' morirebbe alla prima chiusura di uno snapshot. Il trigger si riconosce dalla funzione, qualunque nome abbia; il nome di uno nuovo viene dal name_template della regola. Un montaggio della funzione in un''altra forma (il BEFORE di prima, uno a mano) lo smonta e lo rimonta AFTER nello stesso blocco, riportando lo stato di accensione sul trigger nuovo: se il nome del template è preso da un altro trigger il blocco si annulla e la madre tiene il montaggio che aveva. Con un montaggio giusto già presente smonta solo gli altri. Lo storico è AFTER perché la versione sia la riga salvata, colonne generate comprese e finita da tutti i BEFORE. Nel gestore WHEN others un guasto dell''AMBIENTE (script.fn_sqlstate_di_ambiente) si rilancia col suo SQLSTATE dopo averlo scritto nel registro errori; i difetti di struttura escono col codice dell''automazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
