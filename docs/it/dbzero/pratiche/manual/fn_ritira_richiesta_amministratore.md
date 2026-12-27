## 📘 Documentazione Concettuale – Funzione `pratiche.fn_ritira_richiesta_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — lo step, con esito e risposta
>
> Approfondimento funzioni:
>
> * [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore) — invia la richiesta
> * [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore) — la chiude con una risposta
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Il verbo con cui chi ha aperto una richiesta la ritira, perché non serve più. Step e pratica diventano annullati, e la richiesta
non resta fra le scadute. Dopo, la stessa domanda è una richiesta nuova.

Si può finché lo step è da eseguire, anche se un amministratore l'ha già preso in carico; quando la lavorazione è cominciata, no.

---

### Codici errore

* `E_PRATICA_NOT_FOUND` — non è una richiesta, o non è di chi la ritira.
* `E_RICHIESTA_AMMINISTRATORE_NON_APERTA` — già chiusa, ritirata o sospesa.
* `E_RICHIESTA_AMMINISTRATORE_IN_LAVORAZIONE` — un amministratore ha già cominciato.

---

### Test

* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
