## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — la riga che guarda
> * [config.utilities](/dbzero/config/tabelle/utilities) — se l'utility chiede il PDP
>
> Approfondimento funzioni:
>
> * [config.trgfn_utilities_guard_pdp_su_aperta](/dbzero/config/funzioni/trgfn_utilities_guard_pdp_su_aperta) — il guard gemello, nell'altro verso
> * [anagrafiche.fn_utility_aperte_iscrizione](/dbzero/anagrafiche/funzioni/fn_utility_aperte_iscrizione) — le utility aperte che ne risultano
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le utilities aperte all'iscrizione

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp` impedisce a un'azienda di aprire
all'iscrizione un'utility che chiede il PDP: chi si iscrive da sé non ne ha uno, e il suo cliente non potrebbe
nascere.

---

### ⭐ Due guard, uno per verso

La regola «un'utility aperta all'iscrizione non chiede il PDP» si può rompere da due parti, e ognuna ha il suo
guard:

* dalla riga dell'azienda, aprendo un'utility che chiede già il PDP: questo guard;
* dal catalogo, facendo chiedere il PDP a un'utility che qualche azienda tiene aperta:
  `config.trgfn_utilities_guard_pdp_su_aperta`, che vuole prima la chiusura in ogni azienda.

Il guard scatta su ogni scrittura di una riga aperta, alla nascita e alla modifica: anche un'utility gestita da capo
già aperta passa da lui. Una riga chiusa non lo chiama.

Senza questo guard l'errore arriverebbe tardi e a qualcun altro: alla conferma della domanda, quando la creazione
del cliente rifiuterebbe il cliente senza PDP.

---

### Codici errore

* `E_UTILITY_PDP_NON_APRIBILE` — l'utility chiede il PDP; sul campo `aperta_iscrizione`, con la descrizione
  dell'utility.

---

### Test

* `db/pgtap/anagrafiche/test-utility-aperte-iscrizione-v1.sql` (2, 7-10) — i due guard montati, uno per tabella;
  aprire un'utility che chiede il PDP è rifiutato, anche quando l'azienda la gestisce da capo già aperta; un'utility
  aperta non passa a chiedere il PDP, e chiusa ovunque lo può chiedere.

---

### Note di migrazione

* 2026-12-04 — nasce, con la colonna `aperta_iscrizione`.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
