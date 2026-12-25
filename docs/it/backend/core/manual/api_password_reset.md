# API Reset Password Dimenticata

> **Ultimo aggiornamento**: 11 dicembre 2026

## Scopo

Permette all'operatore di reimpostare la propria password via email, senza intervento admin.
Tre endpoint pubblici (non autenticati) con rate limiting.

## Contesto

Usa i building block gia' pronti:

- **BB-1** (Email): invio email con template `RESET_PASSWORD` e `CAMBIO_PASSWORD_CONFERMA`
- **BB-2** (Token): token monouso tipo `RESET_PASSWORD` con scadenza 1 ora

Il flusso e' completamente self-service. L'admin non interviene.

---

## Flusso completo

```text
1. Operatore clicca "Password dimenticata?" nel frontend
   |
2. POST /password-reset-request/ { identificativo }
   → Risposta SEMPRE 200, subito (non rivela se utente esiste, nemmeno col tempo)
   → DOPO la risposta (BB `dopo_la_risposta`): cerca la credenziale per email
     (se c'e' una «@»), poi per nome utente; se trovata e ha email, genera il
     token e invia il link. Un guasto qui va solo nel log
   |
3. La persona riceve email con link: {base}/reset-password/{token}
   (base = url della porta da cui ha chiesto; fuori dalle porte FRONTEND_URL, solo per l'operatore: vedi sotto)
   |
4. Frontend apre la pagina e chiama:
   POST /password-reset-validate/
   → { valid: true } o { valid: false, message: "..." }
   |
5. Se valido, operatore inserisce nuova password e conferma:
   POST /password-reset-confirm/ { token, new_password, new_password_confirm }
   → Consuma token, cambia password, blacklista JWT precedenti
   → Invia email conferma
   → { message: "Password reimpostata. Effettua il login." }
   |
6. Operatore fa login con la nuova password
```

---

## Endpoint

### 1. Richiesta reset

```http
POST /api/v1/auth/password-reset-request/
```

**Non autenticato** (`AllowAny`). Rate limiting: 3 richieste / 15 minuti per IP.

#### Input

```json
{ "identificativo": "mario.rossi" }
```

`identificativo` è il **nome utente o l'email** (dal 2026-10-06, L-4 del piano
accessi, D-9: chi entra dal portale o dallo shop conosce la sua email). Con una
«@» si cerca prima l'email, senza maiuscole (`credenziale_per_email`, la regola
del login per email); se non trova niente, il nome utente esatto
(`credenziale_per_nome_utente`), perché il modello non vieta una «@» nel nome
utente. Vale per ogni credenziale: la prova
è il possesso dell'email a cui arriva il link. Il campo `username` di prima non
è più letto (risposta 200, nessuna ricerca).

#### Output (sempre 200)

```json
{
  "data": {
    "message": "Se l'utente esiste e ha un'email configurata, ricevera' un link per reimpostare la password."
  }
}
```

> **Sicurezza**: la risposta e' identica sia che l'utente esista o no.
> Non rivela quali username sono registrati nel sistema.

#### Logica interna (se utente trovato)

1. Genera il token (scadenza 1 ora) e lo fa scrivere dal verbo del DB
   `anagrafiche.fn_emetti_reset_password` (`TokenService.emetti_reset`), che riceve solo l'hash
2. Lo stesso verbo spegne i link di reset precedenti della credenziale. Una credenziale
   **spenta** non riceve nessun link: il verbo risponde `false`, nessuna email, e la risposta
   e' quella di sempre (Q-P26-2, 2026-12-10)
