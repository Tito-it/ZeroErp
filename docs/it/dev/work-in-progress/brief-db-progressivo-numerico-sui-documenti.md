# Brief DB — Il progressivo di un documento è un numero, la stringa è il suo vestito

## ⏭️ Chi riparte — aggiornato al 2026-12-24, dopo le decisioni di Tid

**Riparte: la sessione DB** (`dev/db-tid`), dal passo 2, con la proposta in chat prima degli YAML. Le quattro
decisioni del §6 sono prese (Tid, 2026-12-24): tutte come da proposta. Nessun changeSet è scritto.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Le decisioni D-PN-1 … D-PN-4, prese il 2026-12-24 | §6 | — |
| 2 | sessione DB (`dev/db-tid`) | Il progressivo come fatto del documento, per ogni famiglia del perimetro; le viste di lista che lo espongono; i documenti già numerati | §3, §4 | il via di Tid |
| 3 | team BE/FE (`dev/backend-tid`) | Le whitelist di ordinamento passano dalla stringa al progressivo | §5 | 2, applicato |
| 4 | sessione DB | Guida della numerazione aggiornata, archiviazione | §7 | 3 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** solo questo file.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-24, su richiesta di Tid. **A chi:** Tid e team DB.
> **Origine:** l'avviso lasciato dal giro delle cifre in aumento
> ([brief-db-revisione-script](brief-db-revisione-script.md) §7, changeSet `20261221-41`, `-42`): dopo un aumento
> lo stesso registro consegna numeri di lunghezze diverse. Il censimento dei lettori è stato fatto il 2026-12-24.
> **Brief vicini verificati:**
> [brief-db-revisione-script](brief-db-revisione-script.md) ha fatto nascere l'avviso ma è la revisione dello
> schema `script`: questo lavoro aggiunge un fatto ai documenti di `vendite` e `pagamenti`, e lì resta un rimando.
> [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md) tocca il numero della sola
> fattura, che è già un numero (§2) e non è nel perimetro.
> [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) dà all'ordine d'acquisto un
> `registro_id` (riga O3): è un vicino vero, e per D-PN-2 l'ordine d'acquisto prende il progressivo là.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle tabelle del §2):
> [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) — **lo sviluppo la contraddice**
> in un punto, ed è deciso (D-PN-1, Tid, 2026-12-24: si aggiorna al passo 4): §4 «Tre modi diversi di scrivere l'identità» descrive come stato di fatto che
> DDT, ordini e resi tengono nel campo «numero» la sola stringa formattata, e §3 avverte che dopo un aumento delle
> cifre «ordinati come stringhe non seguono più la progressione». Le altre dodici guide restituite (fatturazione,
> gestione-ddt, gestione-ordini, gestione-commesse, gestione-dei-pagamenti e le trasversali) nominano le tabelle
> per altri temi e non sono state lette per questo brief: le rilegge la sessione DB al passo 2.
> **Decisione esistente:** l'analisi
> [numerazione-documenti-e-due-motori](../work-done/2026/analisi-db-numerazione-documenti-e-due-motori.md) (§9, voce
> 1) scrive che gli zeri di riempimento esistono per l'ordinamento lessicografico. Il giro del 2026-12-21 ha reso
> le cifre un limite e ha ammesso di aumentarle: da allora l'ordinamento lessicografico non è più garantito per
> scelta. Questo brief **completa** quella decisione, non la revoca.

---

## 1. Il modello

Un documento numerato su un registro ha **due cose** che oggi stanno in una colonna sola:

* il **progressivo**: il numero che il contatore gli ha consegnato. È un fatto, è un intero, ed è ciò che dà
  l'ordine dentro un registro, un anno e una serie;
* il **numero scritto**: la stringa che si legge e si stampa, composta dal progressivo con la forma del registro
  (prefisso, suffisso, cifre di riempimento, anno).

