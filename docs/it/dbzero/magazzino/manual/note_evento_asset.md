## 📘 Documentazione Concettuale – Tabella `magazzino.note_evento_asset`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.eventi_assets](/dbzero/magazzino/tabelle/eventi_assets) — l'evento del ciclo di vita che queste note annotano
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — la tabella madre delle partizioni di magazzino
> * [vendite.note](/dbzero/vendite/tabelle/note) — il meccanismo delle note, documentato per intero

---

### 🎯 Scopo Principale

La partizione delle note di magazzino che annotano un evento del ciclo di vita di un asset ([magazzino.eventi_assets](/dbzero/magazzino/tabelle/eventi_assets)).

---

### ⚠️ Che cosa oggi non copre

**Una nota impedisce di spegnere l'evento.** Il blocco allo spegnimento conta le righe di questa
partizione come ogni altra figlia: basta una nota perché un evento resti attivo finché la nota esiste. È
deciso che le note non blocchino lo spegnimento.

---

{% include-markdown "it/dbzero/magazzino/_note-partizioni.md" %}

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
