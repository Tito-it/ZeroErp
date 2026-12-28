## 📘 Documentazione Concettuale – Funzione `script.fn_righe_posizioni_applica`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_posizione](/dbzero/script/funzioni/trgfn_righe_guard_posizione) — il guard di cui apre la porta
> * [script.trgfn_righe_rinumera_dopo_cancellazione](/dbzero/script/funzioni/trgfn_righe_rinumera_dopo_cancellazione) — la rinumerazione, che la chiama
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo delle frecce, che la chiama
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga

---

### 🎯 Scopo Principale

Scrive le posizioni nuove di alcune righe di un documento. È l'unica strada con cui una posizione cambia.

Chi chiama ha già deciso quale riga va dove; qui si scrive e basta. Lo scambio e la rinumerazione hanno così la stessa
fila, la stessa porta e gli stessi controlli.

---

### ⭐ Due passate, perché due righe non stanno nello stesso posto

Un indice vieta due righe nella stessa posizione, anche solo per un istante. Scambiare la 2 con la 3 in un colpo solo lo
urterebbe. Le righe vanno prima su numeri negativi, fuori dalla strada, e poi al posto finale. Se il posto finale è già
di un'altra riga, l'indice ferma tutto.

---

### ⛔ Dall'applicazione non passa

Apre la porta del guard della posizione e la richiude, anche se qualcosa va storto. Ma il guard chiede pure che a scrivere
sia il proprietario della tabella, e questa funzione gira coi diritti di chi la chiama. Passa quindi solo da dentro le funzioni
del proprietario.

Gli altri guard delle righe restano accesi, compreso il lucchetto fuori dalla bozza.

---

### Codici errore

* `E_DBOPS_CHIAMATA_NON_VALIDA`: righe e posizioni non si corrispondono, hanno vuoti o doppioni; la tabella non porta il
  guard della posizione; una riga non è di quel documento.

---

### Test

* `db/pgtap/vendite/test-righe-posizione-v1.sql` — chiamata dall'app la ferma il guard, chiamata dal verbo passa.
* `db/pgtap/vendite/test-righe-scambio-buchi-v1.sql` — la usa per costruire i buchi nella numerazione.

---

{% include-markdown "signature-core.md" %}
