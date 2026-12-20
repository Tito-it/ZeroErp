## 📘 Documentazione Concettuale – Funzione `script.fn_get_parameter_full`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — il catalogo dei parametri, col valore di default
> * [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides) — gli override, uno per ambito
>
> Approfondimento funzioni:
>
> * [script.fn_get_parameter_di_sessione](/dbzero/script/funzioni/fn_get_parameter_di_sessione) — la stessa cascata, con gli ambiti presi dalla sessione
> * [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/funzioni/fn_parametro_obbligatorio_di_sessione) — la stessa lettura, per un valore che non può mancare
> * [script.fn_list_parameters_for_user](/dbzero/script/funzioni/fn_list_parameters_for_user) — la lista della UI admin, che chiede qui il valore risolto
> * [script.fn_fuso_operativo](/dbzero/script/funzioni/fn_fuso_operativo) — un parametro che vale per tutti, letto dal default senza passare di qui
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — le due famiglie, la cascata, la forma del valore

---

### 🎯 Scopo Principale

Restituisce il valore di un parametro di sistema applicando la cascata degli override: il livello più specifico che ha un override acceso vince, altrimenti vale il default.

È la sede unica della cascata: chi deve leggere un parametro **con override** lo chiede qui, o a una delle funzioni che la compongono, e non legge da sé `config.parameters` e `config.parameter_overrides`. I parametri che valgono per tutti (`ammette_override = false`) non passano di qui: li legge dal default la funzione che possiede la regola.

---

### La cascata ha sei livelli, dal più specifico

| Priorità | Livello | Ambito passato dal chiamante |
| :---: | --- | --- |
| 1 | utente | l'utente Django |
| 2 | categoria cliente | la categoria del cliente del documento |
| 3 | gruppo | i gruppi Django dell'utente |
| 4 | emittente | l'azienda (emittente fiscale) |
| 5 | funzione | il nome di chi chiede il valore |
| 6 | default | — |

* Ogni livello legge solo gli override **accesi**.
* Un ambito non passato salta il suo livello da solo: il confronto con un ambito nullo non trova righe, senza bisogno di un ramo dedicato.
* La categoria cliente sta **sopra** il gruppo per una ragione dichiarata: una regola commerciale («cliente PREMIUM, sconto massimo 5%») vince sulla seniority dell'operatore («gruppo SENIOR, sconto massimo 20%»). L'eccezione individuale si configura al livello utente.
* Se l'utente sta in più gruppi con override diversi, vince quello con l'id più basso: non è una scelta di merito, è il criterio di parità dichiarato.
* La cascata si ferma al primo livello che trova un valore.

Non c'è un livello «sessione»: un override è configurazione che resta, una sessione di login scade.

---

### Un codice che non esiste è un errore, mai un nulla

Se il codice non è nel catalogo la funzione solleva `E_ERRORE_PARAMETRI_TABELLA`, col codice cercato nel contesto. Il valore restituito non è mai «nessun parametro»: è un override o il default.

---

### ⛔ Una firma sola, e si chiama per nome

La funzione ha una firma sola e deve restare così. Due versioni con i parametri facoltativi in coda renderebbero ambigua ogni chiamata corta, ed è già successo. Un livello nuovo si aggiunge estendendo questa firma con un parametro facoltativo in coda e aggiornando i chiamanti. Per la stessa ragione conviene passare gli ambiti **per nome**: la loro posizione è cambiata quando è uscito il livello sessione.

---

### Chi la usa

* dentro il database: `script.fn_get_parameter_di_sessione` (e, attraverso di lei, `script.fn_parametro_obbligatorio_di_sessione`), `script.fn_list_parameters_for_user`, e le letture che hanno l'azienda in mano senza una sessione, come la conferma di un cliente che si iscrive da sé e la bozza delle mail;
* il backend, che passa da sé utente, gruppi, azienda e categoria.

---

### ⚠️ Che cosa oggi non copre

* Il messaggio di `E_ERRORE_PARAMETRI_TABELLA` ha due segnaposti, prima il parametro e poi la tabella, ma la funzione glieli passa nell'ordine opposto: l'operatore legge il nome della tabella al posto del codice del parametro, e viceversa. Il contesto dell'errore, con le chiavi `codice_parametro` e `nome_tabella`, è giusto.

---

### Codici errore

* `E_ERRORE_PARAMETRI_TABELLA` — il codice del parametro non esiste in `config.parameters`.

---

### Test

* `db/pgtap/script/test-fn-get-parameter-full-emittente.sql` — la firma viva, il default senza override, il livello emittente.
* `db/pgtap/config/test-fn-get-parameter-full-categoria-cliente-v1.sql` — la cascata intera, con la categoria cliente fra utente e gruppo.
* `db/pgtap/config/test-parameters-emittente-defaults-cascade.sql`, `db/pgtap/config/test-parameters-uom-defaults-cascade-v1.sql`, `db/pgtap/config/test-parameters-vendite-limiti-prezzi.sql` — parametri veri letti con la cascata.

---

### Note di migrazione

* 2025-09-26 — prima versione, con i livelli utente, gruppo, sessione, funzione e default.
* 2026-04-03 — entra il livello emittente, al posto del tenant.
* 2026-05-15 — entra il livello categoria cliente, fra utente e gruppo; per un periodo convivono due versioni della funzione, e le chiamate corte diventano ambigue.
* 2026-11-09 — esce il livello sessione: la funzione torna ad avere una firma sola, a sei livelli.

---

{% include-markdown "signature-core.md" %}
