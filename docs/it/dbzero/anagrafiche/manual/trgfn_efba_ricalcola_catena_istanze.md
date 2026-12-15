## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_efba_ricalcola_catena_istanze`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento del billing account all'azienda
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [anagrafiche.fn_lucchetti_catena_clienti_istanza](/dbzero/anagrafiche/funzioni/fn_lucchetti_catena_clienti_istanza) — le chiavi dei lucchetti dei clienti di un'istanza
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account per l'installazione
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — il billing account che cambia azienda sposta la catena

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_efba_ricalcola_catena_istanze` è il trigger che, quando il collegamento di un billing
account a un'azienda nasce o cambia azienda, sposta i clienti manuali del billing account dalla catena della
chiave di prima a quella nuova.

---

### L'azienda è parte della chiave

Sulle istanze fittizie la catena si tiene per soggetto, servizio e azienda, e l'azienda è quella del
collegamento del billing account. Cambiarla cambia la chiave dei suoi clienti: la catena che lasciano va
ricalcolata senza di loro, e quella in cui entrano con loro.

* L'**azienda di prima** è quella della riga prima della modifica; per un collegamento che nasce è
  l'azienda predefinita, che il billing account aveva finché non era collegato.
* Se l'azienda non cambia, non fa niente. La riga della predefinita, che non è il collegamento di nessun
  billing account, non fa scattare niente.
* Per ogni cliente del billing account su un'istanza fittizia ricalcola la chiave con l'azienda di prima e
  la catena della sua istanza, che sta ora nella chiave nuova.

Prende prima, e in ordine, tutti i lucchetti dell'istruzione: le due chiavi di ogni cliente (quella che lascia e
quella in cui entra) e le chiavi di tutti i clienti delle sue istanze fittizie
(`anagrafiche.fn_lucchetti_catena_clienti_istanza`), che il ricalcolo dell'istanza riprende anche quando sono di un
altro billing account. Due billing account che si scambiano l'azienda non si aspettano a vicenda.

---

### Coi privilegi del proprietario

Legge i clienti, che sono in RLS: un cliente del billing account invisibile a chi scrive cambia chiave lo
stesso.

---

### Codici errore

Nessuno suo: quelli delle funzioni del ricalcolo.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (25) — il billing account di un cliente manuale passa all'altra azienda: la sua istanza esce dalla catena di prima.
* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` (6) — fra i suoi lucchetti ci sono le chiavi dei clienti
  delle sue istanze.

---

### Note di migrazione

* 2026-12-15 — fra i lucchetti presi prima entrano le chiavi di tutti i clienti delle istanze fittizie del billing
  account, non solo quelle dei suoi clienti.
* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_chiave-unica-cliente.md" %}

---

{% include-markdown "signature-core.md" %}
