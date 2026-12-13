## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_applica_conferma_iscrizione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda che chiude
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste `CLIENTE` che crea o accende
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — la decisione, sotto il lucchetto
> * [anagrafiche.fn_crea_soggetto_da_iscrizione](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_da_iscrizione) — il soggetto che non c'è
> * [anagrafiche.fn_iscrizione_cliente_proposto](/dbzero/anagrafiche/funzioni/fn_iscrizione_cliente_proposto) — le condizioni di partenza del cliente
> * [anagrafiche.fn_crea_cliente](/dbzero/anagrafiche/funzioni/fn_crea_cliente) — il cliente sotto l'azienda della domanda
> * [anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo](/dbzero/anagrafiche/funzioni/fn_copia_indirizzo_soggetto_su_ruolo) — la Fatturazione del ruolo cliente
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — la credenziale dell'email
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) · [anagrafiche.fn_accendi_veste](/dbzero/anagrafiche/funzioni/fn_accendi_veste) — la veste
> * [anagrafiche.fn_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_conferma_iscrizione) · [anagrafiche.fn_approva_iscrizione](/dbzero/anagrafiche/funzioni/fn_approva_iscrizione) — i due verbi che la chiamano
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'iscrizione da sé del cliente
> * [Generazione cliente](/guide/generazione-cliente) — la creazione dall'iscrizione da sé
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi di chi si iscrive da sé
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e la veste

---

### 🎯 Scopo Principale

`anagrafiche.fn_applica_conferma_iscrizione` è la madre della conferma di una domanda d'iscrizione: la conferma
col link e l'approvazione dell'operatore passano da lei, che decide sotto un lucchetto e crea il soggetto, il
cliente, la credenziale e la veste. Rende l'esito, il motivo, la credenziale, la veste e se serve l'invito.

---

### Chi è in sessione sceglie la strada

Senza utente in sessione è la conferma, e la domanda dev'essere in attesa; con un operatore è l'approvazione, e la
domanda dev'essere in richiesta. Una conferma su una domanda che non c'è o non è in attesa è una chiamata sbagliata
(`E_SCRIPT_CHIAMATA_NON_VALIDA`): il token l'aveva già detto. Un'approvazione su una domanda non in richiesta è
`E_ISCRIZIONE_NON_IN_RICHIESTA`: qui, sotto il lucchetto della riga, lo stato si giudica davvero, e due operatori
sulla stessa domanda non la decidono due volte.

---

### L'ordine dei lucchetti

Prima la riga della domanda, poi un lucchetto consultivo sulla chiave del soggetto (lo stato e l'identificativo
della domanda), poi la decisione. Così la decisione vede il soggetto che un'altra conferma dello stesso codice ha
appena creato: la seconda conferma aspetta la prima, e non crea un doppione.

---

### Interna

L'applicazione non la esegue: la raggiunge solo dai due verbi, che hanno già controllato il token o il permesso.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — conferma su una domanda che non c'è o non è in attesa.
* `E_ISCRIZIONE_NON_IN_RICHIESTA` — approvazione su una domanda non in richiesta.
* `E_ISCRIZIONE_PASSWORD_MANCANTE` — conferma che crea la credenziale, senza la password.
* I codici della creazione del soggetto, del cliente, della credenziale e della veste.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (2, 13-34) — l'app non la esegue; la conferma di un soggetto
  nuovo, da verificare, cliente sotto l'azienda col conto `PORTALE` e le condizioni dei parametri, veste accesa;
  l'aggancio con l'override dell'azienda e la Fatturazione copiata sul ruolo; la richiesta, l'approvazione con
  credenziale nuova, veste spenta e invito; gli altri esiti.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (7, 8, 13) — il privato già cliente dell'azienda: nessun
  cliente nuovo; il ruolo cliente del soggetto nato riceve la sola Fatturazione.
* `db/pgtap/anagrafiche/test-iscrizione-conferme-insieme-v1.sql` — il lucchetto sulla chiave: la seconda conferma
  trova il soggetto della prima; col lucchetto tenuto da un'altra sessione la conferma aspetta, e il token resta da
  usare.

---

### Note di migrazione

* 2026-12-07 — il ruolo cliente del soggetto nato dalla domanda riceve la Fatturazione dall'indirizzo del soggetto.
* 2026-12-06 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
