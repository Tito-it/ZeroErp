## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_credenziale_di_altra_persona`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti della credenziale
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la persona e il suo codice fiscale
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_credenziale_stessa_persona](/dbzero/anagrafiche/funzioni/fn_guard_credenziale_stessa_persona) — il guard che la usa per rifiutare
> * [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — la conferma di una domanda d'iscrizione, che la usa per decidere
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale di un'altra persona
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — una persona, una credenziale

---

### 🎯 Scopo Principale

`anagrafiche.fn_credenziale_di_altra_persona` risponde se una credenziale ha una veste su una persona fisica
diversa dalla persona indicata, col soggetto o, quando il soggetto non c'è ancora, col codice fiscale.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso la conferma dell'iscrizione e il guard della credenziale della stessa persona.

---

### Una domanda, due usi

È la regola sola dell'«altra persona». Il guard la usa per rifiutare il riuso di una credenziale; la conferma di
una domanda d'iscrizione la usa per decidere che la domanda non si conferma da sola e passa all'operatore. Non
solleva errori: risponde sì o no.

Il codice fiscale si confronta senza distinguere maiuscole e spazi ai lati, e uno vuoto vale come assente.

---

### Codici errore

Nessuno: risponde vero o falso.

---

### Test

* Nessun test la chiama per nome: la provano, attraverso il guard, `db/pgtap/anagrafiche/test-credenziale-dell-email-v1.sql`
  (7-10: la persona fisica diversa, la ditta individuale col codice della persona, lo straniero senza codice) e
  `db/pgtap/anagrafiche/test-crea-operatore-riusa-credenziale-v1.sql` (17-20: col codice fiscale del soggetto che
  nasce e col soggetto che c'è). Il ramo del soggetto che non è una persona fisica lo prova solo il riuso sulla
  società (test 5-6 del primo file).
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
