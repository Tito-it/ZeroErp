## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_chiave_lucchetto_catena_pdp`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena di un PDP
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze

---

### 🎯 Scopo Principale

`anagrafiche.fn_chiave_lucchetto_catena_pdp` calcola il numero del lucchetto di transazione che serializza i
ricalcoli della catena delle istanze di un punto di prelievo.

Resta **eseguibile dall'applicazione**, anche se oggi la chiamano solo funzioni che girano come il proprietario: non legge tabelle, e le regole di visibilità non ne cambiano la risposta.

---

### ⭐ Una sede sola per il numero

Il ricalcolo della catena del PDP prende il lucchetto con questo numero, e il trigger delle istanze, che
quando un'istanza passa da un PDP a un altro prende i lucchetti dei due PDP prima di cominciare, lo calcola
qui. Con due calcoli diversi il lucchetto preso in anticipo non sarebbe quello che il ricalcolo chiede dopo.

Il numero si ricava dall'id del PDP con un prefisso diverso da quello della chiave del cliente manuale: i
due perimetri non si contendono lo stesso lucchetto. Senza PDP la risposta è vuota, e non c'è lucchetto da
prendere. Il calcolo non legge nessuna tabella.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (32-34) — l'istanza che passa da un PDP a un altro tiene i lucchetti dei due PDP, e il ricalcolo
  di un PDP prende il lucchetto con il numero di questa funzione.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — l'applicazione la esegue (13).

---

### Note di migrazione

* 2026-12-01 — nasce con i lucchetti della catena, per dare una sede sola alla loro chiave.

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
