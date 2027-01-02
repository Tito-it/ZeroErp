## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa
> * [vendite.transizioni_stati_commessa](/dbzero/vendite/tabelle/transizioni_stati_commessa) — i passaggi ammessi e l'azione che chiedono
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — giudica matrice e condizioni
> * [vendite.fn_annulla_commessa](/dbzero/vendite/funzioni/fn_annulla_commessa) — l'annullo con documenti collegati
> * [vendite.fn_commessa_proietta_stato_emittibile](/dbzero/vendite/funzioni/fn_commessa_proietta_stato_emittibile) — il passaggio a pronta che segue un invio
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso del passaggio, comune ai documenti
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il verbo di stato comune ai documenti

---

### 🎯 Scopo Principale

Il verbo di stato della commessa: ogni cambio di stato che un operatore chiede passa da qui. «Rendi pronta», «riapri», «chiudi», e
l'annullo di una commessa senza documenti collegati.

---

### Il permesso lo dice il passaggio

La riga del passaggio nella matrice dice quale azione serve. «Rendi pronta», «riapri», «chiudi» e l'annullo di una commessa non in
bozza chiedono `cambia_stato_commessa`. L'annullo della bozza chiede solo il permesso sulla commessa, che controlla il backend.

Il permesso si controlla prima di ogni scrittura, insieme ad altri due casi: lo stato che la commessa ha già, e un passaggio di
processo chiesto a mano.

---

### Le condizioni le giudica il guard

Se il passaggio esiste, e se la commessa è in condizione di farlo, lo decide `vendite.trgfn_commesse_guard_transizione` quando lo
stato si scrive. Il verbo non ripete la matrice.

L'annullo di una commessa con documenti collegati non passa da qui senza conferma: si conferma con `vendite.fn_annulla_commessa`.

---

### Che cosa non passa da qui

Il passaggio a pronta che segue un invio della push lo scrive `vendite.fn_commessa_proietta_stato_emittibile`, col permesso della
push. Un aggiornamento diretto della colonna di stato è rifiutato.

---

### Il perimetro e lo stato chiesto

Gira coi diritti del proprietario, e solo l'applicazione la può eseguire. Cerca la commessa nel perimetro dell'operatore e la blocca:
quella che l'operatore non vede è come inesistente.

Lo stato si chiede col suo `codice_interno`. Uno stato che non c'è, o che è spento, è un errore. Restituisce la commessa, lo stato di
partenza e quello di arrivo.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la commessa.
* `E_COMMESSA_NON_TROVATA` — non esiste o è fuori dal perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — lo stato chiesto non c'è o è spento.
* `E_PERMESSO_NEGATO` — manca l'azione del passaggio.
* `E_DOC_GIA_NELLO_STATO` — la commessa è già in quello stato.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — il passaggio lo fa il sistema, non l'operatore.
* `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` e i codici delle condizioni — dal guard di transizione.
* `E_DOC_STATO_SOLO_DAL_VERBO` — non lo solleva questa funzione: è il rifiuto di chi scrive lo stato senza passare da un verbo.

---

### Test

* `db/pgtap/vendite/test-commessa-al-modello-v1.sql` — il verbo sul modello comune dei documenti.
* `db/pgtap/vendite/test-commesse-transizioni-stati-v1.sql` — i passaggi ammessi e rifiutati.

---

### Note di migrazione

* 2026-10-26 — passa al verbo comune del modello: prima era un aggiornamento senza controllo del permesso, con l'utente come
  parametro. Chi scrive lo dice l'audit dalla sessione (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
