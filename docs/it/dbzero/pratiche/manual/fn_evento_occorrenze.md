## 📘 Documentazione Concettuale – Funzione `pratiche.fn_evento_occorrenze`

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
> * [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi) — gli eventi di un periodo
> * [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda) — crea un evento, o lo riscrive
> * [pratiche.fn_salta_data_evento_agenda](/dbzero/pratiche/funzioni/fn_salta_data_evento_agenda) — toglie una data da una serie
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

La regola di ricorrenza, in una sede sola: i giorni in cui comincia un evento, dentro un periodo. La leggono la lettura per periodo e i
verbi, così non possono dire giorni diversi.

---

### Le regole

* Si conta sempre **dal primo giorno** della serie, non dal periodo chiesto.
* `SETTIMANA`: le settimane si contano dal lunedì di quella di partenza. Un giorno scelto che viene prima dell'inizio non c'è.
* `MESE` e `ANNO`: lo stesso giorno del mese. ⭐ Un mese che non ce l'ha **si salta**, non si sposta: chi comincia il 31 non cade ad aprile, e chi
  comincia il 29 febbraio cade solo negli anni bisestili. È la regola di iCalendar.
* L'ultimo giorno, `ripeti_fino_al`, è compreso.

> **Esempio.** Ogni due settimane, lunedì e mercoledì, da mercoledì 6 gennaio 2027: 6, 18 e 20 gennaio, 1 e 3 febbraio. Lunedì 4 non
> c'è, perché viene prima dell'inizio.

Non toglie le date saltate: lo fa chi la chiama. Percorre solo il periodo chiesto, quindi una serie senza fine non costa di più col
passare degli anni.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
