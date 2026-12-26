## 📘 Documentazione Concettuale – Funzione `script.fn_totp_obbligatorio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — l'obbligo imposto alla persona
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) — il segno del profilo privilegiato
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti, col loro soggetto
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo, che resta quando l'obbligo cade
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato) — chi è un privato
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta
> * [script.fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account) — il `SUPER_ADMIN`, in qualunque porta
> * [script.fn_imposta_totp_obbligatorio](/dbzero/script/funzioni/fn_imposta_totp_obbligatorio) — l'amministratore che impone l'obbligo
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — chi deve usare il secondo fattore

---

### 🎯 Scopo Principale

Risponde a una domanda sola: questa persona deve usare il secondo fattore, e perché?

Il backend la chiede al login e a ogni richiesta, quando decide se portare la persona alla configurazione del telefono; il perché serve al frontend per spiegarlo.

Le ragioni sono tre, e basta una:

* `CREDENZIALE` — un amministratore l'ha imposto a questa persona;
* `PROFILO` — la persona ha un profilo segnato come privilegiato, o è `SUPER_ADMIN` (che il segno l'ha sempre);
* `SOGGETTO` — la persona entra per un'azienda: ha una veste `CLIENTE` o `FORNITORE_PORTALE` utilizzabile oggi su un soggetto che non è un privato.

Nessuna delle tre: la risposta è «no», con il motivo vuoto.

---

### Vale per tutte le porte

La persona ha una password sola, e l'obbligo è della credenziale. Per questo la funzione guarda i profili di tutte le vesti, e il `SUPER_ADMIN` anche quando entra dal portale, a differenza di [fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin), che fuori dal gestionale si spegne. Il `SUPER_ADMIN` non è fra i profili che [fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) restituisce (è un bypass, non un profilo di permessi): la funzione lo chiede a [fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account).

---

### ⛔ L'ordine delle ragioni non si cambia

Se valgono più ragioni, il motivo è la prima nell'ordine `CREDENZIALE`, `PROFILO`, `SOGGETTO`. `CREDENZIALE` è la sola che l'amministratore spegne dalla credenziale, e il backend conta sul fatto che vinca.

---

### Chi entra per un'azienda

* È chi ha una veste su una società, un ente o una ditta individuale, e anche su un soggetto **senza natura**: in un controllo d'accesso il dato che manca chiude, non apre.
* Conta la veste **utilizzabile oggi**: in invito, spenta, scaduta, revocata o non ancora iniziata non porta l'obbligo. L'obbligo segue la veste e il soggetto: se un privato diventa ditta individuale nasce, se la veste aziendale si spegne cade. Il telefono già configurato resta.
* Basta **una** veste aziendale: chi ha anche un conto da privato, o lavora nel gestionale, usa il secondo fattore da ogni porta. La veste `OPERATORE` non conta per questa ragione.

---

### La risposta non dipende da chi chiede

La funzione gira coi diritti del proprietario: le vesti sono visibili per azienda, e al login non c'è ancora un contesto. Una persona che non esiste riceve «no»: è una lettura.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non valida.

---

### Test

* `test-totp-obbligo-v1.sql` — le tre ragioni, il loro ordine, il `SUPER_ADMIN` che ha sempre il segno.
* `test-rows-una-riga-token-e-totp-v1.sql` — la funzione dichiara che restituisce una riga.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore, con le ragioni `CREDENZIALE` e `PROFILO` (brief-db-secondo-fattore-totp).
* 2026-12-17 — la terza ragione, `SOGGETTO` (brief-db-secondo-fattore-vesti-aziendali).

---

{% include-markdown "signature-core.md" %}
