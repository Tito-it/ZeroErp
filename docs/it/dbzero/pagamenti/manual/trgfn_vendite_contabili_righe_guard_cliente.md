## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_righe_guard_cliente`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — dove è montato
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il cliente con cui si confronta
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento copia il cliente della riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — il rimedio: rilegge il cliente
> * [pagamenti.fn_get_cliente_fattura_da_abbinare](/dbzero/pagamenti/funzioni/fn_get_cliente_fattura_da_abbinare) — da dove i verbi prendono il cliente
> * [pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati) — pretende che fattura e cliente ci siano
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

Il cliente di una riga attiva con fattura è quello della fattura. Il movimento copia il cliente
dalla riga: con un cliente diverso l'incasso finirebbe sul conto di un altro.

---

### Quando si guarda

Alla nascita e quando cambiano fattura, cliente, stato o `attivo`. Il cambio di **stato** conta: se
una fattura ancora in bozza cambia cliente dopo l'abbinamento, la registrazione si ferma invece di
scrivere il movimento sul cliente di prima. Il rimedio è abbinare di nuovo la riga.

---

### Chi ne è esente

* Lo **storno** di un ripensamento: toglie un movimento così com'è stato registrato, cliente
  compreso.
* La riga **senza fattura o senza cliente**: è incompleta, e lo dice il guard dei dati dove lo stato
  lo pretende.

---

### Codici errore

* `E_RIGA_CONTABILE_CLIENTE_DIVERSO` — il cliente della riga non è quello della fattura.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il cliente diverso si
  rifiuta; riabbinare la riga la rimette a posto.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
