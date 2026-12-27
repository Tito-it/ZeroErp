## 📘 Documentazione Concettuale – Funzione `script.fn_scope_pratica_riservata_via`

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
> * [script.fn_scope_pratica_riservata](/dbzero/script/funzioni/fn_scope_pratica_riservata) — la regola di chi legge
> * [pratiche.fn_arma_storico_riservato](/dbzero/pratiche/funzioni/fn_arma_storico_riservato) — le stesse policy sullo storico
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

La regola di `script.fn_scope_pratica_riservata` per una riga che appartiene a una pratica: note, allegati, giornale,
sospensioni, flussi, e le loro copie di storico. La pratica la trova lei, dalla chiave.

`p_modo` dice di che cosa è la chiave: `pratica` o `flusso`. Un altro valore è un errore di chi chiama.

---

### I casi limite

* Una pratica che non esiste non è riservata, quindi passa: è la storia di una pratica normale cancellata.
* Con un utente vuoto resta il solo `SUPER_ADMIN`: è la forma delle policy di modifica.
* Legge oltre la row level security, perché la pratica va trovata anche se chi guarda non la vede; rende solo sì o no.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — `p_modo` diverso da `pratica` e `flusso`.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
