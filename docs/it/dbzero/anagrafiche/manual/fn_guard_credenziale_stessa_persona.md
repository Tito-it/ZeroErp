## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_credenziale_stessa_persona`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_credenziale_di_altra_persona](/dbzero/anagrafiche/funzioni/fn_credenziale_di_altra_persona) — la regola
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito di una veste, che lo chiama
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — la creazione dell'operatore, che lo chiama
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale di un'altra persona
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — una persona, una credenziale

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_credenziale_stessa_persona` ferma il riuso di una credenziale che ha una veste su un'altra
persona fisica: l'email indicata è sbagliata.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso la creazione dell'operatore e il verbo dell'invito della veste.

---

### Il guard e la regola

Il guard non ha una regola sua: chiede ad `anagrafiche.fn_credenziale_di_altra_persona` e, se la risposta è sì,
rifiuta sul campo `email`, con l'email nel messaggio. Chi lo chiama passa il proprio nome, che il log registra
come origine del rifiuto. Lo chiamano la creazione dell'operatore e l'invito di una veste, solo quando la
credenziale dell'email c'era già, e prima del consenso: un'altra persona non si conferma.

---

### Codici errore

* `E_CREDENZIALE_ALTRA_PERSONA` — la credenziale ha una veste su un'altra persona fisica.

---

### Test

* Nessun test lo chiama per nome: lo provano attraverso i verbi `db/pgtap/anagrafiche/test-credenziale-dell-email-v1.sql`
  (7, 9: l'invito su un'altra persona, anche col consenso) e `db/pgtap/anagrafiche/test-crea-operatore-riusa-credenziale-v1.sql`
  (17, 18: l'operatore con un altro codice fiscale o un altro soggetto).
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
