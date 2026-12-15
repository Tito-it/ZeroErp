## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_ricalcola_catena_istanze_chiave`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento del billing account all'azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_clienti_stessa_chiave](/dbzero/anagrafiche/funzioni/fn_clienti_stessa_chiave) — chi occupa una chiave del cliente manuale
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [anagrafiche.fn_chiave_lucchetto_catena_chiave](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_chiave) — la chiave del lucchetto di una chiave del cliente manuale
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account per l'installazione
> * [anagrafiche.trgfn_clienti_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_clienti_ricalcola_catena_istanze) — il trigger dei clienti
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — la catena nuova del cliente manuale
> * [Generazione del cliente](/guide/generazione-cliente) — la catena dei subentri

---

### 🎯 Scopo Principale

`anagrafiche.fn_ricalcola_catena_istanze_chiave` ricalcola, intera, la catena delle istanze fittizie di una
chiave del cliente manuale: soggetto, servizio e azienda dell'installazione.

---

### Gli anelli sono i clienti che occupano la chiave

Gli anelli li dice `anagrafiche.fn_clienti_stessa_chiave`, la stessa lettura che rifiuta il doppione
(`E_CLIENTE_STESSA_CHIAVE`): un cliente in uno stato di fornitura, con un periodo, su un'istanza fittizia.
Ogni istanza parte dalla prima attivazione dei suoi clienti; in fila per quella data e per id, ognuna ha per
precedente quella prima.

Il perimetro sono le istanze fittizie di **tutti** i clienti della chiave, in qualunque stato: un'istanza il
cui cliente è pre-contrattuale o annullato non è anello, e resta senza precedente.

---

### Chi la chiama

* `anagrafiche.fn_ricalcola_catena_dell_istanza`, per la chiave in cui un'istanza fittizia sta adesso;
* il trigger dei clienti, sulla cancellazione da un'istanza senza PDP, per la chiave del cliente tolto, dopo aver
  preso tutti i lucchetti dell'istruzione;
* il trigger delle istanze, per la chiave che un'istanza lascia uscendo dalle fittizie;
* il trigger del collegamento all'azienda, per la chiave con l'azienda di prima.

Gira coi privilegi del proprietario: clienti e billing account sono in RLS. Prende il lucchetto della chiave
(`anagrafiche.fn_chiave_lucchetto_catena_chiave`) prima di leggere.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — una delle tre parti della chiave manca.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (24-31) — la catena per chiave, il billing account che cambia azienda, l'istanza che esce ed
  entra nelle fittizie, il secondo servizio rifiutato.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` (3, 4) — il cliente cancellato esce, e il successore si riallaccia al precedente.
* `db/pgtap/anagrafiche/test-cliente-manuale-chiave-unica-v1.sql` — la catena nuova che si collega alla precedente.

---

### Note di migrazione

* 2026-12-15 — la descrizione nel catalogo nomina tutti i chiamanti; il trigger dei clienti, sulla cancellazione,
  prende tutti i lucchetti prima di chiamarla.
* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_chiave-unica-cliente.md" %}

---

{% include-markdown "signature-core.md" %}
