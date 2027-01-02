## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_riga_componenti_preview`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_componenti_init](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_init) — scrive ciò che questa mostra
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il prezzo, o il motivo per cui manca
> * [vendite.fn_preventivo_riga_componenti_preview](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_preview) — la gemella del preventivo

---

### 🎯 Scopo Principale

Mostra i componenti che avrà la riga di un kit prima di salvarla: quali sono, in che quantità, e il prezzo che il listino suggerisce per ciascuno.

Non scrive niente.

---

### Che cosa mostra

Tutti i componenti della distinta attivi e in vigore alla data di riferimento: gli stessi che la riga avrà una volta salvata. La quantità è quella del kit per il coefficiente, nell'unità di misura del componente.

Di ognuno dice se è obbligatorio, e come la fattura lo mostrerà (nascosto, descritto, col valore). Le due cose sono informazioni per chi legge: non tolgono righe dall'elenco.

Un articolo senza componenti in vigore dà un elenco vuoto, senza errore.

---

### Il prezzo è un suggerimento

Si cerca sapendo di quale kit fa parte il componente, così vale anche il prezzo che il listino gli dà dentro quel kit.

Se non si trova, il prezzo resta vuoto, e al suo posto c'è **il motivo in parole**, con il codice in coda per chi deve distinguere i casi. L'operatore può scriverne uno.

---

### ⭐ Un prezzo mancante non è un errore

La funzione interroga la versione della ricerca che **riferisce** l'esito, non quella che solleva. Con l'altra si potrebbe catturare l'errore e nasconderlo a chi chiama, ma il registro degli errori lo avrebbe già scritto: una riga per
ogni componente senza prezzo, a ogni apertura del pannello.

Per la stessa ragione un messaggio che non si riesce a comporre resta nella sua forma grezza. Brutto da leggere, ma un'anteprima non si rompe per una frase.

---

### Test

Nessun test la chiama oggi. La scrittura dei componenti, che usa la stessa distinta e la stessa ricerca del prezzo, è provata in `db/pgtap/vendite/test-ddt-righe-componenti-v1.sql`.

---

### Note di migrazione

* 2026-08-19 — smette di scrivere nel registro degli errori a ogni prezzo mancante (brief-ddt-righe-senza-prezzo).
* 2026-10-01 — l'esposizione in fattura ha tre modi invece di due (brief-db-esposizione-componenti-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
