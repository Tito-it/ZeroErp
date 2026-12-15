## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_utilities_emittente`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.utilities](/dbzero/config/tabelle/utilities) — il catalogo delle utility
> * [config.utilities_tipi_ruolo](/dbzero/config/tabelle/utilities_tipi_ruolo) — quali utility sono ammesse per quale tipo di ruolo
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le utility che l'azienda gestisce, coi suoi parametri
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda, e se è accesa
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — i parametri d'importo effettivi
> * [anagrafiche.fn_lookup_utilities_per_ba](/dbzero/anagrafiche/funzioni/fn_lookup_utilities_per_ba) — la tendina del billing account, che ne tiene le gestite
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno in cui si legge la matrice
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — «Le utilities che l'azienda gestisce»

---

### 🎯 Scopo Principale

`anagrafiche.fn_utilities_emittente` elenca le utility di un'azienda: quelle che la matrice dei ruoli le ammette
oggi, ciascuna col segno se l'azienda la gestisce e coi parametri d'importo effettivi. È la sede unica della
regola delle utility ammesse per un'azienda.

---

### Ammessa, e gestita

Le due parole dicono due cose diverse.

* **Ammessa**: la matrice `config.utilities_tipi_ruolo` ha, per quell'utility, una riga attiva e valida nel
  giorno operativo per il ruolo emittente (`EF`). Solo le utility ammesse escono. Se si passa anche il tipo di
  ruolo di un soggetto (il codice interno, come `CL`, `FO`, `GE`), l'utility deve essere ammessa anche per lui.
* **Gestita**: l'azienda ha la sua riga in `anagrafiche.emittenti_fiscali_utilities` per quell'utility, e
  l'**azienda** è accesa (`anagrafiche.emittenti_fiscali.attivo`): la riga dell'utility non ha uno stato suo.
  `riga_id` è quella riga, vuoto se non c'è.

Un'utility ammessa e non gestita esce lo stesso, senza riga: è quella che il super admin può attivare. Un'azienda
spenta esce con tutte le sue utility non gestite.

---

### Due lettori, la stessa regola

* Il drawer dell'azienda legge **tutte** le righe, per mostrare quali utility attivare e quali sono attive.
* `anagrafiche.fn_lookup_utilities_per_ba`, la tendina del billing account, tiene solo le **gestite**, col ruolo
  del cliente: un billing account nasce solo su un'utility che la sua azienda gestisce.

I parametri (decimali, metodo d'arrotondamento, soglie del minimo, se la riga dell'azienda li personalizza)
vengono da `anagrafiche.fn_parametri_importo_utility`: sono quelli che la fattura userà, non i valori grezzi della
riga.

La funzione è `SECURITY INVOKER`, e l'elenco esce in ordine di codice.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il ruolo passato non è un'azienda (un emittente fiscale), o è `NULL`.

---

### Test

* `db/pgtap/anagrafiche/test-fn-utilities-emittente-v1.sql` — una riga per utility ammessa oggi; l'azienda di
  prova le gestisce tutte; un'utility tolta resta in elenco, non gestita e senza riga; un'utility ammessa per
  l'azienda e non per il cliente c'è senza ruolo e sparisce col ruolo del cliente; i parametri sono quelli
  effettivi; un ruolo che non è un'azienda è rifiutato; la tendina del billing account propone solo le gestite.
* `db/pgtap/anagrafiche/test-fn-lookup-utilities-per-ba.sql` — la tendina che la usa.

---

### Note di migrazione

* 2026-12-15 — la descrizione nel catalogo dice che `gestita` legge se è accesa l'azienda, non la riga
  dell'utility, che non ha uno stato. Il comportamento non cambia.
* 2026-11-27 — nasce con le utility gestite dall'azienda.

---

{% include-markdown "signature-core.md" %}
