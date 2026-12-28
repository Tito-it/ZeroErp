## 📘 Documentazione Concettuale – Funzione `pratiche.fn_salva_evento_agenda`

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
> * [pratiche.fn_elimina_evento_agenda](/dbzero/pratiche/funzioni/fn_elimina_evento_agenda) — elimina l'evento, con tutta la serie
> * [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi) — gli eventi di un periodo
> * [pratiche.fn_evento_occorrenze](/dbzero/pratiche/funzioni/fn_evento_occorrenze) — in quali giorni cade una serie
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Il verbo che crea un evento o, con `p_evento_uid`, riscrive il proprio. Rende l'uid.

⚠️ **In modifica si passa l'evento intero**: un parametro omesso svuota il campo.

---

### Le regole

* **Modificare cambia tutta la serie.** Una data già saltata resta saltata se la regola nuova ci cade ancora. Per spostare una data sola,
  la si salta e si crea un evento singolo.
* **Chi si ripete dura meno dell'intervallo con cui si ripete.** Il rifiuto accende `fine`, o `giorno_al` se dura giornate intere.
* **L'azienda** è quella in cui l'evento è nato, altrimenti quella di lavoro di chi agisce.
* **Il reparto** è quello con cui era già condiviso, altrimenti quello di chi agisce oggi.
* **Il collegamento si controlla solo quando cambia.** Chi nel frattempo ha perso l'accesso alla pratica corregge ancora il suo evento, e
  il collegamento resta.
* Non serve l'area `pratiche`, salvo per collegare una pratica; per collegare un cliente serve la lettura dei clienti.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — titolo, date o ripetizione non validi, col campo; oppure il collegato è di un'altra azienda.
* `E_EVENTO_AGENDA_NOT_FOUND` — l'evento non c'è, o è di un altro.
* `E_EVENTO_AGENDA_SENZA_REPARTO` — condivide chi non ha un reparto.
* `E_EMITTENTE_NON_RISOLTO` — condivide o collega chi non ha scelto un'azienda.
* `E_BILLING_ACCOUNT_NOT_FOUND`, `E_PRATICA_NOT_FOUND` — il collegato non c'è, o chi agisce non lo vede.
* `E_PERMESSO_NEGATO` — non è una sessione di operatore, o manca la lettura di ciò che si collega.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).
* 2026-12-28 — `20261228-11`: il limite di durata di chi si ripete.

---

{% include-markdown "signature-core.md" %}
