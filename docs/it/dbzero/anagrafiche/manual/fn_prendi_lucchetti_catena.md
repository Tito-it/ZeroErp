## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_prendi_lucchetti_catena`

> **Ultimo aggiornamento**: 15 dicembre 2026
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
> * [anagrafiche.fn_lucchetti_catena_clienti_istanza](/dbzero/anagrafiche/funzioni/fn_lucchetti_catena_clienti_istanza) — le chiavi dei lucchetti dei clienti di un'istanza
> * [anagrafiche.trgfn_clienti_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_clienti_ricalcola_catena_istanze) — il trigger dei clienti
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda

---

### 🎯 Scopo Principale

`anagrafiche.fn_prendi_lucchetti_catena` prende in un colpo i lucchetti di transazione della catena delle
istanze che un'istruzione userà, in ordine crescente, una volta ciascuno, saltando i valori vuoti.

Resta **eseguibile dall'applicazione**: la chiama anche il trigger dei clienti
(`anagrafiche.trgfn_clienti_ricalcola_catena_istanze`), che gira come chi scrive. Non legge tabelle, e le regole di
visibilità non cambiano che cosa fa.

---

### ⭐ Perché tutti insieme e in ordine

Un'istruzione che ricalcola più di un perimetro (l'istanza che lascia un PDP per un altro, il billing account
i cui clienti manuali passano da un'azienda all'altra, il cliente tolto da un'istanza senza PDP, l'istanza fittizia
coi clienti di più chiavi) prenderebbe i lucchetti nell'ordine in cui li
incontra. Due istruzioni che si scambiano gli stessi due perimetri li incontrerebbero in ordine opposto, e
ciascuna aspetterebbe l'altra. Presi tutti prima di cominciare, e sempre in ordine crescente, nessuna delle
due tiene un lucchetto che l'altra aspetta mentre aspetta il suo.

I ricalcoli che vengono dopo riprendono gli stessi lucchetti uno per uno, e passano: un lucchetto di
transazione già tenuto non fa aspettare chi lo tiene.

---

### Chi la chiama

Chi in un'istruzione tocca più perimetri:

* il trigger delle istanze (`anagrafiche.trgfn_istanze_utilities_ricalcola_catena`);
* il trigger del collegamento del billing account all'azienda (`anagrafiche.trgfn_efba_ricalcola_catena_istanze`);
* il trigger dei clienti (`anagrafiche.trgfn_clienti_ricalcola_catena_istanze`), sulla cancellazione da
  un'istanza senza PDP;
* `anagrafiche.fn_ricalcola_catena_dell_istanza`, su un'istanza fittizia.

I numeri li calcolano `anagrafiche.fn_chiave_lucchetto_catena_pdp` e `anagrafiche.fn_chiave_lucchetto_catena_chiave`;
quelli delle chiavi dei clienti di un'istanza li raccoglie `anagrafiche.fn_lucchetti_catena_clienti_istanza`.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (35) — i valori vuoti e i doppioni saltati, il lucchetto preso.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — l'applicazione la esegue (13).
* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` (3, 4, 6) — il trigger dei clienti sulla cancellazione e
  il ricalcolo dell'istanza fittizia la chiamano prima del primo ricalcolo; il trigger del collegamento le passa
  anche le chiavi dei clienti delle sue istanze.

L'ordine fra due sessioni un pgTAP non lo vede, perché gira in una transazione sola: il test presidia che
trigger e ricalcoli usino lo stesso numero, senza il quale l'ordine non serve.

---

### Note di migrazione

* 2026-12-15 — la chiamano anche il trigger dei clienti sulla cancellazione e il ricalcolo dell'istanza fittizia.
* 2026-12-01 — nasce con i lucchetti della catena, per dare una sede sola alla loro chiave.

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