La forma del registro può cambiare nelle cifre (§3 della guida). La stringa quindi **non è una funzione stabile
del progressivo**: due documenti dello stesso registro possono avere stringhe di lunghezze diverse, e confrontate
come testo non seguono la progressione («1000» viene prima di «999»). Ordinare, confrontare e cercare «il
successivo» sono domande sul progressivo; leggere e stampare sono domande sulla stringa.

La fattura è già scritta così: `numero` è il progressivo nudo (bigint), e la stringa la compone chi stampa. Gli
altri documenti del registro tengono solo la stringa, e il progressivo si perde nel momento in cui viene vestito.

**La richiesta:** ogni documento numerato su un registro conserva il progressivo come numero, scritto dal DB nello
stesso gesto che compone la stringa, e non più modificabile dopo.

## 2. Il perimetro

Le famiglie che la guida (§3, «Chi lo usa, oggi») dichiara numerate sui registri:

| Famiglia | Tabella | Dove sta oggi l'identità | Progressivo come numero |
| --- | --- | --- | --- |
| Fattura | `vendite.fatture` | `numero bigint`, `anno`, `serie` | c'è già: fuori perimetro |
| DDT | `vendite.ddt` | `numero varchar(20)` formattato, `anno`, `serie` | manca |
| Ordine | `vendite.ordini` | `numero varchar(20)` formattato, `anno`, `serie` | manca |
| Reso | `vendite.resi` | `numero varchar(32)` formattato, `anno` | manca |
| Commessa | `vendite.commesse` | `codice varchar(64)`, `anno`, registro | manca |
| Distinta contabile | `pagamenti.vendite_contabili` | `codice varchar`, `anno`, registro | manca |

Fuori dal tema: preventivo, contratto, offerta, lotto, pratica e le anagrafiche, che prendono il codice dal
catalogo dei formati e non da un registro. Se anche quel motore ammette un cambio di cifre a codici già dati, la
stessa domanda vale lì: non è stato verificato, e lo dice la sessione DB.

⚠️ **La distinta contabile** accetta anche un codice scritto da chi la crea (guida §4): in quel caso registro e
anno restano vuoti e il numero non viene dal registro. Per quella riga il progressivo non esiste e resta vuoto
(D-PN-3).

## 3. Che cosa si chiede al DB

Il **come** è della sessione DB. Ciò che il modello chiede:

