## 📘 Documentazione Concettuale – Funzione `vendite.fn_doc_indirizzo_default`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — dice quale slot si riempie da solo
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_indirizzo_slot](/dbzero/script/funzioni/fn_resolve_indirizzo_slot) — il tipo dello slot, poi il ripiego
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — la chiama al cambio di cliente in bozza
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — chi risolve e chi copia

---

### 🎯 Scopo Principale

Riempie da sé lo slot d'indirizzo principale di un documento di vendita dall'anagrafica del suo cliente, **solo se è
vuoto**. Una copia dal documento padre e una scelta dell'operatore vincono sempre.

---

### Quale slot, e da dove

Lo slot è quello marcato di default per il documento in `config.tipi_indirizzi_allowed`: la consegna, su preventivo,
offerta, ordine, DDT e contratto. La fattura non ne ha uno, perché riempie tutti i suoi slot con
`vendite.fn_snapshot_indirizzi_fattura`; nemmeno il DDT d'acquisto, dove la consegna è il nostro magazzino.

L'indirizzo lo trova `script.fn_resolve_indirizzo_slot`, con la precedenza all'istanza del documento.

---

### Che cosa restituisce

Vero se ha scritto. Falso, senza errore, se il documento non ha uno slot di default, se non ha un cliente, se lo slot è
già pieno o se il cliente non ha l'indirizzo: che la consegna serva lo dice l'emissione.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id della testata assente o non positivo.
* `E_DOC_TIPO_NON_GESTITO` — il codice non è di un documento con gli indirizzi.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql`

---

{% include-markdown "signature-core.md" %}
