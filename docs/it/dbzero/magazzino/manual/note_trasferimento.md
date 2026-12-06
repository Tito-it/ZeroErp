## 📘 Documentazione Concettuale – Tabella `magazzino.note_trasferimento`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — il documento di trasferimento che queste note annotano
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — la tabella madre delle partizioni di magazzino
> * [vendite.note](/dbzero/vendite/tabelle/note) — il meccanismo delle note, documentato per intero

---

### 🎯 Scopo Principale

La partizione delle note di testata di un trasferimento interno ([magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti)): la nota vale per l'intero documento.

---

### Oggi nessuno le scrive

Nessun verbo scrive le note di un trasferimento, e l'applicazione ha sulla tabella il solo `SELECT`: la
partizione esiste e si legge, ma non ha una strada per essere scritta finché non nascerà il verbo delle note. Nessun
controllo guarda lo stato del documento: la tabella, da sé, accetterebbe una nota anche su un
documento registrato o annullato.

---

{% include-markdown "it/dbzero/magazzino/_note-partizioni.md" %}

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
