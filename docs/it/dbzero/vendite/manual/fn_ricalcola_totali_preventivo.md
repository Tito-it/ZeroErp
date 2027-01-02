## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_totali_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la testata, che riceve i totali
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — il riepilogo da cui si sommano
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — il primo passo: rifà il riepilogo
> * [vendite.trgfn_preventivi_righe_ricalcola_totali](/dbzero/vendite/funzioni/trgfn_preventivi_righe_ricalcola_totali) — il trigger che la chiama
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — la testata e i suoi totali

---

### 🎯 Scopo Principale

Aggiorna i totali della testata di un preventivo (imponibile, IVA, totale documento): rifà il riepilogo IVA, poi ne somma le righe.

Restituisce il preventivo e i tre totali scritti.

---

### ⭐ I totali sono la somma del riepilogo, non delle righe

Il conto fiscale si fa in un posto solo, il riepilogo IVA, che arrotonda la somma per codice IVA. I totali della testata non ricalcolano
niente: sommano quello. Perciò imponibile e IVA della testata tornano al centesimo col riepilogo, e a parità di righe, emittente e cliente
con quelli della fattura.

Sommare gli importi arrotondati delle singole righe darebbe un numero diverso di qualche centesimo.

---

### Quando scatta

La chiama il trigger delle righe a ogni inserimento, modifica o cancellazione. ⛔ I totali della testata non si scrivono a mano: il primo
cambio di riga li riscrive.

Un preventivo senza righe ha i totali a zero.

---

### ⚠️ Che cosa oggi non copre

* **Le righe con quantità negativa.** Il riepilogo non le conta, e quindi nemmeno i totali: il documento vale più della somma delle righe che
  mostra (PR-1).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo assente, zero o negativo.

---

### Test

* `db/pgtap/vendite/test-fn-ricalcola-totali-preventivo.sql` — i trigger, lo sconto, l'IVA, la cancellazione di una riga.
* `db/pgtap/vendite/test-fn-ricalcola-riepilogo-iva-preventivo-v1.sql` — i totali uguali alla somma del riepilogo.

---

### Note di migrazione

* 2026-05-02 — i totali si sommano dal riepilogo; prima si arrotondava ogni riga e poi si sommava.

---

{% include-markdown "signature-core.md" %}
