# Brief FE — Più content tab sulla stessa pagina

## ⏭️ Chi riparte — aggiornato al 2026-12-07

**Riparte: FE**, dall'elenco delle pagine col flag (D2) e poi dal giro 1. Le decisioni D1…D10 sono prese (§7).
Il censimento del giro 0 è fatto (§11, sola lettura): resta da scrivere l'elenco delle pagine
col flag, che aspetta il criterio di D2.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ D1…D10 prese il 2026-12-07 | §7 | — |
| 2 | FE | ✅ Censimento fatto il 2026-12-07 (§11). Resta l'elenco delle pagine col flag di D2 | §11, §6 giro 0 | 1 (solo l'elenco) |
| 3 | FE | Identità della scheda = `id`, contenitore per scheda, potatura della cache, evento «cambio scheda» (nessun cambio visibile) | §6 giro 1 | 2 |
| 4 | FE | Building block «store della scheda», dichiarato a Tid prima di scriverlo (regola del 2) | §6 giro 2 | 3 |
| 5 | FE | Pagina pilota Preventivi: flag di rotta, intenzione dal menu, dialog, nuova scheda | §6 giro 3 | 4 |
| 6 | FE | I drawer appartengono alla loro scheda (se D4 = sì) | §6 giro 4 | 5 |
| 7 | FE | Estensione area per area | §6 giro 5 | 6 |
| 8 | FE | Aggiornamento di frontend-standards §Content Tabs, catalogo BB, split view | §8 | ogni giro |

**Decisioni aperte di Tid**: nessuna. Prese il 2026-12-07: D1…D10; D6, D8 e D10 in forma diversa dalla proposta in tabella (§7). Resta da dichiarare a Tid il building block del giro 2, prima di scriverlo.
**Da committare**: questo brief.

⚠️ **Analisi critica del 2026-12-07** (stessa data della stesura, verifica sul codice): ha
corretto §5.1, §5.2, §5.3, §5.4, l'ordine dei giri e ha aggiunto §5.5 e D7…D10. L'elenco di
ciò che ha smentito sta in §10.

**Perimetro**: solo frontend. Database e backend non cambiano: le API delle liste ricevono i
filtri a ogni richiesta e non tengono stato, quindi due schede della stessa lista sono due
richieste diverse. Le preferenze di colonne e preset sono per utente e per lista, e le due
schede le condividono di proposito.

**Brief vicini verificati** (2026-12-07):

* [frontend/split-view-tab-affiancate.md](frontend/split-view-tab-affiancate.md): progetto
  dello split, già costruito nello store (`pinTab`, `closeSplit`, `swapPanels`). Non copre il
  tema, ma ne è toccato: §5.3.
* [frontend/layout-menu-navigazione.md](frontend/layout-menu-navigazione.md): progetto di
  marzo 2026, in parte superato. Descrive sidebar e menu, non l'identità delle schede.
* Nessun brief aperto sulle content tab o sullo stato delle liste.

**Guide verificate** (`scripts/guide_coinvolte.py` su `stores/tabs.js`, `AppLayout.vue`,
`ContentTabs.vue`, `router/index.js`, `useDrawerFormPreserve.js`, `useListaStoreCore.js`,
`useDrawerChiusuraGlobale.js`):

* [emittenti-fiscali.md](../../guide/emittenti-fiscali.md) §«Il super admin: sceglie dove
  lavorare»: **coerente**. Il cambio di emittente chiude tutte le schede e ricarica, e vale anche
  per le schede doppie. La conferma conta le schede con modifiche non salvate: il conteggio
  resta giusto solo se le modifiche si segnano per scheda (giro 1).
* [architettura-multi-face-auth.md](../../guide/architettura-multi-face-auth.md): **coerente**.
  Lo script la trova per `/api/v1/core/me/`, letto dal guard del router. La guida non descrive
  le schede.
* Documentazione FE che resta indietro a lavoro fatto (non sono guide di dominio, ma si
  aggiornano nello stesso giro): frontend-standards §Content Tabs, catalogo BB voci
  `useTabsStore`, `ContentTabs`, `storePerIstanza`, il brief dello split. Vedi §8.

---

## 1. Cosa chiede Tid

Riaprendo una pagina già aperta in una content tab (per esempio Preventivi), oggi l'applicazione
riattiva quella esistente. Tid vuole poter aprire una **seconda scheda** della stessa pagina, per
esempio per lavorare su un altro cliente senza perdere il lavoro in corso nella prima.

Prima di aprire la nuova scheda compare una dialog. Elenca le schede già aperte per quella pagina,
ognuna con i suoi filtri di ricerca, e fa scegliere fra **andare su una di quelle** e **aprirne
una nuova**.

## 2. Come funziona oggi

