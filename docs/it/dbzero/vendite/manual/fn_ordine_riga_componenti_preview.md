## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_riga_componenti_preview`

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
> * [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init) — scrive ciò che questa mostra
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
> * [vendite.fn_preventivo_riga_componenti_preview](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_preview) — la gemella del preventivo
> * [vendite.fn_ddt_riga_componenti_preview](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_preview) — la gemella della bolla
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'articolo composito sull'ordine

---

### 🎯 Scopo Principale

Mostra i componenti che avrà la riga di un kit prima di salvarla sull'ordine: quali sono, in che quantità, e il prezzo che il listino suggerisce per ciascuno.

Non scrive componenti: la riga e i suoi componenti si salvano insieme, dopo che l'operatore ha visto i prezzi.

---

### Che cosa mostra

Tutti i componenti della distinta attivi e in vigore alla data di riferimento: gli stessi che la riga avrà una volta salvata. La quantità è quella del kit per il
coefficiente, nell'unità di misura del componente.

Di ognuno dice se è obbligatorio, e come la fattura lo mostrerà (`NASCOSTO`, `DESCRITTIVO`, `VALORIZZATO`). Le due cose sono informazioni per chi legge: non tolgono
righe dall'elenco.

Un articolo senza componenti in vigore dà un elenco vuoto, senza errore.

---

### Il prezzo è un suggerimento

Si cerca sapendo di quale kit fa parte il componente, così vale anche il prezzo che il listino gli dà dentro quel kit.

Se non si trova, il prezzo resta vuoto, e al suo posto c'è **il motivo in parole**. L'operatore può scriverne uno: al salvataggio, sull'ordine, un prezzo per ogni
componente serve.

---

### ⚠️ Che cosa oggi non copre

* **Ogni prezzo mancante lascia una riga nel registro degli errori.** La funzione interroga la versione della ricerca che **solleva**, e cattura l'errore. Ma il registro lo
  scrive una connessione a parte, prima che l'errore sia catturato: un componente senza prezzo ne aggiunge una riga a ogni apertura del pannello, anche se non è un errore.
  La gemella della bolla interroga invece la versione che riferisce l'esito.

---

### Test

Nessun test la chiama oggi. La scrittura dei componenti, che usa la stessa distinta e la stessa ricerca del prezzo, è provata in
`db/pgtap/vendite/test-ordini-righe-componenti-v1.sql`.

---

### Note di migrazione

* 2026-05-13 — il modello unificato: si mostrano tutti i componenti della distinta, non più i soli esposti in fattura.
* 2026-10-01 — l'esposizione in fattura ha tre modi invece di due (brief-db-esposizione-componenti-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
