## 📘 Documentazione Concettuale – Funzione `vendite.fn_set_runtime_task_run_esito`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — la corsa che si chiude
>
> Approfondimento funzioni:
>
> * [vendite.fn_complete_lotto_task_run](/dbzero/vendite/funzioni/fn_complete_lotto_task_run) — chiude con `COMPLETATO`
> * [vendite.fn_fail_lotto_task_run](/dbzero/vendite/funzioni/fn_fail_lotto_task_run) — chiude con `ERRORE`
> * [vendite.fn_cancel_lotto_task_run](/dbzero/vendite/funzioni/fn_cancel_lotto_task_run) — chiude con `ANNULLATO`
> * [vendite.fn_start_lotto_task_run](/dbzero/vendite/funzioni/fn_start_lotto_task_run) — apre la corsa, sullo stesso orologio
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

Chiude la corsa di un task di un lotto con un esito: completato, in errore o annullato. È la sede unica della chiusura; i tre
verbi con un nome proprio la chiamano, ognuno col suo esito.

---

### Che cosa scrive

* l'esito e l'ora di fine;
* i metadati passati, **aggiunti** a quelli che la corsa ha già;
* su un errore, il codice e il messaggio. Se mancano, valgono `E_GENERICO` e «Errore task»: una corsa in errore ha sempre
  qualcosa da mostrare.

Su un esito diverso da `ERRORE` il codice e il messaggio già scritti non si toccano: una corsa fallita e poi annullata
conserva la ragione del fallimento.

---

### ⭐ La fine sta sullo stesso orologio dell'inizio

L'ora di fine è quella del momento della scrittura, non quella d'inizio della transazione. L'apertura fa lo stesso. Un
tentativo aperto e chiuso nella stessa transazione avrebbe altrimenti la fine prima dell'inizio, e il vincolo della tabella lo
rifiuterebbe. I due orologi si cambiano insieme.

---

### ⚠️ Non giudica il passaggio

Accetta la chiusura da qualunque stato di partenza: anche una corsa completata può diventare annullata, ed è ciò che fanno
l'annullo del lotto e il ritorno in bozza. Una matrice dei passaggi di una corsa non c'è.

---

### Codici errore

Corsa mancante o non positiva, esito diverso dai tre ammessi, corsa che non esiste o non si vede: rispondono tutti
`E_GENERICO`, e la frase nel contesto dice quale dei tre casi è.

---

### Test

* `db/pgtap/vendite/test-registri-log-orario-reale.sql` — inizio e fine sull'orologio della scrittura.
* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — i tre esiti, attraverso i verbi con nome.

---

### Note di migrazione

* 2026-08-04 — serve il solo lotto: il ramo delle attività fatturabili, e il parametro che sceglieva fra i due, sono ritirati
  con le loro tabelle.
* 2026-08-24 — l'ora di fine passa all'orologio della scrittura.

---

{% include-markdown "signature-core.md" %}
