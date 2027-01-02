## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_riga_componenti_preview`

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
> * [vendite.fn_contratto_riga_componenti_init](/dbzero/vendite/funzioni/fn_contratto_riga_componenti_init) — scrive ciò che questa mostra
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
> * [vendite.fn_preventivo_riga_componenti_preview](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_preview) — la gemella del preventivo
> * [vendite.fn_offerta_eccezione_componenti_preview](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_preview) — la gemella dell'offerta
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — i kit nel contratto

---

### 🎯 Scopo Principale

Mostra i componenti che avrà una riga di contratto su un kit prima di salvarla: quali sono, in che quantità, e il prezzo che il listino suggerisce per ciascuno.

Non scrive niente.

---

### Che cosa mostra

Tutti i componenti della distinta attivi e in vigore alla data di riferimento: gli stessi che la riga avrà una volta salvata. La quantità è quella del kit per il coefficiente, nell'unità di misura del componente.

Di ognuno dice se è obbligatorio, e come la fattura lo mostrerà (`NASCOSTO`, `DESCRITTIVO`, `VALORIZZATO`). Sono informazioni per chi legge: non tolgono righe dall'elenco. Un articolo senza componenti in vigore dà un elenco vuoto, senza errore.

---

### Il prezzo è un suggerimento

Si cerca sapendo di quale kit fa parte il componente, così vale anche il prezzo che il listino gli dà dentro quel kit. Se non si trova, il prezzo resta vuoto e al suo posto c'è il motivo in parole.

⚠️ L'anteprima è più tollerante del salvataggio: un componente senza prezzo qui si vede col motivo, mentre la riga di contratto non si salva finché non ne ha uno, dal listino o dall'operatore.

I prezzi decisi dall'operatore si passano al salvataggio nominando l'articolo componente (`componente_id`), non la voce della distinta.

---

### ⚠️ Che cosa oggi non copre

* **Il listino del contratto non entra nella ricerca del prezzo.** La ricerca riceve il cliente, la fornitura e la data, ma non il listino scelto sul documento: finché è in bozza il prezzo suggerito viene da un altro
  contratto attivo della stessa fornitura, se c'è, o dal listino di categoria del cliente.

---

### Test

Nessun test la chiama oggi. La scrittura dei componenti, che usa la stessa distinta e la stessa ricerca del prezzo, è provata in `db/pgtap/vendite/test-contratti-righe-componenti-v1.sql`.

---

### Note di migrazione

* 2026-05-13 — mostra tutti i componenti della distinta; prima solo quelli esposti in fattura.
* 2026-10-01 — l'esposizione in fattura ha tre modi invece di due (brief-db-esposizione-componenti-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
