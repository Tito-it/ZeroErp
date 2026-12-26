## 📘 Documentazione Concettuale – Funzione `script.fn_riga_sezione_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — `causale_onere_id`, che fa di un articolo un onere
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — una delle viste di riga che ordinano per sezione
>
> Approfondimento funzioni:
>
> * [script.fn_documento_riga_vicina](/dbzero/script/funzioni/fn_documento_riga_vicina) — la vicina, cercata nella stessa sezione
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — lo scambio con la vicina
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — «merce», che non coincide con «non onere»
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — posto, sezione e frecce

---

### 🎯 Scopo Principale

Dice in quale sezione del documento sta una riga di vendita: 1 per gli articoli, 2 per gli oneri. Un documento
si mostra e si stampa per sezione, poi per posizione: gli oneri vengono dopo gli articoli.

---

### ⭐ Una riga è un onere se il suo articolo è un onere

La sezione la decide l'articolo: è un onere quando ha una causale d'onere, come il trasporto. La
regola è la stessa su preventivo, ordine, DDT, reso e fattura.

Non si usa la natura «non merce»: sul preventivo comprende anche servizi e canoni, che non sono oneri e restano
fra gli articoli.

Un articolo assente o mancante dà la sezione 1: la risposta non è mai vuota.

---

### Chi la legge

È la sede unica della regola:

* le viste di dettaglio delle righe di preventivo, ordine, DDT e reso e la lista delle righe di fattura, che
  ordinano per sezione e posizione;
* [fn_documento_riga_vicina](/dbzero/script/funzioni/fn_documento_riga_vicina) e il verbo dello scambio, perché
  una riga si sposta solo dentro la sua sezione.

---

### Test

* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — la sezione degli oneri e lo scambio che non la attraversa.

---

{% include-markdown "signature-core.md" %}
