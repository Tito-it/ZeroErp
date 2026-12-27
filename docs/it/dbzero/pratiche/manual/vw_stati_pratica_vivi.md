## 📘 Documentazione Concettuale – Vista `pratiche.vw_stati_pratica_vivi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_pratiche](/dbzero/config/tabelle/stati_pratiche) — gli stati della pratica
> * [config.transizioni_stati_pratiche](/dbzero/config/tabelle/transizioni_stati_pratiche) — la matrice da cui si deriva la regola
>
> Approfondimento viste e funzioni:
>
> * [pratiche.vw_stati_flusso_aperti](/dbzero/pratiche/views/vw_stati_flusso_aperti) — la gemella, per lo step
> * [pratiche.trgfn_flussi_guard_pratica_terminale](/dbzero/pratiche/funzioni/trgfn_flussi_guard_pratica_terminale) — ferma i flussi di una pratica conclusa
> * [pratiche.fn_coda_lavoro_operatore](/dbzero/pratiche/funzioni/fn_coda_lavoro_operatore) — la coda di lavoro
> * [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci) — l'agenda
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Gli stati in cui una pratica è ancora **viva**: quelli da cui si può ancora uscire. Uno stato che qui non c'è è terminale: la
pratica è conclusa e i suoi flussi sono fermi.

⭐ **Una regola sola.** Nessuno stato è scritto per nome: la vista guarda se esiste una transizione in uscita attiva. Chi cambia
la matrice delle transizioni cambia insieme la coda, l'agenda, le richieste all'amministratore e il guard.

Si usa come insieme (lo stato della pratica è fra questi), non con una ricerca per ogni riga.

---

### Test

* `pratiche/test-agenda-operatore-v1`
* `pratiche/test-coda-esclude-pratiche-terminali`
* `pratiche/test-guard-pratica-terminale-flussi`

---

### Note di migrazione

* 2026-12-27 — nasce per riunire quattro copie della stessa regola (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
