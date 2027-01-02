## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_in_smistamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — da dove viene la marca di accettazione
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — la proiezione dello stato, che parte da qui
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — la capability, che ne fa `in_smistamento`
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento

---

### 🎯 Scopo Principale

Dice se un preventivo, nello stato in cui è, è uno che si smista.

Smistare un preventivo vuol dire mandarne la merce in un ordine e i servizi in una commessa.

---

### I due stati da cui si smista

* Lo **stato di accettazione**, quello che il vocabolario marca con la colonna `accettazione` (oggi `ACCETTATO`).
* **`EVASO`**, la destinazione del processo di smistamento: il preventivo resta in consultazione, e torna indietro se un ordine o una
  commessa vengono annullati. Questo stato non ha una marca nel vocabolario e si nomina col codice, come lo nomina la matrice.

In ogni altro stato la risposta è no.

---

### ⭐ Una risposta in un posto solo

La leggono in due: la proiezione dello stato, che parte solo da un preventivo che si smista, e la capability, che la espone al frontend come
`in_smistamento`. Così il pannello dello smistamento e la proiezione non possono dire cose diverse, e il frontend non tiene una sua lista
di stati.

---

### ⚠️ Non dice che un invio si possa fare adesso

Un preventivo evaso si smista ancora, nel senso che il pannello si vede, ma non ha niente da inviare. Se c'è qualcosa da inviare lo dicono
`can_push_commessa` e `can_genera_ordine` della capability.

---

### Riceve i valori dello stato, non il preventivo

Chi la chiama ha già letto lo stato, e le passa la marca di accettazione e il codice interno: la funzione non legge tabelle. Un valore
mancante è un caso previsto, e la risposta resta un no, mai «non si sa».

---

### Test

* `db/pgtap/vendite/test-capability-valori-marche-smistamento-v1.sql` — la risposta per ogni stato e coi valori mancanti, e la capability
  che la espone.

---

{% include-markdown "signature-core.md" %}
