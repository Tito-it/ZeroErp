## 📘 Documentazione Concettuale – Funzione `script.fn_validita_finita`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno con cui si confronta la fine
> * [vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile) — lo stato visibile della versione di listino, che la legge
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — la versione di listino ferma, che la legge
> * [script.fn_check_preventivo_accettabile](/dbzero/script/funzioni/fn_check_preventivo_accettabile) — l'accettazione del preventivo, che la legge
> * [vendite.fn_chiudi_preventivi_scaduti](/dbzero/vendite/funzioni/fn_chiudi_preventivi_scaduti) — il job delle scadenze, che legge la forma a due argomenti
> * [vendite.fn_versioni_listino_da_chiudere](/dbzero/vendite/funzioni/fn_versioni_listino_da_chiudere) e [catalogo.fn_articolo_righe_vive_non_ammesse](/dbzero/catalogo/funzioni/fn_articolo_righe_vive_non_ammesse) — i due lettori del listino che filtrano molte righe, con la forma a due argomenti
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il listino e le sue versioni

---

### 🎯 Scopo Principale

Dice se una validità è finita: la sua fine c'è ed è già passata rispetto alla data operativa.

Ha due forme. Quella a un argomento confronta con la data operativa; quella a due riceve il giorno del confronto, e
la prima è la seconda chiamata con la data operativa. La regola sta scritta una volta sola, nella forma a due.

---

### Il giorno della fine è ancora dentro

Una validità che finisce oggi non è finita: lo diventa dal giorno dopo. Se la fine manca, la validità è aperta e non
finisce mai.

La risposta è sempre vera o falsa, mai vuota: la negazione si può usare così com'è come filtro «non ancora finita»,
senza trattare a parte la fine mancante. La funzione non dice se la validità è cominciata: quella è un'altra domanda.
Fa eccezione la forma a due argomenti con un giorno del confronto mancante: la risposta è vuota, e un filtro la
tratta come falsa.

---

### Chi la legge

La leggono i lettori delle versioni di listino: lo stato visibile della versione, la versione ferma, le check e i guard
delle righe e delle versioni, il congelamento del listino nell'offerta, l'attivazione di una versione che chiude le
precedenti, e i controlli che cercano righe e prezzi non più ammessi.

La leggono anche le check d'accettazione e d'emissione del preventivo, nella forma a un argomento.

### ⚠️ Nei filtri su molte righe, la forma a due argomenti

I job che chiudono i preventivi e i contratti scaduti, l'attivazione che cerca le versioni di listino da chiudere e
il controllo delle righe vive di un articolo leggono la forma a due argomenti, e le passano la data operativa dentro
una sottoselezione. La forma a due argomenti è una sola espressione, che il pianificatore porta
dentro il filtro; la sottoselezione la calcola una volta per tutta la query. La forma a un argomento, dentro un filtro
su molte righe, chiederebbe la data operativa a ogni riga.

---

### Test

* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la fine mancante, ieri, oggi e domani, e i
  lettori del listino che la usano.
* `db/pgtap/script/test-check-lotto-motivi-valori-v1.sql` — la tavola della forma a due argomenti, il giorno del
  confronto mancante, la forma a un argomento uguale all'altra alla data operativa, e la forma dei due job.

---

### Note di migrazione

* 2026-12-16 — nasce, quando la versione di listino finita smette di essere uno stato e la dicono le date.
* 2026-12-22 — nasce la forma a due argomenti, e la leggono anche le check del preventivo e i job delle scadenze,
  che prima scrivevano il confronto per conto proprio.
* 2026-12-22 — anche i due lettori del listino che la usano dentro un filtro passano alla forma a due argomenti.

---

{% include-markdown "signature-core.md" %}
