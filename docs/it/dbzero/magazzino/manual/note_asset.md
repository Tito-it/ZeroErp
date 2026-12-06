## 📘 Documentazione Concettuale – Tabella `magazzino.note_asset`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — il pezzo serializzato che queste note annotano
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — la tabella madre delle partizioni di magazzino
> * [vendite.note](/dbzero/vendite/tabelle/note) — il meccanismo delle note, documentato per intero

---

### 🎯 Scopo Principale

La partizione delle note di magazzino che annotano un pezzo serializzato ([magazzino.assets](/dbzero/magazzino/tabelle/assets)).

---

### ⚠️ Che cosa oggi non copre

**Una nota impedisce di spegnere l'asset.** Il blocco allo spegnimento conta le righe di questa
partizione come ogni altra figlia: basta una nota perché un asset resti attivo finché la nota esiste. È
deciso che le note non blocchino lo spegnimento.

---

{% include-markdown "it/dbzero/magazzino/_note-partizioni.md" %}

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
