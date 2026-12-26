## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_scrivi_registro`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la primitiva con cui scrive
> * [dbops.fn_pgtap_scrivi_pagamenti](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti) — la gemella per le tabelle di `pagamenti`
>
> Guide:
>
> * [pgTAP — come si scrive un test](/guide/pgtap-come-si-scrive-un-test) — dove si sceglie una fixture, e quando il file gira come owner
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — le fixture senza guard, chiuse dall'ambiente

---

### 🎯 Scopo Principale

Fixture dei test: inserisce, o modifica, una riga di un **registro di `dbops`** che l'applicazione legge
soltanto, e rende la riga scritta. Con `p_dove` vuoto inserisce, con le colonne di `p_dati` e le altre
al loro default; con `p_dove` modifica le righe che hanno quei valori, e rende vuoto se non ne trova.

---

### ⭐ Quando serve, e quando no

Serve a un test che **deve girare come applicazione**, sotto RLS, e usa il registro solo per costruire
il caso: un tipo di coda per provare chi vede i lavori, un processo ritirato, un lucchetto di colonna
che ferma una riga.

Se invece il soggetto del test **è** il registro (i suoi vincoli, la funzione che lo applica), il file
gira col runner owner e scrive da sé.

---

### ⛔ L'elenco è corto apposta

Ammette `processi`, `coda_lavori_tipi`, `pipeline_task_registry`, `lock_columns_conditional`,
`automazione_chiusura_scadenze`, `riferimenti_morti_esenzioni` e `storico_scope_policy`. Una tabella si
aggiunge quando la chiede un test che gira come applicazione.

`fk_index_policy` e `automazione_overlap` restano **fuori**: il loro testo diventa DDL che il
proprietario esegue, ed è la strada che la sola lettura di `dbops` chiude.

---

### 🔐 Chi la esegue

È `SECURITY DEFINER` col `search_path` fissato, non eseguibile da `PUBLIC`, ed eseguibile
dall'applicazione. Non chiede un permesso: la chiude l'**ambiente**, prima di ogni scrittura.

---

### Codici errore

* `E_DATI_DI_SVILUPPO_IN_PRODUZIONE` — l'installazione è di produzione.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — tabella fuori elenco, dati che non sono un oggetto, condizione vuota.
* i vincoli e i trigger della tabella.

---

### Test

* `db/pgtap/dbops/test-dbops-sola-lettura-app-v1.sql` — scrive un registro ammesso, rifiuta i due che
  diventano DDL, è chiusa a `PUBLIC`, il cancello dell'ambiente viene prima della scrittura.

---

### Note di migrazione

* 2026-12-25 — nasce quando `dbops` diventa di sola lettura per l'applicazione (`20261225-12`, `-13`;
  `brief-be-fe-db-verifica-sicurezza-2026-12` §6.11).

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
