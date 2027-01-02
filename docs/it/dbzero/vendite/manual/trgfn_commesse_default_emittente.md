## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_default_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — l'azienda di un billing account
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — rifiuta un'azienda che non è quella del cliente

---

### 🎯 Scopo Principale

Quando una commessa nasce senza azienda emittente, le mette quella del suo cliente.

---

### Perché conta davvero

L'emittente è il dato con cui il sistema decide chi può vedere la commessa. Una commessa senza emittente non sarebbe incompleta: sarebbe
**invisibile**, in lista, nei cruscotti e in fatturazione. Per questo la colonna è obbligatoria, e qui si riempie.

Il riempimento avviene prima del controllo di perimetro, che giudica così il valore **vero**: una commessa creata da un operatore di una
sola azienda non viene respinta per un campo vuoto.

---

### ⭐ Dal cliente, non dall'operatore

Su ordini, preventivi, contratti e bolle l'emittente predefinito è quello **dell'operatore che li crea**: c'è una persona davanti a un
modulo. La commessa **non la crea nessuno a mano**: nasce quando un documento va in fatturazione, quindi il suo emittente si prende **dal
cliente**. «Di chi è questa commessa» e «chi fattura questo cliente» sono la stessa domanda.

---

### ⛔ Non sovrascrive mai

Un emittente già dichiarato resta com'è, e a giudicarlo ci pensa `script.trgfn_doc_guard_emittente_ba`, che lo rifiuta se non è quello del
cliente. Una correzione silenziosa farebbe passare una scrittura sbagliata **cambiandola**, e chi l'ha scritta non lo saprebbe mai.

Vale solo alla nascita. Chi sposta una commessa su un altro cliente deve dichiarare anche l'emittente: farlo seguire da solo sposterebbe la
commessa da un perimetro a un altro in silenzio.

---

### Codici errore

Non ne ha di suoi. Se il cliente non ha un'azienda, `anagrafiche.fn_get_emittente_fiscale_id` solleva `E_EMITTENTE_DEFAULT_MISSING`.

---

### Test

* `db/pgtap/vendite/test-commesse-emittente-invariante-v1.sql` — l'emittente derivato, quello dichiarato e sbagliato rifiutato.

---

### Note di migrazione

* 2026-08-26 — nasce insieme all'obbligo della colonna (brief-db-emittente-commessa-invariante).

---

{% include-markdown "signature-core.md" %}
