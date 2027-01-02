## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_indirizzi_obbligatori`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_indirizzi](/dbzero/vendite/tabelle/ddt_indirizzi) — gli indirizzi della bolla
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi sono obbligatori
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la sede delle regole
> * [script.fn_indirizzi_obbligatori_mancanti](/dbzero/script/funzioni/fn_indirizzi_obbligatori_mancanti) — quali indirizzi mancano
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — se un indirizzo è del cliente
> * [vendite.trgfn_ddt_guard_causale_emissione](/dbzero/vendite/funzioni/trgfn_ddt_guard_causale_emissione) — il guard gemello, sul valore delle righe
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'indirizzo di consegna

---

### 🎯 Scopo Principale

Ferma l'emissione di una bolla senza un indirizzo obbligatorio, o con un indirizzo che non è del suo cliente.

---

### I due motivi

1. **Manca un indirizzo obbligatorio** (`E_INDIRIZZO_DOC_OBBLIGATORIO`). Quali servono lo dice la configurazione, per l'ambito `DDT_VENDITA`: oggi la
   destinazione della merce, `CON`. Cambiare l'obbligo vuol dire cambiare la configurazione, non questa funzione.
2. **Un indirizzo d'anagrafica non è del cliente** (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`). In bozza lo tengono giusto i controlli degli indirizzi; l'emissione
   ricontrolla, perché nel frattempo un indirizzo può essere passato a un'altra fornitura.

Prima si chiede che gli indirizzi ci siano, poi che siano giusti. Un indirizzo scritto a mano soddisfa il primo motivo e non riguarda il secondo.

---

### Solo all'emissione

Una bozza può non avere ancora un indirizzo. Il controllo gira quando la bolla entra nello stato di emissione, quello che il vocabolario degli stati marca come tale;
negli altri passaggi tace.

Non c'è una strada che lo salti: una bolla nasce sempre in bozza, e una nascita in un altro stato è rifiutata.

---

### Chi decide, e chi solleva

Le regole le valuta `script.fn_check_ddt_emittibile`, la stessa che spegne il pulsante «Emetti». Questo guard la chiama una volta e ne solleva i soli motivi degli
indirizzi.

---

### Codici errore

* `E_INDIRIZZO_DOC_OBBLIGATORIO` — manca un tipo obbligatorio; la frase nomina quali.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — un indirizzo d'anagrafica è di un altro cliente, o di un'altra fornitura; la frase nomina il tipo.

---

### Test

* `db/pgtap/script/test-fn-check-ddt-emittibile-v1.sql` — la bolla senza indirizzi.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'indirizzo di un altro cliente.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — lo stato di emissione letto dal vocabolario.

---

### Note di migrazione

* 2026-07-11 — nasce, con l'indirizzo di consegna obbligatorio.
* 2026-10-11 — arriva il secondo motivo (brief-db-indirizzi-documento-seguono-il-cliente).
* 2026-10-20 — l'ambito si chiama `DDT_VENDITA`; prima `DDT`.

---

{% include-markdown "signature-core.md" %}
