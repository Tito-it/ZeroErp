# Brief — Il negozio dell'area clienti: il piano di sviluppo

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: la sessione DB, con le forme di ritorno e i codici d'errore del §4 (riga 3). Il passo 0 è fatto
(2026-12-29, §3.2-bis): col ramo nuovo nel guard l'ordine nasce confermato dalla veste del cliente, e nessun altro guard la ferma.** Tid ha dato il via il 2026-12-29, insieme a D-S1 e
D-S2 (§5.1), a Q-7 … Q-9 (§7.1) e all'approvazione degli schermi. Il riscontro dello stesso giorno fra il brief e gli
schermi approvati (§4.4) ha trovato D-S1 e Q-7 in contraddizione: Tid ha deciso che vale D-S1, e Q-7 è ritirata. A Tid
resta la prova della base su un telefono vero (riga 2), che non ferma il DB. L'analisi critica del 2026-12-29 (§11) ha
corretto il contratto, il freno sulla bolla, il processo della conferma e l'ordine dei passi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ | Le proposte Q-1 … Q-6, approvate (Tid, 2026-12-27) | §7 | — |
| 0-bis | ✅ sessione DB | La revisione dello schema `shop` com'è oggi: pagine `manual/` e guida riallineate (2026-12-28) | §10 | — |
| 0-ter | ✅ Tid | L'apply di `20261227-67` (i `COMMENT`), i pgTAP verdi, la doc rigenerata (2026-12-28) | §10.1 | — |
| 0-quater | ✅ Tid | Le decisioni Q-7 … Q-9, nate dall'analisi critica, e le sue correzioni al piano: approvate (2026-12-29) | §7.1, §11 | — |
| 1 | ✅ Tid | Il via alla base del frontend e al giro DB 1 (2026-12-29) | — | — |
| 2 | Tid | La base dell'area clienti è costruita (2026-12-29): manca la prova del vetro su un telefono economico (D-FE-6) | §5.1 | — |
| 2-bis | ✅ Tid | I nove schermi approvati, D-S1 e D-S2 decise (2026-12-29). Le fatture sono un lavoro a parte, in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1 | §5.1 | — |
| 2-ter | ✅ Tid | D-S1 contro Q-7: vale D-S1, Q-7 è ritirata (2026-12-29) | §4.4 | — |
| 2-quater | team BE/FE | Il disegno della riga `RIFIUTATA` (Q-9), che fra i sei stati disegnati manca | §4.4 | — |
| 3 | sessione DB | Giro DB 1: tutta la vendita, dal catalogo alla richiesta del prezzo. Con le richieste del §9, già note | §3, §9 | — |
| 4 | Tid | `/verifica-db`, l'apply, i pgTAP, la doc rigenerata | §3 | 3 |
| 5 | team BE/FE | Giro BE/FE 1: tutte le rotte e gli schermi della vendita | §5 | 2, 2-bis, 4 |
| 6 | sessione DB | Giro DB 2: import, codici esterni, esportazione. Va in parallelo alla riga 5 | §6 | 4, 6-bis |
| 6-bis | Tid | Un file vero del gestionale di origine | §6 | — |
| 7 | team BE/FE | Giro BE/FE 2: la pagina dell'import e l'esportazione | §6 | 5, 6 |
| 8 | sessione DB | Il giro di ritorno della vendita: le richieste nate nella riga 5, insieme | §9 | 5 |
| 8-bis | sessione DB | Il giro di ritorno dell'import: le richieste nate nella riga 7, insieme | §9 | 7 |
| 9 | Tid | Il collaudo a video della vendita, su telefono vero | §8 | 8 |
| 9-bis | Tid | Il collaudo a video dell'import e dell'esportazione | §8 | 8-bis |
| 10 | chi chiude | Guide, archiviazione di questo brief, dell'analisi e del brief dell'interfaccia | §8 | 9, 9-bis |

**Decisioni aperte di Tid:** nessuna. Per il giro DB 2 manca un file vero del gestionale di origine.
**Da committare:** questo brief, col riscontro del 2026-12-29 (§4.4).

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
4. **Un giro di ritorno per consegna.** Ciò che il BE/FE trova mancante lato DB si raccoglie nel §9 e si fa in una volta
   per la vendita e in una per l'import. Fa eccezione ciò che blocca del tutto il lavoro. ⚠️ Corretto il 2026-12-29
   (§11, punto 9): il giro era uno solo e aspettava l'import, che aspetta un file del gestionale. Il collaudo della
   vendita restava fermo per un pezzo con cui non ha oggetti in comune.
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
  ⚠️ Precisato il 2026-12-29 (§11, punto 12): quei controlli **non** garantiscono che ogni riga abbia un prezzo. La regola
  2 del guard conta le sole righe attive, e la regola 5 ferma i soli prezzi in attesa o rifiutati
  (`script.fn_check_prezzi_autorizzati`). Che ogni riga arrivi col prezzo lo garantisce il solo verbo del carrello.
