## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_stati_cliente_fornitura`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — gli stati del cliente e i loro codici interni
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_clienti_stessa_chiave](/dbzero/anagrafiche/funzioni/fn_clienti_stessa_chiave) — chi occupa una chiave del cliente manuale
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena di un PDP
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [anagrafiche.trgfn_clienti_guard_stato_date](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_stato_date) — ogni stato di fornitura pretende la data di attivazione
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — gli stati del cliente e la catena dei subentri

---

### 🎯 Scopo Principale

`anagrafiche.fn_stati_cliente_fornitura` risponde l'elenco dei codici interni degli stati in cui un cliente è
o è stato una fornitura: attivo, in richiesta di sospensione, sospeso, chiuso in ogni sua forma.

---

### Una sede sola per «è stata una fornitura»

Fanno parte dell'elenco `AT`, `RS`, `SF`, `SC`, `CH`, `CM`, `CW`, `CF`. Ne restano fuori l'annullato (`AN`),
che non è mai stato una fornitura, il pre-contrattuale (`PR`), che si sta preparando, e l'aggregante (`AG`),
che non è una fornitura.

Tre regole chiedono la stessa cosa, e la leggono qui:

* **la chiave del cliente manuale** (`anagrafiche.fn_clienti_stessa_chiave`): chi occupa la chiave;
* **la catena delle istanze**, sul PDP e sulla chiave: chi è un anello;
* **il guard degli stati del cliente** (`anagrafiche.trgfn_clienti_guard_stato_date`): ogni stato
  dell'elenco pretende la data di attivazione.

Con tre elenchi, uno stato nuovo entrerebbe in una regola e non nelle altre: la catena avrebbe un anello
che la chiave non conta, o un cliente occuperebbe una chiave senza la data da cui contarla.

---

### ⚠️ Uno stato nuovo si decide qui

L'elenco è scritto nella funzione, non in una colonna di `config.stati_cliente`: uno stato che si aggiunge
al catalogo non entra da sé. Chi lo aggiunge decide qui se è una fornitura.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (13) — nato senza date, un cliente
  chiede la data di attivazione esattamente negli stati dell'elenco.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (8, 19-20) — l'annullato e il pre-contrattuale non sono anelli.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze, come sede unica dell'elenco.

---

{% include-markdown "it/dbzero/anagrafiche/_chiave-unica-cliente.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
