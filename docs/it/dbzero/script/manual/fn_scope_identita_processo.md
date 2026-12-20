## 📘 Documentazione Concettuale – Funzione `script.fn_scope_identita_processo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.processi_identita](/dbzero/dbops/tabelle/processi_identita) — il legame fra un processo e la sua identità tecnica
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il processo, che deve essere vivo
>
> Approfondimento viste:
>
> * [dbops.vw_processi_roster](/dbzero/dbops/views/vw_processi_roster) — l'altra domanda: su quale azienda lavora il processo
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «la veste è utilizzabile oggi»
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — il ritiro del processo
> * [script.fn_get_auth_user_stato](/dbzero/script/funzioni/fn_get_auth_user_stato) — l'utente di accesso, letto da una funzione
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — la regola delle mail, che riceve questa risposta
> * [script.fn_scope_coda_lavori_perimetro](/dbzero/script/funzioni/fn_scope_coda_lavori_perimetro) — la regola della coda dei lavori, che riceve questa risposta
>
> Guide:
>
> * [Processi automatici: classe e identità](/guide/processi-automatici-classe-e-identita) — le identità tecniche dei processi

---

### 🎯 Scopo Principale

Dice se un utente è l'identità tecnica viva di un processo. Serve a chi deve decidere se una macchina può leggere
qualcosa: le mail di sistema per chi le spedisce, i lavori di sistema per chi drena la coda.

---

### ⭐ Cinque livelli, tutti necessari

| Livello | Che cosa deve valere |
| --- | --- |
| il legame processo–utente | non è stato spento |
| il processo | è vivo: il suo ritiro non è raggiunto |
| l'identità applicativa | è utilizzabile oggi: accesa, nelle sue date, col soggetto attivo |
| la veste | è `OPERATORE`, quella che le regole di sicurezza riconoscono |
| l'utente di accesso | non è stato revocato |

Spegnerne uno basta a fermare il processo, quindi guardarne uno solo basta a sbagliare: un controllo sul solo legame
lascerebbe leggere un'identità revocata finché qualcuno non spegne anche il legame. Per questo la regola ha una sede
unica, e chi ne ha bisogno la chiede invece di ricopiarla.

---

### ⚠️ Non c'è l'azienda, e non è una dimenticanza

Qui si chiede «chi sei», non «su quale azienda lavori»: quello lo dice `dbops.vw_processi_roster`. Legarli qui
toglierebbe la lettura delle mail e dei lavori di sistema, che un'azienda non ce l'hanno.

---

### Chi la usa

* La policy delle mail spedite: la risposta, per il processo che spedisce le mail, entra nella regola dell'ambito
  (`script.fn_scope_email_ambito_perimetro`). Nel database portare è leggere: senza questa autorizzazione la posta di
  sistema non partirebbe, e nessuno se ne accorgerebbe, perché una coda vuota è identica a «niente da fare». Nelle bozze
  il processo non entra, e la policy passa «no» al suo posto.
* La policy della coda dei lavori: la risposta, per il processo che drena la coda, entra nella regola della coda
  (`script.fn_scope_coda_lavori_perimetro`) e vale solo per i lavori di sistema.
* `script.fn_scope_email_ambito`, la domanda su una mail sola, che calcola da sé questa risposta.

Le policy la chiamano in una sottoquery, una volta per istruzione: la risposta dipende da chi guarda, non dalla riga.

---

### Dettagli che hanno una ragione

* **Con un parametro vuoto risponde «no»**: il controllo non trova niente e la risposta è falsa, non indeterminata.
* **L'utente di accesso si legge da una funzione**, mai da una vista: un collegamento diretto alle tabelle
  dell'autenticazione dentro una vista ha fermato la ricostruzione del database da zero. Se l'utente non c'è più, la
  funzione non dà righe e la risposta è «no».

---

### Test

* `db/pgtap/script/test-fn-scope-identita-processo.sql` — spegne i livelli uno alla volta; il caso dell'identità
  revocata è quello che un controllo sul solo legame non prendeva.
* `db/pgtap/dbops/test-processo-vivo-v1.sql` — fra i lettori dei processi: il ritiro lo decide la regola comune, non
  una copia.
* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — una veste fuori date o col soggetto spento non vale.
* `db/pgtap/rls/test-rls-coda-lavori-perimetro-v1.sql` — il drenatore vede i lavori di sistema.

---

### Note di migrazione

* 2026-09-05 — nasce per togliere dalle policy delle mail un controllo di dieci righe scritto due volte, che guardava
  solo il legame.
* 2026-10-07 — l'identità deve essere utilizzabile oggi, non solo accesa.

---

{% include-markdown "signature-core.md" %}