- **Il permesso.** Il verbo scrive un passaggio manuale senza `script.fn_guard_passaggio`, la metà della porta che
  controlla il permesso: il cliente non ha `emetti_ordine`. Il permesso lo controlla il verbo (la veste, il cliente, il
  suo carrello). È un'eccezione al modello del documento, e sta fra le garanzie allentate del §3.6.
- **Da leggere nel passo 0:** da dove l'ordine prende `fatturazione_trigger` e il termine di pagamento quando lo crea un
  operatore, per fare lo stesso; che cosa succede se l'azienda non ha un registro per gli ordini.

### 3.2-bis L'esito del passo 0 — 2026-12-29

Prototipo sullo scratch, in `ROLLBACK`, niente lasciato sul database. Il mondo è costruito coi builder dei pgTAP: un
cliente, la sua veste `CLIENTE` accesa, un listino attivo legato alla categoria del conto (100, variazione −5), un
articolo semplice e un kit con due componenti. Il verbo è una `SECURITY DEFINER` di prova che scrive testata, righe e
componenti e porta l'ordine a `CONFERMATO` con `script.fn_doc_scrivi_stato`. Lo stesso verbo è stato chiamato prima
dall'operatore del mondo e poi dalla veste del cliente.

| Prova | Esito |
| --- | --- |
| Il verbo dalla veste `CLIENTE`, col guard di oggi | rifiutato: `E_SCOPE_EMITTENTE`. È il fermo del §3.1, e scatta anche dentro una `DEFINER` |
| Lo stesso, col ramo `CLIENTE` nel guard (veste accesa sull'azienda della riga) | l'ordine nasce e arriva a `CONFERMATO`. **Nessun altro guard ferma la veste**, né sulla testata, né sulle righe, né sui componenti, né sul passaggio di stato |
| L'ordine del cliente contro quello dell'operatore | uguali: numero dal registro, canale `SHOP`, riga semplice a 95 con origine `CATEGORIA`, kit a 30 con origine `COMPONENTI` e i due componenti da `LISTINO_BUNDLE`, totali |

**I due limiti della prova**, che chiude il pgTAP lanciato come applicazione. Sullo scratch la sessione è del
proprietario, che non può vestirsi da `zeroerp_app`. Quindi non sono provate la condizione «solo dentro una `DEFINER`»
del ramo nuovo, e la metà «chi esegue è il proprietario» della porta dello stato. Che fuori da una `DEFINER` il cliente
resti fermo lo dice già la prova del §3.1, fatta come applicazione.

**Le letture chieste dal §3.2 e dal §3.5:**

- `fatturazione_trigger`: il verbo non lo scrive. `vendite.trgfn_ordini_normalize` lo prende dal conto
  (`billing_account.fatturazione_ordini`) e ripiega su `CONFERMATO`, come per l'operatore.
- Il termine di pagamento: il database non lo ricava, per nessuno. L'ordine dell'operatore porta quello che arriva dal
  form. Da dove il form lo propone si legge scrivendo le forme di ritorno, e il verbo usa la stessa sede.
- L'azienda senza un registro per gli ordini: la nascita si ferma in `vendite.fn_assegna_numero_documento`. Non è
  provato con quale codice: entra fra i codici d'errore della conferma.
- L'azione `invia_email` è a catalogo, attiva. Se l'utente tecnico del processo ce l'ha si vede quando nasce la sua
  identità (§3.5).

**Che cosa il prototipo ha fatto emergere, e corregge il piano:**

| # | Il fatto | Che cosa ne segue |
| --- | --- | --- |
| P0-1 | Il risolutore del prezzo non dà un prezzo a un kit (`E_PREZZO_LISTINO_RIGA_NON_TROVATA`): il prezzo del kit è la somma dei componenti, e nasce con `vendite.fn_ordine_riga_componenti_init` | catalogo, scheda e carrello leggono il prezzo di un kit da `vendite.fn_ordine_riga_componenti_preview`, non dal risolutore. La porta del prezzo del §4.1 ha due strade, e il test 9 le confronta |
| P0-2 | L'inizializzazione mette nel kit anche il componente facoltativo | il negozio vende il kit com'è inizializzato per l'operatore: il cliente non sceglie i componenti. Va scritto nel §4.1 |
| P0-3 | Il risolutore dell'IVA vuole l'imponibile vuoto, e senza un'aliquota rende `origine = ASSENTE` senza errore. Alla conferma il guard di transizione ferma la riga con un prezzo e nessuna aliquota | il caso «IVA assente» del test 7 lo ferma un guard che c'è già; la lettura del prezzo deve dire «non ordinabile» prima, col suo motivo |
| P0-4 | L'ordine non ha una colonna per l'indirizzo: sta in `vendite.ordini_indirizzi`, con tipo, fotografia e origine. Il guard `vendite.trgfn_doc_indirizzi_guard_cliente` rifiuta già l'indirizzo di un altro (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`) | «indirizzo di un altro» del test 7 è un guard che c'è già. Resta da leggere con quale tipo d'indirizzo l'ordine porta la consegna: `script.fn_resolve_indirizzo_documento` sullo scratch non ne ha uno configurato |
| P0-5 | Dentro una `DEFINER` `user_insert` è il proprietario, per il cliente come per l'operatore | l'autore di un ordine non si legge da `user_insert`: il censimento del §3.6 parte dal registro delle transazioni |

### 3.3 Le tabelle

Nomi proposti; lo schema è `shop`, che oggi ha le sole ricevute.

| Oggetto | Che cosa porta | Decisione |
| --- | --- | --- |
| `anagrafiche.emittenti_fiscali_utilities.aperta_negozio` | quali utility dell'azienda hanno un negozio, accanto a `aperta_iscrizione` | D-N9 |
| `shop.articoli_vendibili` | articolo, azienda facoltativa, sì o no. La riga dell'azienda vince su quella generale. Unica per coppia, `NULLS NOT DISTINCT` | D-N2, D-N5 |
| `shop.categorie` | codice, descrizione, ordine, azienda facoltativa | D-N17, Q-1 |
| `shop.articoli_vendibili_categorie` | il legame, più d'una per riga vendibile. Un guard rifiuta la categoria di un'altra azienda | D-N17 |
| `catalogo.articoli_immagini` | il file nello storage, tipo, peso, impronta, ordine, la principale (una sola) | D-N15 |
| `vendite.articoli_descrizioni_aggiuntive` | c'è già: `descrizione` si allarga, e l'indice btree `ix_articoli_descrizione_aggiuntiva` si ritira nello stesso changeSet (sotto) | D-N15, Q-3 |
| `shop.carrelli` | il cliente, lo stato, l'indirizzo di consegna, l'ordine nato, la versione (§4.2), lo stato della conferma per mail (§3.5). **Uno aperto per cliente** | D-N4, D-N9 |
| `shop.carrelli_righe` | articolo, unità, quantità; per la richiesta del prezzo: quando è chiesta, prezzo dato, scadenza, chi ha risposto; oppure il rifiuto col suo motivo; quando l'avviso al cliente è partito | D-N13, D-S1, Q-9 |

Le immagini dell'articolo riusano i building block dell'immagine del soggetto (2026-12-29): lo storage e
`cancella_file_orfani`, `core/services/immagini.py`, `risposta_miniatura`.

⚠️ **L'indice sulla descrizione** (2026-12-29, §11 punto 4). `descrizione` ha un indice btree, e una voce btree ha un tetto
di circa 2700 byte: un testo di 2000 caratteri può superarlo, e l'operatore riceverebbe un errore di PostgreSQL al
salvataggio. L'indice si ritira insieme all'allargamento; per la ricerca resta il trigram
(`ix_vendite_articoli_descrizione_aggiuntiva_trgm`). Il pgTAP salva un testo di 2000 caratteri non comprimibile.

Regole comuni:

- RLS su tutto `shop`: il cliente **non scrive** nessuna tabella; l'operatore lavora sulle sue aziende. Ogni scrittura è
  un verbo (D-1 … D-5 del permesso nel verbo). ⚠️ Corretto il 2026-12-29 (§11, punto 14): il cliente non prende nemmeno
  una policy di lettura. Ogni sua lettura passa da una funzione `SECURITY DEFINER` del §4.1, quindi la policy non avrebbe
  un lettore: senza, il cliente resta chiuso, e c'è una superficie in meno da provare.
- Le tabelle che puntano all'articolo entrano fra le escluse di `catalogo.fn_articolo_usato`, o mettere un articolo in
  vetrina ne bloccherebbe la struttura (analisi §10.2).
- Un articolo si vede se è vendibile, attivo, non obsoleto e non è solo un componente. La regola sta in una funzione
  sola, la stessa per il catalogo, il carrello e la conferma.
- Il carrello **non fotografa il prezzo**: lo ricalcola a ogni lettura. L'unico prezzo che tiene è la risposta di un
  operatore.

### 3.4 Il freno per il cliente da verificare (D-N6)

Un motivo nuovo in `script.fn_check_ddt_emittibile`, letto con `anagrafiche.fn_soggetto_da_verificare_del_billing_account`,
la stessa sede del freno della fattura. Quella check alimenta già il guard e il pulsante, quindi al BE non serve niente
oltre al testo dell'errore.

Il soggetto è quello del **conto della bolla** (`vendite.ddt.billing_account_id`). ⚠️ Corretto il 2026-12-29 (§11, punto
5): il testo di prima lo prendeva dal conto dell'ordine da cui nasce la bolla, e una bolla senza ordine sarebbe passata.
D-N6 ferma la merce, non la merce degli ordini. Il conto della bolla è facoltativo: senza conto non c'è un soggetto da
verificare, e il freno non scatta.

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
l'utente tecnico ha l'azione `invia_email`.

✅ **Q-8 (Tid, 2026-12-29).** Se la conferma non parte (cliente senza un contatto di posta, stampa che fallisce) l'ordine
nasce lo stesso. Il processo si ferma dopo un numero di tentativi, che è un parametro, e l'ordine resta con la conferma
«fallita» nella lista degli ordini dell'operatore, che la fa ripartire con un verbo.

✅ **Q-9 (Tid, 2026-12-29).** Lo stesso processo avvisa il cliente per mail quando una sua richiesta di prezzo ha una
risposta o un rifiuto: legge le righe risposte o rifiutate il cui avviso non è partito, e vale la stessa uscita di Q-8.

⚠️ **Tre correzioni del 2026-12-29** (§11, punto 7):

- **L'uscita.** Il punto 4 da solo non basta: una stampa che fallisce sempre, o un cliente senza contatto, verrebbero
  riprovati a ogni giro senza fine. Il carrello porta lo stato della conferma (da fare, partita, fallita), il numero dei
  tentativi e l'ultimo errore. Dopo quanti tentativi si ferma, e chi lo vede, lo dice Q-8 qui sopra.
- **Una mail sola.** Fra l'invio (punto 3) e il segno (punto 4) un errore farebbe ripartire la mail al giro dopo. Il
  processo scrive sul carrello la bozza che ha creato **prima** di confermarla, e al giro dopo riparte da quella.
- **L'identità.** Un utente tecnico serve un processo solo (`uq_processi_identita_auth_user`). Il processo nuovo vuole
  quindi un utente tecnico suo per ogni azienda, in `dbops.processi_identita`: è un seed di macchina
  (`context: dati_macchina`), e va detto anche come nasce per un'azienda nuova.

### 3.6 Garanzie allentate

`script.trgfn_guard_emittente_scope` garantiva che chi scrive una riga di un'azienda fosse un operatore con quell'azienda
nel perimetro. Col ramo del §3.2 un ordine può averlo scritto un cliente.

- **Lato DB**, da censire nel giro: chi legge `user_insert` o l'utente di sessione sugli ordini e ne ricava un operatore.
- **Lato BE/FE**, richiesta: censire i lettori dell'autore di un ordine che contano su un operatore (liste, filtri,
  «creato da», avvisi). Un ordine del negozio ha `canale_origine = 'SHOP'` (D-N11).

