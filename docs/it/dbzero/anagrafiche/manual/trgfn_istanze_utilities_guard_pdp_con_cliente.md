## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_istanze_utilities_guard_pdp_con_cliente`

> **Ultimo aggiornamento**: 26 dicembre 2026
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
> * [anagrafiche.fn_guard_istanza_pdp_con_cliente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_pdp_con_cliente) — un'istanza con cliente non cambia PDP
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — un'istanza con un cliente non cambia PDP

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_istanze_utilities_guard_pdp_con_cliente` è il trigger, prima della modifica di un'istanza
che cambia PDP, che rifiuta il cambio se l'istanza ha un cliente.

---

### Delega

Scatta solo quando il PDP cambia, e passa ad `anagrafiche.fn_guard_istanza_pdp_con_cliente` l'istanza, il PDP
di prima e quello di dopo. Parla presto, subito dopo le colonne ferme dell'istanza.

---

### Codici errore

* `E_ISTANZA_PDP_CON_CLIENTE` — dal guard.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — lo stesso, quando chi agisce non vede nessuno dei clienti dell'istanza.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (18, 21) — il cambio rifiutato, il primo PDP che passa.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
