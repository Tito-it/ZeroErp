## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_guard_finale`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — dove è montato
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — la bandiera `is_final` che legge
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le colonne tecniche e generate che il confronto esclude
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la registrazione, che porta la distinta a `CHIUSA`
> * [pagamenti.fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) — l'annullo, che la porta ad `ANNULLATA`
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il rimedio a una riga registrata sbagliata
>
> Guide:
>
> * [Linee guida trigger](/linee-guida-trigger) — le fasi dei `BEFORE ROW`

---

### 🎯 Scopo Principale

Una distinta chiusa o annullata non cambia più. Il guard scatta su ogni aggiornamento della
testata e, se la distinta parte da uno stato finale, rifiuta qualunque differenza.

---

### ⭐ Si giudica lo stato di partenza

Il guard legge la bandiera `is_final` dello stato **di partenza** (oggi `CHIUSA` e
`ANNULLATA`), non il nome dello stato. Entrare in uno stato finale è il gesto che lo chiude, e
passa: la registrazione e l'annullo scrivono lo stato, e la conferma, proprio in quel momento,
partendo da uno stato che finale non è.

Una riga sbagliata di una distinta registrata si rimedia con una distinta nuova, il
[ripensamento](/dbzero/pagamenti/funzioni/fn_ripensa_righe) delle sue righe; una annullata non è
mai esistita.

---

### Si confronta la riga intera

Il confronto è fra la riga prima e dopo, tolte le colonne fuori confronto della tabella
(tecniche e generate,
[script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto)).
Così un salvataggio identico passa, e una colonna nuova della tabella è ferma da sola, senza
che nessuno la aggiunga a un elenco.

---

### ⭐ L'ordine dei trigger

Il trigger si chiama `trg_vendite_contabili_a05_guard_finale_upd`: la fase `a05` è «non si
tocca in questo stato». Parla dopo i lucchetti di colonna (`a03`, che valgono in ogni stato) e
prima dei guard di valore (`a10`).

---

### Codici errore

* `E_CONTABILE_FINALE_IMMUTABILE` — si modifica una distinta chiusa o annullata. La frase
  nomina il codice della distinta e il suo stato.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — sotto uno stato finale nessuna colonna
  cambia.

---

### Note di migrazione

* 2026-12-14 — nasce. Fino ad allora una distinta chiusa o annullata si riscriveva: date,
  totale dichiarato, canale, conferma, `meta`.
* 2026-12-14 — revisione pagamenti, giro 2b: il rimedio a una distinta registrata passa dalla
  distinta di correzione (ritirata) al ripensamento delle righe.

---

{% include-markdown "signature-core.md" %}
