## 📘 Documentazione Concettuale – Funzione `script.fn_snapshot_indirizzo_componi`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — lo snapshot di un indirizzo di ruolo, dal suo id
> * [script.fn_snapshot_indirizzo_soggetto](/dbzero/script/funzioni/fn_snapshot_indirizzo_soggetto) — lo snapshot di un indirizzo di soggetto, da soggetto e tipo
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la catena che sceglie l'indirizzo di un documento

---

### 🎯 Scopo Principale

Compone lo snapshot di un indirizzo dai suoi pezzi: è la sola sede della **forma** con cui un indirizzo viene congelato
su un documento.

Gli indirizzi stanno in due layer, quello del ruolo e quello del soggetto, letti da due funzioni diverse. Ciascuna
trova i pezzi nel suo layer e li passa qui: lo stesso indirizzo ha la stessa forma da qualunque layer venga, perché la
forma è scritta una volta.

---

### La forma

Sette chiavi con etichette umane: `intestazione`, `via`, `cap`, `citta`, `prov`, `stato`, `display`.

* **La via** è via e civico se l'indirizzo è normalizzato, il testo libero altrimenti.
* **Ogni valore** è ripulito dagli spazi in testa e in coda. Non è cosmesi: la sigla della provincia e il codice dello
  stato vengono da colonne a larghezza fissa, e senza la pulizia lo snapshot congelerebbe gli spazi di riempimento per
  sempre, mentre la provincia della fattura elettronica è di due caratteri.
* **Una chiave senza valore non compare.**

---

### Non legge niente

Riceve i pezzi come testo e non legge tabelle: quale indirizzo, e che cosa fare se non c'è, lo decide chi chiama. Per
il ruolo l'indirizzo deve esistere, ed è un errore se manca; per il soggetto l'assenza è normale, e la catena scende di
livello.

---

### Test

* `db/pgtap/script/test-fn-snapshot-indirizzo-componi-v1.sql` — l'indirizzo normalizzato e quello libero, la pulizia
  dei valori a larghezza fissa, le chiavi vuote che spariscono; le due gemelle la chiamano e nessun'altra funzione
  compone le chiavi a mano.
* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — gli snapshot sui documenti, dai due layer.

---

### Note di migrazione

* 2026-12-23 — nasce come sede comune della forma, che le due funzioni dello snapshot avevano scritta ciascuna per sé.

---

{% include-markdown "signature-core.md" %}
