## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla e il suo ciclo
> * [config.transizioni_stati_ddt](/dbzero/config/tabelle/transizioni_stati_ddt) — i passaggi ammessi
> * [config.stati_doc_ddt](/dbzero/config/tabelle/stati_doc_ddt) — gli stati, e quale è la bozza e quale l'emissione
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — il verbo che cambia lo stato
> * [script.trgfn_doc_stato_solo_dal_verbo](/dbzero/script/funzioni/trgfn_doc_stato_solo_dal_verbo) — la porta: lo stato si cambia solo dal verbo
> * [script.trgfn_doc_stato_iniziale](/dbzero/script/funzioni/trgfn_doc_stato_iniziale) — lo stato in cui una bolla nasce
> * [vendite.trgfn_doc_guard_annullo_con_legami](/dbzero/vendite/funzioni/trgfn_doc_guard_annullo_con_legami) — l'annullo di una bolla con legami
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — che cosa ferma l'emissione
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — il gemello dell'ordine

---

### 🎯 Scopo Principale

Giudica ogni cambio di stato di una bolla: il passaggio dev'essere fra quelli ammessi, e una bolla senza righe non si emette.

---

### Le due regole

1. **Il passaggio è ammesso** (`E_STATO_DDT_TRANSIZIONE_NON_VALIDA`). Dev'esserci, acceso, in `config.transizioni_stati_ddt`. Il grafo non è scritto nel codice:
   si cambia la configurazione.
2. **Dalla bozza all'emissione serve almeno una riga attiva** (`E_DDT_EMISSIONE_SENZA_RIGHE`). Zero righe è niente da trasportare. La bolla di solo trasporto è
   un'altra cosa: ha righe, senza prezzo.

Riscrivere lo stesso stato non è un passaggio, e la funzione tace.

---

### Che cosa non giudica

* **Chi può cambiare lo stato.** Una scrittura diretta è fermata dalla porta; il permesso lo controlla il verbo, prima.
* **Lo stato alla nascita.** Lo mette, o lo rifiuta, il trigger dello stato iniziale: una bolla nasce sempre in bozza.
* **Gli altri motivi che fermano l'emissione**: righe, indirizzi, prezzi e cliente hanno ciascuno il suo guard, e leggono tutti la stessa check.
* **L'annullo con legami**: la conferma la chiede il guard comune a bolla, ordine, preventivo e contratto.

---

### ⚠️ Che cosa oggi non copre

* **La frase della bolla senza righe mostra un id.** In bozza il numero non c'è ancora, e chi legge trova l'id interno della bolla, che non riconosce. (DD-6)

---

### Codici errore

* `E_STATO_DDT_TRANSIZIONE_NON_VALIDA` — il passaggio non c'è, o è spento; la frase nomina i due stati.
* `E_DDT_EMISSIONE_SENZA_RIGHE` — la bolla non ha righe attive.

---

### Test

* `db/pgtap/vendite/test-fn-genera-ddt-da-ordine-v1.sql` — l'emissione ammessa, il salto da emessa a consegnata rifiutato.
* `db/pgtap/script/test-fn-check-ddt-emittibile-v1.sql` — la bolla senza righe.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — bozza ed emissione lette dal vocabolario.

---

### Note di migrazione

* 2026-10-11 — l'annullo con legami passa al guard comune.
* 2026-10-25 — la regola «chi muove merce passa dal verbo» si ritira: vale per ogni bolla, e la tiene la porta comune (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
