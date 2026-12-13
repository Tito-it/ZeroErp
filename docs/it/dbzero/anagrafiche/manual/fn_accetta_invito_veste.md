## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_accetta_invito_veste`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste che si accende
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link che si consuma
>
> Approfondimento funzioni:
>
> * [config.fn_consuma_token](/dbzero/config/funzioni/fn_consuma_token) — il consumo, in un punto solo
> * [anagrafiche.fn_accendi_veste](/dbzero/anagrafiche/funzioni/fn_accendi_veste) — l'accensione, riservata
> * [anagrafiche.fn_invito_del_token](/dbzero/anagrafiche/funzioni/fn_invito_del_token) — la lettura del link, prima
> * [anagrafiche.trgfn_identita_digitali_guard_revoca](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca) — la veste revocata non si accende
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i verbi senza guard dei link anonimi
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'invito e l'attivazione

---

### 🎯 Scopo Principale

`anagrafiche.fn_accetta_invito_veste` è il verbo del link dell'invito: consuma il token e accende la veste per cui
è stato emesso, nella stessa transazione. Rende la credenziale, la veste e il tipo del token.

---

### Il permesso è il token

Chi apre il link non ha una sessione, e il verbo non chiede permessi: credenziale e veste le dice il token, non chi
chiama. La porta passa i tipi di token e le vesti che accetta, così un link dell'area clienti non accende una veste
dell'operatore. Ogni caso in cui il link non porta a una veste da accendere ha la stessa risposta, `E_TOKEN`, e il
token resta da usare.

La scelta della password, quando la credenziale non ne ha una, resta al backend, nella stessa transazione: se viene
rifiutata, la veste non si accende e il link non si consuma.

---

### Codici errore

* `E_TOKEN` — il token non vale, non porta una veste, o la sua veste non è fra quelle della porta.
* `E_VESTE_REVOCATA` — dal guard della tabella: la veste è sulla quaterna di una veste revocata.

---

### Test

* `db/pgtap/config/test-token-sede-unica-v1.sql` (13-15, 18) — accende la veste del token, il secondo uso
  risponde `E_TOKEN`, il token senza veste o con la veste fuori dalla porta lascia il token da usare, la veste
  revocata annulla il consumo.
* `db/pgtap/config/test-token-verbi-v1.sql` — il link dell'operatore e del cliente, prima e dopo la revoca.
* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` (7) — il link accende senza utente in sessione.
* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` (12, 21) — il link di prima della revoca non vale, quello del
  nuovo invito accende.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
