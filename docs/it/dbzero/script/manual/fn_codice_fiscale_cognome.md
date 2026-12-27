## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_cognome`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_nome](/dbzero/script/funzioni/fn_codice_fiscale_nome) — la parte del nome, con una regola in più
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice intero, dai dati
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto con un codice scritto
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Dà i tre caratteri del cognome nel codice fiscale italiano, i primi tre del codice.

---

### La regola

Si prendono le consonanti nell'ordine in cui compaiono, poi le vocali, e si tengono i primi tre caratteri. Se le lettere
non bastano si completa con `X`: «Rossi» dà `RSS`, «Fo» dà `FOX`.

Prima si toglie tutto ciò che non è una lettera: gli accenti cadono, e apostrofi, spazi e trattini non contano. Un cognome
doppio si legge come una parola sola.

---

### Senza lettere non c'è risposta

Un cognome assente, vuoto o senza lettere rende un valore assente, mai `XXX`. Chi chiama decide che cosa vuol dire: il
calcolo lo rifiuta, il controllo di coerenza non giudica quella parte.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — le parti del codice e il loro confronto coi dati.

---

{% include-markdown "signature-core.md" %}
