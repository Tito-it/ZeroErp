## 📘 Documentazione Concettuale – Tabella `vendite.note_ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella di cui è una partizione: qui sta tutta la spiegazione
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla a cui le note appartengono

---

### 🎯 Scopo Principale

Le note delle bolle di vendita, di testata e di riga: è la partizione di `vendite.note` per il tipo `DDT_VENDITA`.

Si leggono e si scrivono da `vendite.note`, dove stanno le regole comuni a tutti i documenti.

---

### Che cosa aggiunge la partizione

* Le chiavi esterne verso la bolla e la sua riga: una nota sta su una bolla che esiste.
* Una nota **da stampare** si aggiunge, si cambia e si toglie solo con la bolla in bozza (`E_NOTA_DOC_NON_BOZZA`): fa parte del foglio consegnato. Una nota interna resta libera, ma fuori bozza non diventa da stampare.

---

{% include-markdown "signature-core.md" %}
