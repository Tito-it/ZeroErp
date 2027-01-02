## 📘 Documentazione Concettuale – Tabella `vendite.event_log`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_entita](/dbzero/config/tabelle/tipi_entita) — i tipi di entità, e come si risale da ognuno alla sua azienda
> * [config.eventi_dominio](/dbzero/config/tabelle/eventi_dominio) — i codici evento, ognuno col suo dominio
>
> Approfondimento funzioni:
>
> * [vendite.fn_log_event](/dbzero/vendite/funzioni/fn_log_event) — la porta da cui si scrive
> * [vendite.trgfn_event_log_deriva_scope](/dbzero/vendite/funzioni/trgfn_event_log_deriva_scope) — scrive l'azienda e l'utente della riga
> * [vendite.trgfn_event_log_append_only](/dbzero/vendite/funzioni/trgfn_event_log_append_only) — la storia non si modifica, lo scaduto si ritira
> * [dbops.trgfn_cleanup_at_alla_nascita](/dbzero/dbops/funzioni/trgfn_cleanup_at_alla_nascita) — la scadenza della riga
> * [script.fn_resolve_emittente_sr_id](/dbzero/script/funzioni/fn_resolve_emittente_sr_id) — dall'entità all'azienda
>
> Guide:
>
> * [Messaggi di errore e log](/guide/Messaggi-di-Errore-e-Generazione-Log) — quale registro racconta che cosa
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — la retention dei registri

---

### 🎯 Scopo Principale

`vendite.event_log` raccoglie in una sola linea del tempo gli eventi dei domini di vendita, come la pipeline di fatturazione e le
commesse: una riga per evento, che non si modifica più.

I registri specifici di ogni dominio restano per le domande di dettaglio. Questo serve a leggere in ordine che cosa è successo a
un'entità, anche quando gli eventi vengono da parti diverse del programma.

---

### Che cosa dice una riga

* **su che cosa**: il tipo di entità (`entity_type`) e il suo id (`entity_id`);
* **che cosa è successo**: il codice dell'evento (`event_code`), con una severità `INFO`, `WARN` o `ERROR`, e i dettagli liberi nel
  `payload`;
* **quando**: `event_time`, che ordina la linea del tempo;
* **insieme a che cosa**: `correlation_id`, facoltativo, lega gli eventi di una stessa operazione anche fra servizi diversi; `tx_id`
  lega quelli scritti nella stessa transazione.

Il **dominio** non è una colonna: è una proprietà del codice evento e sta in `config.eventi_dominio`. Chiederlo a chi scrive gli
permetterebbe di scriverne uno diverso da quello del codice.

---

### ⭐ Di chi è, chi l'ha scritta e quando scade li scrive il database

Sono fatti che il database conosce e il chiamante no. Anche se chi scrive li passa, valgono quelli del database:

* **l'azienda** (`emittente_soggetto_ruolo_id`) viene dall'entità citata;
* **l'utente** (`auth_user_id`) viene dalla sessione. È un id, e regge a un cambio di nome; su un processo automatico senza utente
  resta vuoto, e «chi» lo dice `user_insert`;
* **la scadenza** (`cleanup_at`) viene dalla regola di retention. Vuota vuol dire che la riga non scade.

---

### ⭐ Il diario rifiuta una riga solo quando non sa dire di chi è

Un'azienda disattivata o un documento annullato si registrano lo stesso: il fatto è accaduto, e rifiutare la riga distruggerebbe
l'unica prova che lo spiegherebbe.

I rifiuti sono tre, perché i rimedi sono diversi:

* il tipo di entità **non è nel catalogo**;
* il tipo **c'è ma non si può raccontare qui**: nel catalogo non ha un modo per risalire all'azienda, come l'esecuzione di un passo della
  pipeline (`TASK_RUN`), oppure è obsoleto. Il messaggio elenca i tipi ammessi, letti dal catalogo;
* l'entità citata **non esiste**.

Rendere raccontabile un tipo nuovo è una riga di configurazione in `config.tipi_entita`, non una modifica del programma.

---

### La storia non si modifica, lo scaduto si ritira

Una riga non si aggiorna mai. Si cancella solo quando è scaduta, oppure dalla porta di manutenzione, aperta al solo migratore. Il
dettaglio sta nella scheda di
[vendite.trgfn_event_log_append_only](/dbzero/vendite/funzioni/trgfn_event_log_append_only).

---

### Chi vede che cosa

La tabella è divisa per azienda: un operatore legge e scrive gli eventi delle aziende nel suo perimetro. Un cliente non vede niente.

---

### Codici errore

* `E_PADRE_INESISTENTE` — il tipo di entità non è nel catalogo.
* `E_EVENT_LOG_ENTITY_TYPE_IGNOTO` — il tipo c'è, ma non si può raccontare qui o è obsoleto.
* `E_EVENT_LOG_SCOPE_NON_RISOLTO` — l'entità citata non esiste.
* `E_UPDATE_NOT_ALLOWED`, `E_DELETE_NOT_ALLOWED` — la modifica, e la cancellazione di una riga non scaduta.

---

### Test

* `db/pgtap/vendite/test-event-log-deriva-scope.sql` — azienda, utente e scadenza scritti dal database, i due rifiuti, e
  l'assenza di un blocco sui padri disattivati.
* `db/pgtap/vendite/test-event-log-append-only.sql` — la storia ferma e la riga scaduta che si ritira.
* `db/pgtap/vendite/test-event-log-function-v1.sql` — la scrittura dalla funzione.
* `db/pgtap/rls/test-rls-event-log-ef-whitelist-write.sql` — il perimetro dell'operatore.

---

### Note di migrazione

* 2026-08-22 — il dominio, l'attore e il canale escono dalle colonne: il dominio passa al codice evento, «chi» è l'utente della
  riga. Entrano l'azienda, l'utente e la scadenza, e la cancellazione delle righe scadute.

---

{% include-markdown "signature-core.md" %}
