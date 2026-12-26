## 📘 Documentazione Concettuale – Funzione `script.fn_doc_stato_codice`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_id](/dbzero/script/funzioni/fn_doc_stato_id) — la gemella inversa: dal codice all'id
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: quale vocabolario
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — lo stato di emissione, che il backend traduce in codice con questa
>
> Guide:
>
> * [Il modello del documento di vendita — stati e passaggi](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — il vocabolario degli stati

---

### 🎯 Scopo Principale

Dall'id di uno stato restituisce il suo codice interno, nel vocabolario degli stati di un documento.

È la gemella inversa di `script.fn_doc_stato_id`: uno stato ha due chiavi, l'id e il codice interno (la chiave che non cambia), e la traduzione nei due sensi sta in questa coppia.

---

### Le regole

* Vuoto se l'id è vuoto o se il vocabolario non lo ha: decide chi chiama.
* Anche uno stato **spento** restituisce il suo codice: un id è già una riga che esiste. Che uno stato spento non sia una destinazione lo dice il verbo, quando traduce il codice con `script.fn_doc_stato_id`.
* Il vocabolario lo dice la mappa dei documenti.

---

### Chi la legge

* Il backend, per «Emetti»: chiede in una lettura sola il codice dello stato di emissione del documento, componendo questa funzione con `script.fn_stato_emissione_id`, e lo passa al verbo. Così nessun nome di stato di emissione è scritto nel codice. Per un documento che non si emette il codice è vuoto.
* A database, i verbi d'annullo e di cessazione, la prima metà del verbo comune e i guard che devono nominare lo stato nel messaggio o confrontarlo con quello iniziale.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella non è nella mappa del modello.

---

### Test

* `db/pgtap/script/test-doc-stato-codice-v1.sql` — la traduzione nei due sensi, lo stato spento, l'id che il vocabolario non ha, la tabella fuori mappa.

---

### Note di migrazione

* 2026-10-25 — nasce su richiesta del team backend, per lo stato chiesto da «Emetti».

---

{% include-markdown "signature-core.md" %}
