## 📘 Documentazione Concettuale – Funzione `pratiche.fn_richieste_amministratore_di_tutte_le_aziende`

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
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — chi la può chiamare
>
> Guide:
>
> * [Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — una modifica che tocca un'altra azienda
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Le righe di `pratiche.vw_richieste_amministratore` di ogni azienda, per il `SUPER_ADMIN`, anche quando ha scelto un'azienda di
lavoro. Prima le aperte, dalla scadenza più vicina, poi le sospese; a richiesta seguono le chiuse e le ritirate, dalla più
recente.

⭐ **Una richiesta sospesa aspetta ancora una risposta**, quindi resta nell'elenco anche se nella vista `aperta` è falso: per
chiuderla si riattiva prima la pratica.

---

### ⭐ Un'eccezione alla regola dell'azienda scelta

Con un'azienda scelta si lavora solo su quella. Questa lettura fa eccezione, perché una richiesta di un'altra azienda
resterebbe invisibile proprio a chi deve rispondere. L'eccezione è della sola lettura: per prendere in carico e per chiudere
si passa all'azienda della richiesta.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi chiama non è `SUPER_ADMIN`.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`
* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
