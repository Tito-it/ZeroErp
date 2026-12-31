# Brief FE — L'interfaccia del negozio dell'area clienti

## ⏭️ Chi riparte — aggiornato al 2026-12-30

**Riparte: dal piano di sviluppo, [brief-negozio-area-clienti](brief-negozio-area-clienti.md).** L'ordine del lavoro, il contratto col DB e chi riparte stanno di
là. Questo brief tiene l'interfaccia: principi, navigazione, schermi, decisioni D-FE-1 … D-FE-6, approvate con la bozza
a video (Tid, 2026-12-27). La base (fase 1) è costruita (2026-12-29), tranne la prova
su un telefono.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | Le decisioni D-FE-1 … D-FE-6, prese come proposte (Tid, 2026-12-27) | §6 | — |
| 2 | ✅ | Il riscontro della sessione DB sulle cinque richieste (2026-12-27) | §5.1 | — |
| 3 | Tid | Fase 1, costruita e rivista (`/verifica`) il 2026-12-29: la prova del vetro su un telefono economico (D-FE-6) | §4 | — |
| 4 | team BE/FE | Fase 2: ✅ catalogo e scheda (2026-12-30). Restano le immagini (R-3 del piano) e le pagine dell'operatore | §4 | R-3 |
| 5 | ✅ | Fase 3: il carrello e la conferma (2026-12-30) | §4 | — |
| 6 | team BE/FE | Fase 4: ✅ gli ordini, la richiesta del prezzo, il privato (2026-12-30). Anche la pagina dell'operatore che risponde. Resta la scelta del documento | §4 | —. La scelta del documento: D-M6 |
| 7 | chi chiude | Standard FE e catalogo BB aggiornati, collaudo a video, archiviazione | §4 | 3 … 6 |

