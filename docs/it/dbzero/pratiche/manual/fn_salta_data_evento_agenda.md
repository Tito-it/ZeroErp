## 📘 Documentazione Concettuale – Funzione `pratiche.fn_salta_data_evento_agenda`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.eventi_agenda](/dbzero/pratiche/tabelle/eventi_agenda) — gli eventi
>
> Approfondimento funzioni:
>
> * [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda) — crea un evento, o lo riscrive
> * [pratiche.fn_elimina_evento_agenda](/dbzero/pratiche/funzioni/fn_elimina_evento_agenda) — elimina l'evento, con tutta la serie
> * [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi) — gli eventi di un periodo
> * [pratiche.fn_evento_occorrenze](/dbzero/pratiche/funzioni/fn_evento_occorrenze) — in quali giorni cade una serie
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Il verbo che toglie una data da un evento che si ripete, dal giorno in cui l'occorrenza comincia. Le altre date restano.

Rende **vero** se la serie ha ancora date. Rende **falso** se quella era l'ultima: allora l'evento è eliminato, perché una serie senza
date non la vedrebbe nessuno, nemmeno per toglierla. Ripeterlo sulla stessa data non cambia niente.

---

### Codici errore

* `E_EVENTO_AGENDA_NOT_FOUND` — l'evento non c'è, o è di un altro.
* `E_PARAMETRO_INVALIDO` — l'evento non si ripete, o non in quella data.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
