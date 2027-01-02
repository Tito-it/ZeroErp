## 📘 Documentazione Concettuale – Funzione `vendite.fn_log_event`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — la linea del tempo in cui scrive
> * [config.eventi_dominio](/dbzero/config/tabelle/eventi_dominio) — i codici evento e il loro dominio
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_event_log_deriva_scope](/dbzero/vendite/funzioni/trgfn_event_log_deriva_scope) — completa la riga con l'azienda e l'utente

---

### 🎯 Scopo Principale

Scrive un evento nella linea del tempo `vendite.event_log` e restituisce il suo id. È la porta unica, sia per i servizi del
programma sia per le funzioni del database.

---

### Che cosa si passa

Il tipo e l'id dell'entità, il codice dell'evento, la severità, l'eventuale codice di correlazione e i dettagli. Una severità mancante
vale `INFO`, dettagli mancanti valgono un oggetto vuoto. Una severità fuori dalle tre ammesse la rifiuta il vincolo della tabella.

---

### ⭐ Che cosa non si passa

* **L'azienda, l'utente e la scadenza**: li scrive il database, perché sono fatti che conosce lui e non chi chiama.
* **Il dominio**: è una proprietà del codice evento. Chiederlo vorrebbe dire permettere due verità.

La funzione non orchestra niente: fa solo l'inserimento. Se l'entità citata non esiste o il suo tipo non si può raccontare, la riga è
rifiutata, e i codici sono nella scheda della tabella.

---

### Test

* `db/pgtap/vendite/test-event-log-function-v1.sql` — la scrittura, i valori di partenza, la severità non ammessa.

---

### Note di migrazione

* 2026-08-22 — attore, canale e dominio escono dai parametri.

---

{% include-markdown "signature-core.md" %}
