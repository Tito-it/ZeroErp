## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_guard_anno`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — dove è montato
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro su cui la distinta è numerata
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_anno_registro](/dbzero/vendite/funzioni/fn_get_anno_registro) — l'anno di una data, la stessa sede che usa il registro
> * [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) — il numeratore, che assegna codice, registro e anno alla nascita
> * [pagamenti.fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) — il verbo che corregge la data contabile della bozza
>
> Guide:
>
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — il meccanismo dei registri

---

### 🎯 Scopo Principale

La data contabile di una distinta resta nell'anno del suo numero di registro. Il guard scatta
quando cambia la data contabile e rifiuta una data che cade in un altro anno.

---

### ⭐ Perché l'anno è fermo

Il codice della distinta (`DIS-<sigla>-<anno>-<numero>`) lo assegna alla nascita il registro
dell'azienda, sull'anno della data contabile; registro e anno sono fermi, li tengono i
lucchetti di colonna. In bozza la data contabile si corregge, ma non fuori dal suo anno: un
codice di un anno su una distinta dell'anno dopo starebbe nel registro sbagliato, con un buco
in un sezionale e un numero fuori sequenza nell'altro.

Chi ha sbagliato anno annulla la bozza e ne apre una nuova nell'anno giusto.

L'anno di una data si legge da
[vendite.fn_get_anno_registro](/dbzero/vendite/funzioni/fn_get_anno_registro), la stessa sede
che il registro usa alla nascita.

---

### Quando non giudica

* una distinta **senza anno** (un codice fornito a mano prima del registro, o il pregresso)
  non ha niente con cui confrontare;
* un aggiornamento che non cambia la data contabile passa.

Il trigger si chiama `trg_vendite_contabili_a10_guard_anno_upd` e scatta su `UPDATE OF
data_contabile`: nessun altro trigger `BEFORE` scrive la colonna.

---

### Codici errore

* `E_CONTABILE_ANNO_IMMUTABILE` — la data contabile nuova cade in un anno diverso da quello
  del registro. Il campo è `data_contabile`; la frase nomina il codice della distinta e
  l'anno.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — la data contabile spostata in un altro
  anno dal verbo di modifica.

---

### Note di migrazione

* 2026-12-14 — nasce, quando la testata si modifica dal verbo e l'anno del registro diventa
  fermo.

---

{% include-markdown "signature-core.md" %}
