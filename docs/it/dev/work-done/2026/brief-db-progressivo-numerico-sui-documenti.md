# Brief DB — Il progressivo di un documento è un numero, la stringa è il suo vestito

## ✅ Chiuso il 2026-12-26

**Chiuso da Tid.** Il progressivo è una colonna di ordini, bolle, resi, commesse e distinte; le liste, miste comprese, ordinano
per quello e non per il testo. Tutto il DB è applicato coi pgTAP verdi (`20261225-01 … -09`, `-14 … -33`, `20261226-49` e `-50`), il lato
BE/FE è committato (§15.4), il collaudo a video è fatto (§15.6). La suite intera di fine brief Tid la dà per fatta.
Non resta debito: per D-PN-2 l'ordine d'acquisto prende il progressivo in
[brief-db-acquisti-allineamento-tabelle](../../work-in-progress/brief-db-acquisti-allineamento-tabelle.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Le decisioni D-PN-1 … D-PN-4, prese il 2026-12-24 | §6 | — |
| 2 | ✅ sessione DB | L'analisi critica e il piano, 2026-12-25 | §8, §9 | — |
| 3 | ✅ Tid | Le decisioni D-PN-5 … D-PN-8, prese il 2026-12-25 | §8.5, §10.4 | — |
| 4a | ✅ sessione DB | F1 e F2: changeSet, CSV e pgTAP scritti, 2026-12-25 | §10 | — |
| 4b | ✅ Tid | `20261225-01 … -09` applicati, pgTAP verdi, verifica fatta, doc rigenerata, 2026-12-25 | §10.3 | — |
| 4c | ✅ sessione DB | F3 scritta e provata sullo scratch, 2026-12-25 | §11 | — |
| 4d | ✅ Tid | `20261225-14 … -21` applicati, pgTAP verdi, verifica fatta, doc rigenerata, 2026-12-25 | §11.3 | — |
| 4e | ✅ sessione DB | F4 scritta e provata sullo scratch, 2026-12-26 | §12 | — |
| 4e-bis | ✅ Tid | D-PN-9, la serie nelle liste miste, 2026-12-26 | §12.2 | — |
| 4e-ter | ✅ sessione DB | Revisione di F4 e F5 (`/verifica-db`), 2026-12-26 | §14 | — |
| 4e-quater | ✅ Tid, sessione DB | D-PN-10, l'«Origine» nelle righe di una commessa: decisa e scritta, 2026-12-26 | §14.1 | — |
| 4e-quinquies | ✅ sessione DB | Prove e revisione di `20261225-31 … -33` sullo scratch, 2026-12-26 | §14.1 | — |
| 4f | ✅ Tid | `20261225-22 … -33` applicati, pgTAP verdi, verifica fatta, 2026-12-26 | §12.5 | — |
| 4g | ✅ sessione DB | F5: guida, schede e richiesta definitiva al BE/FE, 2026-12-26 | §13, §5 | — |
| 4h | ✅ Tid | Doc rigenerata, 2026-12-26 | §12.5 | — |
| 5a | ✅ team BE/FE | I censimenti d'arrivo: chi scrive le colonne bloccate, le liste che ordinano un numero, 2026-12-26 | §15.1 | — |
| 5b | ✅ Tid | L'ok alla forma del building block e D-PN-11 (dentro questo brief), 2026-12-26 | §15.2, §15.3 | — |
| 5c | ✅ team BE/FE | Le whitelist di ordinamento passano dalla stringa al progressivo, 2026-12-26 | §15.4 | — |
| 5d | ✅ sessione DB | Le segnalazioni di un lotto ordinano il riferimento per progressivo: scritto e provato sullo scratch, 2026-12-26 | §15.5 | — |
| 5d-bis | ✅ Tid | `20261226-49` e `-50` applicati, pgTAP verdi, doc rigenerata, 2026-12-26 | §15.5 | — |
| 5d-ter | ✅ Tid | Il commit di D-PN-11, 2026-12-26 | §15.5 | — |
| 5e | ✅ Tid | Il commit del giro BE/FE e il collaudo a video, 2026-12-26 | §15.6 | — |
| 6 | ✅ Tid, sessione DB | La suite intera, data per fatta da Tid, e l'archiviazione, 2026-12-26 | §9, F6 | — |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-24, su richiesta di Tid. **A chi:** Tid e team DB.
> **Origine:** l'avviso lasciato dal giro delle cifre in aumento
> ([brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md) §7, changeSet `20261221-41`, `-42`): dopo un aumento
> lo stesso registro consegna numeri di lunghezze diverse. Il censimento dei lettori è stato fatto il 2026-12-24.
> **Brief vicini verificati:**
> [brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md) ha fatto nascere l'avviso ma è la revisione dello
> schema `script`: questo lavoro aggiunge un fatto ai documenti di `vendite` e `pagamenti`, e lì resta un rimando.
> [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md) tocca il numero della sola
> fattura, che è già un numero (§2) e non è nel perimetro.
> [brief-db-acquisti-allineamento-tabelle](../../work-in-progress/brief-db-acquisti-allineamento-tabelle.md) dà all'ordine d'acquisto un
> `registro_id` (riga O3): è un vicino vero, e per D-PN-2 l'ordine d'acquisto prende il progressivo là.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle tabelle del §2):
> [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) — **lo sviluppo la contraddice**
> in un punto, ed è deciso (D-PN-1, Tid, 2026-12-24: si aggiorna al passo 4): §4 «Tre modi diversi di scrivere l'identità» descrive come stato di fatto che
> DDT, ordini e resi tengono nel campo «numero» la sola stringa formattata, e §3 avverte che dopo un aumento delle
> cifre «ordinati come stringhe non seguono più la progressione». Le altre dodici guide restituite (fatturazione,
> gestione-ddt, gestione-ordini, gestione-commesse, gestione-dei-pagamenti e le trasversali) nominano le tabelle
> per altri temi e non sono state lette per questo brief: le rilegge la sessione DB al passo 2.
> **Decisione esistente:** l'analisi
> [numerazione-documenti-e-due-motori](analisi-db-numerazione-documenti-e-due-motori.md) (§9, voce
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

⚠️ **Corretto dal §8.2 (2026-12-25):** non è la sola: anche ordini, DDT e resi accettano un numero scritto da fuori.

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

## 5. La richiesta al team BE/FE (definitiva, 2026-12-26)

Riscritta in F5: assorbe il censimento del 2026-12-24, le correzioni del §8.4 e il §12.4. **Si parte dopo l'apply di F4**
(passo 4f). Il censimento viene dai repository, in sola lettura: chi comincia rilancia la ricerca, perché l'elenco dice
ciò che è stato trovato e non che non c'è altro.

### 5.1 La regola

Un click sull'intestazione di una colonna che mostra il numero di un documento ordina per **anno, serie e progressivo**,
non per il testo. Le chiavi non cambiano (`numero`, `reso_numero`, `commessa_codice`…): cambia l'espressione dietro la
chiave, quindi catalogo delle liste e frontend restano come sono.

```sql
CASE WHEN v.progressivo IS NOT NULL
     THEN ROW(v.anno, COALESCE(v.serie, ''), v.progressivo) END
```

* **Il `CASE` serve.** Un `ROW` con dentro dei vuoti per PostgreSQL non è vuoto: senza, i documenti senza progressivo
  uscirebbero per primi nel verso decrescente.
* ⚠️ **I vuoti stanno in fondo in tutti e due i versi** (D-PN-3): `ASC NULLS LAST` e `DESC NULLS LAST`. Oggi
  `sql_order_direction` non lo sa dire: dà `ASC NULLS FIRST`, e con `vuoto_massimo` `DESC NULLS FIRST`. Serve un modo di
  dichiararlo per queste chiavi nel building block, non un `NULLS LAST` incollato a mano. Come, lo decide il BE.
* **La serie** c'è solo su ordini e bolle; altrove il `ROW` è `(anno, progressivo)`.
* L'espressione è la stessa in tutte le liste: è un building block (regola del 2).

### 5.2 Le liste di un tipo solo

| Lista | Chiave | Colonne da usare | File |
| --- | --- | --- | --- |
| Ordini | `numero` | `anno`, `serie`, `progressivo` | `ordini_repository.py`, `_ORDER_COLS_ORDINI` |
| Bolle | `numero` | `anno`, `serie`, `progressivo` | `ddt_repository.py`, `_ORDER_COLS_DDT` |
| Bolle | `ordine_origine_numero` | `ordine_origine_anno`, `_serie`, `_progressivo` | idem |
| Resi | `numero` | `anno`, `progressivo` | `resi_repository.py`, `_ORDER_COLS_RESI` |
| Resi | `ddt_origine_numero` | `ddt_origine_anno`, `_serie`, `_progressivo` | idem |
| Resi da accreditare, da riconsegnare | `reso_numero` | `reso_anno`, `reso_progressivo` | `resi_repository.py`, `_CODA_META` |
| Resi da accreditare, da riconsegnare | `ddt_numero` | `ddt_anno`, `ddt_serie`, `ddt_progressivo` | idem |
| Distinte contabili | `codice` | `anno`, `progressivo` di `pagamenti.vendite_contabili` | `pagamenti_repository.py`, `DISTINTE_SORT_COLUMNS` |
| Coda del riconciliatore | `contabile_codice` | `anno`, `progressivo` della distinta (alias `c`) | idem, `RIGHE_SORT_COLUMNS` |
| Incassi da risolvere | `contabile_codice` | `contabile_anno`, `contabile_progressivo` | idem, `INCASSI_DA_RISOLVERE_SORT_COLUMNS` |
| Competenza: attività, residui, commesse, gruppi | `commessa_codice` | `commessa_anno`, `commessa_progressivo` | `vendite_repository.py`, le quattro `DASH_COMPETENZA_*_SORT_COLUMNS` |
| Gruppi di un lotto | `commessa_codice` | `commessa_anno`, `commessa_progressivo` | idem, `LOTTO_GRUPPI_SORT_COLUMNS` |

I file di `vendite` stanno in `backend/apps/vendite/db/`, quello degli incassi in `backend/apps/pagamenti/db/`.

### 5.3 Le liste che mescolano tipi diversi

| Lista | Chiave | Tipo | Colonne | Dove |
| --- | --- | --- | --- | --- |
| Situazione aperta | `codice` | `area` | `anno`, `serie`, `progressivo` | `DASH_APERTO_SORT_COLUMNS` |
| Backlog | `codice` | `area` | `anno`, `serie`, `progressivo` | `DASH_BACKLOG_SORT_COLUMNS` |
| Gruppi della competenza | `riferimento` | `tipo_gruppo` | `riferimento_anno`, `_serie`, `_progressivo` | `DASH_COMPETENZA_GRUPPI_SORT_COLUMNS` |
| Gruppi di un lotto | `riferimento` | `tipo_gruppo` | `riferimento_anno`, `_serie`, `_progressivo` | `LOTTO_GRUPPI_SORT_COLUMNS` |

L'ordine è **tipo, poi l'espressione del §5.1, poi il testo** (D-PN-7, D-PN-9). Il testo ordina fra loro preventivi, offerte
e contratti, che non hanno un registro. Il verso chiesto vale per tutti e tre, come nelle righe di una commessa (§14.1), che
ordinano già così nel DB. Sono tre termini: non entrano in una sola coppia
«colonna, verso», e un `ROW` unico rimetterebbe i vuoti al posto sbagliato.

### 5.4 Dove è facile sbagliare

* **L'ordinamento si applica fuori dalla query** nelle liste che passano da `query_paged_view` e `lista_paginata`: le
  colonne nuove vanno anche nel `SELECT` interno, **in coda**, perché i cruscotti leggono le righe per posizione
  (`row[3]`).
* **Competenza, commesse:** la query raggruppa. `commessa_anno` e `commessa_progressivo` entrano nel `GROUP BY`; dipendono
  da `commessa_id`, quindi le righe restano le stesse.
* **Gruppi di un lotto** (`list_lotto_gruppi`): la query riduce la vista a una riga per gruppo con un `min()` per colonna.
  Le tre colonne del riferimento **non si riducono una alla volta**: con due commesse sullo stesso gruppo uscirebbe una
  terna di nessuno. Si prendono dalla stessa riga da cui viene `riferimento`. Quelle della commessa seguono
  `commessa_codice`: solo se la commessa è una.
* **Gli ordinamenti di partenza e gli spareggi che usano il testo**: `riferimento ASC` nei gruppi di un lotto,
  `commessa_codice ASC` nelle attività e nei residui. Seguono la stessa regola.

### 5.5 Che cosa si chiede anche

1. **Censire chi scrive** `numero`, `codice`, `progressivo`, `registro_id`, `anno` o `serie` con un `UPDATE` su ordini, bolle,
   resi, commesse e distinte: ora il database lo rifiuta con `E_CODICE_NON_MODIFICABILE`, anche in bozza (D-PN-6, D-PN-8).
   Dalla sessione DB non ne è emerso nessuno.
2. **Un test sul database vero per lista**: una colonna che la vista non espone è un 500 al primo click. Almeno uno con
   le cifre aumentate (999 e 1000), un documento senza progressivo, e i due versi.
3. **I manuali API** delle liste, dove dicono come si ordina per numero.

Fuori perimetro: le liste delle rate, che ordinano già la fattura per numero e serie; preventivi, offerte, contratti e
anagrafiche, che non hanno un registro.

## 6. Decisioni di Tid — prese il 2026-12-24, tutte come da proposta

| # | Domanda | Decisione |
| --- | --- | --- |
| D-PN-1 | Il progressivo diventa un fatto del documento (colonna), oppure resta solo la stringa e l'ordine si ricava ogni volta dal testo? | **Colonna.** Ricavare dal testo vuol dire rileggere la forma del registro a ogni ordinamento, e la forma è proprio ciò che può cambiare. È un cambio al §4 della guida («tre modi di scrivere l'identità») |
| D-PN-2 | L'ordine d'acquisto, che in [brief-db-acquisti-allineamento-tabelle](../../work-in-progress/brief-db-acquisti-allineamento-tabelle.md) (riga O3) riceve un registro, prende il progressivo qui o in quel brief? | **In quel brief**, con la stessa colonna decisa qui: la tabella nasce allineata una volta sola. Qui resta il rimando, e là la riga O3 porta la richiesta |
| D-PN-3 | La distinta contabile col codice scritto a mano: progressivo vuoto, e in lista ordina dopo quelle numerate? | **Sì, vuoto.** Un numero inventato direbbe un ordine che non esiste |
| D-PN-4 | Un documento già numerato la cui stringa non si lascia leggere con la forma del suo registro | **Si elenca e si decide caso per caso.** Nessun ripiego silenzioso |

