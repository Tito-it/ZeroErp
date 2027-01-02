## 📘 Documentazione Concettuale – Tabella `vendite.note_attivita_fatturabili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella madre, con le regole comuni a tutte le note
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — l'attività a cui la nota appartiene
>
> Approfondimento funzioni:
>
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — le scrive, dal documento
> * [vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_note_alla_riga_fattura) — le porta in fattura
>
> Guide:
>
> * [Righe del documento](/guide/righe-del-documento) — le note lungo la catena di vendita

---

### 🎯 Scopo Principale

La partizione delle note per le attività fatturabili: le note che un'attività porta dal documento alla fattura.

---

### Due ancore

* **`RIGA`**: le note della riga di documento che l'attività è. In fattura vanno sulla riga.
* **`KIT`**: le note della riga del kit di cui l'attività è un pezzo. In fattura vanno sulla testa del kit, una volta sola per tutti i
  pezzi.

---

### ⚠️ Ogni emissione le riscrive

L'emissione toglie quelle che l'attività aveva e ricopia quelle del documento com'è in quel momento. Una nota scritta a mano
sull'attività si perde alla prossima emissione: si scrive sul documento d'origine.

---

{% include-markdown "signature-core.md" %}
