# Brief — Il negozio dell'area clienti: il piano di sviluppo

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: la sessione DB, col giro DB 1 (riga 3).** Tid ha dato il via il 2026-12-29, insieme a D-S1 e D-S2 (§5.1) e
all'approvazione degli schermi. A Tid resta la prova della base su un telefono vero (riga 2), che non ferma il DB. Le sei
proposte del §7 sono approvate (Tid, 2026-12-27). La base del frontend è costruita e rivista (2026-12-29).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ | Le proposte Q-1 … Q-6, approvate (Tid, 2026-12-27) | §7 | — |
| 0-bis | ✅ sessione DB | La revisione dello schema `shop` com'è oggi: pagine `manual/` e guida riallineate (2026-12-28) | §10 | — |
| 0-ter | ✅ Tid | L'apply di `20261227-67` (i `COMMENT`), i pgTAP verdi, la doc rigenerata (2026-12-28) | §10.1 | — |
| 1 | ✅ Tid | Il via alla base del frontend e al giro DB 1 (2026-12-29) | — | — |
| 2 | Tid | La base dell'area clienti è costruita (2026-12-29): manca la prova del vetro su un telefono economico (D-FE-6) | §5.1 | — |
| 2-bis | ✅ Tid | I nove schermi approvati, D-S1 e D-S2 decise (2026-12-29). Le fatture sono un lavoro a parte, in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1 | §5.1 | — |
| 3 | sessione DB | Giro DB 1: tutta la vendita, dal catalogo alla richiesta del prezzo. Con le richieste del §9, già note | §3, §9 | — |
| 4 | Tid | `/verifica-db`, l'apply, i pgTAP, la doc rigenerata | §3 | 3 |
| 5 | team BE/FE | Giro BE/FE 1: tutte le rotte e gli schermi della vendita | §5 | 2, 4 |
| 6 | sessione DB | Giro DB 2: import, codici esterni, esportazione. Va in parallelo alla riga 5 | §6 | 4; un file di esempio del gestionale |
| 7 | team BE/FE | Giro BE/FE 2: la pagina dell'import e l'esportazione | §6 | 5, 6 |
| 8 | sessione DB | Il giro di ritorno: tutte le richieste nate nelle righe 5 e 7, insieme | §2 | 7 |
| 9 | Tid | Il collaudo a video, su telefono vero | §8 | 8 |
| 10 | chi chiude | Guide, archiviazione di questo brief, dell'analisi e del brief dell'interfaccia | §8 | 9 |

**Decisioni aperte di Tid:** nessuna. Per il giro DB 2 manca un file vero del gestionale di origine.
**Da committare:** le decisioni del 2026-12-29, in questo brief, in quello dell'interfaccia, in
`analisi-modello-area-clienti` e in PROJECT_CONTEXT.

> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-29
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid. **A chi:** la sessione DB e il team BE/FE.
>
> **I tre documenti del negozio, e che cosa tiene ciascuno:**
>
> - [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md): il modello, le decisioni D-N1 … D-N17, i problemi
>   S-1 … S-10 e le strade scartate. Qui si citano per numero e non si ricopiano;
> - [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md): gli schermi, la navigazione, le decisioni D-FE-1 …
>   D-FE-6;
> - **questo**: l'ordine del lavoro, il contratto fra DB e BE/FE, le prove. Per l'ordine vale questo, e sostituisce le
>   fasi del §0 dell'analisi e del §4 del brief dell'interfaccia.
>
> **Brief vicini verificati (2026-12-27):** i due qui sopra, e quelli già elencati nell'analisi (accessi, multi-face, i
> tre sull'import). [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md): la sua D-AO-7 porta
> sulla pratica le richieste «a chi può decidere» fra operatori. La richiesta del prezzo del cliente non ci passa, perché
> D-N13 la mette sulla riga del carrello.
>
> **Guide verificate:** `scripts/guide_coinvolte.py` sui venti oggetti toccati ne restituisce ventisette, più tre note di
> dominio. Gli esiti di quelle lette in questo giro sono al §8; le altre si leggono all'apertura del giro DB 1.

