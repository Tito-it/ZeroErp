## 📘 Documentazione Concettuale – Tabella `magazzino.note_trasferimento_riga`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe) — la riga di trasferimento che queste note annotano
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la testata a cui la riga appartiene
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — la tabella madre delle partizioni di magazzino
> * [vendite.note](/dbzero/vendite/tabelle/note) — il meccanismo delle note, documentato per intero

---

### 🎯 Scopo Principale

La partizione delle note di riga di un trasferimento interno ([magazzino.trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe)): la nota vale per una singola voce spostata, dentro la sua testata.

---

### Oggi nessuno le scrive

Nessun verbo scrive le note di un trasferimento, e l'applicazione ha sulla tabella il solo `SELECT`: la
partizione esiste e si legge, ma non ha una strada per essere scritta finché non nascerà il verbo delle note. Nessun
controllo guarda lo stato del documento: la tabella, da sé, accetterebbe una nota anche su un
documento registrato o annullato.

---

### ⚠️ Che cosa oggi non copre

La nota di riga porta la testata e la riga in due colonne, ciascuna con la sua chiave esterna,
ma nessun controllo verifica che la riga appartenga a quella testata: una nota potrebbe stare
sotto la testata di un documento e nominare la riga di un altro. È prevista la correzione
quando nascerà il verbo delle note.

---

{% include-markdown "it/dbzero/magazzino/_note-partizioni.md" %}

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
