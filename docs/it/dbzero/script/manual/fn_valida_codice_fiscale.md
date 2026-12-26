## 📘 Documentazione Concettuale – Funzione `script.fn_valida_codice_fiscale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il codice fiscale della persona
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_controllo](/dbzero/script/funzioni/fn_codice_fiscale_controllo) — il carattere di controllo, la sede unica dell'algoritmo
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — la coerenza del codice coi dati della persona
> * [script.fn_validate_cf_piva_it](/dbzero/script/funzioni/fn_validate_cf_piva_it) — la validazione di codice fiscale e partita IVA italiani
> * [script.fn_valida_partita_iva](/dbzero/script/funzioni/fn_valida_partita_iva) — la gemella per la partita IVA
> * [anagrafiche.trgfn_soggetti_valida_cf_piva_dispatch](/dbzero/anagrafiche/funzioni/trgfn_soggetti_valida_cf_piva_dispatch) — il trigger che valida il soggetto
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il codice fiscale della persona e il codice proposto

---

### 🎯 Scopo Principale

Risponde a una domanda: il codice fiscale italiano di una persona è formalmente valido? Rende vero o falso,
mai un errore.

La chiama [`script.fn_validate_cf_piva_it`](/dbzero/script/funzioni/fn_validate_cf_piva_it) quando la natura del
soggetto ha il formato `ALFANUM_16`.

---

### Logica Operativa

1. **La forma.** Sedici caratteri, solo lettere `A-Z` o cifre `0-9`; le minuscole sono ammesse e si
   confrontano in maiuscolo. Un codice `NULL` o di un'altra forma: `false`.
2. **Il carattere di controllo.** Il sedicesimo carattere dev'essere quello che
   [`script.fn_codice_fiscale_controllo`](/dbzero/script/funzioni/fn_codice_fiscale_controllo) calcola dai
   primi quindici.

Vale anche per un codice **omocodico**, in cui alcune cifre sono scritte come lettere per distinguere
due persone con gli stessi dati.

---

### Che cosa non fa

* **Non calcola il carattere di controllo da sé**: lo chiede alla funzione che ne è la sede unica, la stessa
  che usano il calcolo del codice proposto (`script.fn_codice_fiscale_calcolato`) e la fixture dei pgTAP
  (`dbops.fn_pgtap_cf_libero`).
* **Non giudica la coerenza coi dati della persona** (cognome, nome, data e comune di nascita, sesso): la
  giudica [`script.fn_check_codice_fiscale_coerente`](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente).

---

### ⚠️ Che cosa oggi non copre

* «Formalmente valido» vuol dire sedici lettere o cifre e il carattere di controllo giusto, non la struttura
  per posizione. Un codice con lettere dove vanno le cifre di anno, giorno e comune (fuori dalle lettere
  dell'omocodia), o con una cifra al posto della lettera del mese, è valido se il controllo torna. La coerenza
  coi dati lo ferma solo quando la data o il comune di nascita sono scritti, e sul soggetto sono facoltativi.

---

### Test

* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — il carattere di controllo, anche su un corpo
  omocodico, e la validazione dei codici calcolati.
* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — la volatilità delle funzioni del codice fiscale.

---

### Note di migrazione

* 2026-12-09 — il carattere di controllo si calcola in `script.fn_codice_fiscale_controllo`; la variabile del
  codice porta il tipo di `anagrafiche.soggetti.codice_fiscale`. Stesso esito di prima.

---

{% include-markdown "signature-core.md" %}