---

## 1. Che cosa si costruisce

Un cliente entra nell'area clienti, sceglie per chi e per quale fornitura, vede il catalogo coi suoi prezzi, riempie il
carrello e lo conferma. Nasce un ordine già confermato, e la conferma gli arriva per mail. Un operatore decide che cosa è
in vendita, risponde alle richieste di prezzo e importa i dati dal gestionale di origine.

Fuori: pagamento online, ricevute (D-M6), resi, multilingua, disponibilità a magazzino.

## 2. Come si riducono i passaggi

L'analisi prevedeva sei lotti, ciascuno prima DB e poi BE/FE: sei consegne. ZeroErp non è in produzione, e nessuno usa
un lotto a metà. Quindi:

1. **Due consegne invece di sei.** Il giro DB 1 porta tutta la vendita insieme; il giro DB 2 porta l'import, che non ha
   oggetti in comune col primo e aspetta un file di esempio.
2. **Il contratto è scritto prima** (§4). Il BE/FE prepara rotte e schermi su quelle firme mentre il DB costruisce. Chi
   scopre che una firma non va la cambia qui, prima di scrivere codice intorno.
3. **I due team non si aspettano**: la base del frontend parte subito, e il giro DB 2 va in parallelo al giro BE/FE 1.
4. **Un solo giro di ritorno.** Ciò che il BE/FE trova mancante lato DB si raccoglie nel §9 e si fa in una volta. Fa
   eccezione ciò che blocca del tutto il lavoro.
5. **Niente ponti.** Nessuna firma vecchia tenuta viva, nessuna doppia scrittura, nessuna migrazione di dati di prova: ciò
   che non va si rifà. ⛔ Restano le regole dei changeSet: uno già pushato non si modifica, si corregge con uno nuovo.
6. **Il DB dà risposte complete.** Una lettura per schermo, coi prezzi, i totali e i motivi già dentro: il BE non compone
   e non calcola, e una rotta è una chiamata.

Che cosa **non** si taglia: i pgTAP di RLS e di perimetro, la prova sullo scratch, `/verifica-db`. Un prezzo o un'IVA di un
altro cliente è un danno di classe A anche prima della produzione.

## 3. Giro DB 1 — La vendita

### 3.1 Che cosa è già provato

Prova del 2026-12-27 sullo scratch, in `ROLLBACK`: un cliente costruito, col suo listino (100, variazione −5) e un titolo
IVA, letto prima dall'operatore e poi dalla sua veste `CLIENTE`.

| Prova | Esito | Che cosa ne segue |
| --- | --- | --- |
| Prezzo letto dalla veste, con la RLS | nessun prezzo, `E_CATEGORIA_LISTINO_NON_MAPPATA` | S-1 confermato. L'errore è anche falso: il listino c'è, il cliente non lo vede |
| IVA letta dalla veste, con la RLS | il titolo sparisce, **senza errore** | S-9 confermato: classe A |
| Prezzo e IVA letti come li legge una `SECURITY DEFINER` | 95 e titolo, uguali all'operatore | la porta è una `SECURITY DEFINER`, e basta |
| Inserire l'ordine dalla veste, anche da proprietario | rifiutato: «Accesso negato per scope emittente fiscale» | ⚠️ **corregge l'analisi §5**: il cliente si ferma già alla nascita dell'ordine, per `script.trgfn_guard_emittente_scope`, e non solo al cambio di stato |

### 3.2 Il passo 0: l'ordine dal carrello, prima di tutto il resto

È il pezzo più rischioso, e va provato per primo: un prototipo del verbo sullo scratch, da carrello a ordine confermato,
con un articolo semplice e un kit. Se un altro guard ferma la veste `CLIENTE`, si scopre qui.

