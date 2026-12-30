# Brief DB — Una riga aggiunta dal pannello non deve essere riscritta da un aggiornamento

> **Aperto il** 2026-12-29 · **Ultima revisione:** 2026-12-29
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid. **A chi:** Tid, team DB.
> **Origine:** la verifica critica di
> [brief-db-be-fe-tipi-di-listino-per-utility](../../work-in-progress/brief-db-be-fe-tipi-di-listino-per-utility.md) (Q-4 e §9, V2).

## ✅ Chiuso e archiviato — 2026-12-29

**Riparte: nessuno.** I due giri DB (P-1 … P-7, §5-quater; R-2, §5-sexies) sono applicati su dbdev e sullo scratch, i pgTAP
sono verdi dal runner di Tid e la doc auto-generata è rigenerata. Al backend non resta niente da fare.
Il tema vicino del §5-ter, la **modifica** dal pannello che si perde al migrate, è una voce del
[registro dei residui](../../work-in-progress/registro-residui-aperti.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Q-1: A per tutte, C solo dove il codice interno ha un senso suo (2026-12-29) | §4 | — |
| 2 | ✅ sessione DB | Il censimento sul catalogo vivo e il piano a spunta (2026-12-29) | §5, §5-bis | 1 |
| 3 | ✅ Tid | D-1 … D-3 come proposte, e il via (2026-12-29) | §5-bis | 2 |
| 3-bis | ✅ Tid | Q-2-bis: il perimetro si prende dalla radice, col registro (2026-12-29). Supera Q-2 | §5-ter | — |
| 4 | ✅ sessione DB | Il giro DB, P-1 … P-7, provato sullo scratch (2026-12-29) | §5-quater | 3, 3-bis |
| 5 | ✅ Tid | Apply e `ci_apply` (14:42), verifica critica, pgTAP verdi, doc auto-generata; commit della sessione DB su sua richiesta (2026-12-29) | §5-quater | 4 |
| 6 | ✅ team BE/FE | R-1: il censimento dei codici e degli `id` fissi (2026-12-29) | §5-quinquies | — |
| 7 | ✅ Tid | Q-3: A, il lucchetto su `template_flussi.codice` e `handler_flussi.handler_key` (2026-12-29) | §5-quinquies | 6 |
| 8 | ✅ sessione DB | R-2: il lucchetto sulle due colonne, scritto e provato in `ROLLBACK` sullo scratch (2026-12-29) | §5-sexies | — |
| 9 | ✅ Tid | Apply di R-2 su dbdev e scratch (16:13 e 16:14), pgTAP verdi, doc auto-generata rigenerata (2026-12-29) | §5-sexies | 8 |
| 10 | ✅ sessione DB | Il brief in `work-done/` (2026-12-29) | §6 | 9 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente.

**I numeri dei changeSet** (Tid, 2026-12-29): questa sessione usa i `20261228-nn`, l'altra sessione DB i `20261229-nn`.
`scripts/prossimo_changeset.py` propone la data più recente, quindi qui il numero si legge a mano: l'ultimo usato è
`20261228-20`.

---

## 1. Il difetto

Il pannello di configurazione lascia aggiungere righe a molte tabelle: un'unità di misura, una modalità di pagamento,
una natura IVA. La riga nuova prende il primo numero libero (`id`), perché il pannello non scrive mai l'`id`
(`config.fn_pannello_colonne_scrivibili` lo esclude).

Il programma, quando si aggiorna, ricarica quelle stesse tabelle dal suo CSV. Su sedici di esse cerca la riga **per
`id`**, e l'`id` lo porta scritto nel CSV.

**Il caso.** L'azienda crea dal pannello l'unità «Pallet», che prende il numero 18. Una versione successiva del programma
porta una sua unità col numero 18. L'aggiornamento trova la riga 18 e la riscrive: «Pallet» diventa l'unità del
programma, e ogni articolo a pallet si ritrova con un'altra unità di misura. **Nessun errore.**

**Classe A**: dati sbagliati senza un errore, anche su tabelle fiscali (natura IVA, assoggettamenti, modalità di
pagamento).

## 2. Dove vale

Censimento del 2026-12-29, letto da `tabelle_gestibili.csv`, dai caricamenti di `80_data` e dalla doc auto-generata.
Ripetuto sul catalogo vivo lo stesso giorno, con lo stesso esito (§5). Le tabelle del pannello che accettano righe nuove
(`pannello` e `ammette_righe_nuove` veri) sono 64.

| Gruppo | Quante | Se il programma riusa un `id` dell'azienda | Classe |
| --- | --- | --- | --- |
| **Senza lucchetto, seed cercato per `id`** | 16 | La riga dell'azienda viene riscritta, senza errore | **A** |
| `codice_interno` col lucchetto di colonna | 44 | Il lucchetto rifiuta (`E_CODICE_NON_MODIFICABILE`): la riga resta, ma **l'aggiornamento si ferma** | B |
| Senza lucchetto, nessun caricamento per chiave trovato | 4 | Niente. ⚠️ Lo script cerca solo i `loadUpdateData`: da ricontrollare | — |

**Le sedici:** `catalogo.unita_misura`, `config.aspetti_beni`, `config.causali_trasporto`, `config.classi_utenze`,
`config.conti_contabili`, `config.forme_giuridiche`, `config.iva_assoggettamenti`, `config.iva_natura`, `config.lingue`,
`config.modalita_pagamento`, `config.tipi_utenze`, `pratiche.handler_flussi`, `pratiche.template_flussi`,
`vendite.articoli_gruppi`, `vendite.articoli_spesa`, `vendite.articoli_tipologie`.

Quattordici hanno un `UNIQUE` sul codice: ferma solo il caso in cui il codice nuovo c'è già in un'altra riga.
`config.forme_giuridiche` e `pratiche.template_flussi` non hanno nemmeno quello. In tutte e sedici l'`id` è `integer` o
`bigint`.

**La radice è una sola, per tutte e sessanta:** il programma e l'azienda prendono i numeri dalla stessa fila. Nelle 44 il
lucchetto trasforma il danno in un aggiornamento fermo; nelle 16 niente lo ferma.

## 3. Che cosa esiste già

| Che cosa | Dove | Che cosa copre |
| --- | --- | --- |
| Il lucchetto sul `codice_interno` | `script.trgfn_lock_columns`, automatico dove la colonna c'è | Le 44: la riga non si riscrive |
| Il riallineamento delle sequenze | `90_end/20260818-72`, a ogni migrate, senza mai arretrare | La riga nuova del pannello non prende un numero **già usato**. Non impedisce al CSV di usare **dopo** un numero preso dall'azienda |
| La chiave naturale del caricamento | linee guida SQL §11.2: «la chiave consigliata di un mirror resta quella naturale» | Solo i caricamenti già scritti così (tre fra le 64) |
| Il seed di primo impianto | linee guida SQL §11.7, `script.trgfn_seed_primo_impianto` | ⚠️ Corretta il 2026-12-29 (§5-ter): sulle tabelle **iscritte** protegge anche la riga **nata** dall'azienda. Delle 64 è iscritta una sola, `config.tipi_garanzia` |
| Un intervallo di numeri scelto a mano | `config.profili_accesso` («id range dedicato 9001-9003», pagina `manual/`); gli id 9001 … 9015 di sei CSV | Il precedente della strada A, al rovescio e tabella per tabella: lì è il programma che si mette in alto |

Nessun brief e nessuna guida trattano il caso per le tabelle non iscritte al primo impianto. La guida
[configurazione-iniziale-e-aggiornamenti](../../../guide/configurazione-iniziale-e-aggiornamenti.md) §1 dice che le regole
del programma «l'azienda non le modifica», e non nomina la riga che l'azienda **aggiunge** a una di quelle tabelle.

## 4. Le decisioni

### Q-1 — La strada ✅ Tid, 2026-12-29: A per tutte; C solo dove il codice interno ha un senso suo

| Strada | Che cosa vuol dire | Pro | Contro |
| --- | --- | --- | --- |
| **A. Due file di numeri** | I numeri bassi sono del programma, quelli dell'azienda partono da una soglia alta. La sequenza di ogni tabella del pannello parte dalla soglia; un controllo rifiuta un CSV con un `id` sopra la soglia | Un meccanismo solo per tutte e 64. I CSV restano come sono, e anche quelli che citano queste tabelle per `id`. Nelle 44 toglie anche l'aggiornamento fermo | È una convenzione: regge finché il controllo sul CSV c'è. Le righe già create dal pannello sotto la soglia restano dove sono |
| B. Il caricamento cerca per codice | I sedici CSV perdono l'`id` e si cercano per `codice`, come dicono le linee guida | È la forma consigliata | Sedici caricamenti da ri-ancorare, e i CSV che citano queste tabelle per numero vanno rivisti. Serve fermare il `codice` delle righe del programma. Due delle sedici non hanno un codice unico |
| C. Il `codice_interno` col lucchetto anche sulle sedici | Le sedici diventano come le 44 (l'idea di Tid per `config.utilities`) | Il meccanismo c'è già | Ferma il danno ma non il problema: l'aggiornamento si blocca, e qualcuno deve cambiare numero a mano. Serve decidere il `codice_interno` delle righe nate dal pannello |

**A e C non sono alternative: fanno due mestieri** (ragionamento con Tid, 2026-12-29, che tende a C perché le altre 44
hanno già il `codice_interno`).

- **C è un allarme.** Quando il numero coincide, la riga dell'azienda si salva e l'aggiornamento si ferma. Per ripartire
  bisogna dare alla riga del programma un numero che nessuna installazione ha già: cioè decidere, quel giorno e con un
  cliente fermo, proprio la regola della strada A. C da sola rimanda la decisione, non la evita. Vale già oggi per le 44.
- **A è la prevenzione.** I numeri non coincidono più, quindi l'allarme non ha motivo di suonare. Vale per tutte e 64
  con un meccanismo solo.
- **Che cosa costa C sulle sedici:** una colonna nuova su sedici tabelle, il suo valore per ogni riga dei CSV, e un campo
  in più che l'operatore scrive quando crea la riga dal pannello (nelle 44 lo scrive già). Su tabelle dove il programma
  non cerca nessuna riga per `codice_interno`, la colonna servirebbe solo da lucchetto.
- **Che cosa manca ad A da sola:** se un giorno la convenzione salta, sulle sedici il danno torna silenzioso. La rete è
  il controllo sul CSV (un `id` sopra la soglia non passa) più il pgTAP di P-5.

Le combinazioni possibili: **A per tutte** (prevenzione, rete nel controllo sul CSV); **A per tutte e C sulle sedici**
(prevenzione e allarme nel database, al costo scritto sopra); **solo C** (allarme senza prevenzione).

**Deciso (Tid, 2026-12-29): A per tutte.** In più, C sulle sole tabelle delle sedici dove il programma cerca davvero una
riga per codice: quali sono lo dice il censimento. ⚠️ Esito (§5, C-e): lato database nessuna; manca la risposta del backend (R-1). Dove il `codice_interno` servirebbe solo da lucchetto non si
aggiunge.

**La proposta, com'era:** A. Toglie la causa (la fila dei numeri in comune) invece di fermarne l'effetto, e copre in un colpo le
16 e le 44. La soglia e il punto in cui si imposta la sequenza si scrivono dopo il censimento sul catalogo. Il progetto
non è in produzione: non ci sono installazioni con righe da spostare.

### Q-2 — Il perimetro ⚠️ superata da Q-2-bis (§5-ter) lo stesso giorno: era «tutte le tabelle del pannello con righe nuove»

| Strada | Che cosa entra |
| --- | --- |
| **A. Tutte le tabelle del pannello che accettano righe nuove** | Le 16 (classe A) e le 44 (classe B), più quelle che il pannello accoglierà domani: la regola si legge da `config.tabelle_gestibili`, non da un elenco |
| B. Solo le sedici | Le 44 restano con l'aggiornamento che si ferma |

**Proposta: A**, se Q-1 è A: il costo è lo stesso. Con le strade B o C di Q-1 il perimetro largo costa molto di più, e va
rivisto.

⚠️ Fuori perimetro in ogni caso: le tabelle scritte dall'applicazione **fuori dal pannello** (le due matrici delle
utility, per esempio). Hanno la stessa radice: §5-bis, «Che cosa resta fuori».

## 5. Il censimento sul catalogo vivo (2026-12-29)

Fatto in sola lettura sul database di sviluppo, come `zeroerp_owner`. Conferma il §2: 64 tabelle, 44 col lucchetto sul
`codice_interno`, 20 senza (le sedici col seed cercato per `id`, più `config.ambiti`, `config.categoria_accisa`,
`config.valute`, `vendite.area_geografica_fatturazione`).

| # | Che cosa ha trovato | Che cosa ne segue |
| --- | --- | --- |
| C-a | In 63 tabelle l'`id` è un'identity `BY DEFAULT`; 61 sono `integer` o `bigint` | La soglia si imposta sulla sequenza, con un meccanismo solo |
| C-b | Due tabelle hanno l'`id` `smallint` (`pagamenti.vendite_contabili_stati`, `pagamenti.vendite_contabili_righe_stati`): il numero massimo è 32.767 | Per loro la soglia è più bassa (D-2) |
| C-c | `vendite.stati_commessa` ha l'`id` **senza identity e senza default** | Una riga nuova dal pannello non può nascere: è un difetto a parte, classe B, che si chiude qui (D-3) |
| C-d | I CSV del programma usano già numeri alti: fino a 9015 in `pratiche.template_flussi`, 9001 … 9005 in altre cinque tabelle | La soglia sta sopra. E su quelle tabelle il prossimo numero dell'azienda e il prossimo del programma oggi **coincidono** |
| C-e | Nessuna funzione del database cerca una riga delle 20 tabelle senza lucchetto confrontando il codice con un valore fisso. L'unica è `anagrafiche.fn_provisiona_dati_di_sviluppo` (`SRL`, `EUR`), che prepara i dati di sviluppo. ⚠️ Cercato per espressione regolare nei corpi delle funzioni: le viste e il backend non sono coperti | **C non entra su nessuna delle sedici**, salvo ciò che risponde il backend (R-1) |
| C-f | Le FK che puntano a queste tabelle sono molte: 27 verso `config.lingue`, 26 verso `catalogo.unita_misura` e `config.utilities` | Conferma la classe A: una riga riscritta cambia significato a tutto ciò che la cita |

## 5-bis. Il piano a spunta

**Un giro DB solo; al backend una sola domanda, che non blocca.**

### Le tre decisioni piccole ✅ Tid, 2026-12-29: come proposte

| # | Che cosa | Proposta |
| --- | --- | --- |
| D-1 | La soglia | **100.000**: sotto è del programma, da lì in su dell'azienda |
| D-2 | La soglia delle tabelle `smallint` | ⚠️ ~~20.000~~ → **10.000** (Tid, 2026-12-29, dopo la segnalazione del §5-quater): all'azienda restano 22.767 numeri |
| D-3 | `vendite.stati_commessa` | L'`id` diventa un'identity come nelle altre |

### I passi

- [x] **P-0. Il registro** (aggiunto con Q-2-bis) — 2026-12-29. `dbops.seed_tabelle_per_id`, una riga per tabella
  il cui CSV di seed porta l'`id`; il suo CSV e il mirror per chiave naturale.
- [x] **P-1. Chi è nel perimetro lo dice una funzione sola** — 2026-12-29. `dbops.fn_tabelle_id_riservato()` legge il
  registro (⚠️ la prima stesura leggeva `config.tabelle_gestibili`: superata da Q-2-bis prima di essere applicata).
- [x] **P-2. `vendite.stati_commessa`**: l'identity sull'`id` (D-3) — 2026-12-29.
- [x] **P-3. Le sequenze partono dalla soglia** — 2026-12-29. Un passo di `90_end`, a ogni migrate, dopo il
  riallineamento che c'è già (`20260818-72`); non arretra mai. Vale da zero, sul database di sviluppo e su una tabella
  iscritta dopo.
- [x] **P-4. Il controllo sui file** — 2026-12-29. Due regole in `scripts/guardrail_forme_changeset.py`:
  `seed-id-non-iscritto` (un caricamento con l'`id` su una tabella che non è nel registro) e `csv-id-sopra-soglia` (un
  `id` del CSV dalla soglia in su).
- [x] **P-5. Il pgTAP, che si costruisce i dati** — 2026-12-29. Nove asserzioni: il perimetro, ogni riga del registro
  è una tabella viva, le soglie, la postura di ogni sequenza, la riga nata senza `id`.
- [x] **P-6. Le righe già nate sotto soglia** — 2026-12-29. Restano dove sono; è scritto nel changeSet di P-3.
- [x] **P-7. La documentazione** — 2026-12-29. Linee guida SQL §11.2, guida configurazione-iniziale-e-aggiornamenti §1 e
  §7, le pagine `manual/` del registro e della funzione. ⚠️ La pagina di `config.tabelle_gestibili` non si tocca più: il
  perimetro non è il pannello.

I numeri dei changeSet: vedi la regola in testa (i `20261228-nn`).

### La richiesta al team BE/FE (una, e non blocca il giro DB)

- [x] **R-1.** ✅ 2026-12-29, risposta in §5-quinquies. Censire se il backend o il frontend cercano una riga di una delle venti tabelle senza lucchetto (elenco
  in testa al §5) confrontando il **codice** con un valore fisso, o il suo **`id`** con un numero scritto nel codice. Se
  sì, quella tabella è candidata al `codice_interno` col lucchetto (strada C di Q-1), e torna qui come giro in più.
  L'elenco delle tabelle è chiuso; quello dei file no.

### Che cosa resta fuori, e perché

- ⚠️ ~~Le tabelle scritte dall'applicazione fuori dal pannello~~: **dentro** dal 2026-12-29, con Q-2-bis (§5-ter).
- **La strada B** (cercare per codice): scartata in Q-1.

## 5-ter. «Non l'avevamo già risolto?» — la verifica chiesta da Tid (2026-12-29)

A giro iniziato Tid ha ricordato un meccanismo già costruito perché gli `id` non fossero riscritti con un altro
significato. **C'è, ed è il seed di primo impianto.** La prima stesura del §3 lo descriveva male.

**Che cosa fa** (letto nel corpo di `script.trgfn_seed_primo_impianto` e nella guida automazione-db §4.9). Su una
tabella iscritta in `dbops.automazione_seed_primo_impianto`, quando il programma aggiorna una riga che **non** è nel
registro delle righe di seed (`dbops.seed_righe`), cioè una riga creata dall'azienda, il trigger rimette i valori di
prima e scrive un avviso: «riga creata dall'installazione, non riscritte le colonne…». La riga dell'azienda è salva.

**Perché non basta, per queste tabelle:**

| Limite | Che cosa vuol dire |
| --- | --- |
| Vale solo dove la tabella è iscritta | Sul catalogo vivo, delle 64 tabelle del pannello con righe nuove ha il trigger **una** (`config.tipi_garanzia`). Le sedici del §2 no |
| Salva la riga dell'azienda, ma perde quella del programma | Il caricamento trova la riga col suo numero, quindi non ne inserisce un'altra: la riga nuova del programma **non arriva**, e lo dice solo un avviso nell'output del migrate |
| Iscrivere una tabella ne cambia la specie | Da catalogo a primo impianto (linee guida SQL §11.7): una riga del programma modificata dall'azienda non riceve più gli aggiornamenti. Si decide tabella per tabella, con la classificazione delle colonne, e lo decide Tid |

**Che cosa ne segue per questo brief.** La strada A non è un doppione: il primo impianto decide chi vince quando i
numeri coincidono, la strada A fa in modo che non coincidano. Dove un giorno una tabella del pannello passerà a primo
impianto, le due cose lavorano insieme.

**Un tema vicino, che questo brief non apre.** Sulle tabelle del pannello col seed di catalogo, una **modifica** fatta
dal pannello a una riga del programma si perde al primo ritocco del suo CSV: è il caso per cui il primo impianto è nato,
già applicato a `config.tipi_garanzia` e a `magazzino.causali`. Se e quando portarci le altre lo decide Tid.

**Le guide lette per questa verifica:** automazione-db §4.9, configurazione-iniziale-e-aggiornamenti §1-§4, linee guida
SQL §11.2 e §11.7, le pagine `manual/` di `config.tabelle_gestibili`, `config.profili_accesso` e del registro del primo
impianto. Cercati nei changelog `RESTART`, `START WITH`, `MINVALUE` e i `setval` a numero fisso: nessuno.

### «È una soluzione definitiva?» — no, col perimetro di Q-2 (2026-12-29)

Chiesto da Tid. Risposta onesta: **per il pannello sì, per il difetto no.** Il pannello è solo una delle strade da cui
l'azienda crea righe. La radice è un'altra: *la tabella ha un seed che cerca la riga per `id`*.

Censimento C-3, fatto ora (caricamenti letti dagli YAML, privilegi dal catalogo vivo):

| | Quante |
| --- | --- |
| Tabelle con un caricamento cercato per `id` | 145 |
| di cui nel perimetro di Q-2 (pannello con righe nuove) | 46 |
| **fuori dal perimetro, su cui l'applicazione ha il privilegio di inserire** | **60** |

Avere il privilegio non vuol dire che il backend ci scriva: quello lo sa il team BE/FE. Ma fra le sessanta ci sono
tabelle con una pagina loro, dove l'azienda crea righe di certo: `anagrafiche.categorie_clienti`, `catalogo.uom_tipi`,
`catalogo.unita_misura_conversioni`, `pratiche.regole_generazione`, le tre `pratiche.template_flussi_*` dell'editor dei
workflow, `vendite.registri_fatturazione`. Quattro sono già protette dal primo impianto (`config.email_account`,
`config.email_template` e le liste di `ui`). ⚠️ Corretto il 2026-12-29: `catalogo.articoli` e `config.tipi_soggetto`
non hanno «l'`id` senza sequenza», hanno un `id` che non è un numero: la regola dei due intervalli non le riguarda.

**Per chiudere il difetto il perimetro va preso dalla radice** (Q-2-bis ✅ Tid, 2026-12-29: dalla radice, col registro):

| Strada | Perimetro | Chiude |
| --- | --- | --- |
| Com'è oggi (Q-2) | Le tabelle del pannello con righe nuove | Solo il pannello |
| **Dalla radice** | **Ogni tabella con un seed cercato per `id`**, chiunque ci scriva | Tutto il difetto, per costruzione |

Come si fa «dalla radice»: il database non sa quali tabelle hanno un seed per `id` (sta scritto negli YAML), quindi serve
un piccolo registro in `dbops`, dal suo CSV, come per i lucchetti e per il primo impianto. Il guardrail lo tiene
completo: un caricamento cercato per `id` su una tabella che non è nel registro **non passa**. La funzione di P-1 legge
il registro invece del pannello; il resto del piano non cambia. Sulle tabelle dove scrive solo il programma la soglia è
innocua.

**Che cosa resta fuori anche così, e va detto:**

- le righe già nate sotto soglia sul database di sviluppo (P-6);
- un `INSERT` scritto a mano in un changeSet con un `id` dalla soglia in su: il guardrail guarda i CSV;
- la regola è una convenzione presidiata (guardrail, pgTAP), non un vincolo del database;
- le **modifiche** dal pannello a una riga del programma, che si perdono al ritocco del CSV: è il tema del primo
  impianto, qui sopra, e non è questo brief.

## 5-quater. Il giro DB fatto (2026-12-29)

### I file

| Passo | File |
| --- | --- |
| P-0 | `00_schema/dbops/20261228-17-create-dbops-seed-tabelle-per-id`, `80_data/changelog/20261228-18-load-seed-tabelle-per-id`, `80_data/sql/dbops/seed_tabelle_per_id.csv` (158 righe) |
| P-1 | `20_code/dbops/20261228-19-create-fn-tabelle-id-riservato` (⚠️ era `-14`: vedi «Il primo apply» qui sotto) |
| P-2 | `00_schema/vendite/20261228-15-alter-stati-commessa-id-identity` |
| P-3, P-6 | `90_end/20261228-16-riserva-id-al-programma-seed-per-id` |
| P-4 | `scripts/guardrail_forme_changeset.py` |
| P-5 | `db/pgtap/dbops/test-id-riservato-seed-per-id-v1.sql` |
| P-7 | `docs/it/linee-guida-sql.md`, `docs/it/guide/configurazione-iniziale-e-aggiornamenti.md`, `docs/it/dbzero/dbops/manual/seed_tabelle_per_id.md`, `docs/it/dbzero/dbops/manual/fn_tabelle_id_riservato.md` |

### Come è fatto il perimetro

Il registro elenca le tabelle il cui CSV di seed **porta la colonna `id` con numeri interi**. Letti tutti i caricamenti
degli YAML il 2026-12-29: 161 tabelle, tutte con `loadUpdateData`.

| | Quante | Che cosa ne è |
| --- | --- | --- |
| Iscritte | 158 | Nel registro |
| Con l'`id` non numerico (`catalogo.articoli`, `config.tipi_soggetto`) | 2 | Fuori: non hanno una sequenza da dividere |
| Ritirata (`config.scope_policy`, tolta da `80_data/20261224-20`) | 1 | Fuori, dichiarata nel guardrail (`SEED_PER_ID_RITIRATE`) |

Sono 158 e non 145 perché il conteggio del §5-ter guardava la chiave dichiarata dal caricamento; quello di oggi guarda
se il CSV scrive l'`id`, che è la causa del difetto.

**Sei tabelle iscritte non hanno un generatore dell'`id`** (letto su dbdev il 2026-12-29): cinque registri di `dbops`
che scrive solo la migrazione (`marcatori_automazione_debito`, `processi`, `processi_bersagli`, `rls_perimetro_debito`,
`storico_scope_policy`) e `vendite.stati_commessa`. Per i cinque registri non c'è niente da riservare: nessuna riga
nasce senza l'`id` scritto, e il passo le salta senza avvisi. `vendite.stati_commessa` riceve l'identity (P-2), perché
lì il pannello accetta righe nuove; il pgTAP (asserzione 5) tiene ferma questa differenza.

### Le prove

| Prova | Esito |
| --- | --- |
| `scripts/prova_changeset.py` sul lotto (`-15`, `-17`, `-19`, il mirror simulato, `-16`) col pgTAP nuovo, sullo scratch | Senza l'estratto rosso, con l'estratto **9 su 9** |
| Gli stessi file con undici presidi trasversali (`storico-scope-policy`, `comment-al-presente`, `corpo-funzione-senza-commenti`, `postura-proprietario-rls`, `registri-append-only-postura`, `seed-primo-impianto-postura` e `-software`, `app-postura-schema-django`, `fusioni-comune-stradario`, `sistema-codici-cifre-e-tabella`, `storico-automazione-colonna-fk`) | Nessun rosso nuovo |
| `guardrail_forme_changeset.py` sul perimetro | Verde, con le due regole nuove |
| Le due regole su un controesempio (una riga tolta dal registro in memoria; le soglie abbassate) | Tutte e due lo fermano |
| `guardrail_pgtap_preambolo`, `guardrail_pgtap_testo_catalogo`, `guardrail_comment_al_presente`, `guardrail_run_on_change` | Verdi |

**Che cosa la prova non ha visto**, e lo vede solo Tid:

- il mirror vero (`loadUpdateData` con chiave composta): provato con un `INSERT` simulato dal CSV;
- il pgTAP dal runner dell'applicazione: la prova gira da proprietario. Verificato su dbdev che l'applicazione legge
  tutte le sequenze degli schemi del perimetro (asserzione 8) e ha `INSERT` su `config.aspetti_beni` (asserzione 9);
- la suite intera: lo scratch non ha dati di dominio. Un test che si aspetta un `id` piccolo da una riga appena
  inserita, o che lo mette in una colonna `smallint`, diventa rosso solo sul runner.

### ⚠️ Il primo apply si è fermato, e perché (2026-12-29)

Il migrate di Tid si è fermato sulla funzione: «la relazione `dbops.seed_tabelle_per_id` non esiste». **Errore mio:**
la funzione aveva il numero `-14` e il registro il `-17`, e avevo scritto che `00_schema` gira tutto prima di `20_code`.
Non è così: girano mescolati per numero (linee guida SQL §11.14), e il `%TYPE` della firma vuole la tabella già nata.
La prova non l'ha visto perché la lista dei file la componevo io, nell'ordine sbagliato.

Corretto: la funzione è ora `20261228-19`. Su dbdev non era rimasto niente (letto dopo l'errore: nessun changeSet del
giro registrato, registro assente, `vendite.stati_commessa` senza identity). Lotto riprovato **nell'ordine per numero**
(`-15`, `-17`, `-19`, mirror simulato, `-16`): pgTAP 9 su 9.

### Che cosa ha fatto Tid ✅ 2026-12-29

1. `make db-migrate` e `db-ci-apply` (14:42, dopo la correzione del numero della funzione).
2. La verifica critica del lavoro non committato, in una sessione sua.
3. I pgTAP dal runner: verdi.
4. La doc auto-generata.

Sul database di sviluppo il migrate ha spostato in avanti le sequenze delle tabelle iscritte. Non si torna indietro, ed
è voluto.

### La soglia `smallint` ✅ Tid, 2026-12-29: 10.000

D-2 (soglia 20.000) era stata decisa pensando a due tabelle. Col perimetro dalla radice le tabelle con l'`id`
`smallint` sono nove: `anagrafiche.categorie_clienti`, `config.erogazioni_fonti`, `config.listini_tipologie`,
`config.listini_tipologie_erogazioni`, `config.nature_vendita_erogazioni`, `config.periodicita`,
`dbops.audit_sources`, `dbops.automazione_chiusura_scadenze`, `pagamenti.vendite_contabili_stati`.

Con 20.000 all'installazione restavano 12.767 numeri per tabella, e una sequenza consuma un numero anche quando
l'inserimento viene annullato (un errore, un test). Segnalato a Tid, che ha deciso **10.000**: all'installazione
restano 22.767 numeri. I CSV di queste tabelle il 2026-12-29 non superano il 17. Cambiati nello stesso giro la funzione,
il guardrail, il pgTAP e la documentazione; lotto riprovato sullo scratch.

## 5-quinquies. La risposta a R-1 (team BE/FE, 2026-12-29)

**Nessun `id` fisso. Il codice cerca per valore fisso su due tabelle delle venti: `pratiche.template_flussi` e
`pratiche.handler_flussi`.**

Come è stato cercato, su `backend/` e `frontend/src` esclusi i test: i valori di codice dei CSV di seed come testo fra
virgolette; le costanti e i confronti di `id` con un numero; i parametri che puntano a una delle tabelle
(`config.parameter_fk_surrogate`). ⚠️ `config.ambiti`, `config.categoria_accisa` e
`vendite.area_geografica_fatturazione` non hanno valori di seed da cercare: per loro valgono solo la ricerca sugli `id`
e quella sul nome della tabella.

| Tabella | Chi cerca, e che cosa | Se il codice della riga cambia |
| --- | --- | --- |
| `pratiche.template_flussi` | `codice`. BE: `ordini_service.py` (`CONFERMA_ORDINE`, `INVIO_COMMESSA`) e `preventivi_service.py` (`SMISTAMENTO`), tutti con `pratiche_service.completa_step_pratica`. FE: `vendite/iscrizioni.js` (`APPROVAZIONE_CLIENTE`, `SMISTAMENTO`), letti da `FlussoDrawer.vue` | Sui due codici dell'ordine lo step non si completa e **nessun errore lo dice**: la pratica resta aperta. Su `SMISTAMENTO` il completamento dà errore. Su `APPROVAZIONE_CLIENTE` non si apre la finestra di accettazione |
| `pratiche.handler_flussi` | `handler_key`. BE: `vendite/apps.py` registra `vendita.post_smistamento` | Dal completamento di uno step: `E_HANDLER_NON_REGISTRATO`. Dall'avvio (`dispatch_handler`): l'automazione non parte, senza errore |
| `config.lingue`, `config.valute`, `config.modalita_pagamento` | Nessun valore fisso sulla tabella: il codice sta in un parametro (`NOTE_DEFAULT_LINGUA`, `iscrizione_valuta`, `iscrizione_modalita_pagamento`). I testi `it`, `en` ed `EUR` nel codice sono la lingua dei messaggi e delle email e il formato degli importi | Non candidate: sono codici di uno standard esterno |
| Le altre quindici | Niente | Non candidate |

**Che cosa protegge già `template_flussi.codice`.** `pratiche.trgfn_template_flussi_guard_immutabile` lo ferma sulle
edizioni di un'azienda già emesse. Restano liberi i preset del programma e le bozze, e il pannello di configurazione
accetta la tabella. Il form dello step tiene già il codice in sola lettura in modifica.

### Q-3 — Come si fermano i due codici ✅ Tid, 2026-12-29: A

| Strada | Che cosa vuol dire |
| --- | --- |
| **A. Il lucchetto sulla colonna che c'è già** (scelta) | `script.trgfn_lock_columns` su `template_flussi.codice` e su `handler_flussi.handler_key`. Nessuna colonna nuova, nessuna modifica a BE e FE |
| B. Un `codice_interno` nuovo, come nelle 44 | Una colonna in più che ripete quella esistente. Su `template_flussi` lo stesso codice torna in ogni edizione, quindi non può essere unico da solo. BE e FE cambiano lettura |
| C. Niente | Resta possibile cambiare il codice di un preset dal pannello, con l'effetto silenzioso della tabella sopra |

**Perché A:** in tutte e due le tabelle la colonna fa già il mestiere del codice interno, le manca solo il lucchetto.
Il codice di uno step sbagliato in bozza si corregge cancellando lo step e ricreandolo, come fa già il form.

Il lucchetto riguarda il **cambio di codice**, non il difetto del §1: quello è chiuso dalla strada A di Q-1.

### La richiesta alla sessione DB

- [x] **R-2.** ✅ 2026-12-29, applicato (§5-sexies). Iscrivere `pratiche.template_flussi.codice` e `pratiche.handler_flussi.handler_key` in
  `dbops.automation_lock_columns`, da cui l'automazione LOCK_COLUMNS genera i trigger. Il codice d'errore e il suo
  messaggio li sceglie la sessione DB. Da provare col pgTAP: il cambio rifiutato su un preset e su una bozza; una
  modifica che non cambia il codice accettata (il backend, in modifica di uno step, può rimandare il codice uguale).
  Se nasce un codice d'errore nuovo, lo dice qui: il backend rigenera le sue policy d'errore.

**Guide** (`scripts/guide_coinvolte.py`, 2026-12-29): gestione-pratiche e gestione-pratiche-configurazione nominano le
due tabelle, uso-di-obsoleto la prima. Cercate per parola, non rilette per intero. ⚠️ Una **guida indietro**, a parte da
Q-3: gestione-pratiche-configurazione, tabella degli step commerciali, dà ancora `APPROVAZIONE_CLIENTE` collegato
all'handler `vendita.accetta_preventivo`, che il backend ha ritirato.

## 5-sexies. Il giro di R-2 (sessione DB, 2026-12-29)

- **Il registro**: due righe in `80_data/sql/dbops/automation_lock_columns.csv`, `pratiche.template_flussi.codice` e
  `pratiche.handler_flussi.handler_key`.
- **Il codice d'errore** è `E_CODICE_NON_MODIFICABILE`, che c'è già: «Impossibile modificare il valore interno della
  colonna …». Nessun codice nuovo, quindi **il backend non rigenera le policy d'errore**.
- **Il changeSet** `90_end/20261228-20`: chiama il runner sullo schema `pratiche`, perché il lucchetto nasca all'apply e
  non al giro serale.
- **Su un'edizione emessa** la frase resta quella di prima (`E_TEMPLATE_DEFINIZIONE_CONGELATA`): il guard dell'edizione
  scatta prima del lucchetto.
- **Il ritiro di un handler resta possibile**: si spegne (`attivo`), la chiave non si tocca.
- **Il form**: le due colonne compaiono in `dbops.vw_non_editable_fields` appena il lucchetto è vivo.
- **Il pgTAP** `pratiche/test-codice-step-e-chiave-handler-fermi-v1`, dieci asserzioni: preset, bozza, edizione
  pubblicata, handler; il codice rimandato uguale, o in minuscolo, passa.

**La prova prima dell'apply** (scratch, in `ROLLBACK`, da proprietario): il test nuovo è 5 su 10 senza il giro e 10 su 10 con il giro;
nessuna regressione su 52 dei 53 pgTAP che nominano le due tabelle o provano i lucchetti. Il cinquantatreesimo,
`pratiche/test-workflow-definizioni-fase0`, non si poteva provare così: scrive prima di aprire la transazione e lo strumento lo
rifiuta. Sulle due tabelle fa solo `INSERT`, che il lucchetto non tocca.

**Dopo l'apply** (2026-12-29): `20261228-20` registrato e i due lucchetti vivi su dbdev e sullo scratch, letti dal
catalogo; pgTAP verdi dal runner di Tid; le pagine auto-generate delle due tabelle portano il trigger.

**Garanzie ritirate:** nessuna, il giro ne aggiunge una.

**Guide verificate** per R-2 (`scripts/guide_coinvolte.py`):

| Guida | Esito |
| --- | --- |
| gestione-pratiche-configurazione | **Guida indietro.** ✅ Aggiornata: il §4 descriveva la catena dei tipi ritirati (`CONFERMA`, `vendita.accetta_preventivo`, `vendita.push_preventivo`), ora quella del tipo `PREVENTIVI`; il §2 dice che il `codice` non si cambia |
| gestione-pratiche | **Guida indietro.** ✅ Aggiornata: la `handler_key` non si cambia, un handler si ritira spegnendolo |
| automazione-db, linee guida trigger | Coerenti: il lucchetto si dichiara nel registro e lo monta il runner |
| uso-di-obsoleto, presidi-e-registri-del-debito, distinta-dei-kit, unita-di-misura, note di magazzino | Restituite perché nominano `template_flussi` o il registro dei lucchetti. ⚠️ Cercate per parola, non rilette per intero: nessuna parla di queste due colonne |

## 6. Vicini, guide, garanzie

**Brief vicini verificati (2026-12-29):**
[brief-db-be-fe-tipi-di-listino-per-utility](../../work-in-progress/brief-db-be-fe-tipi-di-listino-per-utility.md), da cui questo nasce: tratta
`config.utilities` (una delle 44) e la matrice dei tipi di listino, e rimanda qui. Nessun altro brief aperto parla del
seed cercato per `id`. Chiuso, e da rileggere prima di scrivere:
[brief-db-seed-primo-impianto-non-si-riscrive](brief-db-seed-primo-impianto-non-si-riscrive.md).

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-29):

