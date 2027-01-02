## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — gli stati e il loro significato
> * [config.transizioni_stati_preventivi](/dbzero/config/tabelle/transizioni_stati_preventivi) — i passaggi ammessi e il permesso che chiedono
>
> Approfondimento funzioni:
>
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso, dalla riga del passaggio
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura comune dello stato
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — matrice, emissione, accettazione
> * [vendite.trgfn_preventivi_guard_annullamento](/dbzero/vendite/funzioni/trgfn_preventivi_guard_annullamento) — l'annullo
> * [vendite.fn_annulla_preventivo](/dbzero/vendite/funzioni/fn_annulla_preventivo) — l'annullo con la conferma dei legami
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — stati e passaggi
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il verbo di stato, uguale per tutti i documenti

---

### 🎯 Scopo Principale

È il **verbo** di ogni cambio di stato manuale di un preventivo: porta il preventivo nello stato chiesto e restituisce lo stato di prima e
quello nuovo.

Il verbo non giudica il passaggio da solo. Controlla il perimetro e il permesso, poi scrive lo stato attraverso la porta comune dei
documenti. Che il passaggio sia ammesso lo decidono i guard della tabella, nel momento della scrittura.

---

### Il perimetro

La testata si prende in scrittura con lo stesso predicato della policy. Un preventivo fuori dal perimetro dell'operatore risponde come
inesistente, così l'errore non rivela che c'è.

⭐ Prima si blocca la riga, poi si legge lo stato. In una lettura sola, dopo un'attesa, si cercherebbe ancora lo stato di prima e il
preventivo sembrerebbe non esistere, al posto del motivo vero.

---

### Lo stato si chiede per codice interno

Lo stato chiesto è un `codice_interno` del vocabolario, e deve essere uno stato attivo. Il codice mostrato all'operatore si può rinominare,
il codice interno no.

---

### Il permesso viene dalla riga del passaggio

Lo dice la matrice, prima di ogni scrittura: emettere, e annullare un preventivo emesso o accettato, chiedono l'azione `emetti_preventivo`.
Sugli altri passaggi la matrice non nomina un'azione, e vale il permesso sul documento, che controlla il backend.

⛔ Un passaggio che fa un processo non si chiede qui: la scadenza, e l'andata e ritorno fra accettato ed evaso dello smistamento.

---

### Che cosa giudicano i guard della tabella

* la matrice delle transizioni;
* le condizioni dell'emissione. Fra queste, che ci sia **almeno una riga attiva**: conta la presenza, e un preventivo a totale zero si
  emette;
* le condizioni dell'accettazione: validità e prezzi autorizzati;
* l'annullabilità, e l'avviso quando ci sono legami. Con righe di commessa da ritirare l'annullo si chiede a
  `vendite.fn_annulla_preventivo`, che raccoglie la conferma: chiesto qui, è rifiutato con `E_DOC_ANNULLO_CON_LEGAMI`.

---

### Chi ha cambiato lo stato

Non lo dichiara il chiamante: lo scrive il trigger di audit, con l'operatore della sessione.

---

### Codici errore

Questi li solleva il verbo. Gli errori del passaggio sono nelle pagine dei guard.

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | identificativo del preventivo assente, zero o negativo |
| `E_PREV_NOT_FOUND` | preventivo inesistente o fuori dal perimetro dell'operatore |
| `E_STATO_WORKFLOW_NON_TROVATO` | nessuno stato attivo con quel codice interno |
| `E_DOC_GIA_NELLO_STATO` | il preventivo è già nello stato chiesto |
| `E_DOC_PASSAGGIO_DI_PROCESSO` | il passaggio lo fa un processo, non un cambio manuale |

Chi non ha l'azione del passaggio riceve il rifiuto del controllo dei permessi, `script.fn_guard_azione`.

---

### Test

* `db/pgtap/vendite/test-fn-cambia-stato-preventivo.sql` — i passaggi ammessi e quelli rifiutati, l'emissione senza righe e a totale zero,
  lo stato riconosciuto anche se il suo codice si rinomina.
* `db/pgtap/vendite/test-preventivi-guard-transizione-v1.sql` — il verbo non ha una regola sua sulle righe: sta nel guard.

---

{% include-markdown "signature-core.md" %}