- **La nascita.** `script.trgfn_guard_emittente_scope` prende un ramo per la veste `CLIENTE`: passa solo **dentro una
  `SECURITY DEFINER`** e solo se l'azienda della riga è quella della veste. Fuori da una `DEFINER` il cliente resta fermo,
  e le tabelle degli ordini non prendono policy di scrittura.
- **Lo stato.** Il verbo del carrello scrive `CONFERMATO` con `script.fn_doc_scrivi_stato`, la porta comune, che accetta
  solo un verbo del proprietario. `vendite.fn_cambia_stato_ordine` **non si tocca**: un cliente che la chiama su una bozza
  dell'operatore è rifiutato come oggi. È più stretto della strada dell'analisi §5, che metteva l'eccezione dentro quel
  verbo. I controlli della conferma (righe, aliquote, prezzi autorizzati) restano nel guard di transizione, e scattano.
- **Da leggere nel passo 0:** da dove l'ordine prende `fatturazione_trigger` e il termine di pagamento quando lo crea un
  operatore, per fare lo stesso; che cosa succede se l'azienda non ha un registro per gli ordini.

### 3.3 Le tabelle

Nomi proposti; lo schema è `shop`, che oggi ha le sole ricevute.

| Oggetto | Che cosa porta | Decisione |
| --- | --- | --- |
| `anagrafiche.emittenti_fiscali_utilities.aperta_negozio` | quali utility dell'azienda hanno un negozio, accanto a `aperta_iscrizione` | D-N9 |
| `shop.articoli_vendibili` | articolo, azienda facoltativa, sì o no. La riga dell'azienda vince su quella generale. Unica per coppia, `NULLS NOT DISTINCT` | D-N2, D-N5 |
| `shop.categorie` | codice, descrizione, ordine, azienda facoltativa | D-N17, Q-1 |
| `shop.articoli_vendibili_categorie` | il legame, più d'una per riga vendibile. Un guard rifiuta la categoria di un'altra azienda | D-N17 |
| `catalogo.articoli_immagini` | il file nello storage, tipo, peso, impronta, ordine, la principale (una sola) | D-N15 |
| `vendite.articoli_descrizioni_aggiuntive` | c'è già: `descrizione` si allarga | D-N15, Q-3 |
| `shop.carrelli` | il cliente, lo stato, l'indirizzo di consegna, l'ordine nato, quando la conferma è partita. **Uno aperto per cliente** | D-N4, D-N9 |
| `shop.carrelli_righe` | articolo, unità, quantità; per la richiesta del prezzo: quando è chiesta, prezzo dato, scadenza, chi ha risposto | D-N13 |

Le immagini dell'articolo riusano i building block dell'immagine del soggetto (2026-12-29): lo storage e
`cancella_file_orfani`, `core/services/immagini.py`, `risposta_miniatura`.

Regole comuni:

- RLS su tutto `shop`: il cliente legge ciò che è del suo perimetro e **non scrive** nessuna tabella; l'operatore lavora
  sulle sue aziende. Ogni scrittura è un verbo (D-1 … D-5 del permesso nel verbo).
- Le tabelle che puntano all'articolo entrano fra le escluse di `catalogo.fn_articolo_usato`, o mettere un articolo in
  vetrina ne bloccherebbe la struttura (analisi §10.2).
- Un articolo si vede se è vendibile, attivo, non obsoleto e non è solo un componente. La regola sta in una funzione
  sola, la stessa per il catalogo, il carrello e la conferma.
- Il carrello **non fotografa il prezzo**: lo ricalcola a ogni lettura. L'unico prezzo che tiene è la risposta di un
  operatore.

### 3.4 Il freno per il cliente da verificare (D-N6)

Un motivo nuovo in `script.fn_check_ddt_emittibile`, letto con `anagrafiche.fn_soggetto_da_verificare_del_billing_account`,
la stessa sede del freno della fattura. Quella check alimenta già il guard e il pulsante, quindi al BE non serve niente
oltre al testo dell'errore. Il soggetto è quello del conto dell'ordine da cui nasce la bolla.

