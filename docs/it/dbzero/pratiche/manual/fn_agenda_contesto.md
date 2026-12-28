## 📘 Documentazione Concettuale – Funzione `pratiche.fn_agenda_contesto`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — le due soglie
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — l'azione della vista del reparto
>
> Approfondimento funzioni:
>
> * [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci) — le voci
> * [pratiche.fn_agenda_conteggi](/dbzero/pratiche/funzioni/fn_agenda_conteggi) — i conteggi
> * [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi) — gli eventi di un periodo
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il rifiuto senza il permesso
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — che giorno è oggi
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Raccoglie, una volta per lettura, ciò che l'agenda deve sapere di chi guarda: chi è, se può leggere le pratiche, che giorno è e
quali soglie valgono. La leggono le voci, i conteggi e gli eventi, quindi non possono partire da premesse diverse.

---

### Le due viste

| Vista | Chi la può chiedere |
| --- | --- |
| `PERSONALE` | ogni operatore |
| `REPARTO` | chi ha l'azione di processo `vedi_agenda_reparto` |

Senza l'azione, o senza un utente in sessione, il rifiuto è `E_PERMESSO_NEGATO`. Una vista diversa è `E_PARAMETRO_INVALIDO`.

---

### Le soglie

`AGENDA_SCADENZA_PRESTO_GG` (5) e `AGENDA_SCADENZA_PROSSIMA_GG` (10) sono parametri, e ogni azienda può avere i suoi.

* ⭐ **Una coppia per lettura**, quella dell'azienda di chi agisce. Chi guarda tutte le aziende insieme usa i valori di base: con
  una soglia per riga, il conteggio «entro 5 giorni» non avrebbe un significato solo.
* Una seconda soglia più bassa della prima vale quanto la prima, e la sua fascia resta vuota.

---

### Test

* `pratiche/test-agenda-operatore-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con l'agenda dell'operatore (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
