## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_lotto_task_runs`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse dei task
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — da qui l'inizio del giro corrente
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_lotto_segnalazioni](/dbzero/vendite/funzioni/fn_list_lotto_segnalazioni) — la lista gemella nello stesso drawer, con la stessa idea di «giro»
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — chiude ad `ANNULLATO` le corse di un giro rifatto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

L'elenco a pagine delle corse dei task di un lotto, come lo mostra il drawer del lotto: una riga per tentativo, con esito,
tempi ed errore.

---

### I filtri

* **Step e task**: lo stato del documento e il codice del task, facoltativi.
* **Solo attive**, acceso se non si dice niente: restano fuori le corse spente con `attivo` a falso. Chi vuole guardarle di
  proposito lo spegne.
* **Esito**: un elenco, perché «mostrami errori e annullati» è una domanda legittima.
* **Solo il giro corrente**: le corse partite dall'ultimo avvio della pipeline in poi.

Ogni riga dice anche se appartiene al giro corrente, a filtro spento.

---

### ⭐ Quante righe ci sono, e quante ne hanno tolte i filtri

Il totale viaggia insieme alle righe, calcolato prima del taglio in pagine: così i filtri sono scritti una volta sola. Il prezzo è
che una pagina vuota non riporta il totale.

Accanto c'è il conteggio degli **esclusi**: quante righe hanno tolto i filtri su esito e giro. Senza quel numero una lista
filtrata e una lista vuota si leggono uguali.

---

### L'ordine

Se non si chiede niente, l'ordine è per inizio, dal più recente. I nomi ordinabili sono un elenco chiuso, e sono i campi
sorgente delle colonne della lista a video, non i loro codici logici. ⛔ Un nome fuori elenco è un errore e non ripiega
sull'ordine predefinito: una lista ordinata in un modo che nessuno ha chiesto non si sa spiegare.

I valori vuoti stanno in fondo nei due versi, così un task mai finito non sale in testa. A parità decide l'id, e la
seconda pagina non ripete righe della prima. Una pagina porta al massimo 500 righe.

---

### ⚠️ Il «giro corrente» è l'ultima passata, non tutto il gesto

Il giro corrente comincia dall'ultimo evento `PIPELINE_STARTED` del lotto, la stessa ancora della lista delle segnalazioni: le
due liste stanno nello stesso drawer e devono dire «giro» nello stesso modo.

Quando il runner incatena più passate in un gesto solo, ognuna scrive il suo avvio. Il filtro mostra quindi l'ultima
passata, non tutto ciò che il gesto ha prodotto: il conteggio degli esclusi dice che si sta guardando una parte.

Un lotto mai passato dal runner non ha un avvio: tutte le sue corse contano come correnti.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo, oppure un campo d'ordine fuori elenco.

---

### Test

* `db/pgtap/vendite/test-fn-list-lotto-task-runs-paginata.sql` — pagine e totale, elenco chiuso dei campi, vuoti in fondo, corse
  spente, filtro per esito e per giro, conto degli esclusi.

---

### Note di migrazione

* 2026-08-21 — diventa a pagine e prende il posto della query che il backend faceva per conto suo.
* 2026-08-24 — i filtri per esito e per giro, e il conto degli esclusi.

---

{% include-markdown "signature-core.md" %}
