## 📘 Documentazione Concettuale – Vista `script.vw_indirizzo_completo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario](/dbzero/config/tabelle/stradario) — la via locale, una riga della vista per ciascuna
> * [config.comuni](/dbzero/config/tabelle/comuni) — il comune della via
> * [config.codici_postali](/dbzero/config/tabelle/codici_postali) — il codice postale della via
>
> Approfondimento viste:
>
> * [script.vw_stradario_esteso](/dbzero/script/views/vw_stradario_esteso) — la via generale col suo toponimo
> * [anagrafiche.vw_indirizzi_dettaglio](/dbzero/anagrafiche/views/vw_indirizzi_dettaglio) — i civici, che ne prendono comune, CAP e provincia
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_build_indirizzo_normalizzato](/dbzero/anagrafiche/funzioni/fn_build_indirizzo_normalizzato) — la chiave del civico, che ne prende il nome della via
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la gerarchia geografica e lo stradario

---

### 🎯 Scopo Principale

Una riga per ogni via locale dello stradario, con il comune, la sigla della provincia, il codice postale e la via
generale scritta per esteso (toponimo e nome). È la lettura comune della via quando serve il suo indirizzo completo.

---

### Una via locale, tutto il suo contesto

La via locale di `config.stradario` è la terna via generale, comune e codice postale. La vista le aggiunge la descrizione
del comune, la sigla della provincia, il codice postale e, da `script.vw_stradario_esteso`, il toponimo, il nome della
strada e l'indirizzo generale che li unisce; porta anche la geolocalizzazione e i metadati della via.

Le colonne che la vista unisce sono tutte obbligatorie sulla via, quindi ogni via locale ha la sua riga. La vista non
filtra le vie soppresse: un civico che punta ancora a una via soppressa trova comunque il suo contesto.

---

### Chi la legge

* `anagrafiche.fn_build_indirizzo_normalizzato` ne prende toponimo e nome della strada per comporre la chiave del civico;
  una via che qui non c'è lascia la chiave vuota.
* `anagrafiche.vw_indirizzi_dettaglio` ne prende comune, codice postale e provincia di ogni civico.
* `anagrafiche.vw_istanze_utilities_dettaglio` la legge per il contesto della via dell'istanza.

---

### Test

* `db/pgtap/config/test-stradario-riclassificazione-unico.sql` — dopo la riclassificazione di una via, la via
  normalizzata dei civici coincide con quella che dà la vista.

---

{% include-markdown "signature-core.md" %}
