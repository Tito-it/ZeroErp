## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_ricalcola_catena_dell_istanza`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena di un PDP
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account per l'installazione
> * [anagrafiche.trgfn_clienti_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_clienti_ricalcola_catena_istanze) — il trigger dei clienti
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_efba_ricalcola_catena_istanze](/dbzero/anagrafiche/funzioni/trgfn_efba_ricalcola_catena_istanze) — il trigger del collegamento all'azienda
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — la catena dei subentri
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — l'istanza e la sua catena
> * [Il catasto delle istanze](/guide/catasto-delle-istanze) — il catasto che segue la precedente

---

### 🎯 Scopo Principale

`anagrafiche.fn_ricalcola_catena_dell_istanza` ricalcola la catena a cui appartiene un'istanza, scegliendo il
perimetro dall'istanza stessa: il suo PDP o, se è fittizia, la chiave dei suoi clienti.

---

### Il perimetro lo dice l'istanza

* **Con un PDP**, ricalcola la catena di quel PDP.
* **Fittizia**, ricalcola la catena della chiave soggetto, servizio e azienda dei suoi clienti. Un'istanza
  fittizia ha un solo servizio, e quindi una chiave sola.
* **Senza perimetro** (un'istanza vera senza PDP, un'istanza fittizia senza clienti, o i cui clienti non
  hanno un'azienda) l'istanza resta senza precedente: se ne aveva uno, lo perde.

Un'istanza che non esiste più non fa niente. È la porta dei tre trigger della catena: chi ha un'istanza in
mano non deve sapere in quale catena sta.

---

### Coi privilegi del proprietario

Come le due funzioni che chiama: per scegliere la chiave legge i clienti dell'istanza, che sono in RLS, e
un cliente di un'altra azienda conta come uno visibile.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'istanza manca (vuota o non positiva).

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` — la catena sul PDP, il primo PDP di un'istanza, l'istanza che entra ed esce dalle fittizie.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` — il cliente cancellato lascia la sua istanza senza precedente.

---

### Note di migrazione

* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
