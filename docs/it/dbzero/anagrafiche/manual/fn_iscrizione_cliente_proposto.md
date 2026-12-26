## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_iscrizione_cliente_proposto`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda di cui legge i parametri
>
> Approfondimento funzioni:
>
> * [script.fn_get_parameter_full](/dbzero/script/funzioni/fn_get_parameter_full) — il parametro, con l'override dell'azienda
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la madre della conferma, che la legge
> * [anagrafiche.fn_crea_cliente](/dbzero/anagrafiche/funzioni/fn_crea_cliente) — il cliente che nasce con queste condizioni
>
> Guide:
>
> * [Generazione cliente](/guide/generazione-cliente) — la creazione dall'iscrizione da sé

---

### 🎯 Scopo Principale

`anagrafiche.fn_iscrizione_cliente_proposto` rende le condizioni commerciali con cui nasce il cliente che si
iscrive da sé su un'azienda: la categoria del conto, la fatturazione degli ordini, la valuta, la modalità e il
termine di pagamento.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso la conferma dell'iscrizione.

---

### Cinque parametri, con l'override dell'azienda

Le condizioni vengono dai parametri dell'iscrizione, che ogni azienda può personalizzare:

* `iscrizione_categoria_cliente` (il codice della categoria del conto) e `iscrizione_fatturazione_ordini`:
  obbligatori;
* `iscrizione_valuta`, `iscrizione_modalita_pagamento`, `iscrizione_termine_pagamento`: facoltativi. Vuoti, il conto
  prende la valuta come sempre, e il cliente nasce senza modalità e senza termine.

Si leggono per l'azienda indicata, non per quella della sessione: la conferma è anonima, e non ha un'azienda di
lavoro. Poi l'operatore le cambia sul cliente, secondo il rapporto commerciale.

La funzione traduce i codici negli identificativi e dice se un codice non ha la sua riga; non giudica il resto. Il
valore della fatturazione lo giudica il `CHECK` del conto; che la categoria sia attiva, il guard del conto.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'azienda non c'è.
* `E_CONFIG_MANCANTE` — la categoria o la fatturazione sono assenti o vuote: la conferma si ferma.
* `E_DEFAULT_ERRATO` — un codice che non ha la sua riga (categoria, valuta, modalità, termine): lo solleva il
  giudizio comune `script.fn_parametro_riga_proposta_id`, che cerca la riga dove il registro dei parametri dichiara.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (16, 19, 20, 42) — il conto nasce con la categoria e la
  fatturazione dei parametri; un override con una categoria che non c'è è rifiutato alla scrittura; l'aggancio
  prende la categoria dell'override dell'azienda; i parametri, col valore di sistema e l'override.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

### Note di migrazione

* 2026-12-07 — nasce.
* 2026-12-14 — riservata al proprietario: l'applicazione non la esegue (`brief-db-revisione-anagrafiche-fix`).

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}
* 2026-12-23 — i quattro codici passano dal giudizio comune delle funzioni del valore proposto.

---

{% include-markdown "signature-core.md" %}
