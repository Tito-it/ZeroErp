## 📘 Documentazione Concettuale – Funzione `vendite.fn_resi_riga_accreditato_partita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — gli accrediti che somma
>
> Approfondimento viste:
>
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — mostra il numero sulla riga di reso
>
> Approfondimento funzioni:
>
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — la coda, che lo toglie da ciò che resta
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo che scrive gli accrediti
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — la sorella per la riconsegna

---

### 🎯 Scopo Principale

Dice quanti pezzi di una riga di reso sono già stati accreditati, in unità di merce. Su un kit l'unità è il kit, non il componente.

È il punto unico di questa somma. La leggono la coda degli accrediti, per non offrire due volte la stessa quota, e il dettaglio delle righe di reso.

---

### ⚠️ Si somma una volta per gruppo, non per riga

Due casi tirano in direzioni opposte, e possono stare insieme:

* **un kit** ha una riga di accredito per componente, tutte con la **stessa** quota in kit: sommarle la moltiplicherebbe;
* **una quota presa da più fatture** ha più righe con quote **diverse**: vanno sommate.

Li distingue il `gruppo` dell'accredito: un gruppo è un'unità fatturata che si è consumata.

---

### ⭐ Perché la coda ne ha bisogno

L'accredito di una riga di bolla si divide fra i suoi resi in ordine di arrivo. Se la divisione non sapesse che cosa è già stato accreditato, la riga già lavorata tornerebbe a chiedere la quota della riga che viene dopo, e quella uscirebbe dalla coda: la sua merce non si potrebbe più accreditare.

Ne segue anche che l'accredito conta **dal momento del verbo**, senza aspettare la nota di credito.

---

### Non solleva mai errori

La leggono delle viste, su righe che possono sparire nel frattempo: una riga che non c'è vale zero. Anche la sorella della riconsegna risponde zero su una riga che non c'è.

---

### Test

* `db/pgtap/vendite/test-fn-accredita-riga-reso-v1.sql` — la riga accreditata esce dalla coda.
* `db/pgtap/vendite/test-annulla-accredito-riga-reso-v1.sql` — dopo l'annullo il già accreditato torna a zero.
* `db/pgtap/vendite/test-accredita-riga-spezzata-plafond-v1.sql` — più resi sulla stessa riga, e il kit.

---

### Note di migrazione

* 2026-08-18 — nasce con la nota di credito dei resi.

---

{% include-markdown "signature-core.md" %}
