## 📘 Documentazione Concettuale – Funzione `script.fn_get_cliente_testata_documento`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto, da cui viene spesso il cliente
>
> Approfondimento funzioni:
>
> * [script.fn_indirizzo_documento_fuori_cliente](/dbzero/script/funzioni/fn_indirizzo_documento_fuori_cliente) — il confronto fra un indirizzo e questo cliente
> * [script.fn_doc_indirizzi_sede](/dbzero/script/funzioni/fn_doc_indirizzi_sede) — dove stanno gli indirizzi del documento
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — la gemella che legge lo stato

---

### 🎯 Scopo Principale

Dice di chi è un documento di vendita: il ruolo del cliente e, quando c'è, la fornitura a cui si riferisce.

È l'ancora con cui si giudicano gli indirizzi del documento.

---

### Ogni documento lo tiene in un posto diverso

* **Bolla**: il destinatario. La fornitura viene dal conto, e manca nella bolla che non ha un conto.
* **Ordine**: il cliente scritto sull'ordine, e la fornitura del conto.
* **Preventivo, offerta, contratto**: il cliente del conto, e la fornitura scritta sul documento.
* **Fattura**: cliente e fornitura del conto, come quando se ne copia l'intestazione.

Dove il cliente è scritto in due posti, le chiavi esterne garantiscono che coincidano.

---

### ⭐ Legge fuori dal perimetro di chi chiede

Testate e conti hanno la row security. Un guard che leggesse con gli occhi di chi scrive non distinguerebbe «il documento
non c'è» da «non lo vedo», e potrebbe lasciar passare. Nessuna riga vuol dire che il documento non esiste.

⛔ Per la stessa ragione non è un permesso: chi la chiama controlla da sé che il documento sia visibile.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO`: il codice del documento non è fra i sei. È un errore di chi chiama, non dei dati.

---

{% include-markdown "signature-core.md" %}
