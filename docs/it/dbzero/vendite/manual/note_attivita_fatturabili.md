## 📘 Documentazione Concettuale – Tabella `vendite.note_attivita_fatturabili` (partizione)

> 👀 **Vedi anche**
>
**Approfondimento tabelle:**
>
• [vendite.note](/dbzero/vendite/tabelle/note)   

---
### 🎯 Scopo Principale
`vendite.note_attivita_fatturabili` gestisce **note testuali**. 
Vedi documento principale [vendite.note](/dbzero/vendite/tabelle/note)

Ultima revisione: 2026-12-10

Le note che un'attività porta dal documento alla fattura. Con `anchor_tipo = 'RIGA'` sono della riga di
documento che l'attività è; con `anchor_tipo = 'KIT'` sono della riga del kit di cui l'attività è un
pezzo, e in fattura vanno sulla testa del kit, una volta sola per tutti i pezzi. Le riscrive ogni
emissione ([vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa)).