### 3.5 La conferma per mail (D-N14, S-10)

L'ordine nasce nella transazione del cliente; stampa e mail vengono **dopo**, da un processo per azienda che gira con
l'utente tecnico, come `draina_coda_stampa`. Il processo:

1. legge gli ordini nati da un carrello la cui conferma non è partita: è il lavoro da fare, senza una coda in più;
2. stampa col pezzo che usa già «Emetti»;
3. prepara e conferma la mail coi verbi della bozza, al contatto predefinito del cliente;
4. segna sul carrello che la conferma è partita. Se qualcosa fallisce, l'ordine resta confermato e il giro dopo riprova.

La coda dei lavori non si usa dalla sessione del cliente: `dbops.fn_accoda_lavoro` accetta solo un operatore a proprio nome
(`E_CODA_SCOPE_ALTRUI`), e aprirla sarebbe un'eccezione in più.

Lato DB: la voce in `dbops.processi`, la lettura del punto 1, il verbo del punto 4. **Da verificare nel passo 0:** se
l'utente tecnico ha l'azione `invia_email`; e che cosa fare di un cliente senza un contatto di posta (proposta, non fra le sei approvate: l'ordine
nasce, e l'operatore vede che la conferma non è partita).

### 3.6 Garanzie allentate

`script.trgfn_guard_emittente_scope` garantiva che chi scrive una riga di un'azienda fosse un operatore con quell'azienda
nel perimetro. Col ramo del §3.2 un ordine può averlo scritto un cliente.

- **Lato DB**, da censire nel giro: chi legge `user_insert` o l'utente di sessione sugli ordini e ne ricava un operatore.
- **Lato BE/FE**, richiesta: censire i lettori dell'autore di un ordine che contano su un operatore (liste, filtri,
  «creato da», avvisi). Un ordine del negozio ha `canale_origine = 'SHOP'` (D-N11).

### 3.7 Il piano da spuntare

- [ ] Passo 0: il prototipo carrello → ordine confermato, da una veste `CLIENTE`
- [ ] Le tabelle, le RLS, le esclusioni da `fn_articolo_usato`
- [ ] La porta del prezzo e dell'IVA, e le letture del §4.1
- [ ] I verbi del carrello e la conferma (§4.2)
- [ ] I verbi dell'operatore (§4.3)
- [ ] Il freno sulla bolla
- [ ] Il processo della conferma: catalogo, lettura, verbo
- [ ] I codici d'errore nel catalogo
- [ ] I pgTAP del §3.8
- [ ] Le guide e le pagine `manual/` (§8)

### 3.8 I test che non si saltano

Ogni caso si **costruisce**, non si cerca fra i dati.

1. Due clienti con prezzi diversi sullo stesso articolo: ognuno legge il suo.
2. Un cliente col titolo IVA: aliquota del titolo, uguale a quella che legge l'operatore.
3. Un cliente chiede catalogo, carrello e conferma per il cliente di **un altro soggetto**: rifiutato in tutti e tre.
4. Due clienti dello stesso soggetto con la stessa utility (due contatori): due carrelli, due conti, due prezzi.
5. Vendibile: generale sì e azienda no; generale no e azienda sì; le categorie sono quelle della riga che vince.
6. La conferma: nasce **un** ordine `CONFERMATO`, canale `SHOP`, con prezzo, origine del prezzo, IVA e indirizzo giusti.
   La seconda conferma dello stesso carrello rende lo stesso ordine e non ne crea un altro.
7. La conferma si ferma con: carrello vuoto, riga senza prezzo, risposta scaduta, articolo non più vendibile, IVA assente,
   indirizzo di un altro, totale cambiato.
