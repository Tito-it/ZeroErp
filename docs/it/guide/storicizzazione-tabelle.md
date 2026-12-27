# Guida — Storicizzazione delle Tabelle

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> **Destinatari**: sviluppatori database e backend
>
> **Vedi anche** — schemi DB:
>
> * `storico.<nome_tabella>` — una tabella di storico per ogni tabella operativa storicizzata
> * [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza) — il registro delle tabelle storicizzate, con la loro classe
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — `congela_fiscale`: da dove la fattura è un fatto per lo storico
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari), [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche), [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — documenti interni di magazzino: in classe `C` finché il loro stato non è in un vocabolario
> * [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy) — la mappa da cui si ricava l'emittente di una versione
> * [dbops.vw_storico_scope_da_dichiarare](/dbzero/dbops/views/vw_storico_scope_da_dichiarare) — il debito della mappa: deve restare vuota
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger generico AFTER UPDATE/DELETE
> * [dbops.fn_storico_emesso](/dbzero/dbops/funzioni/fn_storico_emesso) — classe `E`: il documento è un fatto? Dalla testata, dalla riga, dall'archivio del padre
> * [dbops.fn_storico_appartenenze](/dbzero/dbops/funzioni/fn_storico_appartenenze) — classe `E`: chi appartiene a chi, dalle FK a cascata
> * [dbops.fn_storico_segui_testata](/dbzero/dbops/funzioni/fn_storico_segui_testata) — classe `E`: le righe aprono e chiudono la versione con la testata
> * [script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche) — le colonne che il database riscrive a ogni salvataggio, fuori dal confronto
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le tecniche più le generate di una tabella, fuori dal confronto quando il trigger è montato `BEFORE`
> * [script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione) — chi ha prodotto la versione, per nome
> * [script.fn_get_snapshot_as_of](/dbzero/script/funzioni/fn_get_snapshot_as_of) — lo snapshot JSONB a una data
> * [script.fn_get_record_id_as_of](/dbzero/script/funzioni/fn_get_record_id_as_of) — l'ID del record storico a una data
> * [dbops.fn_ensure_storico_table](/dbzero/dbops/funzioni/fn_ensure_storico_table) — il provisioning idempotente di una tabella
> * [dbops.fn_storico_arma_scope](/dbzero/dbops/funzioni/fn_storico_arma_scope) / [dbops.fn_storico_backfill_scope](/dbzero/dbops/funzioni/fn_storico_backfill_scope) — arma lo scope e converte il pregresso
> * [pratiche.fn_arma_storico_riservato](/dbzero/pratiche/funzioni/fn_arma_storico_riservato) — la lettura ristretta della storia di una pratica riservata
> * [dbops.fn_run_automations_storico](/dbzero/dbops/funzioni/fn_run_automations_storico) / [dbops.fn_run_automations_storico_provision](/dbzero/dbops/funzioni/fn_run_automations_storico_provision) — creazione dei trigger e delle tabelle
>
> **Vedi anche** — guide correlate:
>
> * [Guida Automazione DB](/guide/automazione-db) — il framework che orchestra provisioning e manutenzione
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — chi ha modificato la riga, e quando
> * [Guida Transaction ID](/guide/tx_id_implementation_guide) — la correlazione transazionale degli snapshot
> * [I lavori automatici: che natura hanno e per conto di chi girano](/guide/processi-automatici-classe-e-identita) — il registro dei lavori a orario
> * [Linee Guida SQL](/linee-guida-sql) — convenzioni DDL e trigger
> * [Provisioning ruoli DB](/dev/backend/provisioning-db-roles) — il passaggio da superuser sulle shadow

---

## Introduzione

Questa guida descrive il sistema di storicizzazione (versioning) delle tabelle in Zero
ERP: come vengono registrate le modifiche, come si consultano gli snapshot storici e
come funziona il provisioning automatico delle tabelle e dei trigger nello schema
`storico`.

In un ERP che gestisce anagrafiche, contratti, fatture e documenti fiscali, poter ricostruire lo stato di un record a una data specifica e un requisito fondamentale. La storicizzazione in Zero ERP risponde a questa esigenza con un modello unificato basato su snapshot JSONB.

Ogni volta che un record di una tabella storicizzata cambia o viene cancellato, il trigger di storico cattura l'intero stato del record come oggetto JSONB e lo inserisce nella tabella corrispondente nello schema `storico`. Un salvataggio che riscrive il record identico non lascia versioni: una versione dice che qualcosa è cambiato. Il risultato e una catena di snapshot con intervalli di validita (`valid_from` / `valid_to`) che permette di navigare la storia completa di qualsiasi entita.

Il modello e completamente automatizzato: il framework di automazione DB crea sia le tabelle di storico sia i trigger necessari, senza intervento manuale.

**Cosa troverai in questa guida:**

* La struttura standard delle tabelle di storico
* Il registro: quali tabelle si storicizzano, e come
* Il trigger generico `trgfn_storico_generic` e il suo flusso dettagliato
* Le funzioni di consultazione snapshot
* Il provisioning automatico

---

## Il modello in sintesi

```text
Schema operativo (es. anagrafiche)
└── soggetti                        -- tabella operativa, registrata
    └── trigger trg_soggetti_z90_storico_upd_dlt
        └── AFTER UPDATE OR DELETE → script.trgfn_storico_generic('soggetto_id')

Schema storico
└── soggetti                        -- tabella di storico (stesso nome, schema diverso)
    ├── id BIGSERIAL PK             -- PK indipendente dalla tabella operativa
    ├── soggetto_id (FK logica)     -- riferimento al record operativo
    ├── valid_from / valid_to       -- intervallo di validita dello snapshot
    ├── snapshot JSONB              -- stato completo del record al momento dell'evento
    ├── tipo_operazione SMALLINT    -- 1=iniziale, 2=UPDATE, 3=DELETE
    ├── change_type CHAR(1)         -- classificazione rapida A/U/D
    └── tx_id UUID                  -- correlazione transazionale

config
└── storico_set_storicizza          -- il registro: le tabelle storicizzate e la classe

dbops
├── automation_rules_tbl            -- regole STORICO e STORICO_PROVISION
├── fn_run_automations_storico()    -- provisioning trigger
├── fn_run_automations_storico_provision()  -- provisioning tabelle
└── fn_ensure_storico_table()       -- creazione DDL idempotente
```

---

## Struttura standard delle tabelle di storico

Ogni tabella nello schema `storico` segue una struttura rigida, creata automaticamente da `fn_ensure_storico_table`. Il campo `snapshot` JSONB contiene l'intero record serializzato, rendendo la tabella di storico indipendente dalle evoluzioni di schema della tabella operativa.

Da un punto di vista tecnico:

| Colonna           | Tipo                           | Nullable | Default        | Descrizione                                                   |
| ----------------- | ------------------------------ | :------: | -------------- | ------------------------------------------------------------- |
| `id`              | BIGSERIAL, PK                  |    no    | auto           | PK indipendente dalla tabella operativa                       |
| `<entita>_id`     | stesso tipo della PK operativa |    no    | —              | Riferimento al record originale (FK logica, senza constraint) |
| `valid_from`      | TIMESTAMPTZ                    |    no    | `now()`        | Inizio validita dello snapshot                                |
| `valid_to`        | TIMESTAMPTZ                    |    si    | —              | Fine validita (NULL = snapshot corrente aperto)               |
| `snapshot`        | JSONB                          |    si    | —              | Stato completo del record al momento dell'evento              |
| `tipo_operazione` | SMALLINT                       |    si    | —              | 1=snapshot iniziale, 2=UPDATE, 3=DELETE                       |
| `change_type`     | CHAR(1)                        |    si    | `'A'`          | Classificazione rapida: A (add), U (update), D (delete)       |
| `user_insert`     | TEXT                           |    no    | `script.fn_nome_utente_di_sessione()` | L'operatore che ha prodotto la versione, come `user_update` della madre |
| `ruolo_sessione`  | TEXT                           |    si    | `session_user` | La porta del database: l'utente di connessione della sessione  |
| `data_insert`     | TIMESTAMPTZ                    |    no    | `now()`        | Timestamp di creazione dello snapshot                         |
| `tx_id`           | UUID                           |    si    | —              | Transaction ID (gestito da `trgfn_tx_id_managed`)             |

**Indici creati automaticamente:**

* `ix_<tabella>_<fk_col>_fk` — indice sulla colonna FK per ricerche per record operativo
* `ix_<tabella>_snapshot_gin` — indice GIN su snapshot (opzionale, se `create_gin_index=true`)

**FK non creata intenzionalmente:** la colonna `<entita>_id` non ha un vincolo FOREIGN KEY verso la tabella operativa. Questa scelta e deliberata per evitare che le operazioni di DELETE sulla tabella operativa vengano bloccate o richiedano CASCADE sulla tabella di storico.

---

## Di chi è una versione — lo scope congelato

> ⭐ **La storia di una riga protetta è la stessa informazione della riga.** Se una
> fattura si può vedere solo da certi operatori, lo stesso vale per ogni sua versione
> precedente. Per questo ogni tabella di storico porta con sé l'emittente **congelato**
> al momento in cui la riga è stata fotografata.

Il disegno, in breve:

* ogni tabella di storico ha una colonna **`scope_emittente_fiscale_id`**, scritta dal
  trigger **nel momento in cui fotografa la riga** e mai più ricalcolata — *un archivio
  che cambia col presente non è un archivio*;
* ha anche **`origine_schema`**: il nome della tabella di storico è il nome nudo della
  tabella madre, e `acquisti.ddt` e `vendite.ddt` scrivono nella stessa `storico.ddt` —
  senza lo schema le due storie si mescolano;
* **da dove** si prende l'emittente lo dice una mappa, non il codice:
  [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy) — una
  riga per tabella storicizzata, con sette modi (colonna in riga, soggetto-ruolo,
  billing account, coppia istanza-utility di un billing account, risalita al padre,
  riservato, nessuno). La legge
  [dbops.fn_storico_risolvi_scope](/dbzero/dbops/funzioni/fn_storico_risolvi_scope);
* una sola regola di lettura, per l'operatore, sulla colonna congelata;
* se il padre di un satellite **non è più vivo** — succede in ogni `DELETE` a
  cascata, dove il padre sparisce prima che il figlio scriva la sua versione
  finale — l'emittente si legge dall'**ultima versione del padre nello storico**:
  leggere l'archivio del padre è leggere il passato, non il presente.

Le tabelle nuove nascono **già armate** dal generatore: lo scope si dichiara nella mappa
([dbops.fn_storico_arma_scope](/dbzero/dbops/funzioni/fn_storico_arma_scope)) e il
provisioning fa il resto. Il pregresso si converte con il backfill
([dbops.fn_storico_backfill_scope](/dbzero/dbops/funzioni/fn_storico_backfill_scope)), e
lo storico l'applicazione lo **legge e non lo scrive** (sezione qui sotto).

### Un esempio: le vesti, i loro legami e le porte

Tre righe della mappa mostrano come il modo segue il significato del dato:

* **Le vesti** ([anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali)) sono in modo
  **soggetto-ruolo**, sulla colonna dell'azienda della veste: la versione di una veste cliente è dell'azienda a cui
  la veste appartiene, come la veste viva (le vesti del cliente stanno nel perimetro della loro azienda:
  [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni), §6.3). Una veste senza
  azienda (l'operatore, il fornitore, un processo) congela un emittente vuoto.
* **I legami della veste** (il profilo personale in
  [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings)) **risalgono al padre**, la
  veste: un legame è dell'azienda della sua veste. Un legame di reparto o di ruolo applicativo non ha una veste, e
  congela un emittente vuoto.
* **Le porte dell'azienda**
  ([anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte)) sono in classe `C`
  con modo **nessuno**: un indirizzo non è un dato del cliente, la madre non ha row level security, e la storia
  di una porta la legge chi legge le porte ([Gli Emittenti Fiscali](/guide/emittenti-fiscali)).

**Quando la riga è di più aziende** il modo è **riservato**. Gli indirizzi e i conti di un ruolo cliente sono di ogni
azienda con cui il cliente ha un billing account: congelarne una nasconderebbe la storia alle altre. La versione nasce
quindi con l'emittente vuoto, e la legge solo chi vede tutte le aziende.

⚠️ La regola di lettura dello storico tratta l'emittente vuoto come «di nessuna azienda»: lo vede solo chi vede
tutte le aziende. Per le vesti degli operatori e i legami senza veste lo storico è quindi più stretto della tabella
viva, dove quelle righe le vedono tutti gli operatori.

### Chi scrive lo storico

> ⭐ **Un archivio che chi lo produce può riscrivere non prova niente.** Le versioni
> le scrive soltanto il trigger dello storico, e il trigger gira come il
> **proprietario** del database. L'applicazione legge le tabelle di storico e non ha
> nessun privilegio di scrittura: non può aggiungere una versione che non c'è stata,
> cambiarne una vera o cancellarla. È un privilegio, non una convenzione.

* Il trigger è `SECURITY DEFINER` del proprietario. Per questo all'applicazione
  basta poter modificare la tabella madre: la versione la scrive il trigger per lei.
* Il trigger risponde solo per una madre del proprietario, e l'applicazione non lo
  può montare su una tabella sua (l'esecuzione della funzione le è negata): un
  trigger che scrive come proprietario non si presta a chi non lo è.
* Le tabelle di storico non hanno policy di scrittura e non hanno `FORCE ROW LEVEL
  SECURITY`: il proprietario non passa dalla RLS. La RLS che c'è è quella di
  **lettura**, sull'emittente congelato. Le storie delle pratiche ne hanno una seconda, che può solo restringere: la
  storia di una pratica riservata la legge chi l'ha aperta o un `SUPER_ADMIN`
  ([Gestione pratiche](/guide/gestione-pratiche)).
* **Chi ha prodotto la versione** lo dicono due colonne. `user_insert` è
  l'**operatore**, con la stessa regola della madre
  ([script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione)):
  il nome che il backend dichiara a ogni richiesta, altrimenti l'utente di
  connessione. `ruolo_sessione` è la **porta del database** da cui è passata la
  scrittura: l'applicazione, il migratore, un utente PostgreSQL. Nelle versioni
  scritte prima che la colonna esistesse è vuota, e non si ricostruisce.
* ⚠️ **Il limite, come nel resto del modello.** Lo storico si protegge da un backend
  che **sbaglia** (un ORM che scrive nello storico, un `UPDATE` su una versione
  vecchia), non da uno **manomesso**: il nome dell'operatore lo dichiara il backend,
  e il database lo registra senza poterlo provare.
* La conservazione è del proprietario: una versione non si cancella dall'applicazione.

Dove è scritta la regola dei privilegi, e perché in tre posti, è in
[Linee guida SQL §11.8](/linee-guida-sql); il controllo è
`db/pgtap/storico/test-storico-scritto-dal-proprietario-v1.sql`.

**Le tabelle di storico sono del proprietario.** I lavori notturni girano come il
proprietario del database, quindi le tabelle di storico che creano nascono sue, come
tutto il resto, e le migrazioni possono modificarle. Se in un database qualcuno ne ha
create da amministratore, `scripts/sql/provision_storico_scope.sql` le riporta al
proprietario e le completa. Dettagli in [Provisioning ruoli DB](/dev/backend/provisioning-db-roles).

Controlli: `db/pgtap/dbops/test-storico-scope-policy-v1.sql` (la mappa) e
`db/pgtap/storico/test-storico-scope-congelato-v1.sql` (colonne, policy,
congelamento, collisione fra omonime, cancellazione a cascata, lettura per
operatore, privilegi, proprietario delle shadow).

### Cosa sta dentro lo schema `storico`

* **La shadow è di chi possiede la madre.** Il generatore, creata e armata una
  tabella di storico, la **cede al proprietario della madre**: chiunque l'abbia
  creata, resta del proprietario, e le migrazioni non la saltano. Dettagli in
  [dbops.fn_ensure_storico_table](/dbzero/dbops/funzioni/fn_ensure_storico_table).
* **Il debito della mappa si vede anche fuori dalla CI.**
  [dbops.vw_storico_scope_da_dichiarare](/dbzero/dbops/views/vw_storico_scope_da_dichiarare)
  porta nel digest settimanale i tre motivi che il controllo asserisce in CI: una
  madre col trigger senza riga di mappa, una madre in RLS dichiarata `NESSUNO`, una
  riga di mappa senza più madre. Deve restare vuota.
* **Non tutto ciò che sta in `storico` è una shadow.** `comune_trasformazioni` e
  `stradario_trasformazioni` sono i **registri delle fusioni** di comuni e vie
  (scritti da `fn_admin_merge_*`; oggi nessuno li legge): non hanno una
  madre, non hanno il trigger e non entrano nella mappa. Una shadow orfana — una
  tabella di storico la cui madre non esiste più — non è ammessa: va cancellata, e
  con lei i suoi resti (trigger rimasti sul nome vecchio, righe di mappa,
  `audit_sources`, `storico_set_storicizza`). Una riga di registro dimenticata su
  una tabella dismessa la farebbe ri-armare a ogni `ci_apply`.
* ⚠️ **L'ordine delle migrazioni non è un dettaglio.** Il `DROP` di una tabella legacy
  sta in `90_end`, non in `00_schema`: un changeSet di `90_end` può pretendere che
  quella tabella esista ancora, e su un database ricostruito da zero `90_end` gira
  **dopo** tutto `00_schema`. Anticipare il `DROP` lo farebbe fallire.

---

## Perche JSONB per il campo `snapshot`

La scelta di usare JSONB per memorizzare lo stato del record, invece di replicare tutte le colonne della tabella operativa, ha tre motivazioni:

1. **Evoluzione dello schema**: aggiunta o rimozione di colonne nella tabella sorgente non richiede modifiche alla tabella di storico. Lo snapshot cattura sempre tutti i campi presenti al momento dell'evento.

2. **Integrita dei dati**: garantisce che ogni snapshot rifletta esattamente lo stato dell'intero record, senza omissioni ne disallineamenti.

3. **Query ad hoc**: permette estrazioni puntuali con funzioni JSON SQL (es. `snapshot->>'codice_fiscale'`).

**Trade-off:**

* Maggiore occupazione di spazio rispetto a colonne tipizzate
* Possibili impatti di performance per query su JSONB, mitigabili con indice GIN

---

## Il registro: quali tabelle si storicizzano

Una tabella si storicizza **se e solo se è nel registro**
[config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza). Il
registro è l'unico segno: lo legge il generatore che crea la tabella di storico, lo
legge l'automazione che monta il trigger, e lo legge il trigger stesso. Nessuna
colonna della riga lo cambia, e nessuna scrittura dell'applicazione lo spegne.

### La classe la decide il significato del dato

Lo storico risponde a una domanda: *com'era prima che qualcuno lo cambiasse?* Serve
solo dove la versione precedente non si ricostruisce da un'altra parte. Per questo la
classe di una tabella si sceglie da **che cosa è il dato**, non da quante righe ha:

| Classe | Che dato è | Esempi | Nel registro |
| --- | --- | --- | --- |
| **C — continuo** | un dato **deciso** da qualcuno | anagrafiche, parametri, permessi, prezzi, causali, pratiche | sì, classe `C` |
| **E — dall'emissione** | un **documento** il cui stato sta in un vocabolario del modello del documento: la bozza è lavoro, il documento emesso è un fatto | preventivi, ordini, DDT, resi e fatture di vendita, con le loro righe | sì, classe `E` |
| **nessuno** | un dato **calcolato** o **di lavoro**, un registro già append-only, un catalogo che cambia solo con una migrazione | righe e riepiloghi IVA di fattura, lavoro dei lotti, movimenti di magazzino, comuni | no |

* Un dato calcolato ha già la sua storia nel processo che lo calcola (il lotto, il suo
  stato, il `tx_id`, il giornale della pipeline): una versione a ogni ricalcolo sarebbe
  rumore.
* Un registro append-only (i movimenti di magazzino, gli eventi dei seriali, i
  movimenti del titolo IVA) non cambia le sue righe: si corregge aggiungendone una.
* Un catalogo che cambia solo con una migrazione ha la storia nel repository: il suo
  CSV e i suoi commit.
* Un catalogo che l'utente modifica dal **pannello di configurazione**
  ([config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili), `pannello = true`) è
  invece un dato deciso, anche se nasce da un seed: è nel registro, classe `C`. Una tabella
  che entra nel pannello entra anche nel registro e nella mappa dello scope, e prende le
  colonne di audit se non le ha. Lo presidia il pgTAP `storico/test-storico-tabelle-del-pannello-v1`.

### Un documento si storicizza dall'emissione

Per una tabella in classe `E` il trigger guarda lo **stato del documento**, e scrive una
versione solo se il documento era emesso o lo diventa:

* **Che cosa vuol dire «emesso»** lo dice il vocabolario degli stati, non un elenco di codici:
  per i documenti del modello è ogni stato che non è quello **iniziale** (la bozza, colonna
  `iniziale`); per la fattura è ogni stato in cui il fiscale è **congelato**
  ([config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale), colonna
  `congela_fiscale`), cioè da `DEFINITIVA`. `EMESSA` è ancora lavorazione della pipeline:
  rate, date e totali si rifanno, e il lotto può tornare in bozza o cancellarla.
* **Bozza → emesso**: si apre la prima versione, la riga emessa, valida dal momento
  dell'emissione, per la testata **e per ognuna delle sue righe**. La bozza non si salva.
* **Emesso → bozza**, dove la matrice lo ammette: si chiude la versione aperta della testata e
  delle sue righe, e non se ne apre una nuova; la riemissione ne apre un'altra per tutte. Nel
  mezzo la storia ha un vuoto, il tempo passato in bozza, e quello che le righe cambiano lì
  non si salva.
* **Bozza → bozza**: niente.
* **Bozza → annullato**: una versione, l'annullamento. Il documento non è mai stato un
  impegno, ma è stato annullato, e questo è un fatto.
* **Cancellazione di un emesso**: si scrive come in classe `C`, anche se oggi i controlli dei
  documenti ammettono la cancellazione solo in bozza.
* **Le righe seguono la loro testata.** Quando la testata non c'è più (la cancellazione a
  cascata), la riga guarda l'**archivio** del suo padre: si scrive se quell'archivio si chiude
  con una **cancellazione**, cioè se il padre, cancellandosi, ha lasciato la prova di un fatto;
  altrimenti tace. Nella cascata la testata scrive prima delle righe, e le righe prima dei loro
  figli: così la regola vale a ogni livello, e la cancellazione di una bozza non lascia niente.
* **La prima versione** di una tabella `E` non vale «da sempre»: vale dall'emissione, per la
  testata e per le righe che ha in quel momento; una riga aggiunta dopo l'emissione, dove il
  documento lo ammette, vale dalla propria nascita.
* **Riga e testata** si legano con la FK a cascata (`ON DELETE CASCADE`) verso un'altra tabella
  in classe `E`: è l'appartenenza, la stessa che porta via le righe quando si cancella la
  testata. Ogni tabella `E` è una testata del modello del documento oppure ne ha una sola. Quando
  non si sa dire se il documento è emesso (una tabella che non risale a una testata), il trigger
  scrive come per la classe `C`: nel dubbio si conserva.

Un documento resta in classe `C` finché il suo stato non è nel modello del documento: gli
**ordini** e i **DDT d'acquisto**, gli **inventari**, le **rettifiche** e i **trasferimenti** di magazzino
([magazzino.inventari](/dbzero/magazzino/tabelle/inventari),
[magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche),
[magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti), lo stato è un testo con un
controllo) e le **versioni di template**
([documenti.template_documenti_versioni](/dbzero/documenti/tabelle/template_documenti_versioni)).
Ci entrano quando il loro dominio li porta al modello del documento. Le **ricevute** dello shop
nascono già emesse e non hanno uno stato: sono in classe `C`.

### Come entra e come esce una tabella

* Il registro è un **seed dichiarato**: il CSV
  `80_data/sql/config/storico_set_storicizza.csv`, una riga per tabella con la sua
  classe. Una tabella è storicizzata perché qualcuno l'ha scritto lì.
* L'applicazione il registro lo **legge soltanto**: togliendo una riga spegnerebbe lo
  storico di una tabella.
* **Entrare**: la riga nel CSV, e la riga dello scope in
  [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy). Al giro
  delle automazioni nascono la tabella di storico e il trigger.
* **Uscire**: la riga si toglie dal CSV e dal registro (un `DELETE` in avanti), e
  così la riga dello scope. Il trigger tace da subito; al giro delle automazioni
  viene smontato. La tabella di storico **resta**, con le versioni già scritte: lo
  storico sopravvive alla fonte.

### Nessuna eccezione per riga o per scrittura

Un'operazione che deve riscrivere dati senza lasciare versioni (una migrazione, un
import, una normalizzazione di massa) la fa il **proprietario**, con il trigger
sospeso sulla tabella. L'applicazione non ha un modo di dirlo: né l'interfaccia né i
processi del backend, che per il database sono lo stesso ruolo.

⚠️ Sospendere un trigger è DDL: tiene un lucchetto esclusivo sulla tabella per tutta
la transazione. Va bene in una migrazione; su una tabella in uso blocca
l'applicazione.

Le madri non hanno una colonna che accenda o spenga lo storico: la classe la dice
solo il registro.

Da un punto di vista tecnico:

| Colonna       | Tipo        | Nullable | Default        | Descrizione                                             |
| ------------- | ----------- | :------: | -------------- | ------------------------------------------------------- |
| `table_name`  | TEXT, PK    |    no    | —              | Nome della tabella operativa, qualificato con lo schema |
| `classe`      | TEXT        |    no    | —              | `C` continuo, `E` dall'emissione                        |
| `data_insert` | TIMESTAMPTZ |    no    | `now()`        | Timestamp inserimento                                   |
| `user_insert` | TEXT        |    no    | `CURRENT_USER` | Utente inserimento                                      |

> Documentazione dettagliata: [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza)
> · controllo: `db/pgtap/storico/test-storico-dal-registro-v1.sql`

---

## Trigger function: `trgfn_storico_generic`

Questa e la trigger function centrale del sistema di storicizzazione. Viene eseguita `AFTER UPDATE OR DELETE`, per riga, su ogni tabella storicizzata: dopo che la riga è scritta. Gestisce la chiusura degli snapshot precedenti e la creazione di quelli nuovi.

Gira `SECURITY DEFINER` del proprietario, con `search_path` fissato: è lei, e non chi modifica la madre, a scrivere la tabella di storico (vedi [Chi scrive lo storico](#chi-scrive-lo-storico)). In testa controlla che la madre sia del proprietario, altrimenti solleva `E_SCRIPT_CHIAMATA_NON_VALIDA`.

Da un punto di vista tecnico:

**Parametri (via `TG_ARGV`):**

| Parametro    | Tipo | Descrizione                                                       |
| ------------ | ---- | ----------------------------------------------------------------- |
| `TG_ARGV[0]` | TEXT | Nome della colonna FK nella tabella storica (es. `'soggetto_id'`) |

**Flusso di esecuzione completo:**

### Fase 0 — La tabella è nel registro?

1. Verifica che la tabella sia registrata in `config.storico_set_storicizza`. Se non
   c'è, restituisce la riga senza scrivere niente: è il caso di una tabella appena
   uscita dal registro, che ha ancora il trigger finché il giro delle automazioni non
   lo smonta.
2. **Si scrive una versione?** È l'unico punto in cui il trigger decide, coi suoi motivi
   in fila (vedi [Niente versione se la riga non cambia](#niente-versione-se-la-riga-non-cambia)).
   Un `UPDATE` che non cambia la riga esce qui, senza scrivere. La `DELETE` scrive sempre.
3. Rileva il tipo della colonna PK nella tabella operativa (introspezione catalogo)

### Niente versione se la riga non cambia

Un `UPDATE` lascia una versione solo se la riga è cambiata. Il trigger confronta la riga
prima (`OLD`) e dopo (`NEW`) senza le **colonne tecniche**, che il database riscrive a ogni
salvataggio anche quando l'applicazione salva la riga identica: `data_update`,
`user_update`, `tx_id`. L'elenco ha una sede sola,
[`script.fn_colonne_tecniche`](/dbzero/script/funzioni/fn_colonne_tecniche). `data_insert` e
`user_insert` non ci sono: nessun trigger le riscrive, e un loro cambio è un cambio vero. Le
colonne generate sono nel confronto, come le altre.

Se il resto è uguale, la versione aperta resta quella del cambio precedente, col suo
`valid_from`: lo storico resta continuo. Da qui una conseguenza da sapere: `data_update` e
`user_update` della tabella operativa dicono l'**ultimo salvataggio**, la versione aperta
dello storico l'**ultimo cambio**. Chi chiede «chi ha modificato questa riga per ultimo?»
sceglie quale delle due domande sta facendo.

Il confronto vale perché il trigger dello storico è `AFTER` (vedi la regola 4 più sotto): la
riga che confronta, e che fotografa, è quella salvata, finita da tutti i `BEFORE` e con le
colonne generate calcolate.

⚠️ Montato `BEFORE`, cioè nella finestra fra un migrate che porta la funzione e il giro delle
automazioni che rimonta il trigger, o in un montaggio a mano, la funzione si comporta come
prima: le colonne generate restano fuori dal confronto e sono vuote nella versione. Le colonne
fuori dal confronto sono allora quelle di
[`script.fn_colonne_fuori_confronto`](/dbzero/script/funzioni/fn_colonne_fuori_confronto), le
stesse dei guard `BEFORE` che confrontano la riga. Il giro
delle automazioni chiude la finestra, e il pgTAP `storico/test-storico-dopo-la-scrittura-v1`
segnala ogni trigger dello storico che non è `AFTER`.

### Fase 1 — Recupero ID record

Ottiene l'ID del record: `OLD.id` per DELETE, `NEW.id` per UPDATE.

### Fase 2 — Creazione snapshot

Serializza il record come JSONB:

* UPDATE: `to_jsonb(NEW)` con `tipo_operazione = 2`
* DELETE: `to_jsonb(OLD)` con `tipo_operazione = 3`

### Fase 3 — Chiusura snapshot aperti

Aggiorna in `storico.<tabella>` tutti gli snapshot con `valid_to IS NULL` per lo stesso ID, impostando `valid_to = CURRENT_TIMESTAMP`. Usa SQL dinamico per la risoluzione tipo-sicura della colonna FK.

### Fase 4 — Inserimento nuovi snapshot

**4.1 — Snapshot iniziale (solo se non esistevano snapshot aperti):**

Se nessuno snapshot era aperto (prima storicizzazione del record), inserisce un record con `valid_from = '1950-01-01'` e `valid_to = CURRENT_TIMESTAMP`, `tipo_operazione = 1`. Questo rappresenta lo stato "originale" del record prima della modifica corrente, con `to_jsonb(OLD)`. Per la classe `E` la regola è un'altra (sezione «Un documento si storicizza dall'emissione»): all'emissione la prima versione è la riga emessa, e la versione iniziale di una riga aggiunta dopo vale dalla sua `data_insert`.

**4.2 — Snapshot finale (sempre):**

Inserisce il nuovo stato con `valid_from = CURRENT_TIMESTAMP` e `valid_to = NULL`. Per UPDATE contiene `to_jsonb(NEW)`, per DELETE contiene `to_jsonb(OLD)`.

Tutte e due le versioni portano `user_insert` (l'operatore) e `ruolo_sessione` (l'utente di connessione).

### Gestione errori

Ogni sezione ha un blocco EXCEPTION dedicato che logga via `script.fn_log_and_raise_error` con codici specifici:

* `E_SNAPSHOT_ID_NOT_FOUND` — errore nel recupero dell'ID
* `E_SNAPSHOT_CLOSE_ERROR` — errore nella chiusura degli snapshot aperti
* `E_SNAPSHOT_INIT_INSERT_ERROR` — errore nell'inserimento dello snapshot iniziale
* `E_SNAPSHOT_FINAL_INSERT_ERROR` — errore nell'inserimento dello snapshot finale

> Documentazione dettagliata: [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic)

---

## Funzioni di consultazione

### `fn_get_snapshot_as_of` — snapshot a una data

Restituisce lo snapshot JSONB di un record a un dato istante temporale. Se non trova snapshot nello storico, serializza la riga corrente dalla tabella operativa come fallback.

Da un punto di vista tecnico:

| Parametro  | Tipo      | Descrizione                                            |
| ---------- | --------- | ------------------------------------------------------ |
| `p_schema` | TEXT      | Schema della tabella originaria                        |
| `p_table`  | TEXT      | Nome della tabella (uguale in operativo e storico)     |
| `p_id`     | TEXT      | PK del record originario (passato come TEXT)           |
| `p_fk_col` | TEXT      | Nome della colonna FK in storico (es. `'soggetto_id'`) |
| `p_as_of`  | TIMESTAMPTZ | Istante di validita desiderato                       |

**Restituisce:** `JSONB` — lo snapshot del record, o NULL se non trovato.

**Logica:**

1. Verifica l'esistenza della tabella storica e rileva il tipo della colonna FK
2. Cerca in `storico.<tabella>` lo snapshot valido **dello schema chiesto**: `origine_schema = p_schema AND valid_from <= p_as_of AND (valid_to > p_as_of OR valid_to IS NULL)`
3. Se trovato: restituisce lo snapshot
4. Se non trovato: serializza la riga corrente dalla tabella operativa (`to_jsonb(t)`)

Per una tabella in classe `E` il ripiego sulla riga corrente non vale: senza una versione valida alla data
la risposta è NULL. Una data prima dell'emissione, o nel tempo passato in bozza, chiede com'era un documento
che a quella data non era un fatto, e la riga di oggi sarebbe una risposta falsa. Un documento emesso ha
sempre una versione dall'emissione in poi, per la testata e per le righe.

⭐ **Le madri omonime non si confondono.** Una tabella di storico può essere condivisa (`storico.ddt`,
`storico.ordini` e le loro righe, che `acquisti` e `vendite` scrivono insieme, vedi
[Di chi è una versione](#di-chi-e-una-versione-lo-scope-congelato)), e due documenti possono avere lo stesso
id. Il filtro su `origine_schema`, lo stesso che usa il trigger quando chiude la versione aperta, dà la
versione della madre chiesta. Vale anche per `fn_get_record_id_as_of` e per il confronto fra versioni del
registro delle modifiche (`script.fn_audit_summary`). Oggi nessun lettore di produzione chiama le due funzioni
di lettura a una data.

**Esempio:** una riga sola, con lo snapshot risultante. Vedi
[Area tecnica](#area-tecnica-esempi).

> Documentazione dettagliata: [script.fn_get_snapshot_as_of](/dbzero/script/funzioni/fn_get_snapshot_as_of)

---

### `fn_get_record_id_as_of` — ID record storico a una data

Restituisce solo l'ID (come TEXT) della versione valida a un dato istante: l'`id` della riga nella tabella di storico, non quello della riga originaria. A differenza di `fn_get_snapshot_as_of`, non ha fallback sulla tabella operativa: cerca esclusivamente nello storico, con lo stesso limite sulle madri omonime.

Da un punto di vista tecnico:

| Parametro  | Tipo      | Descrizione                      |
| ---------- | --------- | -------------------------------- |
| `p_schema` | TEXT      | Schema della tabella originaria  |
| `p_table`  | TEXT      | Nome della tabella               |
| `p_id`     | TEXT      | PK del record originario         |
| `p_fk_col` | TEXT      | Nome della colonna FK in storico |
| `p_as_of`  | TIMESTAMPTZ | Istante di validita desiderato |

**Restituisce:** `TEXT` — l'ID del record storico, o NULL se nessuno snapshot valido.

> Documentazione dettagliata: [script.fn_get_record_id_as_of](/dbzero/script/funzioni/fn_get_record_id_as_of)

---

## Provisioning automatico

Il sistema di storicizzazione si integra con il framework di automazione DB tramite due tipi di regole in `dbops.automation_rules_tbl`.

### Provisioning tabelle: `fn_run_automations_storico_provision`

Questa funzione scorre le tabelle nell'ambito registrate in `config.storico_set_storicizza` e crea la corrispondente tabella nello schema `storico`, se manca. Una tabella fuori dal registro non la riceve; una tabella di storico che esiste già resta anche quando la madre esce dal registro.

Da un punto di vista tecnico:

| Parametro     | Tipo    | Descrizione |
| ------------- | ------- | ----------- |
| `p_exec_mode` | TEXT    | Il giro della corsa: i chiamanti passano `CI` (convergenza del rilascio) o `SCHEDULED` (job pgAgent). Valgono le regole con `exec_mode` = `AUTO` o uguale a questo valore |
| `p_schemas`   | TEXT[]  | Schemi da processare (NULL = tutti) |
| `p_dry_run`   | BOOLEAN | Simulazione senza DDL |

**Flusso:**

1. Risolve l'ambito (esclude lo schema `storico`)
2. Tiene le tabelle registrate in `config.storico_set_storicizza`
3. Applica regole `STORICO_PROVISION` da `automation_rules_tbl`
4. Per ogni tabella idonea: chiama `fn_ensure_storico_table`

### Creazione DDL: `fn_ensure_storico_table`

Funzione idempotente che crea la tabella di storico con la struttura standard se non esiste gia.

| Parametro            | Tipo    | Descrizione                    |
| -------------------- | ------- | ------------------------------ |
| `p_schema_base`      | TEXT    | Schema della tabella operativa |
| `p_table_base`       | TEXT    | Nome della tabella operativa   |
| `p_fk_col`           | TEXT    | Nome colonna FK nello storico  |
| `p_create_gin_index` | BOOLEAN | Creare indice GIN su snapshot  |
| `p_dry_run`          | BOOLEAN | Simulazione                    |

**Azioni:**

* Rileva la PK mono-colonna della tabella operativa e il suo tipo
* Crea `storico.<tabella>` con la struttura standard
* Crea indice su FK e opzionalmente indice GIN su snapshot
* Se la tabella esiste gia: return immediato (idempotente)
* Non crea FOREIGN KEY (scelta deliberata)
* **Dà alla shadow la sua forma** chiamando `fn_storico_arma_scope`: lo scope
  (`origine_schema`, `scope_emittente_fiscale_id`, RLS di lettura se la mappa dice
  che la madre è protetta), il default di `user_insert`, la colonna `ruolo_sessione`
  e la sola lettura per l'applicazione. È anche la convergenza delle shadow che
  esistono già, a ogni migrazione
* **Cede la shadow al proprietario della madre**, se chi la crea può farlo;
  altrimenti `WARN` nell'audit e nessun errore

### Provisioning trigger: `fn_run_automations_storico`

Converge nei due sensi: monta il trigger `AFTER UPDATE OR DELETE`, per riga, sulle tabelle registrate che hanno la tabella di storico, e lo **smonta** da quelle fuori dal registro. Un montaggio in un'altra forma lo rimonta.

| Parametro     | Tipo    | Descrizione |
| ------------- | ------- | ----------- |
| `p_exec_mode` | TEXT    | Il giro della corsa: i chiamanti passano `CI` (convergenza del rilascio) o `SCHEDULED` (job pgAgent). Valgono le regole con `exec_mode` = `AUTO` o uguale a questo valore |
| `p_schemas`   | TEXT[]  | Schemi da processare (NULL = tutti) |
| `p_dry_run`   | BOOLEAN | Simulazione senza DDL |

**Flusso:**

1. Risolve l'ambito (esclude `storico`)
2. Per ogni tabella fuori dal registro: toglie ogni trigger su `script.trgfn_storico_generic`, con qualunque nome, e lo scrive nell'audit (`DROP_TRIGGER_UD`; in dry run `DRYRUN_DROP_TRIGGER_UD`). La tabella di storico resta
3. Per ogni tabella registrata: verifica che `storico.<tabella>` esista
4. Risolve la colonna FK (default `<tabella>_id`, override via `STORICO_FK`)
5. Genera il nome trigger dal template della regola, obbligatorio (nel seed: `trg_{table}_z90_storico_upd_dlt`)
6. Legge i trigger della tabella su `script.trgfn_storico_generic`, con qualunque nome (il trigger si riconosce dalla funzione), e la loro forma
7. Se nessuno è `AFTER UPDATE OR DELETE` per riga: smonta quelli in un'altra forma e crea il trigger col nome del passo 5, nello stesso blocco. Se il nome è preso da un trigger di un'altra funzione il blocco si annulla e la tabella tiene il montaggio che aveva (`WARN`, `SKIP_EXISTS`). Il trigger nuovo prende lo stato di accensione di quello che sostituisce: uno sospeso resta sospeso. Nell'audit: `REMOUNT_TRIGGER_UD`
8. Se uno è giusto e accanto ce ne sono altri: smonta gli altri (`DROP_TRIGGER_UD`), perché due trigger dello storico scriverebbero due versioni

⭐ **Il trigger si riconosce dalla funzione, mai dal nome**, sia per montarlo sia per
smontarlo: nella storia del progetto lo stesso trigger ha avuto tre forme di nome, e un
`DROP TRIGGER IF EXISTS` su un nome non aggancia le altre due.

**Naming convention del trigger:** la forma è `trg_<tabella>_z90_storico_upd_dlt`.
L'infisso `_z90_` dice la zona degli effetti finali. Non è il nome a far scattare lo
storico dopo guard e derivazioni: è `AFTER`, e scatta dopo ogni `BEFORE` qualunque nome
abbia.

> ⚠️ **Non esiste nessun trigger che cominci per `trgx_`**: i trigger di
> storicizzazione usano tutti la forma qui sopra. Chi li cercasse per quel prefisso
> non ne troverebbe nemmeno uno.

---

## Flusso operativo completo

```mermaid
flowchart TD
    A[Tabella operativa nel registro] --> B{Regola STORICO_PROVISION?}
    B -->|Si| C[fn_ensure_storico_table<br/>crea storico.tabella]
    B -->|No| D[Creazione manuale DDL]
    C --> E{Regola STORICO?}
    D --> E
    E -->|Si| F[fn_run_automations_storico<br/>crea trigger AFTER UPDATE/DELETE]
    E -->|No| G[Creazione manuale trigger]
    F --> H[Trigger attivo]
    G --> H
    H --> I[UPDATE o DELETE su record]
    I --> J{Tabella nel registro?}
    J -->|No| K[Skip - nessuno snapshot]
    J -->|Si| L[trgfn_storico_generic]
    L --> M[Chiude snapshot aperti<br/>valid_to = CURRENT_TIMESTAMP]
    M --> N{Primo snapshot?}
    N -->|Si| O[INSERT snapshot iniziale<br/>1950-01-01 a now]
    N -->|No| P[Continua]
    O --> P
    P --> Q[INSERT snapshot finale<br/>now a NULL]
```

---

## Regole di dominio

1. **Una tabella di storico per ogni tabella operativa**: la tabella ha lo stesso nome ma vive nello schema `storico`. La PK e indipendente (BIGSERIAL), non collegata alla PK operativa.

2. **Nessuna FK esplicita**: la colonna `<entita>_id` nello storico non ha vincolo FOREIGN KEY verso la tabella operativa. Questo evita blocchi su DELETE e CASCADE indesiderati.

3. **Snapshot immutabili**: i record nello storico non vengono mai aggiornati nel contenuto. L'unica modifica e la chiusura dell'intervallo di validita (`valid_to`), che fa il trigger.

3-bis. **Lo storico lo scrive solo il trigger**, come proprietario: l'applicazione lo legge e basta (vedi [Chi scrive lo storico](#chi-scrive-lo-storico)).

4. **Trigger AFTER, non BEFORE**: il trigger è `AFTER UPDATE OR DELETE`, per riga. Una versione è la riga com'è salvata: finita da tutti i `BEFORE`, in qualunque ordine si chiamino, e con le colonne generate calcolate. Una cancellazione regge come prima, anche a cascata: le azioni delle FK accodano i trigger `AFTER` della figlia dopo quello del padre, che ha già scritto la sua versione quando la figlia ne risolve lo scope. La garanzia che ne discende: ⛔ **un trigger `AFTER` di una tabella storicizzata non riscrive la propria tabella** (la regola e il perché in [Linee guida Trigger](/linee-guida-trigger#before-e-after-che-cosa-vede-il-trigger)). Il pgTAP `storico/test-storico-dopo-la-scrittura-v1` presidia la forma del montaggio e questa regola.

5. **Infisso `_z90_`** (forma `trg_<tabella>_z90_storico_upd_dlt`): la zona degli effetti finali. Sulle tabelle storicizzate il prefisso di schema non si usa nei nomi dei trigger, perché romperebbe l'ordine delle fasi fra i `BEFORE` della tabella ([Linee guida Trigger](/linee-guida-trigger)).

6. **Il registro decide, non una colonna**: una tabella è storicizzata se è in `config.storico_set_storicizza`, e allora lo è sempre: a ogni modifica che cambia la riga e a ogni cancellazione. Fuori dal registro non lascia versioni.

7. **La classe la dice il significato del dato**: continuo per un dato deciso, dall'emissione per un documento, nessuno storico per un dato calcolato, di lavoro, già registro o solo di seed (vedi [Il registro](#il-registro-quali-tabelle-si-storicizzano)).

8. **Idempotenza del provisioning**: sia `fn_ensure_storico_table` sia `fn_run_automations_storico` sono idempotenti — sicure da rieseguire.

9. **Snapshot iniziale retrodatato**: alla prima storicizzazione, viene creato un record con `valid_from = '1950-01-01'` che rappresenta lo stato "originale" del record prima di qualsiasi modifica tracciata. Per la classe `E` la prima versione vale invece dall'emissione (vedi la sezione «Un documento si storicizza dall'emissione»).

---

## Best practice

* **Usare il provisioning automatico** — non creare tabelle di storico e trigger manualmente. Le regole `STORICO_PROVISION` e `STORICO` in `automation_rules_tbl` garantiscono struttura e naming coerenti
* **Una tabella nuova di dati decisi entra nel registro** dal suo CSV, con la classe, e con la riga dello scope in `dbops.storico_scope_policy`
* **Usare `fn_get_snapshot_as_of` per le query storiche** — non interrogare direttamente le tabelle di storico salvo per analisi massive. Sulle tabelle di storico condivise (DDT e ordini, d'acquisto e di vendita) la funzione filtra da sé la madre chiesta; una query scritta a mano deve filtrare `origine_schema`
* **Valutare l'indice GIN** per tabelle con molti record storici e necessita di query su campi specifici dello snapshot (`snapshot->>'campo'`)
* **Non creare FK tra storico e tabella operativa** — la scelta e deliberata e non deve essere aggirata
* **Verificare con dry-run** prima di applicare il provisioning in produzione: `SELECT dbops.fn_run_automations_storico_provision('CI', NULL, true);`

---

## Diagrammi ER

### Modello di storicizzazione

```mermaid
erDiagram
    tabella_operativa {
        bigint id PK
        text campo_1
        text campo_N
    }

    storico_tabella {
        bigserial id PK
        bigint entita_id
        timestamptz valid_from
        timestamptz valid_to
        jsonb snapshot
        smallint tipo_operazione
        char change_type
        text user_insert
        timestamptz data_insert
        uuid tx_id
    }

    storico_set_storicizza {
        text table_name PK
        text classe
    }

    tabella_operativa ||--o{ storico_tabella : "storicizzato in"
    storico_set_storicizza ||--|| tabella_operativa : "la registra, con la classe"
```

### Framework di automazione

```mermaid
erDiagram
    automation_rules_tbl {
        bigint id PK
        text rule_type
        text target_schema
        text target_table
        text name_template
        jsonb params
    }

    fn_run_automations_storico_provision {
        text crea_tabelle_storico
    }

    fn_run_automations_storico {
        text crea_trigger_storico
    }

    fn_ensure_storico_table {
        text DDL_idempotente
    }

    automation_rules_tbl ||--|{ fn_run_automations_storico_provision : "regole STORICO_PROVISION"
    automation_rules_tbl ||--|{ fn_run_automations_storico : "regole STORICO"
    fn_run_automations_storico_provision ||--|{ fn_ensure_storico_table : "chiama per ogni tabella"
```

---

## Area tecnica — esempi

### Leggere uno snapshot a una data

Una riga sola: l'oggetto JSONB del soggetto 123 come era il 15 giugno 2025.

```sql
SELECT script.fn_get_snapshot_as_of(
  'anagrafiche', 'soggetti', '123', 'soggetto_id', '2025-06-15 00:00+02'::timestamptz
);
```

---
{% include-markdown "signature-core.md" %}
