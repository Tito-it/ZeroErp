## 📘 Documentazione Concettuale – Funzione `pratiche.fn_chiudi_richiesta_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — lo step, con esito e risposta
> * [pratiche.richieste_amministratore](/dbzero/pratiche/tabelle/richieste_amministratore) — l'oggetto e la modifica voluta
> * [config.esiti_flussi_pratiche](/dbzero/config/tabelle/esiti_flussi_pratiche) — i tre esiti
>
> Approfondimento funzioni:
>
> * [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore) — invia la richiesta
> * [pratiche.fn_ritira_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_ritira_richiesta_amministratore) — la ritira
> * [pratiche.fn_segna_letta_risposta_amministratore](/dbzero/pratiche/funzioni/fn_segna_letta_risposta_amministratore) — segna letta la risposta
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Il verbo con cui un `SUPER_ADMIN` risponde a una richiesta. Esito e risposta si scrivono sullo step, che si completa, e la
pratica si chiude da sé.

---

### I tre esiti

| Esito | Significato |
| --- | --- |
| `ESEGUITA` | l'amministratore ha fatto la modifica |
| `SBLOCCATA` | ha tolto ciò che la fermava: chi ha chiesto può riprovare |
| `RIFIUTATA` | la modifica non si fa |

La risposta è obbligatoria, e la legge chi ha chiesto. ⛔ Non deve nominare altre aziende: il database non lo può verificare.

---

### Le regole

* Chiude **qualunque** `SUPER_ADMIN`, anche se la richiesta è in carico a un altro, che nel frattempo può non essere più
  amministratore. Se non è di nessuno, l'assegnatario diventa chi chiude.
* Si chiude dentro l'azienda della richiesta: con un'altra azienda scelta la pratica risulta non trovata.
* Salvare la modifica non chiude la richiesta.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi chiude non è `SUPER_ADMIN`.
* `E_PARAMETRO_INVALIDO` — esito diverso dai tre.
* `E_VALORE_MANCANTE` — risposta vuota.
* `E_PRATICA_NOT_FOUND` — non è una richiesta, o è fuori dall'azienda scelta.
* `E_RICHIESTA_AMMINISTRATORE_NON_APERTA` — già chiusa, ritirata o sospesa.

---

### Test

* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
