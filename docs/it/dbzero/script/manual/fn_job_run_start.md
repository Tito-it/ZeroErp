## 📘 Documentazione Concettuale – Funzione `script.fn_job_run_start`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) — il giornale delle corse, dove nasce la riga
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il catalogo dei processi, a cui la corsa si lega
>
> Approfondimento funzioni:
>
> * [script.fn_job_run_end](/dbzero/script/funzioni/fn_job_run_end) — chiude la corsa e rilascia il lucchetto
> * [script.fn_chiave_lucchetto_job_run](/dbzero/script/funzioni/fn_chiave_lucchetto_job_run) — il numero del lucchetto di una corsia
> * [maintenance.fn_run_and_log](/dbzero/maintenance/funzioni/fn_run_and_log) — la porta gemella, per i lavori scritti in SQL
>
> Guide:
>
> * [Analisi e tracciamento di processi e job](/guide/analisi-tracciamento-processi-e-job) — come si registrano le corse

---

### 🎯 Scopo Principale

Apre una corsa nel giornale `maintenance.job_run_log` per un lavoro che gira fuori da una richiesta (un comando pianificato o lanciato a mano, la coda dei lavori), e, se il chiamante dà una corsia, prende il lucchetto che impedisce a due corse della stessa corsia di girare insieme.

Esiste accanto a `maintenance.fn_run_and_log` perché quella avvolge un blocco SQL e non si adatta a un lavoro scritto in Python: qui apertura e chiusura sono due chiamate separate, attorno al corpo del lavoro. La chiusura è `script.fn_job_run_end`.

---

### Che cosa restituisce

* l'id della riga aperta, da passare alla chiusura;
* l'identificativo della corsa, per legarle i record di dominio che produce;
* se la corsa può procedere: falso quando un'altra corsa della stessa corsia è già in corso.

---

### Ogni riga dice chi sta lavorando

La corsa porta il processo che gira (deve esistere in `dbops.processi`: un codice inventato è rifiutato), l'utente tecnico con cui gira quando ne ha uno, e il ruolo che si è collegato. La funzione è `SECURITY DEFINER`, quindi l'utente del database è preso dalla connessione e non dal proprietario. L'origine (pianificatore del database, pianificatore di sistema, comando) è controllata dal vincolo della tabella. Il processo può ancora mancare, finché tutti i chiamanti non lo passano.

---

### ⭐ La corsia occupata dà una corsa saltata, non un'attesa

Il lucchetto è di **sessione** e la funzione non aspetta. Se la corsia è occupata da un'altra connessione, scrive una riga **saltata**, già chiusa e senza esito, e risponde che la corsa non può procedere. Il chiamante salta il lavoro e non chiude la corsa: la chiusura la rifiuterebbe. Una corsa saltata non conta come riuscita, e porta anch'essa chi l'ha tentata, perché il presidio delle corse senza attore non si accenda per una sovrapposizione che non è un difetto.

Il lucchetto resta preso fino alla chiusura della corsa o alla fine della connessione: apertura, lavoro e chiusura devono stare sulla stessa connessione. Dentro la stessa sessione il lucchetto è rientrante: protegge da corse di connessioni diverse.

---

### ⛔ Se l'apertura fallisce, il lucchetto si rilascia subito

Un processo che non esiste, un'origine non ammessa o un annullamento dell'istruzione fanno fallire la riga nuova. L'annullamento della transazione non toglie un lucchetto di sessione, e nessuno chiamerebbe la chiusura: per questo la funzione lo rilascia da sé e poi lascia proseguire l'errore.

---

### Chi la può chiamare

È `SECURITY DEFINER` con un percorso di ricerca fisso: chi registra le corse ha solo il diritto di eseguirla, non di scrivere nel giornale. Il diritto di esecuzione è tolto a tutti tranne l'applicazione. Chi la ricrea cancellandola ricostruisce i privilegi nello stesso passo, perché una funzione ricreata nasce eseguibile da chiunque.

---

### Chi la usa

Il backend: il registro delle corse dei comandi e il gestore della coda dei lavori.

---

### Test

* `db/pgtap/maintenance/test-job-run-registrazione.sql` — l'apertura e la chiusura di una corsa.
* `db/pgtap/maintenance/test-job-run-attore.sql`, `db/pgtap/maintenance/test-job-run-ruolo-sessione-v1.sql` — il processo, l'utente tecnico e il ruolo della connessione su ogni riga.
* `db/pgtap/maintenance/test-job-run-saltata-v1.sql` — la corsia occupata dà una riga saltata, chiusa e senza esito.
* `db/pgtap/maintenance/test-job-run-lucchetto-corsia-v1.sql` — il lucchetto preso e rilasciato, e non lasciato preso quando l'apertura fallisce o viene annullata.
* `db/pgtap/maintenance/test-app-definer-dichiarate-v1.sql`, `db/pgtap/maintenance/test-app-postura-job-run-log-v1.sql` — i privilegi dell'applicazione sul giornale e sulla funzione.

---

### Note di migrazione

* 2026-09-04 — entrano il processo e l'utente tecnico. La versione precedente della funzione è stata cancellata, e la ricreata è nata eseguibile da chiunque: i privilegi sono stati rimessi con una correzione successiva.
* 2026-10-10 — la riga della corsia occupata nasce saltata e senza esito; prima nasceva riuscita, e ogni lettore la contava come una corsa vera.
* 2026-12-15 — il lucchetto si rilascia quando l'apertura fallisce; prima restava preso per tutta la vita della connessione, e le corse delle altre connessioni risultavano saltate. La chiave passa a `script.fn_chiave_lucchetto_job_run`.

---

{% include-markdown "signature-core.md" %}
