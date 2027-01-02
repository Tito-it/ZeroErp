## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatturazione_lotti_gen_codice`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — la tabella su cui è montata
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la riga `lotti_fatturazione`, che dà la forma del codice
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — compone il codice
> * [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — scrive e ritira questa funzione

---

### 🎯 Scopo Principale

Dà un codice al lotto di fatturazione che nasce senza, o a cui il codice viene svuotato.

---

### Un codice dato da chi scrive resta il suo

Il codice si genera solo se manca o è vuoto, alla nascita e quando la colonna si riscrive. Maiuscole e forma le giudicano gli
altri trigger della tabella.

---

### ⛔ Non si modifica a mano

La funzione è generata: la crea, la riscrive e la toglie il trigger di `config.sistema_codici`, dalla riga
`lotti_fatturazione`. Chi vuole un'altra forma cambia quella riga.

---

{% include-markdown "signature-core.md" %}
