## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_data`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice intero, dai dati
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto con un codice scritto
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Dà i cinque caratteri della data di nascita e del sesso nel codice fiscale italiano, dal settimo all'undicesimo del codice.

---

### La regola

* **Anno**: le ultime due cifre. Il secolo non c'è: chi è nato nel 1925 e chi è nato nel 2025 hanno le stesse.
* **Mese**: una lettera, da gennaio a dicembre `A B C D E H L M P R S T`.
* **Giorno**: due cifre, più quaranta per una donna. Il primo gennaio 1980 è `80A01` per un uomo e `80A41` per una donna.

---

### ⚠️ Il sesso qui non si controlla

Solo `F` aggiunge quaranta. Ogni altro valore, anche assente, lascia il giorno com'è. Lo controlla chi chiama: il calcolo
del codice accetta solo `M` o `F`, mentre il controllo di coerenza chiede apposta la forma senza quaranta, per giudicare
la data e il sesso con due motivi separati.

Senza data rende un valore assente.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — le parti del codice e il loro confronto coi dati.
* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — lo stesso giorno per un uomo e per una donna.

---

{% include-markdown "signature-core.md" %}
