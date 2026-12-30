## 📘 Documentazione Concettuale – Funzione `shop.fn_carrello`

> **Ultimo aggiornamento**: 30 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — le righe
>
> Approfondimento funzioni:
>
> * [shop.fn_carrello_componi](/dbzero/shop/funzioni/fn_carrello_componi) — compone la forma, per la lettura e per i verbi
> * [shop.fn_carrello_righe_calcolate](/dbzero/shop/funzioni/fn_carrello_righe_calcolate) — stato, prezzo e importo di ogni riga
> * [shop.fn_check_carrello_confermabile](/dbzero/shop/funzioni/fn_check_carrello_confermabile) — i motivi per cui non si conferma
> * [shop.fn_cliente_di_sessione](/dbzero/shop/funzioni/fn_cliente_di_sessione) — chi è il cliente, e se il negozio è aperto per lui
> * [shop.fn_carrello_conferma](/dbzero/shop/funzioni/fn_carrello_conferma) — riceve la versione e il totale letti qui
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — il carrello a video

---

### 🎯 Scopo Principale

`shop.fn_carrello` è la lettura con cui il cliente vede il suo **carrello aperto**: le righe col loro stato e il loro
prezzo, la consegna scelta, i totali, e se il carrello si può confermare.

---

### Tutto è calcolato al momento

Il carrello non conserva prezzi né stati. A ogni lettura le righe si ricalcolano col listino e con le regole del giorno:
un articolo tolto dalla vendita, un prezzo cambiato o una risposta scaduta si vedono alla lettura successiva, senza che
nessuno abbia toccato il carrello.

I totali contano le sole righe ordinabili, e sono arrotondati come li arrotonda l'ordine: il totale che il cliente legge
è quello che l'ordine avrà.

Ogni riga porta anche il suo importo con l'IVA. La somma di questi importi può scostarsi di qualche centesimo dal totale,
che calcola l'imposta per aliquota e non per riga: quello che vale è il totale.

Con l'unità della riga esce il suo **passo**, cioè di quanto la quantità può salire o scendere. È vuoto se l'unità non ne ha uno.

---

### ⭐ Dice prima ciò che la conferma direbbe dopo

Insieme al carrello escono `confermabile` e l'elenco dei motivi per cui non lo è. Li produce la stessa funzione che la
conferma usa per fermarsi, nello stesso ordine: il pulsante spento e l'errore della conferma dicono la stessa cosa.

---

### La versione e il totale tornano indietro alla conferma

Due valori di questa lettura vanno rimandati a `shop.fn_carrello_conferma`: la versione protegge il contenuto, il totale
protegge il prezzo. Il cliente conferma ciò che ha visto, non ciò che il carrello è diventato nel frattempo.

---

### Senza carrello non è un errore

Un cliente che non ha ancora messo niente riceve la stessa forma, vuota. La consegna esce vuota anche quando l'indirizzo
scelto non è più fra quelli ammessi.

---

### Chi può chiamarla

Una veste `CLIENTE` per un suo cliente, col negozio aperto per lui. È la strada con cui il cliente legge il carrello: le
tabelle non le legge.

---

### Codici errore

* `E_CLIENTE_NON_TROVATO` — il cliente non esiste o non è di chi chiede: i due casi rispondono uguale.
* `E_SHOP_NEGOZIO_CHIUSO` — il negozio non è aperto per quel cliente.

---

### Test

* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (2, 4, 22) — non confermabile col suo motivo, il totale delle righe con la loro IVA, il carrello vuoto
  dopo la conferma.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (7, 10, 13) — un carrello per cliente, il cliente di un altro, la riga a zero non ordinabile.
* `db/pgtap/shop/test-negozio-immagine-passo-importo-v1.sql` (6-10) — il passo dell'unità della riga, l'importo con l'IVA e il suo arrotondamento.
* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (1, 16, 18, 24-26) — gli stati della riga con una richiesta di prezzo.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
