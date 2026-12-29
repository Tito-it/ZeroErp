## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_togli_immagine_soggetto`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — la riga che il verbo cancella
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_immagine_soggetto_modificabile](/dbzero/anagrafiche/funzioni/fn_check_immagine_soggetto_modificabile) — chi può
> * [anagrafiche.fn_imposta_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_imposta_immagine_soggetto) — il verbo che la mette, e la regola sul file nello storage

---

### 🎯 Scopo Principale

`anagrafiche.fn_togli_immagine_soggetto` toglie l'immagine di un soggetto e rende la chiave dello storage del file, che chi chiama cancella dopo il commit.

---

### Togliere due volte non è un errore

Se il soggetto non ha un'immagine il verbo non fa niente e rende una chiave vuota. I controlli su chi agisce valgono
comunque.

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_MODIFICA_RISERVATA_AMMINISTRATORE` — il primo motivo della check, col soggetto come bersaglio.
* `E_SOGGETTO_NOT_FOUND` — il soggetto non esiste.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (31-33).

---

{% include-markdown "signature-core.md" %}
