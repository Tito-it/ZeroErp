## 📘 Documentazione Concettuale – Funzione `script.fn_doc_passaggio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: quale matrice e con quali colonne
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — la prima metà del verbo, che legge qui il permesso del passaggio
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi permessi da uno stato, per le capability e le liste
> * [script.fn_doc_azione_passaggio](/dbzero/script/funzioni/fn_doc_azione_passaggio) — la domanda intera del backend, prima della transazione
>
> Guide:
>
> * [Il modello del documento di vendita — chi può](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — l'azione sul passaggio

---

### 🎯 Scopo Principale

Restituisce la riga viva della matrice di un documento per il passaggio da uno stato a un altro, con le due cose che il modello ci legge: se il passaggio è manuale e quale azione chiede.

Nessuna riga: il passaggio non è nella matrice, e lo rifiuta il guard di transizione del documento quando si prova a scriverlo.

---

### Che cosa dice la riga

* **Manuale**: falso vuol dire passaggio di processo, che il sistema fa come conseguenza di un'altra operazione (la bolla che passa a «reso» quando si conferma il reso della sua merce). Non si chiede a mano. Una riga che non lo dichiara vale come manuale.
* **Azione**: l'azione di processo che il passaggio chiede. Vuota: basta il permesso sul documento.

---

### ⭐ Il lettore unico della riga del passaggio

La leggono il verbo (la sua prima metà, e il guard del lotto), i passaggi permessi che le capability e le liste mostrano, la domanda intera del backend e i verbi che scrivono un passaggio di processo. Una sede sola: il pulsante, il rifiuto anticipato del backend e il rifiuto del database non possono rispondere in modo diverso.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella non è nella mappa, o la sua matrice non ha la colonna dell'azione (un documento non ancora portato al modello).

---

### Test

* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — la riga del passaggio letta dal verbo comune.
* `db/pgtap/script/test-doc-azioni-permesse-v1.sql` — la stessa riga letta dai passaggi permessi.
* I test «stati dal vocabolario» di preventivo, ordine, bolla, contratto e il test della fattura al modello — manuale e azione dichiarati nelle matrici.

---

### Note di migrazione

* 2026-10-25 — nasce col verbo comune del modello del documento.

---

{% include-markdown "signature-core.md" %}
