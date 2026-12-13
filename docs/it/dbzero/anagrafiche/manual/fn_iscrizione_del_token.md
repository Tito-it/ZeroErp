## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_iscrizione_del_token`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il token che legge senza consumarlo
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda del token
>
> Approfondimento funzioni:
>
> * [config.fn_leggi_token](/dbzero/config/funzioni/fn_leggi_token) — la lettura del token, con la condizione del consumo
> * [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — la decisione che anticipa
> * [anagrafiche.fn_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_conferma_iscrizione) — la conferma che viene dopo
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il link della domanda

---

### 🎯 Scopo Principale

`anagrafiche.fn_iscrizione_del_token` è la lettura anonima del token di una domanda d'iscrizione, senza consumarlo:
risponde se la pagina di conferma deve chiedere la password.

---

### La password serve solo a una credenziale nuova

Risponde sì quando la conferma creerà la credenziale dell'email: l'esito sarebbe `NUOVO` o `AGGANCIA`, e l'email
non ha una credenziale. Una domanda che passerà all'operatore, o che si chiuderà, non la chiede: lì la password non
si usa. È un suggerimento alla pagina; la conferma rilegge la decisione sotto il suo lucchetto.

---

### Il token che non vale ha una risposta sola

Un token scaduto, già usato, inesistente, di un altro tipo, o di una domanda che non è più in attesa, risponde
`E_TOKEN`: la pagina non distingue i casi, e chi prova un token non impara niente.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — un utente in sessione.
* `E_TOKEN` — il token non vale, o la sua domanda non è in attesa.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (12) — il token di una domanda nuova chiede la password; un token
  che non c'è risponde `E_TOKEN`.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (5) — il token scaduto risponde `E_TOKEN`.

---

### Note di migrazione

* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
