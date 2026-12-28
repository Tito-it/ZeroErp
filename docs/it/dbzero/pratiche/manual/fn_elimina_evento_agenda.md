## 📘 Documentazione Concettuale – Funzione `pratiche.fn_elimina_evento_agenda`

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
> * [pratiche.fn_salta_data_evento_agenda](/dbzero/pratiche/funzioni/fn_salta_data_evento_agenda) — toglie una data da una serie
> * [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda) — crea un evento, o lo riscrive
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Il verbo che elimina un evento. Se si ripete, se ne va tutta la serie; per una data sola c'è `fn_salta_data_evento_agenda`.

---

### Codici errore

* `E_EVENTO_AGENDA_NOT_FOUND` — l'evento non c'è, o è di un altro.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
