## 📘 Documentazione Concettuale – Funzione `script.fn_stato_veste()`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) ·
> [config.token_monouso](/dbzero/config/tabelle/token_monouso)

### 🎯 Scopo

(02-10-2026 — brief `brief-db-be-fe-area-accessi`, A-7)

**Lo stato di una veste, calcolato solo a DB.** Lo leggono la vista degli «Altri accessi» e
lo stato accessi della scheda di cliente e fornitore, che fino a quel giorno lo calcolava
il backend. La regola è quella del backend, portata com'era:

| Stato | Quando |
| --- | --- |
| `ATTIVO` | la veste è accesa |
| `PENDING` | spenta, con un invito pendente, e l'email di **quel** token è partita (`invito_inviato_at >=` emissione: le due cose possono stare nello stesso `now()`) |
| `NON_SPEDITO` | spenta, con un invito pendente, ma l'email di quel token non è partita |
| `DISATTIVO` | spenta, nessun invito pendente |

Restituisce anche `token_scade_at`, la scadenza del token pendente più lontano (`NULL` se
non ce n'è): la scheda la usa per «scade tra N ore».

| `REVOCATA` | spenta dall'amministratore (`revocata_at`): non si riaccende col link; la revoca spegne gli inviti pendenti |

* **Invito pendente** = un token di `config.token_monouso` non usato e non scaduto della
  veste, cioè con la sua colonna `identita_id`. Il token della **veste**, non della
  credenziale: cliente e fornitore portale della stessa persona condividono i tipi di token.
  Le due date le dà
  [config.fn_invito_pendente_della_veste](/dbzero/config/funzioni/fn_invito_pendente_della_veste),
  che gira come proprietario e non rende altro del token: l'applicazione non ha bisogno di
  leggere la tabella dei token. `fn_stato_veste` invece gira coi permessi di chi chiede, e
  applica la RLS delle vesti.
* ⚠️ Il backend filtrava anche il **tipo** del token; qui no, perché la veste la porta solo il
  token di un invito. È il punto da guardare se un giorno un token che non è un invito la
  porterà.
* `NESSUNO` (nessuna veste) non è uno stato di una veste: resta a chi cerca la veste.
* Zero righe per un id assente: è la chiave di un `JOIN LATERAL`.

### Test

`db/pgtap/anagrafiche/test-area-accessi-v1.sql` (casi 8-10);
`db/pgtap/config/test-token-sede-unica-v1.sql` (caso 9, la veste dalla colonna);
`db/pgtap/anagrafiche/test-veste-revocata-v1.sql` (caso 11, `REVOCATA`).
