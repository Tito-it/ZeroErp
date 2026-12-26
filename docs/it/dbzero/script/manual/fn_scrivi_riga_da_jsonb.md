## 📘 Documentazione Concettuale – Funzione `script.fn_scrivi_riga_da_jsonb`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_prima_chiave_estranea](/dbzero/script/funzioni/fn_prima_chiave_estranea) — per rifiutare una chiave che non è una colonna
> * [script.fn_togli_chiavi_null](/dbzero/script/funzioni/fn_togli_chiavi_null) — alla nascita, per lasciare il DEFAULT alle chiavi nulle
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) — il pannello di configurazione, uno dei chiamanti
> * [anagrafiche.fn_crea_cliente](/dbzero/anagrafiche/funzioni/fn_crea_cliente) — un chiamante con la rilettura

---

### 🎯 Scopo Principale

Scrive una riga di una tabella con le sole colonne presenti nei dati ricevuti come oggetto: le altre restano al
loro default in inserimento, o com'erano in modifica.

---

### Inserimento o modifica, secondo la chiave della riga

| Chiave della riga | Effetto |
| --- | --- |
| assente | **inserimento**: le colonne assenti prendono il DEFAULT; dati vuoti, una riga tutta di default |
| un oggetto colonna → valore | **modifica** delle righe con quei valori: le colonne assenti restano com'erano; dati vuoti, nessuna scrittura e la riga com'è |

I valori li converte PostgreSQL sul tipo della colonna. La funzione restituisce la riga scritta, oppure nulla
se la modifica non trova righe. La chiave della riga deve individuarne una: se ne individua più d'una, le scrive
tutte e restituisce la prima. I trigger della tabella scattano come sempre.

---

### Rileggere la riga a istruzione finita

Alcune tabelle sotto la sicurezza per riga diventano visibili a chi scrive solo dopo che un trigger AFTER ha
scritto il loro legame: il billing account e il cliente, che chi agisce vede quando il billing account è legato
alla sua azienda. Una scrittura che chiede subito indietro la riga la chiede prima di quel legame, e fallisce.

Per queste c'è l'elenco delle colonne di rilettura: le colonne dei dati che individuano la riga, tutte
valorizzate. La riga si inserisce senza chiederla e si rilegge a istruzione finita. Vale solo per l'inserimento.
Se la riga, scritta, non si vede lo stesso, è un errore, non una risposta vuota.

---

### Le regole che restano al chiamante

* **Le chiavi le sceglie chi chiama.** Qui ogni chiave è una colonna. Rifiutare una chiave estranea (il
  pannello) o scartarla (la creazione del contratto) è una regola diversa per ciascun verbo. Per rifiutare c'è
  [fn_prima_chiave_estranea](/dbzero/script/funzioni/fn_prima_chiave_estranea).
* **Un `null` si scrive.** Alla nascita chi chiama toglie prima le chiavi nulle con
  [fn_togli_chiavi_null](/dbzero/script/funzioni/fn_togli_chiavi_null), così la colonna prende il DEFAULT; in
  modifica un `null` svuota la colonna.
* `SECURITY INVOKER`: scrive coi privilegi e sotto le policy di chi chiama.

La usano i verbi che ricevono i campi come oggetto: la creazione e la modifica delle anagrafiche, delle
anagrafiche del magazzino e dei suoi documenti interni, degli enti d'incasso e delle righe contabili, il pannello
di configurazione, la creazione del contratto, le bozze delle mail.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — tabella mancante, dati che non sono un oggetto, chiave della riga vuota,
  rilettura chiesta in modifica o con una colonna non valorizzata; oppure la riga riletta non si vede.

---

### Test

* `db/pgtap/script/test-fn-scrivi-riga-da-jsonb-v1.sql` — inserimento, modifica, rilettura e chiamate malformate.

---

### Note di migrazione

* 2026-10-17 — nasce al posto delle scritture composte a mano in `config.fn_pannello_scrivi` e
  `vendite.fn_create_contratto`.
* 2026-10-18 — arriva la rilettura, dalla forma dei builder pgTAP del cliente.

---

{% include-markdown "signature-core.md" %}
