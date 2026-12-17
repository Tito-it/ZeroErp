## 📘 Documentazione Concettuale – Funzione `script.fn_totp_obbligatorio()`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> **Le tre fonti:** [config.credenziali](/dbzero/config/tabelle/credenziali) · [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) · [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali), col suo soggetto
>
> **Chi è un privato:** [anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato)
>
> **Quando una veste conta:** [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile)
>
> **Il dispositivo:** [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device)

---

### 🎯 Scopo Principale
(scritta il 29-09-2026)

Risponde a una domanda sola: **questa persona deve usare il secondo fattore, e
perché?** Il backend la chiede al login e a ogni richiesta, quando decide se
portare la persona alla configurazione del telefono; il perché serve al frontend
per spiegarlo.

Le ragioni sono tre, e basta una:

* `CREDENZIALE` — un amministratore l'ha imposto a questa persona;
* `PROFILO` — la persona ha un profilo segnato come privilegiato, o è
  `SUPER_ADMIN` (che il segno l'ha sempre);
* `SOGGETTO` — la persona entra per un'azienda: ha una veste `CLIENTE` o
  `FORNITORE_PORTALE` utilizzabile oggi su un soggetto che non è un privato.

Nessuna delle tre: la risposta è «no» (`false`, motivo vuoto).

---

### Regole

* Vale **per tutte le porte**: la persona ha una password sola. Per questo guarda i profili di tutte le vesti, e il `SUPER_ADMIN` anche quando entra dal portale — a differenza di [fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin), che fuori dal gestionale si spegne.
* Il `SUPER_ADMIN` non è fra i profili che [fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) restituisce (è un bypass, non un profilo di permessi): lo chiede a [fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account).
* Se valgono più ragioni, il motivo è la prima nell'ordine `CREDENZIALE`, `PROFILO`, `SOGGETTO`. ⛔ L'ordine non si cambia: `CREDENZIALE` è la sola che l'amministratore spegne dalla credenziale, e il backend conta sul fatto che vinca.
* **Chi entra per un'azienda** è chi ha una veste su una società, un ente o una **ditta individuale**. Anche su un soggetto **senza natura**: in un controllo d'accesso il dato che manca chiude, non apre.
* Conta la veste **utilizzabile oggi**: in invito, spenta, scaduta, revocata o non ancora iniziata non porta l'obbligo. L'obbligo segue la veste e il soggetto: se un privato diventa ditta individuale nasce, se la veste aziendale si spegne cade. Il telefono già configurato resta.
* Basta **una** veste aziendale: chi ha anche un conto da privato, o lavora nel gestionale, usa il secondo fattore da ogni porta. La veste `OPERATORE` non conta per questa ragione.
* Una persona che non esiste riceve «no»: è una lettura.
* Gira con i diritti del proprietario: le vesti sono visibili per azienda, e la risposta non deve dipendere da che cosa vede chi la chiede (al login non c'è ancora un contesto).

---

### Storia

* 2026-09-29 — nasce (`20260929-13`). Brief: brief-db-secondo-fattore-totp.
* 2026-12-17 — la terza ragione, `SOGGETTO` (`20261217-29`). Brief: brief-db-secondo-fattore-vesti-aziendali.

{% include-markdown "signature-core.md" %}
