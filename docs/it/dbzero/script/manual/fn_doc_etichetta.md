## 📘 Documentazione Concettuale – Funzione `script.fn_doc_etichetta`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la parola con cui si chiama ogni documento
>
> Approfondimento funzioni:
>
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — il lettore della testata, da cui arriva l'etichetta quando la testata c'è
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — la usa per nominare il documento nei motivi di rifiuto
> * [script.trgfn_doc_righe_guard_data_consegna](/dbzero/script/funzioni/trgfn_doc_righe_guard_data_consegna) — la usa nel messaggio sulla data di consegna
> * [script.trgfn_doc_testata_guard_data_consegna_righe](/dbzero/script/funzioni/trgfn_doc_testata_guard_data_consegna_righe) — idem, dal lato della testata

---

### 🎯 Scopo Principale

Dà il nome di un documento da mettere in una frase per l'operatore: «Ordine 2026/15», non un id.

---

### Che cosa risponde

* **La testata c'è**: l'etichetta del lettore della testata, cioè la parola del documento e il suo numero (o il codice); il preventivo porta anche la revisione.
* **La testata non c'è**: la parola del documento e l'id, «Ordine #12». Un messaggio d'errore ha comunque un nome da mostrare, anche quando il documento è appena stato cancellato.
* **Id vuoto**: niente.

La parola è quella di `config.sorgenti`, la stessa in tutti e due i casi.

---

### Perché non sta nel lettore della testata

Il lettore della testata risponde con zero righe quando la testata non esiste, e chi lo chiama conta su quel segnale. Il ripiego «parola e id» serve solo a chi deve scrivere un messaggio: sta qui, in un posto solo, invece che ripetuto in ogni chiamante.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il codice del documento non è uno di quelli che il lettore della testata conosce.

---

### Test

* `db/pgtap/script/test-stato-testata-dal-catalogo-v1.sql` — testata presente, testata assente, id vuoto.

---

### Note di migrazione

* 2026-12-23 — nasce per togliere il ripiego dell'etichetta da tre chiamanti, che lo componevano ognuno a modo suo a partire dal codice del documento.

---

{% include-markdown "signature-core.md" %}
