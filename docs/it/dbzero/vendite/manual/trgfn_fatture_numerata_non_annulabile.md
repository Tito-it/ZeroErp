## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_numerata_non_annulabile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — gli stati di una fattura
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_guard_numero_fiscale](/dbzero/vendite/funzioni/trgfn_fatture_guard_numero_fiscale) — il fratello che ferma la cancellazione e il cambio di numero
> * [vendite.trgfn_fatture_guard_data_numerata](/dbzero/vendite/funzioni/trgfn_fatture_guard_data_numerata) — il fratello che ferma la data
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — che cosa si può fare di una fattura numerata

---

### 🎯 Scopo Principale

Impedisce di portare allo stato `ANNULLATA` una fattura che ha già un numero.

Una fattura numerata appartiene alla sequenza fiscale del suo registro: non si toglie, si rettifica con una nota di
credito. Se non è mai partita per lo SDI si può correggere tenendo il numero, oppure liberare il numero con il recupero.

---

### Quando scatta

A ogni modifica di una fattura, ma giudica solo se lo stato cambia davvero. Conta il **numero**, non lo stato di partenza:
una fattura senza numero, per lui, si può annullare. Conta anche un numero scritto nella stessa modifica.

---

### ⚠️ Che cosa oggi non copre

* **La frase porta l'id al posto del numero.** Il messaggio dice «fattura … già numerata», ma al posto del numero porta l'id
  interno: l'operatore legge un numero che sul documento non c'è. I due fratelli portano il numero, e anche il
  collegamento per aprire la fattura, che qui manca (NU-3).

---

### Codici errore

* `E_FATTURA_NON_ANNULLABILE` — annullamento di una fattura numerata.

---

{% include-markdown "signature-core.md" %}
