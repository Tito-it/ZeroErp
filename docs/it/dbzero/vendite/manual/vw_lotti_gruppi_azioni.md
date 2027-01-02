## 📘 Documentazione Concettuale – Vista `vendite.vw_lotti_gruppi_azioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) · [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) · [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — da dove vengono i documenti del lotto
>
> Approfondimento funzioni:
>
> * [script.fn_check_documento_escludibile_da_giro](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro) — i motivi che impediscono l'uscita
> * [script.fn_gruppi_trascinati_da_uscita](/dbzero/script/funzioni/fn_gruppi_trascinati_da_uscita) — i documenti che verrebbero via insieme
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'azione

---

### 🎯 Scopo Principale

Per ogni documento di cui un lotto di fatturazione parla dice se si può togliere dal giro e, se no, perché; e quanti
altri documenti verrebbero via insieme.

È la **superficie** dell'azione `ESCLUDI_DOCUMENTO_DA_GIRO` nel registro `config.azioni_riga`. La leggono la lista dei
documenti del lotto e la scheda Critiche.

---

### ⭐ Il pulsante e l'errore dicono la stessa cosa

Il motivo è il **primo** della funzione di controllo: lo stesso con cui il verbo che esegue l'azione rifiuta. Un motivo
vuoto vuol dire «si può togliere». Accanto c'è la chiave di traduzione dello stesso motivo.

Quanti documenti vengono via insieme si dice solo dove l'azione è viva: dove è spenta la domanda non si pone.

---

### ⛔ Una riga mancante direbbe «si può togliere»

I documenti del lotto sono il **perimetro dichiarato**, unito agli **esiti** e alle **segnalazioni del giornale** che
nominano un documento. Servono tutti e tre: un giro di massa non dichiara il perimetro, un giro mirato ha documenti non
ancora tentati, e una segnalazione può nominare un documento che non sta in nessuno dei due. Così chi aggancia la vista
trova sempre la riga.

Una segnalazione del **giro**, senza documento, non ha riga: lì l'azione non ha oggetto.

---

### Come si legge

Si filtra per lotto: il controllo gira su ogni documento restituito. Si vedono solo i lotti del proprio perimetro.

---

### Test

* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — la superficie dell'azione nel registro.

---

### Note di migrazione

* 2026-10-27 — nasce: prima queste colonne le componeva il backend (brief-modello-documento-vendita §15.10).
* 2026-10-28 — entrano anche i documenti nominati dal solo giornale (brief-modello-documento-vendita §15.17).

---

{% include-markdown "signature-core.md" %}
