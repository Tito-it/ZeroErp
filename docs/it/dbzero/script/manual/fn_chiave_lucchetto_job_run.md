## 📘 Documentazione Concettuale – Funzione `script.fn_chiave_lucchetto_job_run`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) — il giornale delle corse
>
> Approfondimento funzioni:
>
> * [script.fn_job_run_start](/dbzero/script/funzioni/fn_job_run_start) — apre la corsa e prende il lucchetto
> * [script.fn_job_run_end](/dbzero/script/funzioni/fn_job_run_end) — chiude la corsa e lo rilascia
> * [maintenance.fn_run_and_log](/dbzero/maintenance/funzioni/fn_run_and_log) — la porta gemella, per i lavori SQL, col suo spazio di nomi
>
> Guide:
>
> * [Analisi e tracciamento di processi e job](/guide/analisi-tracciamento-processi-e-job) — come si registrano le corse

---

### 🎯 Scopo Principale

`script.fn_chiave_lucchetto_job_run` calcola il numero del lucchetto di sessione di una **corsia**: il nome che il
backend sceglie per un lavoro che non deve girare due volte insieme, per esempio
`run_fatturazione_batch:immediata`.

Resta **eseguibile dall'applicazione**: è un calcolo che non legge tabelle.

---

### ⭐ Una sede sola per il numero

Una funzione prende il lucchetto e un'altra lo rilascia. Se le due calcolassero il numero ciascuna a modo suo, e un
giorno una cambiasse, il rilascio mancherebbe il lucchetto: resterebbe preso fino alla fine della connessione, e ogni
corsa da un'altra connessione risulterebbe saltata, senza errore.

Il prefisso tiene le corsie del backend separate da ogni altro lucchetto del database, compreso quello dei lavori
SQL. Senza corsia il risultato è vuoto, e nessun lucchetto si prende.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/maintenance/test-job-run-lucchetto-corsia-v1.sql` — la corsa aperta tiene il lucchetto con questo numero
  (5) e la chiusura lo rilascia (6); nessuna delle due funzioni scrive la chiave a mano (7); il numero distingue le
  corsie (8).

---

### Note di migrazione

* 2026-12-15 — nasce per dare una sede sola alla chiave, che apertura e chiusura scrivevano ciascuna nel proprio
  corpo (`brief-db-revisione-anagrafiche-fix`).

---

{% include-markdown "signature-core.md" %}
