## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_eccezione_componenti_preview`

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
> * [vendite.fn_offerta_eccezione_componenti_init](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_init) — scrive ciò che questa mostra
> * [vendite.fn_contratto_riga_componenti_preview](/dbzero/vendite/funzioni/fn_contratto_riga_componenti_preview) — la gemella del contratto
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i kit nell'offerta
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Mostra i componenti che avrà un'eccezione d'offerta su un kit prima di salvarla: quali sono, in che quantità, e il prezzo che il listino suggerisce per ciascuno.

Non scrive niente.

---

### Che cosa mostra

Tutti i componenti della distinta attivi e in vigore alla data di riferimento: gli stessi che la riga avrà una volta salvata. La quantità è quella del kit per il
coefficiente, nell'unità di misura del componente.

Di ognuno dice se è obbligatorio, e come la fattura lo mostrerà (`NASCOSTO`, `DESCRITTIVO`, `VALORIZZATO`). Sono informazioni per chi legge: non tolgono righe
dall'elenco. Un articolo senza componenti in vigore dà un elenco vuoto, senza errore.

---

### Il prezzo è un suggerimento

Si cerca sapendo di quale kit fa parte il componente, così vale anche il prezzo che il listino gli dà dentro quel kit. Se non si trova, il prezzo resta vuoto e al
suo posto c'è il motivo in parole: l'operatore può scriverne uno.

---

### ⚠️ La chiave dei prezzi scritti a mano è l'articolo componente

Chi salva i prezzi decisi dall'operatore li passa a `vendite.fn_offerta_eccezione_componenti_init` in un elenco la cui chiave è **`componente_id`**, l'articolo
componente. Non è `articolo_componente_id`, che è la voce della distinta. Con la chiave sbagliata il prezzo si ignora in silenzio, e vale quello del listino.

---

### ⚠️ Che cosa oggi non copre

* **Il listino dell'offerta non entra nella ricerca del prezzo.** La ricerca riceve il cliente, la fornitura e la data, ma non il listino scelto sul documento: finché è in bozza il prezzo suggerito viene da un
  contratto attivo della stessa fornitura, se c'è, o dal listino di categoria del cliente.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_offerte_eccezioni_componenti.sql` — l'anteprima e la scrittura dei componenti.

---

### Note di migrazione

* 2026-05-27 — mostra tutti i componenti della distinta; prima solo quelli esposti in fattura.
* 2026-10-01 — l'esposizione in fattura ha tre modi invece di due (brief-db-esposizione-componenti-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
