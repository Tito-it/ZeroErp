## 📘 Documentazione Concettuale – Funzione `pratiche.fn_agenda_conteggi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci) — le voci contate
> * [pratiche.fn_agenda_contesto](/dbzero/pratiche/funzioni/fn_agenda_contesto) — chi guarda, e le soglie
> * [pratiche.fn_coda_lavoro_operatore](/dbzero/pratiche/funzioni/fn_coda_lavoro_operatore) — i criteri di ciò che si può prendere
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Gli avvisi al login: quante voci dell'agenda ci sono in ogni fascia. Conta le righe di `pratiche.fn_agenda_voci`, quindi il numero
in testa e l'elenco sotto non possono dire due cose diverse, nemmeno quando l'elenco è mostrato a pezzi.

---

### Come si legge

* Ogni fascia ha la sua riga, anche a zero, nell'ordine in cui si mostrano.
* `giorni` porta la soglia in uso per `PRESTO` e `PROSSIMA`: l'etichetta «entro 5 giorni» si scrive con questo numero.
* `RISPOSTA`, `IN_ATTESA` e `SOSPESA` si contano a parte: non sono scadenze.
* `DA_PRENDERE` è l'ultima riga: gli step di nessuno che chi guarda può prendere, coi criteri della coda di lavoro. Non c'è nella
  vista del reparto, né per chi non può leggere le pratiche.

---

### Test

* `pratiche/test-agenda-operatore-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con l'agenda dell'operatore (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
