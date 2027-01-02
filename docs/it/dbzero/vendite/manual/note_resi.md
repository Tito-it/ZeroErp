## 📘 Documentazione Concettuale – Tabella `vendite.note_resi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella di cui è una partizione: qui sta tutta la spiegazione
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso a cui le note appartengono
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga, per le note di riga
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — le note di riga e il «si stampa»

---

### 🎯 Scopo Principale

Le note dei resi di vendita, di testata e di riga: è la partizione di `vendite.note` per il tipo `RESO_VENDITA`.

Si leggono e si scrivono da `vendite.note`, dove stanno le regole comuni a tutti i documenti.

---

### Che cosa aggiunge la partizione

* Le chiavi esterne verso il reso e la sua riga: una nota sta su un reso che esiste, e si cancella con lui.
* Una nota sta sulla testata, o prima o dopo una riga. Le note di un kit, qui, non ci sono.
* Una nota **da stampare** si aggiunge, si cambia e si toglie solo col reso in bozza (`E_NOTA_DOC_NON_BOZZA`). Una nota interna resta libera, ma fuori bozza non diventa da stampare.
* Una riga di reso che ha delle note non si disattiva.

---

### Le vede solo l'operatore

La policy ammette chi vede l'azienda del reso. Il cliente, dalla sua area, non le legge.

---

### Test

* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — la nota da stampare è ferma fuori bozza, su tutte le partizioni.
* `db/pgtap/rls/test-rls-resi-satelliti.sql` — ognuno vede le note dei propri resi, dalla partizione e dalla tabella madre.

---

{% include-markdown "signature-core.md" %}