## 7. Guida

✅ Fatta il 2026-12-26 (§13): [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) §2.2, §4, §6.6 e
§8.

## 8. Analisi critica della sessione DB (2026-12-25)

Letti il catalogo di dbdev (sola lettura), la doc auto-generata, la guida della numerazione e i repository del BE.
Le due prove di scrittura sono state fatte sullo scratch, in `ROLLBACK`. **L'impianto del brief regge**: il numeratore
unico `vendite.fn_assegna_numero_documento` restituisce già il progressivo nudo, e i cinque chiamanti lo buttano via.

### 8.1 Decisioni esistenti che il brief non citava

* `20260902-07` (`vendite.commesse` prende registro e anno) scrive «bastano due colonne e non tre»: il progressivo era
  stato escluso perché le quattro sorelle non lo avevano. **D-PN-1 la supera**, ed è voluto.
* La guida §8 scarta «la colonna che rappresenta l'unicità». **Non è la stessa cosa**: là era una stringa derivata da
  altre colonne, qui un fatto che oggi si perde. L'identità non cambia, quindi nessun vincolo unico nuovo: la forma
  del registro è bloccata salvo le cifre, e il contatore non arretra.

### 8.2 Buchi del modello

1. **Il numero scritto da fuori.** I generatori di ordini, DDT e resi, come quello della distinta, si fermano se il
   numero c'è già. L'applicazione ha il permesso di scrivere quella colonna su ordini, DDT e resi, non sulla distinta.
