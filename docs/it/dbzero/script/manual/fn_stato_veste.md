## 📘 Documentazione Concettuale – Funzione `script.fn_stato_veste`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste, col segno della revoca e la data dell'invito spedito
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — i token dell'invito
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la lista «Altri accessi», che la legge
>
> Approfondimento funzioni:
>
> * [config.fn_invito_pendente_della_veste](/dbzero/config/funzioni/fn_invito_pendente_della_veste) — le date dell'invito pendente
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — se oggi la veste apre, che è un'altra domanda
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — stato e utilizzabilità di una veste, la revoca

---

### 🎯 Scopo Principale

Lo stato di una veste, calcolato solo a DB: accesa, revocata, invitata con l'email partita o non partita, oppure
spenta senza inviti. Lo leggono la lista «Altri accessi» e lo stato accessi della scheda di cliente e fornitore.

---

### I cinque stati

| Stato | Quando |
| --- | --- |
| `ATTIVO` | la veste è accesa |
| `REVOCATA` | spenta dall'amministratore (`revocata_at`): non si riaccende col link, anche se un token è ancora in volo, finché un nuovo invito non toglie il segno |
| `PENDING` | spenta, con un invito pendente, e l'email di **quel** token è partita (l'invio è registrato nello stesso istante o dopo l'emissione del token) |
| `NON_SPEDITO` | spenta, con un invito pendente, ma l'email di quel token non è partita |
| `DISATTIVO` | spenta, nessun invito pendente |

Gli stati si leggono in quest'ordine: una veste accesa è `ATTIVO` qualunque cosa dicano gli inviti, una revocata è
`REVOCATA` anche con un token in volo.

Restituisce anche la scadenza del token pendente più lontano (vuota se non ce n'è, valorizzata anche per una veste
`REVOCATA`): la scheda la usa per «scade tra N ore».

---

### L'invito pendente è della veste

Un invito pendente è un token di `config.token_monouso` non usato e non scaduto **della veste**, riconosciuto dalla
sua colonna della veste: cliente e fornitore portale della stessa persona condividono i tipi di token, e la
credenziale non basta a distinguerli. Le due date le dà `config.fn_invito_pendente_della_veste`, che gira come
proprietario e non rende altro del token: l'applicazione non ha bisogno di leggere la tabella dei token.

⚠️ Il tipo del token non si guarda, perché oggi la veste la porta solo il token di un invito. È il punto da
rivedere se un token che non è un invito la porterà.

---

### Che cosa non è

* `NESSUNO` (nessuna veste) non è uno stato di una veste: resta a chi cerca la veste.
* Per un id che non esiste rende zero righe: è la chiave di un `JOIN LATERAL`.
* Gira coi permessi di chi chiede (`SECURITY INVOKER`), e applica la row level security delle vesti: la veste la
  vede chi ha l'azienda nel perimetro.

---

### Test

* `db/pgtap/anagrafiche/test-area-accessi-v1.sql` — gli stati dell'invito (casi 8-10).
* `db/pgtap/config/test-token-sede-unica-v1.sql` — la veste riconosciuta dalla colonna del token (caso 9).
* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` — `REVOCATA` (caso 11).

---

### Note di migrazione

* 2026-10-02 — lo stato passa dal backend al DB, con la regola che il backend applicava. Il backend filtrava anche
  il tipo del token; qui non serve.

---

{% include-markdown "signature-core.md" %}
