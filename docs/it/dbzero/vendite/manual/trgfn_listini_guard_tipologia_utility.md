## 📘 Documentazione Concettuale – Funzione Trigger `vendite.trgfn_listini_guard_tipologia_utility`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
Tabelle:
>
[vendite.listini](/dbzero/vendite/tabelle/listini)
> [config.listini_tipologie_utilities](/dbzero/config/manual/listini_tipologie_utilities)
> [config.listini_tipologie](/dbzero/config/manual/listini_tipologie)

---
### 🎯 Scopo Principale

Un listino nasce, o cambia utility e tipo, solo su una coppia che l'utility ammette. La coppia la giudica [config.fn_tipologia_listino_ammessa](/dbzero/config/funzioni/fn_tipologia_listino_ammessa), la stessa che usano le righe di offerta e di contratto.

---

### Contesto di Esecuzione

* **Tipo**: `BEFORE INSERT OR UPDATE OF utility_id, tipologia_id` su `vendite.listini`
* **Nome trigger**: `trg_listini_a10_guard_tipologia_utility_ins_upd`
* **Fase**: `_a10_` (guard/block)
* Scatta quando `utility_id` o `tipologia_id` sono **nominate** nella modifica, anche col valore di prima: in quel caso non giudica

---

### Logica Operativa

1. In modifica, se la coppia è quella di prima → passa, anche se il tipo è stato spento
2. Se la coppia non è ammessa → errore `E_LISTINO_TIPOLOGIA_UTILITY`
3. Altrimenti → passa

---

### Codici errore

| Codice | Condizione | Messaggio |
| --- | --- | --- |
| `E_LISTINO_TIPOLOGIA_UTILITY` | Coppia utility/tipologia non ammessa o non attiva nella matrice | «L'utility %s non ammette listini di tipo %s.» I due valori sono le **descrizioni** dell'utility e del tipo, non gli id: gli id restano nel contesto dell'errore |

---

### Note operative

* La matrice la scrive il verbo [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility), dal SUPER_ADMIN: l'applicazione la legge soltanto.
* Il trigger e` il terzo livello di validazione (dopo UI e service Python) — defense-in-depth.
* Una combinazione si spegne dal verbo, senza cancellarla. I listini già creati con quella coppia restano validi e si correggono; non ne nascono di nuovi, e un altro listino non si sposta su quella coppia.

---

{% include-markdown "signature-core.md" %}
