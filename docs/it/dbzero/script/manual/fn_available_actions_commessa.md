## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_commessa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — il documento
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — il vocabolario degli stati: i significati della destinazione, `modificabile`, `emittibile`, la nota di stato
> * [vendite.transizioni_stati_commessa](/dbzero/vendite/tabelle/transizioni_stati_commessa) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [script.fn_check_commessa_pronta_fatturazione](/dbzero/script/funzioni/fn_check_commessa_pronta_fatturazione), [script.fn_check_commessa_chiudibile](/dbzero/script/funzioni/fn_check_commessa_chiudibile), [script.fn_check_commessa_annullabile](/dbzero/script/funzioni/fn_check_commessa_annullabile) — i motivi che spengono un'azione
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il ciclo di vita della commessa
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability della commessa per il dettaglio dell'API: quali passaggi di stato proporre all'operatore, quali spegnere e perché, e se le righe si possono ancora modificare.

È di sola lettura: il passaggio lo esegue `vendite.fn_cambia_stato_commessa`, e lo rifiuta il guard della commessa se non è ammesso. La commessa non ha azioni applicative proprie: il push è verso la commessa, non un'azione della commessa.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`. I passaggi automatici non diventano pulsanti.

Un passaggio che porta un'azione di processo sulla sua riga della matrice si **nasconde** a chi non ha l'azione: il permesso non è qualcosa che l'operatore possa risolvere da solo. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché.

Ogni azione porta la chiave e l'etichetta, la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma, l'aspetto, `enabled` e l'elenco intero dei motivi (`reasons`). Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### I motivi, per destinazione

* Verso lo stato **emittibile** (la commessa pronta da fatturare): i motivi di `script.fn_check_commessa_pronta_fatturazione`.
* Verso lo stato **d'annullo** (`is_abortito`): i motivi di `script.fn_check_commessa_annullabile`.
* Verso lo stato di **chiusura**: i motivi di `script.fn_check_commessa_chiudibile`. Questa destinazione si riconosce dal codice dello stato, non da una colonna del vocabolario.
* Verso le altre destinazioni: nessun motivo, l'azione è accesa.

Le check sono le stesse che il guard della commessa usa per rifiutare: il pulsante e il rifiuto non possono dire cose diverse.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se almeno un'azione è **accesa**.
* `can_edit_righe` — la colonna `modificabile` dello stato corrente.
* `is_emittibile` — la colonna `emittibile` dello stato corrente, a titolo informativo.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`; la chiave c'è sempre, col valore nullo quando lo stato non ha nota.
* `stato_codice` — il codice interno dello stato corrente.

Restituisce `NULL` se la commessa non si legge: il «non trovato» lo dà il backend.

---

### ⚠️ Che cosa oggi non copre

* `can_change_state` conta le sole azioni accese, mentre la regola delle capability chiede di contare anche quelle spente, perché la barra compaia col pulsante grigio e il suo motivo. Le capability dell'ordine, della bolla, del contratto, dell'offerta e del reso contano anche quelle spente: con lo stesso caso, la barra della commessa sparisce dove quella dell'ordine resta.
* Le azioni non portano `reason` e `reason_key`, il primo motivo, che le altre capability di vendita (tranne il lotto) emettono accanto a `reasons`.
* La destinazione di chiusura si riconosce dal codice `CHIUSA` scritto nel corpo: il vocabolario non marca la chiusura con una colonna sua, perché `chiude_commessa` vale anche per l'annullo.

---

### Test

* `db/pgtap/vendite/test-fn-available-actions-commessa-v1.sql` — le azioni stato per stato, il passaggio automatico escluso, `can_edit_righe` e `is_emittibile`.
* `db/pgtap/vendite/test-commessa-al-modello-v1.sql` — la commessa sul modello del documento: la matrice, il permesso sul passaggio, la capability.
* `db/pgtap/script/test-capability-motivi-e-nessuna-azione-v1.sql` — i motivi dell'annullo e la nota degli stati chiusi.

---

### Note di migrazione

* 2026-06-16 — nasce, sul modello della capability dell'ordine, senza azioni applicative.
* 2026-07-24 — `enabled` e `reasons` su chiusura e annullo, dalle check pure del guard.
* 2026-08-04 — l'ingresso nello stato pronto da fatturare diventa un'azione manuale, coi suoi motivi.
* 2026-08-06 — entra la descrizione leggibile della destinazione.
* 2026-08-11 — entra `stato_info_key`.
* 2026-09-27, 2026-09-28 — le azioni non portano più icona e colore: li sceglie il frontend dalla chiave.
* 2026-10-26 — il passaggio con un'azione di processo si nasconde a chi non l'ha; i motivi dello stato emittibile e dell'annullo si legano al vocabolario.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`.

---

{% include-markdown "signature-core.md" %}
