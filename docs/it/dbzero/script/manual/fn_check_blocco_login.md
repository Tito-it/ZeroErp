## 📘 Documentazione Concettuale – Funzione `script.fn_check_blocco_login`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — blocco dell'amministratore e fallimenti di fila della credenziale
> * [config.credenziali_provenienze](/dbzero/config/tabelle/credenziali_provenienze) — il freno della credenziale per macchina
> * [config.nomi_tentati](/dbzero/config/tabelle/nomi_tentati) — lo stesso conto per un nome che non esiste
>
> Approfondimento funzioni:
>
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — la gemella, dopo la password
> * [script.fn_login_parametri](/dbzero/script/funzioni/fn_login_parametri) — tetto e attese
> * [script.fn_login_attesa_secondi](/dbzero/script/funzioni/fn_login_attesa_secondi) — quanto aspettare dopo N errori di fila
> * [script.fn_provenienza_nota](/dbzero/script/funzioni/fn_provenienza_nota) — la credenziale è già entrata da questa macchina?
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — il login e la credenziale

---

### 🎯 Scopo Principale

Dice se un nome può provare ad entrare da una certa macchina. Il backend la chiama prima di verificare la password: se risponde con un errore, la password non viene guardata e il tentativo non conta.

Riceve la credenziale (vuota se il nome non ne trova nessuna), l'**impronta del nome tentato** e la **provenienza**
(l'indirizzo IP di chi chiama). Non guarda da quale porta si entra (gestionale, portale, shop): la password è una sola.
L'impronta la calcola il backend: il nome in chiaro non arriva mai al database.

---

### ⭐ Vale anche per un nome che non esiste

Quando la credenziale è vuota, il freno e l'attesa si contano sul nome tentato (`config.nomi_tentati`), con gli stessi
codici e le stesse frasi: chi prova non capisce se il nome esiste. Il blocco dell'amministratore esiste solo per le
credenziali: la sua frase rivela che il nome c'è, ed è accettato perché al titolare serve sapere a chi rivolgersi.

---

### Che cosa controlla, in quest'ordine

Il primo che scatta vince:

| # | Controllo | Esito |
| --- | --- | --- |
| 1 | la credenziale è **bloccata dall'amministratore** | `E_CREDENZIALE_BLOCCATA`; il blocco non scade |
| 2 | **questa macchina** è frenata per troppi errori | `E_UTENTE_BLOCCATO`, con i minuti che restano nel messaggio. Se il freno è già scaduto, la macchina riparte da zero e il controllo passa |
| 3 | troppi errori di fila e l'**attesa** non è finita, da qualunque macchina | `E_LOGIN_ATTESA`, con i secondi che restano. Non si applica da una macchina da cui la credenziale è già entrata di recente |

Un nome che non ha mai sbagliato non ha una riga: passa subito.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — provenienza mancante, impronta mancante o non di 32 byte, credenziale non positiva: è
  un errore di chi chiama.
* `E_CREDENZIALE_BLOCCATA`, `E_UTENTE_BLOCCATO`, `E_LOGIN_ATTESA` — i tre controlli qui sopra.

---

### Test

* `test-credenziale-login-v1.sql` — freno sulla coppia, attesa crescente, azzeramento.
* `test-login-provenienza-nota-v1.sql` — sotto attacco il titolare non aspetta da dove è già entrato.
* `test-credenziale-login-tempo-v1.sql` — freno scaduto e attesa trascorsa.
* `test-login-nome-inesistente-v1.sql` — la risposta non dice se il nome esiste.
* `test-credenziale-blocco-admin-v1.sql` — il blocco dell'amministratore.

---

### Note di migrazione

* 2026-09-25 — lo stato passa dalla veste `OPERATORE` di `identita_digitali` alla credenziale: prima chi aveva solo il
  portale o lo shop non veniva mai frenato. Arrivano la provenienza, il blocco dell'amministratore e l'attesa crescente.
* 2026-09-25 — il messaggio del freno porta i minuti che restano: prima diceva «Account temporaneamente bloccato», ma il
  freno riguarda la sola postazione.
* 2026-09-25 — vale anche per un nome che non esiste, per impronta.
* 2026-12-25 — l'attesa non si applica da una macchina già nota: prima chi sbagliava apposta faceva aspettare il titolare.

---

{% include-markdown "signature-core.md" %}
