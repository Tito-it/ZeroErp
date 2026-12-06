## Documentazione Concettuale -- Tabella `config.token_monouso`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> Vedi anche
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'invito, il reset della password, i token monouso
> * [Framework di automazione DB §4.5](/guide/automazione-db) — la scadenza delle righe (CLEANUP)
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda d'iscrizione, che ha il suo token di conferma

---

### 🎯 Scopo Principale

La tabella `config.token_monouso` è la **sede unica dei token monouso**: un link sicuro, con una scadenza,
che vale una volta sola. La usano l'invito di una veste, il reset della password e la conferma di una
domanda d'iscrizione.

---

### Sicurezza: solo l'hash

Il token in chiaro **non si salva e non passa per il database**. Lo genera il backend (32 byte casuali,
64 caratteri esadecimali), ne calcola l'hash SHA-256 e manda il token in chiaro per email. Il database
riceve e confronta solo l'hash (`token_hash`, unico). Un accesso al database (backup, dump) non espone
token validi.

---

### Di chi è un token

Un token è di **una credenziale** (`auth_user_id`) **oppure** di **una domanda d'iscrizione**
(`iscrizione_id`), mai di tutte e due: chi si iscrive non ha ancora una credenziale. Lo dice il
vincolo `chk_token_monouso_di_chi`.

Il token dell'invito porta anche **la veste** che il link accende (`identita_id`). Una chiave esterna
composita la vuole della credenziale del token.

Un token cade con chi lo possiede: con la credenziale, con la veste, con la domanda.

⚠️ **Il ponte col backend.** Il backend scrive ancora la veste dell'invito in `meta.identita_id`. Un
trigger la copia nella colonna, e un vincolo tiene uguali i due valori. Il ponte si ritira quando il
backend scrive la colonna.

---

### Il consumo

Un token si consuma in un punto solo,
[config.fn_consuma_token](/dbzero/config/funzioni/fn_consuma_token): per hash e tipi ammessi, il token
non usato e non scaduto si segna usato in un'istruzione sola. Se due richieste lo consumano insieme,
una sola vince. Il token che non vale (scaduto, usato, inesistente, di un altro tipo) dà la stessa
risposta, `E_TOKEN`, senza dire quale dei casi.

L'app non la esegue: la chiamano i verbi, che fanno anche ciò che il token promette.
[anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) consuma il
token dell'invito e accende la sua veste. La conferma della domanda d'iscrizione arriverà allo stesso
modo.

---

### Ciclo di vita

```text
Creazione  → il token vale (utilizzato = false), cleanup_at = scadenza + 30 giorni
  → consumato o invalidato → utilizzato = true, utilizzato_at (e ip_utilizzo se consumato)
  → scaduto                → non vale più
  → cleanup_at passato     → il purge delle automazioni cancella la riga
```

La scadenza della riga la scrive un trigger alla nascita, dalla regola `CLEANUP_AT` della tabella (30
giorni dalla scadenza del token). Un token usato si conserva fino a 30 giorni dopo la sua scadenza.

---

### Tipi

| tipo                        | Di chi        | Uso                                             |
| --------------------------- | ------------- | ----------------------------------------------- |
| `INVITO_OPERATORE`          | credenziale   | invito dell'operatore, primo accesso            |
| `INVITO_PORTALE`            | credenziale   | invito di una veste del portale, primo accesso  |
| `ATTIVAZIONE_*_CROSS`       | credenziale   | invito di una veste a chi ha già una password   |
| `RESET_PASSWORD`            | credenziale   | reset della password dimenticata                |
| conferma della domanda      | domanda       | la conferma dell'email di chi si iscrive        |

Il tipo è testo libero: lo sceglie chi scrive il token, e chi lo consuma dice quali tipi accetta.

---

### Invalidazione

Un invito nuovo invalida i token pendenti della stessa veste, un reset quelli dello stesso tipo e
della stessa credenziale: li segna usati senza consumarli. Oggi lo fa il backend, nella transazione
in cui scrive il token nuovo.
