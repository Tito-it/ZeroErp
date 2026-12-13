## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_segna_invito_inviato`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — `invito_inviato_at`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — il permesso sulla veste
> * [script.fn_stato_veste](/dbzero/script/funzioni/fn_stato_veste) — chi legge il segno
> * [anagrafiche.fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) — il link di cui si segna la mail
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — lo stato della veste

---

### 🎯 Scopo Principale

`anagrafiche.fn_segna_invito_inviato` segna sulla veste che la mail dell'invito è partita (`invito_inviato_at`,
il momento della chiamata) e rende il momento scritto.

---

### Dopo l'invio, col permesso di chi invita

Il database emette il link ma non spedisce la mail: la spedisce il backend, e dopo l'invio lo dice qui. Il gesto è
dell'amministratore che ha invitato, e chiede lo stesso permesso della revoca, sul tipo e sull'azienda della veste.
Scrive solo il momento: lo stato acceso o spento e il segno della revoca restano com'erano.

Il segno distingue, nello stato della veste, l'invito pendente con la mail partita (`PENDING`) da quello la cui
mail non è partita (`NON_SPEDITO`).

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE` — dal guard del permesso, anche senza utente in sessione.
* `E_VESTE_NON_TROVATA` — la veste non c'è.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'id manca o non è positivo.

---

### Test

* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` (11-15) — senza permesso o senza utente non si
  segna; col livello sui clienti si segna e la veste resta spenta; la veste dell'operatore chiede il SUPER_ADMIN;
  gli argomenti.
* `db/pgtap/anagrafiche/test-veste-guard-per-azienda-v1.sql` (3, 4) — l'operatore di un'azienda non segna la veste
  sull'altra.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
