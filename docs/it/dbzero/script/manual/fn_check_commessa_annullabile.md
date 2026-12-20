## 📘 Documentazione Concettuale – Funzione `script.fn_check_commessa_annullabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — il documento di cui si chiede l'annullo
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe, con il loro stato di emissione
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — il guard che, entrando nell'annullata, solleva il primo motivo
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — nel verbo d'annullo solleva il primo motivo, prima di ritirare i legami
> * [vendite.fn_annulla_commessa](/dbzero/vendite/funzioni/fn_annulla_commessa) — il verbo d'annullo della commessa
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — la capability che spegne «Annulla» e mostra il motivo
> * [script.fn_check_commessa_chiudibile](/dbzero/script/funzioni/fn_check_commessa_chiudibile) — la sorella della chiusura
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — stati della commessa e delle sue righe

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di annullare una commessa; se si può annullare, risponde con un elenco vuoto.

La leggono tre consumatori: il guard di transizione, il passo che nel verbo d'annullo precede il ritiro dei legami, e la
capability della commessa. Il pulsante spento e il rifiuto del database leggono lo stesso verdetto.

---

### Il motivo: righe già emesse

Il motivo è uno solo, `E_COMMESSA_ANNULLA_CON_RIGHE_EMESSE`: esiste almeno una riga emessa. Il dettaglio porta quante
sono, e i `valori` il codice della commessa e lo stesso conteggio, gli argomenti della frase del messaggio.

---

### ⭐ Il criterio è deliberatamente restrittivo

«Emessa» significa **uscita verso una fattura**, non «fatturata in via definitiva». La differenza conta, perché il reset
di un lotto cancella le fatture ma non riporta indietro lo stato di emissione della riga.

Si sarebbe potuto usare un criterio più fine, «esiste una fattura viva», più permissivo. È stato scelto il più
restrittivo perché l'annullata è terminale e irreversibile: sbagliare in senso permissivo qui non si corregge più.

⚠️ Conseguenza pratica: una commessa le cui fatture sono state tutte cancellate da un reset resta non annullabile finché
le righe restano emesse. Non è un difetto, è la scelta.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare sono i consumatori, col primo motivo. Un
identificativo nullo o non positivo è un errore di programmazione e solleva. Una commessa che non esiste non ha righe, e
quindi non ha motivi: decide il chiamante.

Il codice della commessa, che compone la frase, si legge dalla tabella: dentro il guard, che è un trigger `BEFORE`, è
quello di prima della modifica, che su un passaggio di stato coincide con quello nuovo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo della commessa nullo o non positivo (sollevato).
* `E_COMMESSA_ANNULLA_CON_RIGHE_EMESSE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `db/pgtap/vendite/test-guard-uscita-commessa-v1.sql` — il guard e la capability sulle tre uscite della commessa.
* `db/pgtap/vendite/test-annullo-commessa-rettifica-v1.sql` — l'annullo della commessa con righe emesse.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — i consumatori sollevano il primo motivo con l'helper comune.

---

### Note di migrazione

* 2026-07-24 — nasce, insieme alla sorella della chiusura.
* 2026-09-09 — il motivo porta i `valori` della frase: prima li componeva il guard.
* 2026-10-12 — il ritiro dei legami della commessa chiede prima questa check, così chi annulla non conferma un ritiro
  che il cambio di stato rifiuterebbe comunque.

---

{% include-markdown "signature-core.md" %}