**Decisioni aperte di Tid:** nessuna. Il 2026-12-29 Tid ha approvato i tredici schermi nuovi e deciso D-S1 e D-S2
([piano](brief-negozio-area-clienti.md) §5.1) e D-S3 ([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1).
**Da committare:** le decisioni del 2026-12-29.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-27, su richiesta di Tid.
> **A chi:** Tid; il team BE/FE; la sessione DB per il §5.1.
> **Che cos'è:** il piano di costruzione dell'interfaccia. Il modello del negozio e le sue decisioni
> (D-N1 … D-N17, S-1 … S-10) stanno nell'[analisi](analisi-negozio-area-clienti.md) e qui non si ricopiano.
> **La bozza a video:** <https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM> (privata di Tid): quattro schermi con
> dati di prova. È un disegno, non codice del progetto: i calcoli che contiene non si portano nel frontend (§3).
> **La copia nel repo (2026-12-28):** i sorgenti dei quattro schermi stanno in
> [allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md), dove è scritto quale versione è.
>
> **Brief vicini verificati (2026-12-27):**
>
> - [brief-negozio-area-clienti](brief-negozio-area-clienti.md): il piano comune, nato da questo e dall'analisi;
> - [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md): la madre. Per il frontend dice «una
>   pagina» (§6) e non descrive l'interfaccia. Questo brief porta ciò che là non c'è: gli schermi, le richieste
>   che l'interfaccia fa al DB e al BE, le decisioni sul frontend. Aperto come brief a parte su richiesta di Tid;
> - [analisi-modello-area-clienti](analisi-modello-area-clienti.md): gli accessi. Di lì vengono M-2 (il documento
>   scelto all'ordine) e M-3 (una porta sola), che l'interfaccia applica;
> - [sviluppo-multi-face-da-completare](../work-done/2026/sviluppo-multi-face-da-completare.md): archiviato il 2026-12-29. Le
>   rotte del §5.2 sono le prime API di dominio del portale; le fatture del cliente vengono dopo
>   ([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1);
> - [layout-menu-navigazione](frontend/layout-menu-navigazione.md): il layout dell'operatore. Non parla dell'area
>   clienti.
>
> **Guide verificate:** `scripts/guide_coinvolte.py` sui file di `frontend/src/portale`, `frontend/src/shop` e
> sul layout non restituisce guide. Per `catalogo.articoli` ne restituisce sette (liste, kit, commesse,
> preventivi, IVA di riga, unità di misura, obsoleto): **non lette in questo giro**, che non costruisce niente.
> Si leggono all'apertura della fase 2.
> **Fase 1, 2026-12-29:** [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §7.3 (scelta della
> veste al login, «Entra per un altro soggetto» nella scheda dell'utente): **coerente**.

---

## 1. Che cosa è deciso (Tid, 2026-12-27)

- La proposta a video piace e si prende come base.
- Il negozio vale anche per il **privato**, cioè il cliente iscritto che non è legato a un'azienda. Non è
  un'interfaccia a parte: sono tre differenze dentro la stessa (§2.4).
- Prima si scrive il piano, poi si costruisce. La base parte dopo il primo blocco della gestione operativa.
- Le sei decisioni sul frontend (§6) sono prese come proposte.
- Le richieste al DB (§5.1) passano subito alla sessione DB, per un riscontro col brief del negozio che sta
  scrivendo: il lotto DB della fase 1 può partire prima della base del frontend.

## 2. L'interfaccia

### 2.1 I principi

1. **Il telefono è la base.** Ogni schermo si disegna a 390 px e si allarga. Lo schermo largo riusa gli stessi
   contenuti e cambia solo la navigazione.
2. **Il contenuto sta su superfici piene.** Il vetro (sfocatura dello sfondo) sta solo sulla cromatura che
   galleggia sopra il contenuto: barra in alto, barra di navigazione, barra d'acquisto. Un prezzo non si legge
   mai su uno sfondo che cambia.
3. **Ogni bersaglio da toccare misura almeno 44 px.**
4. **Il frontend non calcola niente.** Prezzo, IVA, totali e «ordinabile» arrivano dal backend.

### 2.2 La navigazione

| Larghezza | Navigazione | Categorie |
| --- | --- | --- |
| sotto `BREAKPOINTS.MOBILE` e tablet | barra in basso a cinque voci: Catalogo, Ordini, Carrello, Fatture, Profilo. «Fatture» è chiesta da Tid il 2026-12-29; nel codice entra con le sue pagine | pillole che scorrono in orizzontale |
| da `BREAKPOINTS.TABLET` in su | le stesse voci nella barra in alto | colonna a sinistra |

Il menu laterale dell'operatore qui non c'è: il cliente ha poche destinazioni, e il carrello resta sempre a
video col numero delle righe.

La barra in alto è parente di quella dell'operatore: logo, il benvenuto col nome del soggetto attivo (Tid, 2026-12-30: non più «Stai ordinando per»), utente. Il
soggetto attivo è la **veste** della sessione: cambiarlo è il cambio di veste che esiste già
(`cambiaVesteDiSessione`), non un parametro delle chiamate. Chi ha una veste sola non vede il selettore.

**L'ingresso: il soggetto, poi il cliente** (Tid, 2026-12-27). Un **cliente** è una fornitura: ha una sola utility e
un solo conto. Lo stesso soggetto può averne più d'uno: gas e commercio, oppure due contatori del gas, che sono due
clienti diversi.

| Passo | Quando si vede | Stato |
| --- | --- | --- |
| 1. **Per chi entri?** Il soggetto, cioè la veste | la persona ha più vesti sulla porta dell'azienda | **c'è**: `LoginView`, dopo la password e l'eventuale codice. Da portare nella grafica dell'area clienti |
| 2. **Per quale fornitura?** Il cliente (D-N9) | il soggetto ha più clienti con un'utility che ha il negozio | **manca**, nella bozza e nel codice. Viene dopo il passo 1, a sessione aperta: prima i clienti del soggetto non si leggono |

- Con una scelta sola il passo si salta: chi ha un cliente solo entra dritto nel catalogo.
- La voce del passo 2 mostra l'utility, e l'indirizzo della fornitura quando due clienti hanno la stessa: «Gas, via
  Roma 1» e «Gas, via Milano 5».
- La barra in alto dà il benvenuto al soggetto, e mostra il cliente scelto se ce n'è più d'uno. Ognuno si cambia da lì, se ce n'è più
  d'uno. Cambiare soggetto apre una sessione nuova e ripropone il cliente; cambiare cliente no.
- Il **conto** non si mostra: è quello del cliente scelto.
- Cambiando cliente cambiano catalogo, prezzi e **carrello**: ogni cliente ha il suo. Quello lasciato resta dov'era.
- «I miei ordini» li mostra tutti, col cliente accanto (proposta della sessione DB).
- Un soggetto senza nessun cliente col negozio vede uno stato vuoto che lo dice, non un catalogo vuoto.

### 2.3 Gli schermi

| Schermo | Bozza | Che cosa mostra |
| --- | --- | --- |
| Scelta del soggetto e del cliente | soggetto costruito (`SceltaVeste`); cliente disegnato (2026-12-29) | i due passi dell'ingresso (§2.2) |
| Catalogo | disegnato (telefono e largo) | ricerca, categorie, griglia: immagine, codice, nome, prezzo, «+». Senza prezzo: «Chiedi il prezzo» (D-N3) |
| Scheda articolo | disegnato | immagini, «Il tuo prezzo», quantità, descrizione, barra d'acquisto fissa |
| Carrello | disegnato; gli stati della riga il 2026-12-29 | righe con quantità, consegna scelta fra gli indirizzi che il cliente ha già (D-N16), riepilogo, «Conferma ordine» con la nota di D-N4. Gli stati della riga di D-N13: in attesa del prezzo, prezzo ricevuto con la scadenza, prezzo scaduto. Con una riga in attesa o scaduta non si conferma |
| Ordine confermato | disegnato (2026-12-29) | il numero dell'ordine, e l'avviso che la conferma arriva per mail (D-N14). Nessun download qui; dal 2026-12-30 il PDF si scarica dal dettaglio dell'ordine, dopo R-14 |
| I miei ordini | disegnato, elenco e dettaglio (2026-12-29) | elenco e dettaglio in sola lettura |
| Profilo | costruito senza disegno (2026-12-30) | nome ed email. Le forniture, con consegna abituale e fatturazione, dopo R-11 ([piano](brief-negozio-area-clienti.md) §14.12) |
| Fatture, dettaglio, da pagare | disegnato e approvato (2026-12-29) | [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1 |
| Richiesta del prezzo | negli stati della riga del carrello | aspetta la fase 5 del negozio |
| Stati vuoti ed errori | disegnato (2026-12-29) | catalogo senza risultati, carrello vuoto, articolo non più vendibile |

**Le pagine dell'operatore**, che la bozza non ha. Stanno nell'ERP, nel layout e con gli standard di sempre, non
nell'area clienti:

| Pagina | Lotto del negozio |
| --- | --- |
| «Vendibile» per azienda e in generale, con le categorie del negozio, più d'una per articolo, e il loro elenco (D-N17) | 1 |
| Immagini e descrizioni dell'articolo | 1 |
| Import: caricamento, anteprima, conferma (D-N8); le righe «da contratto» elencate e non applicate (D-N12) | 2 |
| Le richieste di prezzo e la risposta, con la scadenza (D-N13) | 5 |

### 2.4 Il privato

| Che cosa | Azienda | Privato |
| --- | --- | --- |
| Intestazione | «Benvenuto» + il soggetto, e il cliente se ne ha più d'uno | «Benvenuto» + il nome della persona, e il cliente se ne ha più d'uno |
| Prezzi | IVA esclusa, IVA nel riepilogo | IVA inclusa, «di cui IVA» nel riepilogo (D-FE-4) |
| Documento nel carrello | riga fissa «Fattura» | scelta Ricevuta / Fattura (M-2) |

⚠️ Il prezzo unitario con IVA, moltiplicato per la quantità, può differire di centesimi dal totale. Il totale si
mostra come arriva dal riepilogo del backend, mai come somma dei prezzi a video.

⚠️ La scelta del documento non si costruisce finché la seconda metà di D-M6 è aperta: le ricevute sono fuori
dal pilota.

## 3. Da dove si parte nel frontend

Letto dal codice il 2026-12-27. ⚠️ Il primo punto è superato dal 2026-12-29: la fase 1 (§4) è costruita.

- Le rotte `/portale` sono figlie di `AppLayout`, il layout dell'operatore: `portale-home` e il catch-all
  mostrano `PlaceholderView`, `portale/profile` mostra `ProfileView`. Un layout dell'area clienti non c'è.
- `frontend/src/shop/` contiene la sola attivazione dei link già emessi. Il namespace `SHOP` non apre nessuna
  veste dal 2026-12-04.
- Il tema parte scuro (`:root` scuro, `:root:not(.p-dark)` chiaro) e ogni `--app-*` ha i due valori.
- Presìdi che il negozio deve passare: `guard:token-tema` (`--p-*` solo in `theme.css`), `guard:media-soglie`
  (le sole soglie di `BREAKPOINTS`), `guard:pinia` (store con dati dell'utente `userScoped`),
  `guard:confini-domini`.
- ⛔ La bozza calcola totali e IVA in JavaScript e scrive i colori nei tag: è un disegno. Nel frontend i numeri
  arrivano dal backend e i colori da `theme.css`.

## 4. Il piano

> Le fasi 2, 3 e 4 si costruiscono **insieme**, nel giro BE/FE 1 di [brief-negozio-area-clienti](brief-negozio-area-clienti.md) §5: dal DB arriva tutta la vendita in una
> volta. L'import va nel giro 2 (§6 di là). Le spunte degli schermi restano qui.

Prima di ogni fase si legge **per intero** l'[indice dei BB frontend](../frontend/indice-building-block-frontend.md).
In questo giro è stato solo cercato per parola: candidati al riuso `useUiStore`, `listVestiDiSessione` /
`cambiaVesteDiSessione`, `nomeDellaVeste`, `formatQuantita`.

- **Fase 0 — Le decisioni** (Tid)
  - [x] La bozza approvata nelle linee — 2026-12-27
  - [x] D-FE-1 … D-FE-6 — 2026-12-27 (§6)
- **Fase 1 — La base dell'area clienti.** Non aspetta il DB.
  - [x] Il layout dell'area clienti, con la barra in alto e la navigazione nelle due forme (D-FE-2): `AreaClientiLayout`,
    `AreaClientiNav`. Il numero sul carrello arriva col carrello (fase 3)
  - [x] I token del negozio in `theme.css`, chiaro e scuro: superfici, vetro, raggi (D-FE-3, D-FE-5)
  - [x] Le rotte `/portale` spostate sotto il layout nuovo; `ProfileView` dentro. Catalogo, Ordini e Carrello sono
    segnaposto. Il fornitore vede il solo Profilo, che è la sua pagina d'ingresso
  - [x] La scelta del soggetto all'ingresso nella grafica nuova (`SceltaVeste`), e il selettore del soggetto attivo, sul
    cambio di veste esistente: il nome in alto apre la scheda dell'utente, dove stanno le voci «Entra per»
  - [x] La radice i18n: `portale.area` per l'area; `portale.negozio` nasce col primo schermo del negozio
  - [x] `frontend-standards` con la sezione dell'area clienti, e l'eccezione dell'accento verde scritta accanto
    alla regola «i pulsanti di azione sono blu» (D-FE-5); catalogo BB e indice rigenerato
  - [ ] La prova del vetro su un telefono economico (D-FE-6). Provato solo in Chromium, a 390, 1024 e 1360 px, nei due
    temi, con dati finti. Le correzioni della revisione (colori al passaggio del mouse, spazio in fondo per il
    fornitore) non sono state guardate a video
- **Fase 2 — Il catalogo e la scheda.** Aspetta la fase 1 del negozio (DB, poi BE) e le richieste del §5.
  - [x] La scelta del cliente all'ingresso e il suo selettore in alto (§2.2)
  - [x] La griglia con ricerca, categorie e paginazione
  - [ ] La scheda articolo: fatta, senza le immagini (R-3 del piano)
  - [x] Gli stati vuoti
  - [ ] Le pagine dell'operatore: «vendibile», immagini e descrizioni (§2.3)
- **Fase 3 — Il carrello e la conferma.** Aspetta la fase 3 del negozio.
  - [x] Il «+» del catalogo e la barra d'acquisto della scheda
  - [x] Il carrello col riepilogo dal backend
  - [x] La scelta dell'indirizzo di consegna (D-N16)
  - [x] La conferma, e lo schermo dell'ordine confermato con l'avviso della mail (D-N14)
- **Fase 4 — Il resto**
  - [x] I miei ordini
  - [x] La richiesta del prezzo, gli stati della riga nel carrello e la pagina dell'operatore che risponde (D-N13; fase 5
    del negozio)
  - [ ] La pagina dell'operatore per l'import (fase 2 del negozio): può venire prima, non dipende dalle altre voci
  - [ ] Il privato: prezzi IVA inclusa, e la scelta del documento quando D-M6 è chiusa
- **Fase 5 — Chiusura**
  - [ ] Collaudo a video su telefono vero, non solo a finestra stretta
  - [ ] Archiviazione in `work-done/`

## 5. Le richieste

### 5.1 Al team DB

L'interfaccia chiede cose che l'[analisi](analisi-negozio-area-clienti.md) §6 non elencava. Sono lette dalla
struttura di `catalogo.articoli` nella doc del DB.

⚠️ La colonna «Che cosa c'è oggi» guardava la sola tabella degli articoli: per R-FE-2 e R-FE-5 la corregge il
riscontro qui sotto.

| # | Che cosa serve | Perché | Che cosa c'è oggi |
| --- | --- | --- | --- |
| R-FE-1 | Le **immagini** dell'articolo: più d'una, con un ordine e una principale | catalogo e scheda le mostrano | nessuna colonna e nessuna tabella |
| R-FE-2 | Una **descrizione estesa** per il cliente | la scheda articolo | `descrizione` a 150 caratteri, `descrizione_breve` a 80 |
| R-FE-3 | La porta di lettura del prezzo restituisce **imponibile, aliquota e prezzo con IVA** | il privato legge il prezzo con IVA (D-FE-4); il frontend non calcola | la porta è da costruire (S-1) |
| R-FE-4 | Quale colonna è la **categoria** del negozio | le pillole e la colonna delle categorie | `gruppo_voce_id`, `tipo_voce_id`: nessuna è dichiarata «categoria per il cliente» |
| R-FE-5 | L'unità e le regole della **quantità** ordinabile (decimali, multipli, confezione) | il selettore della quantità | `uom_id`; multipli e confezione non ci sono. La riga «Confezione» della bozza è inventata |

**Riscontro della sessione DB, 2026-12-27.** Il ragionamento è nell'[analisi](analisi-negozio-area-clienti.md) §10.

| # | Esito | Lotto |
| --- | --- | --- |
| R-FE-1 | **accolta**: una tabella nuova, comune a tutte le aziende (D-N15) | 1 |
| R-FE-2 | **la sede c'è già**: `vendite.articoli_descrizioni_aggiuntive`, più testi ordinati da 255 caratteri, comuni a tutte le aziende (D-N15). Va esposta; se i 255 caratteri bastano lo dice il brief del lotto | 1 |
| R-FE-3 | **accolta**: imponibile, aliquota e prezzo con IVA dalla porta del prezzo. ⛔ Il backend non chiama il risolutore IVA dalla sessione del cliente: darebbe l'aliquota ordinaria a chi ha un titolo, senza errore (S-9) | 1 |
| R-FE-4 | **accolta**: un elenco del negozio, separato da gruppo e tipologia; un articolo può stare in più categorie (D-N17). Senza filtro compare una volta sola | 1 |
| R-FE-5 | **c'è già**: `catalogo.articoli_uom_operativa` (unità di vendita, fattore della confezione, passo, decimali, solo interi). Va esposta. La riga «Confezione» della bozza può quindi mostrare un dato vero | 1 |

### 5.2 Al backend

Le funzioni del DB dietro ogni rotta, con le risposte, sono nel contratto: [brief-negozio-area-clienti](brief-negozio-area-clienti.md) §4.

Sotto `PortaleAPIView`. Il conto non arriva mai dalla richiesta: lo dà il cliente scelto, controllato contro la veste (S-1, D-N9).

| Rotta | Fase |
| --- | --- |
| i clienti del soggetto col negozio: utility e indirizzo della fornitura. Le altre rotte prendono il cliente scelto, e quello fuori dal perimetro della veste è rifiutato | 2 |
| elenco del catalogo: paginato, con ricerca e categoria; ogni voce col prezzo o con «senza prezzo» | 2 |
| elenco delle categorie | 2 |
| scheda dell'articolo, con le immagini | 2 |
| il servizio delle immagini | 2 |
| carrello: leggere, aggiungere, cambiare quantità, togliere; riepilogo con IVA e totali | 3 |
| gli indirizzi di consegna del cliente, in sola lettura (D-N16) | 3 |
| conferma del carrello, che restituisce l'ordine; il PDF parte per mail (D-N14; chi stampa e chi spedisce lo dice il brief del lotto, S-10) | 3 |
| i miei ordini | 4 |

## 6. Le decisioni di Tid — 2026-12-27

Prese tutte come proposte dalla sessione BE/FE.

| # | Domanda | Decisione |
| --- | --- | --- |
| D-FE-1 | Dove sta il codice del negozio | In `portale/negozio/`: per M-3 il negozio è una funzione dell'area clienti, e le rotte sono `/portale/…`. `shop/` resta ai link già emessi |
| D-FE-2 | Il layout | Un layout a parte per l'area clienti, non una variante di `AppLayout`. Serve tutta l'area (cliente e fornitore): le voci le decide la veste |
| D-FE-3 | Chiaro o scuro | L'area clienti parte chiara, con lo scuro disponibile. L'operatore resta com'è |
| D-FE-4 | I prezzi del privato | IVA inclusa. È una regola nuova rispetto all'analisi del negozio, e chiede R-FE-3 |
| D-FE-5 | Il colore d'accento | Il verde del logo, **per la sola area clienti**. È un'eccezione alla decisione del 2026-08-27 («i pulsanti di azione sono blu»), che per l'operatore resta: si scrive in `frontend-standards` nella fase 1 |
| D-FE-6 | Il vetro | Solo sulla cromatura, con la superficie piena dove il browser non ha la sfocatura. Si prova su un telefono economico prima di chiudere la fase 1: se lo scorrimento ne soffre, si spegne |

### 6.1 Il vetro provato sull'ERP dell'operatore, e tolto (2026-12-27)

Vicolo cieco, da non riprovare. Su richiesta di Tid il vetro è stato provato sull'intestazione dei drawer e sui
menu a tendina dell'operatore, dietro una classe su `<html>`. Tid l'ha visto nei due temi e l'ha fatto togliere:
nel codice non resta niente.

- **Sotto non c'è materia.** Dietro l'intestazione di un drawer c'è la barra in alto, dietro un menu una tabella
  di testo: sfocati danno un grigio. Barra in alto e menu laterale non hanno niente che scorra sotto.
- **Sullo scuro** una superficie scura semitrasparente non si distingue da quella piena: serve un velo chiaro.
- **Il velo di PrimeVue non si alleggerisce con `background`**: la sua animazione resta attiva finché il drawer è
  aperto e vince. Il colore si cambia dalla variabile `--px-mask-background`.
- **Nei menu la sfocatura va su `::before`**: un elemento con `backdrop-filter` chiude lo sfondo ai figli, e il
  sottomenu resta trasparente senza sfocatura.

Gli ultimi tre punti valgono anche per il negozio (D-FE-6).

## 7. Che cosa non si fa

- Nessuna dipendenza npm nuova: griglia, selettore della quantità e barre si scrivono con ciò che c'è.
- Niente pagamento online, resi, multilingua: fuori dal perimetro del negozio.
- La disponibilità a magazzino non si mostra: il modello del negozio non la prevede.

---
{% include-markdown "signature-core.md" %}