Aggiunte il 2026-12-29 (§11, punto 13). Altre due proprietà che i lettori davano per scontate:

| Oggetto | La proprietà | Che cosa cambia | Censimento |
| --- | --- | --- | --- |
| `vendite.ordini`, stato `CONFERMATO` | un ordine confermato ha la sua stampa, perché «Emetti» la produce | quello del negozio resta senza PDF finché il processo del §3.5 non gira, e per sempre se la conferma fallisce | DB: chi legge `documenti.documenti_generati` per un ordine confermato. BE/FE: ristampa, invio della mail dal documento, l'icona del PDF in lista |
| `vendite.ordini`, passaggio `DRAFT → CONFERMATO` | lo scrive `vendite.fn_cambia_stato_ordine`, dopo `script.fn_guard_passaggio`: chi ha confermato aveva `emetti_ordine` | lo scrive anche il verbo del carrello, per un cliente | DB: chi legge la storia degli stati e ne ricava un operatore. BE/FE: come per l'autore |

### 3.7 Il piano da spuntare

- [x] Passo 0: il prototipo carrello → ordine confermato, da una veste `CLIENTE` (2026-12-29, §3.2-bis)
- [ ] Le forme di ritorno, i codici d'errore e i nomi degli stati del §4, scritti in questo brief prima del codice
- [ ] Le guide di `scripts/guide_coinvolte.py` non ancora lette, ciascuna col suo esito al §8
- [ ] Le tabelle, le RLS, le esclusioni da `fn_articolo_usato`
- [ ] La porta del prezzo e dell'IVA, e le letture del §4.1
- [ ] I verbi del carrello e la conferma (§4.2)
- [ ] I verbi dell'operatore (§4.3)
- [ ] Il freno sulla bolla
- [ ] Il processo della conferma: catalogo, identità, lettura, verbi (partita, fallita, fai ripartire), l'avviso della
  risposta al prezzo (Q-8, Q-9)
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
10. Cliente da verificare: l'ordine passa, la bolla si ferma. Si ferma anche la bolla **senza ordine** sullo stesso conto.
11. L'operatore dell'azienda A non legge carrelli e richieste di prezzo dell'azienda B, e non risponde a una sua riga.
12. La riga generale di «vendibile» e la categoria generale: le scrive il solo `SUPER_ADMIN` (Q-1). La riga generale non
    prende la categoria di un'azienda.