8. Il cliente non inserisce un ordine a mano e non cambia stato a una bozza dell'operatore.
9. Un kit: prezzo e componenti uguali a quelli di un ordine scritto da un operatore.
10. Cliente da verificare: l'ordine passa, la bolla si ferma.
11. Una riga col prezzo chiesto, dato o scaduto rifiuta un'altra quantità, e si lascia togliere (D-S1).
12. «I miei ordini»: l'ordine scritto da un operatore c'è, la bozza no, quello di un cliente cessato c'è (D-S2, Q-2).

## 4. Il contratto fra DB e BE/FE

Le firme sono la proposta su cui i due team lavorano in parallelo. `p_cliente_id` è il cliente scelto all'ingresso (D-N9):
ogni funzione lo controlla contro la veste e, se è fuori, risponde come se non esistesse. Il conto e l'utility li ricava lei.

### 4.1 Le letture del cliente

| Funzione | Rende |
| --- | --- |
| `shop.fn_clienti_negozio()` | i clienti fra cui scegliere: id, utility, indirizzo della fornitura |
| `shop.fn_categorie(p_cliente_id)` | le categorie con almeno un articolo in vista, in ordine |
| `shop.fn_catalogo(p_cliente_id, p_ricerca, p_categoria_id, p_limite, p_salta)` | una pagina di articoli con immagine principale e prezzo, e il totale delle righe |
| `shop.fn_articolo(p_cliente_id, p_articolo_id)` | la scheda: immagini, testi, unità di vendita con fattore, passo, decimali e solo interi, prezzo per unità |
| `shop.fn_carrello(p_cliente_id)` | righe con prezzo e stato, riepilogo IVA, totali, `confermabile` e i motivi |
| `shop.fn_indirizzi_consegna(p_cliente_id)` | gli indirizzi fra cui scegliere (D-N16) |

Il **prezzo** ha la stessa forma dappertutto: `imponibile`, `aliquota`, `prezzo_con_iva`, `ordinabile`, `motivo_key`. Senza
prezzo i primi tre sono vuoti, e il motivo dice perché.

Una riga del carrello ha uno **stato**: `PRONTA`, `SENZA_PREZZO`, `IN_ATTESA`, `RISPOSTA`, `SCADUTA`, `NON_VENDIBILE`. Nomi
da confermare nel giro.

⚠️ Il catalogo prende prima la pagina e poi risolve i prezzi delle sole righe della pagina. Per questo **non si ordina per
prezzo**.

### 4.2 I verbi del cliente

| Funzione | Che cosa fa |
| --- | --- |
| `shop.fn_carrello_metti(p_cliente_id, p_articolo_id, p_uom_id, p_quantita)` | aggiunge o cambia la riga; crea il carrello se non c'è. Quantità zero: la toglie. Dopo la richiesta del prezzo la quantità non cambia più: la riga si può solo togliere (D-S1) |
| `shop.fn_carrello_consegna(p_cliente_id, p_indirizzo_id)` | sceglie l'indirizzo |
| `shop.fn_carrello_chiedi_prezzo(p_cliente_id, p_riga_id)` | la riga passa in attesa, e la sua quantità si ferma (D-S1) |
| `shop.fn_carrello_conferma(p_cliente_id, p_carrello_id, p_totale_visto)` | fa nascere l'ordine confermato e ne rende id e numero |

`p_totale_visto` è il totale che il cliente aveva a video. Se nel frattempo un prezzo è cambiato, la conferma si ferma e il
carrello si rilegge: nessuno ordina a un prezzo che non ha visto (D-N3).

### 4.3 I verbi dell'operatore

| Funzione | Permesso |
| --- | --- |
| scrivere «vendibile» con le sue categorie, in un gesto solo | livello di scrittura sul negozio; riga generale: Q-1 |
| scrivere le categorie | come sopra |
| scrivere, riordinare e togliere immagini e testi di un articolo | livello di scrittura sull'articolo |
| `shop.fn_richiesta_prezzo_rispondi(p_riga_id, p_prezzo, p_valido_fino)` | azione `prezzo_override_manuale` (D-N13) |

