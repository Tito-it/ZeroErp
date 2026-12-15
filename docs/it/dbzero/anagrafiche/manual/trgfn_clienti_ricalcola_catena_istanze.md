## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_ricalcola_catena_istanze`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena di un PDP
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [anagrafiche.fn_lucchetti_catena_clienti_istanza](/dbzero/anagrafiche/funzioni/fn_lucchetti_catena_clienti_istanza) — le chiavi dei lucchetti dei clienti di un'istanza
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account per l'installazione
> * [anagrafiche.trgfn_clienti_sync_pdp](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_pdp) — la copia del PDP dall'istanza sul cliente
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — la catena trigger del subentro
> * [Il catasto delle istanze](/guide/catasto-delle-istanze) — dal cliente alla catena, al catasto

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_clienti_ricalcola_catena_istanze` è il trigger, dopo la scrittura di un cliente, che
ricalcola la catena delle istanze a cui il cliente appartiene.

---

### Quando scatta e che cosa ricalcola

* **Nascita**, e **modifica** della data di attivazione o dello stato: la catena dell'istanza del cliente
  (`anagrafiche.fn_ricalcola_catena_dell_istanza`), un perimetro solo, i cui lucchetti li prende il ricalcolo. Un
  annullamento è un cambio di stato, e toglie l'istanza dalla catena. Una modifica che non tocca quelle colonne non
  fa scattare niente.
* **Cancellazione**: la catena dell'istanza, che resta senza questo cliente e, senza PDP, la chiave del
  cliente tolto, letta dalla sua riga: l'istanza, da sola, non la dice più.

---

### ⛔ Il cambio di PDP non lo fa scattare

Il PDP del cliente è la copia di quello dell'istanza, e l'istanza di un cliente non cambia: il PDP del cliente
cambia solo quando lo copia il trigger delle istanze (`anagrafiche.trgfn_istanze_utilities_ricalcola_catena`), che
ricalcola già il PDP lasciato e la catena nuova. Per questo il montaggio sulla modifica guarda la data di
attivazione e lo stato, non il PDP: il trigger del cliente ripeterebbe lo stesso lavoro senza scrivere niente.

---

### Sulla cancellazione, tutti i lucchetti prima

Su un'istanza senza PDP la cancellazione ricalcola due perimetri: la catena dell'istanza e la chiave del cliente
tolto. Prima di cominciare prende tutti i lucchetti che userà, in ordine (`anagrafiche.fn_prendi_lucchetti_catena`):
quelli delle chiavi dei clienti rimasti sull'istanza (`anagrafiche.fn_lucchetti_catena_clienti_istanza`) e quello
della chiave del cliente tolto (`anagrafiche.fn_chiave_lucchetto_catena_chiave`). Due cancellazioni coi perimetri in
ordine opposto non si aspettano a vicenda. Su un'istanza **vera** senza PDP prende anche le chiavi dei clienti
rimasti, che il ricalcolo dell'istanza poi non chiede: un lucchetto in più, non un errore.

---

### Non è privilegiata

Gira come chi scrive, e delega: le funzioni del ricalcolo girano coi privilegi del proprietario, e le chiavi dei
clienti rimasti le legge `anagrafiche.fn_lucchetti_catena_clienti_istanza`, che vede anche i clienti di un'altra
azienda. Le funzioni dei lucchetti che chiama direttamente non leggono tabelle, e per questo restano eseguibili
dall'applicazione. La cancellazione di un cliente passa solo dalla porta di manutenzione.

---

### Codici errore

Nessuno suo: quelli delle funzioni del ricalcolo.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (1-2, 5-20) — i tre trigger sui clienti, la catena che segue nascita, stato e date.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` — la cancellazione, sul PDP e sulla chiave.
* `db/pgtap/anagrafiche/test-simula-subentro.sql` — il subentro completo.
* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` (1-3) — un montaggio solo sulla modifica, che scatta su data e stato e non sul PDP; il
  corpo non ricalcola più il PDP lasciato; sulla cancellazione prende tutti i lucchetti prima del primo ricalcolo.

---

### Note di migrazione

* 2026-12-15 — non scatta più sul cambio di PDP, e perde il ramo «il PDP che il cliente lascia»: lo copre il trigger
  delle istanze. Sulla cancellazione da un'istanza senza PDP prende tutti i lucchetti prima di ricalcolare.
* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
