# Brief FE — Più content tab sulla stessa pagina

## ⏭️ Chi riparte — aggiornato al 2026-12-08

**✅ BRIEF CHIUSO il 2026-12-08, archiviato in `work-done/2026/`. Non riparte nessuno.** Tutte le 37 pagine del §11.5 ammettono più schede, coi loro store per scheda e gli ultimi filtri (D8); i giri 0…5 sono fatti e collaudati in-app da Tid, l'ultimo (gruppi 3 e 4, §20.5, §21.5) il 2026-12-08 senza rilievi. Nessuna copia a mano della query resta (D15). Decisioni prese: D1…D20. Debito: nessuno.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ D1…D10 prese il 2026-12-07 | §7 | — |
| 2 | FE | ✅ Giro 0 chiuso il 2026-12-07: censimento (§11.1…11.4) ed elenco delle pagine col flag (§11.5) | §11, §6 giro 0 | — |
| 2-bis | Tid | ✅ D11 presa il 2026-12-07 (come da proposta) | §11.5 | — |
| 3 | FE | ✅ Giro 1 fatto il 2026-12-07 (§12): identità = `id`, contenitore per scheda, potatura, «cambio scheda». Spec verdi; verificato (`/verifica`, due difetti di `AppLayout` corretti, §12.4); collaudo in-app di Tid superato il 2026-12-07 (§12.3, §12.4) | §6 giro 1, §12 | — |
| 4 | FE | ✅ Giro 2 fatto il 2026-12-07 (§13): building block `storeDellaScheda`, nella forma approvata da Tid (§13.1). Spec verde, voce nel catalogo, indice rigenerato | §6 giro 2, §13 | — |
| 5 | FE | ✅ Giro 3 fatto il 2026-12-07 (§14): pilota Preventivi, con D12…D15 prese all'apertura. Spec verdi; collaudo in-app di Tid superato il 2026-12-07 (§14.4); verificato (`/verifica`, due difetti corretti, §14.5) | §6 giro 3, §14 | — |
| 5-bis | Tid | ✅ D16 presa il 2026-12-07, come da proposta | §15.3 | — |
| 6 | FE | ✅ Giro 4 fatto il 2026-12-08 (§15): i drawer restano alla loro scheda (D4), velo sotto la barra delle schede (D16). Spec verdi | §6 giro 4, §15 | — |
| 6-bis | Tid | ✅ Collaudo in-app del giro 4 superato il 2026-12-08: quattro rilievi, corretti nello stesso giro (§15.7) | §15.6, §15.7 | 6 |
| 7 | FE | ✅ Giro 5, Vendite, fatto il 2026-12-08 (§16): flag sulle 11 rotte che mancavano, 13 store per scheda, Resi e Fatture su `useIngressoDaQuery`, il collegamento delle fatture nello store. Spec, lint e build verdi | §16 | — |
| 7-bis | Tid | ✅ Collaudo in-app del giro 5 sulle Vendite superato il 2026-12-08, senza rilievi | §16.5 | — |
| 7-ter | FE | ✅ Giro 5, gruppo 1, fatto il 2026-12-08 in parallelo al gruppo 2 (§18): flag sulle 7 rotte, 7 store per scheda; le liste che partono vuote chiedono la lista al montaggio e decide il cancello (§18.3). Spec, lint e build verdi | §18 | — |
| 7-quater | Tid | ✅ Collaudo in-app del gruppo 1 superato il 2026-12-08 | §18.5 | 7-ter |
| 7-quinquies | FE | ✅ Giro 5, gruppo 2, fatto il 2026-12-08 in parallelo al gruppo 1 (§19): flag sulle 10 rotte, 10 store per scheda, Movimenti su `useIngressoDaQuery`. Spec, lint e build verdi | §19 | — |
| 7-quinquies-bis | Tid | ✅ D17 decisa il 2026-12-08: la vista legge la rotta della SUA scheda, non quella a video (difetto di oggi di Code righe e Documenti interni) | §19.3 | — |
| 7-quinquies-ter | FE | ✅ D17 fatta il 2026-12-08: `useRottaDellaScheda()` in `core/scheda.js`, Code righe e Documenti interni la usano. Spec, lint e build verdi | §19.3 | 7-quinquies-bis |
| 7-sexies | Tid | ✅ Collaudo in-app del gruppo 2 superato il 2026-12-08, senza rilievi (D17 compresa, punto 9) | §19.5 | 7-quinquies |
| 7-septies | FE | ✅ Giro 5, gruppo 3, fatto il 2026-12-08 (§20): flag sulle 7 rotte di Strumenti, 8 store per scheda, Giornale ed Error log su `useIngressoDaQuery` con `alRientro` (D18), `?tab=` non è un link diretto (D19). Spec, lint e build verdi | §20 | 7-sexies |
| 7-septies-ter | Tid | ✅ D18 e D19 prese il 2026-12-08, come da proposta | §20.3 | — |
| 7-septies-bis | FE | ✅ Giro 5, gruppo 4, fatto il 2026-12-08 (§21): flag sulla gestione delle pratiche, store per scheda, i tre link della dashboard su `useIngressoDaQuery` con `arrivatiAlMontaggio` (D20, anche Fatture) e `alRientro`. Spec, lint e build verdi | §21 | 7-sexies |
| 7-septies-quater | Tid | ✅ D20 presa il 2026-12-08, come da proposta | §21.3 | — |
| 7-octies | Tid | ✅ Collaudi in-app dei gruppi 3 (§20.5) e 4 (§21.5) superati il 2026-12-08, senza rilievi | §20.5, §21.5 | 7-septies, 7-septies-bis |
| 7-nonies | FE | ✅ Chiusura il 2026-12-08: suite vitest intera verde (§22), brief archiviato in `work-done/2026/` | §22 | 7-octies |
| 8 | FE | ✅ Aggiornamento di frontend-standards §Content Tabs, catalogo BB, split view, giro per giro | §8 | — |

**Decisioni aperte di Tid**: nessuna. D20 presa il 2026-12-08 (§21.3), D18 e D19 lo stesso giorno (§20.3), D17 lo stesso giorno (§19.3). Prese il 2026-12-07: D1…D16; D6, D8 e D10 in forma diversa dalla proposta in tabella, D12…D15 all'apertura del giro 3 (§7). La forma del building block del giro 2 l'ha approvata Tid il 2026-12-07 (§13.1).
**Da committare**: niente. I gruppi 3 e 4 e la chiusura sono committati insieme il 2026-12-08; i gruppi 1 e 2 il 2026-12-08, il giro sulle Vendite il 2026-12-08, il giro 4 in `918ae5cfe` (correzioni del collaudo in `de6e834f5`), i giri 0…3 da Tid il 2026-12-07.

⚠️ **Analisi critica del 2026-12-07** (stessa data della stesura, verifica sul codice): ha
corretto §5.1, §5.2, §5.3, §5.4, l'ordine dei giri e ha aggiunto §5.5 e D7…D10. L'elenco di
ciò che ha smentito sta in §10.

**Perimetro**: solo frontend. Database e backend non cambiano: le API delle liste ricevono i
filtri a ogni richiesta e non tengono stato, quindi due schede della stessa lista sono due
richieste diverse. Le preferenze di colonne e preset sono per utente e per lista, e le due
schede le condividono di proposito.

**Brief vicini verificati** (2026-12-07):

* [frontend/split-view-tab-affiancate.md](../../work-in-progress/frontend/split-view-tab-affiancate.md): progetto
  dello split, già costruito nello store (`pinTab`, `closeSplit`, `swapPanels`). Non copre il
  tema, ma ne è toccato: §5.3.
* [frontend/layout-menu-navigazione.md](../../work-in-progress/frontend/layout-menu-navigazione.md): progetto di
  marzo 2026, in parte superato. Descrive sidebar e menu, non l'identità delle schede.
* Nessun brief aperto sulle content tab o sullo stato delle liste.

**Guide verificate** (`scripts/guide_coinvolte.py` su `stores/tabs.js`, `AppLayout.vue`,
`ContentTabs.vue`, `router/index.js`, `useDrawerFormPreserve.js`, `useListaStoreCore.js`,
`useDrawerChiusuraGlobale.js`):

* [emittenti-fiscali.md](../../../guide/emittenti-fiscali.md) §«Il super admin: sceglie dove
  lavorare»: **coerente**. Il cambio di emittente chiude tutte le schede e ricarica, e vale anche
  per le schede doppie. La conferma conta le schede con modifiche non salvate: il conteggio
  resta giusto solo se le modifiche si segnano per scheda (giro 1).
