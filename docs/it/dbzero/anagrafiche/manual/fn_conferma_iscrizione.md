## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_conferma_iscrizione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda che conferma
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il token che consuma
>
> Approfondimento funzioni:
>
> * [config.fn_consuma_token](/dbzero/config/funzioni/fn_consuma_token) — il consumo del token
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la madre che decide e crea
> * [anagrafiche.fn_iscrizione_del_token](/dbzero/anagrafiche/funzioni/fn_iscrizione_del_token) — la lettura del token che la precede
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'iscrizione da sé del cliente
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — i token monouso

---

### 🎯 Scopo Principale

`anagrafiche.fn_conferma_iscrizione` è il verbo anonimo del link della mail d'iscrizione: consuma il token della
domanda e ne applica la conferma, nella stessa transazione. Rende lo stato a cui la domanda è arrivata e, se è
confermata, la credenziale e la veste.

---

### Il verbo consuma, la madre decide

Il verbo fa solo ciò che è del link: controlla che nessuno sia in sessione, consuma il token di tipo `ISCRIZIONE` e
passa la domanda alla madre della conferma, con l'hash della password che il backend ha già cifrato. Tutto il resto
(la decisione, che cosa nasce, la password che serve) lo dice la madre, coi suoi codici.

Rende `CONFERMATA`, `RICHIESTA` (la domanda è passata all'operatore) o `RIFIUTATA` (la veste era revocata). La
credenziale e la veste le rende solo per una domanda confermata; negli altri esiti sono vuote.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — un utente in sessione.
* `E_TOKEN` — il token non vale, per qualunque ragione: la stessa risposta.
* I codici della madre, fra cui `E_ISCRIZIONE_PASSWORD_MANCANTE`.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (13-18, 21, 27, 31-34, 43) — senza password il rifiuto, e il
  token resta da usare; la conferma di un soggetto nuovo; lo stesso token di nuovo; gli esiti che passano
  all'operatore o chiudono; domanda e conferma nella stessa transazione.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (4, 6-9, 11) — il privato estero, il token scaduto che
  lascia la domanda in attesa, il privato già cliente, la società.
* `db/pgtap/anagrafiche/test-iscrizione-conferme-insieme-v1.sql` (2-6) — due conferme dello stesso codice fiscale,
  una dopo l'altra e insieme.

---

### Note di migrazione

* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
