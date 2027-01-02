## 📘 Documentazione Concettuale – Funzione `vendite.fn_situazione_merce_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine) — la stessa cosa senza filtro, e il significato di ogni colonna
>
> Approfondimento funzioni:
>
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — la partita da cui somma
> * [vendite.fn_af_merce_per_riga](/dbzero/vendite/funzioni/fn_af_merce_per_riga) — il fatturato dell'ordine, riga per riga
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — ciò che un reso riapre
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è merce

---

### 🎯 Scopo Principale

La situazione della merce per riga d'ordine, calcolata per i documenti che si chiedono: un ordine, una bolla, o più d'uno.

Che cosa vuol dire ogni colonna è spiegato nella vista, che chiama questa funzione senza filtro. Qui sta come si chiede.

---

### Che cosa si può chiedere

| Si chiede per | Escono |
| --- | --- |
| bolle (`p_ddt_ids`) | le righe d'ordine che quelle bolle hanno **toccato** con un legame |
| ordini (`p_ordine_ids`) | tutte le loro righe attive di merce |

* **Tutti e due vuoti (`NULL`)**: tutte le righe attive di merce. È come la chiama la vista.
* **Un elenco vuoto** non chiede niente, e non esce niente. Vuoto non è «tutte».
* **Tutti e due valorizzati**: l'unione.

Ordine e significato sono gli stessi di `vendite.fn_partite_merce`.

---

### ⚠️ Chiedere una bolla non dà «la parte di quella bolla»

Dà la situazione **intera** delle righe d'ordine che la bolla ha toccato. Un ordine spedito in tre volte, chiesto dalla bolla di mezzo, risponde «consegnato 30, tre partite», non «10, una».

È ciò che serve al pannello: chi apre una bolla vuole sapere come sta l'ordine.

---

### Solo merce

Le righe-onere non hanno una situazione merce: non si spediscono e non hanno una partita. Restano fuori comunque si chieda, anche quando una bolla le ha toccate col legame dell'onere.

---

### Perché il numero è giusto anche leggendo poco

La situazione di una riga è la somma delle sue partite. Le partite si chiedono **per ordine**, e un ordine porta tutte quelle delle sue righe: la somma è completa per costruzione.

Una partita che evade più righe d'ordine sta sotto una sola, la prima, e si dichiara non misurabile.

Il resto si legge per le sole righe in uscita: i legami di evasione, e il fatturato dell'ordine cercato con la chiave di ciascuna riga.

---

### ⚠️ Scelte di forma che non sono stile

* **Il corpo è scritto in forma compilata** (`BEGIN ATOMIC`): il database conosce le dipendenze, e il presidio che pretende i permessi di chi legge su ogni vista con dati riservati riesce ad attraversare la funzione. Il prezzo: una colonna nuova
  vuole ricreare funzione e vista.
* **«Tutte» e «queste» sono due rami distinti**, mai una condizione sola con un «oppure»: con una condizione sola il database leggerebbe tutto anche per un ordine.
* **Una bolla senza legami chiede zero righe.** L'elenco degli ordini, calcolato dentro la funzione, in quel caso è vuoto e non assente: assente vorrebbe dire «tutte», cioè il costo che la funzione esiste per evitare.

---

### La riga impegnata

`da_spedire` c'è solo sulla riga impegnata: l'ordine è in uno stato dall'emissione in poi, nell'ordine del vocabolario, e non in quello di annullo. Una riga di un ordine in bozza, mai spedita, esce `NON_IMPEGNATA`, con `da_spedire` vuoto.

---

### Chi vede che cosa

Gira con i permessi di chi chiama: di un ordine fuori dal perimetro non restituisce niente.

---

### Test

* `db/pgtap/vendite/test-fn-situazione-merce-ordine-chiusura-v1.sql` — l'ordine su tre bolle chiesto da quella di mezzo, la riga mai spedita, l'ordine in bozza, la riga che evade due ordini, la riconsegna, il vuoto che non è «tutte», il
  perimetro, la forma della vista.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — gli oneri restano fuori.
* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — la soglia dell'impegno segue il vocabolario.

---

### Note di migrazione

* 2026-09-21 — nasce dalla vista, che non ha un parametro e sommava le partite di tutti gli ordini per mostrarne uno (brief-db-partita-merce-per-documento).
* 2026-11-03 — solo righe di merce (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
