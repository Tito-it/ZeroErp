## 📘 Documentazione Concettuale – Funzione `shop.fn_prezzo`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.articoli_vendibili](/dbzero/shop/tabelle/articoli_vendibili) — da qui viene il segno dell'omaggio
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — la riga che può portare un prezzo dato dall'operatore
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il risolutore dei prezzi, nella forma che non solleva
> * [vendite.fn_resolve_iva_riga](/dbzero/vendite/funzioni/fn_resolve_iva_riga) — il risolutore dell'IVA di riga
> * [shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista) — se l'articolo si vede: una domanda diversa
> * [shop.fn_carrello_righe_calcolate](/dbzero/shop/funzioni/fn_carrello_righe_calcolate) — mette il prezzo insieme alla richiesta della riga
> * [shop.fn_catalogo](/dbzero/shop/funzioni/fn_catalogo) — il catalogo del cliente
> * [shop.fn_carrello_conferma](/dbzero/shop/funzioni/fn_carrello_conferma) — scrive questo prezzo sull'ordine
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — il prezzo che il cliente vede
> * [Gestione listini](/guide/gestione-listini) — come nasce il prezzo di listino
> * [IVA: il risolutore di riga](/guide/iva-risolutore-di-riga) — come nasce l'aliquota

---

### 🎯 Scopo Principale

`shop.fn_prezzo` è la **porta del prezzo e dell'IVA** del negozio: dice quanto costa una unità di un articolo per un
cliente in un giorno, e che cosa il cliente ne può fare.

---

### ⭐ Una porta sola, perché il prezzo sia lo stesso ovunque

Catalogo, scheda dell'articolo, carrello e conferma chiedono il prezzo qui. È ciò che garantisce che il cliente non veda
un prezzo nel catalogo e ne paghi un altro sull'ordine.

La funzione non calcola niente di suo: chiede il prezzo al risolutore dei listini e l'aliquota al risolutore dell'IVA,
gli stessi che servono l'operatore quando scrive un ordine. Il cliente legge quindi il prezzo del suo listino e
l'aliquota che gli spetta, comprese le agevolazioni del suo soggetto.

---

### Non solleva mai per un prezzo che manca

Rende sempre una riga. Un articolo senza prezzo non è un errore: è un articolo che si vede e di cui il prezzo si può
chiedere. Per questo usa la forma del risolutore che risponde «non trovato» invece di sollevare.

---

### Che cosa se ne può fare, nell'ordine

La risposta porta anche il giudizio, col primo motivo che si verifica:

| Situazione | Si ordina | Si chiede il prezzo |
| --- | --- | --- |
| manca l'aliquota | no | no |
| manca il prezzo | no | sì, tranne per un kit |
| il prezzo è zero e l'articolo non è un omaggio | no | no |
| negli altri casi | sì | — |

Un prezzo a zero con il segno dell'omaggio è ordinabile, ed esce come omaggio. Senza il segno è un listino da
correggere.

---

### Il kit prende il prezzo dai componenti

Il prezzo di un kit è la somma dei suoi componenti, ciascuno al proprio prezzo per la quantità che la distinta prevede:
è la stessa regola con cui il prezzo nasce sull'ordine. Se un componente non ha prezzo, il kit non ha prezzo.

⚠️ Il prezzo di un kit non si chiede: non c'è un numero solo a cui un operatore possa rispondere. E si calcola nella
sola unità base del kit.

---

### ⚠️ Che cosa non guarda

* **Se l'articolo si vede.** Lo dice `shop.fn_articoli_in_vista`. Un articolo può avere un prezzo e non essere in
  vendita, o essere in vendita senza prezzo.
* **La risposta di un operatore.** Il prezzo dato a una riga del carrello lo conosce la riga: lo mette insieme a questo
  `shop.fn_carrello_righe_calcolate`. Per quel caso la funzione rende l'aliquota anche quando il prezzo manca.

---

### Gira da proprietario, dentro le funzioni del negozio

Il cliente non legge listini né titoli IVA. La funzione non è chiamabile dall'applicazione: la chiamano le letture e i
verbi del negozio, che prima hanno stabilito chi è il cliente e che il negozio è aperto per lui.

---

### Codici errore

Nessuno: il prezzo che manca e l'aliquota che manca escono come motivo nella risposta, non come errore.

---

### Test

* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (2-3, 6, 13-15, 25-26) — il prezzo del listino del cliente, il prezzo con l'IVA, lo zero e l'omaggio, il
  kit, l'aliquota del titolo IVA del cliente.
* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (6-8, 15-16, 20-21) — i motivi che fermano la conferma; il prezzo scritto sull'ordine, anche per il kit.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — l'applicazione non la esegue.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
