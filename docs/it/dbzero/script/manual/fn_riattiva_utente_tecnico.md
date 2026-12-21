## 📘 Documentazione Concettuale – Funzione `script.fn_riattiva_utente_tecnico`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.processi_identita](/dbzero/dbops/tabelle/processi_identita) — il legame fra processo e utente, che si riaccende
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti tecniche, che si riaccendono
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — il perimetro, che non si sposta
>
> Approfondimento viste:
>
> * [dbops.vw_processi_roster](/dbzero/dbops/views/vw_processi_roster) — chi lavora per chi, coi soli tesserini accesi
>
> Approfondimento funzioni:
>
> * [script.fn_crea_utente_tecnico](/dbzero/script/funzioni/fn_crea_utente_tecnico) — la compagna: crea ciò che non c'è
> * [script.fn_applica_crea_utente_tecnico](/dbzero/script/funzioni/fn_applica_crea_utente_tecnico) — la primitiva della creazione
> * [script.fn_processo_ammette_utente_tecnico](/dbzero/script/funzioni/fn_processo_ammette_utente_tecnico) — quale processo può avere un utente tecnico
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — toglie il segno della revoca prima di riaccendere
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il permesso
>
> Guide:
>
> * [I lavori automatici](/guide/processi-automatici-classe-e-identita) — il tesserino di un processo, e come si spegne
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca di una veste

---

### 🎯 Scopo Principale

Riaccende l'utente tecnico di un processo per un'azienda, quando esiste ed è spento: il gesto con cui
l'amministratore rimette al lavoro un processo fermo. Non crea niente: quello lo fa
`script.fn_crea_utente_tecnico`.

---

### ⭐ Perché esiste: l'utente tecnico non si rifà

Lo username di un utente tecnico è fisso (`processo@azienda`, col codice salvato dell'azienda), e in
`django.auth_user` è unico senza condizioni. Spegnere il legame fra processo e utente, che è il modo di fermare un
processo, non libera lo username: la creazione, che trova lo username già usato, si ferma e manda qui. Senza questo
verbo un processo fermato non tornerebbe più al lavoro.

---

### Che cosa riaccende

Lo stesso utente, con lo stesso id, per la coppia (processo, azienda). Riaccende **insieme** tre livelli, perché
basta che uno resti spento a fermare il processo, e riaccenderne uno solo lascerebbe l'utente fermo in un modo che
non si vede:

* l'utente Django (`is_active`);
* le sue vesti tecniche (`identita_digitali.attivo`);
* il legame con quel processo (`dbops.processi_identita.attivo`).

Se una veste tecnica porta il segno della revoca, lo toglie prima con `anagrafiche.fn_togli_revoca_veste`: col
segno, la tabella rifiuterebbe l'accensione.

Il ruolo del soggetto non ha un interruttore, e non si riaccende. Il soggetto dell'utente tecnico conta per dire
se la veste è utilizzabile (`script.fn_veste_utilizzabile`), ma non si spegne finché ha il ruolo `PROC_AUTO`, che
è acceso finché esiste: la funzione non lo tocca.

---

### ⛔ Il perimetro non si sposta

Il perimetro di un utente è una riga sola, e la sua azienda non cambia. Se l'utente trovato ha un'altra azienda, o
nessuna, la funzione si ferma invece di riaccenderlo: lo farebbe lavorare per l'azienda sbagliata, in silenzio.

Non ricostruisce nemmeno gli altri pezzi: non crea soggetti, non scrive il perimetro, non assegna profili. Se manca
la veste tecnica o il legame con quel processo si ferma prima di scrivere, invece di rispondere «fatto» su un utente che
resterebbe fermo.

---

### Solo un processo che può averne uno

La domanda è la stessa della creazione, letta dalla stessa sede (`script.fn_processo_ammette_utente_tecnico`): processo
non ritirato, di classe `DOMINIO`, su un canale che nessuna persona accoda. Un processo ritirato, o passato sul canale
`CODA`, non riaccende il suo utente.

---

### Il permesso

È un gesto dell'amministratore, perché toglie anche la revoca: chiede il `SUPER_ADMIN` all'utente di sessione
(`script.fn_guard_super_admin`). Vale anche per la sessione del migratore: un seed può creare un utente tecnico, ma
non riaccenderlo, perché una revoca la toglie una persona.

È `SECURITY DEFINER` col `search_path` fissato, perché l'applicazione non scrive le vesti direttamente.

---

### Codici errore

* `E_PERMESSO_NEGATO` — l'utente di sessione non è `SUPER_ADMIN`, o non c'è.
* `E_PROCESSO_NON_TROVATO` — il processo non esiste.
* `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` — il processo esiste ma è ritirato, non è di classe `DOMINIO` o non è su un
  canale ammesso.
* `E_UTENTE_TECNICO_EMITTENTE_NON_VALIDO` — l'azienda non esiste o è spenta.
* `E_UTENTE_TECNICO_NON_TROVATO` — non c'è un utente con quello username, oppure c'è ma il suo perimetro è
  un'altra azienda o manca, oppure gli mancano la veste tecnica o il legame con quel processo.

---

### Test

* `db/pgtap/script/test-fn-riattiva-utente-tecnico.sql` — la creazione che trova lo username spento si ferma
  parlando; la riattivazione restituisce lo stesso utente e riaccende i tre livelli; ciò che non esiste non si
  riattiva; senza `SUPER_ADMIN` si rifiuta e non tocca niente; un utente tecnico revocato perde il segno e torna
  acceso; un processo ritirato non si riattiva; senza il legame o senza la veste tecnica si ferma.

---

### Note di migrazione

* 2026-11-25 — il permesso passa a DB: prima lo chiedeva solo l'endpoint.
* 2026-12-21 — chiede l'eleggibilità del processo, e si ferma se manca un pezzo dell'utente.

---

{% include-markdown "signature-core.md" %}
