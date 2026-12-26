## 📘 Documentazione Concettuale – Funzione `script.fn_check_indirizzi_documento_cliente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_indirizzo_documento_fuori_cliente](/dbzero/script/funzioni/fn_indirizzo_documento_fuori_cliente) — il predicato su una riga d'indirizzo
> * [script.fn_get_cliente_testata_documento](/dbzero/script/funzioni/fn_get_cliente_testata_documento) — il cliente del documento, letto senza RLS
> * [script.fn_doc_indirizzi_sede](/dbzero/script/funzioni/fn_doc_indirizzi_sede) — la tabella degli indirizzi di ogni documento
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — il guard di scrittura, con lo stesso predicato
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la usa all'emissione della bolla
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — la usa all'emissione del preventivo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi del documento e il loro cliente

---

### 🎯 Scopo Principale

Dice se un documento porta un indirizzo preso dall'anagrafica che non è del suo cliente; se sono tutti del cliente,
risponde con un elenco vuoto.

È un motivo d'emissione comune a più documenti: chi deve far uscire un documento la chiama accanto agli altri suoi
motivi, così il pulsante spento e il rifiuto dicono la stessa cosa. Non solleva e non scrive.

---

### Che cosa vuol dire «del cliente»

Ogni indirizzo del documento ricorda da dove è stato preso. La regola sta in un predicato a parte, lo stesso che usano
il guard di scrittura degli indirizzi e il trigger che toglie gli indirizzi quando il cliente cambia: guard, cambio di
cliente e motivo d'emissione non possono rispondere in due modi.

* un indirizzo **scritto a mano** (una-tantum) resta sempre valido, anche col cliente che cambia;
* un indirizzo d'anagrafica è fuori se appartiene a un **altro cliente**, oppure a un'**altra fornitura** dello stesso
  cliente;
* un documento che non ha ancora un cliente non ha niente con cui confrontare, e non dà motivo.

Il cliente del documento lo legge un lettore che non passa dalla sicurezza per riga, così una testata che chi chiama
non vede non diventa «senza cliente».

L'emissione lo ricontrolla anche se il guard di scrittura c'è già: copre le righe scritte prima del guard e l'indirizzo
che in anagrafica è passato, nel frattempo, a un'altra fornitura.

---

### I documenti e i lettori

I documenti sono quelli che hanno una tabella d'indirizzi: bolla, ordine, preventivo, offerta, contratto e fattura, col
codice della loro sorgente. La leggono oggi l'emissione della bolla e del preventivo, la capability e il guard della
transizione dell'offerta (verso l'emissione) e del contratto (verso l'attivazione).

Il motivo è uno solo, anche quando gli indirizzi fuori sono più d'uno: nel dettaglio porta l'elenco dei tipi
d'indirizzo fuori posto, e nei `valori` il nome leggibile del primo, che va nella frase.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — testata assente o non positiva.
* `E_DOC_TIPO_NON_GESTITO` — il documento non ha una tabella d'indirizzi.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-indirizzi-documento-seguono-cliente-v1.sql` — il motivo sui documenti, l'indirizzo una-tantum, l'altro cliente
  e l'altra fornitura.

---

### Note di migrazione

* 2026-10-11 — nasce quando gli indirizzi del documento cominciano a seguire il cliente.
* 2026-10-19 — il documento si sceglie col codice della sorgente (`DDT_VENDITA`, `ORDINE_VENDITA`,
  `OFFERTA_COMMERCIALE`) al posto dei codici corti di prima.

---

{% include-markdown "signature-core.md" %}
