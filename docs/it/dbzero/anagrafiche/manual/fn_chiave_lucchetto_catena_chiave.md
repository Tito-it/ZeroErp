## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_chiave_lucchetto_catena_chiave`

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
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [anagrafiche.fn_chiave_lucchetto_catena_pdp](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_pdp) — la chiave del lucchetto di un PDP
> * [anagrafiche.fn_lucchetti_catena_clienti_istanza](/dbzero/anagrafiche/funzioni/fn_lucchetti_catena_clienti_istanza) — le chiavi dei lucchetti dei clienti di un'istanza
> * [anagrafiche.trgfn_clienti_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_clienti_ricalcola_catena_istanze) — il trigger dei clienti
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — la catena nuova del cliente manuale

---

### 🎯 Scopo Principale

`anagrafiche.fn_chiave_lucchetto_catena_chiave` calcola il numero del lucchetto di transazione che serializza
i ricalcoli della catena delle istanze fittizie di una chiave del cliente manuale: soggetto, servizio e
azienda.

Resta **eseguibile dall'applicazione**: la chiama anche il trigger dei clienti
(`anagrafiche.trgfn_clienti_ricalcola_catena_istanze`), che gira come chi scrive. Non legge tabelle, e le regole di
visibilità non ne cambiano la risposta.

---

### ⭐ Una sede sola per il numero

Il ricalcolo della chiave prende il lucchetto con questo numero, e chi prende più lucchetti in un'istruzione lo
calcola qui per passarlo ad `anagrafiche.fn_prendi_lucchetti_catena`: il trigger del collegamento all'azienda, il
trigger dei clienti sulla cancellazione (per la chiave del cliente tolto) e
`anagrafiche.fn_lucchetti_catena_clienti_istanza` (per le chiavi dei clienti di un'istanza). Se i due lo
calcolassero ciascuno a modo suo, il trigger prenderebbe in anticipo un lucchetto diverso da quello che il
ricalcolo chiede dopo, e l'ordine non servirebbe più a niente.

Il numero si ricava dalle tre parti della chiave con un prefisso diverso da quello del PDP: una chiave del
cliente manuale e un PDP con gli stessi numeri non si contendono lo stesso lucchetto. Due chiavi diverse
possono, di rado, dare lo stesso numero: le loro catene si aspettano a vicenda senza bisogno, e nient'altro.

---

### Una parte che manca, nessun lucchetto

Se manca una delle tre parti, la risposta è vuota: una chiave incompleta non ha catena, e
`anagrafiche.fn_prendi_lucchetti_catena` salta i valori vuoti. Il calcolo non legge nessuna tabella, e la
stessa chiave dà sempre lo stesso numero.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (35) — il lucchetto di una chiave preso una volta sola, anche passato due volte, e i valori vuoti saltati.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — l'applicazione la esegue (13).

---

### Note di migrazione

* 2026-12-15 — la chiama anche il trigger dei clienti, che gira come chi scrive, e la funzione delle chiavi dei
  clienti di un'istanza.
* 2026-12-01 — nasce con i lucchetti della catena, per dare una sede sola alla loro chiave.

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_chiave-unica-cliente.md" %}

---

{% include-markdown "signature-core.md" %}
