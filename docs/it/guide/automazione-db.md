# Guida — Framework di Automazione DB

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> **Destinatari**: sviluppatori database, backend e analisti funzionali; chi amministra un'installazione (§9)
>
> **Vedi anche** — schemi DB:
>
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il catalogo dei processi: i giri delle automazioni, il loro ordine in CI, la loro accensione
> * [dbops.vw_processi_programmazione](/dbzero/dbops/views/vw_processi_programmazione) — il panorama: per ogni processo, se gira come dovrebbe
> * [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) — il giornale delle corse
> * [dbops.automation_rules_tbl](/dbzero/dbops/tabelle/automation_rules_tbl) — le regole di automazione
> * [dbops.automation_scope](/dbzero/dbops/tabelle/automation_scope) — l'ambito: gli schemi e le tabelle a cui applicarle
> * [dbops.automation_overrides_cols](/dbzero/dbops/tabelle/automation_overrides_cols) — le colonne non standard
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — le colonne extra per LOCK_COLUMNS
> * [dbops.automazione_codice_eccezioni](/dbzero/dbops/tabelle/automazione_codice_eccezioni) — le colonne `codice` escluse da CODICE_MAIUSCOLO
> * [dbops.automazione_padri_eccezioni](/dbzero/dbops/tabelle/automazione_padri_eccezioni) — le tabelle escluse da PADRI_ESISTENTI
> * [dbops.automation_cleanup_exclusions](/dbzero/dbops/tabelle/automation_cleanup_exclusions) — le esclusioni del cleanup
> * [dbops.automation_delete_block](/dbzero/dbops/tabelle/automation_delete_block) — la configurazione di DELETE_BLOCK
> * [dbops.automazione_overlap](/dbzero/dbops/tabelle/automazione_overlap) — la configurazione di OVERLAP
> * [dbops.automazione_guard_utility_tipo_ruolo](/dbzero/dbops/tabelle/automazione_guard_utility_tipo_ruolo) — la configurazione del GUARD utility/tipo ruolo
> * [dbops.automazione_chiusura_scadenze](/dbzero/dbops/tabelle/automazione_chiusura_scadenze) — la configurazione della chiusura scadenze
> * [dbops.fk_index_policy](/dbzero/dbops/tabelle/fk_index_policy) — la politica degli indici sulle chiavi esterne: una decisione per FK
> * [dbops.vw_fk_da_decidere](/dbzero/dbops/views/vw_fk_da_decidere) — il presidio della politica: le FK da decidere
> * [dbops.audit_log](/dbzero/dbops/tabelle/audit_log) — dove le automazioni registrano cosa hanno fatto
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la generazione automatica di codici e numeri
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [dbops.fn_lock_columns_divergenze](/dbzero/dbops/funzioni/fn_lock_columns_divergenze) — i lock di colonna vivi confrontati con il registro
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — le colonne ferme di una riga: il lock vivo e le regole condizionali che valgono per lei
> * [dbops.fn_lucchetto_colonne_origine](/dbzero/dbops/funzioni/fn_lucchetto_colonne_origine) — le stesse colonne, ciascuna con l'origine: il lock vivo col suo codice, o la regola
> * [dbops.fn_apply_cleanup_at](/dbzero/dbops/funzioni/fn_apply_cleanup_at) — il motore della regola CLEANUP
> * [script.trgfn_padri_esistenti](/dbzero/script/funzioni/trgfn_padri_esistenti) — la chiave che il padre non ha, detta prima della FK
> * [dbops.fn_trigger_padri_mancanti](/dbzero/dbops/funzioni/fn_trigger_padri_mancanti) — la sua lettura, fuori dalla row security
> * [dbops.fn_padri_esistenti_fk](/dbzero/dbops/funzioni/fn_padri_esistenti_fk) — FK per FK: il trigger la giudica, o perché tace
> * [dbops.fn_trigger_lettura_ammessa](/dbzero/dbops/funzioni/fn_trigger_lettura_ammessa) — il controllo comune alle letture dei guard: il trigger è del BB, la tabella del proprietario
> * [dbops.fn_padre_trovato](/dbzero/dbops/funzioni/fn_padre_trovato) — la riga padre esiste? (e il suo stato), con gli occhi di chi esegue
> * [dbops.fn_apply_automazione_overlap](/dbzero/dbops/funzioni/fn_apply_automazione_overlap) — crea i vincoli EXCLUDE di OVERLAP
> * [dbops.fn_delete_block_divergenze](/dbzero/dbops/funzioni/fn_delete_block_divergenze) — i blocchi DELETE vivi confrontati con il registro
> * [dbops.fn_apply_delete_block_trigger](/dbzero/dbops/funzioni/fn_apply_delete_block_trigger) — monta il blocco DELETE, con la sua porta di manutenzione
> * [dbops.fn_guard_utility_divergenze](/dbzero/dbops/funzioni/fn_guard_utility_divergenze) — i guard utility/tipo ruolo vivi confrontati con il registro
> * [dbops.fn_run_automations_guard_utility](/dbzero/dbops/funzioni/fn_run_automations_guard_utility) — il runner del guard utility/tipo ruolo
> * [dbops.fn_nome_oggetto_dichiarato](/dbzero/dbops/funzioni/fn_nome_oggetto_dichiarato) — il nome degli oggetti che un registro dichiara riga per riga
> * [dbops.apply_fk_index_policy](/dbzero/dbops/funzioni/apply_fk_index_policy) — crea e rimuove gli indici sulle FK secondo le decisioni della politica
> * [dbops.fn_populate_fk_index_policy](/dbzero/dbops/funzioni/fn_populate_fk_index_policy) — la scoperta: le FK scoperte senza riga diventano da decidere
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — genera codici e numeri da `config.sistema_codici`
> * [maintenance.fn_sveglia_accesa](/dbzero/maintenance/funzioni/fn_sveglia_accesa) — il cancello che fa partire un giro notturno solo se il processo è acceso
>
> **Vedi anche** — API e service backend:
>
> * [API Amministrazione software, §6](/backend/amm-software/manual/api_amm_software) — i processi automatici dall'interfaccia: presidi, accensione, «Esegui ora»
>
> **Vedi anche** — guide correlate:
>
> * [Tutorial — Portare una tabella nuova nel framework](/tutorial/framework-automazione-db) — la procedura passo passo
> * [Linee guida SQL](/linee-guida-sql) — le convenzioni di naming: il framework **legge i nomi**, quindi qui non sono stilistiche; i divieti dei changeSet (§11)
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle)
> * [Gestione del Transaction ID](/guide/tx_id_implementation_guide)
> * [Tracciamento Processi e Job](/guide/analisi-tracciamento-processi-e-job)
> * [I lavori automatici: che natura hanno e per conto di chi girano](/guide/processi-automatici-classe-e-identita) — le automazioni sono lavori di **manutenzione**: qui c'è il registro che le elenca

---

## Introduzione

In Zero ERP ogni tabella deve avere campi di audit, storicizzazione, tracciabilità transazionale e vincoli di coerenza. Fare tutto a mano significherebbe scrivere centinaia di trigger con logica ripetitiva, rischiando errori e dimenticanze.

Il **framework di automazione DB** risolve questo problema: invece di scrivere trigger uno per uno, si **dichiarano regole** in tabelle di configurazione. Il framework legge le regole, risolve su quali tabelle applicarle e genera automaticamente i trigger e gli oggetti necessari — in modo **idempotente** (può essere rieseguito senza effetti collaterali), con **dry-run** (anteprima senza modifiche reali) e **audit** completo (ogni azione è registrata).

**Cosa troverai in questa guida:**

* Il concetto di base: come il framework trasforma regole dichiarative in trigger
* L'architettura: ambito, rules, runner e audit
* Le regole disponibili, divise in **core** (usate su ogni tabella) e **specializzate** (per casi specifici)
* La configurazione pratica, e in coda gli esempi da copiare
* La governance degli indici FK
* La generazione automatica di codici/numeri
* Quando girano le automazioni: la convergenza del rilascio e i giri notturni (§9)
* Come si vedono e si governano dall'interfaccia di Zero ERP (§10)
* La checklist operativa per il deploy

### In 3 passi: come portare una nuova tabella nel framework

Se hai appena creato una tabella e vuoi che il framework la gestisca:

1. **Dagli le colonne giuste**: il framework legge la **struttura**. `tx_id`, `data_update`/`user_update`, `attivo`, `codice_interno`, `valido_dal`/`valido_al` decidono da sole che cosa la tabella riceve. Gli schemi di dominio sono già tutti nell'ambito.
2. **Scrivi nei registri ciò che la struttura non dice**: se la tabella si storicizza e con quale classe (`config.storico_set_storicizza`), da dove si congela l'azienda nello storico (`storico_scope_policy`, obbligatorio se la tabella si storicizza), colonne extra da bloccare, eccezioni ATTIVO, indici FK. Sempre dal **CSV** in `80_data`, mai con un `INSERT` a parte.
3. **Lascia convergere**: i trigger li monta il giro delle automazioni — da zero nella passata `ci_apply` della migrazione, su sviluppo dentro ogni update, altrimenti di notte (§9). Non si scrivono a mano.

Per la procedura dettagliata passo passo, vedi il [Tutorial — Portare una tabella nuova nel framework](/tutorial/framework-automazione-db).

---

## 1. Architettura

Il framework è composto da quattro livelli che collaborano tra loro. Ognuno ha un ruolo preciso.

### 1.1 Ambito (dove applicare)

L'**ambito** definisce il perimetro: su quali schemi e tabelle il framework opera. È configurato nella tabella `dbops.automation_scope`, seminata dal CSV `80_data/sql/dbops/automation_scope.csv`.

Ogni riga indica uno schema e un pattern di tabelle. Il sentinel `'*all'` significa "tutte le tabelle dello schema". Tutti gli schemi di dominio ci sono con `*all`, e così `ui`: anche i cataloghi dell'interfaccia (liste, preset, dashboard, widget) li scrivono l'amministrazione e il backend, e prendono audit e guard come ogni altra tabella. Le FK di `ui` verso le preferenze degli utenti, le righe di composizione (le colonne di un preset, i widget di una dashboard) e l'emittente o il profilo stanno nel registro delle eccezioni del guard ATTIVO: spegnere un preset o un profilo non deve fermarsi su di loro. `dbops` no: una sua tabella entra **per nome**, e solo se è un registro con una scadenza (log delle chiamate, errori, giri delle automazioni, idempotenza, accensione dei processi, sessioni, domande all'assistente).

⭐ **Le altre tabelle di `dbops` stanno fuori, e i loro marcatori li decide lo scrittore.**

* Se la riga la scrive a runtime una transazione di dominio o di sessione (la coda lavori, le identità tecniche dei processi), la tabella tiene `tx_id`, `data_update` e `user_update`, e monta **a mano** i due trigger del framework, [`dbops.trgfn_tx_id_managed`](/dbzero/dbops/funzioni/trgfn_tx_id_managed) e `script.trgfn_audit_data_user_generic`, con il nome che userebbe il framework.
* Se la riga la scrive solo la migrazione, dai CSV di `80_data` (i cataloghi dei processi, dei presidi, dei tipi di lavoro, delle regole del framework, i registri del debito), la tabella **non** porta `tx_id`, `data_update` e `user_update`: direbbero sempre «il migratore, durante la migrazione», e chi ha cambiato la riga e quando lo dicono già lo storico delle migrazioni e git. `data_insert` e `user_insert` restano: li riempie il default alla nascita.
* Conta chi **aggiorna** la riga, non chi la inserisce: un popolamento a runtime che aggiunge e toglie righe ma non ne aggiorna mai una (come la scoperta della politica degli indici delle FK) non dà niente da dire a `data_update` e `user_update`.

Il presidio [`dbops.vw_marcatori_automazione_senza_esecutore`](/dbzero/dbops/views/vw_marcatori_automazione_senza_esecutore) controlla la metà che si vede dal catalogo: una tabella con `tx_id` o `cleanup_at`, o una tabella del registro dello storico ([`config.storico_set_storicizza`](/dbzero/config/tabelle/storico_set_storicizza)), fuori dall'ambito e senza il trigger a mano è un allarme. `data_update` e `user_update` non sono fra i marcatori che guarda: che le tabelle di `dbops` scritte dalla sola migrazione non li portino lo controlla il suo test.

Il runner usa due funzioni per risolvere l'ambito:

* `fn_resolve_scope(p_schemas)` — se il parametro è NULL o vuoto, legge `automation_scope`; se anche quello è vuoto, usa tutti gli schemi utente **escluso `storico`**
* `fn_table_in_scope(schema, table)` — verifica se una singola tabella rientra nell'ambito

### 1.2 Rules (cosa applicare)

Le **regole** (`dbops.automation_rules_tbl`, seminata dal CSV `80_data/sql/dbops/automation_rules_tbl.csv`) dichiarano quale automazione applicare, a quale schema/tabella, e con quali parametri. Il CSV è anche la fonte dei template di nome dei trigger. Ogni regola ha:

| Campo                | Significato                                                                |
| -------------------- | -------------------------------------------------------------------------- |
| `rule_type`          | Tipo di automazione (TX_ID, AUDIT_UPDATE, STORICO, ecc.)                   |
| `target_schema`      | Schema target — `'*all'` per tutti gli schemi nell'ambito                  |
| `target_table`       | `'*all'` per tutte le tabelle dell'ambito, o il nome esatto di una tabella |
| `name_template`      | Template per il nome del trigger/oggetto generato                          |
| `params`             | Parametri JSON specifici per la regola                                     |
| `exec_mode`          | Quando eseguire: `AUTO`, `CI`, `SCHEDULED`                                 |
| `enabled`            | Flag per attivare/disattivare la regola                                    |

**Il trigger si riconosce dalla funzione, non dal nome.** Ogni runner sa che un trigger del framework c'è già perché sulla tabella un trigger esegue la sua funzione, qualunque nome abbia; per ATTIVO, perché esiste un trigger con gli argomenti della FK che difende. Il nome serve solo a **creare** un trigger nuovo, e sta solo nel registro: `name_template` è obbligatorio per ogni regola che monta un trigger, e i runner non hanno nomi di ripiego.

