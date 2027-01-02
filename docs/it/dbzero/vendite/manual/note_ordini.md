## 📘 Documentazione Concettuale – Tabella `vendite.note_ordini`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella di cui è una partizione: qui sta tutta la spiegazione
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine a cui le note appartengono

---

### 🎯 Scopo Principale

Le note degli ordini di vendita, di testata e di riga: è la partizione di `vendite.note` per il tipo `ORDINE_VENDITA`.

Si leggono e si scrivono da `vendite.note`, dove stanno le regole comuni a tutti i documenti.

---

### Che cosa aggiunge la partizione

* Le chiavi esterne verso l'ordine e la sua riga: una nota sta su un ordine che esiste.
* Una nota **da stampare** si aggiunge, si cambia e si toglie solo con l'ordine in bozza (`E_NOTA_DOC_NON_BOZZA`): fa parte del foglio consegnato. Una nota interna resta libera, ma fuori bozza non diventa da stampare.
* Il cliente che legge il suo ordine vede solo le note che si stampano.

---

### Test

* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — le note da stampare ferme fuori bozza.
* `db/pgtap/rls/test-rls-ordini-satelliti.sql` — il perimetro, e ciò che vede il cliente.

---

{% include-markdown "signature-core.md" %}
