## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_nome`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_cognome](/dbzero/script/funzioni/fn_codice_fiscale_cognome) — la parte del cognome
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice intero, dai dati
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto con un codice scritto
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Dà i tre caratteri del nome nel codice fiscale italiano, dal quarto al sesto del codice.

---

### La regola non è quella del cognome

Se il nome ha **quattro consonanti o più** si prendono la prima, la terza e la quarta: la seconda si salta. «Gianfranco»
dà `GFR`. Altrimenti vale la regola del cognome: consonanti, poi vocali, poi `X` fino a tre. «Mario» dà `MRA`.

È la ragione per cui cognome e nome hanno due funzioni: scambiarle darebbe un codice sbagliato solo per alcuni nomi.

Le lettere si preparano allo stesso modo: senza accenti, apostrofi, spazi e segni. Un nome doppio si legge come una
parola sola.

---

### Senza lettere non c'è risposta

Un nome assente, vuoto o senza lettere rende un valore assente. Il calcolo lo rifiuta, il controllo di coerenza non
giudica quella parte.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — le parti del codice e il loro confronto coi dati.

---

{% include-markdown "signature-core.md" %}
