## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_stati_cliente_fornitura`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — gli stati del cliente, i loro codici interni e la colonna `fornitura`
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
o è stato una fornitura: attivo, in richiesta di sospensione, sospeso, chiuso in ogni sua forma. Lo legge dalla
colonna `config.stati_cliente.fornitura`, in ordine di codice interno; se nessuno stato lo è, risponde un elenco
vuoto.

---

### Una sede sola per «è stata una fornitura»

Nel catalogo che il seed porta la colonna è vera su `AT`, `RS`, `SF`, `SC`, `CH`, `CM`, `CW`, `CF`. È falsa
sull'annullato (`AN`), che non è mai stato una fornitura, sul pre-contrattuale (`PR`), che si sta preparando, e
sull'aggregante (`AG`), che non è una fornitura.

Tre regole chiedono la stessa cosa, e la leggono qui:

* **la chiave del cliente manuale** (`anagrafiche.fn_clienti_stessa_chiave`): chi occupa la chiave;
* **la catena delle istanze**, sul PDP e sulla chiave: chi è un anello;
* **il guard degli stati del cliente** (`anagrafiche.trgfn_clienti_guard_stato_date`): ogni stato
  dell'elenco pretende la data di attivazione.

Con tre elenchi, uno stato nuovo entrerebbe in una regola e non nelle altre: la catena avrebbe un anello
che la chiave non conta, o un cliente occuperebbe una chiave senza la data da cui contarla.

---

### Uno stato nuovo lo dice con la colonna

Uno stato che si aggiunge al catalogo, dal suo CSV o dal pannello di configurazione, dice con la colonna se è una
fornitura, ed entra da sé nelle tre regole. La colonna si corregge finché nessun cliente è nello stato; dopo non
cambia più (`E_STATO_CLIENTE_FORNITURA_IN_USO`, dal guard
[config.trgfn_stati_cliente_guard_fornitura_in_uso](/dbzero/config/funzioni/trgfn_stati_cliente_guard_fornitura_in_uso)):
cambiarla rifarebbe le tre regole anche per i clienti già in quello stato, una catena e una chiave che erano giuste
quando sono state scritte.

Solo questa funzione legge la colonna: chi chiede «è una fornitura» la chiama, e non legge la colonna da sé.

---

### Una volta per istruzione

La funzione legge una tabella, quindi è `STABLE`. Chi la usa in una query la prende come sottoquery non
correlata, `IN (SELECT unnest(anagrafiche.fn_stati_cliente_fornitura()))`: il planner la calcola una volta per
istruzione, non per ogni riga del filtro. La forma `= ANY ((SELECT …))` non va: il parser la legge come `ANY` di
una sottoquery, e confronta il codice con l'elenco intero. Così la scrivono la chiave del cliente manuale e la catena sul PDP; il guard degli stati
la chiama una volta per riga scritta. Il corpo è `BEGIN ATOMIC`: la colonna letta è una sua dipendenza, e non si
toglie né si rinomina senza ricrearla.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-stati-cliente-fornitura-dalla-colonna-v1.sql` — la colonna e il seed, la funzione
  `STABLE`, lo stato nuovo che entra (o resta fuori) da sé, la colonna che si cambia solo su uno stato senza clienti.
* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (13) — nato senza date, un cliente
  chiede la data di attivazione esattamente negli stati dell'elenco.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (8, 19-20) — l'annullato e il pre-contrattuale non sono anelli.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze, come sede unica dell'elenco.
* 2026-12-14 — l'elenco esce dal corpo e diventa la colonna `config.stati_cliente.fornitura`; la funzione è
  `STABLE` e `BEGIN ATOMIC`.

---

{% include-markdown "it/dbzero/anagrafiche/_chiave-unica-cliente.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