13. Il carrello comune (Q-4): fra la lettura e la conferma un'altra persona cambia un articolo con uno di pari prezzo,
    oppure l'indirizzo. La conferma si ferma, anche se il totale coincide.
14. La conferma si ferma anche per: cliente cessato (Q-2), utility che non ha più il negozio.
15. Una riga col prezzo chiesto, dato o scaduto rifiuta un'altra quantità e un'altra unità, e si lascia togliere
    (D-S1). Una riga rifiutata ferma la conferma finché non si toglie (Q-9).
16. Il processo della conferma: legge i soli ordini da fare, non riparte una mail già confermata, si ferma dopo i
    tentativi del parametro e segna «fallita»; l'operatore la fa ripartire (Q-8). L'avviso della risposta e del rifiuto
    parte una volta sola (Q-9).
17. Il cliente non legge e non scrive direttamente nessuna tabella di `shop`.
18. «I miei ordini»: l'ordine scritto da un operatore c'è, la bozza no, quello di un cliente cessato c'è (D-S2, Q-2).

I casi 11 … 17 e la seconda frase del 10 sono aggiunti il 2026-12-29 (§11). Il caso 18, e D-S1 nel
caso 15, li aveva scritti il team BE/FE lo stesso giorno: il merge li aveva persi, e sono tornati col riscontro del §4.4.

