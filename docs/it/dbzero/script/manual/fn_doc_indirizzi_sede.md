## 📘 Documentazione Concettuale – Funzione `script.fn_doc_indirizzi_sede`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_cliente_testata_documento](/dbzero/script/funzioni/fn_get_cliente_testata_documento) — l'altra metà: di chi è il documento
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — il motivo d'emissione sugli indirizzi
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — l'indirizzo proposto
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — il guard sull'indirizzo d'altri
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — il cambio di cliente

---

### 🎯 Scopo Principale

Dice in quale tabella stanno gli indirizzi di un documento di vendita e con quale colonna si legano alla testata.

Ogni documento ha la sua tabella di indirizzi, ma le regole sono le stesse per tutti. Chi le applica riceve il codice del
documento e chiede qui dove guardare, invece di riscrivere lo stesso elenco.

---

### I documenti conosciuti

Preventivo, offerta, contratto, ordine, bolla e fattura, nominati col codice della sorgente. È una mappa scritta nella
funzione: un documento nuovo con i suoi indirizzi va aggiunto qui.

---

### Un codice ignoto non è un errore

Per un documento fuori elenco non rende nessuna riga, e decide chi chiama. Una lettura può concludere che non ci sono indirizzi; un
guard deve invece fermarsi.

---

{% include-markdown "signature-core.md" %}