* [architettura-multi-face-auth.md](../../../guide/architettura-multi-face-auth.md): **coerente**.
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
| Store delle schede | [tabs.js](../../../../../frontend/src/stores/tabs.js) | `openTab` cerca la scheda per `path` e la riattiva. Lo stesso fanno `serveFarePosto`, `segnalaModifiche`, `updateLabel`, `setContextAware`, `findByPath`, e la persistenza in sessionStorage (`restoreTabs` scarta i doppioni per percorso) |
| Cache delle viste | [AppLayout.vue:183](../../../../../frontend/src/core/components/AppLayout.vue#L183) | `<KeepAlive :max="10">` con `:key="$route.path"`: un percorso, un'istanza della vista |
| Stato della lista | gli store di pagina, per esempio [preventivi.js:24](../../../../../frontend/src/vendite/preventivi/stores/preventivi.js#L24) | `defineStore('vendite-preventivi', …)` è un singleton: filtri, righe e pagina sono uno per tutta l'applicazione |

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

* **`storePerIstanza`** ([catalogo BB](../../frontend/catalogo-building-block-frontend.md), riga
  dell'indice L238; ok Tid 2026-09-27) risolve lo stesso difetto un livello più sotto: due drawer
  dello stesso tipo vivi insieme si scrivevano a vicenda nella lista. Crea uno store con un id
  proprio per ogni istanza del componente, e lo distrugge con lo scope del componente. Lo usano le
  sottoliste dei drawer (righe, revisioni, note…).
  ⚠️ **Il suo ciclo di vita è quello del componente, e qui non basta**. Per la scheda serve il
  ciclo di vita della **scheda**, per due motivi:
  1. il `KeepAlive` ha `max=10` e può scartare un'istanza e rimontarla: con lo store legato al
     componente, la scheda perderebbe i suoi filtri;
  2. il pannello dello split rende **una nuova istanza** della vista pinnata, fuori dal
     `KeepAlive` ([split-view](../../work-in-progress/frontend/split-view-tab-affiancate.md) §KeepAlive). Con lo store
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
  ([useDrawerFormPreserve.js:286](../../../../../frontend/src/core/composables/useDrawerFormPreserve.js#L286)):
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
  ([SplitReadonlyPanel.vue](../../../../../frontend/src/core/components/SplitReadonlyPanel.vue)).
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
(`chiudiDrawerAlCambioPagina` in [router/index.js](../../../../../frontend/src/router/index.js),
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
  rotta ([useTabDaQuery.js](../../../../../frontend/src/core/composables/useTabDaQuery.js),
  [MovimentiView.vue:51](../../../../../frontend/src/magazzino/views/MovimentiView.vue#L51)). Con
  due schede sullo stesso percorso la risposta è sì per entrambe: il link lo consumerebbero
  tutte e due. La protezione diventa «è la mia rotta **e** sono la scheda attiva».
* **La ricerca universale** scrive un termine unico per tutta l'applicazione
  (`ctx.searchTerm`), e ogni lista lo segue
  ([useSearchTable.js](../../../../../frontend/src/core/composables/useSearchTable.js)). Cercare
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
| D4 | Cambiare scheda lascia i drawer aperti (nascosti) invece di chiuderli? | **Sì**, distinguendo «cambio scheda» da «navigazione verso un'altra pagina», che continua a chiuderli. Rivede la decisione del 2026-08-19 (§5.4). Giro 4. Con «no», cambiare scheda chiude i drawer sempre, anche fra due schede della stessa pagina (giro 1). ➕ **Aggiunta di Tid, 2026-12-08** (collaudo del giro 4): la navigazione che lascia una scheda con modifiche non salvate prima chiede la solita conferma; «Annulla» la ferma (§15.7) |
| D5 | Come si distingue l'etichetta della seconda scheda? | «Preventivi (2)», col riassunto dei filtri nel tooltip. Resta la rinomina manuale che esiste già (`updateLabel`). Il numero si calcola a video (l'etichetta salvata è una chiave di traduzione) e **non cambia** quando si chiude un'altra scheda: «Preventivi (2)» resta tale anche se resta sola |
| D6 | Un link diretto (per esempio «apri la coda filtrata su questo DDT») verso una pagina aperta due volte: dove atterra? | Nella scheda attiva, se è di quella pagina; altrimenti nell'ultima usata di quella pagina. Nessuna dialog: chi segue un link vuole arrivare, non scegliere. ⚠️ Il link sovrascrive i filtri della scheda in cui atterra, cioè il lavoro che la seconda scheda serve a proteggere. L'alternativa è che il link apra una scheda nuova quando la pagina ammette più schede |
| D7 | La ricerca universale vale per tutte le schede o solo per quella attiva? (§5.5) | **Solo per la scheda attiva** quando la pagina ammette più schede: altrimenti cercare un cliente sposta anche l'altra scheda. Rivede il comportamento di oggi, dove il termine è unico per tutta l'applicazione |
| D8 | Lo store della scheda vale per **tutte** le pagine, o solo per quelle che ammettono più schede? | **Tutte.** Un solo ciclo di vita: chiudere una scheda ne butta lo stato, ovunque. Il flag di D2 decide solo se si può aprire la seconda. Con «solo quelle col flag», chiudere e riaprire conserva i filtri su alcune pagine e li perde su altre. In entrambi i casi cambia il comportamento di oggi (i filtri sopravvivono alla chiusura) |
| D9 | Dopo un ricaricamento della pagina (F5) le schede tornano coi filtri iniziali: va bene? | Sì, come oggi: i filtri non sono salvati nemmeno adesso. Salvarli per scheda è uno sviluppo a parte |
| D10 | «Apri nuova scheda» senza posto libero: due dialog di seguito (scelta, poi cosa chiudere)? | Sì: sono due domande diverse, e la seconda compare solo al limite. L'alternativa è spegnere «Apri nuova scheda» al limite, con la spiegazione |

✅ **D16 — presa da Tid il 2026-12-07, come da proposta** (apertura del giro 4, §15.3): col
drawer aperto si cambia scheda; il velo del drawer lascia scoperte topbar e barra delle schede,
e i tasti delle schede agiscono anche col drawer aperto (non con un dialog).

✅ **Prese da Tid il 2026-12-07 all'apertura del giro 3, come da proposta** (domande poste in
chat dopo la lettura del codice):

| # | Domanda | Decisione |
| --- | --- | --- |
| D12 | Il riassunto dei filtri della scheda (due dialog e tooltip, §5.2, D5): generico o dichiarato pagina per pagina? | **Generico**: il testo cercato e il numero dei filtri attivi («“rossi” · 2 filtri»), contato con `segnoFiltri` sullo store di casa della scheda, lo stesso numero del segno dei filtri. Vale per ogni pagina senza codice suo. L'alternativa (etichette dei filtri dichiarate dalla pagina, «Cliente: Rossi · Stato: Bozza») chiedeva una dichiarazione per pagina e le etichette dei lookup |
| D13 | Che cos'è un «link diretto» per D6, visto che il guard non distingue un link dall'«indietro» del browser o da un widget? | **Una navigazione con query** (`?search=`, `?open=`, `ddt_id`…): è quella che sostituirebbe i filtri, cioè il motivo di D6, e apre una scheda nuova. Senza query (indietro, widget) atterra sulla scheda della pagina già aperta, come oggi. L'alternativa (ogni navigazione senza intenzione) apriva una scheda in più a ogni «indietro» |
| D14 | D7 vale per tutte le liste o solo per le pagine col flag? | **Tutte le liste**: una regola sola. Le liste in secondo piano non copiano più il termine della ricerca universale: lo riceve, con `?search=`, solo quella in cui si atterra. ⚠️ Effetto accettato: togliere il contesto in topbar non svuota più la ricerca delle liste aperte |
| D15 | La protezione dei link diretti («sono la scheda attiva», §5.5) e le sei viste che copiano a mano `useIngressoDaQuery` (Movimenti, Resi, Pratiche, Giornale, Error log, `FattureSearchTable`, §11.3) | **La protezione ora**, nel composable, anche se Preventivi non lo usa: è un punto solo. **Le sei copie al giro 5**, area per area, quando quelle pagine ricevono il flag: leggono la query solo in `onActivated`, che con due schede è già giusto |

## 8. Documenti da aggiornare a lavoro fatto

* [frontend-standards.md](../../frontend/frontend-standards.md) §Content Tabs: identità della
  scheda, pagine con più schede, la dialog, Ctrl+clic.
* [Catalogo BB frontend](../../frontend/catalogo-building-block-frontend.md): voci `useTabsStore`,
  `ContentTabs`, `storePerIstanza` e la voce nuova del giro 2. Poi
  `python3 scripts/gen_indice_bb.py`.
* [split-view-tab-affiancate.md](../../work-in-progress/frontend/split-view-tab-affiancate.md) §KeepAlive: il pannello
  dello split legge lo store della scheda pinnata. ✅ Fatto il 2026-12-08, con la cache per
  scheda e i drawer del pannello.

✅ Il 2026-12-08, a giri 1-4 collaudati: frontend-standards §Content Tabs porta anche il
criterio per le rotte nuove (nascono senza `meta.piuSchede`, §11.5), e i commenti dei
registranti della chiusura dei drawer (`useDrawerState`, `useDocumentoDrawer`,
`useAzioniEstese`, `bersaglioGesto`, `FiltriLista`, `CodeLavoroDrawer`, `SituazioneMerceBar`,
`ImpostazioniView`, `LottiListView`) dicono «navigazione verso un'altra pagina» e che il cambio
di scheda nasconde.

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
| Store di dominio importati da fuori dell'albero di una pagina (`core/`, `stores/`, `router/`, `App.vue`) | **Uno**: `useRicercaSoggettiStore`, della ricerca universale ([SearchDrawer.vue](../../../../../frontend/src/core/components/SearchDrawer.vue), in topbar). Non ha una scheda: resta singleton, non si converte. Nessun widget della home e nessun contatore legge uno store di pagina |
| Store di dominio chiamati fuori da un setup | **Nessuno trovato**. Nessuno store di dominio ne importa un altro. L'unico file `.js` che ne chiama uno è il composable [usePrendiInCarico.js](../../../../../frontend/src/pratiche/composables/usePrendiInCarico.js), nel corpo (quindi nel setup di chi lo usa). ⚠️ La ricerca guarda l'indentazione delle chiamate nei `.vue`: è un indizio, non una prova. La prova è l'errore del §5.3, che scatta al primo uso |
| Store che tengono stato oltre la lista | 63 degli 86 sono costruiti su `useListaStoreCore`, `createCrudStore` o `createListaStore`; gli altri 23 sono scritti a mano (code dei pagamenti, dashboard, admin delle liste, lotti di fatturazione). Gli store dei documenti (preventivi, offerte, ordini, DDT, resi, contratti) aggiungono alla lista solo **azioni**, senza stato proprio: verificato su `preventivi.js`, gli altri si verificano alla conversione |

⚠️ **Una pagina non è l'unica a usare il suo store.** I drawer autonomi portano lo store di
una pagina dentro le altre:

| Store | Raggiunto anche da |
| --- | --- |
| `useSoggettiStore` | 16 viste (il drawer del soggetto si apre da clienti, fornitori, documenti di vendita, pratiche…) |
| `usePraticheStore` | 12 viste (drawer della pratica dai documenti di vendita) |
| `useDocumentiPerSorgenteStore` | 9 viste. Non è uno store di lista: tiene la sorgente corrente (`setSorgente`) |
| `useResiStore` | DDT ([DdtResoDialog.vue](../../../../../frontend/src/vendite/ddt/components/DdtResoDialog.vue)) |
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
| [tabs.js](../../../../../frontend/src/stores/tabs.js) | `openTab`, `serveFarePosto`, `segnalaModifiche` (e la mappa `sorgentiSporche`, con chiave il percorso), `updateLabel`, `setContextAware`, `findByPath`; in persistenza `activeTabPath`, `splitPinnedPath` e lo scarto dei doppioni in `restoreTabs` |
| [AppLayout.vue:184](../../../../../frontend/src/core/components/AppLayout.vue#L184) | chiave del `KeepAlive` = `$route.path` |
| [SplitReadonlyPanel.vue:70](../../../../../frontend/src/core/components/SplitReadonlyPanel.vue#L70) | chiave della vista pinnata = `pinnedTab.path`; il componente si risolve dal percorso (questo resta) |
| [useDrawerFormPreserve.js:286](../../../../../frontend/src/core/composables/useDrawerFormPreserve.js#L286) | `segnalaAllaTab` legge `useRoute().path` al montaggio: unico chiamante di `segnalaModifiche` |
| [router/index.js](../../../../../frontend/src/router/index.js) | il guard chiama `serveFarePosto(to.path)` e `openTab`; `chiudiDrawerAlCambioPagina` confronta `to.path` e `from.path` |
| [ContentTabs.vue](../../../../../frontend/src/core/components/ContentTabs.vue), `SplitReadonlyPanel`, `useConfirmCloseTab` | attivano per `id` e poi navigano con `router.push(tab.path)`: fra due schede dello stesso percorso la navigazione è duplicata e non succede nulla (§5.1) |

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

### 11.5 Le pagine col flag (D2, 2026-12-07)

Il criterio è quello di D2, letto sul **modello** della pagina e non sull'uso che se ne fa
oggi. Una pagina ammette più schede quando presenta un **elenco di fatti o di soggetti del
dominio** su cui una persona lavora filtrandolo: documenti, anagrafiche, code, registri.
Non ne ammette quando **definisce come lavora il sistema** (configurazione, amministrazione
del software) o quando **non è un elenco filtrabile** (home, launcher, pagine d'errore,
segnaposto, portale e shop, pagine dell'account).

Il flag si chiama `meta.piuSchede: true` e sta sulla **rotta**, non sulla vista: due rotte
che condividono una vista (le due code degli incassi, inventari e rettifiche) sono due pagine,
ognuna col suo flag e, per D8, coi suoi «ultimi filtri». La chiave dei ricordi di D8 è quindi
il **nome della rotta**: è una voce della spec del giro 2.

**Col flag** (37 rotte):

| Area | Rotte | Natura |
| --- | --- | --- |
| Anagrafiche | `anagrafiche-soggetti`, `-clienti`, `-fornitori`, `-vettori` | anagrafiche |
| Anagrafiche | `anagrafiche-titoli-iva-sfondati` | coda di presidio |
| Catalogo | `catalogo-articoli` | anagrafica |
| Vendite | `vendite-preventivi`, `-offerte`, `-ordini`, `-ddt`, `-resi`, `-fatture`, `-contratti` | documenti |
| Vendite | `vendite-listini`, `vendite-promo-articoli` | anagrafiche commerciali |
| Vendite | `vendite-approvazioni-prezzo`, `vendite-tool-fatturazione` | code |
| Vendite | `vendite-lotti` | registro dei giri di fatturazione |
| Pagamenti | `pagamenti-distinte` | documenti |
| Pagamenti | `pagamenti-coda-abbinare`, `-coda-sospese`, `-rate-fuori-capienza`, `-eccedenze` | code |
| Pagamenti | `pagamenti-psp` | anagrafica (specializzazione del soggetto, come i vettori) |
| Magazzino | `magazzino-magazzini` | anagrafica |
| Magazzino | `magazzino-inventari`, `magazzino-rettifiche` | documenti |
| Magazzino | `magazzino-disponibilita`, `magazzino-movimenti` | registro interrogabile |
| Pratiche | `pratiche-gestione` | elenco delle pratiche |
| Strumenti | `strumenti-code-lavoro` | code |
| Strumenti | `strumenti-giornale`, `strumenti-email` | registri |
| Strumenti | `strumenti-diagnostica-processi-automatici`, `-audit-log`, `-error-log`, `-email-log` | registri (vedi D11) |

**Senza flag**:

| Rotte | Perché |
| --- | --- |
| tutte le `amm-software-*` (accessi, profili reparto, emittenti fiscali, famiglie documento, matrici, categorie clienti, definizioni workflow e il loro editor, email account e template, personalizzazioni tecniche) | amministrazione del software |
| `config-tabelle`, `-impostazioni`, `-documenti`, `-personalizzazioni-liste` | configurazione |
| `catalogo-unita-misura`, `anagrafiche-indirizzi` (tabelle geografiche), `pagamenti-canali-incasso` | configurazione dell'impianto: definiscono i valori con cui si lavora, non il lavoro |
| `vendite-situazione-aperta`, `vendite-dashboard-competenza`, `vendite-dashboard-backlog` | cruscotti, non elenchi (vedi D11) |
| `pratiche-home` | launcher: rimanda alla dashboard, che ha il flag |
| `home`, `forbidden`, `not-found`, segnaposto dei domini senza pagine, `portale-*`, `shop-*`, `sicurezza`, `change-password` e le rotte pubbliche | non sono elenchi, o stanno fuori dalle content tab |
| le rotte di solo `redirect` (`amm-software-operatori`, `-permessi`, `catalogo-conversioni-uom`, `-uom-tipi`) | non montano una vista: il flag lo porta la rotta d'arrivo |

⚠️ Una rotta nuova nasce **senza** flag: chi la aggiunge decide col criterio qui sopra. Va
scritto in frontend-standards §Content Tabs (§8).

✅ **D11 — presa da Tid il 2026-12-07, come da proposta**: diagnostica col flag, cruscotti
senza. Due gruppi che il criterio di D2 non decideva da solo:

| # | Domanda | Proposta |
| --- | --- | --- |
| D11a | I registri della diagnostica (processi automatici, audit log, error log, log email dell'amministratore) stanno sotto Strumenti ma sono pagine da amministratore. Col flag? | **Sì.** L'esclusione di D2 nasce dal rischio di due copie dello stesso editor; qui non c'è editor, solo consultazione, e confrontare due filtri dello stesso registro è il caso d'uso della seconda scheda |
| D11b | I tre cruscotti delle vendite (situazione aperta, competenza, backlog). Col flag? | **No.** Non sono elenchi su cui si lavora ma fotografie con un telaio anno/mesi. Se servirà confrontare due mesi, è uno sviluppo del cruscotto, non una seconda scheda |

## 12. Giro 1 — identità della scheda (2026-12-07)

### 12.1 Cosa è cambiato

| Dove | Che cosa |
| --- | --- |
| [tabs.js](../../../../../frontend/src/stores/tabs.js) | `segnalaModifiche`, `updateLabel`, `setContextAware` prendono l'id. `schedaDellaRotta(path)` è la scheda di un percorso: l'attiva se è su quel percorso, se no la prima in fila. `schedeDelPercorso(path)` le elenca (sostituisce `findByPath`, che non aveva chiamanti). `rottaApreScheda(rotta)`, regola unica per guard e layout. Segnale `cambioScheda` a ogni cambio dell'attiva. Persistenza per posizione (`activeIndex`, `pinnedIndex`), doppioni conservati; anche l'attivazione si salva |
| [scheda.js](../../../../../frontend/src/core/scheda.js) (nuovo) | Il contenitore per scheda: fornisce l'id ai figli (`useSchedaId`), un componente per scheda di nome `scheda:<id>` |
| [AppLayout.vue](../../../../../frontend/src/core/components/AppLayout.vue) | Chiave del `KeepAlive` = id della scheda della rotta, `include` = le schede aperte (la potatura), `max` = `TABS.MAX_OPEN` (⚠️ tolto dalla verifica, §12.4) |
| [SplitReadonlyPanel.vue](../../../../../frontend/src/core/components/SplitReadonlyPanel.vue) | La vista pinnata nel contenitore della sua scheda |
| [useDrawerFormPreserve.js](../../../../../frontend/src/core/composables/useDrawerFormPreserve.js) | Le modifiche si segnalano alla scheda del contenitore |
| [router/index.js](../../../../../frontend/src/router/index.js) | Il guard usa `rottaApreScheda`; i drawer si chiudono anche a `cambioScheda` |

Presìdi: `tabs.spec.js` (due schede dello stesso percorso, salvataggio e ripristino con
doppioni), `scheda.spec.js` (id fino al drawer teleportato, due istanze per due schede,
istanza smontata alla chiusura). Suite frontend intera verde (1519 test), lint e build verdi.

### 12.2 Cosa ha trovato il giro

* ⚠️ **Difetto di oggi, corretto: dopo un ricaricamento (F5) restava solo la scheda a
  video.** Il ripristino lo faceva `AppLayout` al montaggio, cioè dopo la prima navigazione;
  l'`openTab` del guard aveva già salvato una fila con la sola scheda della rotta, e il
  ripristino leggeva quella. Dedotto dal codice (ordine di avvio in `main.js`: `app.use(router)`
  avvia la navigazione, `AppLayout` si monta quando è risolta), non visto in-app. Ora lo store
  si ripristina alla nascita, prima del guard, e il guard trova la sua scheda fra le
  ripristinate. È l'unico cambio visibile del giro: le schede tornano tutte dopo F5.
* Un drawer nato **fuori da una scheda** (l'ospite del bersaglio in `App.vue`, i drawer della
  topbar) segnalava le modifiche alla scheda della rotta a video. Resta così, come ripiego di
  `useSchedaId`: chiudere quella scheda lo chiuderebbe.
* Una rotta che apre schede ma non ne ha (scheda appena chiusa, navigazione verso la prossima
  ancora in corso) non rende niente, per un istante: renderla fuori dalla sua scheda ne
  monterebbe una copia nuova, con le sue chiamate.

### 12.3 Collaudo in-app (✅ superato da Tid il 2026-12-07)

Con una scheda per pagina non deve cambiare niente a video, a parte F5. Da guardare:

1. Apri tre schede, ricarica la pagina (F5): tornano tutte e tre, nell'ordine, sulla stessa
   scheda attiva. Con lo split aperto, torna anche lo split.
2. Passa fra le schede: ogni lista conserva filtri, pagina e scorrimento (KeepAlive).
3. Chiudi una scheda e riaprila dal menu: riparte come una pagina appena aperta (prima
   ritrovava l'istanza in cache, ora la chiusura la smonta). I filtri sono quelli dello store
   di pagina, che oggi sopravvive alla chiusura: la lista li mostra ancora (cambierà con D8).
4. Apri un drawer, modifica un campo senza salvare: pallino sulla scheda giusta; la X della
   scheda chiede conferma. Cambia scheda: il drawer si chiude, come oggi.
5. Split: affianca una scheda, scambia i pannelli, chiudi lo split.

### 12.4 Verifica del giro 1 (`/verifica`, 2026-12-07)

Due difetti di `AppLayout`, corretti:

* ⚠️ **Il `max` del KeepAlive scartava la vista di una scheda aperta.** Con dieci schede
  (`TABS.MAX_OPEN`) e una visita alla home, la cache aveva undici voci e KeepAlive buttava la
  scheda usata meno di recente: la sua vista smontata, e con lei un drawer con modifiche non
  salvate, senza conferma (lo smontaggio abbassa anche il pallino). Il difetto c'era già col
  `max: 10` per percorso. Ora il KeepAlive non ha `max`: la cache è limitata dalle schede aperte
  (le pota `include`) più le pagine senza scheda, che hanno la chiave del **nome** della rotta e
  non del percorso (`not-found` risponde a qualunque indirizzo, e con la chiave per percorso la
  cache cresceva a ogni indirizzo sbagliato). Nessuno spec: lo spec di `scheda.js` riproduce il
  KeepAlive, non monta `AppLayout`. Da guardare nel collaudo (§12.3, punto 6).
* ⚠️ **Lasciando la seconda di due schede della stessa pagina, per un istante si attivava la
  prima.** Il clic su un'altra scheda cambia subito l'attiva, la rotta arriva dopo: in mezzo
  `schedaDellaRotta(percorso)` dava la prima in fila, e la sua vista passava davanti (coi suoi
  `onActivated`). Ora `schedaDellaRotta(path, preferitaId)` tiene la scheda già a video se è su
  quel percorso, e `AppLayout` la passa (`computed` col valore precedente). Spec in `tabs.spec.js`,
  provato rosso togliendo la preferita.

Collaudo, in aggiunta al §12.3 (✅ superato da Tid il 2026-12-07, nella forma corretta del punto 6):

6. Apri dieci schede; nella prima, una lista lunga, scorri in basso; passa per le altre
   (la prima diventa la meno recente), vai alla home e torna sulla prima: la lista è ancora
   scorsa dov'era (la vista non è stata scartata).
   ⚠️ Corretto il 2026-12-07 dopo il collaudo di Tid: la prima stesura chiedeva di ritrovare
   un drawer aperto, ma andare alla home è un cambio di pagina e chiude tutti i drawer (regola
   del 2026-08-19, che resta). I filtri non sono il segno giusto: stanno nello store e
   sopravvivevano anche allo scarto.

Resta per il giro 3 (non è del giro 1): con due schede della stessa pagina, il «Indietro» del
browser verso quel percorso torna sulla **prima** in fila, non su quella da cui si veniva.

## 13. Giro 2 — lo store della scheda (2026-12-07)

### 13.1 La forma approvata da Tid

Proposta in chat e approvata da Tid il 2026-12-07, con le due scelte su cui aveva un parere
esplicito: lo store unico per chi è fuori dalle schede, e «di casa» dichiarato dalla vista.

* **Un building block nuovo**, `storeDellaScheda` ([storeDellaScheda.js](../../../../../frontend/src/core/stores/storeDellaScheda.js)),
  accanto a `storePerIstanza` e con la stessa forma: il file dello store dichiara come si
  costruisce lo store dato un id. Cambia la durata: la scheda, non il componente. La
  distruzione dello store (`$dispose` più lo stato tolto da Pinia) era in `storePerIstanza`:
  è diventata la funzione comune `distruggiStore` (regola del 2).
* **Quale store riceve chi chiama**: dentro una scheda `<id>@<id scheda>`, lo stesso per tutti i
  componenti della scheda, drawer compresi, e nello split quello della scheda pinnata. Senza
  scheda (drawer del bersaglio in `App.vue`, topbar, spec che montano un componente) lo store
  unico `<id>`, come oggi: quei componenti non sono di una scheda, e dargli quella a video li
  farebbe scrivere nella sua lista. Fuori da un setup: errore. Gli spec che chiamano lo store
  direttamente passano da `nellaScheda(id, fn)`.
* **Muore con la scheda**: il building block segue le schede aperte, quindi coglie ogni modo
  di chiuderle, e distrugge lo store dopo lo smontaggio della vista.
* **Ultimi filtri (D8)**: li salva solo lo store di casa, sotto il nome della rotta (D11);
  «di casa» lo dichiara la vista, `useXxxStore({ diCasa: true })`. Si ricordano i `filters`
  della lista dalla prima pagina; uno store senza `filters` dichiara cosa ricordare
  (`ricorda: { leggi, scrivi }`) o non ricorda niente. Solo in memoria, cancellati al logout.
* **La scheda porta il nome della rotta** (`tab.rotta`, dal guard): la chiave dei ricordi. Si
  salva con la fila delle schede.

### 13.2 Cosa è cambiato

| File | Che cosa |
| --- | --- |
| `core/stores/storeDellaScheda.js` (nuovo) e `.spec.js` | Il building block e lo spec: due schede due store; stessa scheda lo stesso, anche al drawer teleportato e al rimontaggio; senza scheda lo store unico; errore fuori da un setup; store distrutto alla chiusura e **dopo** lo smontaggio della vista; chiusa e aperta un'altra nello stesso giro; le altre schede intatte; ultimi filtri ricordati, ripresi solo con la pagina non aperta, solo dallo store di casa, per rotta; logout |
| `core/stores/storePerIstanza.js` | Esporta `distruggiStore` |
| `stores/tabs.js`, `router/index.js` | `openTab({ rotta })`; la scheda la salva e la ripristina; una scheda ripristinata senza nome lo riceve dal guard. Test in `tabs.spec.js` |

Le due voci delicate dello spec sono provate rosse togliendo ciò che fissano: la distruzione
immediata alla chiusura (la vista smontata leggerebbe uno store distrutto) e il controllo
«pagina aperta in un'altra scheda».

Nessuna pagina è convertita: a video non cambia niente. La conversione di Preventivi, con
`preventivi.spec.js` che passa da `nellaScheda`, è del giro 3.

### 13.3 Cosa ha trovato il giro

* ⚠️ **Lo store si distrugge solo dopo la potatura del `KeepAlive`.** La potatura è un effetto
  `post` di Vue: distrutto nello stesso istante della chiusura, la vista ancora montata
  leggerebbe per un giro di render uno store senza effetti. Il building block salva i ricordi
  subito (al logout devono finire prima che si cancellino) e distrugge a render finito.
* Una scheda ripristinata da una sessione salvata prima di questo giro non ha il nome della
  rotta finché il guard non ci naviga. Lo store nasce al montaggio della vista, che segue la
  navigazione, quindi il caso resta solo per la scheda affiancata nello split, resa senza
  navigazione: chiusa così, non salva i suoi filtri. Riguarda una sola sessione aperta a
  cavallo dell'aggiornamento.

## 14. Giro 3 — il pilota Preventivi (2026-12-07)

### 14.1 Le decisioni dell'apertura

Prima di scrivere, quattro domande a Tid, prese come da proposta: D12 (riassunto dei filtri
generico), D13 (link diretto = navigazione con query), D14 (D7 per tutte le liste), D15
(protezione dei link nel composable ora, le sei copie al giro 5). Stanno nel §7.

### 14.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| Rotta `vendite-preventivi` | `meta.piuSchede: true` (D2) |
| Store Preventivi | `storeDellaScheda`: uno per scheda; la vista lo chiama `{ diCasa: true }` (D8). `preventivi.spec.js` passa da `nellaScheda` |
| `stores/tabs.js` | `INTENZIONE` (`MENU`, `NUOVA`), `dichiaraIntenzione`/`prendiIntenzione`; `chiediSceltaScheda` (`richiestaScelta`); `chiediSchedeDaChiudere({ pagina })` risponde anche `{ vai }`; `openTab({ nuova })`; `serveFarePosto(path, { nuova })`; `tab.numero`, il primo libero fra le schede del percorso, salvato con la fila (D5); `closeAll` risponde «annulla» alle domande in attesa |
| `router/aperturaScheda.js` (nuovo) | La parte del guard che apre la scheda, in un modulo suo con lo spec: D3, D6/D13, D10. Il guard la chiama ed è sempre l'unico che apre le schede |
| `core/navigaDalMenu.js` (nuovo) | Il menu dichiara l'intenzione e naviga con `force: true` (§5.2). Lo usano `SidebarDomain` (voci, gruppo a comparsa) e `useNavigationFavorites` (preferiti di sidebar, home, topbar). `SidebarItem` e `FavoriteItem` passano anche il tasto centrale |
| `SceltaSchedaDialog` (nuovo) | La dialog di scelta (§5.2), montata da `ContentTabs` |
| `ChiudiSchedeDialog` | Con la pagina già aperta: riassunto e «vai a questa scheda» sulle sue righe (D10) |
| `SchedaDescritta` (nuovo) | Una scheda in un elenco: icona, nome col numero, riassunto, «modifiche non salvate». Lo usano le due dialog (regola del 2) |
| `useRiassuntoScheda` (nuovo), `storeDiCasa` | Il riassunto dei filtri (D12), anche nel tooltip della linguetta quando la pagina è aperta più volte |
| `resolveTabDisplayLabel` | «Preventivi (2)» (D5) |
| `useSonoSchedaAttiva` (in `core/scheda.js`) | La scheda di chi chiama è quella attiva? La leggono `useIngressoDaQuery` (D15) e `useSearchTable` |
| `useSearchTable` | D7/D14: niente più `watch` su `ctx.searchTerm`; `?search=` lo consuma la lista della scheda attiva sulla sua pagina (`watch` sulla query e `onActivated`) |
| Traduzioni | `tabs.scelta_scheda.*`, `tabs.riassunto.*`, `tabs.chiudi_schede.vai` (it, en) |

Spec nuovi o estesi: `aperturaScheda.spec.js` (15 test, due regole provate rosse togliendole),
`SceltaSchedaDialog.spec.js`, `ChiudiSchedeDialog.spec.js`, `useRiassuntoScheda.spec.js`,
`useSearchTable.ricercaUniversale.spec.js` (provato rosso), `useIngressoDaQuery.spec.js`
(provato rosso), `SidebarDomain.spec.js`, `navigation.spec.js`, `tabs.spec.js`,
`storeDellaScheda.spec.js`, `preventivi.spec.js`. Suite completa verde (247 file, 1573 test),
eslint, oxlint, controllo delle chiavi i18n e build verdi.

### 14.3 Cosa ha trovato il giro

* ⚠️ **Il primo spec della protezione dei link non mordeva.** Senza la protezione il link lo
  riceveva comunque una vista sola: la prima che reagisce ripulisce la query prima che l'altra
  la veda. Il difetto quindi non è «due volte» ma **la scheda sbagliata** (la prima montata,
  non quella a video). Lo spec ora controlla quale scheda lo riceve.
* **La regola del limite è una sola.** Il link con la query al limite di schede passa dalla
  stessa `ChiudiSchedeDialog` del menu, con «vai a questa scheda» (D10 vale anche per D6).
* Il guard era una funzione del router senza spec: la parte delle schede è in
  `router/aperturaScheda.js` e ha il suo.

* ⛔ **La casella di ricerca nasceva vuota con una ricerca nello store** (trovato rileggendo il
  collaudo, 2026-12-07; difetto nato col giro 1). `useSearchTable` riempiva la casella solo dal
  link o dal contesto. Dal giro 1 una pagina chiusa e riaperta ha una vista nuova (la chiusa
  esce dalla cache), e lo store unico di una pagina non convertita conserva la ricerca; dal giro
  3 lo stesso succede con gli ultimi filtri di Preventivi (D8). La lista era filtrata per
  «rossi» con la casella vuota, e al primo cambio di un altro filtro (`applyFilters`) la ricerca
  spariva. Ora la casella parte dalla ricerca dello store; test 5 di
  `useSearchTable.ricercaUniversale.spec.js`, provato rosso.

### 14.4 Collaudo in-app (✅ superato da Tid il 2026-12-07, tutti gli 11 punti)

Il link diretto con parametri verso Preventivi (D6) non si prova a mano: nessun punto
dell'applicazione oggi apre Preventivi con una query. Lo coprono gli spec di
`aperturaScheda.spec.js`.

1. Da Preventivi, clic su «Preventivi» nel menu: compare la dialog con la scheda aperta e il
   suo riassunto. «Apri nuova scheda»: si apre «Preventivi (2)» coi filtri iniziali.
2. Filtri diversi nelle due schede (un cliente per scheda, una ricerca): passando dall'una
   all'altra ognuna conserva i suoi. Il tooltip della linguetta mostra il riassunto.
3. Da un'altra pagina, clic su «Preventivi»: la dialog; una riga porta su quella scheda,
   «Annulla» lascia dove si era.
4. Ctrl+clic (e clic centrale) su «Preventivi», nel menu e nei preferiti: una scheda nuova,
   senza dialog.
5. Salvataggio da un drawer nella prima scheda: la seconda conserva i suoi filtri (si
   ricarica, `useTabFreshness`).
6. Drawer aperto in una scheda Preventivi e passaggio all'altra: il drawer si chiude (fino al
   giro 4), nessun drawer davanti.
7. Una sola scheda Preventivi, con una ricerca e un filtro: chiusa e riaperta dal menu, riparte
   da quei filtri, **ricerca visibile nella casella**. Cambiando un altro filtro la ricerca resta.
8. Con una scheda Preventivi aperta, «Apri nuova scheda» parte dai filtri iniziali (senza
   contesto attivo in topbar: il contesto dà la sua ricerca alle liste che nascono).
9. Al limite di schede, clic su «Preventivi» con Preventivi aperta: solo la dialog di
   chiusura, con «vai a questa scheda» sulle righe Preventivi.
10. Ricerca universale con due liste aperte: si muove solo quella in cui si atterra.
11. F5 con due schede Preventivi: tornano tutte e due, «(2)» compreso, coi filtri iniziali (D9).

### 14.5 Verifica dei giri 2 e 3 (`/verifica`, 2026-12-07)

Due difetti, corretti, ciascuno con lo spec provato rosso togliendo la correzione:

* ⚠️ **Ogni clic sulla voce della pagina a video aggiungeva una voce alla cronologia**, su
  tutte le pagine e non solo su quelle col flag. `navigaDalMenu` naviga con `force: true` (§5.2),
  e una navigazione forzata verso la stessa posizione vue-router la scrive comunque come `push`:
  l'«Indietro» del browser restava sulla stessa pagina. Ora verso la posizione a video si naviga
  con `replace`; il guard gira lo stesso. Spec nuovo `navigaDalMenu.spec.js`.
* ⚠️ **Il clic centrale su un gruppo della sidebar lo apriva o chiudeva**, mentre il commento di
  `SidebarDomain.handleMenuClick` (e il §14.2: «`SidebarItem` passa anche il tasto centrale»)
  dicono che apre solo le pagine. Test 6 di `SidebarDomain.spec.js`.

Allineati alla chiave per scheda i commenti che descrivevano ancora il `KeepAlive` con
`:key="$route.path"` (`useSearchTable`, `useTabDaQuery`, Movimenti, Resi, Documenti interni):
il comportamento che descrivevano resta vero, la ragione no. Nel catalogo BB la voce
`storeDellaScheda` diceva insieme «Adottanti: nessuno ancora» e «Adottanti: Preventivi»: tolta
la prima.

Guide (`scripts/guide_coinvolte.py` sui file dei giri 1-3): `emittenti-fiscali` e
`architettura-multi-face-auth`, trovate per `/api/v1/core/me/` letto dal guard: **coerenti**,
come all'apertura del brief; nessuna delle due descrive le schede.


## 15. Giro 4 — apertura (2026-12-07)

Lettura del codice prima di scrivere, senza modifiche.

### 15.1 Cosa dice il codice

* **Il contenuto teleportato resta a video quando la vista si disattiva.** Vue 3.5.47
  (`moveTeleport`): il `KeepAlive` sposta la vista nel suo contenitore nascosto, ma i figli di
  un `Teleport` attivo non li sposta. Il drawer di una scheda disattivata resta sul body,
  davanti alla scheda nuova: è il motivo della chiusura globale del 2026-08-19, e oggi del
  segnale `cambioScheda`.
* **`AppDrawer` sa già quando la sua vista si disattiva.** `onDeactivated`/`onActivated` lo
  tolgono e lo rimettono nella pila di `useDrawerInCima` (ESC e clic fuori non arrivano a un
  drawer fuori dalla pila). È il punto unico in cui nascondere: lo usano tutti i drawer salvo
  `FiltriLista` (Drawer di PrimeVue diretto).
* ⛔ **Oggi non si può cambiare scheda con un drawer aperto**, salvo un caso. Il drawer è
  modale: il velo copre barra delle schede e topbar, e il clic sul velo chiude il drawer (con
  la conferma se ci sono modifiche). I tasti delle schede (Alt+PagGiù/PagSu, Alt+W) sono
  `soloPaginaLibera`: col drawer aperto non agiscono, per la decisione di Tid del 2026-11-29
  «i tasti delle schede fanno ciò che il mouse può fare». L'unico cambio di scheda possibile
  è lo **scambio dello split** (Ctrl+Maiusc+→, che non è `soloPaginaLibera`). Tutto il resto
  che si può fare dal drawer (collegamenti, «apri la coda filtrata», ricerca Ctrl+K) è una
  **navigazione**, che per D4 continua a chiudere.

Ne segue che D4 da solo, nascondere invece di chiudere, cambia il comportamento solo dello
scambio dello split. Il collaudo del giro 4 («drawer aperto, cambio scheda, ritorno») oggi
non ha un gesto per il «cambio scheda»: lo dà D16.

### 15.2 Il disegno proposto

* **Nascondere**: `AppDrawer`, alla disattivazione della sua vista, resta `visible` e nasconde
  il velo (e il drawer che ci sta dentro) con una classe; alla riattivazione lo mostra.
  Contenuto, form e modifiche restano montati, il pallino sulla scheda resta. Un punto solo per
  tutti i drawer. Il pannello dello split è fuori dal `KeepAlive` e non si disattiva mai: non
  cambia niente.
* **La navigazione chiude solo i drawer della scheda che si lascia** (e quelli fuori da ogni
  scheda: l'ospite del bersaglio, la topbar). Oggi `chiudiTuttiIDrawer` chiude tutti i
  registrati: con D4 chiuderebbe anche i drawer nascosti di altre schede, con le loro
  modifiche, senza conferma. La registrazione nella chiusura globale porta quindi la scheda
  (`useSchedaId`), e il segnale dice quale scheda chiudere.
* Il segnale `cambioScheda` smette di chiudere i drawer di `AppDrawer`. `FiltriLista` (pannello
  dei filtri, non lavoro) si decide nel giro: nasconderlo come gli altri o chiuderlo.
* ⚠️ Corretto dal §15.5: «vai a questa scheda» è dentro una navigazione dal menu, e chiude.
  Il cambio di scheda **dentro** una navigazione (menu, link) resta una navigazione: chiude i
  drawer della scheda lasciata. Il cambio di scheda **senza** navigazione nuova (clic sulla
  linguetta, Alt+PagGiù, scambio dello split, «vai a questa scheda» delle due dialog) li
  nasconde. Come distinguerli nel router si decide nel giro (intenzione dichiarata, come per il
  menu nel giro 3).

### 15.3 D16 — ✅ presa da Tid il 2026-12-07, come da proposta

| # | Domanda | Proposta |
| --- | --- | --- |
| D16 | Con un drawer aperto, come si cambia scheda? Oggi il velo copre la barra delle schede e i tasti delle schede sono spenti (§15.1): D4 non ha un gesto | **Il velo del drawer lascia scoperte topbar e barra delle schede**, e Alt+PagGiù/PagSu tornano attivi col drawer aperto (la regola del 2026-11-29 resta: i tasti fanno ciò che fa il mouse). Il drawer comincia sotto la barra delle schede. Alt+W e la X della linguetta chiudono la scheda con la conferma di `useConfirmCloseTab`, che conta già le modifiche del drawer. ⚠️ Cambia l'aspetto di tutti i drawer, ed è più esposta la topbar (menu, ricerca) col drawer aperto: menu e link sono navigazioni e chiudono il drawer della scheda (D4). Alternative: solo i tasti, col velo com'è; oppure nessun gesto nuovo, e il giro 4 si riduce allo scambio dello split |

### 15.4 Cosa è cambiato (2026-12-08)

| Pezzo | Che cosa |
| --- | --- |
| `AppDrawer` | Alla disattivazione della vista nasconde il velo (`pt.mask`, `display: none`) restando `visible`; alla riattivazione ricompare. Il velo comincia a `var(--app-drawer-inizio, 0px)` (D16) |
| `AppLayout` | Misura dove comincia `main.app-content` (`ResizeObserver`) e lo scrive in `--app-drawer-inizio`; lo toglie allo smontaggio |
| `useDrawerChiusuraGlobale` | `registraDrawerChiudibile` legge la scheda di chi registra; `chiudiTuttiIDrawer()` diventa `chiudiDrawerDellaScheda(id)`: quella scheda più i drawer fuori da ogni scheda (`null`: solo questi) |
| `router/navigazioneDrawer.js` (nuovo) e spec | `creaNavigazioneDrawer`: la scheda attiva all'inizio della navigazione (`beforeEach`, prima del guard) e alla fine (`afterEach`). Lasciata da una navigazione (o verso una rotta senza scheda) → si chiudono i suoi drawer; cambio di scheda → solo i drawer fuori da ogni scheda. Sostituisce `chiudiDrawerAlCambioPagina` e l'ascolto di `cambioScheda` in `router/index.js` |
| `useKeyboardShortcuts`, `SHORTCUTS` | `soloPaginaLibera` → `soloSenzaDialog`: i tasti delle schede agiscono col drawer aperto, non con un dialog (D16) |
| `FiltriLista` | Il suo `Drawer` di PrimeVue diretto si chiude in `onDeactivated`: non ha il nascondersi di `AppDrawer`, ed è il pannello dei filtri, non lavoro |
| Traduzioni, guida rapida | Testi di Alt+PagGiù e Alt+W (it, en); `docs/it/uso/interfaccia.md` rigenerata dal suo script |

Spec: `AppDrawer.spec.js` 19 (nascosto, non chiuso, e di nuovo a video) e 20 (il velo); `navigazioneDrawer.spec.js` (6 test); `useKeyboardShortcuts.spec.js` (tasti col drawer aperto). Ognuno provato rosso togliendo ciò che fissa: il `display: none`, il filtro per scheda della chiusura, la scheda di partenza al posto di quella d'arrivo, il vecchio «coperto anche dal drawer». Suite completa verde (249 file, 1587 test), eslint, oxlint, guardie e build verdi.

### 15.5 Cosa ha trovato il giro

* **Il gesto decide, non la scheda d'arrivo.** Il menu che finisce su una scheda già aperta
  («vai a questa scheda» delle due dialog, o una pagina senza flag già aperta) è una
  navigazione e chiude i drawer della scheda da cui si parte. Corregge il §15.2, che metteva
  «vai a questa scheda» fra i cambi di scheda: lì la scheda la attiva il guard, durante una
  navigazione partita dal menu, e il criterio del router non la distingue (né deve: il gesto è
  il menu).
* **Come il router distingue i due gesti, senza un'intenzione nuova.** Chi cambia scheda
  (linguetta, tasti, scambio dello split, chiusura dell'attiva) la attiva **prima** di
  navigare; il menu e i link lasciano che la attivi il guard. Basta confrontare la scheda
  attiva all'inizio e alla fine della navigazione.
* **La chiusura di una scheda** smonta la sua vista (potatura del giro 1): i suoi drawer si
  smontano con lei. La conferma è quella di `useConfirmCloseTab`, che conta le modifiche dei
  drawer anche nascosti.
* Guide (`scripts/guide_coinvolte.py` sui file del giro): `emittenti-fiscali` e
  `architettura-multi-face-auth`, **coerenti**. Il cambio di emittente conta le schede con
  modifiche: ora conta anche quelle coi drawer nascosti, che è il conteggio giusto.

### 15.6 Collaudo in-app (Tid, ✅ superato il 2026-12-08; il punto 4 ha trovato due difetti, §15.7)

1. Apri un drawer in una scheda, modifica un campo senza salvare: topbar e barra delle schede
   restano scoperte e cliccabili; il drawer comincia sotto la barra.
2. Clic su un'altra scheda: il drawer sparisce. Torna sulla prima: il drawer è lì, con la
   modifica e il pallino sulla scheda.
3. Lo stesso con due schede Preventivi, e con Alt+PagGiù/PagSu col drawer aperto (anche col
   fuoco in un campo del drawer).
4. Una pila (ordine → DDT collegato): cambio scheda e ritorno, tutta la pila al suo posto; ESC
   chiude solo quello in cima.
5. Col drawer aperto, una voce di menu o un preferito verso un'altra pagina: il drawer della
   scheda lasciata si chiude (tornando, non c'è più). I drawer nascosti in altre schede restano.
6. Col drawer aperto, «apri la coda filtrata» (o un collegamento che cambia pagina): come il
   punto 5.
7. Alt+W, o la X della scheda, con un drawer con modifiche: chiede conferma; confermando la
   scheda si chiude col drawer.
8. Split: drawer aperto nella scheda di sinistra, scambio dei pannelli (Ctrl+Maiusc+→) e di
   nuovo: il drawer ricompare.
9. Filtri su schermo stretto (pannello dei filtri aperto) e cambio scheda: il pannello si chiude.
10. Un dialog aperto (una conferma): Alt+PagGiù non fa niente.
11. Ctrl+Home col drawer aperto: si va alla home e il drawer si chiude.

### 15.7 Cosa ha trovato il collaudo (2026-12-08) e cosa è cambiato

Il punto 4 si è fermato: dall'ordine, aperta l'offerta, le schede non si cambiavano più, né col
mouse né con Alt+PagGiù/PagSu. Due difetti, trovati leggendo il codice.

1. **La dialog sotto il drawer contava come davanti.** L'offerta si apre dalla dialog dei
   passaggi della barra dei collegamenti, che resta aperta SOTTO il drawer dell'offerta. Il suo
   velo copriva tutto lo schermo, schede comprese, e la regola dei tasti (D16) la contava come
   aperta: tasti delle schede spenti, ESC ingoiato (l'offerta non si chiudeva con ESC).
   Lo stesso per ogni dialog che apre un drawer sopra di sé (anche quella dei legami
   dell'annullo).
   ✅ **Strada B, scelta da Tid il 2026-12-08** (la A era: scegliere un documento chiude la
   dialog). Un dialog con un drawer sopra è della scheda come i drawer:
   * conta solo il dialog **davanti** a ogni drawer (`dialogDavanti` / `dialogInCima`,
     `escapeSoloInCima.js`): lo dice lo z-index dei veli, che PrimeVue dà a dialog e drawer
     dallo stesso contatore; i veli nascosti non contano. Ne seguono tasti delle schede,
     ESC, `useScorciatoie` e le sezioni interne;
   * `AppDialog` si nasconde e ricompare con la sua scheda, e col drawer sopra ritaglia il
     velo (`clip-path`) lasciando scoperte topbar e schede. Il dialog non si sposta.
   ⚠️ Una navigazione verso un'altra pagina chiude i drawer della scheda lasciata, non la
   dialog: tornando, la dialog è lì da sola, davanti. Come prima del giro 4 era la pagina a
   tenerla.
2. **Tornando sulla scheda la pila si rovesciava.** Vue riattiva per primo il componente
   montato per ultimo: l'offerta rientrava nella pila prima dell'ordine, e in cima finiva
   l'ordine (ESC avrebbe chiuso l'ordine con l'offerta davanti). Ora la tab disattivata
   **sospende** i suoi drawer (`useDrawerInCima`: `sospendi` / `riprendi`), che restano in
   pila al loro posto.

Nello stesso giro, rilievo di Tid sull'aspetto: l'intestazione col logo è alta quanto la
topbar, e la voce di testa della barra laterale («Home», «← Home») è allineata alla barra
delle schede (`AppSidebar`).

Sempre durante il collaudo (sezione B, Ctrl+Home), due rilievi di Tid:

3. **Andare in un'altra pagina perdeva le modifiche senza chiedere.** I drawer della scheda
   lasciata si chiudevano in silenzio, modifiche comprese; succedeva dal 2026-08-19, ma
   finché il velo copriva la topbar ci si arrivava solo coi tasti.
   ✅ **Aggiunta a D4, Tid 2026-12-08**: se la scheda che si lascia ha il pallino, il guard
   chiede la solita conferma «Modifiche non salvate» (testo dell'uscita) PRIMA di aprire o
   attivare la scheda d'arrivo. «Chiudi senza salvare» va, «Annulla» ferma la navigazione e
   lascia le schede com'erano (nessuna scheda nuova vuota). Il cambio di scheda non chiede.
   Pezzi: `navigazioneDrawer.js` (`primaDiLasciare`, `lasciaLaScheda`), `core/confermaUscita.js`,
   `aperturaScheda.js` (prima le domande, poi i cambi: anche «vai a questa scheda» ora
   attiva dopo l'ultima risposta), `useConfirmCloseTab.chiediUscita`, registrata da `AppLayout`.
   Nelle pagine con più schede, dal menu: prima «quale scheda?», poi la conferma, solo se la
   scelta lascia la scheda col pallino.
4. **Il tasto Home si chiama Inizio sulle tastiere italiane**: nella guida rapida e nei
   suggerimenti ora è «Home (Inizio)» (`it.json`, guida d'uso rigenerata).

⚠️ **Corretto dalla `/verifica` del 2026-12-08**: «un drawer sopra il dialog» si decideva dal **numero** dei
drawer a video rispetto all'apertura del dialog. Nel caso descritto qui sopra (navigazione verso un'altra
pagina: i drawer si chiudono, la dialog resta) l'offerta riaperta dalla dialog riportava il numero a quello
dell'apertura, e il velo del dialog copriva di nuovo le schede con l'offerta davanti. Ora conta **quali**
drawer: uno a video che all'apertura non c'era (`drawerAttivi` di `useDrawerInCima`). `AppDialog.spec.js`
12, rosso con la regola del conteggio.

Spec: `escapeSoloInCima.spec.js` (5 test nuovi), `useDrawerInCima.spec.js` (3), `AppDialog.spec.js`
(10-12), `navigazioneDrawer.spec.js` (7-9), `aperturaScheda.spec.js` (3), `useConfirmCloseTab.spec.js`
(nuovo, 2). Provati rossi togliendo il codice che controllano.

**Collaudo da riprendere** dal punto 4 del §15.6, più:

12. Ordine → passaggi → offerta: cambio scheda col clic e con Alt+PagGiù, ritorno: offerta
    davanti, dialog sotto, ordine sotto ancora. ESC chiude l'offerta, poi la dialog, poi
    l'ordine.
13. Con la sola dialog dei passaggi aperta (senza l'offerta): le schede non si cambiano.
14. Logo e voce «Home» allineati a topbar e schede, nella home e in un'area, a barra laterale
    aperta e chiusa.
15. Drawer con una modifica non salvata (pallino), poi menu, preferito, «coda filtrata»,
    indietro del browser, Ctrl+Home: compare «Modifiche non salvate». «Annulla»: resti sul
    drawer con la modifica, e nessuna scheda nuova. «Chiudi senza salvare»: vai, e il drawer
    non c'è più.
16. Lo stesso senza modifiche: nessuna domanda. Cambio di scheda con modifiche: nessuna
    domanda, il drawer resta.
17. Preventivi con due schede, la prima col pallino: dal menu Preventivi, «vai» alla seconda →
    la conferma; «Annulla» → resti sulla prima.

✅ **Collaudo superato da Tid il 2026-12-08**: §15.6 punti 1-11 e punti 12-17 qui sopra, a
sezioni (A drawer della scheda, B navigazione, C chiusura della scheda, D casi particolari).

**Il pannello dei filtri su schermo piccolo resta modale, per scelta** (Tid, 2026-12-08, al
punto 9 del §15.6). Sale dal basso (`FiltriLista`, il `Drawer` di PrimeVue diretto) e il suo velo
copre tutto, barra delle schede compresa: a pannello aperto si sceglie il filtro e si chiude, e
basta. Non è un difetto rispetto a D16: D16 vale per i drawer di LAVORO, che tengono un lavoro
in corso da riprendere dopo il cambio di scheda; il pannello dei filtri è una scelta breve, come
una tendina. Coi tasti il cambio di scheda resta possibile (il pannello non è un dialog): il
pannello si chiude, e al ritorno è chiuso.

## 16. Giro 5 — Vendite (2026-12-08)

Tid apre il giro 5 dalle Vendite. Le rotte sono quelle del §11.5: dodici liste di lavoro, di cui
Preventivi già convertita (giro 3); i tre cruscotti restano senza flag (D11b).

### 16.1 Censimento dell'area

Sola lettura sul codice, prima di scrivere. Conti datati: dicono dove guardare.

| Domanda | Esito |
| --- | --- |
| Lo store di ogni pagina, e chi lo chiama per primo | Undici pagine, tredici store: Resi ne ha tre (lista e due code), Tool fatturazione uno per lista (oggi i fondi da decidere). In Fatture, Tool fatturazione e la coda riconsegne dei Resi lo store lo chiama **solo il componente figlio**, non la vista |
| Componenti di lista usati fuori dalla loro pagina | Nessuno: ogni `*SearchTable`, `LottiLista`, `ResiCodaTable`, `FondiFatturaDaDecidereTab` ha un solo importatore, la sua vista |
| Store presi in prestito da altre pagine (§11.1) | I drawer e i dialog dei documenti (offerta dall'ordine, reso dal DDT con `DdtResoDialog`, contratto dal cliente con `ContrattiBillingAccountDrawer`…) usano dello store **solo azioni** (`fetchDetail`, `create`, `update`, `emetti`…), nessuno stato della lista. Le azioni dei documenti avvisano le altre schede con `emitDataChanged`; listini e promo passano da `createCrudStore`, che fa lo stesso. Il prestito con uno store suo, vuoto, non cambia niente a video |
| Store chiamati fuori da un setup | Nessuno. `offertaRevisioni.js` e `contrattiCliente.js` nominano gli store di pagina solo nei commenti. In `ResiCodaTable` la chiamata è un ternario nel setup |
| Store scritti a mano (§11.1) | Approvazioni prezzo, fondi fattura, lotti, le due code dei resi: hanno tutti `filters`, quindi il ricorda di default basta |
| Spec che chiamano uno store fuori da un componente | Solo `ordini.spec.js`: passa da `nellaScheda`, come `preventivi.spec.js` |
| Chi legge la query (§11.3) | `useIngressoDaQuery` già in Contratti, Lotti, Promo articoli; **a mano** in `ResiView` (solo `onActivated`) e `FattureSearchTable` (solo `onMounted`) |

### 16.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| `router/index.js` | `meta.piuSchede: true` su lotti, tool fatturazione, offerte, ordini, fatture, DDT, resi, listini, contratti, promo articoli, approvazioni prezzo. Il commento di Preventivi diventa uno solo, in testa al blocco Vendite |
| Tredici store | `storeDellaScheda`: offerte, ordini, DDT, resi, le due code dei resi, fatture, contratti, listini e promo (su `createCrudStore`), approvazioni prezzo, fondi fattura, lotti |
| Viste | Chiamano lo store di casa con `{ diCasa: true }`. Fatture, Tool fatturazione e Resi (coda riconsegne) lo dichiarano anche se lo usa solo il figlio: lo store di casa riprende i ricordi solo se la **prima** chiamata è `{ diCasa: true }`, e la vista fa il setup prima dei figli |
| `ResiView` | Il link della situazione merce (`?tab=…&ddt_id=…` o `ordine_id`) passa a `useIngressoDaQuery` (D15). `ordine_id` prima di `ddt_id` (vince il DDT), `tab` per ultimo |
| `FattureSearchTable` + store fatture | Il collegamento da soggetti e clienti (`?id_fiscale=`, `?ba=&eti=`) passa a `useIngressoDaQuery`. Il collegamento sta nello **store** (`collegamento`, `collegamentoAttivo`) e si ricorda coi filtri (§16.3) |
| `useIngressoDaQuery` | Il gestore riceve come secondo argomento tutti i parametri arrivati (§16.3). Gli altri consumatori hanno gestori a un parametro: verificato, nessun effetto |
| `storeDellaScheda` | Esporta `RICORDA_FILTRI`, per comporlo |
| Doc | Catalogo BB (`useIngressoDaQuery`, `storeDellaScheda`), frontend-standards §Content Tabs |

Spec: `ordini.spec.js` (da `nellaScheda`), `useIngressoDaQuery.spec.js` (test 8 nuovo, provato rosso
togliendo il secondo argomento; tre asserzioni allineate), `fatture.spec.js` (nuovo, quattro test; il 2
provato rosso togliendo il ricorda col collegamento, il 4 aggiunto da `/verifica`, §16.3). `src/vendite`,
`src/core`, `src/router`, `src/stores`: 181 file, 1205 test verdi; eslint, oxlint e build verdi.

### 16.3 Cosa ha trovato il giro

* ⛔ **Fatture: il banner del collegamento non tornava con il suo filtro.** Il banner («stai vedendo
  le fatture del soggetto X») era uno stato del componente, il filtro stava nello store. Dal giro
  1 la vista di una pagina chiusa esce dalla cache mentre lo store unico restava: riaperta la
  pagina, la lista ripartiva ristretta al soggetto **col banner spento**, cioè l'elenco filtrato
  che si legge come completo, la trappola contro cui il banner è nato. Con D8 lo stesso sarebbe
  successo coi ricordi. Ora il collegamento sta nello store, lo store delle fatture ricorda filtri
  **e** collegamento (`RICORDA_CON_COLLEGAMENTO`, composto con `RICORDA_FILTRI`), e il banner si
  mostra solo finché il criterio è nei filtri (`collegamentoAttivo`): azzerati i filtri, o scelto
  un altro cliente dalla toolbar, il banner si spegne invece di descrivere una lista che non c'è
  più.
* ⚠️ **Fatture: il banner diceva «senza limite di data» anche col filtro data rimesso** (trovato
  da `/verifica`, 2026-12-08; c'era già prima del giro, col banner nello stato del componente). Il
  collegamento toglie le date, ma il filtro data resta a video: rimesso dall'operatore, la lista
  era limitata e il banner diceva il contrario. Ora la frase sulle date c'è solo se è vera
  (`collegamentoSenzaLimiteData` nello store); col criterio ancora nei filtri il banner resta, con
  le frasi `vendite.fatture.collegamento_*_con_data` (it, en). `fatture.spec.js` test 4, provato
  rosso togliendo il controllo delle date.
* ⚠️ **Fatture: con la pagina già aperta il collegamento non arrivava.** Era letto nel solo
  `onMounted`. Ora, con la pagina col flag, un link con query apre comunque una scheda nuova (D6,
  D13); `useIngressoDaQuery` copre anche l'arrivo sulla scheda esistente.
* **Il gestore riceve gli altri parametri arrivati.** Il collegamento delle fatture ha tre
  parametri che dipendono l'uno dall'altro (`ba` con la sua etichetta `eti`, `id_fiscale` che
  vince su `ba`): con un gestore per parametro e un valore solo, o si applicava due volte (due
  richieste), o `eti` restava nella query. Estensione compatibile del building block, nel
  catalogo. Una funzione sola (`collegamentoArrivato`) decide il collegamento per il gestore e per
  il primo caricamento: decidendo a parte, `?ba=abc` saltava il caricamento senza applicare niente.
* **Cambi visibili, voluti:**
  * Fatture: la query del collegamento si toglie dall'URL appena applicata. Prima restava, e un
    ricaricamento (F5) riapplicava il collegamento; ora riparte dai filtri iniziali, come ogni
    altro filtro (D9).
  * Resi: `?tab=` da solo ora sceglie la scheda interna. Prima contava solo insieme a `ddt_id` o
    `ordine_id`. Nessun punto dell'applicazione lo manda oggi da solo.
* **Lotti**: oltre ai filtri lo stato della pagina (mese, scheda interna «Lotti del mese» /
  «Recuperi») sta nella vista, che `onActivated` riallinea allo store (`syncFiltri`). Gli ultimi
  filtri (D8) riprendono quindi i filtri dello store, non il mese a video: è lo stesso
  comportamento di prima del giro, quando lo store unico sopravviveva alla vista.

### 16.4 Guide verificate

`scripts/guide_coinvolte.py` sugli store, le viste e il router toccati: `architettura-multi-face-auth`,
`fatturazione`, `gestione-listini`, `architettura-permessi-e-autorizzazioni`, `configurazione-liste`,
`emittenti-fiscali`, `gestione-commesse`, `gestione-ddt`, `gestione-dei-pagamenti`,
`integrazione-ai`, `storicizzazione-tabelle`, `uso-di-obsoleto`. Tutte **coerenti**: descrivono gli
oggetti del dominio (fatture, listini, resi…), e nessuna descrive le schede, i filtri delle liste o
i link diretti. Nessun orfano.

### 16.5 Collaudo in-app (✅ superato da Tid il 2026-12-08, senza rilievi)

Su ogni pagina delle Vendite col flag (offerte, ordini, DDT, resi, fatture, contratti, listini,
promo articoli, approvazioni prezzo, tool fatturazione, lotti), a campione più largo su quelle che
si usano di più:

1. Dal menu, con la pagina aperta: la dialog di scelta; «Apri nuova scheda» → «Ordini (2)» coi
   filtri iniziali. Ctrl+clic: scheda nuova senza dialog.
2. Filtri diversi nelle due schede: passando dall'una all'altra ognuna tiene i suoi; il tooltip
   della linguetta mostra il riassunto.
3. Chiusa l'unica scheda di una pagina con dei filtri e riaperta dal menu: riparte da quei filtri,
   ricerca nella casella compresa.
4. Drawer di un documento aperto da un'altra pagina (offerta dalla barra dei passaggi di un
   ordine, reso dal DDT): salva, la pagina del documento si aggiorna (`useTabFreshness`).
5. **Resi**: dal pannello situazione merce di un DDT, «da accreditare» → si apre una scheda Resi
   nuova sulla coda accrediti filtrata sul DDT. Lo stesso con un ordine.
6. **Fatture**: dalla lista Soggetti «Vedi fatture», e da Clienti: scheda Fatture nuova, col
   banner. Chiusa la scheda e riaperta Fatture dal menu: lista ristretta **e** banner. «Rimuovi»:
   lista di sempre, banner via. Col banner, azzerare i filtri: il banner si spegne.
7. **Resi** con tre code: filtri diversi nella lista e nelle due code, chiusa e riaperta la
   pagina: ognuna riprende i suoi.
8. **Lotti**: due schede su due mesi diversi; «Apri lotto» dal toast di un errore apre il lotto
   nella scheda in cui si atterra.
9. **Tool fatturazione**: due schede, filtri diversi sui fondi da decidere.

✅ **Superato da Tid il 2026-12-08**, nella forma estesa data in chat: sezioni A (più schede, su
ogni pagina; Ctrl+clic e clic centrale, anche dai preferiti), B (drawer e schede), C (Resi dalla
situazione merce, tre liste), D (Fatture: collegamento, banner alla riapertura, «Rimuovi», filtri
azzerati, F5), E (Lotti e Tool fatturazione), F (limite di schede). Nessun rilievo.

**Dopo il collaudo, rilievo di Tid (2026-12-08): Ctrl+clic e clic centrale non erano nella guida
rapida.** Sono gesti che nessuno scopre da solo. Ora stanno nel gruppo «Schede» del pannello e
della pagina [Usare ZeroErp - UI](../../../uso/interfaccia.md): `TASTO.CTRL_CLIC` (⌘+clic su Mac) e
`TASTO.CLIC_CENTRALE` in `core/utils/scorciatoie.js`, nominati da `guidaRapida.js` (la guida non
scrive tasti a mano), frasi `common.guida_rapida.scorciatoie.scheda_nuova*` e
`common.tasti.CTRL_CLIC*` / `CLIC_CENTRALE` in it ed en. La frase dice anche che cosa fa il clic
normale con la pagina già aperta (la dialog di scelta) e che le pagine senza flag portano alla
scheda già aperta. Pagina rigenerata (`gen-doc-interfaccia.mjs`), guard e spec della guida verdi.

## 17. Giro 5 — le aree che restano, in quattro gruppi (2026-12-08)

Proposta in chat dopo il giro delle Vendite e accolta da Tid, che esegue i gruppi da un'altra
sessione. Le rotte sono quelle del §11.5. I conteggi qui sotto vengono da un censimento veloce
(store chiamati dalla vista e dai suoi figli diretti, numero di importatori): **dicono dove
guardare, non sostituiscono il censimento dell'apertura**, che ogni gruppo rifà come il §16.1.

### 17.1 I gruppi

| Gruppo | Rotte | Perché insieme |
| --- | --- | --- |
| **1 — Anagrafiche + Catalogo + PSP** | `anagrafiche-soggetti`, `-clienti`, `-fornitori`, `-vettori`, `anagrafiche-titoli-iva-sfondati`, `catalogo-articoli`, `pagamenti-psp` | Stesso stampo: store su `createCrudStore` (titoli IVA su `createListaStore`), link diretti già su `useIngressoDaQuery` (Clienti, Fornitori, Soggetti, Articoli, `SpecializzazionePagina`). ⚠️ PSP sta nel menu Pagamenti ma usa la stessa pagina dei vettori (`SpecializzazionePagina`): si converte con loro. Sono le liste d'arrivo della ricerca universale e delle vesti: un collaudo solo copre D7 su tutte |
| **2 — Pagamenti + Magazzino** | `pagamenti-distinte`, `-coda-abbinare`, `-coda-sospese`, `-rate-fuori-capienza`, `-eccedenze`, `magazzino-magazzini`, `-inventari`, `-rettifiche`, `-disponibilita`, `-movimenti` | Liste di lavoro con store piccoli, scritti a mano o su `createListaStore`/`createCrudStore`. ⚠️ Due coppie di rotte con **una vista** (le due code degli incassi, `CodaRigheView`; inventari e rettifiche, `DocumentiInterniListView`): sono due pagine (§11.5), ognuna ricorda i suoi filtri sotto il suo nome di rotta; il collaudo lo prova per ogni coppia. Movimenti legge la query a mano: passa a `useIngressoDaQuery` (D15) |
| **3 — Strumenti** | `strumenti-code-lavoro`, `-giornale`, `-email`, `strumenti-diagnostica-processi-automatici`, `-audit-log`, `-error-log`, `-email-log` | Pagine piccole. Code di lavoro e Processi automatici leggono già la query con `useTabDaQuery`. Giornale ed Error log la leggono **a mano**, con lo stesso stampo (`?tx_id=`): passano tutte e due a `useIngressoDaQuery` (D15). ⚠️ `CodeLavoroView` non chiama store nella vista: lo store di casa si cerca nei figli (§17.2) |
| **4 — Pratiche** | `pratiche-gestione` | Una rotta sola, ma la vista più pesante (`PraticheDashboard`): legge la query **a mano** (D15). ⚠️ `usePraticheStore` lo prendono in prestito i drawer della pratica aperti dai documenti di vendita (§11.1): si verifica che usino solo azioni, come per le Vendite (§16.1) |

Il gruppo 3 del 2026-12-08 («Pratiche + Strumenti», con la nota «divisibile in due giri») è diviso
in 3 e 4 lo stesso giorno, d'accordo con Tid. I due gruppi hanno in comune solo `router/index.js`
e la documentazione: si possono fare in parallelo, come i gruppi 1 e 2. Con loro si chiudono le
copie a mano della query che restano (D15).

### 17.2 Cosa vale per ogni gruppo (dal giro delle Vendite, §16)

* **Prima di scrivere**: `scripts/guide_coinvolte.py` sui file toccati, esito per guida; il
  censimento del §16.1 (chi chiama lo store per primo, componenti usati fuori pagina, prestiti,
  chiamate fuori da un setup, spec che chiamano lo store fuori da un componente, chi legge la
  query).
* **Conversione**: `meta.piuSchede: true` sulla rotta; lo store su `storeDellaScheda` (una riga,
  anche sopra `createCrudStore`/`createListaStore`/una factory locale); la **vista** lo chiama
  `{ diCasa: true }`, anche quando lo usa solo il figlio: lo store di casa riprende i ricordi solo
  se la prima chiamata è quella. Gli spec che chiamano lo store direttamente passano da
  `nellaScheda`.
* **Stato oltre i filtri** (come il collegamento delle fatture, §16.3): se la pagina tiene in un
  componente uno stato che descrive i filtri dello store (un banner, un'etichetta), con D8 i due si
  separano alla riapertura. Si porta nello store e lo si ricorda componendo `RICORDA_FILTRI`.
* **Copie a mano della query** (D15): su `useIngressoDaQuery`; parametri che dipendono l'uno
  dall'altro col secondo argomento del gestore (gli arrivati), una sola applicazione per link.
* **A fine gruppo**: spec dell'area più `src/core`, `src/router`, `src/stores`; eslint, oxlint,
  build; catalogo BB (adottanti di `storeDellaScheda`, consumatori di `useIngressoDaQuery`),
  frontend-standards §Content Tabs; una sezione di questo brief col collaudo per Tid, sullo stampo
  del §16.5.

## 18. Giro 5, gruppo 1 — Anagrafiche, Catalogo e PSP (2026-12-08)

Sette rotte del §11.5: `anagrafiche-soggetti`, `-clienti`, `-fornitori`, `-vettori`,
`anagrafiche-titoli-iva-sfondati`, `catalogo-articoli`, `pagamenti-psp`. Fatto in parallelo al
gruppo 2 (§19), nello stesso working tree: i file in comune sono `router/index.js`, questo brief,
il catalogo BB e frontend-standards.

### 18.1 Censimento dell'area

Sola lettura sul codice, prima di scrivere. Conti datati: dicono dove guardare.

| Domanda | Esito |
| --- | --- |
| Lo store di ogni pagina, e chi lo chiama per primo | Sette pagine, sette store: sei su `createCrudStore`, i titoli IVA sfondati su `createListaStore`. In **Soggetti** lo chiama solo il figlio (`SoggettiSearchTable`), non la vista; vettori e PSP passano lo store a `SpecializzazionePagina` come prop |
| Componenti di lista usati fuori dalla loro pagina | `SpecializzazionePagina` e `SpecializzazioniSearchTable` servono vettori e PSP, con lo store per prop: nessun import di store dentro |
| Store presi in prestito da altre pagine (§11.1) | Solo i drawer: `SoggettoDrawer` (aperto da `SoggettoResolver` in creazione e da `SottoDrawerRuolo` in modifica, quindi da clienti, fornitori, specializzazioni, pratiche, operatori, emittenti), `ClienteDrawer`, `FornitoreDrawer`, `ArticoloDrawer`. Usano solo azioni (`fetchDetail`, `create`, `update`, `disattiva`, `riattiva`), tranne **una** chiamata di lista in `SoggettoDrawer` (§18.3). ⚠️ Il §11.1 contava 16 viste per `useSoggettiStore`: oggi lo importano due file, il drawer e la lista; le altre pagine ci arrivano dal drawer |
| Store chiamati fuori da un setup | Nessuno |
| Store scritti a mano | Nessuno |
| Spec che chiamano uno store fuori da un componente | Nessuno: `ClienteDrawer.spec.js` e `FornitoreDrawer.spec.js` mockano il modulo dello store |
| Chi legge la query (§11.3) | Tutte su `useIngressoDaQuery` già prima del giro (Soggetti, Clienti, Fornitori, Articoli, `SpecializzazionePagina`); i titoli IVA sfondati non leggono la query. Nessuna copia a mano (D15) |
| Stato oltre i filtri (§17.2) | Nessuno: le viste tengono solo lo stato dei drawer |
| Viste che leggono la rotta (D17, §19.3) | Nessuna. `SpecializzazionePagina` riceve il nome della rotta come prop fissa |

### 18.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| `router/index.js` | `meta.piuSchede: true` sulle sette rotte, un commento per area (le tabelle geografiche e le unità di misura restano senza, §11.5) |
| Sette store | `storeDellaScheda`: soggetti, clienti, fornitori, vettori, titoli IVA sfondati, articoli, PSP |
| Viste | Chiamano lo store di casa con `{ diCasa: true }`. `SoggettiView` lo dichiara anche se lo usano solo i figli |
| `SoggettoDrawer` | Tolto `store.fetchList()` dopo la nascita del soggetto (§18.3) |
| Sei liste che partono vuote | Al montaggio chiedono la lista sempre, e decide il cancello dello store (§18.3): `SoggettiSearchTable`, `ClientiSearchTable`, `FornitoriSearchTable`, `ArticoliSearchTable`, `SpecializzazioniSearchTable`, e `IndirizziSearchTable` (senza flag: stessa riga, tenuta uguale alle altre) |
| Doc | Catalogo BB (`storeDellaScheda`), frontend-standards §Content Tabs e §Empty state (il modello della SearchTable) |

Spec: `SpecializzazioniSearchTable.spec.js` (nuovo, tre test; il 2 provato rosso rimettendo la
condizione di prima). `src/anagrafiche`, `src/catalogo`, `src/pagamenti/views`, `src/core`,
`src/router`, `src/stores`: 175 file, 1162 test verdi; eslint e oxlint verdi sui file del gruppo;
build verde. ⚠️ Durante il giro `src/pagamenti/stores/ricercaFull.spec.js` era rosso (16 test):
chiama fuori da un componente gli store di Pagamenti, che il gruppo 2 stava convertendo. È del
§19, non di questo gruppo.

### 18.3 Cosa ha trovato il giro

* ⛔ **Le liste che partono vuote, riaperte con un filtro e senza testo, restavano vuote col filtro
  a video.** Le cinque liste del gruppo (e quella degli indirizzi) al montaggio caricavano **solo
  con un testo di ricerca**. Con D8 la pagina riaperta riprende gli ultimi filtri: chi aveva
  filtrato i clienti per utility, senza scrivere nulla nella casella, ritrovava il filtro scelto e
  il segnaposto «fai una ricerca», cioè una lista che non corrisponde ai filtri che mostra. Prima
  del giro non si vedeva perché lo store unico sopravviveva alla chiusura con le sue righe. Ora il
  montaggio chiede sempre la lista e decide il cancello di `useListaEmptyStateFetch`, che sa se ci
  sono ricerca o filtri: su uno store nuovo resta vuota senza richieste, come prima (le chiavi del
  cancello nascono tutte `null`, verificato store per store).
* ⚠️ **`SoggettoDrawer` ricaricava la lista dopo la nascita di un soggetto.** Con lo store della
  scheda, il drawer aperto da `SoggettoResolver` in un'altra pagina riceve lo store dei soggetti di
  **quella** scheda: la chiamata ricaricava una lista che nessuno vede. Era già ridondante sulla
  pagina Soggetti: `store.create` avvisa con `emitDataChanged`, e `SoggettiSearchTable` ricarica
  con `useTabFreshness`. Tolta.
* ⛔ **Indirizzi: il filtro comune a video non era quello applicato** (trovato da `/verifica` il
  2026-12-08, difetto di prima del giro). Il comune stava in un `ref` locale di
  `IndirizziSearchTable`, mentre lo store degli indirizzi (senza flag, store unico) sopravvive alla
  chiusura della scheda. Riaperta la pagina, la lista si caricava filtrata su un comune che il campo
  non mostrava; «Pulisci» azzerava lo store e lasciava il comune a video. Ora passa da `bindLookup`
  (`useStoreFilterBindings`, l'oggetto in `comune_id_obj`), come l'articolo di Movimenti e
  Disponibilità. Presidio: `IndirizziSearchTable.spec.js` (tre test, rossi col codice di prima).
* **Cambio visibile, voluto (D8)**: chiusa una pagina del gruppo e riaperta, si ritrovano i filtri,
  non le righe; la lista si ricarica da quei filtri.

### 18.4 Guide verificate

`scripts/guide_coinvolte.py` sugli store, le viste, `SoggettoDrawer` e il router: 21 guide e una
nota di dominio, a partire da `soggetti-e-ruoli-anagrafici` (4 oggetti in comune), `uso-di-obsoleto`,
`configurazione-liste`, `generazione-cliente`. Tutte **coerenti**: descrivono gli oggetti del dominio
(soggetti, clienti, vettori, PSP, articoli), e nessuna descrive le schede, i filtri delle liste o
il loro primo caricamento. Nessun orfano.

### 18.5 Collaudo in-app (Tid)

✅ **Superato da Tid il 2026-12-08.** Committato insieme al gruppo 2.

Su ogni pagina del gruppo (soggetti, clienti, fornitori, vettori, titoli IVA sfondati, articoli,
PSP):

1. Dal menu, con la pagina aperta: la dialog di scelta; «Apri nuova scheda» → «Clienti (2)» vuota
   (le liste partono vuote). Ctrl+clic e clic centrale: scheda nuova senza dialog.
2. Ricerche diverse nelle due schede: passando dall'una all'altra ognuna tiene la sua; il tooltip
   della linguetta mostra il riassunto.
3. **Il caso del §18.3**: in Clienti un filtro (utility o stato) **senza testo** nella casella;
   chiusa l'unica scheda Clienti e riaperta dal menu: filtro ripreso **e lista caricata**. Lo stesso
   su Fornitori (stato), Articoli (tipo voce), Vettori o PSP (attivo).
4. Chiusa e riaperta con un testo nella casella: testo e lista tornano.
5. **Ricerca universale** (D7): cercato un soggetto, l'arrivo apre la lista giusta (Soggetti,
   Clienti, Vettori…) in una scheda nuova con la ricerca e la scheda aperta (`?open=`); le altre
   schede della stessa pagina restano coi loro filtri.
6. **Il drawer del soggetto da un'altra pagina**: da un cliente, «Soggetto» dal kebab (o un soggetto
   nuovo dal resolver nella creazione di un fornitore). Salvato: la scheda Soggetti, se aperta, si
   aggiorna (`useTabFreshness`); nessun effetto sulle altre schede.
7. **Vettori e PSP**: due schede PSP con «attivo» diverso; una scheda Vettori accanto. Ognuna tiene
   il suo filtro; chiusa e riaperta, ognuna riprende il suo (i ricordi sono per rotta, la pagina è
   la stessa).
8. **Titoli IVA sfondati**: due schede, ordinamento o pagina diversi; la lista parte piena, come
   prima.
9. **Articoli**: un articolo disattivato in una scheda; l'altra, col filtro «attivi», si aggiorna e
   non lo mostra più.
10. **Indirizzi** (senza flag, §18.3): filtro per comune, chiusa la scheda e riaperta: il comune è
    nel campo e la lista è filtrata su quello. «Pulisci»: il campo si svuota insieme al filtro.

## 19. Giro 5, gruppo 2 — Pagamenti e Magazzino (2026-12-08)

Fatto in parallelo al gruppo 1, da un'altra sessione, d'accordo con Tid: i due gruppi non hanno
file in comune salvo `router/index.js` (righe diverse), `pagamenti/` (il gruppo 1 tocca solo PSP)
e la documentazione. Il numero 18 resta al gruppo 1.

### 19.1 Censimento dell'area

Sola lettura sul codice, prima di scrivere, come il §16.1. Conti datati: dicono dove guardare.

| Domanda | Esito |
| --- | --- |
| Lo store di ogni pagina, e chi lo chiama per primo | Dieci rotte, dieci store: uno per Distinte, Coda righe (una vista per le due code), Rate fuori capienza, Eccedenze, Magazzini, Movimenti; Documenti interni uno per famiglia (inventari, rettifiche: una vista per due rotte, già due store); Disponibilità due, uno per sezione interna. In Coda righe, Rate fuori capienza, Magazzini, Documenti interni e Disponibilità lo store lo chiama **solo il componente figlio**, non la vista |
| Componenti di lista o drawer usati fuori dalla loro pagina | Nessuno: ogni `*SearchTable`, `DistintaDrawer`, `SistemazioneDrawer`, `MagazzinoDrawer`, `DocumentoInternoDrawer`, `ApriDocumentoInternoDialog` ha un solo importatore, la sua vista |
| Store presi in prestito da altre pagine (§11.1) | Nessuno |
| Store chiamati fuori da un setup | Nessuno. In `DisponibilitaSearchTable` la chiamata è un ternario nel setup, come in `ResiCodaTable` |
| Store scritti a mano (§11.1) | I quattro dei pagamenti (`defineStore` su `useListaEmptyStateFetch`): hanno tutti `filters`, il ricorda di default basta |
| Stato oltre i filtri (§17.2) | Nessuno nuovo. Il chip «filtrato sul documento» di Movimenti legge già lo store (`inventario_id`, `rettifica_id` sono filtri); il lookup dell'articolo tiene l'oggetto in `filters.articolo_id_obj` (`bindLookup`), quindi torna coi ricordi |
| Spec che chiamano uno store fuori da un componente | Solo `ricercaFull.spec.js` (i quattro dei pagamenti): passa da `nellaScheda` |
| Chi legge la query (§11.3) | `useTabDaQuery` già in Disponibilità; **a mano** in `MovimentiView` (solo `onActivated`) |

### 19.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| `router/index.js` | `meta.piuSchede: true` su distinte, le due code, rate fuori capienza, eccedenze, magazzini, inventari, rettifiche, disponibilità, movimenti. Un commento in testa ai blocchi Incassi e Magazzino; i canali d'incasso restano senza (configurazione, §11.5) |
| Dieci store | `storeDellaScheda`: distinte, coda righe, rate fuori capienza, eccedenze (i quattro su `defineStore`), magazzini (`createCrudStore`), movimenti e le due disponibilità (`createListaStore`), documenti interni (uno per famiglia, dalla factory `creaStoreFamiglia`, che ora riceve l'id) |
| Viste | Chiamano lo store di casa con `{ diCasa: true }`, anche dove lo usa solo il figlio (§17.2); Disponibilità dichiara di casa tutti e due i suoi. `useDocumentiInterniStore(famiglia, opzioni)` passa le opzioni |
| `MovimentiView` | Il link dal documento registrato (`?inventario_id=`, `?rettifica_id=`) passa a `useIngressoDaQuery` (D15). I due filtri sono alternativi: una funzione sola decide sugli arrivati (vince il primo valido nell'ordine di `FAMIGLIE`), ogni gestore applica la stessa scelta |
| Doc | Catalogo BB (`storeDellaScheda`, `useIngressoDaQuery`), frontend-standards §Content Tabs. Indice BB rigenerato, invariato |

Spec: `ricercaFull.spec.js` (da `nellaScheda`), `MovimentiView.spec.js` (nuovo, quattro test; il 3,
«l'inventario non valido: vince la rettifica», provato rosso scegliendo sul solo parametro presente).
`src/pagamenti`, `src/magazzino`, `src/core`, `src/router`, `src/stores`: 150 file, 1059 test verdi;
eslint, oxlint e build verdi. ⚠️ Il tree aveva in corso anche il gruppo 1: i verdi valgono per i
due insieme.

### 19.3 Cosa ha trovato il giro

* **Cambio visibile, voluto: Movimenti riceve il link anche già a video.** Prima il link era letto
  nel solo `onActivated`: dal drawer di un documento registrato, con il registro già nella scheda
  attiva, non arrivava. Ora, con la pagina col flag, un link con query apre comunque una scheda
  nuova (D6, D13); `useIngressoDaQuery` copre anche l'arrivo sulla scheda esistente.
* **Le due code (e inventari/rettifiche) ricordano ciascuna i suoi filtri.** Lo store ha lo stesso
  id base per le due code, ma i ricordi sono per **rotta** (§11.5): «sospese» chiusa e riaperta
  riparte dai suoi, non da quelli di «da abbinare». Prima del giro le due code aperte insieme
  condividevano un solo store: la coda la rimetteva a posto `onActivated` a ogni ritorno.
* ⚠️ **Difetto di oggi, non corretto: due viste leggono la rotta A VIDEO, non quella della loro
  scheda.** Trovato leggendo il codice, provato con uno spec di prova (una vista disattivata sotto
  `KeepAlive` si ridisegna, e il figlio vede la prop cambiare), non visto in-app.
  * `CodaRigheView` passa la coda da `useRoute().meta.coda`, reattivo. Una scheda «sospese» non
    a video segue la rotta di chi è a video: lasciata per qualunque altra pagina, la sua coda passa
    a «da abbinare» (il ripiego) con una richiesta in background; tornandoci, `onActivated` rimette
    «sospese» e **riparte da pagina 1**, con un'altra richiesta. C'è dal 2026-09 (le due porte, Q-4);
    col gruppo 2 resta uguale, scheda per scheda.
  * Nello **split** il pannello rende la vista pinnata senza navigare: la rotta è quella della
    scheda attiva. La coda pinnata mostra la coda dell'altra scheda; `DocumentiInterniListView`
    legge `route.meta.famiglia` e, con a video una pagina che non è un documento interno,
    **lancia** «la rotta non dichiara una famiglia valida» (con a video l'altra famiglia, mostra
    quella sbagliata senza errore).

  **D17 — proposta**: la vista legge la rotta della **sua** scheda. Un building block in
  `core/scheda.js`, `useRottaDellaScheda()`: la rotta risolta dal percorso della scheda di chi
  chiama (`useSchedaId`, `router.resolve(tab.path)`, come fa già `SplitReadonlyPanel` per il
  componente), e fuori da una scheda `useRoute()`. Due consumatori subito (regola del 2: ok Tid
  prima di scriverlo): `CodaRigheView` (la coda) e `DocumentiInterniListView` (la famiglia). Le
  altre viste del gruppo non leggono la rotta. Alternativa: correggere solo la coda (leggerla una
  volta al setup, come la famiglia) e lasciare lo split com'è.

  **D17 — decisa da Tid il 2026-12-08: il building block.** Fatto lo stesso giorno.
  `useRottaDellaScheda()` risolve **una volta**, al setup, il percorso della scheda di chi
  chiama: il percorso è fisso (una pagina diversa è un'altra scheda), e il risultato non serve
  reattivo. Fuori da una scheda, o con la scheda già chiusa, è `useRoute()`. Serve a leggere ciò
  che la pagina dichiara (`meta`, `name`); la query del link diretto resta a `useIngressoDaQuery`.
  `CodaRigheView` legge la coda una volta (non più un `computed` sulla rotta a video),
  `DocumentiInterniListView` la famiglia. Presidio: tre test in `core/scheda.spec.js` (dentro la
  scheda la sua rotta con a video un'altra; fuori da una scheda e a scheda chiusa la rotta a
  video), il primo provato rosso leggendo la rotta a video. Test delle aree, lint e build verdi.

### 19.4 Guide verificate

`scripts/guide_coinvolte.py` sugli store, le viste e il router toccati: `storicizzazione-tabelle`,
`architettura-multi-face-auth`, `emittenti-fiscali`, `uso-di-obsoleto`; note di dominio
`magazzino/_documenti-interni`, `magazzino/_dominio-magazzino`, `storico/_tabelle-storico`. Tutte
**coerenti**: descrivono gli oggetti del dominio (documenti interni, movimenti, magazzini,
obsoleti), e nessuna descrive le schede, i filtri delle liste o i link diretti. Nessun orfano.

### 19.5 Collaudo in-app (Tid)

✅ **Superato da Tid il 2026-12-08, senza rilievi**, D17 compresa (punto 9). Committato insieme al
gruppo 1.

Su ogni pagina col flag (distinte, le due code, rate fuori capienza, eccedenze, magazzini,
inventari, rettifiche, disponibilità, movimenti):

1. Dal menu, con la pagina aperta: la dialog di scelta; «Apri nuova scheda» → «Distinte (2)» coi
   filtri iniziali. Ctrl+clic: scheda nuova senza dialog.
2. Filtri diversi nelle due schede: passando dall'una all'altra ognuna tiene i suoi; il tooltip
   della linguetta mostra il riassunto.
3. Chiusa l'unica scheda di una pagina con dei filtri e riaperta dal menu: riparte da quei filtri,
   ricerca nella casella compresa.
4. **Le due coppie**: filtri diversi in «da abbinare» e «sospese», chiuse e riaperte: ognuna
   riprende i suoi. Lo stesso per inventari e rettifiche. Dalla coda, il selettore «coda» porta
   all'altra pagina (sulla sua scheda se aperta, se no una nuova).
5. **Movimenti**: dal menu di riga di un inventario registrato, l'azione verso i movimenti → scheda Movimenti nuova, filtrata
   sul documento, chip a video, data «dal» vuota. Lo stesso da una rettifica. Chiusa la scheda e
   riaperta Movimenti dal menu: lista ristretta **e** chip; «togli» sul chip: lista di sempre.
6. **Disponibilità**: due schede, filtri diversi in «per magazzino» e «per articolo» (articolo
   scelto dal lookup): chiusa e riaperta, tornano tutti e due, articolo nel lookup compreso.
7. **Drawer**: una distinta aperta in una scheda Distinte, cambio verso la seconda e ritorno: il
   drawer è lì. Salvata, la seconda si aggiorna (`useTabFreshness`).
8. Magazzini: un magazzino salvato in una scheda; nei filtri e nei documenti dell'altra il lookup
   lo propone.
9. **D17**: una scheda «sospese» e una «da abbinare», sulla seconda pagina della lista «sospese»;
   passando per un'altra pagina e tornando, «sospese» mostra ancora le sospese, alla stessa
   pagina. Split con Inventari pinnato e a video Distinte: il pannello mostra gli inventari, senza
   errore; con a video Rettifiche, il pannello mostra ancora gli inventari. Lo stesso con la coda
   «sospese» pinnata e a video «da abbinare».

## 20. Giro 5, gruppo 3 — Strumenti (2026-12-08)

Sette rotte del §11.5: `strumenti-code-lavoro`, `-giornale`, `-email`,
`strumenti-diagnostica-processi-automatici`, `-audit-log`, `-error-log`, `-email-log`. Pratiche è
il gruppo 4 (§17.1).

### 20.1 Censimento dell'area

Sola lettura sul codice, prima di scrivere, come il §16.1. Conti datati: dicono dove guardare.

| Domanda | Esito |
| --- | --- |
| Lo store di ogni pagina, e chi lo chiama per primo | Sette pagine, otto store: Code di lavoro ne ha due (coda lavori e coda stampa, dalla factory `createCodaJobsStore`), gli altri uno. In **Code di lavoro** gli store li chiamano solo le schede interne (`CodaLavoriTab`, `CodaStampaTab`, `lazy`), non la vista; in **Processi automatici** la vista e la scheda interna `ProcessiAutomaticiTab` |
| Componenti di lista usati fuori dalla loro pagina | `EmailLogLista` serve le due pagine delle email (operatore e amministratore), con lo store per prop: nessun import di store dentro |
| Store presi in prestito da altre pagine (§11.1) | Nessuno. Il badge delle code in topbar e il pallino dei presidi non usano questi store |
| Store chiamati fuori da un setup | Nessuno |
| Store scritti a mano | Giornale (`defineStore` su `useListaStoreCore`) e le due code (`defineStore` su `useListaEmptyStateFetch`): hanno tutti `filters`, il ricorda di default basta |
| Spec che chiamano uno store fuori da un componente | Nessuno: nessuno spec tocca questi store o queste viste |
| Chi legge la query (§11.3) | `useTabDaQuery` in Code di lavoro (`?tab=lavori|stampa`, dal drawer del badge) e Processi automatici (`?tab=presidi`, dal pallino); **a mano** in Giornale ed Error log (`?tx_id=`, solo `onActivated`, insieme al rinfresco della lista) |
| Stato oltre i filtri (§17.2) | Nessuno nuovo. La riga del dettaglio degli errori (`rigaCorrente`) e il conteggio delle segnalazioni ritirate del giornale stanno già nello store; le schede interne di Code e Processi restano della vista |
| Viste che leggono la rotta (D17) | Nessuna, oltre alla query |

### 20.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| `router/index.js` | `meta.piuSchede: true` sulle sette rotte, un commento in testa al blocco Strumenti |
| Otto store | `storeDellaScheda`: le due code (`createCodaJobsStore` riceve l'id), giornale, email dell'operatore, processi automatici, audit log, errori tecnici, log email dell'amministratore |
| Viste | Chiamano lo store di casa con `{ diCasa: true }`. `CodeLavoroView` dichiara di casa tutti e due gli store delle code, anche se li usano le schede interne (§17.2) |
| `GiornaleListView`, `ErrorLogListView` | Il link `?tx_id=` passa a `useIngressoDaQuery` (D15), il rinfresco a ogni rientro ad `alRientro` (D18) |
| `useIngressoDaQuery` | Opzione `alRientro` (D18, §20.3) |
| `router/aperturaScheda.js` | `PARAMETRI_DI_PRESENTAZIONE` (oggi `tab`): un link fatto solo di questi atterra sulla scheda già aperta (D19, §20.3) |
| `EmailLogLista` | Il commento d'uso: lo store lo chiama la vista, di casa |
| Doc | Catalogo BB (`storeDellaScheda`, `useIngressoDaQuery`), frontend-standards §Content Tabs. Indice BB rigenerato, invariato. La guida dei messaggi d'errore (§20.4) |

Spec: `useIngressoDaQuery.spec.js` (test 9 e 9-bis nuovi; il 9 provato rosso togliendo il segno «in
arrivo»), `aperturaScheda.spec.js` (due test nuovi; quello di `?tab=` da solo provato rosso con la
regola di prima). `src/strumenti`, `src/amministrazione`, `src/vendite`, `src/core`, `src/router`,
`src/stores`: 204 file, 1345 test verdi (§20.6); eslint e oxlint verdi sui file del gruppo; build verde.

### 20.3 Cosa ha trovato il giro

* **D18 — ✅ presa da Tid il 2026-12-08: il rinfresco al rientro sta in `useIngressoDaQuery`.**
  Giornale ed Error log rileggono la lista a ogni rientro nella scheda: sono registri, e nessuno
  avvisa quando cambiano. Lo stesso `onActivated` leggeva a mano il link `?tx_id=`. Passando a
  `useIngressoDaQuery` le due cose si separano, e al primo arrivo col link partivano due richieste:
  il rinfresco senza filo, poi quella col filo (la prima scartata dal guard di versione, ma è una
  lettura inutile del registro). Alternative scartate: accettare la richiesta in più; un segno
  locale in ogni vista (la stessa logica due volte, regola del 2). Ora `alRientro` gira a ogni
  attivazione, primo montaggio compreso, **solo se non arriva un link**: il link vale come
  rinfresco, e il suo gestore ricarica coi filtri del link.
* **D19 — ✅ presa da Tid il 2026-12-08: `?tab=` non è un link diretto.** Completa D13, non la
  revoca. D13 (2026-12-07) chiama link diretto ogni navigazione con query, e la manda in una
  scheda nuova perché sostituirebbe i filtri della scheda d'arrivo (D6). Col flag su Code di
  lavoro e Processi automatici, i due accessi dalla topbar (il titolo di una coda nel drawer del
  badge, `?tab=lavori|stampa`; il pallino, `?tab=presidi`) aprivano una scheda nuova **a ogni
  clic**. Ma `?tab=` sceglie la scheda interna, non tocca i filtri: il motivo di D6 non c'è. Ora
  una query fatta di soli parametri di presentazione (`PARAMETRI_DI_PRESENTAZIONE`, oggi `tab`)
  atterra sulla scheda della pagina già aperta, come senza query, e la vista sceglie la scheda
  interna. `?tab=` insieme a un filtro (i Resi con `ddt_id`) resta un link diretto. Vale per tutte
  le pagine col flag: i Resi con `?tab=` da solo (che nessun punto manda oggi, §16.3) ora
  atterrano sulla scheda Resi aperta.
* **Cambio visibile, voluto: Giornale ed Error log ricevono il link anche già a video.** Prima il
  link era letto nel solo `onActivated`. Con la pagina col flag un link con filtri apre comunque una
  scheda nuova (D6, D13); `useIngressoDaQuery` copre anche l'arrivo sulla scheda esistente.
* **Cambio visibile, voluto (D8)**: chiusa una pagina del gruppo e riaperta, si ritrovano i
  filtri. Prima del giro lo store unico sopravviveva alla chiusura, coi filtri e le righe.

### 20.4 Guide verificate

`scripts/guide_coinvolte.py` sugli store, le viste, il router e i building block toccati: 22 guide
e una nota di dominio (`automazione-db`, `emittenti-fiscali`, `gestione-mail`,
`Messaggi-di-Errore-e-Generazione-Log`, `analisi-tracciamento-processi-e-job`,
`configurazione-liste`, `fatturazione`, `processi-automatici-classe-e-identita`,
`processi-pgagent-funzionali`, `sorgente-polimorfa`, `architettura-multi-face-auth`,
`architettura-permessi-e-autorizzazioni`, `audit-e-tracciabilita`, `documenti-e-stampe`,
`gestione-code-di-lavoro`, `gestione-commesse`, `gestione-pratiche`, `messaggi-audit`,
`presidi-e-registri-del-debito`, `statistiche-del-planner`, `tx_id_implementation_guide`,
`uso-di-obsoleto`; nota `catalogo/_note-partizioni`). **Coerenti**: descrivono gli oggetti
(registri, code, processi, mail) e nessuna descrive le schede, i filtri delle liste o i link.
Una **guida indietro**, di prima del giro e corretta nello stesso giro:
`Messaggi-di-Errore-e-Generazione-Log` metteva il Giornale eventi in «Vendite →», ma la voce sta
in Strumenti dal 2026-10 (`navigation.js`). Orfani: `config.registri_giornale`,
`script.fn_audit_summary`, `script.vw_audit_sources`, nomi interni che il giro legge e non tocca.

### 20.5 Collaudo in-app (Tid)

✅ **Superato da Tid il 2026-12-08, senza rilievi.** Committato insieme al gruppo 4.

Su ogni pagina del gruppo (code di lavoro, giornale, email, processi automatici, audit log, errori
tecnici, log email dell'amministratore; le ultime quattro da super admin):

1. Dal menu, con la pagina aperta: la dialog di scelta; «Apri nuova scheda» → «Giornale eventi
   (2)» coi filtri iniziali. Ctrl+clic e clic centrale: scheda nuova senza dialog.
2. Filtri diversi nelle due schede: passando dall'una all'altra ognuna tiene i suoi; il tooltip
   della linguetta mostra il riassunto.
3. Chiusa l'unica scheda di una pagina con dei filtri e riaperta dal menu: riparte da quei filtri.
4. **Code di lavoro**: filtri diversi in coda lavori e coda stampa, chiusa e riaperta la pagina:
   tutte e due riprendono i loro (la coda stampa anche se si apre la sua scheda interna dopo).
5. **D19, il badge delle code**: con una scheda Code di lavoro aperta su un'altra pagina, il
   titolo di una coda nel drawer del badge porta alla scheda **già aperta**, sulla coda cliccata,
   senza aprirne un'altra; rifatto due volte, le schede restano quelle. Senza la pagina aperta, la
   apre.
6. **D19, il pallino dei presidi**: lo stesso con Processi automatici: si atterra sulla scheda
   aperta, sulla scheda interna «Presidi». Dal menu, invece, si riparte da «Processi».
7. **Errori tecnici → Giornale** (D15, D18): dal kebab di un errore, «Giornale di questa
   transazione» → scheda Giornale nuova, filtrata sul filo, data «dal» vuota, avvisi compresi.
   Chiusa e riaperta dal menu: il filo è ancora nei filtri. Lo stesso con un `?tx_id=` incollato
   sull'URL degli errori tecnici.
8. **Rinfresco al rientro** (D18): con una scheda Giornale aperta, passare a un'altra pagina e
   tornare: la lista si rilegge (nel pannello di rete, **una** richiesta per rientro; all'arrivo
   dal link del punto 7, una sola richiesta, già col filo).
9. **Email**: due schede delle email dell'operatore con stati diversi; lo stesso per il log
   dell'amministratore. Ognuna tiene il suo.
10. **Errori tecnici**: il dettaglio di una riga aperto in una scheda; nell'altra scheda nessun
    dettaglio.

### 20.6 Esiti dei test

`src/strumenti`, `src/amministrazione`, `src/vendite`, `src/core`, `src/router`, `src/stores`,
rilanciati dopo D19: 204 file, 1345 test verdi (2026-12-08). eslint e oxlint verdi sui file del
gruppo; build verde. ⚠️ Il tree aveva in corso il lavoro di un'altra sessione sulle date di
consegna delle vendite (`DateConsegnaRigheDialog`): i verdi di `src/vendite` valgono con quello.

## 21. Giro 5, gruppo 4 — Pratiche (2026-12-08)

Una rotta del §11.5: `pratiche-gestione`. La home delle pratiche (`pratiche-home`) resta senza
flag: è un launcher che rimanda qui (§11.5).

### 21.1 Censimento dell'area

Sola lettura sul codice, prima di scrivere, come il §16.1. Conti datati: dicono dove guardare.

| Domanda | Esito |
| --- | --- |
| Lo store della pagina, e chi lo chiama per primo | `usePraticheStore`: lo chiama per prima la vista (`PraticheDashboard`), poi la lista figlia `PraticheSearchTable` (un solo importatore, la dashboard) |
| Store presi in prestito da altre pagine (§11.1, §17.1) | `PraticaDrawer` (aperto anche dai documenti di vendita), `SospensionePraticaDialog`, `usePrendiInCarico` e la home (`PraticheHome`, la coda di lavoro). Usano **solo azioni** (`fetchDetail`, `create`, `update`, `cambiaStato`, `sospendi`, `riattiva`, `prendiInCarico`) e la home la sua coda (`codaLavoro`, `loadCodaLavoro`), che la dashboard non legge. Le azioni avvisano le altre schede con `emitDataChanged` (`PRATICA`), e la lista ricarica con `useTabFreshness` |
| Store chiamati fuori da un setup | Nessuno |
| Store scritti a mano | Sì (`defineStore` su `useListaStoreCore`), con `filters`: il ricorda di default basta |
| Spec che chiamano lo store fuori da un componente | Nessuno: nessuno spec toccava la dashboard o lo store |
| Chi legge la query (§11.3) | **A mano** in `PraticheDashboard`, in `onActivated`: `tipo_prestazione_id` (le tessere della home), `pratica_id` + `flusso_id` (la coda della home), il solo `flusso_id` (il bersaglio di un errore, `core/bersagli.js`). Il tipo era applicato **anche nel setup**, perché la lista figlia caricasse già filtrata. `tipo_prestazione_id` e `pratica_id` restavano nell'URL: un rientro riapplicava il tipo e ricaricava il percorso |
| Stato oltre i filtri (§17.2) | La pratica selezionata (`selectedPraticaId`) sta nello store; percorso e flusso evidenziato nella vista. Non descrivono i filtri: non si ricordano alla chiusura (D8 ricorda i filtri, non le righe) |
| Viste che leggono la rotta (D17) | Nessuna, oltre alla query |

### 21.2 Cosa è cambiato

| Pezzo | Che cosa |
| --- | --- |
| `router/index.js` | `meta.piuSchede: true` su `pratiche-gestione`, con un commento |
| `pratiche/stores/pratiche.js` | `storeDellaScheda` |
| `PraticheDashboard` | Lo store di casa (`{ diCasa: true }`). I tre link su `useIngressoDaQuery` (D15), ognuno col suo gestore; il tipo applicato prima del primo caricamento da `arrivatiAlMontaggio` (D20); il percorso della pratica selezionata riletto a ogni rientro con `alRientro` (D18), al posto dell'`onMounted` che lo ricaricava al rimontaggio. I valori passano da `idNellaForma` |
| `useIngressoDaQuery` | Ritorna `arrivatiAlMontaggio` (D20, §21.3) |
| `FattureSearchTable` | Il primo caricamento legge `arrivatiAlMontaggio` invece di `route.query` (D20) |
| Doc | Catalogo BB (`storeDellaScheda`, `useIngressoDaQuery`), frontend-standards §Content Tabs. Indice BB rigenerato, invariato |

Spec: `useIngressoDaQuery.spec.js` (test 10 e 10-bis nuovi; il 10 provato rosso togliendo la
cattura), `PraticheDashboard.spec.js` (nuovo, sei test; il 1 provato rosso togliendo la
pre-applicazione del tipo). 183 file, 1222 test verdi (§21.6).

### 21.3 Cosa ha trovato il giro

* **D20 — ✅ presa da Tid il 2026-12-08: il primo caricamento sa del link dal building block.** I
  gestori di `useIngressoDaQuery` girano dopo il montaggio (`nextTick`), e la lista figlia carica
  nel suo `onMounted`, cioè prima: col tipo applicato dal solo gestore, la lista della dashboard
  caricava senza lente e poi ricaricava. Fatture aveva già lo stesso problema (§16.3) e lo
  risolveva a mano, rileggendo `route.query` nell'`onMounted`: Pratiche era la seconda copia del
  gesto (regola del 2). Ora `useIngressoDaQuery` ritorna `arrivatiAlMontaggio`, i parametri del
  link al primo ingresso, gli stessi dei gestori e col loro guard sulla rotta e sulla scheda
  attiva; chi lo legge decide con la funzione del gestore. Alternative scartate: la seconda copia
  a mano; la richiesta in più.
* **Cambio visibile, voluto: il percorso si rilegge a ogni rientro**, comunque sia stata scelta la
  pratica. Prima succedeva solo se la pratica era arrivata dal link (il `pratica_id` restava
  nell'URL e si riapplicava): la stessa pratica scelta col clic mostrava, tornando, il percorso
  di quando la si era lasciata.
* **Cambio visibile, voluto: la query si toglie dall'URL appena applicata** (D9). Prima
  `tipo_prestazione_id` restava: tolta la lente a mano e cambiata scheda, al rientro la lente
  tornava.
* **Cambio visibile, voluto: il link arriva anche con la dashboard già a video** (`watch` di
  `useIngressoDaQuery`): prima solo in `onActivated`. Con la pagina col flag un link con query
  apre comunque una scheda nuova (D6, D13).
* **Cambio visibile, voluto (D8)**: chiusa la dashboard e riaperta, si ritrovano i filtri, non la
  pratica selezionata: prima lo store unico sopravviveva con la selezione, e il percorso si
  ricaricava al rimontaggio.
* Un parametro ripetuto (`?pratica_id=1&pratica_id=2`) prima valeva per il primo, ora non vale
  (`idNellaForma`: un array non è un id). Nessun punto dell'applicazione lo manda.

### 21.4 Guide verificate

`scripts/guide_coinvolte.py` sulla vista, lo store, la lista, la home e il router:
`gestione-pratiche`, `uso-di-obsoleto`, `architettura-multi-face-auth`, `audit-e-tracciabilita`,
`configurazione-liste`, `emittenti-fiscali`, `gestione-pratiche-configurazione`,
`risorse-umane-e-accessi`. Tutte **coerenti**: descrivono pratiche, flussi e tipi di prestazione,
e nessuna descrive la dashboard, i suoi link o le schede. Nessun orfano.

### 21.5 Collaudo in-app (Tid)

✅ **Superato da Tid il 2026-12-08, senza rilievi**, dopo la verifica (§21.7). Committato insieme al gruppo 3.

1. Dal menu, con la gestione delle pratiche aperta: la dialog di scelta; «Apri nuova scheda» →
   la seconda scheda, col numero «(2)», coi filtri iniziali. Ctrl+clic e clic centrale: scheda nuova senza dialog.
2. Filtri diversi nelle due schede, e una pratica diversa selezionata in ognuna: passando
   dall'una all'altra ognuna tiene filtri, pratica e percorso.
3. Chiusa l'unica scheda con dei filtri e riaperta dal menu: riparte da quei filtri, senza
   pratica selezionata.
4. **Dalla home, una tessera «Comincia»** (D20): si apre una scheda nuova con la lente sul tipo,
   e nel pannello di rete **una** richiesta della lista, già col tipo. «Tutte le pratiche»: la
   lente azzerata. Nell'URL la query non resta.
5. **Dalla coda della home**: una riga → scheda nuova con la pratica selezionata, il percorso e lo
   step d'origine evidenziato.
6. **Il bersaglio di un errore sul flusso** (`E_FLUSSI_GIA_ASSEGNATO` o
   `E_FLUSSI_PRESA_CARICO_STATO_ERRATO`): «Apri» dal toast → la pratica del flusso selezionata.
7. **Percorso al rientro** (D18): una pratica selezionata col clic; in un'altra sessione (o da un
   documento di vendita) si fa avanzare un suo flusso; tornando sulla scheda, il percorso è
   aggiornato. Anche tornando dalla home con una tessera (la lente sul tipo): il percorso della
   pratica a video si rilegge (§21.7).
8. **Prestiti**: da un documento di vendita collegato a una pratica, il drawer della pratica:
   salvato, la scheda della gestione (se aperta) si aggiorna; nessun effetto sui filtri. Dalla
   home, «prendi in carico» un flusso: la coda si aggiorna, la gestione pure.
9. **La correzione della verifica** (§21.7). Il caso nasce solo quando il link arriva sulla
   dashboard **già a video**: dalla home la tessera apre sempre una scheda nuova (D13), che non ha
   una pratica selezionata. Con la gestione a video e una pratica selezionata, «Apri» dal toast di
   un errore su un flusso (punto 6): si resta sulla stessa scheda e si seleziona la pratica del
   flusso. Se il flusso non si trova più (annullato nel frattempo), nel pannello di rete parte la
   rilettura del percorso della pratica a video. Lo presidia lo spec (5-bis): in-app è un
   controllo a campione, non un obbligo.

### 21.6 Esiti dei test

`src/pratiche`, `src/vendite`, `src/core`, `src/router`, `src/stores`: 183 file, 1222 test verdi
(2026-12-08); eslint e oxlint verdi sui file del gruppo; build verde. ⚠️ Il tree aveva in corso il
gruppo 3 (§20) e il lavoro di un'altra sessione sulle date di consegna delle vendite: i verdi
valgono con quelli.

### 21.7 Verifica (`/verifica`, 2026-12-08)

* **Corretto: il percorso non si rileggeva al rientro con un link che non apre una pratica** (D18).
  Un link che arriva salta `alRientro` (vale come rinfresco), ma il gestore della lente
  (`?tipo_prestazione_id=`, la tessera della home) ricaricava la lista e non il percorso; lo
  stesso il solo `?flusso_id=` che il backend non trova. Tornando dalla home il percorso a video
  restava quello di prima. Ora lo rileggono quei due gestori (`rileggiPercorso`, la stessa
  funzione di `alRientro`). Presidio: `PraticheDashboard.spec.js` 5-bis, rosso col codice di
  prima.

## 22. Chiusura (2026-12-08)

* Collaudi in-app dei gruppi 3 e 4 superati da Tid il 2026-12-08, senza rilievi (§20.5, §21.5).
* Suite vitest **intera**, una volta alla chiusura (AGENTS §Workflow Safety): 262 file, 1677 test
  verdi.
* §8 fatto giro per giro: frontend-standards §Content Tabs, catalogo BB (con la voce di
  `apriSchedaDellaRotta`, che alla chiusura nomina anche `PARAMETRI_DI_PRESENTAZIONE`, D19),
  indice rigenerato, il brief dello split.
* **Residui**: nessuno. Tutte le pagine del §11.5 hanno il flag, nessuna vista legge la query a
  mano. Una rotta nuova nasce senza flag e la decide chi la aggiunge (frontend-standards §Content
  Tabs, criterio di D2).
