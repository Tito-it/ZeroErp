## 📘 Documentazione Concettuale – Funzione `pratiche.fn_invia_richiesta_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.richieste_amministratore](/dbzero/pratiche/tabelle/richieste_amministratore) — l'oggetto e la modifica voluta
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
>
> Approfondimento funzioni:
>
> * [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore) — la chiude con una risposta
> * [pratiche.fn_ritira_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_ritira_richiesta_amministratore) — la ritira
> * [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro) — da dove nasce il rifiuto generico
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Il verbo con cui un operatore, fermato da un rifiuto che rimanda a un amministratore, manda la sua richiesta. Crea in una sola
transazione la pratica, il suo step da eseguire e la richiesta, e rende la pratica.

---

### Le regole

* La richiesta è dell'azienda di lavoro di chi chiede.
* Senza una scadenza indicata, scade oggi: dal giorno dopo è fra le scadute.
* ⭐ **La stessa richiesta non si duplica.** Se la stessa persona ne ha già una aperta sullo stesso oggetto, per lo stesso
  rifiuto e lo stesso campo, la funzione rende quella, con `gia_aperta` vero, e non la cambia. Vale anche per due invii insieme.
* Non serve un permesso sulle pratiche: chi è fermato chiede comunque.
* L'oggetto non si verifica: la richiesta non dipende dalla sua esistenza.

---

### Codici errore

* `E_PERMESSO_NEGATO` — nessun utente, o una sessione che non è di operatore.
* `E_EMITTENTE_NON_RISOLTO` — chi chiede non ha un'azienda di lavoro (il `SUPER_ADMIN` che non l'ha scelta).
* `E_PARAMETRO_INVALIDO` — oggetto, rifiuto o modifica voluta non validi, o scadenza già passata; il campo dice quale.
* `E_CONFIG_MANCANTE` — manca il tipo di pratica o il suo step.

---

### Test

* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