2. **⛔ Classe A: il numero di un DDT in bozza si scrive a mano.** Il guard lascia passare il primo valore. Provato:
   `UPDATE` di `numero` su una bolla in bozza, accettato, con registro e anno vuoti. All'emissione il generatore trova
   il numero e non chiama il registro: la bolla esce fuori dalla numerazione, senza un errore. Il guard del reso ha la
   stessa forma.
3. **⛔ Classe A: codice, registro e anno della commessa si riscrivono.** Nessun trigger li blocca, a differenza della
   distinta. Provato: codice e anno cambiati, accettati.
4. **«Registro valorizzato» non vuol dire «numerato dal registro».** `20260902-07` ha dato registro e anno anche a
   commesse nate prima, col codice `CMM-<timestamp>-<esadecimale>`. Prendere «le cifre in fondo» darebbe a quelle un
   progressivo falso. Il ricavo è quindi una **ricomposizione esatta**: prefisso, sigla, anno se il registro lo mette,
   sole cifre (non più di quelle del registro), suffisso. Se la stringa non torna identica, resta vuoto.

### 8.3 I documenti già numerati (dbdev, 2026-12-25)

| Famiglia | Ricomposti | Senza registro | Col registro, stringa non sua |
| --- | --- | --- | --- |
| DDT | 317 | 28 | — |
| Ordini | 1231 | 96 | — |
| Resi | 311 | 12 | — |
| Commesse | 628 | — | 60 (30 `CMM-<timestamp>-…`, 30 `TPS_…`) |
| Distinte | 3 | 3 (`VC_…`) | — |

D-PN-4 parla della «forma del suo registro»: non copre chi un registro non ce l'ha. Lo decide D-PN-5.

### 8.4 Correzioni alla richiesta per il BE (§5)

⚠️ **Assorbito dal §5** (2026-12-26): qui resta il perché.

* **La forma dell'ordinamento.** Un `ROW` con dentro dei vuoti per PostgreSQL non è vuoto: con
  `(anno, serie, progressivo) DESC NULLS LAST` i documenti senza numero escono **per primi** (provato). La forma che
  regge è `CASE WHEN progressivo IS NOT NULL THEN ROW(anno, COALESCE(serie, ''), progressivo) END`: resta
  un'espressione sola per chiave, quindi `sql_order_clause` non cambia forma.
* **I vuoti in fondo nei due versi.** D-PN-3 li vuole dopo i numerati, ma il default del BE è `ASC NULLS FIRST`: su
  queste chiavi serve `NULLS LAST` anche in crescente.
* **Liste mancanti al censimento**, tutte in `vendite_repository.py`: `codice` di Situazione aperta
  (`DASH_APERTO_SORT_COLUMNS`) e di Backlog (`DASH_BACKLOG_SORT_COLUMNS`), `riferimento` dei gruppi fatturabili
  (`DASH_COMPETENZA_GRUPPI_SORT_COLUMNS`) e dei gruppi di un lotto (`LOTTO_GRUPPI_SORT_COLUMNS`). Mescolano famiglie
  diverse: D-PN-7.
* Il catalogo delle liste (`ui.lista_colonna`) **non cambia**: la chiave resta quella del numero scritto.

⚠️ **Smentito dal §14.1 (2026-12-26):** una funzione c'è, `vendite.fn_list_commessa_attivita`.

**Lettori lato DB:** nessuna funzione, vista o job ordina o confronta queste stringhe. Lo storico salva la riga in
`jsonb`: nessuna colonna da aggiungere.

**L'altro motore (domanda del §2):** sì, ha lo stesso problema. `script.fn_generate_codice` si ferma a cifre esaurite e
la guida dice di alzarle: da lì preventivi, contratti, offerte e anagrafiche hanno codici di lunghezze diverse. Resta
fuori perimetro.

### 8.5 Decisioni di Tid — prese il 2026-12-25, tutte come da proposta

