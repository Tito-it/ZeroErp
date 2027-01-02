## 📘 Documentazione Concettuale – Vista `vendite.vw_situazione_merce_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe d'ordine, e le loro date di consegna
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — i legami da cui viene il residuo
>
> Approfondimento viste:
>
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — il conto per singola riga di bolla, che questa raccoglie
>
> Approfondimento funzioni:
>
> * [vendite.fn_situazione_merce_ordine](/dbzero/vendite/funzioni/fn_situazione_merce_ordine) — dove sta il calcolo, e come chiederlo per un documento solo
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — ciò che un reso riapre
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — le date di consegna e il ritardo

---

### 🎯 Scopo Principale

Risponde a «come sta questa riga d'ordine?» in una riga sola: quanto è uscito, quanto è tornato, quanto è stato fatturato, quanto resta da spedire, se è in ritardo, e che cosa c'è da fare.

Una riga per ogni riga d'ordine attiva **di merce**, comprese quelle mai spedite. Le righe-onere non ci sono: non si spediscono e non hanno una situazione merce.

---

### La vista è la funzione senza filtro

Il calcolo sta in [vendite.fn_situazione_merce_ordine](/dbzero/vendite/funzioni/fn_situazione_merce_ordine). Questa vista la chiama per **tutte** le righe d'ordine.

⭐ Chi vuole un ordine, o una bolla, chiama la funzione: la vista somma le partite di tutti gli ordini, e filtrarla dopo dà lo stesso risultato pagando tutto. Il pannello «Situazione merce» fa così.

⚠️ Le colonne sono elencate per nome, e `ordinato` riprende la sua scala: una funzione che restituisce una tabella la perde, e una proiezione generica cambierebbe il tipo in silenzio.

---

### È l'unica lettura per riga d'ordine

Serve a una persona che guarda un ordine, e a una macchina che vuole la stessa risposta. Tre cose la distinguono da un semplice contatore «tenuti meno fatturati», e vanno conservate:

* **contiene le righe mai spedite**: parte dall'ordine, non dalle spedizioni;
* **non appiattisce i «non si applica»**: una merce che non si fattura non diventa «da fatturare»;
* **traduce il saldo**: dice che cosa fare. Se lo rifacesse chi legge, due traduzioni divergerebbero.

⭐ Non è sul percorso della fatturazione. Le quantità che finiscono in fattura le dosa la partita, riga di bolla per riga di bolla: questa vista può restare parlante senza rischiare di cambiare un numero in fattura.

---

### ⭐ Il saldo guarda solo la merce uscita davvero

`differenza` è la somma dei saldi delle spedizioni. Ciò che è stato fatturato prima di partire resta fuori, in `fatturato_anticipato`.

```text
ordine 10 · spediti 4 · fatturati 10 alla conferma

tenuti − fatturati ......  −6  →  «6 da accreditare»   ✗
questa vista ............   0  →  «tutto in pari»
                         fatturato in anticipo 6 · da spedire 6
```

Di quello che è uscito non c'è nulla in sospeso; ne restano 6 da spedire, già fatturati.

---

### ⚠️ «Da spedire» è il residuo dell'ordine, non «ordinato meno consegnato»

`da_spedire` usa la formula che decide se un ordine è evaso: ordinato, meno evaso, più ciò che un reso ha riaperto. Non ne esiste una seconda.

```text
ordine da 21 · spediti tutti e 21 · 3 tornati indietro da rispedire

ordinato − consegnato ...  0   →  «niente da spedire»   ✗
il residuo dell'ordine ..  3   →  l'ordine deve ancora 3
```

⭐ Il `consegnato` di una partita comprende le riconsegne, cioè la stessa merce che esce due volte: non si confronta con la quantità ordinata.

---

### ⭐ Un ordine in bozza non impegna nessuno

Una bozza è una proposta, un ordine annullato è una proposta morta. «Quanto resta da spedire?» lì non ha risposta: non zero, **nessuna**, perché nessuno aspetta quella merce.

**La regola**: la riga è impegnata da quando l'ordine arriva allo stato di emissione, e finché non è annullato. Sotto quella soglia `da_spedire` è vuoto e lo stato dice `NON_IMPEGNATA`.

* **La riga resta**, con la sua quantità ordinata. Il pannello si apre dentro un ordine: senza le righe non si distinguerebbe «qui non c'è niente da fare» da «qui non sto vedendo niente».
* **La merce uscita vince sempre.** Se la riga ha anche una sola spedizione, lo stato è quello del saldo, anche su un ordine annullato: il conto è reale.
* **La soglia si legge dal vocabolario degli stati**: la colonna che marca l'emissione, e l'ordine degli stati. ⚠️ Quell'ordine nasce per mostrare gli stati, non per il ciclo di vita: che sotto la soglia ci sia solo la bozza lo verifica un test.