Oggi la scheda si identifica con il **percorso** della pagina, a tre livelli.

| Livello | Dove | Cosa fa col percorso |
| --- | --- | --- |
| Store delle schede | [tabs.js](../../../../frontend/src/stores/tabs.js) | `openTab` cerca la scheda per `path` e la riattiva. Lo stesso fanno `serveFarePosto`, `segnalaModifiche`, `updateLabel`, `setContextAware`, `findByPath`, e la persistenza in sessionStorage (`restoreTabs` scarta i doppioni per percorso) |
| Cache delle viste | [AppLayout.vue:183](../../../../frontend/src/core/components/AppLayout.vue#L183) | `<KeepAlive :max="10">` con `:key="$route.path"`: un percorso, un'istanza della vista |
| Stato della lista | gli store di pagina, per esempio [preventivi.js:24](../../../../frontend/src/vendite/preventivi/stores/preventivi.js#L24) | `defineStore('vendite-preventivi', …)` è un singleton: filtri, righe e pagina sono uno per tutta l'applicazione |

Cambiare scheda è una navigazione: `ContentTabs` fa `router.push(tab.path)`.

## 3. Il problema di modello

⚠️ «Poco lavoro» vale per il primo livello. Per il secondo no: vedi §5.1, potatura della cache.

Il primo e il secondo livello si sistemano con poco lavoro. Il terzo no. Se due schede della
stessa pagina condividono lo store, scegliere il cliente Bianchi nella seconda **sposta anche la
prima** da Rossi a Bianchi, senza errori. Lo stato della lista deve appartenere **alla scheda**,
non all'applicazione.

Lo store di pagina non contiene solo la lista. Lo usano anche il drawer, la tabella righe, il form
riga e le dialog della pagina: per Preventivi sono 6 componenti (conteggio del 2026-12-07). Quindi
è lo store **intero** che deve appartenere alla scheda. Il drawer aperto nella scheda A deve
scrivere nello store della scheda A, altrimenti dopo il salvataggio si aggiorna la lista
sbagliata.

## 4. Cosa esiste già

* **`storePerIstanza`** ([catalogo BB](../frontend/catalogo-building-block-frontend.md), riga
  dell'indice L238; ok Tid 2026-09-27) risolve lo stesso difetto un livello più sotto: due drawer
  dello stesso tipo vivi insieme si scrivevano a vicenda nella lista. Crea uno store con un id
  proprio per ogni istanza del componente, e lo distrugge con lo scope del componente. Lo usano le
  sottoliste dei drawer (righe, revisioni, note…).
  ⚠️ **Il suo ciclo di vita è quello del componente, e qui non basta**. Per la scheda serve il
  ciclo di vita della **scheda**, per due motivi:
  1. il `KeepAlive` ha `max=10` e può scartare un'istanza e rimontarla: con lo store legato al
     componente, la scheda perderebbe i suoi filtri;
  2. il pannello dello split rende **una nuova istanza** della vista pinnata, fuori dal
     `KeepAlive` ([split-view](frontend/split-view-tab-affiancate.md) §KeepAlive). Con lo store
     legato al componente mostrerebbe una lista vuota, invece dello stato della scheda pinnata.
     Oggi funziona proprio perché lo store è un singleton.
* **`segnoFiltri`** (indice L300): conta i filtri attivi e distingue i default da quelli scelti
  dall'operatore. È la base per il riassunto dei filtri nella dialog (§5.2). Per mostrare i
  filtri in chiaro («Cliente: Rossi») servono anche le etichette dei valori, che oggi conosce il
  pannello `FiltriLista`. Il giro 3 verifica da dove si leggono senza duplicarle.
* **`ChiudiSchedeDialog`** e la richiesta in attesa nello store (`chiediSchedeDaChiudere`): sono
  lo schema da seguire per la nuova dialog, perché le schede le apre solo il guard del router
  (frontend-standards §Content Tabs).

## 5. Il disegno proposto

### 5.1 Identità della scheda

La scheda è identificata dal suo `id`, e il percorso diventa un suo attributo. Ne seguono quattro
cambiamenti:

* la chiave del `KeepAlive` diventa l'id della scheda attiva;
* modifiche non salvate, etichetta, `contextAware` e split si legano all'id. Oggi
  `useDrawerFormPreserve` segnala le modifiche col percorso
  ([useDrawerFormPreserve.js:286](../../../../frontend/src/core/composables/useDrawerFormPreserve.js#L286)):
  con due schede Preventivi il pallino e la conferma di chiusura finirebbero sulla scheda
  sbagliata;
* persistenza e ripristino conservano le schede doppie, in ordine. Anche la scheda attiva e
  quella pinnata oggi si salvano per percorso (`activeTabPath`, `splitPinnedPath`): diventano
  la posizione in fila, perché gli id si rigenerano a ogni ripristino;
* cambiare fra due schede della stessa pagina non cambia il percorso, quindi non passa dal guard:
  lo gestisce `activateTab`. Dove vive l'identità nell'URL lo decide D1.

Tre cose che ne discendono, e che fanno parte del giro 1:

* **Il contenitore per scheda.** La vista deve sapere di quale scheda è, e non può leggerlo
  dalla scheda attiva: nel pannello dello split la sua scheda è quella pinnata. Serve un
  componente contenitore, uno per scheda, che fornisce l'id con provide e rende la vista. Lo
  usano sia `AppLayout` sia `SplitReadonlyPanel`, che oggi usa il percorso come chiave
  ([SplitReadonlyPanel.vue](../../../../frontend/src/core/components/SplitReadonlyPanel.vue)).
* **La potatura della cache.** `KeepAlive` non toglie un'istanza per chiave, e oggi nessuno lo
  fa: una scheda chiusa resta in cache finché non la scarta il limite. Con la chiave per
  percorso l'istanza viene riusata alla riapertura. Con la chiave per id non verrà riusata mai:
  resta un'istanza morta, coi watcher vivi su uno store che `removeTab` ha distrutto, e occupa
  uno dei posti della cache (che sono quanti `TABS.MAX_OPEN`) facendo scartare le schede vive.
  La chiusura della scheda deve togliere la sua istanza dalla cache.
* **L'evento «cambio scheda».** Oggi i drawer si chiudono al cambio di percorso. Fra due schede
  della stessa pagina il percorso non cambia e il drawer della prima resterebbe sopra la
  seconda. Il segnale di chiusura si alza anche al cambio di scheda, così il comportamento di
  oggi resta uguale per tutte le schede. Cosa farne dopo lo decide D4 (§5.4).

### 5.2 La dialog

Si apre quando l'operatore apre una pagina che ammette più schede (D2) e ne ha già almeno una
aperta. Contenuto:

* una riga per ogni scheda aperta di quella pagina: etichetta, riassunto dei filtri, pallino se
  ha modifiche non salvate. Cliccando una riga ci si va, che è il comportamento di oggi;
* **«Apri nuova scheda»**, che apre una scheda coi filtri iniziali della lista. Rientra nel limite
  di `TABS.MAX_OPEN`: se non c'è posto, si passa dalla `ChiudiSchedeDialog` che esiste già;
* «Annulla» lascia l'operatore dov'era.

Scorciatoia: Ctrl+clic (o clic centrale) su una voce di menu apre subito una nuova scheda, senza
dialog (D3).

**Chi fa partire la dialog.** Il guard del router da solo non basta, per due motivi:

* chi è già su Preventivi e clicca «Preventivi» nel menu chiede una navigazione verso la rotta
  in cui si trova. Il router la scarta come duplicata e il guard non gira: è il caso più comune,
  e la dialog non partirebbe;
* per il guard un clic dal menu, un Ctrl+clic e un link diretto sono la stessa cosa (un
  `router.push`), mentre D3 e D6 li trattano in tre modi diversi.

Chi clicca dichiara quindi la sua **intenzione** nello store delle schede (dal menu, nuova
scheda subito, da link) e naviga forzando la navigazione anche verso la stessa rotta. Il guard
legge l'intenzione e resta **l'unico punto che apre le schede**: la regola di
frontend-standards §Content Tabs non cambia. Senza intenzione dichiarata vale il comportamento
del link (D6). Le navigazioni che la pagina fa su se stessa (`router.replace` per ripulire la
query) restano sulla scheda attiva e non aprono mai la dialog.

Al limite di schede non compaiono due dialog di seguito: compare solo `ChiudiSchedeDialog`,
estesa (D10, §7). Il riassunto dei filtri di una scheda è quindi un pezzo solo, usato da tutte
e due le dialog e dal tooltip dell'etichetta (D5).

### 5.3 Lo store della scheda

È un building block nuovo, o un'estensione di `storePerIstanza` (va deciso con Tid prima di
scriverlo, regola del 2):

* lo store di pagina ha un id per scheda (`vendite-preventivi@<id scheda>`). Lo crea la vista al
  primo montaggio e lo **distrugge `removeTab`**, non lo smontaggio del componente: così il
  rimontaggio dopo lo scarto del `KeepAlive` e il pannello dello split ritrovano lo stesso store;
* ⚠️ superato, vedi «La forma proposta» qui sotto: la vista lo passa ai componenti figli con
  provide/inject. I figli non importano più `usePreventiviStore` direttamente: oggi lo
  importano in 6 file per Preventivi;
* lo store resta `userScoped` e si azzera al logout;
* le pagine che non ammettono più schede (D2) non cambiano: hanno un solo store. ⚠️ Questo
  crea due comportamenti alla chiusura della scheda, e lo decide D8.

**La forma proposta** (analisi critica del 2026-12-07) è quella di `storePerIstanza`: il nome
resta e cambia ciò che restituisce. `usePreventiviStore()` legge l'id della scheda fornito dal
contenitore (§5.1) e restituisce lo store di quella scheda. Pinia dà lo stesso store a parità
di id, quindi tutti i componenti della scheda, drawer compresi, ricevono lo stesso senza
cambiare una riga. Convertire una pagina è una riga nel file dello store.

* I drawer sono teleportati sul body, ma l'id fornito segue l'albero dei componenti e non il
  DOM: il drawer riceve la scheda di chi l'ha aperto.
* ⛔ Fuori da un setup (un'azione di un altro store, una callback asincrona) l'id della scheda
  non si può leggere. Lì la chiamata **lancia un errore**: non ripiega su uno store unico,
  perché scriverebbe nella lista sbagliata senza dirlo. Il censimento del giro 0 elenca queste
  chiamate.

**Chiudere la scheda distrugge il suo stato.** Oggi lo store è unico e sopravvive alla
chiusura: chi chiude Preventivi e la riapre ritrova i filtri. Con lo store della scheda li
perde. È un cambio visibile, e riguarda D8.
⚠️ Deciso con D8 (§7): la pagina ricorda gli ultimi filtri della scheda chiusa e li riprende
quando non è aperta in nessuna scheda; chi li salva è solo lo store di casa (§11.4).

**Dopo un ricaricamento della pagina** (F5) si ripristinano le schede ma non i filtri, che non
sono salvati nemmeno oggi. Due schede Preventivi tornano uguali. Lo decide D9.

⚠️ Da verificare nel censimento: gli store di pagina letti **da fuori** della loro pagina (widget
della home, lookup, contatori). Fuori dalla pagina non c'è una scheda, quindi non si sa quale
store leggere. Se esistono, quel consumatore va separato dallo store di pagina prima del pilota.

### 5.4 I drawer al cambio scheda

Oggi un cambio di percorso chiude **tutti** i drawer
(`chiudiDrawerAlCambioPagina` in [router/index.js](../../../../frontend/src/router/index.js),
decisione del 2026-08-19). Fra due pagine diverse cambiare scheda è un cambio di percorso: chi
passa da un preventivo aperto a un'altra scheda e poi torna trova il drawer chiuso.

⚠️ Fra due schede **della stessa pagina** il percorso non cambia, e la regola di oggi non
scatta: il drawer della prima resterebbe aperto sopra la seconda. Per questo il giro 1 alza il
segnale di chiusura anche al cambio di scheda (§5.1). Ne segue che D4 non è un'aggiunta
facoltativa in coda: con D4 = no resta la chiusura del giro 1, con D4 = sì il giro 4 la
sostituisce col nascondere.

La decisione del 2026-08-19 risolveva un caso diverso: l'operatore che **naviga verso un'altra
pagina** (un link, una voce di menu) si trovava la pila dei drawer davanti alla pagina d'arrivo.
Cambiare scheda è un altro gesto: si lascia il lavoro e lo si riprende. Distinguere i due casi
**rivede** quella decisione, e lo decide Tid (D4). Tecnicamente è il pezzo più delicato: i drawer
sono teleportati sul body e dovrebbero sapere a quale scheda appartengono, per nascondersi senza
chiudersi. Il tema esiste già oggi con una scheda per pagina; con più schede della stessa pagina
diventa più visibile.

### 5.5 La query dell'URL e la ricerca universale

L'URL è uno solo, e due schede della stessa pagina lo vedono tutte e due.

* **I link diretti** (`?tab=`, `?search=`, `ddt_id`…) si leggono alla riattivazione della vista
  e con un `watch` sulla rotta. Sotto `KeepAlive` i watcher restano vivi anche quando la vista
  non è a video, e oggi ogni vista si protegge chiedendosi «è la mia rotta?» dal **nome** della
  rotta ([useTabDaQuery.js](../../../../frontend/src/core/composables/useTabDaQuery.js),
  [MovimentiView.vue:51](../../../../frontend/src/magazzino/views/MovimentiView.vue#L51)). Con
  due schede sullo stesso percorso la risposta è sì per entrambe: il link lo consumerebbero
  tutte e due. La protezione diventa «è la mia rotta **e** sono la scheda attiva».
* **La ricerca universale** scrive un termine unico per tutta l'applicazione
  (`ctx.searchTerm`), e ogni lista lo segue
  ([useSearchTable.js](../../../../frontend/src/core/composables/useSearchTable.js)). Cercare
  «Bianchi» sposta anche la scheda che lavorava su Rossi, cioè proprio il caso del §1. Lo
  decide D7.

## 6. Giri

| Giro | Contenuto | Esce verde se |
| --- | --- | --- |
| 0 | **Censimento**. Per ogni store di pagina: chi lo importa, dentro e fuori la pagina, chi lo chiama fuori da un setup, e che stato tiene oltre allo scheletro di lista. Ogni uso del percorso come identità della scheda (§5.1) e ogni vista che legge la query (§5.5) | Elenco completo nel brief, ogni voce con l'esito |
| 1 | **Identità = id**. Store delle schede, contenitore per scheda (anche nello split), potatura della cache alla chiusura, modifiche non salvate, persistenza, segnale di chiusura dei drawer al cambio scheda. Ancora nessuna scheda doppia: a video non cambia niente | `tabs.spec.js` e `ChiudiSchedeDialog.spec.js` verdi, con test nuovi su due schede dello stesso percorso a livello di store; spec della potatura: chiusa una scheda, la sua istanza è smontata |
| 2 | **BB store della scheda** (§5.3), con spec propria: creazione, stesso store da più componenti della scheda, rimontaggio dopo lo scarto, split, chiusura, logout, errore fuori da un setup, ultimi filtri della pagina ricordati alla chiusura e ripresi solo se la pagina non è aperta (D8) | Spec verde; voce nel catalogo e indice rigenerato |
| 3 | **Pilota Preventivi**: flag di rotta, intenzione dal menu, dialog di scelta, `ChiudiSchedeDialog` estesa al limite (D10), Ctrl+clic, store per scheda, riassunto filtri, link diretto in una scheda nuova (D6), ricerca universale solo sulla scheda d'arrivo (D7), protezione dei link diretti (§5.5) | Collaudo in-app: due schede Preventivi con clienti diversi; salvataggio da un drawer nella prima: la seconda **conserva i suoi filtri** (si ricarica, ed è giusto: `useTabFreshness`); clic su «Preventivi» stando su Preventivi: compare la dialog; drawer aperto e cambio verso l'altra scheda Preventivi: nessun drawer davanti |
| 4 | **Drawer per scheda** (§5.4), se D4 = sì | Collaudo: drawer aperto, cambio scheda, ritorno, drawer al suo posto con le modifiche. Anche fra due schede della stessa pagina |
| 5 | **Estensione** alle altre pagine elencate in D2, area per area | Un collaudo per area |

## 7. Decisioni di Tid

✅ **Prese da Tid il 2026-12-07, come da proposta**: D1 (identità solo nello store), D2 (flag di
rotta sulle liste di lavoro), D3 (dialog dal menu, Ctrl+clic senza dialog), D4 (i drawer
restano nascosti al cambio scheda: il giro 4 si fa), D5 («Preventivi (2)», numero stabile),
D9 (dopo F5 filtri iniziali).

✅ **Prese da Tid il 2026-12-07, in forma diversa dalla proposta scritta in tabella**:

* **D6 — il link diretto apre una scheda nuova**, quando la pagina ammette più schede. Non
  atterra su una scheda esistente, perché ne sostituirebbe i filtri. Sulle pagine che non
  ammettono più schede resta il comportamento di oggi. Al limite di schede vale D10.
* **D7 — sì**: il termine della ricerca universale arriva solo alla scheda in cui si atterra;
  le altre schede restano ferme. Oggi ogni lista aperta, anche in secondo piano, lo copia nella
  sua casella di ricerca e si ricarica (verificato sul codice, non in-app).
* **D8 — lo stato è della scheda, ma la pagina ricorda gli ultimi filtri.** Alla chiusura di
  una scheda i suoi filtri si salvano come «ultimi filtri della pagina». Chi apre la pagina
  quando **non** è aperta in nessuna scheda riparte da quelli, come oggi. Chi sceglie «Apri
  nuova scheda» con la pagina già aperta parte dai filtri iniziali. Si ricordano i filtri, non
  le righe. Vale per tutte le pagine allo stesso modo.

* **D10 — sempre una dialog sola per clic.** Sotto il limite di schede compare la dialog di
  scelta (§5.2). Al limite compare **solo** `ChiudiSchedeDialog`, con due aggiunte sulle righe
  delle schede della stessa pagina: il riassunto dei filtri e l'azione «vai a questa scheda».
  Oggi la dialog elenca le schede con le spunte e fa «chiudi e apri»: non fa andare su una
  scheda esistente e non mostra i filtri (verificato sul codice). Vale anche per il link
  diretto di D6 quando non c'è posto.

| # | Domanda | Proposta |
| --- | --- | --- |
| D1 | Dove vive l'identità della scheda: solo nello store delle schede, o anche nell'URL (`?scheda=2`)? | **Solo nello store.** La query è già usata da `?tab=` per le sezioni interne e dai link diretti, che la ripuliscono con `router.replace`. Inoltre la chiusura dei drawer guarda di proposito il solo percorso. Una chiave in più nella query si scontrerebbe con tutti e tre |
| D2 | Quali pagine ammettono più schede? | Un flag nella `meta` della rotta, acceso sulle **liste di lavoro** (documenti, anagrafiche, code). Spento su configurazione e amministrazione, dove due copie dello stesso editor creano confusione. L'elenco si scrive nel giro 0 |
| D3 | La dialog compare sempre, quando la pagina è già aperta? | Sì dal menu. Ctrl+clic o clic centrale aprono una nuova scheda senza dialog |
| D4 | Cambiare scheda lascia i drawer aperti (nascosti) invece di chiuderli? | **Sì**, distinguendo «cambio scheda» da «navigazione verso un'altra pagina», che continua a chiuderli. Rivede la decisione del 2026-08-19 (§5.4). Giro 4. Con «no», cambiare scheda chiude i drawer sempre, anche fra due schede della stessa pagina (giro 1) |
| D5 | Come si distingue l'etichetta della seconda scheda? | «Preventivi (2)», col riassunto dei filtri nel tooltip. Resta la rinomina manuale che esiste già (`updateLabel`). Il numero si calcola a video (l'etichetta salvata è una chiave di traduzione) e **non cambia** quando si chiude un'altra scheda: «Preventivi (2)» resta tale anche se resta sola |
| D6 | Un link diretto (per esempio «apri la coda filtrata su questo DDT») verso una pagina aperta due volte: dove atterra? | Nella scheda attiva, se è di quella pagina; altrimenti nell'ultima usata di quella pagina. Nessuna dialog: chi segue un link vuole arrivare, non scegliere. ⚠️ Il link sovrascrive i filtri della scheda in cui atterra, cioè il lavoro che la seconda scheda serve a proteggere. L'alternativa è che il link apra una scheda nuova quando la pagina ammette più schede |
| D7 | La ricerca universale vale per tutte le schede o solo per quella attiva? (§5.5) | **Solo per la scheda attiva** quando la pagina ammette più schede: altrimenti cercare un cliente sposta anche l'altra scheda. Rivede il comportamento di oggi, dove il termine è unico per tutta l'applicazione |
| D8 | Lo store della scheda vale per **tutte** le pagine, o solo per quelle che ammettono più schede? | **Tutte.** Un solo ciclo di vita: chiudere una scheda ne butta lo stato, ovunque. Il flag di D2 decide solo se si può aprire la seconda. Con «solo quelle col flag», chiudere e riaprire conserva i filtri su alcune pagine e li perde su altre. In entrambi i casi cambia il comportamento di oggi (i filtri sopravvivono alla chiusura) |
| D9 | Dopo un ricaricamento della pagina (F5) le schede tornano coi filtri iniziali: va bene? | Sì, come oggi: i filtri non sono salvati nemmeno adesso. Salvarli per scheda è uno sviluppo a parte |
| D10 | «Apri nuova scheda» senza posto libero: due dialog di seguito (scelta, poi cosa chiudere)? | Sì: sono due domande diverse, e la seconda compare solo al limite. L'alternativa è spegnere «Apri nuova scheda» al limite, con la spiegazione |

## 8. Documenti da aggiornare a lavoro fatto

* [frontend-standards.md](../frontend/frontend-standards.md) §Content Tabs: identità della
  scheda, pagine con più schede, la dialog, Ctrl+clic.
* [Catalogo BB frontend](../frontend/catalogo-building-block-frontend.md): voci `useTabsStore`,
  `ContentTabs`, `storePerIstanza` e la voce nuova del giro 2. Poi
  `python3 scripts/gen_indice_bb.py`.
* [split-view-tab-affiancate.md](frontend/split-view-tab-affiancate.md) §KeepAlive: il pannello
  dello split legge lo store della scheda pinnata.

## 9. Fatti datati

Conteggi del 2026-12-07, presi per dare l'ordine di grandezza del lavoro. Non decidono nulla e
vanno rifatti nel giro 0:

* 84 file costruiscono uno store di lista con `useListaStoreCore`, `createCrudStore` o
  `createListaStore`;
* 231 componenti `.vue` importano direttamente uno store di dominio;
* `usePreventiviStore` è importato da 6 componenti, tutti in `vendite/preventivi/`;
* `storePerIstanza` è già adottato da 27 store; nessuno è uno store di pagina.

## 10. Cosa ha smentito l'analisi critica (2026-12-07)

Verifica sul codice, senza lanciare nulla. Resta scritto perché non si riparta dalle stesse
ipotesi.

| Ipotesi della prima stesura | Cosa dice il codice | Dove è corretto |
| --- | --- | --- |
| La dialog la fa partire il guard | Un clic sulla voce della pagina in cui si è già è una navigazione duplicata: il guard non gira. E il guard non distingue menu, Ctrl+clic e link | §5.2 |
| Cambiare scheda è sempre un cambio di percorso, quindi chiude i drawer | Fra due schede della stessa pagina il percorso non cambia e i drawer restano | §5.1, §5.4 |
| Cambiare la chiave del `KeepAlive` è poco lavoro | Nessuno pota la cache alla chiusura: con la chiave per id restano istanze morte | §5.1 |
| I figli ricevono lo store dalla vista e cambiano import | Basta che lo store legga l'id della scheda: i consumatori non cambiano | §5.3 |
| La vista crea lo store «della sua scheda» | Non era detto come conosce la sua scheda: nello split non è quella attiva | §5.1 |
| Il giro 3 è verde se «la lista dell'altra non cambia» | L'altra lista si ricarica per `useTabFreshness`, ed è giusto: deve conservare i suoi filtri | §6 |
| Database, backend e URL fuori dal tema | La query dell'URL e la ricerca universale sono condivise fra le due schede | §5.5, D7 |
| Riferimento `router/index.js:851` | La funzione è `chiudiDrawerAlCambioPagina`, più sotto: citata per nome | §5.4 |

## 11. Censimento del giro 0 (2026-12-07)

Sola lettura, sul codice di `frontend/src` senza gli spec. I conteggi sono fatti datati: dicono
dove guardare, non decidono nulla. Sostituiscono quelli del §9.

### 11.1 Gli store

121 funzioni `useXxxStore` esportate: 7 globali (`stores/`), 28 già per istanza
(`storePerIstanza`), 86 singleton di dominio. I singleton di dominio sono i candidati a
diventare store della scheda.

| Domanda del giro 0 | Esito |
| --- | --- |
| Store di dominio importati da fuori dell'albero di una pagina (`core/`, `stores/`, `router/`, `App.vue`) | **Uno**: `useRicercaSoggettiStore`, della ricerca universale ([SearchDrawer.vue](../../../../frontend/src/core/components/SearchDrawer.vue), in topbar). Non ha una scheda: resta singleton, non si converte. Nessun widget della home e nessun contatore legge uno store di pagina |
| Store di dominio chiamati fuori da un setup | **Nessuno trovato**. Nessuno store di dominio ne importa un altro. L'unico file `.js` che ne chiama uno è il composable [usePrendiInCarico.js](../../../../frontend/src/pratiche/composables/usePrendiInCarico.js), nel corpo (quindi nel setup di chi lo usa). ⚠️ La ricerca guarda l'indentazione delle chiamate nei `.vue`: è un indizio, non una prova. La prova è l'errore del §5.3, che scatta al primo uso |
| Store che tengono stato oltre la lista | 63 degli 86 sono costruiti su `useListaStoreCore`, `createCrudStore` o `createListaStore`; gli altri 23 sono scritti a mano (code dei pagamenti, dashboard, admin delle liste, lotti di fatturazione). Gli store dei documenti (preventivi, offerte, ordini, DDT, resi, contratti) aggiungono alla lista solo **azioni**, senza stato proprio: verificato su `preventivi.js`, gli altri si verificano alla conversione |

⚠️ **Una pagina non è l'unica a usare il suo store.** I drawer autonomi portano lo store di
una pagina dentro le altre:

| Store | Raggiunto anche da |
| --- | --- |
| `useSoggettiStore` | 16 viste (il drawer del soggetto si apre da clienti, fornitori, documenti di vendita, pratiche…) |
| `usePraticheStore` | 12 viste (drawer della pratica dai documenti di vendita) |
| `useDocumentiPerSorgenteStore` | 9 viste. Non è uno store di lista: tiene la sorgente corrente (`setSorgente`) |
| `useResiStore` | DDT ([DdtResoDialog.vue](../../../../frontend/src/vendite/ddt/components/DdtResoDialog.vue)) |
| `useContrattiStore` | Offerte |
| `useUiAdminStore` | le due viste delle personalizzazioni delle liste |

Con la forma del §5.3 (lo store legge l'id della scheda) il drawer del soggetto aperto nella
scheda Preventivi riceve `soggetti@<scheda Preventivi>`: uno store suo, vuoto, separato da
quello della pagina Soggetti. È il comportamento giusto (la pagina Soggetti si aggiorna con
`useTabEvents`, non con lo stato condiviso), ma oggi i due **condividono** lo store. Alla
conversione di ognuno di questi store si verifica che nessun consumatore conti sullo stato
condiviso: è una voce del collaudo del giro 5, store per store.

L'elenco completo, store per store con gli importatori, si rigenera: non è ricopiato qui
perché invecchia al primo commit.

### 11.2 Il percorso usato come identità della scheda

| Dove | Che cosa |
| --- | --- |
| [tabs.js](../../../../frontend/src/stores/tabs.js) | `openTab`, `serveFarePosto`, `segnalaModifiche` (e la mappa `sorgentiSporche`, con chiave il percorso), `updateLabel`, `setContextAware`, `findByPath`; in persistenza `activeTabPath`, `splitPinnedPath` e lo scarto dei doppioni in `restoreTabs` |
| [AppLayout.vue:184](../../../../frontend/src/core/components/AppLayout.vue#L184) | chiave del `KeepAlive` = `$route.path` |
| [SplitReadonlyPanel.vue:70](../../../../frontend/src/core/components/SplitReadonlyPanel.vue#L70) | chiave della vista pinnata = `pinnedTab.path`; il componente si risolve dal percorso (questo resta) |
| [useDrawerFormPreserve.js:286](../../../../frontend/src/core/composables/useDrawerFormPreserve.js#L286) | `segnalaAllaTab` legge `useRoute().path` al montaggio: unico chiamante di `segnalaModifiche` |
| [router/index.js](../../../../frontend/src/router/index.js) | il guard chiama `serveFarePosto(to.path)` e `openTab`; `chiudiDrawerAlCambioPagina` confronta `to.path` e `from.path` |
| [ContentTabs.vue](../../../../frontend/src/core/components/ContentTabs.vue), `SplitReadonlyPanel`, `useConfirmCloseTab` | attivano per `id` e poi navigano con `router.push(tab.path)`: fra due schede dello stesso percorso la navigazione è duplicata e non succede nulla (§5.1) |

`updateLabel`, `setContextAware` e `findByPath` non hanno chiamanti fuori dallo store e dai
suoi spec: si convertono senza toccare altro. `SidebarDomain` confronta `route.path` con la
voce di menu per evidenziarla: non è identità della scheda, resta com'è.

### 11.3 Chi legge la query dell'URL

| Come | Chi | Rischio con due schede dello stesso percorso |
| --- | --- | --- |
| `useIngressoDaQuery` (`watch` sulla rotta + `onActivated`, guard sul nome della rotta) | Articoli, Clienti, Fornitori, Soggetti, `SpecializzazionePagina`, Lotti, Contratti, Promo articoli; e `useTabDaQuery`, che ci sta sopra: Code di lavoro, Disponibilità, Unità di misura, Accessi, Processi automatici | Il `watch` gira anche nella scheda non a video: il link lo consumano tutte e due. La protezione «sono la scheda attiva» va **nel composable**, una volta |
| A mano, solo in `onActivated` | Movimenti (con guard sul nome), Resi, Pratiche (dashboard), Giornale, Error log, `FattureSearchTable` | `onActivated` scatta solo nella scheda che torna a video: già giusto. Sono sei copie della stessa logica di `useIngressoDaQuery`: la regola del 2 è già superata, da dire a Tid quando il giro 3 tocca il composable |
| `useSearchTable` | ogni lista: `?search=` e `ctx.searchTerm` con un `watch` | Il `watch` su `ctx.searchTerm` gira in ogni lista viva, anche non a video: è D7 |

### 11.4 Cosa aggiunge il censimento al disegno

* Nessun consumatore va separato dallo store di pagina prima del pilota: il timore del §5.3
  («store letti da fuori della pagina») non ha un caso, a parte la ricerca universale, che
  non si converte.
* D8, nella forma decisa (§7: lo stato è della scheda, su tutte le pagine; la pagina ricorda
  gli ultimi filtri), ha due ricadute che vengono dai drawer autonomi (§11.1):
  * i drawer autonomi aperti da un'altra pagina smettono di condividere lo stato con la pagina
    di casa: il drawer del soggetto nella scheda Preventivi ha `soggetti@<scheda Preventivi>`.
    È lavoro di verifica in più nel giro 5, store per store;
  * ⛔ **gli ultimi filtri li salva e li legge solo lo store di casa della scheda**, cioè quello
    della pagina che la scheda mostra. Alla chiusura della scheda Preventivi si distrugge anche
    `soggetti@<scheda Preventivi>`: se salvasse i suoi filtri, scriverebbe nei ricordi della
    pagina Soggetti lo stato di un drawer, e chi apre Soggetti partirebbe da filtri mai scelti
    lì. Allo stesso modo uno store preso in prestito da un drawer nasce coi filtri iniziali,
    non coi ricordi della sua pagina. Il building block del giro 2 deve quindi sapere quale
    store è di casa per la scheda: lo dichiara la rotta o la vista, non si deduce dal nome.
    È una voce della spec del giro 2.
* La protezione dei link diretti (§5.5) è una modifica in **un** composable per 13 viste, più
  sei viste scritte a mano che non ne hanno bisogno.
