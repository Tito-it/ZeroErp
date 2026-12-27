## 📘 Documentazione Concettuale – Vista `pratiche.vw_stati_flusso_aperti`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_flussi_pratiche](/dbzero/config/tabelle/stati_flussi_pratiche) — gli stati dello step
> * [config.transizioni_stati_flussi_pratiche](/dbzero/config/tabelle/transizioni_stati_flussi_pratiche) — la matrice da cui si deriva la regola
>
> Approfondimento viste e funzioni:
>
> * [pratiche.vw_stati_pratica_vivi](/dbzero/pratiche/views/vw_stati_pratica_vivi) — la gemella, per la pratica
> * [pratiche.fn_pratica_flussi_aperti](/dbzero/pratiche/funzioni/fn_pratica_flussi_aperti) — il lavoro pendente di una pratica
> * [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci) — l'agenda
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — gli stati e l'agenda dell'operatore

---

### 🎯 Scopo Principale

Gli stati in cui uno step è ancora **aperto**: quelli da cui si può ancora uscire. Uno stato che qui non c'è è terminale: lo step
è concluso.

⭐ **Una regola sola.** Nessuno stato è scritto per nome. Chi cambia la matrice delle transizioni cambia insieme l'agenda e la
chiusura della pratica.

⚠️ **Aperto non vuol dire lavorabile adesso.** Uno step sospeso o in errore è aperto: blocca la chiusura della pratica e resta in
agenda. La coda di lavoro è più stretta, e propone solo gli step da eseguire o in corso.

Si usa come insieme (lo stato dello step è fra questi), non con una ricerca per ogni riga.

---

### Test

* `pratiche/test-agenda-operatore-v1`
* `pratiche/test-chiusura-nessun-lavoro-pendente`

---

### Note di migrazione

* 2026-12-27 — nasce togliendo la regola da `pratiche.fn_pratica_flussi_aperti` (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
