## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_conti_bancari_normalize`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — il registro degli IBAN, di cui normalizza la riga
>
> Approfondimento funzioni:
>
> * [script.fn_normalizza_codice_bancario](/dbzero/script/funzioni/fn_normalizza_codice_bancario) — la forma di confronto, la stessa delle filiali
> * [anagrafiche.trgfn_bank_branches_normalize](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_normalize) — la stessa forma sui codici della filiale
> * [anagrafiche.trgfn_sepa_mandati_guard](/dbzero/anagrafiche/funzioni/trgfn_sepa_mandati_guard) — la stessa normalizzazione sull'IBAN copiato nel mandato
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il registro e i suoi legami

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_conti_bancari_normalize` porta IBAN e BIC di un conto nella forma di confronto, senza separatori e
in maiuscolo, e scrive il paese del conto dalle prime due lettere dell'IBAN.

---

### ⭐ L'unicità e i formati giudicano il valore normalizzato

Il trigger scatta prima di ogni nascita e di ogni modifica del conto, quindi prima dei vincoli: l'IBAN scritto come
lo si legge da un documento, a gruppi di quattro e in minuscolo, diventa quello canonico, ed è quello che
`uq_conti_bancari_iban` confronta. Due grafie dello stesso conto non fanno due righe.

* **IBAN e BIC**: la forma di `script.fn_normalizza_codice_bancario`, la stessa dei codici della filiale: tolti
  spazi, trattini, punti e ogni altro separatore, in maiuscolo; il vuoto diventa `NULL`.
* **Il paese**: sempre le prime due lettere dell'IBAN, a ogni nascita e a ogni modifica. Un paese passato da chi
  scrive è sovrascritto: il paese del conto è quello del suo IBAN, e non può dire altro.

Viene anche prima del lucchetto delle colonne: lo stesso IBAN riscritto come lo si legge, a gruppi e con gli spazi,
è lo stesso valore e non è un cambio dell'IBAN.

Il trigger non giudica niente e non solleva errori: che l'IBAN, il BIC e il paese abbiano il formato giusto lo dicono
i vincoli della tabella, sul valore che il trigger ha prodotto. Né la cifra di controllo dell'IBAN né l'esistenza del
paese sono verificate.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` (6) — IBAN e BIC salvati senza separatori, anche
  un BIC di 11 caratteri scritto a gruppi, e il paese preso dall'IBAN al posto di quello passato; (8) lo stesso IBAN
  riscritto con gli spazi passa il lucchetto, perché la normalizzazione viene prima.

---

{% include-markdown "signature-core.md" %}
