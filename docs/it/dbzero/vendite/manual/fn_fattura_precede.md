## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_precede`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — una successiva del cliente chiude la fattura alla correzione
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — una fattura riceve solo il fondo di una che la precede
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»

---

### 🎯 Scopo Principale

Dice se una fattura viene **certamente** prima di un'altra dello stesso registro.

È la sede unica della parola «successiva»: la stessa regola decide se una fattura si può ancora correggere e da quale
fattura può arrivare un fondo.

---

### La regola

1. Decide la **data**: viene prima chi ha la data minore.
2. Nello stesso giorno decide il **numero**, ma solo dentro la stessa serie. Serie assente e serie vuota sono la stessa.

La data viene prima del numero perché dentro una sequenza le date non scendono mai. Numeri di serie diverse non si
confrontano: ogni serie ha il suo contatore.

---

### ⭐ «Non so» vale no

Se non si può dire quale viene prima, la risposta è no. Succede con la stessa data e due serie diverse, o quando manca un
valore, per esempio il numero di una fattura ancora da numerare.

Un «no» quindi non vuol dire «viene dopo»: chi ha bisogno di saperlo fa la domanda a parti invertite.

---

### ⚠️ Lo stesso registro lo garantisce chi chiama

La funzione riceve date, serie e numeri, non gli id: non sa di quale registro sono. Confrontare due fatture di registri
diversi darebbe una risposta senza senso, e non un errore.

---

### Test

* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — la regola, e le due decisioni che la usano.

---

{% include-markdown "signature-core.md" %}
