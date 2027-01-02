## 📘 Documentazione Concettuale – Funzione `vendite.fn_start_commessa_push_run`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_push_log](/dbzero/vendite/tabelle/commesse_push_log) — il registro dei giri
>
> Approfondimento funzioni:
>
> * [vendite.fn_close_commessa_push_run](/dbzero/vendite/funzioni/fn_close_commessa_push_run) — chiude il giro che questa apre

---

### 🎯 Scopo Principale

`vendite.fn_start_commessa_push_run` **apre** un giro dell'orchestratore push:
scrive la riga in `commesse_push_log` all'inizio della corsa, in stato
`IN_ESECUZIONE`, e ne restituisce l'identificativo. Quell'identificativo è ciò
che il chiamante conserva per chiudere il giro quando ha finito.

---

### Perché la riga nasce all'inizio

Scriverla alla fine sembra naturale, si registra ciò che è successo, ma costa due cose:

* l'evento d'avvio non ha niente da citare, perché il giro non ha ancora un
  identificativo;
* ⭐ **un giro interrotto sparisce**: muore a metà e non lascia nessuna riga.

Aprendo in testa, la riga rimasta `IN_ESECUZIONE` è l'unica prova che
qualcosa è partito e non è tornato.

---

### Regole principali

* Il giro nasce in esecuzione, con l'ora di partenza e un risultato vuoto.
* Tutti i parametri sono facoltativi: se è una prova a secco, gli handler
  previsti, l'identità del giro.
* ⛔ **Nessun controllo che possa rifiutare l'apertura.** Un diario che si apre
  non ha niente da verificare, e un rifiuto qui impedirebbe a un giro di partire
  per un difetto dell'appunto che lo registra.
* ⚠️ `correlation_id` resta vuoto se il chiamante non lo passa, e **non viene
  inventato**: un identificativo coniato qui non lo conoscerebbe nessun altro
  registro, quindi non ricucirebbe niente. Un buco dichiarato si conta; un filo
  che non lega sembra un filo.

---

### Test

* `db/pgtap/vendite/test-commesse-push-log-function-v1.sql` — apertura e chiusura del giro.

---

### Note di migrazione

* 2026-08-22 — il giro si apre in testa: prima si registrava alla fine
  (brief-db-event-log-scope-e-riga-parlante).

---

{% include-markdown "signature-core.md" %}
