## 📘 Documentazione Concettuale – Tabella `pratiche.richieste_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — lo step, con esito e risposta
> * [config.tipi_entita](/dbzero/config/tabelle/tipi_entita) — il vocabolario degli oggetti
>
> Approfondimento funzioni:
>
> * [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore) — invia la richiesta
> * [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore) — la chiude con una risposta
> * [pratiche.fn_ritira_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_ritira_richiesta_amministratore) — la ritira
> * [pratiche.fn_segna_letta_risposta_amministratore](/dbzero/pratiche/funzioni/fn_segna_letta_risposta_amministratore) — segna letta la risposta
> * [pratiche.fn_richieste_amministratore_di_tutte_le_aziende](/dbzero/pratiche/funzioni/fn_richieste_amministratore_di_tutte_le_aziende) — le richieste di ogni azienda
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche
> * [Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Una riga per ogni richiesta che un operatore, fermato da un rifiuto, manda a un amministratore. Dice **su che cosa** chiede,
**quale rifiuto** lo ha fermato e **che cosa voleva scrivere**.

Il resto non sta qui: chi ha chiesto, l'azienda, la scadenza e lo stato sono della pratica; l'esito e la risposta sono del suo
unico step.

---

### L'oggetto

`target_tipo` è un codice di `config.tipi_entita`, lo stesso vocabolario del bersaglio di un errore: il pulsante che manda la
richiesta lo copia da lì. `target_chiave` è la chiave dell'oggetto, come testo.

⭐ **Nessuna chiave esterna verso l'oggetto**: una richiesta aperta non impedisce di cancellarlo, e la richiesta di un oggetto
cancellato resta leggibile.

---

### Che cosa non si scrive

⛔ Il motivo completo del rifiuto, che può nominare un'altra azienda, non sta in nessuna colonna. L'amministratore apre
l'oggetto, riprova la modifica e lo legge lì.

---

### Chi la legge e chi la scrive

* La legge chi ha chiesto e il `SUPER_ADMIN`; un collega della stessa azienda no.
* La scrivono solo i verbi. L'applicazione ha la sola lettura.
* `risposta_letta_il` la scrive chi ha chiesto, una volta.

La tabella non ha una copia nello storico: la storia della richiesta è quella della pratica e del suo step.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`
* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
