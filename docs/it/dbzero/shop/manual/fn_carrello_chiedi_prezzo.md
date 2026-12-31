## 📘 Documentazione Concettuale – Funzione `shop.fn_carrello_chiedi_prezzo`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — la riga su cui la richiesta resta scritta
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista) — dove l'operatore trova la richiesta
>
> Approfondimento funzioni:
>
> * [shop.fn_prezzo](/dbzero/shop/funzioni/fn_prezzo) — dice se il prezzo di quell'articolo si chiede
> * [shop.fn_richiesta_prezzo_rispondi](/dbzero/shop/funzioni/fn_richiesta_prezzo_rispondi) — la risposta dell'operatore
> * [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta) — il rifiuto dell'operatore
> * [shop.fn_carrello_metti](/dbzero/shop/funzioni/fn_carrello_metti) — ferma quantità e unità dalla richiesta in poi
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — chiedere un prezzo dal carrello

---

### 🎯 Scopo Principale

`shop.fn_carrello_chiedi_prezzo` è il verbo con cui il cliente **chiede all'azienda il prezzo** di una riga del carrello
che non ne ha uno.

---

### Quando si può chiedere

Si chiede per una riga senza prezzo, e per una riga la cui risposta è scaduta («chiedi di nuovo»). In tutti e due i casi
solo se `shop.fn_prezzo` dice che quel prezzo si chiede: non si chiede il prezzo di un kit, di un articolo senza
aliquota, né di un articolo a zero che non è un omaggio.

Non si chiede due volte: una riga già in attesa, con una risposta valida o rifiutata non è richiedibile.

---

### Che cosa succede alla riga

La riga passa in attesa, e da quel momento quantità e unità sono ferme: l'operatore risponderà per quelle. Chiedere di
nuovo su una riga scaduta cancella la risposta vecchia.

La richiesta non apre una pratica e non avvisa nessuno: l'operatore la trova nella lista delle richieste di prezzo.

---

### ⚠️ Una richiesta ferma la conferma

Finché una riga è in attesa il carrello non si conferma. Il cliente che non vuole aspettare toglie la riga e conferma
il resto.

---

### Codici errore

* `E_CLIENTE_NON_TROVATO`, `E_SHOP_NEGOZIO_CHIUSO` — chi chiede non ha quel cliente, o il negozio non è aperto per lui.
* `E_SHOP_RIGA_NON_TROVATA` — la riga non è del carrello aperto del cliente.
* `E_SHOP_PREZZO_NON_RICHIEDIBILE` — la riga ha già un prezzo, è in attesa, rifiutata, non più in vendita, senza
  aliquota, oppure è un kit.

---

### Test

* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (1-4) — la richiesta, la seconda richiesta rifiutata, la riga ferma, la conferma ferma.
* `db/pgtap/shop/test-negozio-risposta-scaduta-v1.sql` (5) — chiedere di nuovo su una riga scaduta.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (14) — l'articolo a zero senza omaggio non si chiede.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
