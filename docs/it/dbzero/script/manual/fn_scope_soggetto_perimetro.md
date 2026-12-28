## 📘 Documentazione Concettuale – Funzione `script.fn_scope_soggetto_perimetro`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — la tabella la cui policy la usa
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_soggetti_perimetro](/dbzero/script/funzioni/fn_get_identita_soggetti_perimetro) — il perimetro che la policy le passa
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — lo stesso confronto sul conto
>
> Guide:
>
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Il confronto delle policy della veste `CLIENTE` sulle righe che portano un soggetto: il soggetto della riga è fra quelli
che la veste vede?

Non legge niente: confronta un soggetto con un elenco. Un perimetro `NULL` o vuoto e un soggetto mancante rispondono «no»,
mai `NULL`.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (24, 27, 28) — chi vede quali immagini.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — fra le funzioni economiche: non legge tabelle.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — il perimetro si calcola una volta per istruzione.

---

{% include-markdown "signature-core.md" %}
