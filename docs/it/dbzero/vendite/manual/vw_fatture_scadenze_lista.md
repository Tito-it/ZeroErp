## 📘 Documentazione Concettuale – Vista `vendite.vw_fatture_scadenze_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — le rate, con la loro row security
>
> Approfondimento viste:
>
> * [vendite.vw_fatture_lista](/dbzero/vendite/views/vw_fatture_lista) — la sorella del documento, con gli stessi nomi di colonna
> * [pagamenti.vw_saldi_rate](/dbzero/pagamenti/views/vw_saldi_rate) — **i saldi**, che qui non ci sono
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — il saldo delle rate di una pagina
> * [vendite.fn_numero_documento_fattura](/dbzero/vendite/funzioni/fn_numero_documento_fattura) — il numero come si legge
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — l'incasso della rata

---

### 🎯 Scopo Principale

L'**identità delle rate**: una riga per rata di `vendite.fatture_scadenze`, col suo documento, il cliente e l'azienda.

È la sorgente della lista delle rate e della scelta di una rata da incassare.

---

### ⛔ Nessun saldo, e niente che ne derivi

Il residuo è dei pagamenti, e ha una sede sua. Chi legge una pagina di rate chiede i saldi di quelle; chi legge tutto affianca
`pagamenti.vw_saldi_rate`. «Scaduta» e «insoluta» derivano dal residuo, e non stanno qui.

---

### I nomi che contano

* La chiave si chiama **`scadenza_id`**, come la chiamano i pagamenti.
* **`numero`**, il contatore, resta accanto a **`numero_documento`**, il numero parlante: chi cerca una rata filtra per numero **esatto**, e 101 non
  deve portare 1010. Su una fattura non numerata il numero parlante è vuoto, mai una stringa vuota.

---

### La vista non filtra

Gira coi diritti di chi legge, e a decidere è la row security delle rate: l'operatore vede quelle delle sue aziende, il cliente quelle dei suoi conti.

---

### ⭐ Una rata visibile non sparisce

Sono obbligatori solo due collegamenti, che ci sono sempre: la testata e la natura del documento. Tutto il resto è facoltativo: una rata su una
bozza senza numero compare senza quel campo.

---

### Non si appoggia sulla lista delle fatture

I collegamenti sono scritti qui, non ereditati da `vendite.vw_fatture_lista`: appoggiarsi a quella porterebbe in ogni lettura delle rate anche ciò che
serve solo alla lista dei documenti, come la pratica.

---

### Test

* `db/pgtap/vendite/test-vw-fatture-scadenze-lista-v1.sql` — i nomi, nessun saldo, nessuna riga moltiplicata, la rata sulla bozza, il perimetro uguale a
  quello della tabella.

---

### Note di migrazione

* 2026-09-17 — nasce per la ricerca delle rate in distinta (brief-db-distinta-ricerca-rate).

---

{% include-markdown "signature-core.md" %}