| Guida | Esito |
| --- | --- |
| configurazione-iniziale-e-aggiornamenti | **Guida indietro**: il §1 non aveva il caso della riga che l'azienda aggiunge a una tabella del programma. ✅ Aggiornata il 2026-12-29 (§1 e §7) |
| automazione-db (§4.9), rilanciato sui file del giro | Coerente: il registro del primo impianto resta com'è, quello nuovo è un altro registro |
| fatturazione, gestione-commesse, rilanciato sui file del giro | Restituite per `vendite.stati_commessa`. Coerenti: l'identity sull'`id` non cambia gli stati né chi li scrive |
| architettura-permessi-e-autorizzazioni | Restituita per il pannello. Coerente: il lavoro non cambia chi scrive né con quale permesso |
| gestione-pratiche, gestione-pratiche-configurazione, iva-risolutore-di-riga, storicizzazione-tabelle, termini-di-pagamento, tipo-di-business-utility, unita-di-misura, uso-di-obsoleto | Restituite perché nominano una delle tabelle. ⚠️ Non lette per intero: nessuna parla di come il seed cerca la riga (cercato per parola). Si rileggono dopo Q-1, se la strada cambia ciò che descrivono |

Undici delle sedici tabelle non sono citate da nessuna guida (`config.aspetti_beni`, `config.causali_trasporto`,
`config.classi_utenze`, `config.conti_contabili`, `config.forme_giuridiche`, `config.iva_assoggettamenti`,
`config.iva_natura`, `config.lingue`, `vendite.articoli_gruppi`, `vendite.articoli_spesa`, `vendite.articoli_tipologie`).
Sono tabelle di servizio: se a qualcuna serve una guida lo decide Tid.

Le regole nuove stanno nelle linee guida SQL §11.2, accanto all'`id` esplicito nel CSV (✅ 2026-12-29). I due oggetti
nuovi (`dbops.seed_tabelle_per_id`, `dbops.fn_tabelle_id_riservato`) hanno la pagina `manual/` e sono citati dalla guida
configurazione-iniziale-e-aggiornamenti §7.

**Garanzie ritirate:** nessuna. Il lavoro ne aggiunge una: la riga nata dall'azienda non è mai raggiunta dal CSV.

---

{% include-markdown "signature-core.md" %}
