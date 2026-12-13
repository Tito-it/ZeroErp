## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_bank_branches_normalize`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale di cui normalizza i codici
>
> Approfondimento funzioni:
>
> * [script.fn_normalizza_codice_bancario](/dbzero/script/funzioni/fn_normalizza_codice_bancario) — la forma, a cui delega
> * [anagrafiche.trgfn_conti_bancari_normalize](/dbzero/anagrafiche/funzioni/trgfn_conti_bancari_normalize) — la stessa forma, sull'IBAN e sul BIC del conto
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_bank_branches_normalize` porta il codice della banca, il codice della filiale e il BIC di una
filiale nella forma di confronto: senza separatori, in maiuscolo, il vuoto `NULL`. Gira prima di chiunque giudichi
la filiale.

---

### Prima di tutto, e senza giudicare

Scatta prima di ogni nascita e di ogni modifica, in fase `a01`. I tre campi passano per
`script.fn_normalizza_codice_bancario`, che toglie ogni carattere che non sia una lettera o una cifra e porta il
resto in maiuscolo; gli zeri in testa restano. Un codice fatto di soli separatori diventa vuoto, e il campo
obbligatorio lo rifiuta.

Il trigger non solleva niente: il formato lo giudicano i vincoli della tabella, l'unicità dello sportello e la
coerenza con gli IBAN i guard in fase `a12`, tutti sul valore che questo trigger ha prodotto.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — un codice della filiale scritto con spazi e
  trattini si salva senza.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
