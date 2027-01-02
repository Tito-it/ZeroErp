## 📘 Documentazione Concettuale – Funzione `vendite.fn_approva_commessa_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che si approvano
>
> Approfondimento funzioni:
>
> * [vendite.fn_rendi_commessa_emittibile](/dbzero/vendite/funzioni/fn_rendi_commessa_emittibile) — la madre dell'invio in commessa, che la chiama
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — emette solo le righe approvate
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — chiede almeno una riga approvata per rendere pronta la commessa

---

### 🎯 Scopo Principale

Approva le righe in bozza di una commessa. L'approvazione è il prerequisito di riga per l'emissione: senza, la riga non entra nel giro e
la commessa non può diventare pronta.

Restituisce quante righe ha approvato davvero.

---

### Quali righe

* Solo quelle in bozza e non ancora emesse. Una riga rifiutata o annullata non torna in gioco da qui.
* Senza un elenco, tutte quelle della commessa; con un elenco, solo quelle indicate. Un elenco vuoto non ne approva nessuna.
* Una seconda chiamata non trova più niente da approvare, e risponde zero.

---

### Chi approva, e perché

La chiama la madre dell'invio in commessa, che subito dopo porta la testata allo stato emittibile, e l'approvazione manuale delle righe.
Nell'invio il documento accettato **è** l'autorizzazione: le righe che ne nascono si approvano senza un altro intervento.

Chi ha approvato non lo dice il chiamante: lo scrive il trigger di audit, con l'operatore della sessione.

---

### Codici errore

* `E_COMMESSA_NON_TROVATA` — la commessa non esiste o chi chiama non la vede.

---

### Test

* `db/pgtap/vendite/test-commesse-transizioni-stati-v1.sql` — la riga approvata, la seconda chiamata che risponde zero, la commessa che
  dopo può diventare pronta.

---

### Note di migrazione

* 2026-12-01 — l'utente non si passa più come parametro (brief-db-storico-scrivibile-dall-app).

---

{% include-markdown "signature-core.md" %}