Le liste dell'operatore (vendibili, categorie, richieste di prezzo) sono liste configurabili, con la loro vista e le azioni
di riga dal DB.

## 5. Giro BE/FE 1

### 5.1 Subito, senza aspettare il DB

È la fase 1 del [brief dell'interfaccia](brief-fe-negozio-interfaccia.md) §4: layout, navigazione, token, rotte `/portale`,
la scelta del soggetto nella grafica nuova.

- [x] La base dell'area clienti (2026-12-29): che cosa c'è e che cosa manca è nel brief dell'interfaccia, §4 fase 1
- [x] Il disegno degli schermi che la bozza non ha, sulle risposte del §4 (2026-12-29, approvato da Tid): scelta del cliente,
  stati della riga del carrello, prezzo cambiato alla conferma, ordine confermato, i miei ordini col dettaglio, carrello
  vuoto, ricerca senza risultati, nessuna fornitura col negozio. Sono nella
  [bozza a video](https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM), copia in
  [allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md)

**Le domande nate dal disegno, decise da Tid il 2026-12-29 come proposte:**

| # | Domanda | Decisione |
| --- | --- | --- |
| D-S1 | Chiesto il prezzo, la quantità della riga si può ancora cambiare? | No: l'operatore risponde per **quella** quantità, e un prezzo dato per mille pezzi non deve valere per uno. Per cambiarla si toglie la riga e si richiede. Disegnato così; il blocco lo fa il DB in `fn_carrello_metti` |
| D-S2 | «I miei ordini» mostra anche gli ordini scritti da un operatore? | Sì, tutti quelli del cliente, tranne le bozze: una bozza non è ancora un ordine per lui |

### 5.2 Dopo il giro DB 1

- [ ] BE: le rotte sotto `PortaleAPIView`, una per funzione del §4, con la sola traduzione degli errori
- [ ] BE: caricamento e servizio delle immagini, con la stessa forma degli asset dei documenti. Il cliente le scarica solo
  per gli articoli che vede
- [ ] BE: il processo della conferma (§3.5), con la voce in `backend/deploy/sveglie.json` e il testo della mail
- [ ] BE: il censimento del §3.6
- [ ] FE cliente: scelta del cliente, catalogo, scheda, carrello, conferma, i miei ordini, richiesta del prezzo
- [ ] FE operatore: vendibile e categorie, immagini e testi nel drawer dell'articolo, risposta alle richieste di prezzo,
  il segno del negozio sull'utility dell'azienda
- [ ] Prezzi IVA inclusa per il privato (D-FE-4). La scelta del documento no: aspetta D-M6

⛔ Il BE non chiama il risolutore del prezzo né quello dell'IVA dalla sessione del cliente: il §3.1 dice che cosa succede.

## 6. Il secondo giro: import ed esportazione

Il modello è nell'analisi §7 e §9.3 (D-N5, D-N7, D-N8, D-N10, D-N12). Il dettaglio si scrive qui quando c'è **un file vero
del gestionale di origine**: le colonne non si inventano.

- [ ] DB: la tabella dei codici esterni, una sola per tutte le origini, con la grammatica della
  [sorgente polimorfa](../../guide/sorgente-polimorfa.md) se regge per articoli, clienti e listini
- [ ] DB: il caricamento con le sue righe; il confronto con ciò che c'è; il verbo che applica. Il listino del gestionale
  diventa una versione di listino; i prezzi del singolo cliente si elencano come «da contratto» e non si applicano
- [ ] DB: la vista dell'esportazione, coi codici del gestionale e senza gli ordini dei clienti da verificare (D-N10)
- [ ] BE: la lettura del file e la rotta dell'esportazione. Il BE legge le righe e le consegna al DB: non decide niente
- [ ] FE: la pagina dell'operatore, con caricamento, anteprima, conferma
- [ ] pgTAP: lo stesso file caricato due volte non cambia niente la seconda volta

## 7. Le sei decisioni di Tid — 2026-12-27

Approvate come proposte dalla sessione DB.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-1 | Chi scrive le righe generali, che valgono per tutte le aziende (vendibile e categorie)? | Il solo `SUPER_ADMIN`. Ogni azienda scrive le sue righe, e può avere categorie sue accanto a quelle comuni |
| Q-2 | Un cliente cessato si può scegliere? | No per comprare. I suoi ordini passati restano fra «I miei ordini» |
| Q-3 | Quanto è lunga la descrizione per il cliente? | `articoli_descrizioni_aggiuntive.descrizione` passa da 255 a 2000 caratteri. Oggi nessuna schermata la usa |
| Q-4 | Se due persone entrano per lo stesso cliente, il carrello è comune? | Sì: è del cliente, non della persona |
| Q-5 | Quali limiti ha il prezzo dato in risposta a una richiesta? | Nessun limite percentuale, perché manca un prezzo con cui confrontarlo. Bastano l'azione `prezzo_override_manuale` e la scadenza obbligatoria |
| Q-6 | Chi compra riceve la mail a quale indirizzo? | Il contatto predefinito del cliente, mai un indirizzo scritto nel carrello |

## 8. Guide e chiusura

| Guida | Esito |
| --- | --- |
| [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) | **contraddetta**, cambio di modello già deciso (D-N4): la seconda strada d'emissione dell'ordine. Si aggiorna nel giro DB 1 |
| [_soggetto-da-verificare](../../dbzero/anagrafiche/_soggetto-da-verificare.md) | **contraddetta**, già deciso (D-N6): si ferma anche la merce. Giro DB 1 |
| [gestione-mail](../../guide/gestione-mail.md) | **coerente**: la conferma del §3.5 passa dalla bozza, creata e confermata dall'utente tecnico. L'analisi §10.2 prevedeva un'eccezione che non serve più. Si aggiunge il caso |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **guida indietro**: dice che le API di dominio del portale non ci sono. Si aggiorna nel giro BE/FE 1 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) §7.2 | **contraddetta** dal ramo del §3.2. Si aggiorna nel giro DB 1 |
| [gestione-listini](../../guide/gestione-listini.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), [unita-di-misura](../../guide/unita-di-misura.md) | coerenti: si usano le stesse funzioni |

Una **guida nuova** sul negozio serve: oggi nessuna lo descrive. La scrive il giro DB 1, il BE/FE la completa.

- [ ] Il collaudo a video: un cliente solo, più clienti, due contatori, un privato, un cliente da verificare, un prezzo
  chiesto e risposto
- [ ] La suite intera, una volta, alla chiusura
- [ ] L'archiviazione dei tre documenti in `work-done/`

## 9. Le richieste di ritorno al DB

Il BE/FE le aggiunge qui mentre lavora; il DB le chiude insieme (riga 8). R-1 e R-2 sono nate prima del giro DB 1, ed entrano lì.

| # | Che cosa | Dove è nata | Esito |
| --- | --- | --- | --- |
| R-1 | **Il §4.1 non ha le letture di «I miei ordini»**. Servono l'elenco paginato, dal più recente, su tutti i clienti del soggetto, cessati compresi (Q-2): numero, data, stato, cliente, totale con IVA. E il dettaglio: righe, consegna, riepilogo IVA. `fn_clienti_negozio` non basta a dare i clienti, perché i cessati non li rende. Ci sono anche gli ordini scritti da un operatore, mai le bozze (D-S2) | Disegno, 2026-12-29 | aperta: entra nel giro DB 1 |
| R-2 | `fn_carrello`: ogni riga rende anche quando il prezzo è stato chiesto e quando scade la risposta. Le colonne sono al §3.3, il §4.1 non le nomina | Disegno, 2026-12-29 | aperta: entra nel giro DB 1 |

## 10. La revisione dello schema `shop` com'è oggi — 2026-12-28

Chiesta da Tid prima di cominciare il negozio, sul modello delle revisioni degli altri schemi. Sta qui e non in un brief
suo perché il giro DB 1 riapre lo stesso schema. Letto dal catalogo di dbdev, in sola lettura.

**Il perimetro:** `shop.ricevute` e i suoi due guard, `trgfn_ricevute_guard_ba_canale` e
`trgfn_ricevute_guard_soggetto_da_verificare`. **Guide verificate:** `architettura-multi-face-auth` era indietro in due punti
(§6.1, §6.4), corretta; `_soggetto-da-verificare` è coerente.

### 10.1 La doc, riallineata

- [x] `ricevute` e `trgfn_ricevute_guard_ba_canale` riscritte sullo stato di oggi; scritta la pagina che mancava,
  `trgfn_ricevute_guard_soggetto_da_verificare` (2026-12-28). Dicevano il falso su: RLS «in prova» (è accesa), veste
  `SHOP_CUSTOMER` (ritirata), visibilità dal soggetto (è dal conto), storico in classe `E` (è `C`), un «service shop» e un
  checkout che non esistono, il filtro del backend per l'operatore (non c'è)
