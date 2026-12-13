## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_ricalcola_catena_istanze`

> **Ultimo aggiornamento**: 12 dicembre 2026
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

* **Nascita**, e **modifica** della data di attivazione, dello stato o del PDP: la catena dell'istanza del
  cliente (`anagrafiche.fn_ricalcola_catena_dell_istanza`). Un annullamento è un cambio di stato, e toglie
  l'istanza dalla catena. Una modifica che non tocca quelle colonne non fa scattare niente.
* **Cambio di PDP**: anche la catena del PDP lasciato, dove resta un buco da chiudere.
* **Cancellazione**: la catena dell'istanza, che resta senza questo cliente e, senza PDP, la chiave del
  cliente tolto, letta dalla sua riga: l'istanza, da sola, non la dice più.

Il PDP del cliente è la copia di quello dell'istanza: cambia solo quando cambia quello dell'istanza, e in
quel caso il trigger delle istanze ha già preso i lucchetti dei due PDP.

---

### Non è privilegiata

Delega soltanto: le funzioni del ricalcolo girano già coi privilegi del proprietario. La cancellazione di un
cliente passa solo dalla porta di manutenzione.

---

### Codici errore

Nessuno suo: quelli delle funzioni del ricalcolo.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (1-2, 5-20) — i tre trigger sui clienti, la catena che segue nascita, stato e date.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` — la cancellazione, sul PDP e sulla chiave.
* `db/pgtap/anagrafiche/test-simula-subentro.sql` — il subentro completo.

---

### Note di migrazione

* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
