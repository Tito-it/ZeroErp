## 📘 Documentazione Concettuale – Funzione `vendite.fn_lookup_registro_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri fra cui cerca
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie di documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_registro_documento](/dbzero/vendite/funzioni/fn_get_registro_documento) — l'involucro che solleva, per chi scrive
> * [vendite.fn_lookup_registro_id](/dbzero/vendite/funzioni/fn_lookup_registro_id) — la stessa ricerca per la fattura
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Cerca il registro su cui un tipo di documento si numera per un'azienda, e se non lo trova risponde una riga vuota.

Non trovare non è un errore: è la risposta. La riga c'è **sempre**, anche tutta vuota.

---

### Il lettore e chi pretende

Questa è la metà che **legge**: serve a una lista, a un controllo, a una maschera che anticipa che cosa succederà. Chi sta
scrivendo un documento usa l'involucro, che davanti a un registro mancante ferma. La regola di ricerca è scritta qui una
volta sola, e l'involucro la eredita.

---

### Come sceglie

Fra i registri **accesi** di quella famiglia e di quell'azienda:

1. quello dedicato all'**utility** chiesta;
2. in mancanza, quello che vale per tutte le utility.

* ⛔ **Sull'azienda non c'è nessun ripiego.** Un registro di un'altra farebbe pescare due partite IVA dalla stessa serie:
  nessuna delle due avrebbe più una progressione propria, e nessun errore lo direbbe.
* ⚠️ **Un registro spento non entra nella scelta**: è una configurazione ritirata, e non deve tornare a numerare.

La serie è quella predefinita del registro; vuota vuol dire «nessuna serie».

---

### Perché la fattura ha un'altra strada

Una fattura sceglie il registro dal tipo documento e dalla natura, che bolle, ordini, resi e commesse non hanno. Per loro
bastano famiglia e azienda. Le due ricerche partono da chiavi diverse e restano due.

⚠️ Chiesta con la famiglia `FATTURA` questa funzione non si rifiuta: risponde il primo registro di fatture, che può non
essere quello giusto. Il rifiuto sta nell'involucro.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/vendite/test-registri-motore-trasloco-v1.sql` — risponde vuoto senza registro, e preferisce quello della
  utility.

---

{% include-markdown "signature-core.md" %}
