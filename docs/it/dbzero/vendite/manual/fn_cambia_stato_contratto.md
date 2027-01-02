## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [config.transizioni_stati_contratti](/dbzero/config/tabelle/transizioni_stati_contratti) — la matrice dei passaggi, con l'azione di ciascuno
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — le condizioni dei passaggi
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — la cessazione con la sua data
> * [vendite.fn_annulla_contratto](/dbzero/vendite/funzioni/fn_annulla_contratto) — l'annullo con la conferma dei legami
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — la prima riga comune a tutti i verbi
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura comune dello stato
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i verbi di stato
> * [Gestione contratti](/guide/gestione-contratti) — il ciclo del contratto

---

### 🎯 Scopo Principale

Il verbo di stato del contratto: ogni cambio di stato che un operatore chiede passa da qui. Serve soprattutto all'attivazione, che è l'emissione del contratto.

Restituisce lo stato di prima e quello nuovo.

---

### ⭐ Lo stato si scrive solo dai verbi

Un aggiornamento diretto della colonna è rifiutato (`E_DOC_STATO_SOLO_DAL_VERBO`). Così permesso, perimetro e condizioni valgono per chiunque scriva, non solo per chi passa dal backend.

---

### Il permesso lo dice il passaggio

La riga del passaggio nella matrice nomina l'azione che serve. Attivare e cessare chiedono `emetti_contratto` (`E_PERMESSO_NEGATO`). Annullare una bozza chiede solo il permesso sui contratti, che controlla il backend.

---

### Le condizioni le giudica il guard

Il verbo non conosce le regole del passaggio: le applica il guard della tabella, quando lo stato si scrive. All'attivazione sono il listino coi prezzi, i prezzi autorizzati, gli indirizzi del cliente, le righe ammesse e nessun
contratto vincolante sovrapposto.

---

### Cessazione e annullo hanno un verbo loro

* La **cessazione** chiesta qui passa solo se la data di fine c'è già ed è arrivata. Chi vuole cessare con una data usa `vendite.fn_cessa_contratto`, che distingue fra oggi e una data futura.
* L'**annullo** di un contratto con legami, chiesto qui, è rifiutato (`E_DOC_ANNULLO_CON_LEGAMI`): la conferma la raccoglie `vendite.fn_annulla_contratto`.

---

### Il perimetro

Un contratto che l'operatore non vede è come inesistente. La funzione gira coi diritti del proprietario, e per questo controlla da sé il perimetro di chi chiama.

---

### ⚠️ Che cosa oggi non copre

* Due rifiuti mostrano l'id del contratto invece del numero: il passaggio non ammesso e l'attivazione di un contratto senza listino e senza righe (OC-10).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — il contratto non è indicato.
* `E_CONTRATTO_NON_TROVATO` — il contratto non c'è, o è fuori perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — lo stato chiesto non esiste, o è spento. Si indica col suo `codice_interno`.
* `E_DOC_GIA_NELLO_STATO` — il contratto è già in quello stato.
* `E_PERMESSO_NEGATO` — manca l'azione del passaggio.

Gli altri vengono dal guard di transizione e dal controllo sul listino.

---

### Test

* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — permesso, perimetro, porta sullo stato.
* `db/pgtap/vendite/test-contratti-guard-transizione-stato-v1.sql` — i passaggi ammessi e no.
* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — le regole seguono le marche del vocabolario.

---

### Note di migrazione

* 2026-10-26 — nasce: prima lo stato lo scriveva il backend con un aggiornamento diretto (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