---

### Gli stati

| `stato` | Significa |
|---|---|
| `NON_IMPEGNATA` | l'ordine è in bozza, o annullato, e non è uscito niente |
| `NON_SPEDITA` | l'ordine è confermato, ma non è ancora uscito niente |
| `PAREGGIATA` | di ciò che è uscito, non c'è nulla in sospeso |
| `DA_FATTURARE` | c'è merce consegnata e non ancora fatturata |
| `DA_ACCREDITARE` | è stato fatturato più di quanto il cliente tenga |
| `NON_FATTURABILE` | quella merce non si fattura, e non per dimenticanza |
| `NON_MISURABILE` | il conto non si riesce a fare |

⭐ **`NON_SPEDITA`, e non «da spedire».** `stato` dice che cosa c'è da fare **sul saldo**. L'arretrato di spedizione è un'altra domanda, e sta in `da_spedire`, che vale anche per le righe spedite a metà.

---

### ⚠️ Vuoto non è zero

**Zero** è un'affermazione: ho guardato, e non c'è niente da fare. **Vuoto** è un'astensione: la domanda non si applica.

* `differenza` è vuota quando la riga non è ancora uscita, quando tutta la merce uscita è su documenti che non si fatturano (conto visione, campionatura, trasferimento), o quando il conto non si sa fare.
* `da_spedire` è vuoto quando l'ordine non impegna.
* `giorni_ritardo` è vuoto quando non c'è niente da spedire, o nessuna data è dichiarata.

⛔ Chi legge questa vista non trasforma il vuoto in zero: manderebbe un operatore a fatturare un conto visione, o gli metterebbe in coda una spedizione che nessuno ha chiesto.

---

### Il ritardo

Il ritardo non è «oggi è dopo la data richiesta»: è «oggi è dopo la data di riferimento, **e resta merce da spedire**». Sta qui perché qui stanno il residuo e la soglia dell'impegno: calcolarlo altrove vorrebbe dire ricalcolarli.

* **La data di riferimento è la promessa** (`data_consegna_confermata`); se non c'è, la richiesta del cliente. Se a una richiesta per il giorno 1 abbiamo risposto «il 15», il 10 non siamo in ritardo.
* **`0`** vuol dire che c'è da spedire e non è tardi; un numero sono i giorni di ritardo.
* «Oggi» è la **data operativa** del sistema, non l'orologio della sessione.

---

### Quando il conto non si fa

* **Una spedizione che serve due righe d'ordine** non si ripartisce d'ufficio: la riga si dichiara non misurabile. Meglio «non lo so» di un numero inventato.
* **Un kit di cui manca il coefficiente** rende non misurabile la sua riga.
* **Le riconsegne non si contano due volte**: i pezzi rispediti rientrano nel conto della spedizione d'origine.

---

### Chi vede che cosa

La vista gira con i permessi di chi interroga: di un ordine fuori dal perimetro non mostra niente.

⛔ Il legame con la testata dell'ordine non è decorativo e non si toglie: porta lo stato, e fa sparire la riga di un ordine che chi legge non vede. Senza, una riga potrebbe uscire coi conti a zero, cioè «non ho il permesso di saperlo» presentato
come «non c'è niente da fare».

⚠️ Chi ridefinisce la vista deve riscrivere l'opzione `security_invoker`: non si vede nella definizione, e una riscrittura la perde in silenzio.

---

### Test

* `db/pgtap/vendite/test-vw-situazione-merce-ordine-v1.sql` — il residuo, gli stati, la soglia dell'impegno, il perimetro.
* `db/pgtap/vendite/test-situazione-merce-ritardo-v1.sql` — le due date e il ritardo.
* `db/pgtap/vendite/test-fn-situazione-merce-ordine-chiusura-v1.sql` — la vista e la funzione dicono la stessa cosa.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — gli oneri restano fuori.

---

### Note di migrazione

* 2026-08-17 — nasce accanto a un contatore grezzo, `vw_contatore_merce`.
* 2026-08-18 — la soglia dell'impegno: prima una bozza mostrava la quantità ordinata come arretrato.
* 2026-09-13 — le due date e il ritardo (brief-db-modifiche-certe-ciclo-vendita-e-articolo).
* 2026-09-21 — il calcolo passa alla funzione, la vista ne è la proiezione (brief-db-partita-merce-per-documento).
* 2026-09-22 — `vw_contatore_merce` è ritirata: non la leggeva più nessuno.
* 2026-11-03 — le righe-onere restano fuori (brief-db-addebito-trasporto-ordine).
* 2026-11-14 — la soglia si legge dalla colonna che marca l'emissione, non dal codice `CONFERMATO`.

---

{% include-markdown "signature-core.md" %}
