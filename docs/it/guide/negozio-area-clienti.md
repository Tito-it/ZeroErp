# Guida — Il negozio dell'area clienti

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> **Destinatari**: chi configura la vendita ai clienti dall'area clienti, chi risponde alle richieste di prezzo, chi
> sviluppa le rotte e gli schermi del negozio
>
> **Vedi anche** — schemi DB:
>
> * [shop.articoli_vendibili](/dbzero/shop/tabelle/articoli_vendibili) — quali articoli sono in vendita, per azienda
> * [shop.categorie](/dbzero/shop/tabelle/categorie) — le categorie con cui il cliente filtra il catalogo
> * [shop.articoli_vendibili_categorie](/dbzero/shop/tabelle/articoli_vendibili_categorie) — le categorie di una riga in vendita
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello di un cliente, e la conferma per mail del suo ordine
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — le righe, con la richiesta di prezzo e la sua risposta
> * [shop.consegne_abituali](/dbzero/shop/tabelle/consegne_abituali) — la consegna abituale che il cliente ha scelto per una fornitura
> * [shop.fatture_mail_richieste](/dbzero/shop/tabelle/fatture_mail_richieste) — le richieste del cliente di ricevere una fattura per mail
> * [catalogo.articoli_immagini](/dbzero/catalogo/tabelle/articoli_immagini) — le immagini di un articolo
> * [config.articoli_immagini_formati](/dbzero/config/tabelle/articoli_immagini_formati) — i formati di immagine ammessi
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — `aperta_negozio`, l'interruttore del negozio
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista), [shop.vw_articoli_vendibili_lista](/dbzero/shop/views/vw_articoli_vendibili_lista), [shop.vw_categorie_lista](/dbzero/shop/views/vw_categorie_lista) — le tre liste dell'operatore
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni), [shop.vw_ordini_conferma_mail_azioni](/dbzero/shop/views/vw_ordini_conferma_mail_azioni) — i motivi per cui un'azione dell'operatore è spenta
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [shop.fn_clienti_negozio](/dbzero/shop/funzioni/fn_clienti_negozio) — i clienti della persona per cui il negozio è aperto
> * [shop.fn_categorie](/dbzero/shop/funzioni/fn_categorie), [shop.fn_catalogo](/dbzero/shop/funzioni/fn_catalogo), [shop.fn_articolo](/dbzero/shop/funzioni/fn_articolo), [shop.fn_immagine](/dbzero/shop/funzioni/fn_immagine) — il catalogo, la scheda e il file di un'immagine
> * [shop.fn_prezzo](/dbzero/shop/funzioni/fn_prezzo) — la porta del prezzo e dell'IVA
> * [shop.fn_carrello](/dbzero/shop/funzioni/fn_carrello) — il carrello come lo legge il cliente
> * [shop.fn_carrello_metti](/dbzero/shop/funzioni/fn_carrello_metti), [shop.fn_carrello_consegna](/dbzero/shop/funzioni/fn_carrello_consegna), [shop.fn_carrello_chiedi_prezzo](/dbzero/shop/funzioni/fn_carrello_chiedi_prezzo), [shop.fn_carrello_conferma](/dbzero/shop/funzioni/fn_carrello_conferma) — i verbi del cliente
> * [shop.fn_check_carrello_confermabile](/dbzero/shop/funzioni/fn_check_carrello_confermabile) — i motivi che fermano la conferma
> * [shop.fn_indirizzi_consegna](/dbzero/shop/funzioni/fn_indirizzi_consegna) — gli indirizzi fra cui il cliente sceglie
> * [shop.fn_forniture](/dbzero/shop/funzioni/fn_forniture), [shop.fn_consegna_abituale_scegli](/dbzero/shop/funzioni/fn_consegna_abituale_scegli) — le forniture del cliente, con la consegna abituale e la fatturazione
> * [shop.fn_ordini](/dbzero/shop/funzioni/fn_ordini), [shop.fn_ordine](/dbzero/shop/funzioni/fn_ordine) — «I miei ordini»
> * [shop.fn_ordine_pdf](/dbzero/shop/funzioni/fn_ordine_pdf), [shop.fn_fattura_pdf](/dbzero/shop/funzioni/fn_fattura_pdf) — il PDF di un ordine e di una fattura, per il cliente
> * [shop.fn_fatture_totali](/dbzero/shop/funzioni/fn_fatture_totali), [shop.fn_fatture](/dbzero/shop/funzioni/fn_fatture), [shop.fn_fattura](/dbzero/shop/funzioni/fn_fattura) — «Le mie fatture»: quanto resta da pagare, l'elenco, il dettaglio
> * [shop.fn_fatture_rate](/dbzero/shop/funzioni/fn_fatture_rate), [shop.fn_stato_pagamento](/dbzero/shop/funzioni/fn_stato_pagamento) — le rate di una fattura e la regola di «scaduto»
> * [shop.fn_fattura_chiedi_mail](/dbzero/shop/funzioni/fn_fattura_chiedi_mail), [shop.fn_check_fattura_mail_richiedibile](/dbzero/shop/funzioni/fn_check_fattura_mail_richiedibile), [shop.fn_fattura_mail_stato](/dbzero/shop/funzioni/fn_fattura_mail_stato) — la fattura per mail, su richiesta del cliente
> * [shop.fn_vendibile_scrivi](/dbzero/shop/funzioni/fn_vendibile_scrivi), [shop.fn_categoria_scrivi](/dbzero/shop/funzioni/fn_categoria_scrivi) — la vetrina, scritta dall'operatore
> * [catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi), [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — quali articoli si possono mettere in vendita
> * [shop.fn_richiesta_prezzo_rispondi](/dbzero/shop/funzioni/fn_richiesta_prezzo_rispondi), [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta), [shop.fn_richiesta_prezzo_stato](/dbzero/shop/funzioni/fn_richiesta_prezzo_stato) — le richieste di prezzo
> * [shop.fn_invio_lavoro](/dbzero/shop/funzioni/fn_invio_lavoro), [shop.fn_invio_bozza](/dbzero/shop/funzioni/fn_invio_bozza), [shop.fn_invio_partito](/dbzero/shop/funzioni/fn_invio_partito), [shop.fn_invio_fallito](/dbzero/shop/funzioni/fn_invio_fallito) — il processo delle mail
> * [shop.fn_conferma_mail_riparti](/dbzero/shop/funzioni/fn_conferma_mail_riparti), [shop.fn_avviso_prezzo_riparti](/dbzero/shop/funzioni/fn_avviso_prezzo_riparti) — «fai ripartire»
> * [catalogo.fn_aggiungi_immagine_articolo](/dbzero/catalogo/funzioni/fn_aggiungi_immagine_articolo), [catalogo.fn_ordina_immagini_articolo](/dbzero/catalogo/funzioni/fn_ordina_immagini_articolo), [catalogo.fn_togli_immagine_articolo](/dbzero/catalogo/funzioni/fn_togli_immagine_articolo), [catalogo.fn_scrivi_testo_articolo](/dbzero/catalogo/funzioni/fn_scrivi_testo_articolo), [catalogo.fn_togli_testo_articolo](/dbzero/catalogo/funzioni/fn_togli_testo_articolo) — immagini e testi dell'articolo
> * [vendite.fn_ordine_conferma_vendita](/dbzero/vendite/funzioni/fn_ordine_conferma_vendita), [vendite.fn_ddt_conferma_vendita](/dbzero/vendite/funzioni/fn_ddt_conferma_vendita) — la conferma della vendita al cliente sospeso
>
> **Vedi anche** — guide correlate:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine che il negozio fa nascere
> * [Gestione DDT](/guide/gestione-ddt) — il freno sulla bolla
> * [Gestione listini](/guide/gestione-listini) e [IVA: il risolutore di riga](/guide/iva-risolutore-di-riga) — da dove vengono prezzo e IVA
> * [Unità di misura](/guide/unita-di-misura) — le unità di vendita di un articolo
> * [Distinta dei kit](/guide/distinta-dei-kit) — come entra un kit in un ordine
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — l'indirizzo di consegna
> * [Gestione mail](/guide/gestione-mail) — la bozza preparata da un processo
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il saldo di una fattura e di una rata
> * [Fatturazione](/guide/fatturazione) — quando una fattura è inviata
> * [I lavori automatici (natura e identità)](/guide/processi-automatici-classe-e-identita) — l'utente tecnico del processo
> * [Configurazione liste](/guide/configurazione-liste) — le liste dell'operatore
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — la veste cliente

---

## 1. Che cos'è

Il negozio è la parte dell'area clienti da cui un cliente in fornitura **ordina merce** all'azienda che lo serve. Il
cliente sfoglia un catalogo, riempie un carrello, sceglie dove farsi consegnare e conferma. Dalla conferma nasce un
**ordine di vendita vero**, già confermato, uguale a quello che scriverebbe un operatore: da lì in poi bolla e fattura
seguono la strada di sempre.

Il negozio non ha prezzi suoi, né un'IVA sua, né regole sue sulle quantità: chiede tutto alle stesse funzioni che usa
l'ordine dell'operatore. Di suo ha tre cose sole:

| Che cosa | Dove sta |
| --- | --- |
| **la vetrina**: quali articoli sono in vendita, in quali categorie | `shop.articoli_vendibili`, `shop.categorie` |
| **il carrello**, con la richiesta di prezzo | `shop.carrelli`, `shop.carrelli_righe` |
| **le mail al cliente**: la conferma dell'ordine, l'avviso di una risposta al prezzo | lo stato sul carrello e sulla riga; la mail nel registro delle mail |

Le immagini e i testi di un articolo non sono del negozio: sono dell'**articolo**, comuni a tutte le aziende, e il
negozio li mostra.

---

## 2. Chi entra, e quando il negozio è aperto

Entra una persona con la **veste cliente** accesa. Vede i clienti dei conti che la sua veste raggiunge, e per ciascuno
il negozio è aperto oppure no. È aperto quando valgono **tutte e tre** le condizioni:

1. il cliente è **in fornitura** alla data operativa: attivato, e non ancora chiuso;
2. l'azienda ha acceso il negozio per l'utility di quel cliente (`aperta_negozio`, sulla riga dell'utility dell'azienda);
3. l'azienda è attiva, cioè non spenta né ritirata.

⭐ **Per accendere il negozio l'azienda deve avere un'email.** Le mail del negozio partono a nome dell'azienda (§8), e
il cliente che risponde scrive a lei: l'indirizzo è l'email del contatto predefinito dell'azienda, quello del suo
ruolo di emittente oppure, se non ne ha, quello del suo soggetto. Senza, `aperta_negozio` non si accende
(`E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA`): il rifiuto porta al soggetto dell'azienda, dove si aggiunge l'email. E a
negozio aperto quell'email non si toglie (`E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`): si sostituisce con un'altra,
oppure si chiude prima il negozio. Chiudere il negozio passa sempre.

La regola sta in una funzione sola, che catalogo, carrello e verbi chiedono tutti: a negozio chiuso rispondono
`E_SHOP_NEGOZIO_CHIUSO`. Fanno eccezione le letture di ciò che il cliente ha già: «I miei ordini», «Le mie fatture»
(§6.5), il PDF di un ordine e di una fattura, e l'elenco delle sue forniture (§5.3). Le legge anche a negozio chiuso, e gli ordini anche dopo la
fine della fornitura.

Un cliente che non esiste e il cliente di un'altra persona rispondono allo stesso modo, `E_CLIENTE_NON_TROVATO`: il
negozio non dice a nessuno se un cliente c'è.

Chi ha più clienti (due contatori, due utility) sceglie per quale sta comprando: ogni cliente ha il **suo** carrello,
i suoi prezzi e il suo indirizzo di fornitura.

---

## 3. La vetrina: che cosa si vede

Un articolo compare nel catalogo di un cliente quando valgono **tutte** queste condizioni:

1. **è in vendita**. Lo dice la riga di `shop.articoli_vendibili` che vince per l'azienda del cliente;
2. **un listino attivo lo porta**: un listino dell'azienda, per l'utility del cliente, in vigore alla data operativa;
3. **è merce ordinabile**: passa lo stesso controllo che giudica una riga d'ordine scritta da un operatore. Restano
   fuori, quindi, l'articolo ritirato, quello che è solo componente, il kit senza distinta.

Anche questa regola sta in una funzione sola, usata da catalogo, scheda, carrello e conferma: un articolo che esce
dalla vetrina mentre è in un carrello diventa una riga che non si può confermare, e si toglie.

**Che cosa si può mettere in vendita.** Solo **merce**: un servizio o un onere non entrano. E un articolo
**ritirato** non entra con una riga nuova; la riga che c'era prima del ritiro resta e si può ancora salvare, ma il
cliente non lo vede (condizione 3). Togliere dalla vendita vale sempre. Quando l'operatore cerca l'articolo da
mettere in vendita, l'elenco propone prima quelli ammessi; gli esclusi restano in fondo, spenti e col motivo, così
chi cerca un codice preciso sa perché non lo può scegliere. Elenco e salvataggio leggono la stessa regola, quella
delle righe di ogni documento ([catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi)),
quindi non possono dire due cose diverse.

### 3.1 La riga comune e la riga dell'azienda

Per ogni articolo ci può essere una riga **comune a tutte le aziende** (senza azienda) e una riga **per azienda**.
Quando ci sono tutte e due **vince quella dell'azienda**, anche per togliere dalla vendita un articolo che la scelta
comune mette in vendita.

| Riga | Chi la scrive |
| --- | --- |
| dell'azienda | un operatore con il livello di scrittura sul negozio, per le aziende che gestisce |
| comune | il solo super admin |

Lo stesso vale per le categorie: una categoria è di un'azienda oppure comune. Una categoria non si cancella: si spegne,
e spenta non compare più nel negozio. Spegnerla non la toglie dagli articoli che la portano: riaccesa, li ritrova, anche
se nel frattempo le loro righe sono state salvate. Il cliente vede le sole categorie che hanno almeno un articolo visibile.

### 3.2 L'omaggio

Un articolo a prezzo zero non si ordina, a meno che l'azienda l'abbia segnato come **omaggio** sulla sua riga. L'omaggio
è una scelta dell'azienda: sulla riga comune non si può mettere.

### 3.3 Immagini e testi

Le immagini stanno in `catalogo.articoli_immagini`: una è la principale, ed è quella che il catalogo mostra. Il file
vive nello storage, al database arriva la sua descrizione; chi toglie un'immagine riceve la chiave del file da
cancellare. I formati ammessi sono un elenco, `config.articoli_immagini_formati`. Il cliente riceve il file delle sole
immagini degli articoli che vede: le altre rispondono come se non ci fossero.

I testi sono le descrizioni aggiuntive dell'articolo, quelle che esistono già: la scheda del negozio mostra le sole
accese, nel loro ordine.

Immagini e testi li scrive chi ha il livello di scrittura sull'**articolo**, non sul negozio.

---

## 4. Il prezzo

Il prezzo che il cliente vede è quello che l'ordine porterà. Viene dalla **porta del prezzo** (`shop.fn_prezzo`), che
chiede al risolutore dei listini e a quello dell'IVA, come fa una riga d'ordine: il listino della categoria del
cliente, le sue condizioni, il suo titolo IVA. Per un kit il prezzo è la somma dei componenti, e il kit è quello che
l'azienda ha predisposto: il cliente non ne sceglie i componenti.

Catalogo, scheda e carrello mostrano lo stesso prezzo, con la stessa risposta a tre domande:

| | |
| --- | --- |
| **ordinabile** | c'è un prezzo, e l'ordine si può confermare a quel prezzo |
| **omaggio** | il prezzo è zero su un articolo che l'azienda regala |
| **richiedibile** | non c'è un prezzo, e il cliente può chiederlo |

Quando non è ordinabile, un motivo dice perché: manca il prezzo (e allora si può chiedere), il prezzo è zero senza
omaggio, manca l'IVA. Gli ultimi due sono difetti di configurazione dell'azienda, e il cliente non può chiedere niente.

Al privato i prezzi si mostrano con l'IVA, all'azienda senza: lo dice la lettura dei clienti, e l'interfaccia sceglie
quale dei due numeri mettere in evidenza. Il database li rende sempre tutti e due.

---

## 5. Il carrello

Ogni cliente ha **un** carrello aperto, che nasce alla prima riga. Una riga per articolo: rimettere lo stesso articolo
ne cambia quantità o unità, la quantità zero toglie la riga. Le quantità seguono le regole dell'unità di vendita, le
stesse della riga d'ordine (interi, decimali, passo).

Il carrello è **del cliente, non della persona**: due persone con la veste sullo stesso cliente lavorano sullo stesso
carrello. Per questo il carrello ha una **versione**, che cresce a ogni modifica, e la conferma la chiede.

### 5.1 Lo stato di una riga

Lo stato di una riga non è scritto: si **calcola a ogni lettura**, perché dipende da cose che cambiano fuori dal
carrello (il listino, la vetrina, la data). Vale il primo che si verifica, in quest'ordine:

| Stato | Quando | Quantità e unità | Ferma la conferma |
| --- | --- | --- | --- |
| `NON_VENDIBILE` | l'articolo non si vede più | la riga si toglie soltanto | sì |
| `PRONTA` | c'è un prezzo ordinabile | libere | no |
| `NON_ORDINABILE` | prezzo zero senza omaggio, o IVA assente | libere | sì |
| `RIFIUTATA` | l'operatore ha rifiutato la richiesta di prezzo | ferme | sì, finché la riga non si toglie |
| `RISPOSTA` | l'operatore ha dato un prezzo, non scaduto | ferme | no |
| `SCADUTA` | la risposta è oltre la sua data | ferme: si richiede o si toglie | sì |
| `IN_ATTESA` | prezzo chiesto, nessuna risposta | ferme | sì |
| `SENZA_PREZZO` | nessun prezzo, nessuna richiesta | libere | sì |

`PRONTA` viene prima degli stati della richiesta: se il listino comincia a dare un prezzo a un articolo per cui il
cliente aveva chiesto, la riga torna pronta **col prezzo del listino**, qualunque cosa avesse risposto l'operatore.

### 5.2 La consegna

Il cliente sceglie l'indirizzo fra quelli che ha già in anagrafica: gli indirizzi del suo ruolo cliente e, se non ne
ha, quelli del soggetto. Fra i candidati c'è sempre anche l'indirizzo che un ordine scritto da un operatore prenderebbe
come consegna, anche quando è del soggetto e il ruolo ha indirizzi suoi. Il cliente non ne scrive di nuovi dal
negozio.

Il carrello **nasce con la consegna abituale** del cliente (§5.3) già scelta: chi ordina sempre nello stesso posto
conferma senza scegliere niente, e chi vuole un altro indirizzo per quell'ordine lo cambia nel carrello. Se
l'anagrafica non ha un indirizzo di consegna il carrello nasce senza, e la conferma lo chiede. Se l'indirizzo scelto
viene poi cancellato, il carrello torna senza consegna e la conferma si ferma.

### 5.3 Le forniture e la consegna abituale

Nel suo profilo il cliente legge **le sue forniture**: per ognuna l'utility, l'indirizzo della fornitura, la consegna
abituale e l'indirizzo di fatturazione. Le legge tutte, anche quelle per cui il negozio è chiuso.

La **consegna abituale** è dove il cliente si fa consegnare di solito:

| | |
| --- | --- |
| se il cliente l'ha scelta | l'indirizzo scelto, finché resta fra i candidati |
| altrimenti | l'indirizzo che l'anagrafica risolve per la consegna di un ordine: l'indirizzo di consegna e, se manca, quello di fatturazione |

Il cliente la cambia scegliendo fra i candidati della §5.2. La scelta è un **riferimento** all'indirizzo, tenuto in
`shop.consegne_abituali`: non scrive e non sposta nessun indirizzo dell'anagrafica. Per questo vale per i soli ordini
del negozio: un ordine scritto da un operatore continua a prendere la consegna dall'anagrafica. Vale dal carrello
successivo: quello già aperto tiene la sua consegna. Se l'indirizzo scelto viene cancellato, la scelta cade con lui e
torna a valere l'anagrafica.

A negozio chiuso la consegna abituale si legge e non si cambia: non avrebbe un ordine su cui valere. La
**fatturazione** il cliente la legge soltanto: la cambia un operatore, dall'anagrafica.

### 5.4 Chiedere il prezzo

Su una riga senza prezzo, o con la risposta scaduta, il cliente può **chiedere il prezzo**. Da quel momento quantità e
unità della riga sono ferme: la risposta dell'operatore vale per quella quantità e quella unità. Chi vuole cambiarle
toglie la riga e la rimette.

---

## 6. La conferma: dal carrello all'ordine

La conferma è **un gesto solo** in una transazione sola: controlla, scrive l'ordine con le sue righe, lo porta a
confermato, chiude il carrello. O nasce tutto, o non nasce niente.

Il cliente manda con la conferma **ciò che ha visto**: la versione del carrello e il totale. Se nel frattempo il
carrello è cambiato (un'altra persona, un altro dispositivo) la conferma si ferma con `E_SHOP_CARRELLO_CAMBIATO`; se è
cambiato il totale (un listino entrato in vigore) con `E_SHOP_TOTALE_CAMBIATO`. In tutti e due i casi il cliente
rilegge e decide di nuovo: nessuno ordina a un prezzo che non ha visto.

I motivi che fermano la conferma stanno in **una check sola** (`shop.fn_check_carrello_confermabile`). La legge il
carrello, per dire in anticipo se è confermabile e perché no, e la legge la conferma, che solleva il primo: il
pulsante spento e l'errore dicono la stessa cosa. Nell'ordine: carrello vuoto; una riga non più vendibile; rifiutata;
in attesa; scaduta; senza prezzo; non ordinabile; consegna mancante.

Confermare due volte lo stesso carrello non fa due ordini: la seconda rende lo stesso ordine.

### 6.1 Che ordine nasce

* Un ordine di vendita **confermato**, col canale di origine `SHOP` e il carrello come sorgente.
* Le righe portano il prezzo del risolutore con la sua origine, qualunque sia (anche il prezzo di una riga del
  contratto del cliente), oppure la risposta dell'operatore con origine `MANUALE`. Un kit entra coi suoi componenti, come per l'operatore.
* La consegna è l'indirizzo del carrello: quello abituale, o quello che il cliente ha scelto per quell'ordine. La
  fatturazione è risolta come per ogni ordine.
* Termine e modalità di pagamento **non** si scrivono: il cliente non ha detto niente, e la fattura li prende dal
  cliente.

L'ordine lo scrive il verbo del carrello **per conto** del cliente. Il cliente, da sé, non scrive nessuna tabella
dell'azienda: la regola che tiene ogni scrittura dentro il perimetro di chi scrive ammette la veste cliente solo
dentro quel verbo, e solo per l'azienda del suo conto. Come funziona è in
[Architettura permessi e autorizzazioni](architettura-permessi-e-autorizzazioni.md).

### 6.2 Due effetti che prima venivano solo da un operatore

La prima conferma di un cliente **blocca il cambio d'azienda del suo conto**, e rende **non cancellabile l'indirizzo
scelto** quando è un indirizzo del suo ruolo cliente: sono le regole di ogni ordine, che adesso scattano anche per un
gesto del cliente. Un indirizzo del soggetto resta cancellabile: l'ordine ne tiene la fotografia. Il dettaglio è in
[Gestione degli indirizzi](gestione-degli-indirizzi.md).

### 6.3 Che cosa manca all'ordine appena nato

La **stampa**. L'ordine dell'operatore la produce quando viene emesso; quello del negozio nasce confermato senza PDF,
e lo riceve dal processo delle mail (§8). Se quel processo fallisce, l'ordine resta valido e senza stampa finché un
operatore non lo fa ripartire, oppure non la produce da sé con «Genera il PDF», in «Documenti PDF» dell'ordine: la mail,
quando riparte, usa quella.

### 6.4 «I miei ordini» e il PDF

Il cliente rilegge i suoi ordini in un elenco a pagine, dal più recente, che può restringere a un **periodo** sulla
data dell'ordine (estremi compresi): il conto degli ordini è quello del periodo. Ci sono anche gli ordini scritti da
un operatore, mai le bozze. Elenco e dettaglio dicono **da dove è nato** ogni ordine, col suo canale di origine:
`SHOP` per quello confermato dal cliente nel negozio, un altro valore per quello scritto da un operatore. Lo schermo
segna i soli ordini che non vengono dal negozio.

Dal dettaglio di un ordine **scarica il PDF**, quando c'è: il dettaglio dice se c'è, e se manca il pulsante resta
spento col suo motivo. La lettura non produce la stampa: l'ordine del negozio la riceve dal processo delle mail (§8).
Esce l'ultima stampa valida **dell'ordine**: se lo stesso documento avesse stampe di un altro tipo (un allegato, un
foglio a uso interno), quelle al cliente non escono, nemmeno se sono più recenti.
Lo stesso vale per il PDF di una **fattura**, con una regola in più: esce solo dopo l'invio della fattura allo SDI,
come la sua mail ([Documenti e stampe](documenti-e-stampe.md)). Un documento di un altro, un ordine in bozza, una
fattura non ancora inviata e un documento che non esiste rispondono allo stesso modo: non trovato. È la stessa
regola con cui il cliente legge ordini e fatture
([Accessi e vesti](architettura-multi-face-auth.md)): ciò che non è ancora uscito dall'azienda per lui non c'è.

### 6.5 «Le mie fatture»

Il cliente legge le fatture dei suoi conti **dopo che sono state inviate**: una bozza, una fattura emessa ma non ancora
inviata e la fattura di un altro per lui non esistono, e rispondono tutte allo stesso modo (`E_FATTURA_NON_TROVATA`).
Ci sono anche le note di credito. Le legge a negozio chiuso e a fornitura finita, come gli ordini.

In testa alla pagina c'è **quanto resta da pagare**, un conto per valuta: da pagare, di cui scaduto, e il credito che
il cliente ha (una nota di credito non ancora usata, un pagamento in più). Una valuta compare se c'è qualcosa da
pagare o un credito.

L'elenco è a pagine, dalla più recente, e si restringe a un **periodo** sulla data della fattura e a un **filtro**:

| Filtro | Che cosa tiene |
| --- | --- |
| `TUTTE` | tutte |
| `DA_PAGARE` | quelle con un residuo da pagare |
| `SCADUTE` | quelle con una parte scaduta |

Ogni fattura porta il totale da pagare, il residuo, la parte scaduta, la prossima scadenza e uno **stato del
pagamento**:

| Stato | Che cosa vuol dire |
| --- | --- |
| `PAGATA` | non resta niente |
| `DA_PAGARE` | resta qualcosa, e niente è scaduto |
| `SCADUTA` | resta qualcosa, e una parte è scaduta |
| `A_CREDITO` | il residuo è a favore del cliente |

Una rata è **scaduta** quando ha un residuo e la sua data di scadenza è passata: il giorno della scadenza non è
ancora scaduta. Il giorno è quello operativo dell'azienda. La parte scaduta di una fattura non supera mai il suo
residuo. Il residuo è lo stesso che legge l'operatore ([Gestione dei pagamenti](gestione-dei-pagamenti.md)): per il
cliente non c'è un secondo conto.

Il **dettaglio** aggiunge imponibile, imposta e riepilogo per aliquota, le rate una per una, e ciò che ha regolato
la fattura, diviso in due: i **pagamenti** (denaro arrivato su un conto, alle poste o in cassa) e gli **altri
regolamenti** (un fondo, una compensazione con un altro documento, un movimento registrato senza un centro di
riscossione). Così il cliente che ha pagato meno del totale
vede perché la fattura risulta chiusa.

**La fattura per mail.** Dall'elenco e dal dettaglio il cliente chiede di ricevere la fattura per mail. La mail parte
all'indirizzo che l'anagrafica ha per lui, non a uno scritto sul momento, e allega la stampa che già esiste: la
richiesta non produce una stampa nuova. Ogni riga dice prima del clic se la richiesta si può fare, e se no perché:

| Motivo | Quando |
| --- | --- |
| `E_PORTALE_MAIL_SENZA_PDF` | la fattura non ha una stampa che può uscire |
| `E_PORTALE_MAIL_SENZA_CONTATTO` | l'anagrafica non ha un indirizzo email per il cliente |
| `E_PORTALE_MAIL_GIA_RICHIESTA` | una richiesta è ancora aperta |

Il cliente legge a che punto è l'ultima richiesta: nessuna, in corso, inviata, fallita. Dopo un esito, buono o
cattivo, può chiederla di nuovo. Ogni richiesta resta scritta, con chi l'ha fatta e quando; l'operatore le legge, per
le sue aziende. Come la mail parte è al §8.

---

## 7. Le richieste di prezzo, dal lato dell'operatore

Le richieste aperte stanno in una lista, **Richieste di prezzo del negozio**: una riga per riga di un carrello aperto
di cui il cliente ha chiesto il prezzo, con lo stato che legge il cliente. L'operatore ha due gesti, che chiedono
l'azione `rispondi_prezzo_negozio`:

| Gesto | Che cosa fa |
| --- | --- |
| **rispondi** | dà un prezzo, per unità della riga e senza IVA, e una data fino a cui vale. Il prezzo è maggiore di zero, la data non è passata |
| **rifiuta** | chiude la richiesta con un motivo, obbligatorio, che il cliente legge sulla riga |

Si decide solo una riga `IN_ATTESA`. Una riga che non c'è, quella di un carrello già confermato e quella di un'altra
azienda rispondono allo stesso modo: non trovata.

Il prezzo dato **non entra nel listino**: vale per quella riga di quel carrello, fino alla sua data. Per vendere
quell'articolo a tutti si mette nel listino, e da lì in poi le richieste aperte si chiudono da sole (§5.1).

Una richiesta esce dalla lista quando il cliente conferma il carrello, toglie la riga, o la rimette con un'altra
quantità.

---

## 8. Le mail al cliente

Tre mail partono senza che un operatore le scriva:

| Mail | Quando |
| --- | --- |
| la **conferma dell'ordine**, con la stampa allegata | dopo la conferma del carrello |
| l'**avviso** che una richiesta di prezzo ha una risposta, o un rifiuto | dopo il gesto dell'operatore, se il carrello è ancora aperto |
| la **fattura**, con la stampa allegata | quando il cliente la chiede (§6.5) |

Non partono nella transazione del cliente o dell'operatore: le prepara **dopo** un processo per azienda
(`invia_conferme_negozio`), col suo utente tecnico. L'ordine nasce comunque, anche se la mail non partirà mai.

Il processo legge il lavoro da fare, prepara la stampa e la bozza della mail, lega la bozza al lavoro **prima** di
confermarla, la conferma e segna l'invio come partito. La bozza legata prima serve a non mandare due mail: se il
processo cade a metà, al giro dopo riparte dalla stessa bozza. A spedire davvero è il processo delle mail di sempre.

Lo stato che l'operatore legge ha quattro valori:

| Stato | Che cosa vuol dire |
| --- | --- |
| `DA_FARE` | il processo non l'ha ancora preparata |
| `IN_INVIO` | la bozza è confermata, la posta non ha ancora detto l'esito |
| `SPEDITA` | la posta l'ha spedita |
| `FALLITA` | il processo si è fermato dopo i suoi tentativi, oppure la posta non è riuscita a spedire |

Quanti tentativi fa il processo prima di fermarsi è un parametro (`SHOP_INVIO_MAX_TENTATIVI`), che un'azienda può
cambiare per sé. Una mail fallita non riparte da sola: un operatore la **fa ripartire**, dall'ordine per la conferma e
dalla richiesta per l'avviso, e il conto dei tentativi ricomincia.

La mail della fattura segue lo stesso giro, con tre differenze. Il processo **non produce la stampa**: allega quella
che la fattura ha già, e se nel frattempo non può più uscire il tentativo fallisce. A farla ripartire è **il cliente**,
con una richiesta nuova: la richiesta fallita resta com'è, e non c'è un gesto dell'operatore. E una richiesta spedita
non ha uno stato suo: che la mail sia arrivata lo dice la posta.

Le mail del negozio sono **dell'azienda**, non di un reparto né di una persona. La posta ha per questo un ambito suo,
`AZIENDA`, che il solo processo del negozio può usare: la mail la vede chiunque lavori dentro quell'azienda, e porta
l'indirizzo dell'azienda come indirizzo a cui rispondere. È l'email che l'apertura del negozio chiede (§2).

Come un processo prepara e conferma una mail senza essere un operatore è in [Gestione mail](gestione-mail.md); chi è
l'utente tecnico e come nasce per un'azienda nuova è in
[I lavori automatici](processi-automatici-classe-e-identita.md).

---

## 9. Il cliente sospeso e il cliente da verificare

Il negozio vende ai clienti in fornitura, e un cliente **sospeso** è ancora in fornitura: il suo ordine nasce
confermato come gli altri. A fermarsi è la **bolla**. Sono due i motivi per cui una bolla non si emette, e valgono
per ogni bolla, anche scritta da un operatore:

| Motivo | Come si scioglie |
| --- | --- |
| il soggetto è **da verificare** | si verifica il soggetto |
| il cliente del conto è **sospeso**, e la vendita non è stata confermata | un operatore **conferma la vendita**, sull'ordine o, per una bolla senza ordine, sulla bolla |

La conferma della vendita è un gesto di chi può emettere un ordine, e lascia scritto chi l'ha fatta e quando. I
dettagli del freno sono in [Gestione DDT](gestione-ddt.md).

---

## 10. Chi può fare che cosa

Il negozio è un'**area funzionale sua**, distinta dalle vendite: chi cura la vetrina non per questo emette ordini, e chi
emette ordini non per questo cambia la vetrina. «Livello di scrittura sul negozio» è il livello `TUTTO` su quell'area.
L'azione `rispondi_prezzo_negozio` sta nella stessa area ed è distinta dal prezzo manuale sui documenti di vendita.

| Gesto | Chi |
| --- | --- |
| leggere catalogo e carrello, mettere, chiedere il prezzo, confermare | la veste cliente, per i clienti dei suoi conti |
| leggere le forniture, scegliere la consegna abituale, scaricare il PDF di un ordine o di una fattura | la veste cliente, per i clienti dei suoi conti |
| leggere le fatture inviate e quanto resta da pagare, chiedere una fattura per mail | la veste cliente, per i suoi conti |
| mettere in vendita un articolo, scrivere una categoria | l'operatore col livello di scrittura sul negozio, per le sue aziende |
| la riga e la categoria comuni a tutte le aziende | il super admin |
| scrivere immagini e testi di un articolo | l'operatore col livello di scrittura sull'articolo |
| rispondere o rifiutare una richiesta di prezzo | l'operatore con l'azione `rispondi_prezzo_negozio` |
| far ripartire la conferma per mail di un ordine | l'operatore col livello di scrittura sul negozio |
| far ripartire l'avviso di una risposta al prezzo | l'operatore con l'azione `rispondi_prezzo_negozio` |
| confermare la vendita a un cliente sospeso | l'operatore che può emettere un ordine |
| preparare le mail | il solo utente tecnico del processo, per la sua azienda |

Il cliente non legge e non scrive le tabelle del negozio: passa solo dalle funzioni, che decidono per lui che cosa può
vedere. L'operatore le legge, per le sue aziende, e le scrive solo coi verbi.

Per l'operatore il negozio è una **voce sua del menu**, «Negozio», con tre pagine: la vetrina (gli articoli in vendita),
le categorie e le richieste di prezzo. Chi ha il solo negozio ci entra senza avere le vendite. Nelle due liste della
vetrina le righe comuni a tutte le aziende stanno accanto a quelle dell'azienda: chi non è super admin le legge, e il
gesto per cambiarle è spento col suo motivo.

---

## 11. Che cosa il negozio oggi non fa

* **Non incassa.** Non c'è pagamento online né ricevuta: l'ordine nasce senza pagamento, e si paga la fattura come per
  ogni altra vendita.
* **Non mostra la disponibilità di magazzino**, e non la controlla alla conferma.
* **Non ordina per prezzo** il catalogo: l'ordine è per descrizione.
* **Non gestisce i resi**, e i testi che il database rende sono in una lingua sola.
* **Il cliente non sceglie i componenti di un kit**, né il termine di pagamento.
* **Non scrive indirizzi**: la consegna, anche quella abituale, è fra quelli che l'anagrafica ha già.
* **Non manda la fattura a un indirizzo scelto dal cliente**: la mail va all'indirizzo che l'anagrafica ha per lui.