## 4. Il contratto fra DB e BE/FE

Le firme sono la proposta su cui i due team lavorano in parallelo. `p_cliente_id` è il cliente scelto all'ingresso (D-N9):
ogni funzione lo controlla contro la veste e, se è fuori, risponde come se non esistesse. Il conto e l'utility li ricava lei.

⚠️ **Che cosa manca perché sia un contratto** (2026-12-29, §11 punto 10). Qui ci sono i nomi e che cosa rende ogni
funzione. Mancano le forme di ritorno campo per campo, i codici d'errore di ogni verbo e i nomi definitivi degli stati. Il
BE fa la sola traduzione degli errori, quindi i codici sono contratto quanto le firme. Si scrivono qui come primo atto del
giro DB 1, dopo il passo 0 (§3.7): fino ad allora il BE/FE disegna gli schermi e non scrive rotte.

### 4.1 Le letture del cliente

| Funzione | Rende |
| --- | --- |
| `shop.fn_clienti_negozio()` | i clienti fra cui scegliere: id, utility, indirizzo della fornitura |
| `shop.fn_categorie(p_cliente_id)` | le categorie con almeno un articolo in vista, in ordine |
| `shop.fn_catalogo(p_cliente_id, p_ricerca, p_categoria_id, p_limite, p_salta)` | una pagina di articoli con immagine principale e prezzo, e il totale delle righe |
| `shop.fn_articolo(p_cliente_id, p_articolo_id)` | la scheda: immagini, testi, unità di vendita con fattore, passo, decimali e solo interi, prezzo per unità |
| `shop.fn_carrello(p_cliente_id)` | righe con prezzo e stato, riepilogo IVA, totali, `confermabile` e i motivi, la versione del carrello (§4.2) |
| `shop.fn_indirizzi_consegna(p_cliente_id)` | gli indirizzi fra cui scegliere (D-N16) |
| `shop.fn_ordini(p_limite, p_salta)` | «I miei ordini»: una pagina degli ordini di tutti i clienti della veste, col cliente accanto, e il totale delle righe |
| `shop.fn_ordine(p_ordine_id)` | il dettaglio di un ordine, in sola lettura: righe, riepilogo IVA, totali, indirizzo |

Le due letture degli ordini sono aggiunte il 2026-12-29 (§11, punto 6): lo schermo era nel §5.2 e nel brief
dell'interfaccia, ma nessuna funzione lo serviva. Non prendono `p_cliente_id`: mostrano gli ordini di tutti i clienti
della veste, compresi quelli di un cliente cessato, che si legge e non compra (Q-2). `fn_clienti_negozio` rende invece i
soli clienti con cui si può comprare. Ci sono anche gli ordini scritti da un operatore, mai le bozze (D-S2).

Il **prezzo** ha la stessa forma dappertutto: `imponibile`, `aliquota`, `prezzo_con_iva`, `ordinabile`, `motivo_key`. Senza
prezzo i primi tre sono vuoti, e il motivo dice perché.

Una riga del carrello ha uno **stato**: `PRONTA`, `SENZA_PREZZO`, `IN_ATTESA`, `RISPOSTA`, `RIFIUTATA` (Q-9), `SCADUTA`,
`NON_VENDIBILE`. Nomi da confermare nel giro. Dalla richiesta in poi (`IN_ATTESA`, `RISPOSTA`, `SCADUTA`, `RIFIUTATA`)
quantità e unità della riga sono ferme (D-S1): la riga si toglie, e una scaduta si può richiedere. Una riga `RIFIUTATA`
porta il motivo.

⚠️ Il catalogo prende prima la pagina e poi risolve i prezzi delle sole righe della pagina. Per questo **non si ordina per
prezzo**.

### 4.2 I verbi del cliente

| Funzione | Che cosa fa |
| --- | --- |
| `shop.fn_carrello_metti(p_cliente_id, p_articolo_id, p_uom_id, p_quantita)` | aggiunge o cambia la riga; crea il carrello se non c'è. Quantità zero: la toglie. Dopo la richiesta del prezzo quantità e unità non cambiano più: la riga si può solo togliere (D-S1) |
| `shop.fn_carrello_consegna(p_cliente_id, p_indirizzo_id)` | sceglie l'indirizzo |
| `shop.fn_carrello_chiedi_prezzo(p_cliente_id, p_riga_id)` | la riga passa in attesa, e la sua quantità si ferma (D-S1). Vale anche per una riga scaduta: «Chiedi di nuovo il prezzo» |
| `shop.fn_carrello_conferma(p_cliente_id, p_carrello_id, p_versione_vista, p_totale_visto)` | fa nascere l'ordine confermato e ne rende id e numero |

`p_totale_visto` è il totale che il cliente aveva a video. Se nel frattempo un prezzo è cambiato, la conferma si ferma e il
carrello si rilegge: nessuno ordina a un prezzo che non ha visto (D-N3).

