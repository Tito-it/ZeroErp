# Brief FE — L'interfaccia del negozio dell'area clienti

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: la sessione DB, col riscontro delle cinque richieste del §5.1** sul brief del negozio che sta
scrivendo (riga 2). Nessun codice è scritto. La bozza a video e le sei decisioni del §6 sono approvate (Tid,
2026-12-27); la costruzione parte dopo il passo 1 della [roadmap](a-roadmap-2026.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | Le decisioni D-FE-1 … D-FE-6, prese come proposte (Tid, 2026-12-27) | §6 | — |
| 2 | sessione DB | Il riscontro delle cinque richieste sul brief DB del negozio, e l'esito scritto qui | §5.1 | — |
| 3 | team BE/FE | Fase 1: la base dell'area clienti (layout, navigazione, token) | §4 | il via di Tid |
| 4 | team BE/FE | Fase 2: il catalogo e la scheda articolo | §4 | 3; la fase 1 del negozio lato DB e BE |
| 5 | team BE/FE | Fase 3: il carrello e la conferma | §4 | 4; la fase 3 del negozio lato DB e BE |
| 6 | team BE/FE | Fase 4: gli ordini, la richiesta del prezzo, il privato | §4 | 5; le fasi 5 del negozio e D-M6 |
| 7 | chi chiude | Standard FE e catalogo BB aggiornati, collaudo a video, archiviazione | §4 | 3 … 6 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo brief e il rimando aggiunto in `analisi-negozio-area-clienti.md` §0.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-27, su richiesta di Tid.
> **A chi:** Tid; il team BE/FE; la sessione DB per il §5.1.
> **Che cos'è:** il piano di costruzione dell'interfaccia. Il modello del negozio e le sue decisioni
> (D-N1 … D-N8, S-1 … S-8) stanno nell'[analisi](analisi-negozio-area-clienti.md) e qui non si ricopiano.
> **La bozza a video:** <https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM> (privata di Tid): quattro schermi con
> dati di prova. È un disegno, non codice del progetto: i calcoli che contiene non si portano nel frontend (§3).
>
> **Brief vicini verificati (2026-12-27):**
>
> - [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md): la madre. Per il frontend dice «una
>   pagina» (§6) e non descrive l'interfaccia. Questo brief porta ciò che là non c'è: gli schermi, le richieste
>   che l'interfaccia fa al DB e al BE, le decisioni sul frontend. Aperto come brief a parte su richiesta di Tid;
> - [analisi-modello-area-clienti](analisi-modello-area-clienti.md): gli accessi. Di lì vengono M-2 (il documento
>   scelto all'ordine) e M-3 (una porta sola), che l'interfaccia applica;
> - [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md): le API di dominio del portale. Le
>   rotte del §5.2 sono le prime;
> - [layout-menu-navigazione](frontend/layout-menu-navigazione.md): il layout dell'operatore. Non parla dell'area
>   clienti.
>
> **Guide verificate:** `scripts/guide_coinvolte.py` sui file di `frontend/src/portale`, `frontend/src/shop` e
> sul layout non restituisce guide. Per `catalogo.articoli` ne restituisce sette (liste, kit, commesse,
> preventivi, IVA di riga, unità di misura, obsoleto): **non lette in questo giro**, che non costruisce niente.
> Si leggono all'apertura della fase 2, con [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md).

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
| sotto `BREAKPOINTS.MOBILE` e tablet | barra in basso a quattro voci: Catalogo, Ordini, Carrello, Profilo | pillole che scorrono in orizzontale |
| da `BREAKPOINTS.TABLET` in su | le stesse voci nella barra in alto | colonna a sinistra |

Il menu laterale dell'operatore qui non c'è: il cliente ha poche destinazioni, e il carrello resta sempre a
video col numero delle righe.

La barra in alto è parente di quella dell'operatore: logo, il cliente attivo («Stai ordinando per»), utente. Il
cliente attivo è la **veste** della sessione: cambiarlo è il cambio di veste che esiste già
(`cambiaVesteDiSessione`), non un parametro delle chiamate. Chi ha una veste sola non vede il selettore.

### 2.3 Gli schermi

| Schermo | Bozza | Che cosa mostra |
| --- | --- | --- |
| Catalogo | disegnato (telefono e largo) | ricerca, categorie, griglia: immagine, codice, nome, prezzo, «+». Senza prezzo: «Chiedi il prezzo» (D-N3) |
| Scheda articolo | disegnato | immagini, «Il tuo prezzo», quantità, descrizione, barra d'acquisto fissa |
| Carrello | disegnato | righe con quantità, consegna, riepilogo, «Conferma ordine» con la nota di D-N4 |
| Ordine confermato | da disegnare | il numero dell'ordine e il PDF della conferma |
| I miei ordini | da disegnare | elenco e dettaglio in sola lettura |
| Profilo | da disegnare | esiste `ProfileView`: va portata nel layout nuovo |
| Richiesta del prezzo | da disegnare | aspetta la fase 5 del negozio |
| Stati vuoti ed errori | da disegnare | catalogo senza risultati, carrello vuoto, articolo non più vendibile |

### 2.4 Il privato

| Che cosa | Azienda | Privato |
| --- | --- | --- |
| Intestazione | «Stai ordinando per» + il cliente | il nome della persona |
| Prezzi | IVA esclusa, IVA nel riepilogo | IVA inclusa, «di cui IVA» nel riepilogo (D-FE-4) |
| Documento nel carrello | riga fissa «Fattura» | scelta Ricevuta / Fattura (M-2) |

⚠️ La scelta del documento non si costruisce finché la seconda metà di D-M6 è aperta: le ricevute sono fuori
dal pilota.

## 3. Da dove si parte nel frontend

Letto dal codice il 2026-12-27.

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

Prima di ogni fase si legge **per intero** l'[indice dei BB frontend](../frontend/indice-building-block-frontend.md).
In questo giro è stato solo cercato per parola: candidati al riuso `useUiStore`, `listVestiDiSessione` /
`cambiaVesteDiSessione`, `nomeDellaVeste`, `formatQuantita`.

- **Fase 0 — Le decisioni** (Tid)
  - [x] La bozza approvata nelle linee — 2026-12-27
  - [x] D-FE-1 … D-FE-6 — 2026-12-27 (§6)
- **Fase 1 — La base dell'area clienti.** Non aspetta il DB.
  - [ ] Il layout dell'area clienti, con la barra in alto e la navigazione nelle due forme (D-FE-2)
  - [ ] I token del negozio in `theme.css`, chiaro e scuro: superfici, vetro, raggi (D-FE-3, D-FE-5)
  - [ ] Le rotte `/portale` spostate sotto il layout nuovo; `ProfileView` dentro
  - [ ] Il selettore del cliente attivo, sul cambio di veste esistente
  - [ ] La radice i18n del negozio
  - [ ] `frontend-standards` con la sezione dell'area clienti, e l'eccezione dell'accento verde scritta accanto
    alla regola «i pulsanti di azione sono blu» (D-FE-5); catalogo BB e indice rigenerato
  - [ ] La prova del vetro su un telefono economico (D-FE-6)
- **Fase 2 — Il catalogo e la scheda.** Aspetta la fase 1 del negozio (DB, poi BE) e le richieste del §5.
  - [ ] La griglia con ricerca, categorie e paginazione
  - [ ] La scheda articolo, con le immagini
  - [ ] Gli stati vuoti
- **Fase 3 — Il carrello e la conferma.** Aspetta la fase 3 del negozio.
  - [ ] Il «+» del catalogo e la barra d'acquisto della scheda
  - [ ] Il carrello col riepilogo dal backend
  - [ ] La conferma, e lo schermo dell'ordine confermato col PDF
- **Fase 4 — Il resto**
  - [ ] I miei ordini
  - [ ] La richiesta del prezzo (fase 5 del negozio)
  - [ ] Il privato: prezzi IVA inclusa, e la scelta del documento quando D-M6 è chiusa
- **Fase 5 — Chiusura**
  - [ ] Collaudo a video su telefono vero, non solo a finestra stretta
  - [ ] Archiviazione in `work-done/`

## 5. Le richieste

### 5.1 Al team DB

L'interfaccia chiede cose che l'[analisi](analisi-negozio-area-clienti.md) §6 non elenca. Sono lette dalla
struttura di `catalogo.articoli` nella doc del DB.

| # | Che cosa serve | Perché | Che cosa c'è oggi |
| --- | --- | --- | --- |
| R-FE-1 | Le **immagini** dell'articolo: più d'una, con un ordine e una principale | catalogo e scheda le mostrano | nessuna colonna e nessuna tabella |
| R-FE-2 | Una **descrizione estesa** per il cliente | la scheda articolo | `descrizione` a 150 caratteri, `descrizione_breve` a 80 |
| R-FE-3 | La porta di lettura del prezzo restituisce **imponibile, aliquota e prezzo con IVA** | il privato legge il prezzo con IVA (D-FE-4); il frontend non calcola | la porta è da costruire (S-1) |
| R-FE-4 | Quale colonna è la **categoria** del negozio | le pillole e la colonna delle categorie | `gruppo_voce_id`, `tipo_voce_id`: nessuna è dichiarata «categoria per il cliente» |
| R-FE-5 | L'unità e le regole della **quantità** ordinabile (decimali, multipli, confezione) | il selettore della quantità | `uom_id`; multipli e confezione non ci sono. La riga «Confezione» della bozza è inventata |

La sessione DB decide dove stanno (R-FE-1, R-FE-2 e R-FE-4 somigliano a «vendibile» di D-N2: dati del negozio,
forse per azienda) e le porta nel suo lotto.

**Riscontro della sessione DB:** da fare (Tid lo chiede il 2026-12-27). L'esito di ciascuna richiesta si scrive
qui: accolta e in quale lotto, cambiata, oppure rifiutata e perché.

### 5.2 Al backend

Sotto `PortaleAPIView`. Il conto non arriva mai dalla richiesta: lo dà la veste (S-1).

| Rotta | Fase |
| --- | --- |
| elenco del catalogo: paginato, con ricerca e categoria; ogni voce col prezzo o con «senza prezzo» | 2 |
| elenco delle categorie | 2 |
| scheda dell'articolo, con le immagini | 2 |
| il servizio delle immagini | 2 |
| carrello: leggere, aggiungere, cambiare quantità, togliere; riepilogo con IVA e totali | 3 |
| conferma del carrello, che restituisce l'ordine e il PDF | 3 |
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
