## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_totale_fondi_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — i fondi applicati, che qui si sommano
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — mette la somma nel totale a pagare
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta

---

### 🎯 Scopo Principale

Restituisce la somma dei fondi **attivi** applicati a una fattura, col loro segno: è la parte del totale a pagare che viene da altre
fatture.

---

### Che cosa entra nella somma

* Solo le righe attive, di **tutti** i tipi di fondo.
* Il segno conta: un debito riportato aumenta il totale, un credito lo diminuisce. La somma può essere negativa.
* Una fattura senza fondi dà zero.

⚠️ Zero è anche la risposta per una fattura che non esiste o che chi chiama non vede: la funzione non controlla che la fattura ci sia.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura manca o non è positiva.

---

### Test

* `db/pgtap/vendite/test-fattura-utils-critical-termini.sql` — zero senza fondi, e solo le righe attive nella somma.

---

{% include-markdown "signature-core.md" %}
