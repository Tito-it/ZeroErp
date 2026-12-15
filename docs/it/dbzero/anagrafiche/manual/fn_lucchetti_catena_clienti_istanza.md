## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_lucchetti_catena_clienti_istanza`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti dell'istanza, di cui legge le chiavi
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account per l'installazione
> * [anagrafiche.trgfn_clienti_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_clienti_ricalcola_catena_istanze) — il trigger dei clienti
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — l'istanza e la sua catena

---

### 🎯 Scopo Principale

`anagrafiche.fn_lucchetti_catena_clienti_istanza` risponde con i numeri dei lucchetti di transazione delle catene
delle chiavi dei clienti di un'istanza (soggetto, servizio e azienda dell'installazione), una volta ciascuno.

---

### ⭐ Una lettura sola per chi prende i lucchetti prima

Chi in un'istruzione ricalcola più di un perimetro della catena prende tutti i lucchetti prima di cominciare, in
ordine (`anagrafiche.fn_prendi_lucchetti_catena`). Fra questi ci sono spesso le chiavi dei clienti di un'istanza, e
le leggono in quattro: il trigger dei clienti, sulla cancellazione da un'istanza senza PDP; il trigger delle
istanze, quando l'istanza era o è fittizia; il trigger del collegamento all'azienda, per le istanze fittizie del
billing account; `anagrafiche.fn_ricalcola_catena_dell_istanza`, prima del ciclo sull'istanza fittizia. Una lettura
sola fa sì che tutti chiedano gli stessi lucchetti che il ricalcolo prenderà dopo.

Il numero di ogni chiave lo calcola `anagrafiche.fn_chiave_lucchetto_catena_chiave`. Una chiave incompleta (un
cliente il cui billing account non ha azienda) dà un valore vuoto, che `anagrafiche.fn_prendi_lucchetti_catena`
salta.

---

### Vede tutti i clienti, risponde solo i numeri

Gira coi privilegi del proprietario: i clienti sono in RLS, e un cliente di un'altra azienda sulla stessa istanza è
un perimetro anche se chi scrive non lo vede. Il trigger dei clienti gira come chi scrive, e senza questa funzione
non vedrebbe quel cliente. Risponde il minimo, i numeri dei lucchetti, che non dicono di chi sono.

È **eseguibile dall'applicazione**, che la chiama dal trigger dei clienti, e non da chiunque altro.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` — il trigger dei clienti sulla cancellazione e il
  ricalcolo dell'istanza fittizia prendono tutti i lucchetti prima di ricalcolare (3, 4); il trigger delle istanze
  legge le chiavi da questa funzione prima di scrivere (5); il trigger del collegamento la usa per le sue istanze
  (6); gira coi privilegi del proprietario col percorso di ricerca fissato (7); l'applicazione la esegue, gli altri
  no (8).

---

### Note di migrazione

* 2026-12-15 — nasce come sede unica della lettura delle chiavi dei clienti di un'istanza, che il trigger delle
  istanze faceva nel suo corpo; la usano anche il trigger dei clienti, quello del collegamento e il ricalcolo
  dell'istanza.

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
