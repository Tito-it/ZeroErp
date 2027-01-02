## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_offerta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [config.stati_doc_offerte_transizioni](/dbzero/config/tabelle/stati_doc_offerte_transizioni) — la matrice: azione e motivazione di ogni passaggio
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — le condizioni dei passaggi
> * [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — l'annullo con la conferma dei legami
> * [vendite.fn_offerta_proietta_stato_revisione](/dbzero/vendite/funzioni/fn_offerta_proietta_stato_revisione) — i due passaggi che fa il sistema
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — la prima riga comune a tutti i verbi
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i verbi di stato
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — il ciclo dell'offerta

---

### 🎯 Scopo Principale

Il verbo di stato dell'offerta: l'emissione, l'accettazione, il rifiuto e l'annullo che un operatore chiede passano da qui.

Restituisce lo stato di prima e quello nuovo.

---

### ⭐ Lo stato si scrive solo dai verbi

Un aggiornamento diretto della colonna è rifiutato (`E_DOC_STATO_SOLO_DAL_VERBO`). Il superamento, e il ritorno della revisione precedente, li fa il sistema come conseguenza delle revisioni: chiesti qui sono rifiutati
(`E_DOC_PASSAGGIO_DI_PROCESSO`).

---

### Il permesso lo dice il passaggio

Emettere, e annullare un'offerta accettata, chiedono l'azione `emetti_offerta` (`E_PERMESSO_NEGATO`). Accettare, rifiutare e annullare una bozza chiedono solo il permesso sulle offerte, che controlla il backend.

---

### La motivazione: dove serve, e solo lì

* Sul **rifiuto** e sui due **annulli** è obbligatoria; una di soli spazi conta come assente (`E_OFFERTA_MOTIVAZIONE_OBBLIGATORIA`).
* Su emissione e accettazione **non si accetta** (`E_OFFERTA_MOTIVAZIONE_NON_AMMESSA`): la colonna è il motivo di una chiusura negativa. Non si scarta in silenzio, perché chi l'ha scritta crederebbe che sia stata presa.

Quali passaggi la chiedono lo dice la matrice. Si scrive prima dello stato, nella stessa transazione.

---

### Le condizioni le giudica il guard

Il verbo non conosce le regole del passaggio: le applica il guard della tabella quando lo stato si scrive. All'emissione sono il listino da congelare, i prezzi autorizzati, gli indirizzi del cliente, le righe ammesse e i kit col
prezzo negoziato, che devono avere i loro componenti. All'accettazione i prezzi; all'annullo nessun contratto o ordine vivo.

L'annullo di una revisione che farebbe tornare emessa la precedente, chiesto qui, è rifiutato (`E_DOC_ANNULLO_CON_LEGAMI`): la conferma la raccoglie `vendite.fn_annulla_offerta`.

---

### Il perimetro

Un'offerta che l'operatore non vede è come inesistente. La funzione gira coi diritti del proprietario, e per questo controlla da sé il perimetro di chi chiama.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — l'offerta non è indicata.
* `E_OFFERTA_NON_TROVATA` — l'offerta non c'è, o è fuori perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — lo stato chiesto non esiste, o è spento. Si indica col suo `codice_interno`.
* `E_DOC_GIA_NELLO_STATO` — l'offerta è già in quello stato.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — il passaggio lo fa solo il sistema.
* `E_PERMESSO_NEGATO` — manca l'azione del passaggio.
* `E_OFFERTA_MOTIVAZIONE_OBBLIGATORIA`, `E_OFFERTA_MOTIVAZIONE_NON_AMMESSA` — la motivazione manca, o è di troppo.

Gli altri vengono dal guard di transizione.

---

### Test

* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — permesso, perimetro, porta sullo stato.
* `db/pgtap/vendite/test-offerta-motivazione-solo-dove-chiesta-v1.sql` — la motivazione.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_state_machine.sql` — i passaggi.

---

### Note di migrazione

* 2026-10-26 — nasce: prima lo stato lo scriveva il backend con un aggiornamento diretto (brief-modello-documento-vendita).
* 2026-10-31 — una motivazione dove non serve si rifiuta; prima si scriveva.

---

{% include-markdown "signature-core.md" %}