**Una regola malformata non entra.** `rule_type` ed `exec_mode` sono vocabolari chiusi, nella forma canonica (maiuscolo); un vincolo del registro, [`dbops.fn_regola_automazione_valida`](/dbzero/dbops/funzioni/fn_regola_automazione_valida), pretende in più che `params` sia un oggetto JSON, che il template ci sia dove serve (per ATTIVO un JSON con `block` e `require`, ognuno con l'hash della FK), che le regole di scadenza siano `AUTO` e che i loro parametri abbiano il tipo giusto (`ttl_days` e `batch_limit` interi ≥ 1, `apply_on_update` booleano) e siano solo quelli che il motore legge (§4.5).

**Precedenza ambito/rules**: una regola con `target_schema='*all'` si applica **solo** alle tabelle che rientrano nell'ambito risolto. Se l'ambito include solo `anagrafiche` e `vendite`, la regola `*all` toccherà solo quei due schemi. L'ambito delimita dove, le rules definiscono cosa.

### 1.3 Overrides e exclusions (eccezioni)

Non tutte le tabelle seguono le convenzioni standard. Le tabelle di override permettono di gestire i casi speciali:

* `automation_overrides_cols` — nomi colonna non standard (es. `attivo_flag` invece di `attivo`, FK storico diverse)
* `automazione_attivo_eccezioni` — le **FK** che la regola ATTIVO non lega: per una riga (schema, tabella **figlia**, colonna FK) il motore non genera né il block sul padre né il require sul figlio, e ritira quelli già generati; con `solo_blocco` toglie solo il block, e il require resta. Ogni riga porta il suo **motivo**, obbligatorio: un'eccezione senza perché è un buco nel framework. È **per FK, non per tabella**: le altre coppie della stessa figlia restano legate. Dettaglio in §4.2, «Le eccezioni».
  ⚠️ Per ritirare configurazione senza toccare il guard, invece, resta `obsoleto_dal` (vedi [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto)).
* `automation_cleanup_exclusions` — tabelle da escludere dal cleanup: per una tabella esclusa nessuno scrive la scadenza (né il giro né il trigger alla nascita) e nessuno cancella righe
* `automation_lock_columns` — colonne extra da bloccare per singola tabella
* `storico_scope_policy` — per ogni tabella storicizzata, da dove si prende l'azienda emittente da congelare nella sua storia (vedi §3.4)

Tutti questi registri si cambiano dal loro CSV in `80_data/sql/dbops/`, mai con un `INSERT` o un `UPDATE` a parte ([linee-guida-sql §11.2](/linee-guida-sql)).

### 1.4 Runner (chi esegue)

I **runner** sono funzioni SQL che leggono rules e ambito, risolvono le tabelle target e creano i trigger. Ogni regola ha il proprio runner, e non c'è una funzione che li chiami tutti: il giro lo fanno le procedure dei processi, nell'ordine di `dbops.processi.ci_ordine` (§9).

| Runner                                                                                      | Regola gestita                                     |
| ------------------------------------------------------------------------------------------- | -------------------------------------------------- |
| [fn_run_automations_tx_id](/dbzero/dbops/funzioni/fn_run_automations_tx_id)                 | TX_ID                                              |
| [fn_run_automations_audit_update](/dbzero/dbops/funzioni/fn_run_automations_audit_update)   | AUDIT_UPDATE                                       |
| [fn_run_automations_storico_provision](/dbzero/dbops/funzioni/fn_run_automations_storico_provision) | STORICO_PROVISION (crea le tabelle di storico) |
| [fn_run_automations_storico](/dbzero/dbops/funzioni/fn_run_automations_storico)             | STORICO (monta il trigger dove la tabella di storico c'è) |
| [fn_run_automations_lock_columns](/dbzero/dbops/funzioni/fn_run_automations_lock_columns)   | LOCK_COLUMNS (converge: crea, rigenera, toglie)    |
| [fn_run_automations_date_validita](/dbzero/dbops/funzioni/fn_run_automations_date_validita) | DATE_VALIDITA                                      |
| [fn_run_automations_codice_maiuscolo](/dbzero/dbops/funzioni/fn_run_automations_codice_maiuscolo) | CODICE_MAIUSCOLO (converge: crea, rigenera, toglie) |
| [fn_run_automations_attivo](/dbzero/dbops/funzioni/fn_run_automations_attivo)               | ATTIVO                                             |
| [fn_run_automations_delete_block](/dbzero/dbops/funzioni/fn_run_automations_delete_block)   | DELETE_BLOCK (converge: crea, rigenera, toglie)    |
| [fn_run_automations_guard_utility](/dbzero/dbops/funzioni/fn_run_automations_guard_utility) | GUARD utility/tipo ruolo (converge: crea, rigenera, toglie) |
| [fn_run_automations_cleanup](/dbzero/dbops/funzioni/fn_run_automations_cleanup)             | CLEANUP                                            |
| [fn_run_automations_seed_primo_impianto](/dbzero/dbops/funzioni/fn_run_automations_seed_primo_impianto) | SEED_PRIMO_IMPIANTO (converge: crea, rigenera, toglie) |
| [fn_run_automations_padri_esistenti](/dbzero/dbops/funzioni/fn_run_automations_padri_esistenti) | PADRI_ESISTENTI (converge: crea, rigenera, toglie) |

Tutti i runner accettano gli stessi tre parametri — modo di esecuzione, schemi (NULL = l'ambito), `p_dry_run`:

* `true` — simula l'esecuzione e logga con stato `DRYRUN` (nessuna modifica)
* `false` — esegue realmente e logga con stato `OK` o `ERROR`

Nell'uso normale nessuno chiama i runner a mano: li chiamano le procedure dei processi `maintenance.proc_automations_*_job()`, dalla convergenza di ogni migrate e dai job pgAgent (§9). Per una simulazione si chiama il runner della regola che interessa, con `p_dry_run` vero.

### 1.5 Audit (cosa è successo)

Ogni azione del framework viene registrata in `dbops.audit_log` con:

* `status` — `DRYRUN`, `OK`, `ERROR`, `WARN` (un salto, per esempio un trigger già presente: l'azione `SKIP_EXISTS` sta in `params`)
* `rule_type` — quale regola
* `params` — dettagli strutturati (tabella, trigger, azione)
* `duration_ms` — tempo di esecuzione
* `sqlstate` / `error_context` — in caso di errore

La riga d'audit nasce sempre nella transazione dell'automazione: se la corsa si annulla, si annulla anche la riga. Ciò che deve sopravvivere a un errore lo scrive il registro degli errori; il perché è in [Messaggi di audit](/guide/messaggi-audit#una-riga-della-transazione).

---

## 2. Le regole: panoramica

Le regole si dividono in due gruppi per importanza e frequenza d'uso.

### Regole core

Sono le regole fondamentali, applicate a **tutte** (o quasi) le tabelle del sistema. Ogni progetto le usa fin dall'inizio.

| Regola                | Cosa fa                                                          | Scatta se la tabella ha…         | Trigger generato                |
| --------------------- | ---------------------------------------------------------------- | -------------------------------- | ------------------------------- |
| **TX_ID**             | Assegna un UUID di transazione a ogni riga inserita/modificata   | `tx_id uuid`                     | `BEFORE INSERT OR UPDATE`       |
| **AUDIT_UPDATE**      | Aggiorna i campi `data_update` e `user_update` a ogni modifica   | le due colonne di audit          | `BEFORE INSERT OR UPDATE`       |
| **STORICO**           | Salva uno snapshot del record prima di modificarlo o cancellarlo | la riga nel registro `config.storico_set_storicizza` e la tabella `storico.<tabella>` | `AFTER UPDATE OR DELETE`        |
| **STORICO_PROVISION** | Crea la tabella `storico.<tabella>` se non esiste                | la riga nel registro `config.storico_set_storicizza` | Nessun trigger (crea struttura) |

Le regole scattano sulla **presenza** delle colonne: una tabella che non le ha viene saltata, senza errore.

### Regole specializzate

Sono regole per casi specifici. Non tutte le tabelle le richiedono.

| Regola                       | Cosa fa                                                       | Quando serve                                           |
| ---------------------------- | ------------------------------------------------------------- | ------------------------------------------------------ |
| **LOCK_COLUMNS**             | Blocca la modifica di colonne critiche (es. `codice_interno`) | Tabelle con codici che non devono cambiare             |
| **ATTIVO**                   | Impedisce la disattivazione di un padre se ha figli FK attivi | Tabelle con soft-delete e relazioni padre/figlio       |
| **OVERLAP**                  | Previene sovrapposizioni temporali con vincoli EXCLUDE GiST   | Tabelle versionate con `valido_dal`/`valido_al`        |
| **DELETE_BLOCK**             | Blocca la DELETE su tabelle sensibili (porta di manutenzione) | Tabelle di configurazione critica (es. ruoli)          |
| **CLEANUP**                  | Calcola `cleanup_at` e purge dei record scaduti               | Tabelle con dati temporanei (log, sessioni)            |
| **GUARD utility/tipo_ruolo** | Verifica coerenza tra utility e tipo ruolo del soggetto       | Tabelle con colonne `utility_id` + `soggetto_ruolo_id` |
| **DATE_VALIDITA**            | Impedisce che `valido_al` preceda `valido_dal`, con un errore che l'operatore capisce | Ogni tabella con `valido_dal` + `valido_al`: basta la presenza delle due colonne |
| **CODICE_MAIUSCOLO**         | Salva il `codice` in maiuscolo e senza spazi ai bordi: l'unicità non distingue le maiuscole | Ogni tabella con la colonna `codice`, tranne le eccezioni dichiarate |
| **PADRI_ESISTENTI**          | Rifiuta una chiave che il padre non ha con `E_PADRE_INESISTENTE` e il campo, prima della FK | Ogni tabella con una FK monocolonna non differibile, tranne le eccezioni dichiarate |

---

## 3. Regole core – dettaglio

### 3.1 TX_ID (tracciabilità transazionale)

Ogni operazione di insert o update riceve un **UUID di transazione** (`tx_id`). Questo permette di collegare tutte le modifiche fatte nella stessa transazione, utile per debugging e audit.

**Come funziona:**

* Trigger `BEFORE INSERT OR UPDATE` che chiama `dbops.trgfn_tx_id_managed()`
* Il `tx_id` viene generato una volta per transazione e riutilizzato per tutte le righe toccate nella stessa transazione
* La colonna `tx_id` deve esistere sulla tabella (tipo UUID)

**Template naming:** `trg_{table}_gen_tx_id_ins_upd`

### 3.2 AUDIT_UPDATE (campi audit)

Ogni modifica a un record aggiorna automaticamente **chi** ha fatto la modifica e **quando**.

**Come funziona:**

* Trigger `BEFORE INSERT OR UPDATE` che chiama `script.trgfn_audit_data_user_generic()`
* Aggiorna `data_update` (timestamp) e `user_update` (utente corrente)
* Le colonne devono esistere sulla tabella, con questi nomi: sono fissi per contratto, e non si sostituiscono con un override

**Template naming:** `trg_{table}_audit_data_user_upd`

### 3.3 STORICO (storicizzazione)

Prima di ogni modifica che cambia il record, e di ogni cancellazione, il framework salva una **copia del record** nella tabella corrispondente dello schema `storico`. Un salvataggio che riscrive il record identico non ne lascia ([Storicizzazione delle tabelle](/guide/storicizzazione-tabelle)). Questo crea un audit trail completo e immutabile.

**Come funziona:**

* Trigger **unico** `AFTER UPDATE OR DELETE`, per riga, che chiama `script.trgfn_storico_generic(fk_col)`: la versione è la riga salvata, colonne generate comprese. Un montaggio della funzione in un'altra forma il runner lo smonta e lo rimonta `AFTER`, con lo stesso stato di accensione (`REMOUNT_TRIGGER_UD` nell'audit)
* Scrive su `storico.<stesso_nome_tabella>` (senza suffisso `_storico` e senza lo schema: tabelle omonime di schemi diversi condividono la tabella di storico e si distinguono per `origine_schema`)
* Lo snapshot del record viene salvato in un campo JSONB
* Si monta solo sulle tabelle **registrate** in `config.storico_set_storicizza` dove la tabella di storico **esiste già**, e la colonna verso la madre è `<tabella>_id` (override `STORICO_FK`); se manca, il runner si ferma con `E_STORICO_FK_COL_ASSENTE`
* **Converge nei due sensi**: da una tabella fuori dal registro il runner **smonta** il trigger, riconoscendolo dalla funzione e non dal nome, e lo scrive nell'audit (`DROP_TRIGGER_UD`). La tabella di storico resta
* Quali tabelle sono nel registro, con quale classe e perché, è nella guida [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle#il-registro-quali-tabelle-si-storicizzano)

**Template naming:** `trg_{table}_z90_storico_upd_dlt`

**Nota**: l'infisso `_z90_` garantisce che questo trigger venga eseguito **per ultimo** (fase finale), dopo tutti gli altri trigger sulla tabella.

> ⚠️ **La forma del nome è `trg_<tabella>_z90_storico_upd_dlt`.** Nel database non esiste **nessun** trigger che cominci per `trgx_`: chi lo trova in un documento — o in un vecchio appunto — sta leggendo un nome che non è mai esistito.

### 3.4 STORICO_PROVISION (creazione tabelle storico)

Complementare a STORICO: crea automaticamente la tabella `storico.<tabella>` se non esiste, con la struttura standard:

* FK verso la PK della tabella padre
* Campo `snapshot` JSONB con il contenuto del record
* Campi `change_type`, `tipo_operazione`, metadati

* Campi `origine_schema` e `scope_emittente_fiscale_id`: l'azienda emittente **congelata** al momento della fotografia

**Parametro opzionale:** `create_gin_index` — se `true`, crea un indice GIN sul campo `snapshot` per ricerche rapide nel JSON.

**Si applica** solo alle tabelle registrate in `config.storico_set_storicizza`: senza la riga, la tabella non riceve né la tabella di storico né, di conseguenza, il trigger. Il registro è un seed dichiarato (il suo CSV in `80_data`), non una colonna della tabella: è uno dei registri del §2, «ciò che la struttura non dice».

⛔ **Ogni tabella storicizzata dichiara il suo scope** in `dbops.storico_scope_policy` (CSV `80_data/sql/dbops/storico_scope_policy.csv`): da dove si prende l'azienda emittente da congelare (`EF`, `SR`, `PADRE`, `BA`, `COPPIA`) oppure `NESSUNO` con la ragione. La tabella di storico nasce già armata secondo quella riga; se la riga manca, il presidio `db/pgtap/dbops/test-storico-scope-policy-v1.sql` è rosso. I modi sono spiegati nella scheda [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy).

**Guard**: i runner STORICO e STORICO_PROVISION **non processano** tabelle nello schema `storico` (per evitare ricorsione).

⚠️ **L'ordine conta**: STORICO trova la tabella solo dopo che STORICO_PROVISION l'ha creata. Nella convergenza del rilascio l'ordine è garantito; nei giri notturni no (§9).

---

## 4. Regole specializzate – dettaglio

### 4.1 LOCK_COLUMNS (blocco colonne critiche)

Alcune colonne non devono essere modificate dopo la creazione del record (es. `codice_interno`). Questa automazione genera un trigger che **impedisce la modifica** di queste colonne.

**Come funziona:**

* Trigger `BEFORE UPDATE OF <colonne>` che chiama `script.trgfn_lock_columns(...)`, col nome
  `trg_<tabella>_a03_lock_columns_upd`
* ⭐ **L'immutabilità parla per prima.** La fase `a03` è quella di ciò che non si tocca mai (vedi
  [linee guida trigger](/linee-guida-trigger)): il lock gira dopo la forma del valore (`a01`, il
  codice in maiuscolo compreso) e prima di ogni guard di stato (`a05`), della chiave inesistente
  (`a09`) e della validità del valore nuovo (`a10`). Su una colonna che non si cambia l'operatore
  legge «non si cambia», non che il valore nuovo era sbagliato; e la stessa sigla riscritta in
  minuscolo non è un cambio, perché il lock la confronta già normalizzata
* La colonna `codice_interno` è **implicita**: se esiste sulla tabella, viene sempre inclusa
* Colonne extra si configurano in `dbops.automation_lock_columns`
* Se una colonna configurata non esiste fisicamente sulla tabella, il runner la ignora
* Il runner **converge**: a ogni giro porta il lock vivo a quello che il registro dichiara (crea, rigenera, toglie). Una colonna disattivata nel registro (`enabled = false`) si toglie da sola
* La regola `LOCK_COLUMNS` governa la tabella: spenta o cancellata, i lock della tabella si tolgono; se la copre solo una regola di un altro `exec_mode`, il giro non la tocca
* Il form legge il lock **vivo**, non il registro: [dbops.vw_non_editable_fields](/dbzero/dbops/views/vw_non_editable_fields) elenca le colonne che un trigger di lock blocca davvero, `codice_interno` compreso
* ⭐ **Il lucchetto di una riga ha una sede sola**: [dbops.fn_lucchetto_colonne_origine](/dbzero/dbops/funzioni/fn_lucchetto_colonne_origine) unisce il lock vivo e le regole condizionali di [dbops.lock_columns_conditional](/dbzero/dbops/tabelle/lock_columns_conditional) che valgono per quella riga (una colonna ferma solo quando la sua condizione è vera), e di ogni colonna dice l'**origine**: il lock vivo, col codice d'errore che il suo trigger solleva, oppure la regola. [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) ne dà il solo elenco. La leggono il form ([dbops.fn_non_editable_fields](/dbzero/dbops/funzioni/fn_non_editable_fields)) e le capability dei documenti: per tutti e due una colonna ferma è la stessa. Senza una riga, la domanda sullo stato o sulla tabella, una regola condizionale accesa conta come ferma: l'errore va dalla parte sicura. Una condizione legge e non scrive, e chiama solo funzioni che non scrivono; lo presidia un pgTAP, perché PostgreSQL non lo impedisce
* L'origine conta dove un gesto tocca **più righe insieme**. Il lock vivo ferma la colonna su tutte, e il gesto si rifiuta per intero; una regola ferma una riga sola, che si salta e si conta. Così fa la promessa di consegna delle righe d'ordine ([script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata), l'aggiornamento delle date in blocco in [Gestione ordini](/guide/gestione-ordini) §3.5). Per lo stesso motivo, sull'ordine intero quella check chiede il solo lock vivo: una regola di riga non spegne l'azione in blocco
* ⛔ Un lock di colonna **non si scrive a mano**: si dichiara nel registro. Se un trigger vivo blocca una colonna che il registro non nomina, il runner si ferma e la nomina
* ⭐ **Una colonna che è identità ha un codice suo.** Una FK di appartenenza che non può cambiare senza lasciare incoerenti i figli e le righe di registro si dichiara qui, non in un ramo del guard (vedi [linee guida trigger](/linee-guida-trigger)). La riga nuova del registro nomina un codice di classe `CONFLITTO_STATO` la cui frase nomina l'entità e dice che cosa fare al posto del cambio; non nomina mai un codice che in `codici_errore.csv` ha `obsoleto_dal`
* ⚠️ **L'eccezione: una tabella fuori dall'ambito.** Lì il runner non arriva, e se la tabella non deve entrare nell'ambito (porterebbe con sé tutte le altre automazioni) il lock lo monta una migrazione, con il nome del template della regola `LOCK_COLUMNS` e gli argomenti che monterebbe il runner. Il registro lo dichiara comunque: una riga attiva per ogni colonna, con il codice errore. Un presidio pretende che le due metà coincidano — nessun lock fuori dall'ambito senza la sua riga, nessuna riga attiva fuori dall'ambito senza il suo lock. Il caso di oggi è il `codice` di [dbops.domini_task](/dbzero/dbops/tabelle/domini_task); la regola completa sta nella pagina di [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns)

Il comportamento completo, con le azioni e il caso in cui si ferma, sta nella pagina di
[fn_run_automations_lock_columns](/dbzero/dbops/funzioni/fn_run_automations_lock_columns).

### 4.2 ATTIVO (soft-delete: blocco sul padre, requisito sul figlio)

Molte tabelle hanno una colonna `attivo` per il soft-delete (disattivare un record invece di cancellarlo). L'automazione ATTIVO garantisce la **coerenza tra padre e figli** in due direzioni: un padre non si spegne se ha figli collegati, e un figlio non si attacca a un padre spento.

**Regola applicata:**

* La disattivazione (`attivo = false`) di un record **padre** è consentita **solo se non ha figli attivi** collegati; se la figlia non ha la colonna `attivo`, conta qualunque figlio
* Un figlio **attivo** non si inserisce né si sposta su un padre con `attivo = false`
* **Nessuna cascata automatica** sui figli
* La regola si applica solo se il padre possiede la colonna `attivo`
* Il tipo di azione della FK (`RESTRICT`, `NO ACTION`, `CASCADE`…) non conta: il motore non lo guarda
* Solo FK a **una colonna**: le FK composte restano fuori. Il nome della colonna non conta: una FK verso l'`id` del padre e una verso un suo codice (`codice_interno`, `codice_iso`, una chiave naturale) si legano allo stesso modo, con la colonna del padre che la FK referenzia davvero. Chi non si lega sta fra le **eccezioni** (sotto)
* Su una tabella partizionata la FK si decide sulla **radice**: il require della radice PostgreSQL lo copia su ogni partizione, anche su quelle future, e il block conta le righe di tutte. Un'eccezione sulla radice vale per tutte le partizioni

**Trigger generati:**

| Dove   | Evento                         | Funzione                                         | Nome                                                   |
| ------ | ------------------------------ | ------------------------------------------------ | ------------------------------------------------------ |
| PADRE  | `BEFORE UPDATE OF attivo`      | `dbops.trgfn_prevent_deactivate_if_children(...)` | `trg_{parent}_a10_{child}_block_deact_upd_…`           |
| FIGLIO | constraint trigger `AFTER INSERT OR UPDATE OF <colonna FK>` (e della colonna `attivo` del figlio, se c'è), differito al commit | `dbops.trgfn_child_requires_active_parent(...)`  | `trg_{child}_a10_{parent}_require_attivo_ins_upd_…`    |

Il suffisso finale è un hash corto della FK, aggiunto di norma solo quando il nome supererebbe i 63 caratteri. Il template nomina le tabelle senza schema e non nomina la colonna, quindi due FK possono dare lo stesso nome sulla stessa tabella: la stessa figlia con più FK verso padri con lo stesso nome di tabella (anche lo stesso padre due volte), o figlie con lo stesso nome di tabella in due schemi verso lo stesso padre (per esempio `vendite.ordini` e `acquisti.ordini` verso `config.sorgenti`). In quei casi il motore mette **sempre** l'hash, e ogni FK ha il suo trigger. Un trigger si riconosce dagli argomenti, cioè dalla FK che difende; uno vivo col nome diverso da quello atteso si rigenera (con `reconcile_on_change`) (vedi [dbops.fn_run_automations_attivo](/dbzero/dbops/funzioni/fn_run_automations_attivo)).

**Effetto:** se `OLD.attivo = true` e `NEW.attivo = false` e il padre ha figli attivi → operazione **bloccata con errore**; un figlio attivo che punta a un padre spento → **rifiutato** al commit.

**I rifiuti, e a chi parlano.** Il block solleva `E_ATTIVO_BLOCK_SI_RITIRA` quando il padre ha il ritiro (`obsoleto_dal`): una voce che altre righe nominano non si spegne, si ritira con una data. Senza ritiro solleva `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` (figli da spegnere) o `E_ATTIVO_BLOCK_CHILDREN_EXIST` (figli da togliere, se la figlia non ha `attivo`); il require `E_ATTIVO_PADRE_NON_ATTIVO`, e `E_PADRE_INESISTENTE` quando la chiave non riferisce nessuna riga (dal require succede solo su un montaggio a mano su una chiave polimorfa: dove c'è una FK, la chiave inesistente la dice prima PADRI_ESISTENTI, §4.10). Sono codici per l'operatore, e la frase non nomina tabelle: a un operatore `anagrafiche.risorse_umane` non dice niente, e su un portale o uno shop è un'informazione sulla struttura del database. Quale riga è in causa lo dice il **bersaglio** (tipo e id), che il require mette sul padre spento quando il catalogo dei tipi ne dichiara la tabella (`script.fn_bersaglio_di_riga`); padre, figlia, colonna e valore restano nel contesto del registro errori, per chi ripara il dato. Un trigger montato male parla a chi l'ha montato: `E_ATTIVO_BLOCK_ARGS` e `E_ATTIVO_BLOCK_FKCOL_NOT_FOUND` per il block, `E_TRIGGER_ARGOMENTI_INVALIDI` per il require.

**⭐ Padre e figli si guardano con gli occhi del proprietario.** Che un padre sia spento, o ancora usato, non dipende da chi guarda: le due funzioni trigger leggono il padre ([`dbops.fn_trigger_padre_stato`](/dbzero/dbops/funzioni/fn_trigger_padre_stato)) e cercano i figli ([`dbops.fn_trigger_figlie_presenti`](/dbzero/dbops/funzioni/fn_trigger_figlie_presenti)) fuori dalla row level security. Un catalogo visibile a tutti non si spegne se lo usa un'altra azienda, e un require differito si chiude allo stesso modo qualunque sia il contesto al commit. Le due letture rispondono solo per trigger montati su tabelle del proprietario del database: gli argomenti li hanno scritti le migrazioni.

**Gli argomenti** sono cinque per entrambi, tutti obbligatori, nella grammatica di [`dbops.fn_trigger_attivo_argomenti`](/dbzero/dbops/funzioni/fn_trigger_attivo_argomenti): la usano i trigger, le due letture e chi rilegge i montaggi (orfani, eccezioni). Un require scritto a mano segue la stessa grammatica.

**Le eccezioni: quando padre e figlio NON si legano sull'attivo.** Ci sono coppie in cui `attivo` sul padre e `attivo` sul figlio rispondono a due domande diverse, e legarle rende impossibile uno stato legittimo. Si dichiarano in [`dbops.automazione_attivo_eccezioni`](/dbzero/dbops/tabelle/automazione_attivo_eccezioni), una FK per riga col suo motivo (seed da `80_data`, CSV `dbops/automazione_attivo_eccezioni.csv`). Per quelle FK il motore non genera né il block né il require, e in testa a ogni giro chiama [`dbops.fn_ritira_attivo_eccezioni`](/dbzero/dbops/funzioni/fn_ritira_attivo_eccezioni), che toglie i trigger già generati riconoscendoli per **funzione e argomenti** (il nome può portare un hash, oltre i 63 caratteri). Il presidio è `db/pgtap/dbops/test-automazione-attivo-eccezioni-v1.sql`.

| Figlia · FK | Perché |
| --- | --- |
| `config.profili_accesso_bindings.identita_digitale_id` | **porta e profili**: la veste attiva dice se la porta è aperta, il binding cosa si può fare una volta dentro. La veste OPERATORE nasce spenta (regola unica dell'invito) e deve poter avere i suoi profili prima di essere accesa; i lettori dei permessi chiedono già entrambe le cose |
| `vendite.fatture_stampa_coda.tipo_documento_output_id` | la coda di stampa è un **outbox**: il worker aggiorna la riga a ogni passaggio, e il require scatterebbe su ogni aggiornamento; con un tipo di documento spento si fermerebbe il lotto intero, e il block impedirebbe di spegnere un tipo finché una riga storica lo nomina. Se un tipo può stampare lo decide la risoluzione del modello al drenaggio |
| `catalogo.articoli_uom_operativa.articolo_id` e `.uom_id` | la mappatura di un'unità operativa è **storia**: si chiude con `valido_al` e dal primo giorno in vigore non si spegne più. Col block un articolo o un'unità che hanno avuto una mappatura non si spegnerebbero mai; l'articolo si spegne e si riaccende con le sue mappature intatte |
| `catalogo.unita_misura_conversioni.uom_from_id` e `.uom_to_id` | la conversione generale è storia allo stesso modo: un'unità che ha avuto una conversione non si spegnerebbe mai |
| `vendite.ddt.vettore_soggetto_ruolo_id` | la bolla è **storia**: nomina il vettore che ha portato la merce. Senza `attivo` sulla bolla il block conterebbe ogni bolla, e un vettore che ne ha portata una non si spegnerebbe mai. Che il vettore sia acceso quando la bolla lo sceglie lo dice un guard del documento |
| `vendite.event_log.emittente_soggetto_ruolo_id` | il registro degli eventi è **storia**, append-only: nomina l'azienda in cui l'evento è successo. Col block un'azienda che ha registrato un evento non si spegnerebbe più; col require l'evento di una correzione su un'azienda spenta non si scriverebbe |
| `vendite.recuperi_numeri.emittente_soggetto_ruolo_id` e `.registro_id`, `vendite.recuperi_numeri_fatture.registro_id` | la traccia dei recuperi di numeri è **storia**, in sola aggiunta e senza scadenza: nomina l'azienda e il registro su cui un recupero è avvenuto. Col block un'azienda o un registro che hanno avuto un recupero non si spegnerebbero più; col require il recupero su un registro spento nel frattempo non lascerebbe la sua traccia |
| `vendite.correzioni_fatture.emittente_soggetto_ruolo_id` | la traccia delle correzioni di fattura è **storia**: nomina l'azienda della fattura corretta. Col block un'azienda che ha corretto una fattura non si spegnerebbe più; col require la chiusura su un'azienda spenta nel frattempo non passerebbe |
| `anagrafiche.contatti`, `.dati_societari`, `.indirizzi_soggetti`, `.soggetti_conti_bancari` · `soggetto_id` | sono **parti** del soggetto, non entità che dipendono da lui, come le righe di composizione di `ui`: senza `attivo` il block conterebbe ogni riga, e un soggetto che ha sempre un contatto e gli indirizzi della sua natura non si spegnerebbe mai. Il soggetto spento le tiene, e restano modificabili |
| `anagrafiche.soggetti_ruoli.soggetto_id` · **solo blocco** | il ruolo non ha `attivo`, e un ruolo nominato da un documento non si cancella: col block il soggetto non si spegnerebbe mai. Lo spegnimento lo ferma il ruolo **acceso**, con un guard del soggetto che legge `anagrafiche.vw_soggetti_ruoli_stato`; il require resta, perché un ruolo nasce solo su un soggetto acceso |
| `magazzino.note_asset.target_id`, `magazzino.note_evento_asset.target_id` · **solo blocco** | una nota **annota**, non usa: senza `attivo` sulla nota il block conterebbe ogni nota, e un asset o un evento annotato non si spegnerebbe più. Il require resta: una nota nuova nasce solo su un asset o un evento acceso |

**Chi si lega lo dice una funzione sola.** [`dbops.fn_attivo_fk_esclusa`](/dbzero/dbops/funzioni/fn_attivo_fk_esclusa) risponde per il motore, che non genera le FK escluse, e per il ritiro, che ne toglie i trigger già generati: esclusa è una FK fra le eccezioni, o una FK che una partizione eredita dalla sua radice. Un'eccezione `solo_blocco` risponde `ECCEZIONE_SOLO_BLOCCO`: il motore genera il require e non il block, il ritiro toglie il block e lascia il require. Il ritiro non tocca le copie che PostgreSQL fa sulle partizioni del trigger della radice: le governa la radice. Ogni altra FK del perimetro si lega, qualunque sia il nome della colonna: un legame dimenticato non esiste, al più un'eccezione da scrivere. Lo presidia `db/pgtap/dbops/test-automazione-attivo-senza-filtro-nome-v1.sql`, che guarda tutte le FK del perimetro e prova la regola su tabelle costruite dal test.

| Figlia · FK | Perché |
| --- | --- |
| `anagrafiche.emittenti_fiscali.regime_fiscale_rf`, `anagrafiche.fornitori.regime_fiscale_rf` | un **regime fiscale spento non si assegna**, e uno in uso non si spegne. Le due FK puntano a `config.regimi_fiscali(codice_interno)`. Contano i ruoli accesi: un emittente o un fornitore spento tiene il suo regime, ma non si riaccende finché non ne ha uno acceso |

⚠️ **Una figlia senza `attivo` che è una parte del padre va fra le eccezioni.** Senza `attivo` sulla figlia il block conta **ogni** sua riga. Se la figlia è composizione del padre (righe di composizione, pivot, preferenze) il padre non si spegnerebbe mai: quella FK si dichiara qui. Il guard resta fra due entità che hanno entrambe `attivo`.

⚠️ **Aggiungere o ripuntare una FK verso un padre con `attivo` monta un guard che nessuno ha scritto.** Prima si cercano due cose. Un guard scritto a mano sulla stessa coppia: i due convivono, parla quello col nome minore, e quello a mano può diventare irraggiungibile senza che il comportamento cambi — si decide subito chi tiene la parola, e se deve restare quello a mano la FK si dichiara fra le eccezioni. Una `fn_check_*_disattivabile` del padre che elenca le figlie a mano: la figlia nuova è un motivo nuovo, e la check, il suo pgTAP e la chiave del motivo per il frontend vanno nello stesso lotto della FK.

**Gli orfani: quando la figlia non c'è più.** Il trigger nomina la figlia per testo, e PostgreSQL non lo collega alla tabella: eliminare la figlia toglie la FK ma lascia il block sul padre, che da quel momento rifiuta ogni disattivazione (`E_ATTIVO_BLOCK_FKCOL_NOT_FOUND`). Non serve ricordarsene quando si elimina una tabella: in testa a ogni giro il motore chiama anche [`dbops.fn_ritira_attivo_orfani`](/dbzero/dbops/funzioni/fn_ritira_attivo_orfani), che toglie i trigger ATTIVO che nominano una tabella o una colonna che non esiste più. Orfano vuol dire **nome morto**, non «FK assente»: i require scritti a mano su chiavi polimorfe non hanno FK e restano. L'elenco lo dà [`dbops.fn_trigger_attivo_orfani`](/dbzero/dbops/funzioni/fn_trigger_attivo_orfani); il presidio è `db/pgtap/dbops/test-trigger-attivo-orfani-v1.sql`.

### 4.3 OVERLAP (anti-sovrapposizione temporale)

Per tabelle **versionate** (con colonne `valido_dal`/`valido_al` o `valid_from`/`valid_to`), questa automazione crea vincoli `EXCLUDE GiST` che impediscono sovrapposizioni temporali sulle stesse chiavi logiche.

**Componenti:**

* **Config**: `dbops.automazione_overlap` — definisce chiavi logiche (`key_columns` + `key_expressions`, due elenchi di testi), colonne periodo, flag `active` e (opzionale) `where_predicate` per vincoli parziali
* **Righe**: stanno nel CSV `80_data/sql/dbops/automazione_overlap.csv`, ricaricato a ogni migrate come gli altri registri delle automazioni. Un vincolo che nasce o cambia forma si dichiara lì, a mano: è l'unica sorgente del registro, non c'è una rilevazione automatica dallo schema. Le due chiavi si scrivono come elenchi in formato JSON, e il registro rifiuta un valore di forma diversa (vedi [dbops.automazione_overlap](/dbzero/dbops/tabelle/automazione_overlap))
* **Apply**: `dbops.fn_apply_automazione_overlap()` — crea i vincoli EXCLUDE (totali o parziali)
* **Runner schedulato**: `maintenance.proc_automations_overlap_job()` + job pgAgent `automations_overlap` (ogni giorno alle 21:00) — esegue l'apply periodicamente
* **Nome del vincolo**: quello della riga o il template `ex_<tabella>_no_overlap`, risolti da [dbops.fn_nome_oggetto_dichiarato](/dbzero/dbops/funzioni/fn_nome_oggetto_dichiarato)

**Vincoli parziali (`where_predicate`):** il framework
supporta anche EXCLUDE **parziali**, cioè con una clausola `WHERE` (es. "niente
sovrapposizioni **solo tra le righe attive**"). Basta valorizzare la colonna
`where_predicate` in config (es. `attivo IS TRUE`, `stato = 'ATTIVA'`, oppure una
colonna booleana/generata come `partecipa_overlap_snapshot` su `vendite.contratti`,
che combina `NOT abortito AND NOT draft` → esclusività solo all'attivazione);
`NULL` = vincolo totale come prima.

**Chiavi su espressione (`key_expressions`):** oltre alle colonne semplici
(`key_columns`), una chiave può essere un'espressione (es.
`COALESCE(classe_utenza_id, -1)` per trattare i NULL come uguali). Si valorizza la
colonna `key_expressions`; le due liste si combinano nella chiave del constraint,
prima le colonne e poi le espressioni, ciascuna nell'ordine in cui è scritta.

> ⚠️ `where_predicate` e `key_expressions` sono **frammenti DDL di fiducia**:
> iniettati as-is nel constraint (espressioni, non quotabili). Vanno scritti **solo
> da un DBA**, mai da input applicativo/utente.

**Schedulazione e auto-guarigione:** l'apply non gira solo al setup ma ogni notte
(job `automations_overlap`). Essendo idempotente, a regime non fa nulla; ma se un
EXCLUDE viene droppato per errore (es. da un refactor), la passata notturna lo
**ricrea**. È la difesa contro le regressioni silenziose.

**Note operative:**

* Se `key_columns` non è valorizzato, il vincolo non viene creato; se una sua colonna non esiste, la regola si salta (`KEY_COLUMN_MISSING`) invece di nascere con una chiave più corta
* Per chiavi UUID è richiesta l'estensione `btree_gist`
* Le tabelle non versionate restano `active=false`
* L'apply è idempotente: la regola è applicata se la tabella ha **il suo** vincolo, col nome della riga, o un `UNIQUE … WITHOUT OVERLAPS` sul periodo. Un altro `EXCLUDE` della tabella non conta. **Cambiare** un
  `where_predicate` richiede prima di togliere il vincolo vecchio (il framework non fa `ALTER`)
* ⭐ Un difetto ferma la regola, non il giro: righe già sovrapposte (`DATI_SOVRAPPOSTI`, con la prima coppia in conflitto nell'audit) o un nome già preso (`NOME_OCCUPATO`) lasciano la tabella senza vincolo e un `WARN`, e le altre regole ricevono il loro
* ⚠️ Spegnere una regola **non** toglie il suo vincolo: togliere un vincolo d'integrità è una decisione, e la prende chi spegne la riga nel CSV, con un DROP CONSTRAINT esplicito, e il presidio del vincolo la ricorda finché non è presa

Il comportamento completo, con tutti i salti, sta nella pagina di
[fn_apply_automazione_overlap](/dbzero/dbops/funzioni/fn_apply_automazione_overlap).

### 4.4 DELETE_BLOCK (blocco DELETE con GUC)

Per tabelle sensibili (es. tabelle ruoli, configurazioni critiche) dove la DELETE deve essere **bloccata per default** e consentita solo tramite bypass esplicito.

**Come funziona:**

* Config in `dbops.automation_delete_block` con schema, tabella, chiave GUC e flag `enabled`
* Trigger `BEFORE DELETE` per riga su `script.trgfn_delete_block_by_guc(guc_key)` — blocca la DELETE a meno che la sua porta di manutenzione non sia aperta: la GUC specificata accesa **e** la sessione del migratore (§«Le porte di manutenzione»). Per l'applicazione il blocco resta chiuso anche con la GUC accesa. ⭐ `BEFORE` perché il rifiuto arrivi prima delle cascate delle FK e dei guard dei figli
* Runner `dbops.fn_run_automations_delete_block()`, nella convergenza del rilascio e nel giro notturno `automations_delete_block` (§9). **Converge**: crea il blocco dove manca, lo rigenera se non è quello dichiarato (nome, momento, GUC), lo toglie se la riga è spenta
* ⛔ Per togliere un blocco si **spegne** la riga (`enabled = false`), non la si cancella: un blocco vivo su una tabella che il registro non nomina ferma il runner, che lo nomina
* ⛔ **Fuori dall'ambito non c'è eccezione**, a differenza dei lock di colonna (§4.1): il runner non ci arriva e il blocco non si monta a mano. Una tabella da proteggere entra nell'ambito; finché non c'entra, la sua riga resta spenta. Il presidio (`test-delete-block-convergenza-v1`) guarda le due metà: nessun blocco vivo e nessuna riga attiva su una tabella fuori dall'ambito
* Il blocco vivo si riconosce dalla funzione e dal suo argomento, non dal nome: il confronto sta in [dbops.fn_delete_block_divergenze](/dbzero/dbops/funzioni/fn_delete_block_divergenze)

Il comportamento completo sta nella pagina di
[fn_run_automations_delete_block](/dbzero/dbops/funzioni/fn_run_automations_delete_block).

### 4.5 CLEANUP (pulizia record scaduti)

Per tabelle con dati temporanei che devono essere rimossi dopo un certo periodo (log, sessioni, cache).

**Due regole in `automation_rules_tbl`:**

* `CLEANUP_AT` — calcola `cleanup_at` con un TTL fisso a partire da un timestamp base
* `CLEANUP_PURGE` — elimina i record scaduti (in batch)

**Parametri JSON, un elenco chiuso:**

* `CLEANUP_AT`: `ttl_days` (obbligatorio), `base_ts_column`, `apply_on_update`
* `CLEANUP_PURGE`: `batch_limit`

Il vincolo del registro rifiuta qualunque altra chiave. La colonna della scadenza non è un
parametro: si chiama sempre `cleanup_at`, come le colonne di audit hanno sempre lo stesso nome.

**Una regola sola per tabella.** Delle regole `CLEANUP_AT` che coprono una tabella ne vale una,
la più specifica: la regola dichiarata sulla tabella vince sulla generica, che vale solo dove non
c'è altro. La sceglie [dbops.fn_cleanup_at_regola](/dbzero/dbops/funzioni/fn_cleanup_at_regola), e
la leggono tutti quelli che scrivono la scadenza: il giro di pulizia sul pregresso, il trigger alla
nascita sui registri, il login sulle tabelle dei tentativi. Una riga riceve la stessa scadenza
chiunque la scriva.

⚠️ **`base_ts_column` si dichiara solo dove serve.** È una proprietà **per
tabella**, mentre `params` è **per riga di regola**: sulla riga `*all`/`*all` un
valore unico sarebbe sbagliato per costruzione. Se manca, il motore la deduce a
catena (`data_insert` → `executed_at` → `occurred_at` → `created_at`) e, se non
trova nulla, la tabella **non scade** (il giro lo segnala con un audit `WARN`,
`skip_reason = MISSING_BASE_TS_COLUMN`).
⭐ L'eccezione oggi è **`vendite.event_log`** (`base_ts_column: "event_time"`):
quella tabella ha sia `data_insert` sia `event_time`, e la scadenza si conta dal
secondo; la catena prenderebbe il primo.

**Base vuota, nessuna scadenza.** Una riga con la colonna base vuota non riceve
scadenza, né alla nascita né dal giro: la riceve quando la base c'è.

⭐ **E le altre regole dichiarano poco o niente, di proposito**:

| Regola                  | `params`                        | Perché                                   |
| ----------------------- | ------------------------------- | ---------------------------------------- |
| `ATTIVO`                | `{"reconcile_on_change": true}` | è l'**unica** chiave che il motore legge |
| `STORICO`               | `{}`                            | il motore non legge nessuna chiave       |
| `TX_ID`, `LOCK_COLUMNS` | `{}`                            | idem                                     |

⛔ **Regola di casa, e costa poco rispettarla:** in `params` si dichiara ciò che
il motore **legge davvero**, né più né meno. È il difetto trovato due volte: la
riga `ATTIVO` dichiarava **cinque** chiavi che nessuno leggeva e **nascondeva**
l'unica letta, `STORICO` ne dichiarava una mai letta e ne leggeva una mai
dichiarata. Una
chiave dichiarata e non letta è **una leva finta**: prima o poi qualcuno la
gira. Una letta e non dichiarata è peggio — non si scopre affatto.
⇒ La misura si fa sulla **lettura**, non sulla parola:
`regexp_matches(prosrc, 'params\s*->>?\s*''([a-z_]+)''','g')`.

⭐ **Un registro che scade nasce con quattro pezzi, nello stesso giro**: la colonna `cleanup_at` (nullable: vuota vuol dire «non scade»), la regola `CLEANUP_AT` col suo termine e, dove serve, `base_ts_column`, il trigger alla nascita [`dbops.trgfn_cleanup_at_alla_nascita`](/dbzero/dbops/funzioni/trgfn_cleanup_at_alla_nascita) in fase `m50`, e nel guard sul `DELETE` il ramo che lascia passare la riga scaduta. ⛔ Un guard che rifiuta **una** riga ferma la pulizia dell'**intera** tabella: il giro la salta e prosegue (§8), e senza quel ramo la tabella non cala mai.

⭐ **Una tabella di lavoro che scade secondo lo stato** non monta il trigger alla nascita. È il caso delle domande d'iscrizione ([anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni)): la domanda in attesa scade col suo token, che non è una colonna della riga, quella confermata o rifiutata N giorni dopo l'esito, quella in richiesta all'operatore mai. La regola `CLEANUP_AT` della tabella ha per base la data dell'esito, vuota finché la domanda non è decisa, così il giro non dà una scadenza a chi aspetta. La scadenza della domanda in attesa la scrivono i verbi, e il trigger alla nascita la sovrascriverebbe (calcola sempre dalla base). Un `CHECK` della tabella lega la scadenza allo stato: c'è sempre sulla domanda in attesa e manca su quella in richiesta.

⭐ **Un registro di freno scade quando smette di contare, non prima.** Una riga che ricorda i tentativi di una provenienza serve finché la sua finestra è aperta o il suo freno dura; se la regola `CLEANUP_AT` le desse solo il termine (ultimo evento + `ttl_days`) e finestra o blocco sono parametri senza tetto, il giro la toglierebbe mentre conta ancora, e la provenienza ripartirebbe da zero. Il verbo che scrive il passo del freno porta quindi la scadenza alla **più lontana** fra ultimo evento + termine, fine della finestra e fine del freno; il trigger alla nascita resta, e dà la base a chi scrive la riga altrimenti. Lo fa la domanda d'iscrizione (`config.iscrizioni_provenienze`); ⚠️ i registri del login (`credenziali_provenienze`, `nomi_tentati_provenienze`) hanno ancora il solo termine di un giorno contro `login_blocco_minuti`.

**Esclusioni:** `dbops.automation_cleanup_exclusions`. Una tabella esclusa non riceve scadenze —
né dal giro né dal trigger alla nascita — e non perde righe. Il dettaglio sta nella pagina della
tabella.

### 4.6 GUARD utility/tipo_ruolo

Per tabelle che espongono sia una colonna utility (`utility_id`) sia una colonna del soggetto-ruolo, con o senza prefisso (`emittente_soggetto_ruolo_id`, `soggetto_ruolo_id`): il guard è generico, e la colonna la dichiara il registro. Il trigger verifica che il tipo di ruolo del soggetto sia coerente con la utility indicata, consultando la matrice `config.utilities_tipi_ruolo`.

**Componenti:**

* Config: [dbops.automazione_guard_utility_tipo_ruolo](/dbzero/dbops/tabelle/automazione_guard_utility_tipo_ruolo) — mirror del CSV `80_data/sql/dbops/automazione_guard_utility_tipo_ruolo.csv`: una tabella entra o esce dal CSV, opt-in esplicito
* Diagnosi: `dbops.fn_seed_automazione_guard_utility_tipo_ruolo()` — nonostante il nome **non scrive** nel catalogo: elenca in un `NOTICE` le tabelle che qualificano e mancano dal CSV (la chiama il primo giro di `ci_apply`)
* Runner: [dbops.fn_run_automations_guard_utility](/dbzero/dbops/funzioni/fn_run_automations_guard_utility), col processo `automations_guard_utility` (nella convergenza del rilascio e ogni sera alle 21:10, §9). **Converge** come DELETE_BLOCK: crea, rigenera, toglie il guard di una riga spenta, segnala con un `WARN` una colonna che non esiste, e si ferma su un guard che il registro non nomina
* Porta storica: `dbops.fn_apply_automazione_guard_utility_tipo_ruolo()` — chiama il runner; resta perché la chiama il primo giro di `ci_apply`
* Trigger function: `script.trgfn_guard_utility_tipo_ruolo_by_cols()`, montata `BEFORE INSERT OR UPDATE OF` le due colonne

**Comportamento:** il tipo di ruolo tratta l'utility solo se la matrice lo ammette con una riga accesa e valida oggi. Un'utility senza righe non è ammessa per nessuno (`E_UTILITY_RUOLO_NON_AMMESSO`): è la stessa lettura della tendina delle utility di un billing account. La matrice ha un seed di primo impianto per ogni utility del catalogo (§4.9).

### 4.7 DATE_VALIDITA (la regola del periodo)

Dove una riga ha un periodo — `valido_dal` e `valido_al` — il periodo non si
capovolge: la data di fine non precede quella di inizio. Questa automazione
monta su **ogni** tabella che porta le due colonne un guard che lo verifica e,
se non è così, risponde con `E_DATA_AL_MINORE_DAL` e accende il campo
`valido_al`.

**Perché serve un guard, se ci sono già i vincoli.** Sulle tabelle con la
colonna `validita` generata, PostgreSQL calcola quella colonna *prima* dei
`CHECK`, e con le date invertite a rifiutare era il calcolo dell'intervallo, con
una frase tecnica. Il guard è un `BEFORE ROW`, e i `BEFORE` girano prima del
calcolo: parla lui. I `CHECK` sulle date restano come ultima difesa.

**Come funziona:**

* la regola è della **coppia di colonne**, non della tabella: non c'è niente da
  configurare per tabella, la sola presenza di `valido_dal` e `valido_al` basta —
  come `codice_interno` per il lock (§4.1);
* si giudica solo quando le due date ci sono entrambe: un periodo aperto
  (`valido_al` vuoto) non ha niente da verificare;
* lo schema `storico` è escluso: le tabelle ombra ricordano, non si giudicano;
* il guard gira a **ogni migrate** (una rete in `90_end`, che si ferma se una
  tabella con le due colonne ne resta senza) e nel giro notturno del lock.

**Componenti:**

* Regola: `DATE_VALIDITA` in `dbops.automation_rules_tbl`
* Runner: `dbops.fn_run_automations_date_validita()`
* Trigger function: `script.trgfn_guard_date_validita()`

⚠️ Il nome del trigger, su una tabella dal nome lungo, supera i 63 caratteri e
PostgreSQL lo tronca: il trigger si riconosce dalla funzione, non dal nome.

---

### 4.8 CODICE_MAIUSCOLO (il codice non distingue le maiuscole)

Un codice che l'operatore digita è un identificativo: `VITE-M8` e `vite-m8` sono lo stesso
articolo, non due. Questa automazione monta su **ogni** tabella con la colonna `codice` un trigger
che lo salva in maiuscolo e senza spazi ai bordi, nella forma di `script.fn_codice_normalizzato`: il
maiuscolo completo dello standard Unicode, uguale su ogni server (`straße` diventa `STRASSE`, come
lo mostra il browser). Con il valore normalizzato, l'indice `UNIQUE` che
la colonna ha già diventa un'unicità senza distinzione di maiuscole, e ricerche e indici restano
quelli di sempre.

**Come funziona:**

* la regola è **per esclusione**: vale per ogni colonna `codice` dell'ambito, e una tabella nuova
  nasce presidiata. Le colonne che non sono un codice dell'operatore — una chiave tecnica letta per
  nome, un codice esterno dove il maiuscolo conta — stanno in `dbops.automazione_codice_eccezioni`,
  col motivo obbligatorio;
* `codice_interno` non è nel perimetro: lo scrive la migrazione, non l'operatore;
* su ogni tabella i trigger sono **due**, della stessa funzione, su `INSERT` e su ogni `UPDATE`; un
  `UPDATE` che non cambia il codice non lo tocca:
    * la **forma**, in fase `a01`: normalizza il codice prima del lucchetto di colonna e di ogni
      guard, così il lucchetto non vede un cambio in `acme` scritto su `ACME`. Non solleva mai: un
      codice che in maiuscolo non ci sta nella colonna lo lascia com'è;
    * il **giudizio**, in fase `a15`: normalizza ciò che i generatori del codice (`a10_gen_codice`)
      hanno scritto dopo la forma, e rifiuta il codice che in maiuscolo non ci sta;
* in maiuscolo un codice può **allungarsi** (`ß` → `SS`): se su una colonna `varchar(n)` non ci sta
  più, il giudizio lo rifiuta con `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`, che dice come diventa e
  quanti caratteri ammette il campo. Le colonne non si allungano: la lunghezza è un limite della
  tabella. Su una colonna col lucchetto, un codice che cambia parla prima il lucchetto;
* converge nei due sensi: crea dove manca, toglie dove una tabella entra fra le eccezioni o perde la
  colonna; rigenera quando i trigger vivi non sono i due attesi, per nome e argomento (un montaggio
  senza argomento vale `giudizio`, e si rigenera). Gira a **ogni migrate** (una rete in `90_end`, che si ferma se resta un'azione) e nel
  giro notturno del lock;
* chi scrive un codice e poi lo ricerca per valore deve ricomporlo in maiuscolo, o rileggere quello
  salvato.

**Per il backend:**

* il valore salvato può non essere quello inviato: dopo una scrittura il codice si rilegge dal DB
  (`RETURNING codice` o il dettaglio), non si rimanda quello del payload;
* una ricerca **esatta** per codice su un input dell'utente confronta con
  `script.fn_codice_normalizzato(input)`, la stessa forma che salva il trigger, senza ricopiarne la
  formula; le ricerche `ILIKE` non cambiano;
* in scrittura il codice si passa com'è: lo normalizza il trigger, che dice anche se in maiuscolo
  non ci sta più nel campo (`E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`, classe `DATO_ERRATO`, `campo` =
  `codice`);
* il duplicato è senza maiuscole: `vite-m8` accanto a `VITE-M8` è la stessa violazione di unicità
  del codice identico;
* un test che crea un codice con un suffisso esadecimale (`uuid4().hex`, `md5`) e poi lo cerca per
  valore mette `.upper()` sul generatore;
* `E_CODICE_MAIUSCOLO` (classe `TECNICO`) nasce solo dal motore, in un migrate o nel job notturno;
* le tabelle in eccezione e le tabelle fuori ambito (quelle di `dbops`) non cambiano; in `ui` i codici sono chiavi tecniche, tutte in eccezione; l'elenco delle
  tabelle normalizzate lo dà `dbops.fn_codice_maiuscolo_perimetro(NULL)` (`nel_perimetro AND NOT
  in_eccezione`).

**Componenti:**

* Regola: `CODICE_MAIUSCOLO` in `dbops.automation_rules_tbl` (interruttore e template dei nomi: un
  oggetto JSON con le chiavi `forma` e `giudizio`, come ATTIVO)
* Forma del codice: `script.fn_codice_normalizzato()` — la usano il trigger, le funzioni che cercano
  per codice e il backend
* Perimetro: `dbops.fn_codice_maiuscolo_perimetro()` — dovuto, vivo, azione
* Runner: `dbops.fn_run_automations_codice_maiuscolo()`
* Trigger function: `script.trgfn_codice_maiuscolo()`, montata con l'argomento `forma` o `giudizio`
* Eccezioni: `dbops.automazione_codice_eccezioni`

### 4.9 SEED_PRIMO_IMPIANTO (la riga modificata dall'installazione non si riscrive)

Sulle tabelle che il CSV semina e l'installazione configura dall'interfaccia, il CSV crea
la riga, e dopo che l'installazione l'ha modificata non la riscrive più. Il modello delle
tre specie di seed e il criterio d'ingresso stanno in
[linee-guida-sql §11.7](/linee-guida-sql); che cosa vede e che cosa può fare chi configura il
sistema sta in [Configurare il sistema senza perdere le modifiche agli aggiornamenti](/guide/configurazione-iniziale-e-aggiornamenti).

**Come funziona:**

* config in `dbops.automazione_seed_primo_impianto`, una riga per tabella, dal suo CSV: la
  forma (per riga, per colonna con i due elenchi di colonne e, facoltative, le colonne che il
  database deriva, solo inserimento, figlia con il
  padre e la colonna che ne porta l'`id`), l'interruttore
  `enabled`, il nome del trigger e il motivo. Come per DELETE_BLOCK, la regola non ha una riga
  in `automation_rules_tbl`;
* trigger `BEFORE INSERT OR UPDATE OR DELETE` per riga su `script.trgfn_seed_primo_impianto`,
  in fase `a00`: scatta **per primo**, così i guard che vengono dopo vedono i valori che ha
  rimesso a posto e un valore del CSV scartato non ferma il migrate. Restituisce sempre la
  riga, mai `NULL`, salvo l'`INSERT` saltato della forma figlia: il blocco
  `UPDATE … IF not found THEN INSERT` del mirror non va in chiave duplicata;
* chi scrive: il software è la sessione del migratore, tutto il resto è l'installazione.
  All'`INSERT` del software la riga entra in `dbops.seed_righe`, nata dal seed; una riga che
  lì non c'è l'ha creata l'installazione, e il software non la riscrive;
* sull'`UPDATE` del software, una riga di seed intatta segue il CSV; una personalizzata (o in
  solo inserimento) tiene le colonne dell'installazione, e il salto lo dice un `WARNING`
  nell'output del migrate. Su una riga personalizzata i valori scartati vanno anche nel
  registro; in solo inserimento no, perché la riga è dell'installazione per costruzione. Il
  `WARNING` serve a chi scrive a mano con l'utente del migratore: senza, perderebbe la
  scrittura senza saperlo;
* sull'`UPDATE` dell'installazione, una colonna del software cambiata su una riga di seed è
  `E_SEED_COLONNA_DEL_SOFTWARE`; una colonna dell'installazione cambiata fa la riga
  personalizzata;
* il `DELETE` di una riga di seed è `E_SEED_RIGA_NON_CANCELLABILE`: si spegne;
* la forma **figlia** è per una tabella di composizione senza `id` che segue il padre (la
  composizione dei preset delle liste): il software ne scrive le righe solo sotto un padre che è
  una riga di seed intatta, altrimenti un `WARNING`; il `DELETE` del software passa; l'installazione
  scrive e cancella sempre. Le sue righe non entrano nel registro: conta il padre;
* runner `dbops.fn_run_automations_seed_primo_impianto()`, nella procedura del lucchetto
  (convergenza del rilascio e giro notturno delle 21:10) e in una rete di `90_end` che
  converge a ogni migrate. **Converge**: crea il trigger dove manca, lo rigenera se diverge,
  lo toglie se la riga è spenta. Quando lo **crea** segna nel registro le righe di seed che
  ci sono già (`user_insert` uguale a `SEED` o a un ruolo del migratore);
* il confronto fra atteso e vivo sta in [dbops.fn_seed_primo_impianto_divergenze](/dbzero/dbops/funzioni/fn_seed_primo_impianto_divergenze);
  una tabella per colonna con una colonna non classificata esce come `NON_CLASSIFICATA`, una figlia
  il cui padre non è iscritto, è spento, è figlia a sua volta o non ha `id` come
  `PADRE_NON_ISCRITTO`, e in tutti e due i casi il runner lascia il trigger di prima;
* ⛔ una tabella entra in un rilascio **precedente** al primo ritocco del suo CSV.

**La porta di manutenzione.** `zeroerp.allow_seed_primo_impianto_override` lascia passare la
bonifica voluta e il `DELETE` forward-only, solo per la sessione del migratore; la riga resta
personalizzata. Come tutte le porte di manutenzione passa da
[script.fn_porta_manutenzione_aperta](/dbzero/script/funzioni/fn_porta_manutenzione_aperta).

**La lettura del segno.** Le pagine che mostrano una tabella iscritta dicono se la riga è nata
dal seed e quali campi restano del software: il segno si legge dal DB, e l'elenco delle colonne
non si ricopia nel backend né nel frontend.

* [dbops.fn_seed_riga](/dbzero/dbops/funzioni/fn_seed_riga) dà la voce di `dbops.seed_righe`
  di una riga (la chiave `id` come testo): una riga se è nata dal seed, nessuna se l'ha creata
  l'installazione o se la tabella non è iscritta;
* [dbops.fn_seed_colonne_del_software](/dbzero/dbops/funzioni/fn_seed_colonne_del_software)
  dà le colonne del software di una tabella, lette dagli argomenti del trigger montato (vuoto,
  mai `NULL`, se la forma non ne ha o il trigger manca);
* [dbops.fn_seed_superficie](/dbzero/dbops/funzioni/fn_seed_superficie) dà la superficie di una
  riga: `nata_dal_seed` e `campi_del_software`, vuoto e mai `NULL` su una riga
  dell'installazione. Le colonne non dipendono dalla riga: il chiamante le legge una volta per
  tabella con `fn_seed_colonne_del_software`, in una sottoquery non correlata, e le passa come
  terzo argomento ([linee-guida-sql §13.2](/linee-guida-sql)). La leggono
  [config.vw_email_account_seed](/dbzero/config/views/vw_email_account_seed),
  [config.vw_email_template_seed](/dbzero/config/views/vw_email_template_seed),
  [config.vw_listini_tipologie_utilities_seed](/dbzero/config/views/vw_listini_tipologie_utilities_seed)
  e le liste admin di `ui`; una tabella iscritta in un giro nuovo la espone allo stesso modo.

### 4.10 PADRI_ESISTENTI (la chiave che il padre non ha, detta prima della FK)

Una riga che scrive in una colonna FK una chiave che il padre non ha viola la FK: `23503`, che il
client riceve come `E_DATABASE`, un codice tecnico senza campo. La maschera non sa quale campo
accendere, e chi usa il programma legge un errore di sistema per un dato scritto male. Questa
automazione monta su **ogni** tabella con una FK un trigger che lo dice prima, con
`E_PADRE_INESISTENTE` (classe `DATO_ERRATO`) e il `campo` della colonna FK.

**Come funziona:**

* la regola è **per esclusione**: vale per ogni tabella dell'ambito che ha almeno una FK che il
  trigger può giudicare per **struttura** (di una sola colonna, non differibile, non verso la
  propria tabella), e una tabella nuova nasce presidiata. Un albero le cui sole FK puntano a se
  stesso non riceve il trigger, che lì non potrebbe mai parlare. Le tabelle su cui il trigger non
  può girare stanno in `dbops.automazione_padri_eccezioni`, col motivo obbligatorio: la prima è
  `dbops.error_log`, che scrive anche un ruolo che non vede `dbops`;
* la domanda «questa FK il trigger la giudica?» ha **una sede sola**,
  `dbops.fn_padri_esistenti_fk`: una riga per FK, col motivo per cui tace (vuoto se la giudica).
  La leggono il trigger a ogni scrittura, il perimetro (solo i motivi di struttura: quelli del
  padre cambiano senza toccare la figlia, e li giudica il trigger) e i presidi del backend;
* **un trigger per tabella**, non uno per FK: le FK le legge il catalogo a ogni scrittura, e una FK
  aggiunta domani è coperta senza rigenerare niente. All'`UPDATE` si giudica solo la chiave che
  cambia; una chiave `NULL` non chiede niente;
* la colonna del padre è quella che la FK riferisce, anche una `UNIQUE` che non è la chiave
  primaria (il tipo di garanzia del cliente punta al `codice_interno` del catalogo);
* il padre si legge **fuori dalla row security**, come fa la FK: un padre di un'altra azienda che
  la FK accetta non diventa «inesistente» per chi scrive. Ne segue, **per scelta**, che in scrittura
  un id che non esiste e un id di un'altra azienda hanno due risposte diverse: dove un guard rifiuta il
  secondo (le testate dei documenti), chi scrive un id a mano capisce
  dalla risposta se quell'id esiste presso un'altra azienda. Nessun dato compare nella risposta. Le
  aziende di un'installazione sono di uno stesso gruppo, e saperlo non è ritenuto un problema (Tid,
  2026-12-03). Le letture per id (il lookup dell'emittente di un billing account) restano a risposta
  unica;
* fase **`a09`**: dopo la forma del valore (`a01`) e l'immutabilità (`a03`, `a05`), che parlano prima;
  prima di ogni guard di valore (`a10`), che leggendo un padre che non c'è risponderebbe con un
  codice suo. Giudica la chiave che ha scritto **chi chiama**: una chiave scritta da un trigger del
  database la prende il database da un catalogo, e se non esistesse sarebbe un suo difetto, per
  cui lì il `23503` è la risposta giusta;
* **tace**, e lascia parlare la FK, dove un controllo riga per riga direbbe altro da lei:
  * sulla FK differibile, perché il padre può arrivare più avanti nella transazione;
  * sulla FK verso la **propria tabella** (o verso la radice della partizionata): la FK giudica a
    fine istruzione, e in un `INSERT` di più righe accetta una riga che punta a una riga più
    avanti nell'elenco. Sugli alberi (le unità organizzative, le ubicazioni) una chiave
    inesistente risponde quindi `23503`, senza campo, a meno che un guard della tabella parli
    prima: sul padre del billing account risponde `E_PARENT_NON_RAGGIUNGIBILE`, lo stesso codice
    del padre fuori perimetro;
  * sul padre che il proprietario non può leggere (lo schema `django`, i cui privilegi li decide
    il provisioning) e su quello che legge **solo in parte**, perché è sotto row security anche
    per lui (`FORCE ROW LEVEL SECURITY`): un «non trovato» sarebbe falso, e la FK legge senza RLS.
    I require di ATTIVO, invece, su quel padre si fermano con un errore, perché la loro lettura è
    una garanzia che la FK non dà;
  * sulle FK di più colonne;
* una FK verso una tabella **partizionata** si giudica sulla radice, che vede tutte le partizioni.
  PostgreSQL la realizza con una copia verso ogni partizione del padre, sulla stessa figlia:
  quelle copie non sono FK della figlia, e lette una per una direbbero «inesistente» una chiave
  che sta in un'altra partizione;
* vede le righe che l'istruzione in corso ha già scritto (un `INSERT` di più righe, un CTE che
  scrive il padre e poi la figlia). ⚠️ Non vede quelle che la stessa istruzione scriverà **dopo**
  su un'altra tabella: un CTE che scrive la figlia prima del padre si rifiuta, mentre la FK lo
  accetterebbe. Chi scrive padre e figlia in un'istruzione sola scrive il padre prima;
* converge nei due sensi: crea dove manca, toglie dove una tabella entra fra le eccezioni o perde
  le FK. Gira a **ogni migrate** (una rete in `90_end`, che si ferma se resta un'azione) e nel giro
  notturno del lock;
* spento e ritirato restano ai require di ATTIVO (§4.2): qui si tratta solo il padre che **non
  esiste**.

⚠️ **Il nome.** Il trigger si chiama `trg_<tabella>_a09_padri_esistenti_ins_upd`, e la fase decide
solo se i trigger della tabella cominciano allo stesso modo: è il caso «il prefisso rompe la fase»
delle [linee guida dei trigger](/linee-guida-trigger). I trigger scritti a mano portano il nome intero
della tabella; restano col prefisso accorciato solo audit e `tx_id` generati di
`offerte_commerciali_eccezioni_componenti` (`trg_oce_comp_…`), che non leggono il padre e non
sollevano. Lo presidia `dbops/test-padri-esistenti-v1`, con quei due nomi in un elenco chiuso.

⚠️ **La regola sta nel registro, ma non nel suo CSV.** Su un database da zero il CSV del registro si
carica prima del vincolo sui tipi di regola, che la rifiuterebbe: la riga la scrive un changeSet di
`90_end`, dopo aver allargato il vincolo. Il pgTAP di presidio la pretende accesa.

**Per il backend:**

* dove prima arrivava `E_DATABASE` per una chiave sbagliata (un id che non esiste in una `PATCH`),
  arriva `E_PADRE_INESISTENTE` col `campo`: la maschera accende il campo giusto;
* su una testata di documento di vendita un billing account che non esiste non risponde più
  `E_BILLING_ACCOUNT_NOT_FOUND` (404) dal guard dell'emittente, ma `E_PADRE_INESISTENTE` (400,
  `campo` = `billing_account_id`), perché il trigger parla prima;
* le traduzioni del `23503` per nome di FK non servono più dove il trigger copre la FK. Se la
  copre lo dice `dbops.fn_padri_esistenti_fk`: coperta quando `tace` è vuoto e la tabella ha il
  trigger (`trigger_vivo`). La risposta è quella del proprietario, chiunque chieda, come per il
  trigger;
* `E_PADRI_ESISTENTI` (classe `TECNICO`) nasce solo dal motore, in un migrate o nel job notturno.

**Componenti:**

* Regola: `PADRI_ESISTENTI` in `dbops.automation_rules_tbl` (interruttore e template del nome)
* Regola per FK: `dbops.fn_padri_esistenti_fk()` — giudicata o il motivo del silenzio
* Perimetro: `dbops.fn_padri_esistenti_perimetro()` — dovuto, vivo, azione
* Runner: `dbops.fn_run_automations_padri_esistenti()`
* Trigger function: `script.trgfn_padri_esistenti()`
* Lettura: `dbops.fn_trigger_padri_mancanti()`, con i due building block comuni alle letture dei
  guard: `dbops.fn_trigger_lettura_ammessa()` (il trigger è del BB, la tabella del proprietario) e
  `dbops.fn_padre_trovato()` (la riga padre esiste, e il suo stato)
* Eccezioni: `dbops.automazione_padri_eccezioni`

### Le porte di manutenzione

Le porte di manutenzione dei trigger del framework (`zeroerp.allow_lock_columns_override` del
lucchetto, la GUC di DELETE_BLOCK, quella del seed di primo impianto) e quelle di tre guard di
`vendite` (`zeroerp.maintenance_allow_delete_logs`, `zeroerp.maintenance_allow_attivita_bypass`, e
`zeroerp.maintenance_progressivi` del guard per cui un contatore dei registri va solo avanti, la
stessa GUC del blocco del DELETE su quella tabella: una porta sola per correggere un contatore)
si aprono solo se la GUC è accesa (`on`, `true` o `1`) **e** la sessione è del migratore. Per
l'applicazione restano chiuse anche con la GUC accesa. Ogni riga che una porta lascia passare
ne lascia una in `dbops.porte_manutenzione_passaggi`. Le porte che una funzione apre per sé
(un verbo che attraversa un guard e lo richiude) non cambiano.

---

## 5. Configurazione pratica

### 5.1 Configurare le rules

Le regole si dichiarano nel CSV `80_data/sql/dbops/automation_rules_tbl.csv`, caricato in `dbops.automation_rules_tbl` dal suo changeSet di `80_data` (con `id` esplicito, la chiave del caricamento). Usa `target_schema='*all'` per applicare globalmente, altrimenti specifica lo schema. Le regole globali di ogni tipo ci sono già: una regola nuova serve solo per un'eccezione (per esempio un TTL di CLEANUP diverso per una tabella: la regola della tabella sostituisce la generica, non si somma a lei).

**Consigli:**

* Non serve dire come riconoscere un trigger già montato: ogni runner lo riconosce dalla funzione (ATTIVO dagli argomenti), qualunque nome abbia
* Ogni regola che monta un trigger dichiara il suo `name_template`: il nome sta solo nel registro
* Per STORICO, preferisci il template **senza** `{op}` (trigger unico UPDATE+DELETE)
* Se mantieni un template con `{op}`, passa `'upd_dlt'` all'helper di naming

### 5.2 Configurare l'ambito

Aggiungi righe al CSV `80_data/sql/dbops/automation_scope.csv`: una riga per schema, con `table_like` che dice quali tabelle (esempi in coda, in [Area tecnica — esempi](#area-tecnica-esempi)). Serve solo per uno schema nuovo o per una tabella nuova di `dbops`: gli schemi di dominio ci sono già con `*all`.

`table_like` non è mai NULL: usa `'*all'` per indicare tutte le tabelle.

### 5.3 Configurare gli overrides

La tabella `automation_overrides_cols` (CSV `80_data/sql/dbops/automation_overrides_cols.csv`) permette di definire nomi colonna diversi dallo standard per singola tabella: si dichiara `(schema, tabella, chiave di override, nome reale della colonna)`.

Override disponibili: `ATTIVO_COL`, `STORICO_FK`, `CODICE_COL`, `CODICE_INTERNO_COL` (un vocabolario chiuso: un ruolo diverso non entra). Lo storico non ha un ruolo di colonna: che una tabella si storicizzi lo dice il registro, non una sua colonna. Le colonne di audit (`data_update`, `user_update`) non si sostituiscono: hanno nome fisso per contratto, e il trigger di audit le scrive per nome. Due esempi — una colonna di stato con un altro nome, e una FK storico diversa dal default — sono in coda, in [Area tecnica — esempi](#area-tecnica-esempi).

### 5.4 Naming e limiti

I template supportano i placeholder: `{schema}`, `{table}`, `{parent}`, `{child}`, `{fk}`, `{op}`, più `{fkhash6}` (sei caratteri ricavati dal nome della FK, sempre) e `{fkhash6_if_long}` (gli stessi, **solo se** senza di loro il nome supererebbe i 63 caratteri). Il motore ATTIVO tratta `{fkhash6_if_long}` come `{fkhash6}` quando due FK darebbero lo stesso nome sulla stessa tabella.

Le regole che montano più trigger per tabella (ATTIVO, CODICE_MAIUSCOLO) hanno per template un oggetto JSON, un nome per montaggio; [dbops.fn_regola_automazione_valida](/dbzero/dbops/funzioni/fn_regola_automazione_valida) ne pretende le chiavi.

PostgreSQL impone un limite di **63 caratteri** per i nomi degli oggetti. L'helper [dbops.fn_name_from_template](/dbzero/dbops/funzioni/fn_name_from_template) non abbrevia: un nome entro i 63 caratteri esce così com'è, senza hash. Solo se il nome supera ancora i 63 caratteri viene troncato e completato con un'impronta di sei caratteri: il risultato è stabile, ma non è il nome che si legge nel template, e un trigger così si cerca per funzione e argomenti. Il nome accorciato è anche **idempotente**: ripassato all'helper, esce uguale.

I registri che dichiarano il nome **riga per riga** — blocco delle cancellazioni, guard
utility/tipo ruolo, vincoli di non sovrapposizione — lo risolvono con
[dbops.fn_nome_oggetto_dichiarato](/dbzero/dbops/funzioni/fn_nome_oggetto_dichiarato): il nome
della riga se c'è e sta nei 63 caratteri, altrimenti il template accorciato come sopra. Un nome
già risolto, ripassato, esce uguale.

---

## 6. Policy indici FK

Gli indici sulle chiavi esterne sono fondamentali per le performance. Il framework centralizza la governance degli indici FK nella tabella `dbops.fk_index_policy`, evitando la creazione manuale e garantendo naming coerente.

### 6.1 Componenti

**Tabella della politica:** [dbops.fk_index_policy](/dbzero/dbops/tabelle/fk_index_policy)
Ogni riga rappresenta una FK con una `decisione` (`DA_DECIDERE`, `CON_INDICE`, `SENZA_INDICE`), un `motivo` facoltativo e il `dll_command` che crea l'indice; il nome dell'indice, `indice_nome`, è generato dal comando.

**Viste:**

| Vista                                                                                  | Cosa mostra                                                         |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| [vw_fk_senza_indice](/dbzero/dbops/views/vw_fk_senza_indice)                           | il fatto: le FK prive di copertura, qualunque decisione abbiano (vedi 6.2) |
| [vw_fk_da_decidere](/dbzero/dbops/views/vw_fk_da_decidere)                             | il presidio: le FK da decidere, le `CON_INDICE` non applicate, le righe fuori ambito |
| [vw_duplicate_indexes](/dbzero/dbops/views/vw_duplicate_indexes)                       | indici duplicati esatti (stessa firma completa)                     |
| [vw_indici_ridondanti_prefisso](/dbzero/dbops/views/vw_indici_ridondanti_prefisso)     | indici le cui colonne sono la testa di un altro indice              |

**Funzioni e procedure:**

| Nome                                                                              | Tipo      | Cosa fa                                                                  |
| --------------------------------------------------------------------------------- | --------- | ------------------------------------------------------------------------ |
| [fn_populate_fk_index_policy](/dbzero/dbops/funzioni/fn_populate_fk_index_policy) | Funzione  | la scoperta: registra `DA_DECIDERE` le FK scoperte senza riga, toglie le `DA_DECIDERE` non più scoperte |
| [apply_fk_index_policy](/dbzero/dbops/funzioni/apply_fk_index_policy)             | Procedura | esegue le decisioni: crea per `CON_INDICE`, toglie per `SENZA_INDICE` (invocata con `CALL`) |
| [fn_indici_schema_nell_ambito](/dbzero/dbops/funzioni/fn_indici_schema_nell_ambito) | Funzione | il perimetro: lo schema è governato dalla politica                      |

**Il perimetro è lo schema.** La politica governa le FK degli schemi che hanno almeno una riga in `dbops.automation_scope`, qualunque sia il filtro per tabella: l'indice di una FK serve a ogni tabella, mentre l'elenco delle tabelle serve ai trigger delle altre automazioni. Le viste e la procedura leggono il perimetro da `fn_indici_schema_nell_ambito`; una riga fuori perimetro non produce niente, e compare nel presidio come `FUORI_AMBITO`.

### 6.2 Quando una FK si considera coperta

Non serve un indice **dedicato**. Il controllo di integrità referenziale esegue `WHERE fkcol = $1`, e qualsiasi btree che sappia servire quella ricerca va bene. La FK è quindi coperta quando esiste un btree valido tale che:

* le colonne della FK coincidono, **come insieme**, con le sue prime N colonne chiave — cioè per **prefisso**. Un indice su `(contratto_id, riga_nr)` copre la FK su `contratto_id`;
* il predicato è assente, **oppure** è una congiunzione di soli `<colonna della FK> IS NOT NULL`. Quest'ultimo caso vale perché `$1` non è mai nullo — una riga con FK nulla non ha padre da verificare — quindi `fkcol = $1` implica `fkcol IS NOT NULL`, e il planner lo dimostra. Su una FK nullabile un parziale così è **migliore** di un indice totale, non peggiore.

Ogni altro predicato viene rifiutato, anche quando di fatto coprirebbe: l'errore possibile è segnalare come scoperta una FK coperta, mai il contrario.

> ⚠️ **La copertura si valuta per prefisso, non per uguaglianza.** Pretendendo
> l'elenco di colonne **identico**, una FK già servita da una UNIQUE più larga
> risulta scoperta e l'automazione ci pianta sopra un indice gemello: è l'origine
> di buona parte degli indici ridondanti censiti.

Una FK coperta dall'indice nato nel changeSet della sua tabella non ha bisogno di una riga: la politica governa gli indici che crea lei.

### 6.3 La scoperta registra, il seed decide

La scoperta, `fn_populate_fk_index_policy()`, registra ogni FK scoperta senza riga come `DA_DECIDERE`, e toglie le righe `DA_DECIDERE` la cui FK non è più scoperta. Non scrive mai una decisione, e non tocca mai una riga decisa, nemmeno se la sua FK manca: le FK verso `django.auth_user`, su un database da zero, nascono dopo Liquibase.

**Le decisioni le scrive solo il seed**: un CSV solo, `80_data/sql/dbops/fk_index_policy.csv`, con un solo mirror `loadUpdateData`. Una decisione nuova o cambiata si scrive lì, col perché nella colonna `motivo`; mai con un `INSERT` o un `UPDATE` in un changeSet, mai con un secondo CSV.

Una FK nuova, quindi, compare nel presidio `vw_fk_da_decidere` dal primo `migrate`, e ne esce quando qualcuno la decide o quando un indice la copre.

### 6.4 Flusso operativo

```text
1. Scoperta → registra DA_DECIDERE le FK scoperte senza riga (a ogni migrate e nel job settimanale)
2. Seed     → il CSV della politica scrive le decisioni CON_INDICE / SENZA_INDICE
3. Apply    → esegue le decisioni (a ogni migrate e nel job settimanale)
4. Presidio → vw_fk_da_decidere mostra ciò che resta da decidere
```

La scoperta e l'apply sono invocate a ogni `migrate` da due changeSet `runAlways` di `90_end`, e dal job settimanale. L'ordine fra le due non conta: l'apply lascia stare le `DA_DECIDERE`. I comandi per lanciarle a mano sono in coda, in [Area tecnica — esempi](#area-tecnica-esempi).

**Job schedulabile:** `maintenance.proc_apply_fk_index_policy_job()` (con logging e lock). Invocata con `true` esegue anche la scoperta.

### 6.5 Che cosa fa l'apply, e le sue due guardie

| La riga | L'apply |
| --- | --- |
| `DA_DECIDERE` | niente: nessuno ha deciso |
| `CON_INDICE` | esegue il comando, se la FK è ancora scoperta |
| `SENZA_INDICE` | toglie l'indice `indice_nome`, se non regge un vincolo |
| fuori perimetro | niente |

Una decisione può essere sbagliata per errore. Le guardie servono a rendere innocuo l'errore, non a impedirlo.

1. **Con `CON_INDICE` crea solo se la FK figura ancora in `vw_fk_senza_indice`.** Una FK già coperta non riceve un indice dedicato: un `CON_INDICE` scritto per sbaglio non può rigenerare ridondanze già bonificate. L'auto-riparazione resta intatta — se l'indice viene cancellato a mano, la FK torna scoperta e al giro dopo viene ricreato.
2. **Con `SENZA_INDICE` rifiuta il `DROP`**, con `RAISE WARNING`, se `indice_nome` è un UNIQUE, una PK, un indice a supporto di un constraint o la `REPLICA IDENTITY`. Una decisione non deve poter togliere un vincolo di integrità.

Si sceglie il warning e non l'eccezione perché la procedura gira a ogni `migrate`: un errore bloccherebbe la pipeline, e un indice di troppo costa incomparabilmente meno. A fine ciclo viene emesso un `RAISE NOTICE` con creati / saltati / droppati / rifiutati / da decidere / fuori ambito.

### 6.6 Il `dll_command` deve nominare l'indice che esiste

Il nome dell'indice da togliere è `indice_nome`, generato dal comando con la stessa grammatica del suo CHECK di forma; la procedura e `vw_indici_ridondanti_prefisso` lo confrontano per uguaglianza. Due conseguenze:

* una riga `SENZA_INDICE` deve nominare il **nome reale** dell'indice da togliere: con un nome diverso il `DROP` non trova niente;
* una riga `SENZA_INDICE` col nome canonico toglie anche l'indice con quel nome nato nel changeSet della tabella. La seconda guardia lo impedisce solo se l'indice regge un vincolo.

### 6.7 Indici ridondanti

Vedi `docs/it/linee-guida-sql.md` §8.6 per il dettaglio. In sintesi, due viste per due nozioni distinte: `vw_duplicate_indexes` mostra i **duplicati esatti**, `vw_indici_ridondanti_prefisso` i **ridondanti per prefisso** (le due query sono in coda, in [Area tecnica — esempi](#area-tecnica-esempi)).

La colonna `origine` della seconda dice **come** si rimuove: `AUTOMAZIONE_FK` vuol dire che una riga della politica nomina proprio quell'indice, e la si porta a `SENZA_INDICE` nel CSV; `MANUALE` vuol dire un `DROP INDEX` in changeSet.

**Regola operativa:** non creare né droppare indici FK manualmente. Si agisce sulla decisione e ci pensa `apply_fk_index_policy()`. Un `DROP` di un indice `CON_INDICE` verrebbe annullato al primo `migrate` successivo.

---

## 7. Generazione automatica codici/numeri

Questa parte del framework gestisce la **generazione automatica di codici o numeri** sulle tabelle applicative. Quando una tabella ha bisogno di un codice progressivo (es. codice cliente, codice pratica, numero preventivo), il framework lo genera tramite configurazione dichiarativa e trigger.

⛔ **Non copre i documenti di vendita.** Fatture, documenti di trasporto, ordini, commesse e resi si numerano su un motore diverso — `vendite.registri_fatturazione` — perché hanno bisogno di tre cose che qui non ci sono: una progressione **per azienda emittente**, il **reset annuale** e un momento di assegnazione che non è l'inserimento. Il criterio per riconoscere quale dei due serve sta nella guida [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici).

### 7.1 Componenti

* **Tabella di configurazione**: [config.sistema_codici](/dbzero/config/tabelle/sistema_codici)
* **Generatore**: [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — genera il codice usando una sequenza pre-provisionata
* **Sincronizzatore**: [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — mantiene allineati i trigger sulle tabelle target

### 7.2 Come funziona

La generazione avviene **solo** se `usa_sequenza = TRUE` nella configurazione.

Il trigger viene applicato alla tabella target come `BEFORE INSERT OR UPDATE OF <colonna>`. La generazione scatta solo se il campo è **nullo o vuoto**:

* Campi numerici: `NULL` o `0`
* Campi alfanumerici: `NULL` o stringa vuota

Il nome della sequenza è **sempre derivato** come `<schema>.<tabella>_<colonna>_seq`.

⛔ **Quando le cifre finiscono, il generatore si ferma.** Un numero che non sta in `lunghezza_numero` solleva `E_CODICE_CIFRE_ESAURITE`: tagliarlo ripeterebbe un codice già dato. Si alza `lunghezza_numero` nella configurazione, e la generazione riprende.

⛔ **Una tabella ha un generatore solo.** Funzione e trigger generati portano il nome della tabella, e due righe di configurazione sulla stessa tabella si sovrascriverebbero: la coppia `schema_tabella`, `nome_tabella` è unica.

### 7.3 Naming oggetti generati

* **Trigger**: `trg_<tabella>_a10_gen_codice_ins_upd`
* **Trigger function**: `trgfn_<tabella>_gen_codice` (creata nello stesso schema della tabella target)

La funzione generata nasce col suo `COMMENT`, scritto dal sincronizzatore: dice che cosa fa e da quale riga di `config.sistema_codici` nasce. Non si modifica a mano, e non la commenta un changeSet: su un database costruito da zero queste funzioni nascono quando il seed scrive `config.sistema_codici`, dopo tutti i changeSet di schema e di codice, e un `COMMENT` scritto lì non le troverebbe.

### 7.4 Flusso di sincronizzazione

```text
1. Inserimento/aggiornamento/cancellazione in config.sistema_codici
2. Il trigger sulla tabella config chiama il sincronizzatore
3. Il sincronizzatore crea/aggiorna/rimuove trigger e function sulla tabella target
```

### 7.5 Checklist

* Verificare che esista la riga in `config.sistema_codici` per il codice desiderato
* Popolare `schema_tabella`, `nome_tabella`, `nome_colonna`
* Impostare `usa_sequenza = TRUE` per attivare la generazione

---

## 8. Troubleshooting

### Il runner va in errore a metà esecuzione

Una chiamata a un runner (`SELECT dbops.fn_run_automations_<regola>(...)`) **è una transazione**, e in PostgreSQL il DDL è transazionale: se un errore risale fino alla chiamata, tutto ciò che quella chiamata aveva creato viene annullato. Non resta un sistema a metà — resta quello che le chiamate precedenti avevano già committato.

⚠️ Il caso da conoscere è l'altro: **alcuni runner catturano l'errore per tabella** e proseguono. `storico` intercetta il trigger che esiste già, `cleanup` salta la tabella che si oppone e scrive una riga `ERROR` con `skip_reason = BLOCKED_BY_TABLE`; il giro arriva in fondo e **committa**. Il runner `tx_id`, invece, logga **e risolleva**: lì la chiamata muore, e con lei la transazione. Un errore del primo tipo si vede dall'audit log; per `cleanup` anche dal giornale dei job, perché il runner restituisce un riepilogo e una tabella che si è opposta rende rossa la corsa (vedi la scheda di [fn_run_automations_cleanup](/dbzero/dbops/funzioni/fn_run_automations_cleanup)).

**Cosa fare:**

* Guarda `dbops.audit_log` con `status='ERROR'`: la tabella e lo `sqlstate` sono lì
* Correggi la causa (colonna mancante, conflitto di nome, trigger già presente)
* Riesegui il runner — è idempotente, non ricrea quello che c'è già

### Trigger generato confligge con un trigger manuale

Se hai un trigger manuale che fa la stessa cosa (es. audit) e il framework ne crea uno automatico, avrai una doppia esecuzione.

**Cosa fare:**

* Se il trigger manuale è obsoleto, rimuovilo e lascia quello del framework
* Se il trigger manuale ha logica specifica, **disabilita la regola** per quella tabella, o restringi l'`automation_scope`

### Un trigger scritto a mano che *sembra* generato dal framework

È il caso opposto al precedente, ed è peggio perché non si vede.

Si scrive un trigger a mano usando la **stessa funzione** del framework e lo
**stesso stile di nome**, ma senza registrare la riga nella tabella di
configurazione. Il risultato funziona: il trigger c'è e fa il suo lavoro.

⛔ Ma il framework **non sa che esiste**. Quindi:

* non lo ricrea, se sparisce;
* alla passata successiva ne trova uno con quel nome e non tocca niente.

⇒ È un oggetto che **sembra governato e non lo è**. Il giorno in cui viene tolto
— da una pulizia, da una ricostruzione, da chiunque — nessuno lo rimette, e non
c'è nessun controllo che se ne accorga.

Le famiglie che convergono col registro — lock di colonna, blocco delle cancellazioni, guard
utility/tipo ruolo — riconoscono il trigger dalla funzione e non dal nome: un trigger scritto a
mano su una tabella che il registro non nomina ferma il loro runner, che lo nomina. Lì l'oggetto
non resta invisibile, ma il rimedio è lo stesso.

**È successo davvero**: il blocco che rendeva immutabile l'importo di un fondo
fattura era stato montato così. Quando è sparito, quell'importo è tornato
modificabile e in nessun registro è comparso niente. Se n'è accorto un test,
mesi dopo.

**Cosa fare:** registrare la riga nella tabella di configurazione (dal suo CSV) e
lasciare che sia il framework a creare il trigger. Se serve subito senza
aspettare il giro notturno, si lancia la migrazione, che la comprende (§9.2) —
non si scrive il trigger a mano.

L'eccezione è `dbops` fuori dall'ambito (§1.1): lì il trigger a mano è la
regola, perché il framework non passa, e lo controlla il presidio dei marcatori.
Per un lock di colonna fuori dall'ambito il trigger lo monta una migrazione e il
registro lo dichiara comunque (§4.1).

### Il dry-run non mostra modifiche attese

Verifica in ordine:

1. La tabella è nell'ambito? → controlla `automation_scope` o passa lo schema nel parametro `p_schemas`
2. La regola è abilitata? → controlla `enabled = true` in `automation_rules_tbl`
3. Il trigger esiste già? → il runner lo salta; se il nome era preso da un altro trigger, lo dice in `audit_log` con status `WARN` e azione `SKIP_EXISTS`
4. La tabella ha le colonne necessarie? → es. `tx_id` per TX_ID, `attivo` per ATTIVO; per lo storico non una colonna ma la riga in `config.storico_set_storicizza`
5. Per STORICO: la tabella di storico esiste? → finché STORICO_PROVISION non l'ha creata, il trigger non compare nemmeno in dry-run
6. Per STORICO: il trigger c'è ma non è `AFTER UPDATE OR DELETE` per riga? → non è un salto: il runner lo rimonta, e in dry-run lo dice con l'azione `DRYRUN_REMOUNT_TRIGGER_UD`

### C'è la tabella di storico ma non il trigger

Su sviluppo, nei giri notturni, `automations_storico` può partire prima di
`automations_storico_provision` (stesso minuto, nessun ordine): la tabella di
storico nasce la prima notte e il trigger la notte dopo. Non è un guasto; se
serve subito, l'update di sviluppo (o `ci-local.sh --ci-apply` sullo scratch) fa tutto nell'ordine giusto (§9.2).

### La migrazione si ferma con `PROCESSI_CI: …`

La convergenza del rilascio pretende, dopo ogni procedura, una corsa riuscita nel
giornale. Il messaggio nomina il processo: la causa sta nelle sue righe di
`maintenance.job_run_log` e, se è un runner che cattura gli errori per tabella,
nelle righe `status = 'ERROR'` di `dbops.audit_log`.

### Lo schema storico non è escluso

I runner STORICO e STORICO_PROVISION escludono automaticamente lo schema `storico`. Se vedi trigger storici su tabelle dello schema `storico`, è probabilmente un trigger manuale — non del framework.

---

## 9. Quando girano le automazioni

I runner non si lanciano a mano: li chiamano le **procedure dei processi**
`maintenance.proc_automations_*_job()` (una per regola, più `proc_apply_fk_index_policy_job`).
Ogni processo è una
riga del catalogo [dbops.processi](/dbzero/dbops/tabelle/processi), e ogni procedura registra la sua
corsa in [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) attraverso
`maintenance.fn_run_and_log` (con un advisory lock che impedisce due corse insieme).

Le stesse procedure vengono chiamate in tre momenti.

### 9.1 La convergenza del rilascio — CI, installazione, database da zero

La pipeline invoca Liquibase due volte. Nella seconda passata (`--contexts=ci_apply`) il changeSet
`90_end/ci_apply/20260926-10-run-processi-strutturali-in-ordine` (`runAlways`) chiama le procedure di
tutti i processi strutturali **nell'ordine** dichiarato da `dbops.processi.ci_ordine`:

```text
audit_update → storico_provision → storico → tx_id → attivo → lock_columns
→ delete_block → guard_utility → overlap → cleanup → analyze_statistiche (ultimo)
```

Dopo ogni chiamata pretende una riga riuscita, e non di salto, nel giornale; altrimenti la
migrazione si ferma nominando il processo. Un database ricostruito da zero esce così con tutti i
trigger al primo rilascio. L'elenco non sta nel changeSet: un processo strutturale nuovo dichiara
`ci_ordine` e `ci_procedura` nel CSV di `dbops.processi`, e il presidio
`db/pgtap/dbops/test-processi-convergenza-ci` è rosso se un job pgAgent non dichiara né posizione
né esclusione.

⛔ Un changeSet di `00_schema`/`20_code` non fa DDL né `preCondition` sui trigger che nascono qui: da
zero non esistono ancora ([linee-guida-sql §11.5](/linee-guida-sql)).

### 9.2 Su sviluppo, dopo una migrazione

Il database di sviluppo non si ricostruisce. La sua migrazione (`cd db && ../scripts/liquibase5.sh
update`) gira **senza filtro di contesti**, quindi esegue anche i changeSet `ci_apply`: la convergenza
del §9.1 è dentro ogni update, e le automazioni si riallineano senza una seconda passata. Per provare
un lotto su un database ricostruito da zero c'è `scripts/ci-local.sh --ci-apply`. I due comandi sono
spiegati in [Liquibase — struttura e workflow, §6](/liquibase-setup-workflow).

Sono migrazioni e li ferma l'hook `guardrail_no_db_migrate.py`: si lanciano solo con la conferma
esplicita di chi ne ha la responsabilità.

### 9.3 Di notte, da pgAgent

Dove pgAgent c'è, i job di `85_pgagent` rieseguono le stesse procedure:

| Quando              | Job                                                                                                                   |
| ------------------- | --------------------------------------------------------------------------------------------------------------------- |
| ogni giorno, 21:00  | `automations_audit_update`, `automations_storico_provision`, `automations_storico`, `automations_tx_id`, `automations_attivo`, `automations_overlap` |
| ogni giorno, 21:10  | `automations_lock_columns` (con DATE_VALIDITA, CODICE_MAIUSCOLO, SEED_PRIMO_IMPIANTO e PADRI_ESISTENTI), `automations_delete_block`, `automations_guard_utility` |
| domenica, 23:00     | `automations_cleanup_weekly`, `automations_apply_fk_indexes_policy`                                                   |

* Ogni passo è avvolto nel cancello [maintenance.fn_sveglia_accesa](/dbzero/maintenance/funzioni/fn_sveglia_accesa): un processo **spento** non si sveglia, e non lascia righe nel giornale. La convergenza del rilascio invece gira sempre: spegnere ferma la sveglia, non l'aggiornamento.
* ⚠️ I job delle 21:00 partono nello stesso minuto, **senza ordine fra loro**: una tabella nuova riceve la tabella di storico la prima notte e il trigger di storico la seconda (§8).
* ⚠️ In CI su GitHub `85_pgagent` è `MARK_RAN`: i job non esistono, e il loro lavoro lo fa la convergenza del §9.1.

Gli orari stanno nei changeSet di `85_pgagent`; il programma vero di un'installazione si legge
dal panorama dei processi (§10).

---

## 10. Dall'interfaccia: i processi automatici

Chi amministra un'installazione non ha bisogno del database per sapere se le automazioni girano: in
Zero ERP la schermata **Strumenti → Diagnostica → Processi automatici** mostra ogni processo del
catalogo, comprese le automazioni (`automations_*`, `apply_fk_index_policy`). La schermata è riservata a `SUPER_ADMIN`.

| Che cosa si vede o si fa                                   | Da dove viene                                                                                                         |
| ---------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| lo **stato** di ogni processo: `OK`, `IN_ATTESA`, `IN_RITARDO`, `MUTO`, `MAI_PARTITO`, `JOB_SPENTO`, `JOB_ASSENTE`, `SPENTO`… | il panorama [dbops.vw_processi_programmazione](/dbzero/dbops/views/vw_processi_programmazione) |
| le ultime **corse** di un processo, con esito e messaggio  | `maintenance.job_run_log`                                                                                             |
| i **presidi**: i controlli che devono restare vuoti, con il rimedio e a chi tocca | il catalogo `dbops.presidi`; API in [Amministrazione software §6.1](/backend/amm-software/manual/api_amm_software) |
| **accendere, spegnere** o riportare al default un processo, con il motivo | `dbops.fn_imposta_accensione_processo`; regole in [dbops.processi_accensione](/dbzero/dbops/tabelle/processi_accensione); API §6.4 |

⚠️ **«Esegui ora» non vale per le automazioni.** Il pulsante lancia una sveglia del backend
(systemd), ed esiste solo sulle sveglie che lo dichiarano (`avvio_manuale` in
`backend/deploy/sveglie.json`, API §6.2). Le automazioni sono job pgAgent: si rieseguono con la
convergenza (§9.1-9.2) o aspettando il giro notturno.

⚠️ **Spegnere un'automazione** ferma il suo giro notturno, non la convergenza del rilascio: una
tabella nuova la riceve comunque alla migrazione successiva. Su un processo che il catalogo
dichiara non spegnibile, il pulsante è spento.

⚠️ Il **registro delle azioni** delle automazioni (`dbops.audit_log`: che cosa ha creato, saltato o
sbagliato ogni giro) non ha una schermata: si legge dal database (query in coda). La schermata
**Strumenti → Diagnostica → Audit Log** mostra un'altra cosa, le modifiche alle righe delle tabelle
storicizzate.

Il modello dei processi — nature, identità, sveglie — è nella guida
[I lavori automatici](/guide/processi-automatici-classe-e-identita); le sveglie del backend e i loro
comandi in [Servizi ZeroERP — i comandi](/dev/backend/servizi-zeroerp-comandi).

---

## Diagramma – Flusso di esecuzione

```mermaid
flowchart TB
    A[Regola in automation_rules_tbl] --> B[Runner fn_run_automations_*]
    B --> C{Risolvi scope}
    C --> D[fn_resolve_scope / p_schemas]
    D --> E{Per ogni tabella in scope}
    E --> F{Dry-run?}
    F -->|Si| G[Log DRYRUN in audit_log]
    F -->|No| H{Trigger esiste?}
    H -->|Si| I[Salta il trigger]
    H -->|No| J[Crea trigger/oggetto]
    J --> K[Log OK in audit_log]
    J -->|Errore| L[Log ERROR in audit_log]
```

## Diagramma – Relazioni tra tabelle di configurazione

```mermaid
erDiagram
    automation_rules_tbl ||--o{ automation_scope : "filtrato da"
    automation_rules_tbl ||--o{ automation_overrides_cols : "personalizzato da"
    automation_rules_tbl ||--o{ automation_lock_columns : "esteso da"
    automation_rules_tbl ||--o{ automation_cleanup_exclusions : "escluso da"
    automation_scope ||--o{ fk_index_policy : "delimita"
    audit_log }o--|| automation_rules_tbl : "registra esiti"

    automation_rules_tbl {
        text rule_type
        text target_schema
        text target_table
        text name_template
        jsonb params
        boolean enabled
    }

    automation_scope {
        text schema_name PK
        text table_like PK
    }

    audit_log {
        text status
        text rule_type
        jsonb params
        integer duration_ms
    }
```

---

## Checklist operativa (rilascio)

Questa checklist accompagna un lotto che crea o cambia tabelle governate dal framework.

### Prima della migrazione

* [ ] Le tabelle nuove hanno le colonne standard che servono (§2, [linee-guida-sql §7](/linee-guida-sql))
* [ ] Schema nuovo o tabella nuova di `dbops` → riga in `automation_scope.csv`
* [ ] Tabella storicizzata → riga in `storico_set_storicizza.csv` (con la classe) e in `storico_scope_policy.csv`
* [ ] Colonne extra da bloccare, eccezioni ATTIVO, override, indici FK, vincoli di non sovrapposizione → righe nei rispettivi CSV
* [ ] Nessun changeSet scrive, rinomina o conta i trigger generati (§9.1)

### Simulazione (facoltativa)

* [ ] Dry-run sugli schemi toccati, con STORICO_PROVISION chiesto al suo runner — query in coda
* [ ] Se cambiano i lucchetti, che cosa farebbe la convergenza: `dbops.fn_lock_columns_divergenze` — query in coda

### Convergenza

* [ ] In CI: la passata `ci_apply` chiude senza `PROCESSI_CI` (§9.1)
* [ ] Su sviluppo: l'update senza contesti, che comprende la convergenza; da zero `scripts/ci-local.sh --ci-apply`; con la conferma per quei comandi (§9.2)

### Verifica

* [ ] Trigger presenti con i nomi dei template, esclusi gli interni (`NOT tgisinternal`) — query in coda
* [ ] `storico.<tabella>` e il trigger esistono per ogni tabella del registro `config.storico_set_storicizza`, e nessuna tabella fuori registro ha il trigger
* [ ] Nessuna riga `status = 'ERROR'` in `dbops.audit_log` del giro — query in coda
* [ ] Il comportamento (`tx_id`, audit, storico, ATTIVO, lucchetto) è presidiato da un pgTAP che si costruisce le righe ([pgTAP — come si scrive un test](/guide/pgtap-come-si-scrive-un-test))
* [ ] Su un'installazione: in **Processi automatici** le automazioni sono `OK` o `IN_ATTESA` dopo la notte (§10)

---

## Area tecnica — esempi

Gli esempi stanno tutti qui: nel corpo della guida restano le regole, qui il testo da copiare.

### Regole: le righe globali del seed

Le regole vivono nel CSV `80_data/sql/dbops/automation_rules_tbl.csv`. Le righe globali di oggi
(colonne `id,enabled,rule_type,target_schema,target_table,exec_mode,name_template,params,priority,note`):

```text
1,t,TX_ID,*all,*all,AUTO,trg_{table}_gen_tx_id_ins_upd,{},100,txid
2,t,AUDIT_UPDATE,*all,*all,AUTO,trg_{table}_audit_data_user_upd,{},100,audit
6,t,STORICO_PROVISION,*all,*all,AUTO,"","{""create_gin_index"": false}",100,storico: provisioning
7,t,STORICO,*all,*all,AUTO,trg_{table}_z90_storico_upd_dlt,"{}",100,storico: trigger UPDATE/DELETE
```

Una regola mirata è una riga in più, con `target_schema`/`target_table` valorizzati e un `id` nuovo.
Esempio: la tabella di storico con indice GIN per le sole tabelle `articoli_%` di `catalogo`:

```text
<id nuovo>,t,STORICO_PROVISION,catalogo,articoli_%,AUTO,"","{""create_gin_index"": true}",100,storico: prov catalogo con GIN
```

### Regole: ATTIVO

```text
4,t,ATTIVO,*all,*all,AUTO,"{""block"": ""trg_{parent}_a10_{child}_block_deact_upd_{fkhash6_if_long}"", ""require"": ""trg_{child}_a10_{parent}_require_attivo_ins_upd_{fkhash6_if_long}""}","{""reconcile_on_change"": true}",100,lab attivo
```

Il `name_template` di ATTIVO è un JSON con i due nomi: il block sul padre e il require sul figlio. Tutti e due devono contenere un segnaposto `{fkhash6...}`, o la regola non entra.

### Ambito: quali tabelle

Righe del CSV `80_data/sql/dbops/automation_scope.csv` (`schema_name,table_like`):

```text
anagrafiche,*all
vendite,fattur_%
dbops,sessioni_utente
```

### Overrides: nomi di colonna non standard

Righe del CSV `80_data/sql/dbops/automation_overrides_cols.csv` (`schema_name,table_name,override_key,column_name`):

```text
vendite,ordini,ATTIVO_COL,attivo_flag
catalogo,articoli_componenti,STORICO_FK,articoli_componenti_id
```

### Policy indici FK: scoperta, apply, presidio

```sql
-- 1. Scoperta (le FK scoperte senza riga diventano DA_DECIDERE)
SELECT dbops.fn_populate_fk_index_policy();

-- 2. Apply (esegue le decisioni del seed)
CALL dbops.apply_fk_index_policy();

-- 3. Che cosa resta da decidere
SELECT caso, schema_name, table_name, constraint_name, dll_command
  FROM dbops.vw_fk_da_decidere;
```

### Indici ridondanti: le due viste

```sql
SELECT * FROM dbops.vw_duplicate_indexes;            -- duplicati esatti
SELECT * FROM dbops.vw_indici_ridondanti_prefisso;   -- ridondanti per prefisso
```

### Simulazione e verifica di un rilascio

```sql
-- Dry-run sugli schemi toccati: un runner per regola, nell'ordine della convergenza
SELECT dbops.fn_run_automations_audit_update('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_storico_provision('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_storico('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_tx_id('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_attivo('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_lock_columns('AUTO', ARRAY['anagrafiche','vendite'], true);
SELECT dbops.fn_run_automations_date_validita('AUTO', ARRAY['anagrafiche','vendite'], true);

-- LOCK_COLUMNS: che cosa farebbe la convergenza, e le colonne che la fermerebbero
SELECT schema_name, table_name, azione, colonne_perse
  FROM dbops.fn_lock_columns_divergenze('AUTO', NULL);

-- Trigger presenti (esclusi quelli interni)
SELECT n.nspname, c.relname, t.tgname
FROM pg_trigger t
JOIN pg_class c ON c.oid = t.tgrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname IN ('anagrafiche')
  AND NOT t.tgisinternal
ORDER BY 1, 2, 3;
```

### Processi: l'ordine della convergenza e le ultime corse

```sql
-- L'ordine in cui la convergenza del rilascio chiama le procedure
SELECT ci_ordine, codice, ci_procedura
  FROM dbops.processi
 WHERE ci_ordine IS NOT NULL AND attivo
 ORDER BY ci_ordine;

-- Le ultime corse delle automazioni, con chi le ha fatte girare
SELECT jobname, started_at, ok, saltata, rows_affected, ruolo_sessione, message
  FROM maintenance.job_run_log
 WHERE jobname LIKE 'automations_%'
 ORDER BY started_at DESC
 LIMIT 20;
```

### Diagnostica: cosa ha fatto la manutenzione

```sql
-- Dry-run: cosa sarebbe cambiato
SELECT executed_at, rule_type, params->>'table' AS tabella, params->>'trigger' AS trigger
FROM dbops.audit_log WHERE status = 'DRYRUN' ORDER BY executed_at DESC LIMIT 50;

-- Esiti dell'ultimo giro
SELECT executed_at, status, rule_type, message, duration_ms
FROM dbops.audit_log WHERE function_name = 'run_automations'
ORDER BY executed_at DESC LIMIT 50;

-- Errori
SELECT executed_at, rule_type, sqlstate, error_context, params
FROM dbops.audit_log WHERE status = 'ERROR' ORDER BY executed_at DESC LIMIT 20;
```

---

{% include-markdown "signature-core.md" %}
