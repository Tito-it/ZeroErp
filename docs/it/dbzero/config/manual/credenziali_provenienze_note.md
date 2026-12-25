## 📘 Documentazione Concettuale – Tabella `config.credenziali_provenienze_note`

> **Ultimo aggiornamento**: 25 dicembre 2026

> 👀 **Vedi anche**
>
> **La madre, e il modello completo:** [config.credenziali](/dbzero/config/tabelle/credenziali)
>
> **La sorella dei fallimenti:** [config.credenziali_provenienze](/dbzero/config/tabelle/credenziali_provenienze)
>
> **La regola:** [script.fn_provenienza_nota](/dbzero/script/funzioni/fn_provenienza_nota)
>
> **Chi la scrive:** [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login)

---

### 🎯 Scopo Principale

Ricorda **da quali macchine una credenziale è già entrata con successo**. Da lì il login non applica
l'attesa crescente: chi prova password da tante macchine diverse rallenta sé stesso, non il titolare
che entra da dove entra sempre.

---

### Il ciclo di una riga

| Momento | Cosa succede |
| --- | --- |
| primo accesso riuscito da una macchina | la riga nasce |
| accessi successivi dalla stessa macchina | la scadenza si sposta in avanti |
| password sbagliata da quella macchina | la riga resta: conta il freno, nella tabella sorella |
| reset della password | la riga **resta** |
| nessun accesso da lì per 30 giorni | la macchina non è più nota, e la riga si cancella |

«Riuscito» vuol dire completo, secondo fattore compreso.

---

### Le scelte

* **La memoria scade.** Un indirizzo passa di mano. Il termine sta nella regola di pulizia della
  tabella, ed è anche la durata dell'esenzione: passata la scadenza la macchina non è più nota, anche
  se la riga non è ancora stata cancellata.
* **Il reset non la tocca.** Sotto attacco il reset è il rimedio del titolare: dimenticare le sue
  macchine lo rimetterebbe ad aspettare prima ancora di rientrare.
* **Una macchina nota non apre niente.** Salta solo l'attesa. Restano il freno dopo pochi errori e il
  blocco dell'amministratore.
* **La scrive solo il login.** L'applicazione può leggerla e basta.

⚠️ Chi prova dalla stessa rete del titolare può capire che il nome esiste: oltre il tetto, un nome
inesistente aspetta e quello del titolare no.

---

### Test

* `db/pgtap/config/test-login-provenienza-nota-v1.sql` — la memoria e l'esenzione, sotto attacco.
* `db/pgtap/config/test-credenziale-login-tempo-v1.sql` — la scadenza.
* `db/pgtap/config/test-credenziali-porta-v1.sql` — l'applicazione non scrive.

{% include-markdown "signature-core.md" %}
