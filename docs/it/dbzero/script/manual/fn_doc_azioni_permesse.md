## 📘 Documentazione Concettuale – Funzione `script.fn_doc_azioni_permesse`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: vocabolario, matrice e colonne della testata
> * [script.fn_doc_passaggio](/dbzero/script/funzioni/fn_doc_passaggio) — la riga del passaggio, la stessa che legge il verbo
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — il permesso dell'operatore sull'azione del passaggio
> * [script.fn_doc_azione_passaggio](/dbzero/script/funzioni/fn_doc_azione_passaggio) — la gemella che risponde per un passaggio solo
>
> Guide:
>
> * [Il modello del documento di vendita — chi può](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — permesso mancante, passaggio nascosto

---

### 🎯 Scopo Principale

Restituisce i passaggi manuali che l'operatore della sessione può chiedere da uno stato di un documento: quelli vivi nella matrice e di cui ha il permesso.

Ogni riga porta lo stato d'arrivo (id e codice), la chiave dell'azione, l'azione di processo e i metadati della riga della matrice. L'ordine lo decide chi chiama.

---

### Permesso mancante: il passaggio si nasconde

* Un passaggio che non chiede un'azione resta nell'elenco: lì decide il livello sul documento.
* Un passaggio che chiede un'azione resta solo se l'operatore della sessione ha quell'azione.
* Sono esclusi i passaggi di processo (non manuali) e le righe spente della matrice.

Manuale e azione vengono dalla stessa riga del passaggio che legge il verbo, così il pulsante e il rifiuto del database rispondono allo stesso modo. Ogni riga della matrice dichiara se è manuale, e una condizione sul tipo di lotto sta solo sui passaggi di processo: lo garantiscono due vincoli sulle matrici, così la funzione non ha casi da interpretare.

---

### Riceve lo stato, non il documento

Il permesso dipende dall'operatore e dall'azione, non dal documento; e lo stato lo hanno già sia il dettaglio sia la riga di una lista. Per questo lo stesso elenco serve a due posti: le capability del dettaglio dei documenti di vendita e il backend, per le azioni permesse sulle righe di una lista. Una lista non propone così un'azione che il dettaglio nasconde.

---

### ⛔ Non dice se il passaggio si può fare adesso

Righe presenti, prezzi, date: che cosa è eseguibile adesso, e con quale motivo un pulsante resta spento, lo decide la capability del dettaglio. Qui c'è solo «il passaggio esiste ed è permesso».

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella passata non è una testata della mappa del modello. Uno stato vuoto non è un errore: nessuna riga.

---

### Test

* `db/pgtap/script/test-doc-azioni-permesse-v1.sql` — i passaggi vivi, manuali e permessi su ogni stato delle testate di vendita, con e senza l'azione; il lotto; stato vuoto e tabella fuori mappa; i due vincoli sulle righe della matrice.

---

### Note di migrazione

* 2026-10-27 — nasce per dare alle capability e alle liste lo stesso elenco dei passaggi permessi.

---

{% include-markdown "signature-core.md" %}