| # | Domanda | Decisione |
| --- | --- | --- |
| D-PN-5 | I documenti del §8.3 che non si ricompongono (139 senza registro, 60 commesse) | **Progressivo vuoto**, per regola: quel numero non l'ha dato il registro. È D-PN-3 estesa, e la guida §6.6 («è storia, resta com'è») |
| D-PN-6 | Si chiudono in questo giro i due difetti di classe A (§8.2, punti 2 e 3)? | **Sì.** Numero e progressivo non si cambiano mai con un `UPDATE` di chi chiama; sulla commessa si bloccano anche registro e anno. Resta ammesso l'`INSERT` con un numero da fuori, che lascia il progressivo vuoto |
| D-PN-7 | Le quattro liste miste del §8.4 | **Dentro, come ultima fase DB (F4)**: ordinano per tipo di documento, poi anno e progressivo, poi codice (⚠️ completata da D-PN-9, §12.2: dopo l'anno viene la serie). Lasciarle sul testo terrebbe il difetto proprio dove le famiglie si confrontano |

## 9. Piano di sviluppo

I numeri dei changeSet si prendono al momento di scrivere (F1 e F2 sono `20261225-01 … -09`; il `-10` è di un'altra sessione).

* [x] **F1. La colonna** (applicata il 2026-12-25). `progressivo bigint` nullable su `vendite.ddt`, `ordini`, `resi`, `commesse` e
  `pagamenti.vendite_contabili`, col `COMMENT`. Un `CHECK` per tabella: progressivo valorizzato pretende numero (o
  codice), registro e anno. Solo in quel verso: il contrario lo violano i documenti storici.
* [x] **F2. Chi lo scrive** (applicata il 2026-12-25; esito al §10).
  * I quattro generatori (`trgfn_ddt_gen_numero_emesso`, `trgfn_ordini_gen_numero`, `trgfn_resi_gen_numero`,
    `trgfn_vendite_contabili_gen_codice`) e `fn_get_or_create_commessa` scrivono il progressivo insieme al numero. Se il
    numero arriva da fuori in `INSERT`, i generatori lo mettono a vuoto.
  * I documenti già numerati, in `20_code` dopo i generatori: ricomposizione esatta (§8.2, punto 4), confronto col
    contatore (nessun progressivo sopra l'ultimo consegnato), elenco dei non ricomposti. Va fatto **prima** dei blocchi
    e senza toccare storico, `data_update` e `user_update`: il modo è quello delle linee guida dei trigger, spegnerli per nome.
  * I blocchi, da `automation_lock_columns.csv`: `progressivo` sulle cinque tabelle. Per D-PN-6 anche `numero` di DDT e
    resi, e `codice`, `registro_id`, `anno` della commessa. I due guard su misura (`trgfn_v_ddt_protect_num`,
    `trgfn_v_resi_protect_num`) si ritirano: il blocco scatta in `a03`, prima del generatore, e vede solo ciò che scrive
    chi chiama.
* [x] **F3. Le viste di lista** (applicata il 2026-12-25; esito al §11), colonne in coda e opzioni ripetute:
  * `vw_ddt_lista`: `progressivo` e, dell'ordine d'origine, anno, serie, progressivo;
  * `vw_ordini_lista`: `progressivo`; `vw_resi_lista`: `progressivo` e la terna del DDT d'origine;
  * `vw_resi_da_accreditare`, `vw_resi_da_riconsegnare`: anno e progressivo del reso, la terna del DDT
    (sugli accrediti dalla funzione, §11.2);
  * `vw_incassi_da_risolvere`: anno e progressivo della distinta (distinte e coda del riconciliatore leggono la tabella);
  * `vw_dash_competenza_attivita`, `vw_dash_competenza_gruppi`: anno e progressivo della commessa.
* [x] **F4. Le liste miste** (D-PN-7; applicata il 2026-12-26; esito al §12): anno e progressivo nelle `vw_dash_fatturazione_*`, poi `_documenti`,
  `vw_dash_aperto_documenti`, `vw_dash_backlog_documenti`, e il documento dietro `riferimento` in
  `vw_dash_competenza_gruppi`. Vuoti per preventivi, offerte e contratti.
* [x] **F5. Prove e documentazione** (2026-12-26; esito al §13). Un pgTAP nuovo, coi documenti costruiti dal test:
  * ogni famiglia numera e la stringa è il progressivo ricomposto;
  * dopo un aumento delle cifre, 999 viene prima di 1000 per progressivo e non per stringa;
  * una bozza ha il progressivo vuoto; un numero da fuori lo lascia vuoto;
  * il progressivo non si scrive né si cambia da fuori, nemmeno in bozza; i due difetti del §8.2 danno errore;
  * presidio derivato da `vendite.famiglie_documento`: ogni famiglia attiva ha il progressivo intero, in `numero` se è
    già un numero (la fattura) o in `progressivo`. Nessuna colonna nuova nel catalogo delle famiglie, quindi niente da
    cambiare nel suo pannello.

  Poi: guida della numerazione §2.2, §4 e §6.6, pagine `manual/` degli oggetti toccati, doc rigenerata dopo l'apply di
  Tid, e §5 riscritto come richiesta definitiva al BE/FE.
* [x] **F6. Chiusura**, dopo il giro BE/FE: suite intera una volta (data per fatta da Tid), archiviazione. 2026-12-26.

**Garanzie ritirate:** nessuna. D-PN-6 ne aggiunge. Nel BE non è emerso nessun `UPDATE` di numero, codice, registro o
anno su queste tabelle; la sessione BE lo conferma all'arrivo.

**Guide:** numerazione-documenti-e-codici **contraddetta**, già deciso (D-PN-1). gestione-ddt **indietro** (nominava il
guard ritirato), aggiornata il 2026-12-25 con le pagine `manual/` dei documenti e dei generatori. Nelle altre restituite dallo script, cercate per parola e non lette per intero, niente sul progressivo di
questi documenti.

## 10. Esito di F1 e F2 (2026-12-25, applicate)

### 10.1 I file

| File | Che cosa fa |
| --- | --- |
| `00_schema/vendite/20261225-01`, `00_schema/pagamenti/20261225-02` | La colonna e il `CHECK` sulle cinque tabelle |
| `20_code/…/20261225-03 … -07` | I quattro generatori e `fn_get_or_create_commessa` scrivono il progressivo |
| `20_code/vendite/20261225-08` | I documenti già numerati |
| `80_data/sql/dbops/automation_lock_columns.csv` | Tredici righe: due riaccese (numero di DDT e resi), undici nuove |
| `90_end/20261225-09` | Monta i lucchetti e ritira i due guard su misura |
| `db/pgtap/vendite/test-progressivo-documenti-v1.sql` | Nuovo, 23 asserzioni |
| Quattro pgTAP corretti | `test-documenti-numerazione-trasloco-v1`, `test-commessa-chiave-numerazione-v1`, `test-immutabilita-parla-per-prima-v1`; in `test-fn-genera-ddt-da-ordine-v1` la sola descrizione del 16 |

I lucchetti usano `E_CODICE_NON_MODIFICABILE`, che c'è già: nessun codice nuovo per il BE.

### 10.2 Che cosa è stato provato prima dell'apply

* L'estratto dei nove changeSet gira per intero. Il pgTAP nuovo è verde, 23 su 23.
* 28 pgTAP esistenti sui documenti, i registri e i lucchetti: nessun rosso nuovo. Cinque rossi ci sono anche senza questi
  file (`test-numero-prefisso-registro-v1` 2, 5 e 6; `test-distinta-numerazione-registro-v1` 18 e 19).
* Il ricavo, su documenti costruiti: giusto con cifre di lunghezze diverse e col suffisso. Restano vuoti il codice col
  timestamp, il numero oltre il contatore e quello senza registro. Storico, `data_update` e `tx_id` non cambiano, e un
  trigger spento apposta resta spento.
* La stessa regola letta su dbdev: 2490 documenti ricavati, 199 vuoti, come al §8.3.
* Il CSV intero si ricarica senza rifiuti.

Queste prove girano da proprietario. L'esito dopo l'apply è al §10.3.

### 10.3 Dopo l'apply (2026-12-25)

* I nove changeSet risultano eseguiti su dbdev. Progressivi scritti e vuoti, riletti dalle tabelle: DDT 317 e 28, ordini
  1231 e 96, resi 311 e 12, commesse 628 e 60, distinte 3 e 3. Sono i 2490 e 199 del §8.3.
* pgTAP verdi, lanciati da Tid.
* Doc rigenerata. Tolte le pagine `manual/` dei due guard ritirati; i rimandi nelle guide e nelle altre pagine `manual/`
  sono corretti.
* Per F5 restano la guida della numerazione (§2.2, §4, §6.6) e il §5 riscritto per il BE/FE.

### 10.4 Revisione del 2026-12-25 (`/verifica-db`): D-PN-8

**D-PN-8. Registro, anno e serie dell'ordine in bozza.** L'ordine nasce già numerato, in bozza. `trg_ordini_a05_lock_fuori_bozza_upd`
ferma quelle tre colonne solo **fuori** bozza, quindi su un ordine numerato in bozza si cambiano: è il difetto del §8.2,
punto 3, sull'ordine. Provato sullo scratch, coi nove changeSet dentro: `UPDATE` di `anno` e di `serie` accettati; il
registro a `NULL` lo ferma il `CHECK` nuovo, un registro diverso no. DDT e reso non ne soffrono: in bozza non hanno
ancora numero, e il generatore riscrive registro e anno. Nel BE nessuna strada scrive quelle colonne.

**Decisa da Tid il 2026-12-25: si bloccano in questo giro.** Tre righe in `automation_lock_columns.csv`, la `preCondition`
di `20261225-09` da 10 a 13, i casi 21-23 nel pgTAP. Completa D-PN-6, che nominava la sola commessa. Fuori bozza a
parlare è ora il lucchetto (`a03`, `E_CODICE_NON_MODIFICABILE`), prima di `E_DOC_IDENTITA_FUORI_BOZZA` (`a05`): le tre
colonne restano anche nel blocco `a05`, ridondanti e innocue.

## 11. Esito di F3 (2026-12-25, applicata)

### 11.1 I file

| File | Che cosa fa |
| --- | --- |
| `20261225-14` | `vendite.fn_resi_da_accreditare` e la sua vista; ricrea identiche le due viste del backlog |
| `20261225-15`, `-16`, `-17`, `-18` | `vw_ddt_lista`, `vw_ordini_lista`, `vw_resi_lista`, `vw_resi_da_riconsegnare` |
| `20261225-19` | `pagamenti.vw_incassi_da_risolvere` |
| `20261225-20`, `-21` | `vw_dash_competenza_attivita`, `vw_dash_competenza_gruppi` |
| `db/pgtap/vendite/test-progressivo-liste-v1.sql` | Nuovo, 10 asserzioni |
| `test-fn-resi-da-accreditare-chiusura-v1` | Le colonne fissate passano da 27 a 32 |

**I nomi per il BE:** `progressivo` per il documento della riga; `ordine_origine_*`, `ddt_origine_*`, `reso_*`, `ddt_*`,
`contabile_*`, `commessa_*` con `anno`, `serie` (solo ordine e bolla) e `progressivo` per quelli che la riga nomina.

### 11.2 La coda degli accrediti passa dalla funzione

La vista è per scelta la sola proiezione di `vendite.fn_resi_da_accreditare` (D1 di
`brief-db-partita-merce-per-documento`, fissata da un test), e il BE per documento legge la funzione. Un join nella vista
avrebbe rotto quella regola e lasciato la funzione senza le colonne. Il costo è un `DROP` + `CREATE` della funzione e di
tre viste, in un changeSet solo.

### 11.3 Che cosa è provato, prima e dopo l'apply

* **Dopo l'apply** (2026-12-25): Tid ha applicato gli otto changeSet, lanciato i pgTAP, verdi, e rigenerato la doc. Le
  colonne nuove sono nel catalogo di dbdev.
* Prima dell'apply, sullo scratch, il pgTAP nuovo è verde, 10 su 10: valori uguali a quelli dei documenti, 9 prima di 10, vuoti in fondo nei due versi.
* I 47 pgTAP che nominano queste viste o la funzione, più quelli dei commenti e dei privilegi delle viste: nessun rosso
  nuovo. I rossi rimasti ci sono anche senza questi file, da proprietario o su un database vuoto.
* **pgTAP del perimetro, come applicazione:** `vendite/test-progressivo-liste-v1`,
  `vendite/test-fn-resi-da-accreditare-chiusura-v1`, `vendite/test-vw-dash-competenza-gruppi-v1`,
  `vendite/test-vw-dash-backlog-resi-v1`, `pagamenti/test-ripensamento-righe-v1`, `dbops/test-viste-app-solo-select-v1`,
  `rls/test-rls-viste-security-invoker`.
* **Le pagine `manual/`** delle otto viste e della funzione nominano le colonne nuove (2026-12-25, `/verifica-db`). Due
  dicevano cose superate, corrette: negli accrediti la bolla c'è sempre, nelle riconsegne il filtro è «merce rientrata».
* **Revisione** (`/verifica-db`, 2026-12-25): i corpi degli otto changeSet, confrontati col catalogo di dbdev, differiscono
  solo per le colonne nuove; nessun lettore legge le viste per posizione o con `SELECT *`.

## 12. Esito di F4 (2026-12-26, applicata)

### 12.1 I file

| File | Che cosa fa |
| --- | --- |
| `20261225-22 … -27` | I sei rami `vw_dash_fatturazione_*`: anno, serie e progressivo; vuoti per preventivi, offerte e contratti |
| `20261225-28` | `vw_dash_fatturazione_documenti` |
| `20261225-29`, `-30` | `vw_dash_aperto_documenti`, `vw_dash_backlog_documenti` (sui resi, quelli del reso) |
| `20261225-31` | `vendite.fn_get_documento_progressivo`, il building block di D-PN-10 (§14.1) |
| `20261225-32` | `vw_dash_competenza_gruppi`: `riferimento_anno`, `riferimento_serie`, `riferimento_progressivo` (era il `-31`) |
| `20261225-33` | `fn_list_commessa_attivita`: l'«Origine» per tipo e progressivo (§14.1) |
| `db/pgtap/vendite/test-progressivo-liste-miste-v1.sql` | Nuovo, 14 asserzioni |

Tutte colonne in coda, con `CREATE OR REPLACE VIEW`. Le pagine `manual/` delle dieci viste sono aggiornate; dove
nominavano le aree col plurale ritirato (`PREVENTIVI`), i filtri d'esempio e l'elenco dei valori sono corretti.

### 12.2 Due scelte

* **D-PN-9 (Tid, 2026-12-26): nelle liste miste ordini e bolle si raggruppano per serie, come nelle loro liste.**
  Completa D-PN-7, che non nominava la serie: tipo, anno, serie, progressivo, codice. Per questo le viste la portano.
* **Nei gruppi le tre colonne seguono il testo di `riferimento`**: del documento se il testo è il suo numero, della
  commessa se ripiega sul suo codice. Sono coperte tutte le famiglie di registro che hanno una pagina, perché il guard
  della sorgente ammette ogni tipo; il caso 3 del pgTAP ferma una famiglia nuova dimenticata.

### 12.3 Che cosa è provato

* Sullo scratch, da proprietario: il pgTAP nuovo è verde (12 su 12 allora, 14 su 14 con D-PN-10, §14.1). I 34 pgTAP che nominano queste viste, o ne controllano
  forma e privilegi, non hanno rossi nuovi.
* **Un vicolo cieco:** la prima forma dei gruppi, senza `LIMIT 1` sull'unione dei rami, faceva stimare cinque righe al
  planner e cambiava il piano a valle. L'ha visto il caso 12 di
  `test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1`.
* Su dbdev, come applicazione, con viste temporanee in `ROLLBACK` (2026-12-26): nelle quattro viste che il BE legge le righe
  e i valori di prima sono identici, e ogni progressivo compare nel suo testo. Il tempo dei gruppi non cambia.
* **I pgTAP del dopo apply:** i sei che nominano `fn_list_commessa_attivita` (§14.1), `vendite/test-srf-una-riga-rows-v1`,
  `vendite/test-progressivo-liste-miste-v1`, `vendite/test-progressivo-liste-v1`, i cinque
  `vendite/test-vw-dash-competenza*`, `vendite/test-vw-dash-fatturazione-v1`, `vendite/test-vw-dash-aperto-v1`,
  `vendite/test-vw-dash-backlog-v1`, `vendite/test-vw-dash-backlog-resi-v1`, `rls/test-rls-viste-security-invoker`,
  `dbops/test-viste-app-solo-select-v1`.
* **Guide:** `scripts/guide_coinvolte.py` sulle quattro viste che il BE legge non trova guide (⚠️ una c'è, §14.2); la sola nota di dominio,
  `anagrafiche/_soggetto-da-verificare`, è coerente (il motivo del blocco non cambia).

### 12.4 Per il BE

⚠️ **Assorbito dal §5** (2026-12-26).

* **L'ordine delle liste miste:** tipo (`area`, o `tipo_gruppo` nei gruppi), poi la forma del §8.4 su anno, serie e
  progressivo, poi il testo. Il testo ordina i documenti senza registro.
* **I gruppi di un lotto** (`list_lotto_gruppi`) riducono la vista a una riga per gruppo con un `min()` per colonna. Le
  tre colonne non si riducono una alla volta: con due commesse sullo stesso gruppo uscirebbe una terna di nessuno. Si
  prendono tutte dalla stessa riga da cui viene `riferimento`.

### 12.5 Dopo l'apply (2026-12-26)

* I dodici changeSet `20261225-22 … -33` risultano eseguiti su dbdev e sullo scratch. Riletti dal catalogo: la funzione
  `vendite.fn_get_documento_progressivo` c'è, la vista dei gruppi porta le tre colonne del riferimento, la lista delle righe di
  commessa usa la funzione.
* pgTAP verdi e verifica fatta, da Tid in un'altra sessione.
* Doc rigenerata.

## 13. Esito di F5 (2026-12-26)

Nessun changeSet.

* **Le prove** elencate in F5 c'erano già: le ha scritte F1/F2 in `test-progressivo-documenti-v1` (23 casi), presidio derivato
  dalle famiglie compreso (caso 1). F3 e F4 hanno aggiunto le liste.
* **La guida della numerazione:** l'ordine si chiede al progressivo (§2.2); una sezione nuova dice che cos'è, chi lo scrive,
  che non si cambia e quando è vuoto (§4); i documenti di prima dei registri lo hanno vuoto (§6.6); la colonna non è quella
  scartata (§8). Il §4 diceva che solo la distinta accetta un numero da fuori: lo accettano anche ordini, bolle e resi.
* **Le schede** di `vendite.famiglie_documento` e `config.sistema_codici`: chi porta una famiglia nuova sui registri trova il
  progressivo fra i passi.
* **La richiesta al BE/FE** è il §5, riscritto. Rispetto al censimento di partenza nomina anche il building block della
  direzione, che oggi non sa mettere i vuoti in fondo nei due versi, e le query che riducono o raggruppano.

## 14. Revisione di F4 e F5 (2026-12-26, `/verifica-db`)

### 14.1 D-PN-10: un lettore saltato

`vendite.fn_list_commessa_attivita`, le righe di una commessa, ordina la colonna «Origine» (`sorgente_documento_numero`) per
`ref.documento_numero`, cioè per testo. È una lista mista come quelle di D-PN-7: nella stessa commessa stanno righe di
ordini, bolle, resi e preventivi. L'ordinamento è dentro la funzione, quindi il BE da solo non lo può correggere. Il
censimento del §5 non la nomina e il §8.4 diceva che un lettore così non c'era.

**Decisa da Tid il 2026-12-26: dentro questo giro, prima dell'apply.** Fatto:

* **`20261225-31`, il building block** `vendite.fn_get_documento_progressivo`: dal tipo di sorgente e dall'id dà anno, serie e
  progressivo. La vista dei gruppi, che ricavava la terna da sé, ora lo legge. La vista è passata al numero `-32`, perché
  una vista risolve la funzione quando nasce.
* **`20261225-33`, la funzione** ordina l'«Origine» per tipo, terna, testo; le righe senza numero in fondo nei due versi, e il
  verso vale per tutti i termini. Le altre colonne ordinano come prima. Firma e colonne non cambiano: niente da fare nel BE.
* **pgTAP:** i casi 13 e 14 di `test-progressivo-liste-miste-v1`, col nono e il decimo ordine a cavallo dell'aumento delle
  cifre; il caso 6 di `test-srf-una-riga-rows-v1`.
* **Il censimento, rifatto sul catalogo delle liste** (le colonne ordinabili che nominano un documento): non ne manca altro.
* **Provato e rivisto** (`/verifica-db`, 2026-12-26), sullo scratch, da proprietario: l'estratto dei dodici changeSet gira per
  intero e 17 pgTAP non hanno rossi nuovi, quello di F4 14 su 14. La vista dei gruppi cambia solo per le tre colonne e il
  join al building block; il corpo della funzione, confrontato col vivo, solo per l'ordinamento dell'«Origine».
* I casi 13 e 14 costruiscono anche un **ordine numerato da fuori**, senza progressivo: sta dopo gli altri ordini nei due
  versi. Senza il `CASE` attorno al `ROW` il caso 14 è rosso.

I sei pgTAP che nominano la funzione: `test-fn-list-commessa-attivita-v1`, `-provenienza-v1`, `-sorgente-codice-interno-v1`,
`test-lista-commessa-attivita-fatturata-v1`, `test-sorgente-commesse-attivita-v1`, `test-motivo-non-fatturata-v1`.

### 14.2 Che cosa è stato controllato

* **I corpi:** le definizioni delle dieci viste, prima e dopo l'estratto sullo scratch, differiscono solo per le colonne nuove
  e per i `GROUP BY` che le portano. `security_invoker`, permessi e commenti di vista restano.
* **I pgTAP:** 24 file, con e senza l'estratto, da proprietario: nessun rosso nuovo, quello di F4 12 su 12.
* **I tempi su dbdev** del §12.3 non sono stati rimisurati.
* **Guide:** [cruscotti-fatturazione](../../../guide/cruscotti-fatturazione.md) descrive queste viste e
  `scripts/guide_coinvolte.py` non la trova, perché le nomina senza schema e con link a `manual/`. Esito: **indietro** sui nomi
  delle aree, ancora al plurale ritirato il 2026-10-20, corretta; coerente sul resto (gli ordini di partenza vanno per
  anzianità). [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) §4 non diceva che anche la
  serie dell'ordine è bloccata (D-PN-8): corretta.
* **Scheda** di `vw_dash_fatturazione_ddt`: diceva 19 colonne in un punto e 22 in un altro. Sono 22.

## 15. L'arrivo del giro BE/FE (2026-12-26)

Lette le diciassette whitelist del §5, i building block dell'ordinamento (`apps/core/db/_helpers.py`) e il catalogo delle
liste. Nessun file di `backend/` o `frontend/` è stato toccato.

### 15.1 I due censimenti

* **Chi scrive le colonne bloccate (§5.5, punto 1): nessuno.** Le testate di ordini, bolle, resi e commesse si aggiornano solo
  da `execute_dynamic_update` con una whitelist chiusa (`TESTATA_UPDATE_COLUMNS` dei quattro repository), e in nessuna ci sono
  `numero`, `codice`, `progressivo`, `registro_id`, `anno` o `serie`. La distinta si scrive solo dai verbi del DB. Fuori dai
  repository l'unico `UPDATE` è nello smoke `smoke-push-termine-documento-commessa.py`, su data, termine e modalità di
  pagamento.
* **Le liste che ordinano un numero di documento**, rilette dal catalogo (`ui/lista_colonna.csv`, colonne `ordinabile`): quelle
  del §5.2 e del §5.3 ci sono tutte, e ne manca **una**, che il BE non può correggere (§15.3).

### 15.2 Il building block (regola del 2; tocca `core`, `vendite` e `pagamenti`)

✅ **Confermato da Tid il 2026-12-26**, in questa forma.

Lo schema comune alle diciassette chiavi: una voce di whitelist che non è «una colonna col vuoto dove starebbe lo zero».
Due cose cambiano rispetto a oggi, e stanno tutte e due in `apps/core/db/_helpers.py`:

1. **La voce dice da sé dove vanno i suoi vuoti.** `ColonnaOrdinamento`, una stringa (l'espressione SQL) che porta
   `vuoti_in_fondo`: `sql_order_direction_lista` la legge e risponde `ASC NULLS LAST` / `DESC NULLS LAST`. Resta una stringa,
   quindi le whitelist restano `dict[str, str]` e i lettori delle sole chiavi (`parametri_ordinamento`, i validatori, il
   presidio del seed) non cambiano. Non è il «vuoto come massimo» del catalogo: quello sposta il vuoto col verso, questo no,
   e lo dichiara il codice perché è una proprietà dell'espressione, non una scelta di chi configura la lista.
2. **La voce può avere più termini.** Per le quattro liste miste porta anche ciò che ordina prima (il tipo) e dopo (il
   testo); `sql_colonna_ordinata(colonna, direzione)` scrive i tre termini col verso chiesto, e la usano `sql_order_clause`
   e i punti che compongono l'`ORDER BY` a mano. ⛔ Una voce a più termini interpolata a mano in una f-string solleva
   `RuntimeError`: altrimenti ordinerebbe per il solo progressivo, senza un errore.

Sopra ci sta una fabbrica sola, `colonna_progressivo(*, anno, progressivo, serie=None, tipo=None, testo=None)`, che scrive il
`CASE … ROW(…) END` del §5.1. Le differenze fra le liste sono i soli nomi delle colonne.

### 15.3 D-PN-11: le segnalazioni di un lotto, un lettore saltato

`vendite.fn_list_lotto_segnalazioni` ordina la colonna «Riferimento» (lista `vendite.lotto_segnalazioni`) per `x.riferimento`,
cioè per il testo che `vendite.fn_riferimento_gruppo_fatturabile` compone: il numero di un ordine, di una bolla, di un reso, o
il codice della commessa. È una lista mista come quelle di D-PN-7, e l'ordinamento è dentro la funzione, come per D-PN-10: il
BE non lo può correggere. ⚠️ Lì i vuoti stanno **in testa nei due versi** per scelta (la critica del giro, Tid 2026-09-08):
resta così, e la regola del §5.3 vale per le sole righe col riferimento.

**Decisa da Tid il 2026-12-26: dentro questo brief**, come D-PN-10, passo 5d. La funzione ha già
`vendite.fn_get_documento_progressivo` da leggere; firma e colonne non cambiano, quindi nel BE non c'è niente da fare.

### 15.4 Esito del giro BE/FE (2026-12-26)

Solo backend: catalogo delle liste e frontend non cambiano, le chiavi sono le stesse.

| File | Che cosa |
| --- | --- |
| `apps/core/db/_helpers.py` | `ColonnaOrdinamento`, `sql_colonna_ordinata`, `colonna_progressivo`; `sql_order_direction` coi vuoti in fondo nei due versi; `sql_order_direction_lista` e `sql_order_clause` leggono la voce |
| `apps/vendite/db/ordini_repository.py`, `ddt_repository.py`, `resi_repository.py` | Le chiavi del §5.2: numero, ordine e bolla d'origine, le due code dei resi |
| `apps/vendite/db/vendite_repository.py` | Situazione aperta, backlog, le quattro liste della competenza, i gruppi di un lotto; le colonne nuove in coda alle SELECT e nel `GROUP BY` |
| `apps/pagamenti/db/pagamenti_repository.py`, `types.py` | Distinte, coda del riconciliatore, incassi da risolvere; la distinta espone `progressivo`, la riga della coda `contabile_anno` e `contabile_progressivo` |
| Test | `core/tests/db/test_colonna_progressivo.py` (nuovo, senza DB), `vendite/tests/db/test_progressivo_liste_db.py` e `pagamenti/tests/db/test_progressivo_liste_db.py` (nuovi, sul database vero), `pagamenti/tests/db/test_pagamenti_repository_sql.py` (il presidio legge le colonne della voce) |
| Doc | Catalogo e indice dei building block; i manuali API di ordini, bolle, resi, dei tre cruscotti, dei gruppi di un lotto e degli incassi |

* **Una regola in più rispetto al §5.2:** anche nelle liste di un tipo solo, dopo l'espressione viene il **testo** del numero. I
  documenti senza progressivo stanno in fondo nei due versi e fra loro si ordinano per il testo, come nelle liste miste (D-PN-7).
* **Gli spareggi per commessa** delle liste della competenza (`commessa_codice ASC`) seguono i numeri e poi il codice (§5.4).
* **L'ordinamento di partenza dei gruppi di un lotto:** i falliti in cima, poi tipo, numero e testo, tutti coi vuoti in fondo.
  Lì il gruppo che non si risolve resta in fondo, come prima.
* **Gruppi di un lotto:** le tre colonne del riferimento vengono dalla riga da cui viene `riferimento`
  (`array_agg(… ORDER BY g.riferimento, g.commessa_id)[1]`), quelle della commessa solo se la commessa è una.

**Provato sul database vero** (dbdev, `ZEROERP_TEST_DB_E2E=1`, transazioni annullate):

* nove ordini numerati con una cifra, il decimo dopo l'aumento a due, l'undicesimo col numero scritto da fuori: la lista degli
  ordini e la situazione aperta li danno 1 … 10 e poi quello da fuori in su, 10 … 1 e ancora quello da fuori in giù. Un test
  a parte prova che per testo gli stessi ordini non seguono la progressione;
* tre distinte numerate: in ordine di progressivo nei due versi. ⚠️ La distinta col codice scritto a mano non si costruisce
  dall'applicazione: lì i vuoti in fondo li provano il building block e gli ordini;
* ogni altra chiave del §5.2 e del §5.3 eseguita nei due versi, e i tre ordinamenti di partenza della competenza: nessuna
  colonna mancante.

`ruff` pulito sui file toccati, cancello `mypy` senza rilievi nuovi. Lanciati i test di `pagamenti`, di `vendite/tests/db`, di
`core/tests/db`, i due servizi dei cruscotti e i presìdi del seed delle liste: 1289 test. Un rosso che non è di questo giro:
`core/tests/db/test_config_panel_registro_db` (due colonne del pannello di configurazione senza etichetta in `it.json`).

**Non fatto:** la prova a video. Il frontend non cambia, ma un click per lista sull'intestazione del numero resta da fare.

### 15.5 Esito di D-PN-11 (2026-12-26, applicata)

| File | Che cosa fa |
| --- | --- |
| `20261226-49` | `vendite.fn_get_gruppo_fatturabile_riferimento`: riferimento, tipo, anno, serie e progressivo di un gruppo. `fn_riferimento_gruppo_fatturabile` tiene firma e risultato e ne legge il testo |
| `20261226-50` | `vendite.fn_list_lotto_segnalazioni`: il riferimento si ordina per tipo, terna, testo |
| `test-progressivo-liste-miste-v1` | Casi 15, 16 e 17 |
| `test-srf-una-riga-rows-v1` | Caso 7 |

* **`fn_get_documento_progressivo` da sola non bastava** (il §15.3 lo dava per detto): il riferimento di un consumo o di un onere
  è il codice della **commessa**, e la commessa la sceglieva `fn_riferimento_gruppo_fatturabile`, che dava solo il testo. La
  scala è passata nella funzione nuova invece di essere ricopiata. Così la terna segue il testo, come nei gruppi (§12.2).
* **Le righe senza riferimento** restano in testa nei due versi. Una chiave che non si riconosce sta in fondo nei due versi.
* **Firma e colonne non cambiano**: niente da fare nel BE. Nel manuale API delle segnalazioni la riga di `order_by` dice l'ordine nuovo.
* **Provato** sullo scratch, da proprietario: 16 pgTAP senza rossi nuovi. Col solo `-49` i casi 16 e 17 sono rossi. Il caso 15
  chiede alla funzione e alla vista dei gruppi la stessa risposta su cinque gruppi.
* **Su dbdev**, come applicazione, con funzioni temporanee in `ROLLBACK`, su 25 lotti: nelle altre nove chiavi e nei due versi
  righe e ordine identici; per riferimento le stesse righe. Il tempo per riferimento sale (da 63 a 98 ms per tutti e 25), perché
  la chiave si risolve due volte solo lì.
* **Guide:** `scripts/guide_coinvolte.py` non ne trova. La guida della numerazione, §4, è coerente: descrive già quest'ordine.
* **I pgTAP del dopo apply:** `vendite/test-progressivo-liste-miste-v1`, `vendite/test-srf-una-riga-rows-v1`,
  `vendite/test-riferimento-gruppo-fatturabile-v1`, `vendite/test-fn-list-lotto-segnalazioni`,
  `vendite/test-fn-list-lotto-segnalazioni-job`, `vendite/test-registri-log-orario-reale`,
  `vendite/test-sorgente-commenti-al-presente-v1`, `config/test-azioni-riga-registro-v1`, `script/test-vw-giornale-entita`,
  `dbops/test-comment-al-presente-v1`, `dbops/test-riferimenti-morti-v1`.
* **Dopo l'apply (2026-12-26):** i due changeSet risultano eseguiti su dbdev e sullo scratch, e il catalogo porta la funzione
  nuova e la lista che la usa. pgTAP verdi e doc rigenerata, da Tid.

### 15.6 Il collaudo a video (Tid, fatto il 2026-12-26)

In ogni riga: un click sull'intestazione, poi un secondo per rovesciare. La lista deve rispondere senza errori, e l'ordine
essere quello scritto sotto.

**Liste di un tipo solo.** Atteso: anno, poi serie dove c'è, poi numero; i vuoti e i numeri scritti da fuori in fondo nei due versi.

| Fatto | Dove | Intestazione |
| --- | --- | --- |
| [x] | Ordini di vendita | Numero |
| [x] | DDT di vendita | Numero; Ordine |
| [x] | Resi di vendita, tab Resi | Numero; DDT origine |
| [x] | Resi di vendita, tab Da accreditare | Numero; DDT origine |
| [x] | Resi di vendita, tab Da ri-consegnare | Numero; DDT origine |
| [x] | Distinte | Codice |
| [x] | Da abbinare (o Sospese) | Distinta |
| [x] | Incassi da risolvere | Distinta |
| [x] | Competenza fatturazione: gruppi, commesse, residui | Commessa |
| [x] | Lotti fatturazione, un lotto, tab Presi in carico | Commessa |

**Liste miste.** Atteso: i documenti dello stesso tipo stanno insieme e, dentro il tipo, vanno come sopra.

| Fatto | Dove | Intestazione |
| --- | --- | --- |
| [x] | Situazione aperta | Codice |
| [x] | Backlog fatturazione | Codice |
| [x] | Competenza fatturazione, gruppi | Gruppo |
| [x] | Lotti fatturazione, un lotto, tab Presi in carico | Documento |
| [x] | Le righe di una commessa | Origine: le righe senza numero in fondo nei due versi |
| [x] | Lotti fatturazione, un lotto con critiche, tab Segnalazioni | Documento: le righe **senza** documento in testa nei due versi |

⚠️ Il passaggio delle cifre («999» e «1000») a video di solito non si vede, perché i numeri hanno gli zeri davanti: lo
provano i pgTAP e i test del §15.4. Il collaudo guarda che ogni intestazione risponda, il raggruppamento e il posto dei vuoti.
