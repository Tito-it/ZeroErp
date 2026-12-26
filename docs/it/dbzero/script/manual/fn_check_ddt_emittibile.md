## 📘 Documentazione Concettuale – Funzione `script.fn_check_ddt_emittibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe che la bolla trasporta
> * [config.causali_trasporto](/dbzero/config/tabelle/causali_trasporto) — dichiara se la bolla vende e se chiede il cliente
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — spegne «Emetti» e mostra il primo motivo
> * [vendite.trgfn_ddt_guard_transizione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione) — solleva la bolla senza righe
> * [vendite.trgfn_ddt_guard_causale_emissione](/dbzero/vendite/funzioni/trgfn_ddt_guard_causale_emissione) — solleva i motivi della causale, del cliente, dei prezzi e degli oneri
> * [vendite.trgfn_ddt_guard_indirizzi_obbligatori](/dbzero/vendite/funzioni/trgfn_ddt_guard_indirizzi_obbligatori) — solleva i motivi degli indirizzi
> * [vendite.trgfn_ddt_guard_transizione_approvazione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione_approvazione) — solleva i motivi dei componenti
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — i motivi fisici della merce, accodati in fondo
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il prezzo in attesa o rifiutato
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — gli indirizzi che non sono del cliente
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il ciclo di vita della bolla

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di emettere una bolla; se si può emettere, risponde con un elenco vuoto.

La stessa risposta serve alla capability della bolla, che spegne «Emetti» e mostra il primo motivo, e ai guard
dell'emissione, che rifiutano il passaggio. Così il pulsante e il rifiuto leggono lo stesso verdetto.

La check non solleva e non scrive. Riceve la **riga** della bolla e non il suo id: i guard sono sull'aggiornamento e
devono giudicare i valori candidati, così un aggiornamento che porta insieme lo stato e la causale non viene rifiutato
sui valori vecchi. Le righe, gli indirizzi e i componenti si leggono invece dalle tabelle: l'aggiornamento della
testata non li sta cambiando.

---

### I motivi, in ordine

L'ordine è il contratto: la capability mostra il primo. Si va dalla struttura all'intento, al valore delle righe, alla
testata, ai componenti, e per ultima alla merce.

| Punto | Codice | Quando |
| --- | --- | --- |
| 1 | `E_DDT_EMISSIONE_SENZA_RIGHE` | nessuna riga attiva: non c'è niente da trasportare |
| 1-bis | `E_DDT_EMISSIONE_SOLO_ONERI` | ci sono righe attive, ma nessuna di merce: un addebito senza merce si fa in commessa |
| 2 | `E_DDT_CAUSALE_OBBLIGATORIA` | la causale di trasporto manca |
| 2-bis | `E_DDT_CLIENTE_OBBLIGATORIO` | la causale chiede un cliente e la bolla non ha il billing account |
| 3 | `E_DDT_PREZZO_NON_RISOLVIBILE` | la causale vende e una riga attiva non ha prezzo, né proprio né ereditato dalla riga d'ordine che evade |
| 3-bis | `E_DDT_RIGA_IVA_MANCANTE` | una riga attiva porta un prezzo e non ha l'aliquota, qualunque sia la causale |
| 3-ter | `E_DDT_ONERE_NON_FATTURABILE` | una riga di onere che non verrebbe mai fatturata |
| 3-quater | `E_DDT_TRASPORTO_NON_DOVUTO` | un onere di trasporto su una bolla in porto assegnato o con addebito a terzi |
| 4 | `E_INDIRIZZO_DOC_OBBLIGATORIO` | manca un indirizzo obbligatorio per l'ambito della bolla |
| 4-bis | `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` | un indirizzo d'anagrafica non è del cliente della bolla |
| 5 | `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO` | la causale vende e un componente ha il prezzo in attesa o rifiutato |
| 5 | `E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE` | la causale vende e un componente attivo non ha prezzo |
| 6 | i motivi della merce | la bolla muove merce e qualcosa nel magazzino non torna |

Le righe che contano sono quelle **attive**. Una bolla di solo trasporto resta legittima: è fatta di righe senza
prezzo, non di zero righe. Una natura di vendita sconosciuta conta come merce, e il motivo dei soli oneri non scatta.

---

### ⭐ La causale decide il prezzo, il prezzo decide l'aliquota

La causale dichiara se la bolla vende. Solo se vende si chiede che ogni riga abbia un prezzo e che i componenti siano
valorizzati e autorizzati: un conto visione o un trasferimento non producono valore, e un kit non valorizzato non deve
fermarli. Padre e figli obbediscono alla stessa dichiarazione.

L'aliquota invece segue il **prezzo** della riga, non la causale. Una riga con prezzo entra nel riepilogo IVA della
bolla, che la causale non la guarda: senza aliquota darebbe un imponibile pieno con imposta zero su un documento che
si stampa. Il controllo ha quindi lo stesso perimetro del riepilogo: guarda il prezzo scritto sulla riga, non quello
ereditato dall'ordine, perché una riga dal prezzo solo ereditato nel riepilogo non entra.

L'aliquota non è un vincolo di colonna perché lungo la catena che porta alla bolla (riga d'ordine, componenti, riga
di bolla) può mancare: un obbligo sull'ultimo anello farebbe fallire l'evasione di un ordine invece di fermare
l'emissione. In bozza il dato vuoto resta ammesso, come la causale: il documento si dichiara completo quando esce.

