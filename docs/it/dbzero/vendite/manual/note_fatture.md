## 📘 Documentazione Concettuale – Tabella `vendite.note_fatture` (partizione)

> 👀 **Vedi anche**
>
**Approfondimento tabelle:**
>
• [vendite.note](/dbzero/vendite/tabelle/note)   

---
### 🎯 Scopo Principale
`vendite.note_fatture` gestisce **note testuali**. 
Vedi documento principale [vendite.note](/dbzero/vendite/tabelle/note)

Ultima revisione: 2026-12-10

Le note della fattura: di testata, scritte a mano in bozza; di **riga** e di **kit**, scritte solo dalla
generazione. Una nota di kit (`anchor_tipo = 'KIT'`) è della testa di un kit, che in fattura non ha una
riga: la dice `target_kit_key`, la `kit_key` delle righe dei pezzi.
