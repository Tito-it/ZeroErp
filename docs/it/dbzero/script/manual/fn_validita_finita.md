## 📘 Documentazione Concettuale – Funzione `script.fn_validita_finita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno con cui si confronta la fine
> * [vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile) — lo stato visibile della versione di listino, che la legge
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — la versione di listino ferma, che la legge
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il listino e le sue versioni

---

### 🎯 Scopo Principale

Dice se una validità è finita: la sua fine c'è ed è già passata rispetto alla data operativa.

---

### Il giorno della fine è ancora dentro

Una validità che finisce oggi non è finita: lo diventa dal giorno dopo. Se la fine manca, la validità è aperta e non
finisce mai.

La risposta è sempre vera o falsa, mai vuota: la negazione si può usare così com'è come filtro «non ancora finita»,
senza trattare a parte la fine mancante. La funzione non dice se la validità è cominciata: quella è un'altra domanda.

---

### Chi la legge

La leggono i lettori delle versioni di listino: lo stato visibile della versione, la versione ferma, le check e i guard
delle righe e delle versioni, il congelamento del listino nell'offerta, l'attivazione di una versione che chiude le
precedenti, e i controlli che cercano righe e prezzi non più ammessi.

Lo stesso confronto è scritto per conto proprio, senza chiamarla, nelle check d'accettazione e d'emissione del
preventivo e nei job che chiudono i preventivi e i contratti scaduti.

---

### Test

* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la fine mancante, ieri, oggi e domani, e i
  lettori del listino che la usano.

---

### Note di migrazione

* 2026-12-16 — nasce, quando la versione di listino finita smette di essere uno stato e la dicono le date.

---

{% include-markdown "signature-core.md" %}