3. Risolve account email mittente per reparto dell'operatore
4. Invia email con template `RESET_PASSWORD`:
   - Variabili: `nome`, `azienda`, `link`, `scadenza_ore`. `azienda` è la ragione sociale dell'azienda
     della porta da cui arriva la richiesta, o il nome del prodotto fuori dalle porte (2026-12-11);
     vale anche per l'email di conferma del cambio password
   - Link: `{base}/reset-password/{token}`. ⭐ Dal 2026-12-04 (brief-db-accessi-area-clienti
     §5.14.6 punto 4) la base è l'`url` della **porta** da cui arriva la richiesta
     (`porta_della_richiesta`: host della richiesta più `X-Pagina-Percorso`, confrontati dal DB
     con `script.fn_porta_dell_indirizzo`): il cliente reimposta la password e rientra dalla
     porta che apre la sua veste. ⛔ **Nessuna porta, nessun link**, tranne per l'operatore,
     che non entra da una porta: la base è `FRONTEND_URL` solo se la credenziale ha una veste
     `OPERATORE` utilizzabile (`AuthRepository.list_vesti_della_porta` sulla porta di login
     admin); altrimenti né token né mail (log `security.password_reset_senza_porta`), e la
     risposta è la stessa. ⚠️ Fino alla verifica del 2026-12-04 fuori dalle porte il link da
     `FRONTEND_URL` lo riceveva chiunque.
     ⛔ Mai l'host della richiesta: lo sceglie il client (avvelenamento dell'header `Host`).
     La porta si legge prima di cercare la credenziale: un percorso sbagliato è un rifiuto
     (`E_AUTH_CHIAMATA_NON_VALIDA`) che non dipende da chi esiste.

---

### 2. Validazione token

```http
POST /api/v1/auth/password-reset-validate/
```

```json
{ "token": "..." }
```

Il token sta nel corpo, mai nel percorso: il percorso finisce nei log (2026-12-25).

**Non autenticato**. Rate limiting: `VerificaTokenRateThrottle`, 10 richieste / 15 minuti per IP
(dal 2026-12-10). Non consuma il token. La risposta la da' il verbo
`anagrafiche.fn_reset_del_token` (`TokenService.reset_vale`): un link che non vale, o di una
credenziale spenta dopo l'emissione, e' `E_TOKEN` per il DB e `valid: false` qui. ⚠️ Il
rifiuto lascia una riga nel giornale degli errori del DB: per questo c'e' il limite. Al 429 la
pagina dice di riprovare fra qualche minuto, e se la risposta non arriva o e' un guasto dice che
la verifica non e' riuscita: in nessuno dei due casi che il link non vale.

#### Output

```json
{ "data": { "valid": true } }
```

oppure:

```json
{ "data": { "valid": false, "message": "Token non valido, scaduto o gia' utilizzato." } }
```

Usato dal frontend per mostrare il form o un messaggio di errore prima
che l'operatore compili la nuova password.

---

### 3. Conferma reset

```http
POST /api/v1/auth/password-reset-confirm/
```

**Non autenticato**. Rate limiting: `ConfermaTokenRateThrottle`, 10 richieste / 15 minuti per IP
(fino al 2026-10-02 era il 3/15m della richiesta).

#### Input

```json
{
  "token": "a1b2c3d4...",
  "new_password": "nuova-password-sicura",
  "new_password_confirm": "nuova-password-sicura"
}
```

#### Validazioni (ordine critico)

1. `token` non vuoto
2. La porta della richiesta (`porta_della_richiesta`, per il nome dell'azienda nell'email): un percorso di
   pagina sbagliato è `E_AUTH_CHIAMATA_NON_VALIDA`, e il link resta buono (dal 2026-12-11)
3. Token valido (`anagrafiche.fn_reset_del_token`: non scaduto, non gia' usato, credenziale
   accesa) — **letto senza consumare**; altrimenti `E_TOKEN`
4. utente del token esistente
5. `new_password` non vuota
6. `new_password == new_password_confirm`
7. `new_password` passa i 5 validators di `AUTH_PASSWORD_VALIDATORS` (i 4 di Django
   + `ComplexityValidator`)
8. **Solo dopo la validazione password**: il token viene consumato

#### Azioni

In un'unica transazione:

1. Il verbo del DB `anagrafiche.fn_conferma_reset_password` (`TokenService.conferma_reset`),
   che riceve l'hash del token, la password **gia' cifrata** (`make_password`) e l'IP, e fa
   tutto da se':
   - consuma il token (registra l'IP) e scrive la password
   - spegne l'obbligo di cambio password della **credenziale** (e' uno solo, vale per tutte
     le vesti)
   - **azzera i tentativi falliti** della credenziale su tutte le provenienze: chi possiede
     l'email ha superato la prova che il freno protegge. ⛔ Il **blocco dell'amministratore
     resta**: il reset dimostra il possesso dell'email, non annulla una decisione
2. Blacklist di tutti i refresh token precedenti (`blocca_token_sessioni`). Se fallisce, si
   annulla anche il verbo: il link resta valido e la password quella di prima

⚠️ Fino al 2026-12-10 (brief-db-accessi-area-clienti, punto 26) consumo, password, obbligo e
tentativi erano quattro scritture del backend.