`p_versione_vista` è la versione del carrello che `fn_carrello` ha reso. ⚠️ Aggiunta il 2026-12-29 (§11, punto 1): il
totale protegge il prezzo e non il contenuto. Il carrello è comune a chi entra per lo stesso cliente (Q-4): se un'altra
persona cambia un articolo con uno di pari prezzo, o l'indirizzo di consegna, il totale coincide e chi conferma ordina
ciò che non ha visto. La versione sale a ogni scrittura del carrello e delle sue righe (articolo, unità, quantità,
indirizzo, richiesta, risposta e rifiuto del prezzo). Servono tutte e due: un prezzo di listino che cambia non tocca il carrello,
e lo vede solo il totale.

La conferma prende il carrello `FOR UPDATE`: due conferme insieme, o un doppio tocco, fanno nascere un ordine solo.

### 4.3 I verbi dell'operatore

| Funzione | Permesso |
| --- | --- |
| scrivere «vendibile» con le sue categorie, in un gesto solo | livello di scrittura sul negozio; riga generale: Q-1 |
| scrivere le categorie | come sopra |
| scrivere, riordinare e togliere immagini e testi di un articolo | livello di scrittura sull'articolo |
| `shop.fn_richiesta_prezzo_rispondi(p_riga_id, p_prezzo, p_valido_fino)` | azione `prezzo_override_manuale` (D-N13). Il prezzo vale per la quantità e l'unità della riga, che sono ferme (D-S1) |
| `shop.fn_richiesta_prezzo_rifiuta(p_riga_id, p_motivo)` | come sopra (Q-9). Il motivo è obbligatorio, e il cliente lo legge |
| far ripartire la conferma per mail di un ordine rimasta «fallita» | livello di scrittura sul negozio (Q-8) |

Le liste dell'operatore (vendibili, categorie, richieste di prezzo) sono liste configurabili, con la loro vista e le azioni
di riga dal DB.

### 4.4 Il riscontro con gli schermi approvati — 2026-12-29