1. **Il progressivo è un fatto del documento**, per ogni famiglia del perimetro: scritto dal DB quando numera,
   vuoto finché il documento non ha numero, non modificabile dopo. Nome e forma della colonna uguali in tutte le
   famiglie (simmetria: una famiglia senza la colonna è un'asimmetria del modello, non una «fase 2»).
2. **Stringa e progressivo dicono la stessa cosa**: la stringa è il progressivo vestito con la forma del registro
   al momento della numerazione. Se esiste già un controllo di coerenza fra codice e colonne (la commessa ne ha
   uno, guida §8-bis), il progressivo entra in quel controllo.
3. **Le viste di lista espongono il progressivo** accanto al numero scritto, per ogni lista che mostra il numero
   di una di queste famiglie, anche come colonna di un altro documento (l'ordine d'origine di un DDT, il DDT di un
   reso, la commessa di una riga di fatturazione, la distinta di una riga d'incasso). L'elenco dei lettori lato BE
   è al §5: dice quali viste servono.
4. **I documenti già numerati** ricevono il progressivo (§4).
5. **Il catalogo delle liste** (`ordinabile`, `campo_sorgente`): la colonna resta quella del numero scritto, e
   l'ordinamento lo traduce il backend, come già fa per le rate (`numero_documento` → `(numero, serie)`). Se la
   sessione DB preferisce dichiararlo nel catalogo, lo scrive in chat prima degli YAML: cambia la richiesta del §5.

## 4. I documenti già numerati

Non siamo in produzione, quindi una riscrittura una tantum è ammessa. Il progressivo di un documento già numerato
non è registrato da nessuna parte fuori dalla stringa: va ricavato da lì, con la forma del registro. ⚠️ Dove la
forma è cambiata dopo il primo numero (le cifre aumentate), la stringa vecchia ha la forma vecchia: il ricavo deve
reggere le due lunghezze. Un documento la cui stringa non si lascia leggere non si indovina: resta senza
progressivo, si elenca e decide Tid caso per caso (D-PN-4).

## 5. Che cosa cambia dopo nel backend (richiesta al team BE/FE, dopo l'apply)

Censimento del 2026-12-24 (sola lettura). Sono tutte colonne ordinabili con un click sull'intestazione; nessuna
lista parte ordinata per numero (ordini, DDT e resi partono dalla data).

| Lista | Chiave di ordinamento | File |
| --- | --- | --- |
| Ordini | `numero` | `backend/apps/vendite/db/ordini_repository.py` (`_ORDER_COLS_ORDINI`) |
| DDT | `numero`, `ordine_origine_numero` | `backend/apps/vendite/db/ddt_repository.py` (`_ORDER_COLS_DDT`) |
| Resi | `numero`, `ddt_origine_numero` | `backend/apps/vendite/db/resi_repository.py` (`_ORDER_COLS_RESI`) |
| Resi da accreditare, resi da riconsegnare | `reso_numero`, `ddt_numero` | `backend/apps/vendite/db/resi_repository.py` (`_CODA_META`) |
| Distinte contabili | `codice` | `backend/apps/pagamenti/db/pagamenti_repository.py` (`DISTINTE_SORT_COLUMNS`) |
| Coda del riconciliatore, incassi da risolvere | `contabile_codice` | `backend/apps/pagamenti/db/pagamenti_repository.py` (`RIGHE_SORT_COLUMNS`, `INCASSI_DA_RISOLVERE_SORT_COLUMNS`) |
| Liste di fatturazione e di commessa che portano la commessa | `commessa_codice` | `backend/apps/vendite/db/vendite_repository.py` (cinque whitelist) |

Ogni voce passa dall'espressione sul testo a quella sull'identità ordinabile (anno, serie, progressivo), con un
test sul DB vero per lista: una colonna che la vista non espone è un 500 al primo click.

Già a posto: le liste delle rate ordinano la fattura per `(numero, serie)`. Il frontend non ordina questi numeri
lato client. `acquisti` non ha ancora liste nel backend.

⚠️ **Limite del censimento:** lato DB sono state guardate solo le funzioni di `vendite` e `pagamenti` che la doc
auto-generata riporta, e non è emerso nessun `ORDER BY` su questi numeri. Il censimento dei lettori lato DB
(funzioni, viste, job che ordinano o confrontano la stringa) è della sessione DB.

## 6. Decisioni di Tid — prese il 2026-12-24, tutte come da proposta

| # | Domanda | Decisione |
| --- | --- | --- |
| D-PN-1 | Il progressivo diventa un fatto del documento (colonna), oppure resta solo la stringa e l'ordine si ricava ogni volta dal testo? | **Colonna.** Ricavare dal testo vuol dire rileggere la forma del registro a ogni ordinamento, e la forma è proprio ciò che può cambiare. È un cambio al §4 della guida («tre modi di scrivere l'identità») |
| D-PN-2 | L'ordine d'acquisto, che in [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) (riga O3) riceve un registro, prende il progressivo qui o in quel brief? | **In quel brief**, con la stessa colonna decisa qui: la tabella nasce allineata una volta sola. Qui resta il rimando, e là la riga O3 porta la richiesta |
| D-PN-3 | La distinta contabile col codice scritto a mano: progressivo vuoto, e in lista ordina dopo quelle numerate? | **Sì, vuoto.** Un numero inventato direbbe un ordine che non esiste |
| D-PN-4 | Un documento già numerato la cui stringa non si lascia leggere con la forma del suo registro | **Si elenca e si decide caso per caso.** Nessun ripiego silenzioso |

## 7. Guida

Alla chiusura la sessione DB aggiorna
[numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md): §3 (l'avviso sulle lunghezze
diverse diventa «l'ordine si chiede al progressivo») e §4 («tre modi di scrivere l'identità»: il progressivo c'è
in tutte le famiglie del registro).
