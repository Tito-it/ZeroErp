## 📘 Documentazione Concettuale – Funzione `shop.fn_carrello_conferma`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello che si chiude
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine che nasce
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la riga `CARRELLO_NEGOZIO`, la provenienza dell'ordine
>
> Approfondimento funzioni:
>
> * [shop.fn_carrello](/dbzero/shop/funzioni/fn_carrello) — da cui vengono la versione e il totale da rimandare
> * [shop.fn_check_carrello_confermabile](/dbzero/shop/funzioni/fn_check_carrello_confermabile) — i motivi che la fermano
> * [shop.fn_carrello_righe_calcolate](/dbzero/shop/funzioni/fn_carrello_righe_calcolate) — le righe col prezzo che vale
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — scrive lo stato dell'ordine
> * [script.fn_resolve_indirizzo_slot](/dbzero/script/funzioni/fn_resolve_indirizzo_slot) — risolve l'indirizzo di fatturazione
> * [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init) — i componenti del kit sull'ordine
> * [shop.fn_ordine](/dbzero/shop/funzioni/fn_ordine) — la forma in cui l'ordine è reso
> * [shop.fn_invio_lavoro](/dbzero/shop/funzioni/fn_invio_lavoro) — da qui in poi la conferma per mail è lavoro del processo
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — dal carrello all'ordine
> * [Gestione ordini](/guide/gestione-ordini) — la conferma dell'ordine e i suoi guard

---

### 🎯 Scopo Principale

`shop.fn_carrello_conferma` trasforma il carrello aperto di un cliente in un **ordine di vendita già confermato**.

È l'unica strada con cui una veste `CLIENTE` scrive un ordine.

---

### ⭐ L'ordine nasce confermato, senza una bozza

Per l'operatore un ordine è prima una bozza e poi si conferma. Per il cliente la bozza è il carrello: alla conferma
l'ordine nasce e passa a confermato nella stessa transazione.

Il passaggio di stato fa valere gli stessi controlli della conferma di un ordine scritto da un operatore. Cambia il
permesso: non si chiede l'azione dell'operatore, perché il titolo per confermare è essere il cliente di quel carrello.

---

### Due protezioni: il contenuto e il prezzo

Il cliente rimanda la versione e il totale che ha letto a video.

* **La versione** ferma la conferma se il carrello è cambiato dopo la lettura, anche a parità di totale: un'altra
  persona dello stesso cliente può aver sostituito un articolo con uno di pari prezzo.
* **Il totale** ferma la conferma se nel frattempo è cambiato un prezzo. Si giudica sul totale dell'ordine appena nato,
  che è l'unico confronto che non può divergere dall'ordine: se non coincide tutto torna indietro, e l'ordine non resta.

---

### Una conferma sola, anche se arrivano in due

Il carrello viene bloccato per la durata della conferma. Due conferme insieme fanno nascere un ordine solo, e chi
conferma un carrello già confermato riceve lo stesso ordine, senza errore: un doppio tocco sul pulsante non crea due
ordini.

---

### Che cosa porta l'ordine

* conto, cliente, utility e azienda sono quelli del cliente del carrello;
* il canale è `SHOP`, e il carrello è la provenienza della testata;
* la consegna è l'indirizzo scelto; la fatturazione si risolve come per ogni ordine;
* ogni riga porta la quantità nell'unità scelta dal cliente e il prezzo riportato all'unità base, così il totale
  dell'ordine coincide col totale del carrello per costruzione;
* il prezzo ha l'origine che gli dà il listino, oppure `MANUALE` quando viene dalla risposta di un operatore;
* il kit entra come sull'ordine di un operatore: a zero sulla riga, col prezzo dai componenti.

⚠️ Non scrive termine e modalità di pagamento, né il momento della fatturazione: restano da decidere a valle.

---

### La mail di conferma non parte qui

Il carrello passa a confermato con la conferma per mail da fare. Stampa e mail le prepara un processo, più tardi: se
falliscono, l'ordine resta confermato.

---

### Effetti che prima venivano solo da un operatore

La prima conferma blocca il cambio d'azienda del conto del cliente, come ogni primo documento, e rende non
cancellabile l'indirizzo scelto, perché un ordine lo usa.

---

### Codici errore

Nell'ordine in cui la conferma si ferma:

* `E_CLIENTE_NON_TROVATO`, `E_SHOP_NEGOZIO_CHIUSO` — chi chiede non ha quel cliente, o il negozio non è aperto per lui.
* `E_SHOP_CARRELLO_NON_TROVATO` — il carrello non c'è.
* `E_SHOP_CARRELLO_CAMBIATO` — la versione non è quella vista.
* `E_SHOP_CARRELLO_VUOTO`, `E_SHOP_RIGA_NON_VENDIBILE`, `E_SHOP_RIGA_RIFIUTATA`, `E_SHOP_RIGA_IN_ATTESA`,
  `E_SHOP_RIGA_SCADUTA`, `E_SHOP_RIGA_SENZA_PREZZO`, `E_SHOP_RIGA_NON_ORDINABILE`, `E_SHOP_CONSEGNA_MANCANTE` — il primo
  motivo per cui il carrello non è confermabile.
* `E_SHOP_TOTALE_CAMBIATO` — il totale dell'ordine non è quello visto.

---

### Test

* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` — i rifiuti uno per uno, la testata e le righe dell'ordine, il kit, gli indirizzi, la seconda conferma,
  il cliente che non scrive ordini da sé, il negozio che chiude.
* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (4, 20, 22-23, 29-30) — le righe che fermano la conferma, e l'ordine col prezzo dell'operatore.
* `db/pgtap/shop/test-negozio-risposta-scaduta-v1.sql` (4) — la riga scaduta ferma la conferma.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (12, 34-35) — il cliente di un altro; fuori da questo verbo il cliente non scrive righe di un'azienda.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (22) — dopo la conferma il processo trova la mail da mandare.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
