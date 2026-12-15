## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_riuso_credenziale_confermato`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_credenziale_per_email](/dbzero/script/funzioni/fn_get_credenziale_per_email) — username e vesti, come li vede il dialogo
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito di una veste, che lo chiama
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — la creazione dell'operatore, che lo chiama
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — chi trova la credenziale
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — una persona, una credenziale
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — il consenso al riuso

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_riuso_credenziale_confermato` è il guard del consenso al riuso: la credenziale dichiarata da
chi crea deve essere quella trovata per l'email, oppure nessuna se l'email è nuova.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso la creazione dell'operatore e il verbo dell'invito della veste.

---

### Il rifiuto porta ciò che serve al dialogo

Quando la dichiarazione non torna, il rifiuto mette nel contesto la credenziale trovata, il suo username e le sue
vesti, e la dichiarazione ricevuta: il pannello ci costruisce il dialogo di conferma senza un'altra lettura, e il
messaggio nomina lo username. Le vesti le legge `script.fn_get_credenziale_per_email`, la stessa lettura del
dialogo del backend, e non il guard per conto suo.

Il controllo va in tutti e due i versi: un consenso dichiarato su un'email che non ha credenziale ferma come un
consenso mancante su una che ce l'ha.

---

### Codici errore

* `E_CREDENZIALE_DA_CONFERMARE` — la dichiarazione non è la credenziale trovata; campo `email`.

---

### Test

* `db/pgtap/script/test-fn-get-credenziale-per-email-v1.sql` (8, 9) — il rifiuto nomina lo username della lettura
  comune; il guard la chiama e non compone le vesti da sé, e l'operatore e l'invito chiamano il guard.
* `db/pgtap/anagrafiche/test-crea-operatore-riusa-credenziale-v1.sql` (14-16) — il riuso senza consenso, lo
  username nel messaggio, il consenso che dichiara un'altra credenziale.
* `db/pgtap/anagrafiche/test-credenziale-dell-email-v1.sql` (5, 6, 10) — l'invito senza e col consenso.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
