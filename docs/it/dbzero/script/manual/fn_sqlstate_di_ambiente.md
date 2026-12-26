## 📘 Documentazione Concettuale – Funzione `script.fn_sqlstate_di_ambiente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.cause_fallimento](/dbzero/dbops/tabelle/cause_fallimento) — le cause di un fallimento, e a chi tocca rimediare
>
> Approfondimento viste:
>
> * [maintenance.vw_job_run_da_guardare](/dbzero/maintenance/views/vw_job_run_da_guardare) — dà la causa `AMBIENTE` a un lavoro fallito con questa funzione

---

### 🎯 Scopo Principale

Dice se un errore, dato il suo SQLSTATE, è un guasto dell'ambiente: una cosa che rimedia chi gestisce
il server o il database, e non lo sviluppo.

---

### Quali codici sono dell'ambiente

| Codice (SQLSTATE) | Che cosa vuol dire |
| --- | --- |
| classe `08` | la connessione al database è caduta o è stata rifiutata |
| classe `53` | mancano risorse: spazio su disco, memoria, connessioni |
| classe `57` | un intervento dell'operatore: arresto, riavvio, cancellazione |
| classe `58` | un errore di sistema (file, I/O) |
| `42501` | a un ruolo manca un permesso: si rimedia col provisioning |
| `55P03` | una tabella era occupata da un'altra operazione oltre il tempo massimo |

⚠️ **Non** sono dell'ambiente le altre `42xxx` (oggetto inesistente, sintassi), le violazioni di
vincolo (`23xxx`), gli errori di dominio (`P0001`) e il deadlock (`40P01`, due lavori che si contendono
le righe in un ordine sbagliato): sono programma. Senza codice la risposta è no.

---

### ⭐ Una lista sola

La stessa domanda la fanno:

* la vista `maintenance.vw_job_run_da_guardare`, per dare la causa `AMBIENTE` a un lavoro fallito;
  lo SQLSTATE delle corse lanciate dal backend glielo passa il backend;
* i gestori d'errore del framework delle automazioni (`dbops.fn_run_automations_*` e
  `dbops.fn_ensure_storico_table`). Quando la risposta è sì, registrano l'errore col loro contesto e lo
  **rilanciano com'è**, invece di trasformarlo nel loro codice: così il lavoro notturno arriva al
  giornale col motivo vero.

Dieci copie della lista prima o poi risponderebbero in modi diversi.

---

### Test

* `db/pgtap/dbops/test-automazioni-guasto-ambiente-rilanciato-v1.sql` — la tabella di verità e la
  forma dei gestori.
* `db/pgtap/maintenance/test-vw-job-run-da-guardare-causa-v1.sql` — la causa nella vista.

---

### Note di migrazione

* 2026-10-16 — nasce, con la causa `AMBIENTE` dei lavori da guardare.

---

{% include-markdown "signature-core.md" %}