Dopo il commit, fuori transazione:

3. Invio email conferma con template `CAMBIO_PASSWORD_CONFERMA` (un errore di invio
   viene solo loggato, la risposta resta 200)
4. Log audit: `password_reset_confirmed`

`token` viene ripulito dagli spazi iniziali e finali; `new_password` e
`new_password_confirm` **no**: si salva la password digitata, e il login non la
ripulisce (S-5, 2026-09-27).

#### Output

```json
{
  "data": {
    "message": "Password reimpostata con successo. Effettua il login con la nuova password."
  }
}
```

> **Nota**: non vengono rilasciati nuovi token JWT. L'operatore deve
> fare login manualmente con la nuova password.

#### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_RESET_PASSWORD` | 400 | Token vuoto o che non è testo; utente del token inesistente; password vuota, mismatch, troppo semplice |
| `E_AUTH_CHIAMATA_NON_VALIDA` | 500 (`TECNICO`) | Il percorso della pagina (`X-Pagina-Percorso`) non comincia con `/`. Sulla conferma si giudica prima di consumare il link (2026-12-11) |
| `E_TOKEN` | 400 | Link non valido, scaduto, gia' usato, o di una credenziale spenta (dal DB). ⚠️ Fino al 2026-12-10 era `E_RESET_PASSWORD`, ed `E_TOKEN` usciva solo in concorrenza |

---

## Rate Limiting

- `PasswordResetRateThrottle`: 3 richieste / 15 minuti per IP, sulla **richiesta**.
- `ConfermaTokenRateThrottle`: 10 richieste / 15 minuti per IP, sulla **conferma**
  (contatore proprio dal 2026-10-02: una password rifiutata dai validators non
  esaurisce i tentativi di chi ha gia' il link).
- `VerificaTokenRateThrottle`: 10 richieste / 15 minuti per IP, sull'**apertura del link**
  (contatore proprio: riaprire il link non consuma i tentativi della conferma).

Base class condivisa `_CustomRateAnonThrottle` con `LoginRateThrottle`
per parsing rate custom (`"3/15m"`).

## Sicurezza

- **Risposta opaca**: la request ritorna sempre 200 (non rivela username registrati)
- **Token SHA-256**: solo l'hash e' in DB, il token in chiaro viaggia solo nell'email
- **Scadenza 1 ora**: token reset ha vita breve
- **Invalidazione**: alla creazione di un nuovo token, i precedenti vengono invalidati
- **IP tracking**: il consumo del token registra l'IP di chi lo usa
- **Validate-before-consume**: la password viene validata PRIMA di consumare il token — se la password e' troppo debole, il token resta valido e l'operatore puo' riprovare
- **Blacklist JWT**: al reset, tutti i refresh token dell'utente vanno in blacklist; gli access token gia' emessi restano validi fino alla loro scadenza
- **Rate limiting**: 3/15min per IP sulla request, 10/15min sull'apertura del link, 10/15min sulla confirm
- **Email conferma**: l'operatore riceve notifica del cambio avvenuto

## Settings

| Setting | Default | Scopo |
| --- | --- | --- |
| `FRONTEND_URL` | obbligatoria, nessun default (l'ingresso Nginx, es. `https://backend-dev.tailXXXX.ts.net`) | Base URL per i link nelle email di chi non entra da una porta (l'operatore) |

## Dipendenze

| Componente | Ruolo |
| --- | --- |
| `TokenService` | Genera il token e chiama i verbi: `emetti_reset`, `reset_vale`, `credenziale_del_reset`, `conferma_reset` |
| `EmailDispatchService` | Invia email reset e conferma |
| `anagrafiche.fn_emetti_reset_password` · `fn_reset_del_token` · `fn_conferma_reset_password` | I tre verbi del DB: emissione, lettura senza consumo, conferma |
| `blocca_token_sessioni` | Chiude le sessioni aperte della credenziale |
| Template `RESET_PASSWORD` | Corpo email con link |
| Template `CAMBIO_PASSWORD_CONFERMA` | Notifica cambio avvenuto |

## File Python

| File | Scopo |
| --- | --- |
| `apps/core/api/password_reset_views.py` | 3 view (request, validate, confirm) |
| `apps/core/api/throttling.py` | `PasswordResetRateThrottle`, `ConfermaTokenRateThrottle`, `VerificaTokenRateThrottle` + base class condivisa |
