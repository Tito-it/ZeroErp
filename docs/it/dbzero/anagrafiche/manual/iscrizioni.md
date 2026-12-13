## 📘 Documentazione Concettuale – Tabella `anagrafiche.iscrizioni`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — la porta da cui arriva la domanda, e la sua azienda
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le utility dell'azienda, fra cui si sceglie quella del conto
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il token della conferma, che si cancella con la domanda
> * [config.iscrizioni_provenienze](/dbzero/config/tabelle/iscrizioni_provenienze) — il freno per provenienza
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_lista](/dbzero/anagrafiche/views/vw_iscrizioni_lista) — la lista delle domande
> * [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — chi può decidere una domanda, riga per riga
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la scrive
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la conferma o l'approva
> * [anagrafiche.fn_rifiuta_iscrizione](/dbzero/anagrafiche/funzioni/fn_rifiuta_iscrizione) — la rifiuta
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'iscrizione da sé del cliente
> * [Automazione DB](/guide/automazione-db) — la tabella di lavoro che scade secondo lo stato

---

### 🎯 Scopo Principale

`anagrafiche.iscrizioni` tiene le domande d'iscrizione: chi si iscrive da sé dalla porta di un'azienda lascia una
domanda, e soggetto, cliente, credenziale e veste nascono solo quando la domanda è confermata.

---

### La domanda porta ciò che servirà a creare

Una domanda porta la porta e la sua azienda, l'utility scelta, l'email, la natura, lo stato e l'identificativo
dichiarati, e gli altri dati del soggetto con i nomi degli argomenti delle porte di creazione: alla conferma
diventano un soggetto senza traduzioni. Gli indirizzi stanno in un elenco, nella grammatica delle madri degli
indirizzi. Poi l'esito: lo stato, il motivo, il soggetto e il cliente, quando e da chi.

Due chiavi composte tengono la domanda coerente con la porta: l'azienda della domanda è quella della porta
(`fk_iscrizioni_porta_dell_azienda`), e l'utility è una di quelle che l'azienda gestisce
(`fk_iscrizioni_utility_dell_azienda`). Che l'utility sia anche aperta all'iscrizione lo controlla il verbo che
scrive la domanda, non la chiave: un'azienda che la chiude dopo non rende sbagliate le domande già scritte.

---

### I vincoli tengono lo stato e l'esito insieme

* L'email è minuscola e senza spazi; l'identificativo è nella forma del building block, e c'è almeno uno fra codice
  fiscale e partita IVA: alla conferma la chiave si confronta senza normalizzare.
* L'ora dell'esito c'è se e solo se la domanda è confermata o rifiutata; una domanda confermata ha il soggetto; la
  firma dell'operatore c'è solo con l'esito.
* Il motivo segue lo stato: nessuno in attesa, sempre un codice in richiesta; il testo dell'operatore solo in una
  domanda rifiutata, e mai con spazi ai bordi.
* La scadenza segue lo stato: sempre sulla domanda in attesa, mai su quella in richiesta.

---

### Codici errore

Nessuno suo: i vincoli rispondono col loro nome. I codici del dominio li sollevano i verbi.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizioni-tabella-v1.sql` — la tabella in sola lettura per l'app con una sola policy di
  lettura; le due chiavi composte con la porta e con l'utility; la forma dell'email e dell'identificativo; una sola
  domanda in attesa per chiave (anche con la partita IVA vuota), mentre un'altra email, un'altra porta o la stessa
  chiave in richiesta passano; i vincoli di stato, esito, motivo e scadenza; l'operatore che vede solo le domande
  delle sue aziende; la regola di pulizia, il giro sulle domande decise e il purge della domanda in attesa scaduta;
  il codice e il testo del rifiuto; la lista.
* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` — la domanda e i suoi esiti, dai verbi veri.

---

### Note di migrazione

* 2026-12-08 — il motivo si divide: il codice resta in `motivo`, il testo dell'operatore va in `motivo_rifiuto`.
* 2026-12-06 — nasce, con la policy di lettura dell'operatore e la regola di pulizia.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
