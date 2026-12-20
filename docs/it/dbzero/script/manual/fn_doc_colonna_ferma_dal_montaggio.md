## 📘 Documentazione Concettuale – Funzione `script.fn_doc_colonna_ferma_dal_montaggio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore dei montaggi, dove sta il quadro intero
> * [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) — la decisione del trigger, che qui si chiede
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna, l'altra metà della domanda «la modifica passa?»
> * [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — la promessa di consegna, che chiede il lucchetto a parte
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

Dice se, con il documento in un certo stato, un blocco «si tocca solo in bozza» montato sulla tabella ferma una colonna.

---

### Il montaggio da solo, per lo stato

Legge i montaggi accesi della tabella e decide con la stessa funzione del trigger, senza una regola sua. Risponde per lo stato, uguale per ogni riga; una tabella senza montaggi risponde no. Lo stato si passa per codice interno; per una tabella nipote, a livello di riga, è lo stato della testata.

---

### ⚠️ Il lucchetto di colonna si chiede a parte

Non guarda il lucchetto di colonna, che ferma una colonna in ogni stato. Chi chiede se una modifica passa su una riga chiede anche quello; chi chiede per l'ordine intero, come la promessa di consegna, lo chiede con l'origine, perché una regola di riga non deve far dire «lo stato non lo ammette». La capability della testata, `script.fn_doc_testata_in_stato`, legge tutte e due le metà.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — la promessa di consegna stato per stato, una riga, una testata, una tabella senza blocchi.
* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` e `db/pgtap/vendite/test-contratti-step23-v1.sql` — le colonne di testata nominate, per ogni stato.
* `db/pgtap/dbops/test-lucchetto-colonne-v1.sql` — il confine fra montaggio e lucchetto.

---

### Note di migrazione

* 2026-12-07 — nasce dalla metà del montaggio di `script.fn_doc_colonna_modificabile`, che si ritira: ognuno chiede la metà che gli serve.

---

{% include-markdown "signature-core.md" %}
