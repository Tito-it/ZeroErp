## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_prendi_lucchetti_catena`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_chiave_lucchetto_catena_pdp](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_pdp) — la chiave del lucchetto di un PDP
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda

---

### 🎯 Scopo Principale

`anagrafiche.fn_prendi_lucchetti_catena` prende in un colpo i lucchetti di transazione della catena delle
istanze che un'istruzione userà, in ordine crescente, una volta ciascuno, saltando i valori vuoti.

Resta **eseguibile dall'applicazione**, anche se oggi la chiamano solo funzioni che girano come il proprietario: non legge tabelle, e le regole di visibilità non ne cambiano la risposta.

---

### ⭐ Perché tutti insieme e in ordine

Un'istruzione che ricalcola più di un perimetro (l'istanza che lascia un PDP per un altro, il billing account
i cui clienti manuali passano da un'azienda all'altra) prenderebbe i lucchetti nell'ordine in cui li
incontra. Due istruzioni che si scambiano gli stessi due perimetri li incontrerebbero in ordine opposto, e
ciascuna aspetterebbe l'altra. Presi tutti prima di cominciare, e sempre in ordine crescente, nessuna delle
due tiene un lucchetto che l'altra aspetta mentre aspetta il suo.

I ricalcoli che vengono dopo riprendono gli stessi lucchetti uno per uno, e passano: un lucchetto di
transazione già tenuto non fa aspettare chi lo tiene.

---

### Chi la chiama

I due trigger che in un'istruzione toccano più perimetri: quello delle istanze
(`anagrafiche.trgfn_istanze_utilities_ricalcola_catena`) e quello del collegamento del billing account
all'azienda (`anagrafiche.trgfn_efba_ricalcola_catena_istanze`). I numeri li calcolano
`anagrafiche.fn_chiave_lucchetto_catena_pdp` e `anagrafiche.fn_chiave_lucchetto_catena_chiave`.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (35) — i valori vuoti e i doppioni saltati, il lucchetto preso.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — l'applicazione la esegue (13).

L'ordine fra due sessioni un pgTAP non lo vede, perché gira in una transazione sola: il test presidia che
trigger e ricalcoli usino lo stesso numero, senza il quale l'ordine non serve.

---

### Note di migrazione

* 2026-12-01 — nasce con i lucchetti della catena, per dare una sede sola alla loro chiave.

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
