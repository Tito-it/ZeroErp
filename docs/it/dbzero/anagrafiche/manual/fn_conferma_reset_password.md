## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_conferma_reset_password`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link che consuma
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — tentativi, blocco e cambio obbligatorio
>
> Approfondimento funzioni:
>
> * [config.fn_consuma_token](/dbzero/config/funzioni/fn_consuma_token) — il consumo, in un punto solo
> * [script.fn_imposta_deve_cambiare_password](/dbzero/script/funzioni/fn_imposta_deve_cambiare_password) — spegne l'obbligo di cambiarla
> * [script.fn_azzera_tentativi_credenziale](/dbzero/script/funzioni/fn_azzera_tentativi_credenziale) — azzera tentativi e freni
> * [anagrafiche.fn_reset_del_token](/dbzero/anagrafiche/funzioni/fn_reset_del_token) — la lettura del link, prima
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — il reset della password dimenticata
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i verbi senza guard dei link anonimi

---

### 🎯 Scopo Principale

`anagrafiche.fn_conferma_reset_password` è il verbo del link di reset: consuma il token, scrive la password nuova
della sua credenziale, spegne l'obbligo di cambiarla e azzera i tentativi falliti. Rende la credenziale.

---

### La password arriva cifrata

Il verbo non vede la password in chiaro: la cifra il backend, che l'ha già giudicata. Il database controlla solo
che non sia vuota, e la scrive. Il controllo viene prima del link: una password mancante non brucia il link.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la password cifrata manca; il link vale ancora.
* `E_TOKEN` — il link non vale, o la sua credenziale è spenta; il consumo si annulla e la password resta.

---

### Test

* `db/pgtap/config/test-token-verbi-v1.sql` (8-11, 26) — la conferma rende la credenziale, scrive la password, spegne
  l'obbligo e azzera i tentativi; il link usato; la password vuota lascia il link valido; la credenziale spenta dopo
  l'emissione lascia la password com'era; il lucchetto sulla credenziale prima del link.
* `db/pgtap/config/test-credenziale-login-v1.sql` (13) — un reset completo, dalla richiesta alla conferma, toglie i
  freni di tutte le provenienze.

---

{% include-markdown "it/dbzero/anagrafiche/_reset-password.md" %}

---

{% include-markdown "signature-core.md" %}