Chiesto da Tid prima del giro DB 1. Letti gli schermi della seconda proposta
([allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md)), il brief dell'interfaccia e le due
versioni di questo brief che il merge del 2026-12-29 ha unito: quella della sessione DB (l'analisi critica, Q-7 … Q-9) e
quella del team BE/FE (gli schermi, D-S1 e D-S2), scritte nello stesso pomeriggio senza vedersi.

**Che cosa il merge aveva perso**, rimesso: la testata coi due «Riparte», il via alla riga 1, i due test di D-S1 e D-S2
(§3.8, casi 18 e 19), la quantità che si ferma in `fn_carrello_chiedi_prezzo`, la premessa del §9.

**✅ D-S1 contro Q-7: vale D-S1 (Tid, 2026-12-29).** Le due, approvate lo stesso giorno, non stavano insieme sulla riga
che ha la risposta: Q-7 lasciava scendere a un pezzo il prezzo dato per mille, che è il caso che D-S1 vieta. Con D-S1
la riga è ferma dalla richiesta in poi, in quantità e in unità, quindi di Q-7 non resta niente da costruire: ritirati
`p_quantita_fino`, la sua colonna, il campo nel drawer della risposta e il ritorno da `RISPOSTA` a `SENZA_PREZZO`
(§3.3, §3.8 caso 15, §4.1, §4.2, §4.3). ⛔ Da non riproporre: un prezzo «valido fino a una quantità».

**Che cosa gli schermi chiedono e il §4 non dice ancora.** Entra nelle forme di ritorno, che sono il primo atto del giro
(§3.7), insieme a R-1 e R-2 (§9):

| Schermo | Che cosa mostra | Che cosa ne segue |
| --- | --- | --- |
| Carrello, stati della riga | sei stati: manca `RIFIUTATA` col suo motivo (Q-9) | richiesta al team BE/FE: disegnarla (riga 2-quater). Il brief dell'interfaccia §2.3 ne elenca tre |
| Carrello non confermabile | «Comprende solo gli articoli con un prezzo valido»; in testa quante righe fermano la conferma | il riepilogo e i totali di `fn_carrello` contano le sole righe `PRONTA` e `RISPOSTA`; i motivi portano il numero delle righe |
| Carrello, riga in attesa e scaduta | «Prezzo chiesto il…», «scaduto il…», «valido fino al…» | è R-2 |
| Conferma fermata | «Prima era € 8,90 al pezzo» | il carrello non fotografa il prezzo (§3.3): il prezzo di prima lo tiene il frontend, dall'ultima lettura che ha mostrato. Il DB rende il solo motivo e il carrello riletto |
| Ordine confermato | numero, quanti articoli, consegna, documento, totale con IVA | `fn_carrello_conferma` rende la testata dell'ordine nella forma di `fn_ordine`, non i soli id e numero: una lettura per schermo (§2, punto 6) |
| I miei ordini, dettaglio | per ordine: numero, stato col suo testo, data, fornitura (utility e indirizzo), totale con IVA; per riga: unità e prezzo unitario | è R-1, con la fornitura al posto del solo cliente |
| Per quale fornitura | utility, via e città | `fn_clienti_negozio` rende l'indirizzo già composto |
| Nessuna fornitura col negozio | «Gli ordini già fatti restano» | `fn_ordini` non dipende dal negozio dell'utility: coerente col §4.1 |

La voce «Fatture» della barra e i suoi quattro schermi non entrano nel giro DB 1: le tre domande al team DB (R-F1 … R-F3)
sono in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11.1.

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
| D-S1 | Chiesto il prezzo, la quantità della riga si può ancora cambiare? | No: l'operatore risponde per **quella** quantità, e un prezzo dato per mille pezzi non deve valere per uno. Per cambiarla si toglie la riga e si richiede. Disegnato così; il blocco lo fa il DB in `fn_carrello_metti`. Vale anche dopo la risposta, e per l'unità: Q-7 è ritirata (§4.4) |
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
| Q-3 | Quanto è lunga la descrizione per il cliente? | `articoli_descrizioni_aggiuntive.descrizione` passa da 255 a 2000 caratteri. Oggi nessuna schermata la usa (⚠️ è un fatto del 2026-12-27, non il motivo: il motivo è che la scheda del negozio vuole un testo lungo. L'indice btree sulla colonna si ritira, §3.3) |
| Q-4 | Se due persone entrano per lo stesso cliente, il carrello è comune? | Sì: è del cliente, non della persona |
| Q-5 | Quali limiti ha il prezzo dato in risposta a una richiesta? | Nessun limite percentuale, perché manca un prezzo con cui confrontarlo. Bastano l'azione `prezzo_override_manuale` e la scadenza obbligatoria |
| Q-6 | Chi compra riceve la mail a quale indirizzo? | Il contatto predefinito del cliente, mai un indirizzo scritto nel carrello |

### 7.1 Tre decisioni in più — Tid, 2026-12-29

Nate dall'analisi critica (§11). ✅ **Approvate da Tid il 2026-12-29, come proposte dalla sessione DB** (ultima colonna).
Nello stesso momento Tid approva le correzioni dell'analisi al piano: i due giri di ritorno e i due collaudi, la versione
del carrello nella conferma, il cliente senza policy di lettura su `shop`. Dove sono costruite: Q-7 da nessuna parte, ritirata (§4.4);
Q-8 e Q-9 nel §3.5 e nel §4.3.

| # | Domanda | Le strade | Decisione |
| --- | --- | --- | --- |
| Q-7 | L'operatore ha risposto a una richiesta di prezzo, e il cliente cambia la quantità o l'unità della riga. La risposta vale ancora? | (a) la risposta è un prezzo per unità e resta, qualunque quantità; (b) cade, e la riga torna senza prezzo: il cliente richiede; (c) la risposta porta la quantità per cui vale, e resta fino a quella | **(b) al cambio di unità, (c) per la quantità**: chi risponde per una scatola non ha risposto per un bancale. Costa una colonna in più sulla riga e un campo nel drawer della risposta. ⚠️ **Ritirata lo stesso giorno: vale D-S1** (§4.4) |
| Q-8 | La conferma per mail non parte: il cliente non ha un contatto di posta, o la stampa fallisce. Che cosa succede? | (a) l'ordine nasce, il processo si ferma dopo un numero di tentativi e la riga resta «fallita» nella lista degli ordini dell'operatore, che la fa ripartire; (b) senza un contatto di posta il carrello non si conferma | **(a)**: l'ordine non dipende dalla mail (analisi §10.2). Il numero dei tentativi è un parametro |
| Q-9 | L'operatore può rifiutare una richiesta di prezzo? E come sa il cliente che è arrivata una risposta? | Rifiuto: (a) uno stato `RIFIUTATA` con un motivo, e la riga si toglie dal carrello a mano; (b) nessun rifiuto, la riga resta in attesa. Avviso: (c) una mail al contatto del cliente, dallo stesso processo del §3.5; (d) nessun avviso, il cliente rientra e guarda | **(a) e (c)**: una riga in attesa blocca tutto il carrello (D-N13), e senza rifiuto né avviso il cliente non sa se aspettare |

## 8. Guide e chiusura

| Guida | Esito |
| --- | --- |
| [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) | **contraddetta**, cambio di modello già deciso (D-N4): la seconda strada d'emissione dell'ordine. Si aggiorna nel giro DB 1 |
| [_soggetto-da-verificare](../../dbzero/anagrafiche/_soggetto-da-verificare.md) | **contraddetta**, già deciso (D-N6): si ferma anche la merce. Giro DB 1 |
| [gestione-mail](../../guide/gestione-mail.md) | **guida indietro** (⚠️ corretto il 2026-12-29, §11 punto 15: era «coerente»). La conferma del §3.5 passa dalla bozza, creata e confermata dall'utente tecnico: la regola «una mail d'azienda passa sempre da una bozza» è rispettata. Ma la guida descrive la bozza come il passaggio in cui un operatore rivede la mail, e questa non la rivede nessuno: è un terzo modo accanto a «invio diretto» e «bozza editabile», e la guida lo descrive nel giro DB 1 |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **guida indietro**: dice che le API di dominio del portale non ci sono. Si aggiorna nel giro BE/FE 1 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) §7.2 | **contraddetta** dal ramo del §3.2. Si aggiorna nel giro DB 1 |
| [gestione-listini](../../guide/gestione-listini.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), [unita-di-misura](../../guide/unita-di-misura.md) | coerenti: si usano le stesse funzioni |

⚠️ Le guide della tabella sono quelle lette il 2026-12-27. Delle ventisette restituite da `scripts/guide_coinvolte.py` le
altre non hanno ancora un esito, e il contratto del §4 è scritto senza: si leggono dopo il passo 0 e prima delle tabelle
(§3.7), e ciò che smentiscono corregge il §4.

Una **guida nuova** sul negozio serve: oggi nessuna lo descrive. La scrive il giro DB 1, il BE/FE la completa.

- [ ] Il collaudo a video della vendita: un cliente solo, più clienti, due contatori, un privato, un cliente da
  verificare, un prezzo chiesto e risposto, due persone sullo stesso carrello
- [ ] Il collaudo a video dell'import e dell'esportazione
- [ ] La suite intera, una volta, alla chiusura
- [ ] L'archiviazione dei tre documenti in `work-done/`

## 9. Le richieste di ritorno al DB

Il BE/FE le aggiunge qui mentre lavora; il DB le chiude insieme, quelle della vendita alla riga 8 e quelle
dell'import alla riga 8-bis. R-1 e R-2 sono nate prima del giro DB 1, ed entrano lì.

| # | Che cosa | Dove è nata | Esito |
| --- | --- | --- | --- |
| R-1 | **Il §4.1 non ha le letture di «I miei ordini»**. Servono l'elenco paginato, dal più recente, su tutti i clienti del soggetto, cessati compresi (Q-2): numero, data, stato, cliente, totale con IVA. E il dettaglio: righe, consegna, riepilogo IVA. `fn_clienti_negozio` non basta a dare i clienti, perché i cessati non li rende. Ci sono anche gli ordini scritti da un operatore, mai le bozze (D-S2) | Disegno, 2026-12-29 | aperta: entra nel giro DB 1. Le due funzioni sono nel §4.1 dal 2026-12-29 (`fn_ordini`, `fn_ordine`); restano i campi, col §4.4 |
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

## 11. L'analisi critica del brief — 2026-12-29

Chiesta da Tid. Letti questo brief, l'analisi e la doc auto-generata degli oggetti citati; niente eseguito. Ogni punto
porta la classe e dove è finito. Ciò che ha retto: la prova del §3.1 e la correzione all'analisi tornano con la doc
(`script.trgfn_guard_emittente_scope` ferma una `SECURITY DEFINER` senza titolo; `script.fn_doc_scrivi_stato` passa solo
da un verbo del proprietario), e il risolutore del prezzo non ha la quantità fra i parametri, quindi il prezzo per unità
del catalogo vale anche nel carrello.

| # | Classe | Il punto | Dove è finito |
| --- | --- | --- | --- |
| 1 | A | `p_totale_visto` protegge il prezzo e non il contenuto: col carrello comune (Q-4) si conferma ciò che non si è visto | §4.2, la versione del carrello; test 13 |
| 2 | A | Nessun test sul perimetro dell'operatore, né su chi scrive le righe generali | §3.8, test 11 e 12 |
| 3 | A | La risposta al prezzo quando la riga cambia quantità o unità | D-S1 (Q-7, ritirata: §4.4); test 15 |
| 4 | B | Q-3 allarga una colonna che ha un indice btree: un testo lungo può non entrarci | §3.3 |
| 5 | B | Il freno sulla bolla leggeva il conto dell'ordine: una bolla senza ordine passava | §3.4; test 10 |
| 6 | B | «I miei ordini» senza una lettura nel contratto | §4.1 |
| 7 | B | Il processo della conferma: nessuna uscita, mail doppia, identità non prevista | §3.5; Q-8; test 16 |
| 8 | B | La testata diceva «decisioni aperte: nessuna», con una proposta non approvata nel §3.5 | §7.1: Q-7 … Q-9, decise lo stesso giorno |
| 9 | B | Il giro di ritorno e il collaudo della vendita aspettavano l'import, e il file del gestionale non aveva una riga | testata, righe 6-bis, 8, 8-bis, 9, 9-bis; §2 punto 4 |
| 10 | B | Il contratto ha nomi e prosa: mancano forme di ritorno e codici d'errore | §4; §3.7 |
| 11 | C | Nessun rifiuto della richiesta di prezzo, nessun avviso della risposta | Q-9 |
| 12 | C | I controlli della conferma non garantiscono il prezzo; il verbo salta `script.fn_guard_passaggio` | §3.2 |
| 13 | C | Due garanzie allentate non elencate | §3.6 |
| 14 | C | La policy di lettura del cliente su `shop` non ha un lettore | §3.3; test 17 |
| 15 | C | L'esito di `gestione-mail` era «coerente» | §8 |
| 16 | C | Venti guide su ventisette senza esito, col contratto già scritto | §8; §3.7 |

---
{% include-markdown "signature-core.md" %}
