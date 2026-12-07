## 📘 Documentazione Concettuale – Funzione `script.fn_doc_colonna_ferma_dal_montaggio()`

> **Ultimo aggiornamento**: 7 dicembre 2026

> 👀 **Vedi anche**
>
> • [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> • [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) — la decisione del trigger, che qui si chiede
> • [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna, l'altra metà della domanda «la modifica passa?»
> • [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — la promessa di consegna, che chiede il lucchetto a parte

---

### 🎯 Scopo Principale

**Il montaggio da solo**: con il documento in questo stato, un lock «si tocca solo in bozza»
della tabella ferma questa colonna?

Risponde per lo stato, uguale per ogni riga: non guarda il lucchetto di colonna (il lock vivo e
le regole condizionali). Legge i montaggi accesi della tabella e decide con la stessa funzione
del trigger, senza una regola sua. Una tabella senza montaggi risponde no. Lo stato lo passa chi
chiede, per `codice_interno`; per una tabella *nipote* è lo stato della testata.

---

### Chi la usa

* `script.fn_check_ordine_data_consegna_confermata`, che il lucchetto lo chiede a parte, con
  l'origine: sull'ordine intero una regola di riga non deve far dire «lo stato non lo ammette».

Chi chiede se una modifica passa su una riga chiede anche il lucchetto di colonna
(`dbops.fn_lucchetto_colonne`), che ferma la colonna in ogni stato. La funzione che univa le due
domande non c'è più: ognuno chiede quella che gli serve, e la capability della testata
(`script.fn_doc_testata_in_stato`) le legge tutte e due.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — la promessa di consegna stato per stato, le
  altre domande (una riga, una testata, una tabella senza lock) e il presidio sugli stati che non si
  scrivono nel codice.
* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` e `db/pgtap/vendite/test-contratti-step23-v1.sql`
  — la matrice delle colonne di testata nominate, per ogni stato.

---

### Note di migrazione

* 2026-12-07 — nasce dalla metà del montaggio di `script.fn_doc_colonna_modificabile`, che nello
  stesso changeSet si ritira (`20261207-09`, brief-db-immutabilita-parla-per-prima §10.17,
  Q-IM-DC-2 (a), §10.17.7).

---

{% include-markdown "signature-core.md" %}
