## 📘 Documentazione Concettuale – Funzione `script.fn_job_run_end`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) — il giornale delle corse, dove la riga si chiude
>
> Approfondimento funzioni:
>
> * [script.fn_job_run_start](/dbzero/script/funzioni/fn_job_run_start) — apre la corsa e prende il lucchetto
> * [script.fn_chiave_lucchetto_job_run](/dbzero/script/funzioni/fn_chiave_lucchetto_job_run) — il numero del lucchetto di una corsia
> * [maintenance.fn_run_and_log](/dbzero/maintenance/funzioni/fn_run_and_log) — la porta gemella, per i lavori scritti in SQL
>
> Guide:
>
> * [Analisi e tracciamento di processi e job](/guide/analisi-tracciamento-processi-e-job) — come si registrano le corse

---

### 🎯 Scopo Principale

Chiude una corsa aperta da `script.fn_job_run_start`: scrive sulla riga del giornale l'esito, l'ora di fine, il messaggio, le righe toccate, l'errore e il riepilogo, e rilascia il lucchetto della corsia se questa corsa lo possiede.

---

### Che cosa scrive

* l'esito e l'ora di fine, sempre;
* messaggio, righe toccate e riepilogo solo se passati: altrimenti restano quelli già sulla riga;
* l'errore in due parti distinte: il **codice del backend** (il nome dell'errore che il lavoro ha incontrato) e lo **SQLSTATE**, quando l'errore è passato dal database. Lo SQLSTATE non va nel codice del backend: ha il suo campo, che il vincolo della tabella vuole di cinque caratteri.

---

### ⛔ Una corsa saltata non si chiude

Una corsa saltata (la corsia era occupata quando si è aperta) non ha fatto lavoro e nasce già chiusa, senza esito. Chiuderla le scriverebbe un esito e la farebbe passare per una corsa vera: la funzione la rifiuta con `E_JOB_RUN_SALTATA_NON_CHIUDIBILE`. È un errore tecnico, che produce solo un chiamante che ha ignorato la risposta dell'apertura.

---

### ⛔ Una corsa che non esiste non si chiude

Un id che il giornale non ha è un chiamante rotto: la funzione lo rifiuta con `E_JOB_RUN_NON_TROVATA`, un errore tecnico. Prima di rifiutare rilascia il lucchetto della corsia, se ne riceve la chiave: il lucchetto è di sessione e non segue l'annullamento della transazione, e senza il rilascio la corsia resterebbe chiusa fino alla fine della connessione, con le corse delle altre connessioni saltate senza un errore visibile.

---

### Il lucchetto si rilascia solo se lo si possiede

Il lucchetto si rilascia se la corsia è passata e la riga era ancora aperta. Una seconda chiusura della stessa corsa non possiede più il lucchetto, e non tenta di rilasciarlo. La corsia deve essere la stessa dell'apertura, e la chiamata deve venire dalla stessa connessione: il lucchetto è di sessione.

---

### Chi la può chiamare

È `SECURITY DEFINER` con un percorso di ricerca fisso: è la porta di scrittura del giornale per chi non ha il diritto di modificarlo. Il diritto di esecuzione è tolto a tutti tranne l'applicazione.

---

### Chi la usa

Il backend, alla fine di ogni corsa che ha potuto procedere.

---

### Codici errore

* `E_JOB_RUN_SALTATA_NON_CHIUDIBILE` — la corsa da chiudere è una corsa saltata.
* `E_JOB_RUN_NON_TROVATA` — la corsa da chiudere non esiste nel giornale.

---

### Test

* `db/pgtap/maintenance/test-job-run-registrazione.sql` — l'apertura e la chiusura di una corsa.
* `db/pgtap/maintenance/test-job-run-saltata-v1.sql` — la chiusura di una corsa saltata è rifiutata.
* `db/pgtap/maintenance/test-job-run-sqlstate-e-codice-v1.sql` — il codice del backend e lo SQLSTATE nei loro campi.
* `db/pgtap/maintenance/test-job-run-lucchetto-corsia-v1.sql` — la chiusura rilascia il lucchetto della corsia, anche quando rifiuta una corsa che non esiste.
* `db/pgtap/maintenance/test-app-definer-dichiarate-v1.sql`, `db/pgtap/maintenance/test-app-postura-job-run-log-v1.sql` — i privilegi dell'applicazione.

---

### Note di migrazione

* 2026-10-10 — la chiusura di una corsa saltata diventa un errore; prima era tollerata.
* 2026-10-16 — entra lo SQLSTATE, in un campo suo: prima si perdeva dietro il nome dell'eccezione, e il codice del backend resta quello che era.
* 2026-12-15 — la chiave del lucchetto passa a `script.fn_chiave_lucchetto_job_run`, la stessa dell'apertura.
* 2026-12-20 — la chiusura di una corsa che non esiste diventa un errore, `E_JOB_RUN_NON_TROVATA`, e rilascia prima il lucchetto della corsia; prima non faceva niente e lo lasciava preso.

---

{% include-markdown "signature-core.md" %}
