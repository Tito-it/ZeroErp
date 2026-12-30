## 📘 Documentazione Concettuale – Funzione `shop.fn_richiesta_prezzo_stato`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — la riga di cui dice lo stato
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista) — la lista che la mostra
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni) — i motivi delle azioni, che ne dipendono
>
> Approfondimento funzioni:
>
> * [shop.fn_carrello_righe_calcolate](/dbzero/shop/funzioni/fn_carrello_righe_calcolate) — la sede dello stato, la stessa del cliente
> * [shop.fn_check_richiesta_prezzo_decidibile](/dbzero/shop/funzioni/fn_check_richiesta_prezzo_decidibile) — decide su questo stato
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — lo stato di una richiesta di prezzo

---

### 🎯 Scopo Principale

`shop.fn_richiesta_prezzo_stato` dice all'operatore lo **stato di una riga** di un carrello aperto: lo stesso stato che
legge il cliente.

---

### ⭐ Un solo calcolo per cliente e operatore

Lo stato di una riga non è scritto: dipende dal listino del giorno. Se l'operatore lo ricavasse dalle sole colonne della
riga, vedrebbe «in attesa» una richiesta che per il cliente è già «pronta», perché nel frattempo il listino ha
cominciato a dare un prezzo.

Per questo la funzione non ragiona sulle colonne: chiede lo stato alla stessa sede che serve il carrello del cliente.
Una richiesta superata dal listino esce «pronta» per tutti e due, e non si può più decidere.

---

### Tre casi che rispondono uguale

Rende vuoto quando la riga non c'è, quando il suo carrello è già confermato, e quando il cliente è di un'azienda fuori
dal perimetro dell'operatore. Chi chiede non può distinguere i tre casi, e quindi non può scoprire l'esistenza di una
riga che non gli spetta.

---

### Perché gira da proprietario

Il calcolo passa dalla porta del prezzo, che l'applicazione non può chiamare. La funzione fa da sé il controllo che
altrimenti farebbe la row level security: guarda chi è l'operatore di sessione e se l'azienda del cliente è fra le sue.

---

### Codici errore

Nessuno di suo: per una riga che non spetta a chi chiede rende vuoto.

---

### Test

* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (4, 15) — lo stato della lista è quello della funzione; per l'operatore di un'altra azienda è vuoto.
* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (24-28) — la richiesta superata dal listino torna pronta e non si decide più.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
