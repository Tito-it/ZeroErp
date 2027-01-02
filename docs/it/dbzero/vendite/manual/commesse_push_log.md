## 📘 Documentazione Concettuale – Tabella `vendite.commesse_push_log`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — le commesse che il giro riempie
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che il giro scrive
>
> Approfondimento funzioni:
>
> * [vendite.fn_start_commessa_push_run](/dbzero/vendite/funzioni/fn_start_commessa_push_run) — apre il giro
> * [vendite.fn_close_commessa_push_run](/dbzero/vendite/funzioni/fn_close_commessa_push_run) — lo chiude con l'esito
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — i registri, e quanto si conservano

---

### 🎯 Scopo Principale

`vendite.commesse_push_log` tiene il registro dei **giri** dell'orchestratore che
spinge le sorgenti verso commesse e attività: uno per corsa, non uno per riga.

---

### ⭐ Il giro si apre e si chiude

La riga nasce **in testa** alla corsa, in stato `IN_ESECUZIONE`, e la chiusura le
mette sopra il proprio esito. Così l'evento d'avvio ha un giro vero da citare, e
la riga rimasta `IN_ESECUZIONE` è l'unica prova che qualcosa è partito e non è
tornato.

⚠️ **Vale sul batch, non sul push singolo.** Il push lanciato dal
documento avvolge tutta la corsa in una transazione unica: se fallisce, viene
annullata anche la riga d'apertura. Il batch conferma passo per passo, e lì la
traccia resta.

---

### Campi chiave (semantica)

* **Il giro**: `run_at` (quando è partito), `dry_run`, `source_types` (gli handler
  dichiarati all'avvio).
* **Esito**: `stato` — `IN_ESECUZIONE` finché la corsa è aperta, poi
  `COMPLETATO`, `PARZIALE` o `ERRORE` — e `durata_ms`, facoltativa e mai negativa.
* **Dettaglio**: `risultato`, per ogni handler quante righe create, aggiornate,
  saltate e in errore.
* **I due fili**: `correlation_id` è l'identità del **giro**, condivisa con gli
  eventi e con i tentativi dei task; `tx_id` è l'identità della **transazione**.
  Rispondono a due domande diverse — «in quale corsa» e «nella stessa scrittura» —
  e per questo servono entrambi.

---

### Un esito registrato non si riscrive

La riga non è di sola aggiunta: la chiusura è un aggiornamento della stessa riga,
e nessun veto sulla tabella lo impedisce. Ciò che non si fa è riscrivere un esito
già registrato: la seconda chiusura la rifiuta la funzione.

⚠️ `IN_ESECUZIONE` **non è un esito**: chi conta i giri deve decidere cosa farne, o
leggerà come aperto per sempre un giro che nessuno chiuderà.

---

### ⚠️ `IN_ESECUZIONE` non è un lock

Che due corse non si accavallino lo garantisce un blocco consultivo preso da chi
orchestra, non una tabella. Lo stato dice che quel giro è stato aperto, non che
nessun altro possa partire.

---

### A che cosa serve

* verificare l'esito dei giri schedulati;
* diagnosticare gli errori per handler e sorgente;
* ⭐ accorgersi dei giri **rimasti aperti**, che sono la traccia di una corsa
  interrotta;
* ricucire, tramite `correlation_id`, ciò che di quella corsa è finito negli altri
  registri.

---

### Test

* `db/pgtap/vendite/test-commesse-push-log-function-v1.sql` — apertura, chiusura e i rifiuti.

---

### Note di migrazione

* 2026-08-22 — la riga nasce in testa al giro: prima si scriveva alla fine, e un giro interrotto non
  lasciava traccia (brief-db-event-log-scope-e-riga-parlante).

---

{% include-markdown "signature-core.md" %}