---

### Gli oneri della bolla

Una riga di onere (una riga la cui natura di vendita non è merce) non verrebbe mai fatturata in due casi, e il motivo
è uno solo:

* la causale della bolla non vende: la bolla non va in commessa, e l'onere con lei;
* l'onere è stato scritto a mano, senza legame a una riga d'ordine, e l'ordine di testata della bolla fattura alla
  conferma: l'ordine è già in commessa per conto suo, e la bolla non spinge niente. La copia dall'ordine ha il
  legame, ed è lecita: la fattura l'ordine.

Il controllo sta all'emissione e non all'inserimento: nella copia dall'ordine la riga nasce prima del suo legame.

Il trasporto non dovuto guarda la causale d'onere dell'articolo e la modalità di addebito della bolla: in porto
assegnato il trasporto lo paga il destinatario al vettore, con addebito a terzi lo paga un terzo, e un onere di
trasporto sulla bolla lo farebbe pagare al cliente. In porto franco, o senza modalità, il motivo non scatta.

---

### Gli indirizzi: prima che ci siano, poi che siano giusti

Il punto 4 chiede gli indirizzi marcati obbligatori per l'ambito della bolla; il 4-bis chiede che quelli presi
dall'anagrafica siano del cliente della bolla. Il predicato del 4-bis non sta qui: è la check comune degli indirizzi
del documento, la stessa che usa il guard di scrittura. All'emissione la si richiede per chi ha scritto prima del
guard e per l'indirizzo che in anagrafica è passato a un'altra fornitura.

---

### La merce in coda

Se la bolla muove merce, i motivi fisici (il magazzino, il prelievo, il registro chiuso, la disponibilità) arrivano
dalla check della merce, accodati in fondo: una bolla a cui manca la causale o il prezzo deve dire quello prima di
parlare di scaffali. Quei motivi portano anche i `valori` della frase, e li solleva il verbo del cambio di stato della
bolla col primo motivo.

---

### Chi solleva che cosa

I motivi dal punto 1 al 5 non li solleva la check: li sollevano quattro guard della bolla, ognuno per i propri codici.

* il guard della transizione: la bolla senza righe;
* il guard della causale all'emissione: soli oneri, causale, cliente, prezzo, aliquota, onere non fatturabile,
  trasporto non dovuto;
* il guard degli indirizzi obbligatori: i due motivi degli indirizzi;
* il guard dell'approvazione: i tre motivi dei componenti.

Ogni guard chiama la check intera e sceglie i propri codici. ⛔ Un motivo nuovo va aggiunto anche al guard che lo
solleva, e il codice al catalogo degli errori: altrimenti il pulsante si spegne ma la transizione passa.

---

### I componenti senza prezzo non guardano se la riga è attiva

Il motivo dei componenti senza prezzo (`E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE`) conta i componenti attivi senza
chiedere se la loro riga lo sia, mentre gli altri punti filtrano le righe attive. Il risultato è lo stesso: un
componente attivo sotto una riga spenta non può esistere. Un componente attivo vuole il padre attivo, e una riga
non si spegne finché ha componenti attivi; i due trigger generici del legame padre-figlio lo tengono insieme.

---

### Codici errore

La check non solleva: i codici della tabella sopra sono quelli che porta nei motivi. Il catalogo degli errori ne tiene
la frase.

---

### Test

* `test-fn-check-ddt-emittibile-v1.sql` — i motivi della check.
* `test-fn-genera-ddt-riconsegna-eredita-v1.sql` — l'aliquota mancante nelle quattro combinazioni di causale e prezzo,
  compresa la riga con prezzo su una causale che non vende.
* `test-ddt-componenti-senza-prezzo-v1.sql`, `test-fn-check-prezzi-autorizzati-v1.sql` — i componenti.
* `test-ddt-onere-emissione-v1.sql`, `test-ddt-trasporto-non-dovuto-v1.sql` — gli oneri.
* `test-esecutivi-ba-coppia-v1.sql` — il cliente chiesto dalla causale.
* `test-indirizzi-documento-seguono-cliente-v1.sql` — gli indirizzi del cliente.
* `test-ddt-scarico-v1.sql` — la merce in coda.

---

### Note di migrazione

* 2026-07-19 — nasce per riunire le condizioni dell'emissione sparse in quattro trigger: la capability ne conosceva una
  sola, e «Emetti» restava acceso su bolle che il guard rifiutava.
* 2026-08-19 — i motivi dei componenti si condizionano alla causale, quando il prezzo dei componenti diventa
  facoltativo.
* 2026-08-28 — l'aliquota obbligatoria sulle righe con prezzo.
* 2026-09-24 — il prezzo dei componenti in attesa o rifiutato passa alla check comune dei prezzi autorizzati, con
  codici di documento al posto del codice del guard per riga.
* 2026-09-28 — i motivi della merce, accodati dalla check della bolla che muove merce.
* 2026-12-20 — il commento della funzione nomina anche il motivo dei componenti senza prezzo. La differenza di filtro
  sulle righe spente, segnalata come caso scoperto, non lo è: lo esclude l'invariante del legame padre-figlio.
* 2026-10-09 — il cliente chiesto dalla causale.
* 2026-10-11 — gli indirizzi devono essere del cliente della bolla.
* 2026-11-03 — i due motivi degli oneri e il trasporto non dovuto.

---

{% include-markdown "signature-core.md" %}
