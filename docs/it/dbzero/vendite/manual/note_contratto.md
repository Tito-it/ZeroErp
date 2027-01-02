## 📘 Documentazione Concettuale – Tabella `vendite.note_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella madre, con le regole comuni a tutte le note
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga a cui una nota può stare

---

### 🎯 Scopo Principale

Le note di un contratto, sulla testata o su una riga. È la partizione `CONTRATTO` di `vendite.note`: la struttura, le posizioni e la stampa sono descritte nella pagina della tabella madre.

---

### Che cosa è del contratto

* Una nota di testata sta in testa, nel corpo o in fondo al documento; una nota di riga sopra o sotto la sua riga.
* Le note se ne vanno col contratto, e quelle di riga con la loro riga.
* Fuori bozza le note che escono **in stampa** sono ferme (`E_NOTA_DOC_NON_BOZZA`); quelle interne si scrivono ancora.
* Le note di un'offerta non passano al contratto che ne nasce.

---

### Test

* `db/pgtap/vendite/test-note-partitioning.sql` — le partizioni.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — il lucchetto sulle note in stampa.
* `db/pgtap/rls/test-rls-contratti-satelliti.sql` — il perimetro.

---

{% include-markdown "signature-core.md" %}
