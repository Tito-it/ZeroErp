## 📘 Documentazione Concettuale – Funzione `script.fn_indirizzo_documento_fuori_cliente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica, letto com'è oggi
>
> Approfondimento funzioni:
>
> * [script.fn_get_cliente_testata_documento](/dbzero/script/funzioni/fn_get_cliente_testata_documento) — il cliente con cui si confronta
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la scelta dell'indirizzo, con la stessa regola sulla fornitura
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — il motivo d'emissione
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — il guard in scrittura
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — il cambio di cliente in bozza

---

### 🎯 Scopo Principale

Dice se un indirizzo scritto su un documento è del cliente di quel documento. Il risultato è assente quando lo è, altrimenti è il motivo.

La stessa domanda si fa in tre momenti: quando l'indirizzo si scrive, quando il cliente cambia e quando il documento si
emette. Con una risposta sola non può succedere che un indirizzo accettato in bozza sia poi rifiutato all'emissione per una regola diversa.

---

### I due motivi

* `ALTRO_CLIENTE`: l'indirizzo viene dall'anagrafica di un altro ruolo.
* `ALTRA_FORNITURA`: è del cliente giusto, ma legato a una fornitura diversa da quella del documento. Vale anche quando il
  documento non ne ha una: lì vanno solo gli indirizzi generici del cliente.

---

### Quando non si giudica

* Un indirizzo **scritto a mano** non viene da nessuna anagrafica: resta valido anche se il cliente cambia.
* Un documento che non ha ancora un cliente non ha niente con cui confrontare.

---

### ⚠️ Una riga che si contraddice non è del cliente

La riga porta sia l'indirizzo d'origine sia il ruolo d'origine. Se il ruolo dice il cliente giusto ma l'indirizzo è di
un altro, la risposta è `ALTRO_CLIENTE`: si guardano tutti e due.

L'indirizzo d'anagrafica si legge fuori dalla row security. Quello del cliente di un'altra azienda, nascosto, passerebbe
altrimenti per buono.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — scrittura, cambio di cliente ed emissione.
* `db/pgtap/rls/test-rls-figli-del-ruolo-v1.sql` — l'indirizzo che chi scrive non vede.

---

{% include-markdown "signature-core.md" %}