- [x] Rigenerata la doc auto-generata, con la pagina nuova e gli indici (Tid, 2026-12-28)
- [x] I `COMMENT` falsi o di cronaca: 9, in `20261227-67` (lo schema, la tabella, cinque colonne, il guard del canale e,
  fuori schema, `vendite.ordini.canale_origine`). `shop` entra nel presidio `dbops/test-comment-al-presente-v1`.
  Scritti e provati sullo scratch, ritorno compreso (2026-12-28)
- [x] Il pgTAP che mancava, `shop/test-ricevute-guard-conto-canale-v1`: verde da proprietario e da applicazione sullo
  scratch, rosso col guard spento (2026-12-28)
- [x] Apply di `20261227-67` e pgTAP verdi su dbdev (Tid, 2026-12-28)

### 10.2 Il codice: che cosa non regge quando la ricevuta avrà un verbo

Oggi niente di questo fa danno: nessuna funzione scrive la tabella, e l'app è ferma alla RLS. La classe dice che cosa
succede il giorno in cui qualcuno la scrive. Si chiudono con la seconda metà di D-M6
([analisi dell'area clienti](analisi-modello-area-clienti.md) §7), non nel giro DB 1.

| # | Classe | Il fatto | Che cosa serve |
| --- | --- | --- | --- |
| SH-1 | A | Il cliente (`soggetto_ruolo_id`) e il conto non sono legati: la ricevuta di un cliente può stare sul conto di un altro, che la vede. Ordini, DDT e resi hanno la FK composta `fk_*_ba_cliente` | la stessa FK; vuole anche `utility_id`, che la ricevuta non ha |
| SH-2 | A | Importi, numero e intestazione si possono cambiare, e la riga cancellare, dopo l'emissione | l'immutabilità, nel verbo o in un guard |
| SH-3 | A | Il freno sul soggetto da verificare scatta solo all'inserimento: cambiando il conto lo si aggira | l'evento anche su `UPDATE OF billing_account_id` |
| SH-4 | B | Il guard pretende un conto `SHOP`, ma chi si iscrive da sé ha un conto `PORTALE`: non può ricevere una ricevuta | è la domanda di D-M6 |
| SH-5 | B | L'operatore non ha una policy: vede zero ricevute, senza errore | la policy sulle sue aziende |
| SH-6 | B | `numero` non ha un generatore, ed è unico su tutte le aziende: due aziende non possono avere lo stesso numero | la numerazione per azienda, come gli altri documenti |
| SH-7 | C | Le tre FK sono `DA_DECIDERE` in `dbops.fk_index_policy` | l'indice sul conto serve: ci filtrano la policy e il lettore dei documenti fiscali |
| SH-8 | C | `shop/test-canale-origine-immutable` accetta un errore qualunque e usa la prima riga che trova, saltando se manca | il codice atteso e una riga costruita |

---
{% include-markdown "signature-core.md" %}
