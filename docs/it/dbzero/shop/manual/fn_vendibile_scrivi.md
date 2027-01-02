## 📘 Documentazione Concettuale – Funzione `shop.fn_vendibile_scrivi`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.articoli_vendibili](/dbzero/shop/tabelle/articoli_vendibili) — la riga che scrive
> * [shop.articoli_vendibili_categorie](/dbzero/shop/tabelle/articoli_vendibili_categorie) — le categorie, scritte nello stesso gesto
> * [shop.categorie](/dbzero/shop/tabelle/categorie) — l'elenco da cui si scelgono
>
> Approfondimento viste:
>
> * [shop.vw_articoli_vendibili_lista](/dbzero/shop/views/vw_articoli_vendibili_lista) — la lista dell'operatore
>
> Approfondimento funzioni:
>
> * [shop.fn_guard_scrittura_negozio](/dbzero/shop/funzioni/fn_guard_scrittura_negozio) — il permesso di scrivere la vetrina
> * [shop.fn_guard_azienda_negozio](/dbzero/shop/funzioni/fn_guard_azienda_negozio) — l'azienda della riga è dell'operatore
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è merce
> * [shop.fn_categoria_scrivi](/dbzero/shop/funzioni/fn_categoria_scrivi) — il verbo delle categorie
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — mettere un articolo in vendita

---

### 🎯 Scopo Principale

`shop.fn_vendibile_scrivi` è il verbo con cui un operatore decide, in un gesto solo, se un articolo **è in vendita** nel
negozio, se è un omaggio, e in quali categorie compare.

---

### Un gesto, una riga

La riga è una per articolo e azienda: il verbo la crea se manca e la aggiorna se c'è. Chi chiama non deve sapere se
esiste già.

Le categorie seguono tre casi, che conviene tenere distinti:

* un insieme: sostituisce quello che c'era;
* un insieme vuoto: le toglie tutte;
* nessuna indicazione: le lascia come sono.

---

### Per un'azienda, o per tutte

Con l'azienda il verbo scrive la scelta di quell'azienda, che deve essere nel perimetro dell'operatore. Senza azienda
scrive la scelta comune a tutte, riservata al super admin.

La scelta di un'azienda vince su quella comune. «Non in vendita» è quindi un valore pieno: è il modo in cui un'azienda
toglie dalla sua vetrina un articolo che la scelta comune vende.

---

### Si vende solo merce, ma togliere vale sempre

Mettere in vendita chiede che l'articolo sia merce: un servizio o un onere non entrano in vetrina. Togliere dalla
vendita invece non chiede niente, così un articolo che ha cambiato natura si può sempre ritirare.

La regola non sta nel verbo: la chiede alla check degli articoli di riga, col documento `ARTICOLO_VENDIBILE`
([script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga)), e ne solleva il primo motivo.
È la stessa check che legge il picker di «Metti in vendita»
([catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi)): l'elenco e il salvataggio non
possono dissentire.

Ne viene una regola in più, quella comune a ogni riga di documento: un articolo **ritirato** non entra con una
riga **nuova**. La riga che c'era già per quell'articolo e quell'azienda si salva ancora (categorie, omaggio,
rimettere in vendita): è la regola della scelta nuova. Il cliente l'articolo ritirato non lo vede comunque.

---

### L'omaggio è una scelta dell'azienda

Il segno dell'omaggio si mette solo sulla scelta di un'azienda, mai su quella comune.

---

### Il permesso

Serve il livello di scrittura sull'area del negozio. L'operatore non scrive le tabelle del negozio: passa da qui.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello di scrittura.
* `E_SCOPE_EMITTENTE` — l'azienda non è nel perimetro dell'operatore.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la scelta comune scritta da chi non è super admin.
* `E_SHOP_ARTICOLO_NON_MERCE` — l'articolo non c'è, o non è merce.
* `E_ARTICOLO_OBSOLETO` — l'articolo è ritirato e la riga non c'è ancora.
* `E_SHOP_OMAGGIO_SOLO_AZIENDA` — l'omaggio sulla scelta comune.
* `E_SHOP_CATEGORIA_NON_TROVATA` — una categoria chiesta non c'è.
* `E_SHOP_CATEGORIA_ALTRA_AZIENDA` — una categoria di un'altra azienda, dal guard della tabella dei legami.

---

### Test

* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (15-23) — l'omaggio, il servizio che non si vende, la scelta comune riservata al super admin, la scelta
  comune che non prende la categoria di un'azienda, la scelta che vince.
* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (8, 10-11) — le categorie della riga, togliere dalla vendita, la riga comune.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (36-39) — il verbo dà il motivo del picker; l'articolo ritirato non entra con una riga
  nuova, e la riga che c'era si salva.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.
* 2026-12-31 — «solo merce» passa alla check degli articoli di riga, la stessa del picker; con lei arriva il rifiuto
  dell'articolo ritirato su una riga nuova.

---

{% include-markdown "signature-core.md" %}
