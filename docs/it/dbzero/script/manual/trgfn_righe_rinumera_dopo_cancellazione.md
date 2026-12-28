## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_rinumera_dopo_cancellazione`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_righe_posizioni_applica](/dbzero/script/funzioni/fn_righe_posizioni_applica) — la scrittura delle posizioni
> * [script.trgfn_righe_guard_posizione](/dbzero/script/funzioni/trgfn_righe_guard_posizione) — il guard della posizione
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga

---

### 🎯 Scopo Principale

Quando si cancellano righe da un documento, fa scalare le successive, così la cancellazione non lascia un buco.

---

### ⭐ Chiude solo il buco che si è aperto

Ogni riga che resta scala di quante righe tolte la precedevano. I buchi che c'erano già restano: non è una rinumerazione
da capo. Su 1, 2, 5, 6, tolta la 2, restano 1, 4, 5.

Lavora una volta per istruzione, non per riga: togliere tre righe insieme fa scalare le altre una volta sola.

---

### Quando non fa niente

* Se si cancella tutto il documento, le righe vanno via con la testata e non resta niente da rinumerare.
* Fuori dalla bozza la cancellazione non arriva fin qui: la ferma prima il lucchetto delle righe.

Gira coi diritti del proprietario, perché deve vedere tutte le righe del documento e perché il guard della posizione lo
pretende.

---

### Codici errore

* `E_TRIGGER_ARGOMENTI_INVALIDI`: il trigger è montato male.

---

### Test

* `db/pgtap/vendite/test-righe-posizione-v1.sql` — i cinque montaggi, una riga tolta e due righe tolte insieme.

---

{% include-markdown "signature-core.md" %}
