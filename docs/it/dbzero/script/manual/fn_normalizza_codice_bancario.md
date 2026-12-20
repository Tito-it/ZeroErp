## 📘 Documentazione Concettuale – Funzione `script.fn_normalizza_codice_bancario`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — IBAN e BIC, scritti nella forma di confronto
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — i codici di banca e filiale, nella stessa forma
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_conti_bancari_normalize](/dbzero/anagrafiche/funzioni/trgfn_conti_bancari_normalize) — normalizza il conto prima di ogni altro controllo
> * [anagrafiche.trgfn_bank_branches_normalize](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_normalize) — normalizza la filiale
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — l'IBAN unico e normalizzato

---

### 🎯 Scopo Principale

Porta un codice bancario (IBAN, BIC, codice della banca o della filiale) nella sua forma di confronto: senza separatori e
in maiuscolo. È la sede unica della regola, per il database e per il backend.

---

### La forma di confronto

* Si tolgono spazi, trattini, punti e ogni altro carattere che non sia una lettera o una cifra.
* Le lettere vanno in maiuscolo.
* Gli zeri restano: sono parte del codice, non riempitivo.
* Un valore che resta vuoto diventa NULL; NULL resta NULL.

La funzione non giudica il formato (lunghezza, paese, cifre di controllo): lo fanno dopo i guard e i vincoli, sul valore
già normalizzato.

---

### ⭐ Si normalizza prima di tutto il resto

I trigger di normalizzazione del conto e della filiale la chiamano nella prima fase, prima di guard, lucchetti e indici:
unicità e formati giudicano così il valore normalizzato. Chi scrive passa il codice come lo legge, con gli spazi o i
trattini della stampa.

Il backend la usa per cercare un conto a partire da un IBAN digitato, invece di ricopiare la regola.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — IBAN e BIC scritti con separatori e minuscole.

---

{% include-markdown "signature-core.md" %}
