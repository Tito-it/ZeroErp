## 📘 Documentazione Concettuale – Funzione `pratiche.fn_segna_letta_risposta_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.richieste_amministratore](/dbzero/pratiche/tabelle/richieste_amministratore) — l'oggetto e la modifica voluta
>
> Approfondimento funzioni:
>
> * [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore) — la chiude con una risposta
> * [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore) — invia la richiesta
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Il verbo con cui chi ha aperto una richiesta segna come letta la risposta dell'amministratore. Rende quando è stata letta;
ripeterlo non sposta la data.

---

### Codici errore

* `E_PRATICA_NOT_FOUND` — non è una richiesta, o non è di chi chiama.
* `E_RICHIESTA_AMMINISTRATORE_SENZA_RISPOSTA` — l'amministratore non ha ancora risposto, o la richiesta è stata ritirata.

---

### Test

* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
