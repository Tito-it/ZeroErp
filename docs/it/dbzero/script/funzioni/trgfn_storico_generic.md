{% include-markdown "it/dbzero/script/manual/trgfn_storico_generic.md" %}
# ⚙️ Funzione `trgfn_storico_generic`

```sql
CREATE FUNCTION trgfn_storico_generic()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_storico_generic()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
      DECLARE
        id_col_hist     TEXT          := TG_ARGV[0];  -- Nome colonna FK nella tabella storica (es: 'indirizzo_dettaglio_id')
        id_col_orig     TEXT          := 'id';        -- Nome colonna PK nella tabella originale (default 'id')
        hist_schema     CONSTANT TEXT := 'storico';   -- Schema destinazione per i dati storici
        orig_schema     TEXT          := TG_TABLE_SCHEMA; -- Schema della tabella sorgente
        orig_table      TEXT          := TG_TABLE_NAME;   -- Nome tabella sorgente
        hist_table      TEXT          := orig_table;      -- Nome tabella storica (stesso nome)
        --v_current_date  CONSTANT DATE := CURRENT_DATE; -- Data corrente per chiusura snapshot
        v_current_date  CONSTANT timestamptz := CURRENT_TIMESTAMP; -- Data corrente per chiusura snapshot
        v_fixed_date    CONSTANT DATE := '1950-01-01'; -- Data fissa per nuovi record storici
        v_rowcount      INTEGER;      -- Contatore righe per operazioni UPDATE
        v_snapshot_open BOOLEAN := FALSE; -- Flag snapshot aperti
        snapshot_data   JSONB;        -- Dati serializzati del record
        op_type         SMALLINT;     -- 1=creazione, 2=modifica, 3=eliminazione
        v_id_value      TEXT;       -- Valore ID del record originale
        v_id_col_type  TEXT; -- Tipo della colonna ID nella tabella originale
        -- la classe della madre nel registro (C continuo, E dall'emissione); NULL = fuori dal registro
        v_classe        config.storico_set_storicizza.classe%TYPE;
        -- esiti calcolati qui per la classe E, nessuna colonna ne e' il riflesso: il
        -- documento era emesso (OLD), lo e' (NEW), e che cosa fa la scrittura
        -- (SCRIVE, APRE, CHIUDE)
        v_emesso_old    BOOLEAN;
        v_emesso_new    BOOLEAN;
        v_passaggio     TEXT;
        -- valid_from della versione iniziale: il 1950, o per la classe E la nascita della riga.
        -- timestamptz: il valid_from della shadow di questa madre, una fra tante, nessuna
        -- colonna sola ne e' il riflesso
        v_valid_from_iniziale timestamptz;
        -- rev 2026-09-11 (brief-db-rls-storico-scope-congelato §4b): lo scope
        -- della versione, risolto UNA volta per scrittura dalla mappa
        -- dbops.storico_scope_policy e congelato nella shadow. Due variabili
        -- perche' la versione INIZIALE fotografa OLD e quella finale NEW.
        v_scope         anagrafiche.emittenti_fiscali.id%TYPE;
        v_scope_old     anagrafiche.emittenti_fiscali.id%TYPE;
        -- text: va nello user_insert di shadow diverse (SQL dinamico), nessuna è la sua sede
        v_operatore     text := script.fn_nome_utente_di_sessione();
        -- text[]: nomi di colonna (le tecniche e le generate della madre), nessuna colonna ne e' il riflesso
        v_escluse       text[];

      BEGIN
        -- 00) Il trigger gira come il PROPRIETARIO (SECURITY DEFINER): la
        --     shadow la scrive solo lui, l'applicazione la legge. Risponde
        --     quindi solo per una madre del proprietario: una tabella di un
        --     altro ruolo (l'applicazione puo' creare tabelle nello schema
        --     django) col trigger montato scriverebbe nello storico coi
        --     privilegi del proprietario. Dentro la DEFINER current_user e' il
        --     proprietario: la check dice «la madre e' sua».
        IF NOT script.fn_is_proprietario_tabella(TG_RELID) THEN
          PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'proprietario_tabella', (SELECT pg_get_userbyid(c.relowner)
                                                          FROM pg_class c WHERE c.oid = TG_RELID)),
            NULL::uuid,
            'script.trgfn_storico_generic',
            format('la tabella %s.%s non è del proprietario dello storico', TG_TABLE_SCHEMA, TG_TABLE_NAME));
        END IF;

        -- 0) La madre e' storicizzata se e solo se e' nel registro
        --    config.storico_set_storicizza (rev 2026-11-30, giro 2 di
        --    brief-db-storico-scrivibile-dall-app, R-1): e' l'unico marcatore,
        --    letto anche dal provisioning della shadow e dal montaggio del
        --    trigger. Il trigger lo rilegge perche' fra l'uscita di una
        --    tabella dal registro e il giro delle automazioni che la smonta
        --    resta montato: qui tace, e non scrive versioni che la classe
        --    non vuole. Nessuna colonna della riga decide: non c'e' piu' un
        --    flag che l'applicazione possa spegnere (D-S-4), ne' un reset
        --    «una tantum» (D-S-3).
        --    Il nome e' QUALIFICATO (schema.tabella): `acquisti.ddt` e
        --    `vendite.ddt` sono due righe diverse.
        --    La riga del registro porta anche la classe, che la sezione 0.2 legge.
        SELECT s.classe
          INTO v_classe
          FROM config.storico_set_storicizza s
         WHERE s.table_name = TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME;

        IF v_classe IS NULL THEN
          RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
        END IF;

        -- 0.2) La decisione: si scrive una versione? Una sezione sola, coi suoi
        --      motivi in fila: chi ne aggiunge uno lo mette qui, non altrove.
        --    * Niente versione se l'UPDATE non cambia la riga. Il confronto esclude
        --      le colonne tecniche (script.fn_colonne_tecniche()): il database le
        --      riscrive a ogni salvataggio, anche quando l'applicazione salva la
        --      riga identica. La versione aperta resta quella del cambio
        --      precedente, col suo valid_from: lo storico resta continuo. Dopo,
        --      data_update e user_update della madre dicono l'ultimo SALVATAGGIO,
        --      la versione aperta l'ultimo CAMBIO.
        --    * La DELETE scrive sempre.
        --    rev 2026-11-30 (brief-db-storico-continuo-versioni-e-tabelle, giro C,
        --      F-1 b): il trigger e' montato AFTER UPDATE OR DELETE. NEW e' la riga
        --      com'e' salvata: finita da tutti i BEFORE, in qualunque ordine si
        --      chiamino, e con le colonne GENERATE calcolate. Il confronto la prende
        --      intera, generate comprese.
        --      ⚠️ Montato BEFORE (la finestra fra il migrate e il giro delle
        --      automazioni che lo rimonta, o un montaggio a mano) NEW ha le generate
        --      ancora a NULL e OLD col valore salvato: sembrerebbero cambiare sempre,
        --      e restano fuori dal confronto, come prima. Lo snapshot le porta vuote;
        --      il presidio storico/test-storico-dopo-la-scrittura-v1 vede il montaggio.
        IF TG_OP = 'UPDATE' THEN
          v_escluse := script.fn_colonne_tecniche();
          IF TG_WHEN = 'BEFORE' THEN
            v_escluse := v_escluse
                         || ARRAY(SELECT a.attname::text
                                    FROM pg_attribute a
                                   WHERE a.attrelid = TG_RELID
                                     AND a.attnum > 0
                                     AND NOT a.attisdropped
                                     AND a.attgenerated <> '');
          END IF;
          IF (to_jsonb(OLD) - v_escluse) = (to_jsonb(NEW) - v_escluse) THEN
            RETURN NEW;
          END IF;
        END IF;

        --    * Classe E, dall'emissione: si scrive solo se il documento era emesso
        --      o lo diventa. dbops.fn_storico_emesso lo dice dallo stato della
        --      testata (per la fattura il fiscale congelato, per gli altri ogni
        --      stato che non e' l'iniziale), risalendo dalla riga alla testata, e
        --      per una riga orfana dall'archivio del padre. NULL (non si sa dire)
        --      conta come emesso: nel dubbio si conserva, come in classe C.
        --      Bozza -> bozza: niente. Bozza -> emesso: si APRE la prima versione,
        --      NEW, per la testata e per ogni sua riga (sezione 5); la bozza non si
        --      salva. Emesso -> bozza: si CHIUDE la versione aperta, della testata e
        --      delle righe (sezione 3b), e non se ne apre una nuova. Emesso ->
        --      emesso, e la cancellazione di un emesso: si SCRIVE come in classe C.
        v_passaggio := 'SCRIVE';
        IF v_classe = 'E' THEN
          v_emesso_old := COALESCE(dbops.fn_storico_emesso(TG_RELID::regclass, to_jsonb(OLD)), true);
          IF TG_OP = 'UPDATE' THEN
            v_emesso_new := COALESCE(dbops.fn_storico_emesso(TG_RELID::regclass, to_jsonb(NEW)), true);
          ELSE
            v_emesso_new := v_emesso_old;
          END IF;
          IF NOT v_emesso_old AND NOT v_emesso_new THEN
            RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
          ELSIF NOT v_emesso_old THEN
            v_passaggio := 'APRE';
          ELSIF NOT v_emesso_new THEN
            v_passaggio := 'CHIUDE';
          END IF;
        END IF;

      -- 0.1) Trova il tipo della colonna PK (id) nella tabella origine
        SELECT format_type(a.atttypid, a.atttypmod)
          INTO v_id_col_type
        FROM pg_attribute a
        JOIN pg_class   c ON a.attrelid = c.oid
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = orig_schema
          AND c.relname = orig_table
          AND a.attname = id_col_orig
          AND NOT a.attisdropped;

        -- [Sezione 1] Recupero ID record originale ---------------------------------
        -- Ottiene l'ID del record dalla tabella sorgente (OLD per DELETE, NEW per UPDATE)
        -- Gestisce eventuali errori di colonna mancante
        BEGIN
          IF TG_OP = 'DELETE' THEN
            v_id_value := OLD.id::text; -- Per operazioni DELETE usa OLD
          ELSE
            v_id_value := NEW.id::text; -- Per operazioni UPDATE usa NEW
          END IF;
        EXCEPTION WHEN OTHERS THEN
          -- Gestione errore: logga e solleva eccezione tramite funzione dedicata
          PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME, 'E_SNAPSHOT_ID_NOT_FOUND',
            jsonb_build_object('error', SQLERRM, 'schema', hist_schema, 'table', hist_table),
            NULL::uuid, SQLERRM::text
          );
        END;

        -- [Sezione 2] Creazione snapshot -------------------------------------------
        -- Serializza i dati del record in formato JSONB
        -- Assegna il tipo di operazione (2=UPDATE, 3=DELETE)
        IF TG_OP = 'UPDATE' THEN
          -- La prima versione di un documento che entra nell'emissione e' la sua
          -- nascita come fatto: tipo 1, come la versione iniziale.
          op_type := CASE WHEN v_passaggio = 'APRE' THEN 1 ELSE 2 END;
          snapshot_data := to_jsonb(NEW); -- Snapshot dello stato nuovo (in AFTER: la riga salvata)
        ELSIF TG_OP = 'DELETE' THEN
          op_type := 3;
          snapshot_data := to_jsonb(OLD); -- Snapshot dello stato vecchio
        ELSE
          RETURN COALESCE(NEW,OLD); -- Caso non gestito (non dovrebbe verificarsi)
        END IF;
        -- [Sezione 2b] Lo scope della versione ------------------------------------
        -- L'emittente a cui la riga appartiene ADESSO, che e' l'unico momento in
        -- cui e' certo (la madre esiste ancora, §2.3): si congela nella shadow e
        -- non si ricalcola piu'. La mappa dice da dove prenderlo; una madre non
        -- protetta (NESSUNO) da' NULL. Il resolver e' SECURITY DEFINER: risale al
        -- padre anche quando chi scrive non lo vedrebbe sotto RLS.
        v_scope := dbops.fn_storico_risolvi_scope(orig_schema, orig_table, snapshot_data);

        -- [Sezione 3] Chiusura snapshot aperti ------------------------------------
        -- Cerca e chiude eventuali snapshot precedenti ancora aperti (valid_to IS NULL)
        -- per lo stesso record (stesso ID)
        BEGIN
          -- rev 2026-09-11: si chiude SOLO la versione dello stesso schema di
          -- origine. Sei shadow sono condivise fra due madri omonime
          -- (acquisti.ddt e vendite.ddt scrivono entrambe in storico.ddt): senza
          -- questo filtro, due documenti con lo stesso id si chiuderebbero a
          -- vicenda. ⚠️ `OR origine_schema IS NULL` per le versioni scritte prima
          -- del backfill e non attribuibili: e' il comportamento che avevano, non
          -- una regressione, e sparisce quando la colonna diventa NOT NULL.
          EXECUTE format(
            'UPDATE %I.%I
                SET valid_to = $1
              WHERE %I = $2::%s AND valid_to IS NULL
                AND (origine_schema = $3 OR origine_schema IS NULL)',
            hist_schema, hist_table, id_col_hist, v_id_col_type
          )
          USING v_current_date, v_id_value, orig_schema;

  GET DIAGNOSTICS v_rowcount = ROW_COUNT; -- Controlla se ha chiuso record
  v_snapshot_open := (v_rowcount > 0);    -- Imposta flag se trovati snapshot
        EXCEPTION WHEN OTHERS THEN
          -- Gestione errore chiusura snapshot
          PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME, 'E_SNAPSHOT_CLOSE_ERROR',
            jsonb_build_object('error', SQLERRM, 'schema', hist_schema, 'table', hist_table),
            NULL::uuid, SQLERRM::text, SQLSTATE::text
          );
        END;

        -- [Sezione 3b] Classe E, il documento esce dall'emissione: la versione
        -- della riga si e' chiusa qui sopra, quelle delle sue righe si chiudono con
        -- lei, e non se ne apre una nuova.
        IF v_passaggio = 'CHIUDE' THEN
          PERFORM dbops.fn_storico_segui_testata(TG_RELID::regclass, ARRAY[v_id_value], false);
          RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
        END IF;

        -- [Sezione 4] Inserimento dati storici -------------------------------------
        BEGIN
          -- [4.1] Inserimento storico INIZIALE (solo se non c'erano snapshot aperti)
          -- Crea un record storico con intervallo di validità fisso (1950-01-01 -> CURRENT_DATE)
          -- per mantenere traccia dello stato precedente all'operazione corrente
          -- Non quando il documento entra nell'emissione: la bozza non si salva.
          IF NOT v_snapshot_open AND v_passaggio = 'SCRIVE' THEN
            BEGIN
              -- Lo scope di com'era la riga PRIMA: e' la versione che si sta
              -- fotografando. Di norma coincide con quello della versione finale
              -- (l'emittente non cambia), ma si risolve sulla riga giusta.
              v_scope_old := dbops.fn_storico_risolvi_scope(orig_schema, orig_table, to_jsonb(OLD));
              -- La versione iniziale vale «da sempre» (1950) per la classe C. Per la
              -- classe E prima dell'emissione il documento non era un fatto: vale
              -- dalla nascita della riga (una riga aggiunta a un documento gia'
              -- emesso, o un documento emesso prima che lo storico partisse
              -- dall'emissione).
              v_valid_from_iniziale := CASE WHEN v_classe = 'E'
                                            THEN COALESCE((to_jsonb(OLD) ->> 'data_insert')::timestamptz,
                                                          v_fixed_date)
                                            ELSE v_fixed_date END;
              EXECUTE format(
                'INSERT INTO %I.%I (%I, valid_from, valid_to, data_insert, user_insert, ruolo_sessione, snapshot, tipo_operazione,
                                    origine_schema, scope_emittente_fiscale_id)
                VALUES ($1::%s, $2, $3, now(), $7, session_user, $4, 1, $5, $6)',
                hist_schema, hist_table, id_col_hist, v_id_col_type
              )
              USING v_id_value, v_valid_from_iniziale, v_current_date, to_jsonb(OLD), orig_schema, v_scope_old, v_operatore;

            EXCEPTION WHEN OTHERS THEN
              -- Gestione errore inserimento storico iniziale
              PERFORM script.fn_log_and_raise_error(
                'database', TG_NAME, 'E_SNAPSHOT_INIT_INSERT_ERROR',
                jsonb_build_object('error', SQLERRM, 'schema', hist_schema, 'table', hist_table),
                NULL::uuid, SQLERRM::text, SQLSTATE::text
              );
            END;
          END IF;

          -- [4.2] Inserimento storico FINALE (sempre)
          -- Crea un record storico con valid_from = CURRENT_DATE e valid_to = NULL
          -- per registrare il nuovo stato del record
          BEGIN

          EXECUTE format(
            'INSERT INTO %I.%I (%I, valid_from, data_insert, user_insert, ruolo_sessione, snapshot, tipo_operazione,
                                origine_schema, scope_emittente_fiscale_id)
              VALUES ($1::%s, $2, now(), $7, session_user, $3, $4, $5, $6)',
            hist_schema, hist_table, id_col_hist, v_id_col_type
          )
          USING v_id_value, v_current_date, snapshot_data, op_type, orig_schema, v_scope, v_operatore;

          EXCEPTION WHEN OTHERS THEN
            -- Gestione errore inserimento storico finale
            PERFORM script.fn_log_and_raise_error(
              'database', TG_NAME, 'E_SNAPSHOT_FINAL_INSERT_ERROR',
              jsonb_build_object('error', SQLERRM, 'schema', hist_schema, 'table', hist_table),
              NULL::uuid, SQLERRM::text, SQLSTATE::text
            );
          END;
        END;

        -- [Sezione 5] Classe E, il documento entra nell'emissione: le sue righe
        -- aprono la loro prima versione con lui, a ogni livello.
        IF v_passaggio = 'APRE' THEN
          PERFORM dbops.fn_storico_segui_testata(TG_RELID::regclass, ARRAY[v_id_value], true);
        END IF;

        -- Restituisce il record appropriato (OLD per DELETE, NEW per UPDATE).
        -- Montato AFTER, PostgreSQL ignora il valore: conta solo in un montaggio BEFORE.
        RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
      END;
$function$

COMMENT ON FUNCTION script.trgfn_storico_generic()
IS 'Il trigger generico dello storico (AFTER UPDATE OR DELETE, per riga, montato dall''automazione STORICO, dbops.fn_run_automations_storico, sulle madri registrate in config.storico_set_storicizza). Una madre è storicizzata se e solo se è nel registro; fuori dal registro il trigger esce senza scrivere, e nessuna colonna della riga lo spegne. Nel registro scrive una versione a ogni cancellazione e a ogni modifica che cambia la riga: un UPDATE che cambia solo le colonne tecniche di script.fn_colonne_tecniche (data_update, user_update, tx_id), cioè un salvataggio della riga identica, non ne lascia. La versione aperta dice quindi l''ultimo cambio della riga, mentre data_update e user_update della madre dicono l''ultimo salvataggio. Una madre in classe E (un documento, o una sua riga) scrive solo se il documento era emesso o lo diventa, secondo dbops.fn_storico_emesso: per la fattura il fiscale congelato (congela_fiscale), per gli altri documenti ogni stato che non è l''iniziale; per una riga lo stato della sua testata, per una riga orfana di una cancellazione a cascata l''archivio del padre, che deve chiudersi con una cancellazione. Quando il documento entra nell''emissione apre la prima versione (tipo_operazione 1) per sé e per ognuna delle sue righe, a ogni livello (dbops.fn_storico_segui_testata); quando torna in bozza chiude la versione aperta, sua e delle righe, senza aprirne un''altra; in bozza non scrive. Quando non si sa dire se il documento è emesso, scrive come per la classe C. Montato AFTER fotografa la riga com''è salvata: finita da tutti i BEFORE, in qualunque ordine, e con le colonne generate calcolate, che entrano nella versione e nel confronto. Montato BEFORE (la finestra fra il migrate e il giro delle automazioni, che lo rimonta AFTER, o un montaggio a mano) lascia le generate fuori dal confronto e vuote nella versione. Una cancellazione a cascata scrive la versione della figlia dopo quella del padre (le azioni delle FK accodano i trigger AFTER della figlia alla fine dell''istruzione), e lo scope della figlia si risolve dall''archivio del padre. Chiude la versione aperta (valid_to) e scrive la nuova nella shadow storico.<tabella>; alla prima modifica scrive anche la versione iniziale, lo stato di prima, valida dal 1950-01-01 per la classe C e dalla nascita della riga (data_insert) per la classe E. Ogni versione porta origine_schema (lo schema della madre: una shadow può essere condivisa da due madri omonime, e la chiusura filtra anche su questo), scope_emittente_fiscale_id (risolto una volta da dbops.fn_storico_risolvi_scope secondo dbops.storico_scope_policy, e mai più ricalcolato), user_insert (l''operatore, da script.fn_nome_utente_di_sessione) e ruolo_sessione (l''utente di connessione). SECURITY DEFINER del proprietario: la shadow la scrive solo lui, l''applicazione la legge soltanto; risponde solo per una madre del proprietario (script.fn_is_proprietario_tabella), altrimenti E_SCRIPT_CHIAMATA_NON_VALIDA. L''EXECUTE è revocato a PUBLIC e all''applicazione: nessun altro ruolo può montarlo. Un''operazione che riscrive dati senza lasciare versioni la fa il proprietario col trigger sospeso. Gli errori di scrittura nella shadow escono con E_SNAPSHOT_ID_NOT_FOUND, E_SNAPSHOT_CLOSE_ERROR, E_SNAPSHOT_INIT_INSERT_ERROR ed E_SNAPSHOT_FINAL_INSERT_ERROR, e fermano la scrittura della madre.';
```

</div>

---
{% include-markdown "signature-core.md" %}
