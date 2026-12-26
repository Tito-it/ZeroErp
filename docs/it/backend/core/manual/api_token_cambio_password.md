# API Token Monouso e Cambio Password

## Scopo

Building block per token monouso (inviti, reset password, conferme) e meccanismo
di cambio password obbligatorio. Sono due componenti distinti: il `TokenService`
genera i token sicuri con cui la persona sceglie la propria password (invito,
reset), il flag `deve_cambiare_password` forza un cambio quando e' acceso.

## Contesto

Il `TokenService` e' un BB generico (Anello 0) riutilizzato da:

- Inviti delle vesti (operatore, cliente, fornitore): `InvitoVeste` e `attiva_veste`
- Reset password: `password_reset_views`
- Iscrizione da se': `IscrizioneService`, che usa solo `nuova_coppia` e `hash_di`

Il cambio password obbligatorio lo fa rispettare il **cancello degli obblighi**
(`apps/core/api/cancello_obblighi.py`, dentro l'autenticazione DRF, non un
middleware): blocca la navigazione finche' l'operatore non cambia password (§2).

---

## Token Monouso — Architettura

```text
TokenService (apps/core/services/token_service.py)
  |
TokenRepository (apps/core/db/token_repository.py)
  |
i verbi del DB (anagrafiche.fn_…)
  |
config.token_monouso (tabella DB: il backend non la legge e non la scrive)
```

### Sicurezza

- Il token in chiaro viene generato (32 bytes = 64 hex) e ritornato una sola volta
- In DB si salva solo l'hash SHA-256 — il token in chiaro **non e' recuperabile**
- All'emissione il verbo spegne i link precedenti: quelli di reset della credenziale, o gli inviti di **quella veste**
- ⛔ Nessuna istruzione sulla tabella dal backend, test compresi (Q-P26-1 (a), 2026-12-10): tutto passa dai verbi, e l'applicazione perde ogni privilegio
- Il consumo registra IP e timestamp
- La riga di un token scade 30 giorni dopo la scadenza del token (`cleanup_at`), e la cancella il purge delle automazioni del DB

### API interna (Python, non esposta come REST)

Il `TokenService` non ha endpoint REST propri — e' usato internamente dai service
di invito e reset password.

```python
from django.contrib.auth.hashers import make_password

from apps.core.services.token_service import TokenService

token_service = TokenService()

# --- Reset della password ---
# Il token in chiaro, unica volta; None se la credenziale e' spenta
token_plain = token_service.emetti_reset(42, scadenza_ore=1, meta={"richiesto_da": "self-service"})

token_service.reset_vale(token_plain)             # True / False, non consuma
token_service.credenziale_del_reset(token_plain)  # auth_user_id, o E_TOKEN; non consuma

# Consuma il token e scrive la password gia' cifrata; E_TOKEN se il link non vale
token_service.conferma_reset(token_plain, password_hash=make_password(nuova), ip="192.168.1.1")

# --- Invito di una veste ---
# Toglie la revoca, spegne gli inviti pendenti della veste, scrive il nuovo.
# Rifiuta una veste gia' accesa (E_INVITO_OPERATORE / E_INVITO_PORTALE)
token_plain = token_service.emetti_invito(identita_id, tipo="INVITO_OPERATORE", scadenza_ore=72, meta={})

token_service.invito_del_token(token_plain, ("INVITO_OPERATORE", "ATTIVAZIONE_OPERATORE_CROSS"))
# (auth_user_id, identita_id, tipo) oppure None; non consuma

# Consuma il token e accende la sua veste; E_TOKEN / E_VESTE_REVOCATA dal DB
token_service.accetta_invito_veste(
    token_plain, ("INVITO_OPERATORE", "ATTIVAZIONE_OPERATORE_CROSS"), ("OPERATORE",), "192.168.1.1",
)

# --- Per i verbi che ricevono l'hash dal chiamante (iscrizione) ---
token_plain, token_hash = token_service.nuova_coppia()
```

---

## Cambio Password — Endpoint

### POST /api/v1/auth/change-password/

Autenticazione: JWT. Vale per **ogni veste**, anche per il cliente entrato dalla porta (`ogni_veste = True`, Q-PROFILO-1, 2026-12-12): agisce sul chiamante. Le altre rotte senza area sono della sola veste `OPERATORE` ([zeroerp_permission](zeroerp_permission.md)).

```http
POST /api/v1/auth/change-password/
Content-Type: application/json
Authorization: Bearer {access_token}
```

#### Input

```json
{
  "old_password": "password-attuale",
  "new_password": "nuova-password-sicura",
  "new_password_confirm": "nuova-password-sicura"
}
```

| Campo | Tipo | Obbligatorio | Note |
| --- | --- | :---: | --- |
| `old_password` | string | Si | Password corrente |
| `new_password` | string | Si | Deve superare i 5 validators configurati |
| `new_password_confirm` | string | Si | Deve coincidere con `new_password` |

#### Validazioni

1. **La password attuale, col freno della credenziale, prima di tutto il resto**
   (`verifica_password_con_freno`, dal 2026-10-03): credenziale frenata o bloccata →
   403 `E_UTENTE_BLOCCATO` / `E_CREDENZIALE_BLOCCATA` e la password non si guarda;
   `old_password` vuota → 400 che **non** conta; sbagliata → **tentativo fallito**
   della credenziale (D-T2, lo stesso contatore del login) e 400. ⛔ Prima delle
   regole sulla nuova: un rifiuto della nuova che arrivasse prima lascerebbe provare
   l'attuale senza contare. Fino a quel giorno la verifica era il solo
   `check_password`: chi teneva una sessione rubata provava password senza freno.
   ⭐ Quando il freno della postazione scatta (trovato attivo, o fatto scattare da
   questo tentativo) la **sessione della richiesta si chiude** — refresh del `sid`
   in blacklist e riga `LOGOUT` con `dettaglio.motivo = FRENO_PASSWORD` — e la
   risposta e' il freno stesso, 403 `E_UTENTE_BLOCCATO` coi minuti. Solo quella
   sessione: le altre della credenziale restano. `E_LOGIN_ATTESA` rallenta e
   **non** chiude (decisione A di Tid, 2026-10-03)
2. `new_password` non vuota
3. `new_password == new_password_confirm`
4. `new_password != old_password` (deve essere diversa)
5. `new_password` passa i 5 validators di `AUTH_PASSWORD_VALIDATORS`:
   - `UserAttributeSimilarityValidator` — non simile a username/email
   - `MinimumLengthValidator` — lunghezza minima
   - `CommonPasswordValidator` — non nella lista password comuni
   - `NumericPasswordValidator` — non solo numeri
   - `apps.core.password_validators.ComplexityValidator` — complessita' minima

I tre campi **non** vengono ripuliti dagli spazi: si verifica e si salva la password digitata, come fa il login (S-5, 2026-09-27).

#### Azioni

I passi 1-3 stanno sotto un solo `lucchetto_sessioni` (dal 2026-12-26), che per primi rilegge
il blocco dell'amministratore (403 `E_CREDENZIALE_BLOCCATA`) e la password: se un reset
l'ha cambiata dopo la verifica, 400 `E_CHANGE_PASSWORD` e quella nuova non si riscrive.

1. Rilegge l'identita' della veste del JWT corrente (`identita_id` del claim): se nel
   frattempo e' stata revocata, 401 `E_IDENTITA_NON_ATTIVA` **prima** di toccare la
   password
2. `user.set_password(new_password)` + `user.save()`, spegnimento dell'obbligo
   di cambio password della **credenziale** (uno solo per tutte le vesti),
   blacklist di tutti i refresh
   token precedenti dell'utente (atomiche, `apply_new_password`)
3. Riapre la sessione **nella stessa veste** con la catena del login,
   `emetti_refresh_veste` (`multi_veste_token_serializer.py`): `sid` nuovo,
   `identita_id`, `ruolo_applicativo` e, per un operatore, l'emittente attivo risolto
   come al login. La sessione e' nuova perche' la blacklist ha appena chiuso le altre
4. Audit: evento LOGIN con il `sid` della sessione nuova

> ⚠️ Fino al 2026-09-24 la coppia si emetteva con `RefreshToken.for_user(user)`, senza i
> claim della veste: il frontend la installava e la richiesta successiva usciva 401
> `E_JWT_SENZA_IDENTITA` — proprio nel cambio obbligatorio al primo accesso — e l'audit
> registrava il `jti` al posto del `sid` (M-2 della [analisi difetti](../../../dev/work-done/2026/analisi-be-difetti-emersi-verifica-doc-api-core.md)).

#### Output (successo)

```http
HTTP/1.1 200 OK
Set-Cookie: zeroerp_refresh=eyJ...; HttpOnly; Max-Age=43200; Path=/api/v1/; SameSite=Strict; Secure
```

```json
{
  "data": {
    "access": "eyJ..."
  },
  "meta": { "request_id": "..." }
}
```

Il corpo porta solo l'`access` della sessione nuova; il suo refresh sta nel
`Set-Cookie` (`zeroerp_refresh`, attributi in
[api_multi_veste_token.md](api_multi_veste_token.md#cookie-di-refresh)),
scritto solo se la risposta e' 200. Il frontend sostituisce l'access in
memoria; il cookie lo aggiorna il browser.

#### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_CHANGE_PASSWORD` | 400 | Validazione fallita (password vuota, mismatch, troppo semplice, ecc.) |
| `E_CHANGE_PASSWORD` | 400 | Password attuale non corretta (conta come tentativo fallito) |
| `E_UTENTE_BLOCCATO` | 403 | Postazione frenata dai tentativi: la sessione della richiesta e' chiusa |
| `E_LOGIN_ATTESA`, `E_CREDENZIALE_BLOCCATA` | 403 | Attesa crescente (la sessione resta), o credenziale bloccata dall'amministratore |
| `E_IDENTITA_NON_ATTIVA` | 401 | La veste della sessione non e' piu' attiva: la password non cambia |

---

## Flag `deve_cambiare_password` — Flusso completo

⭐ **Il flag e' della credenziale, non della veste** (dal 2026-09-25): la
password e' una sola, quindi l'obbligo di cambiarla vale su ogni porta. Sede:
`config.credenziali`, letta e scritta **solo** da
`fn_get_deve_cambiare_password` / `fn_imposta_deve_cambiare_password` (riga
assente = `false`). Lo spegne qualunque nuova password (cambio, reset,
attivazione).

⚠️ **Nessun punto del backend lo accende**: `set_deve_cambiare_password` e'
chiamato solo con `False`. L'obbligo serve quando la password di una persona la
sceglie qualcun altro, e quel gesto non esiste: l'operatore nuovo nasce senza
una password utilizzabile e la sceglie dal link dell'invito, chi l'ha
dimenticata la sceglie dal link del reset. L'invito **non** lo accende. Un
endpoint che impostasse la password di un altro utente lo accende li', con
`set_deve_cambiare_password(auth_user_id, True)`.

### 1. Login

Il flag viene controllato dopo login riuscito in `AuditTokenObtainPairView`.
Se attivo, la response include:

```json
{
  "access": "eyJ...",
  "password_change_required": true
}
```

(il refresh, come sempre, nel `Set-Cookie`). Il token JWT viene comunque rilasciato (serve per chiamare `/change-password/`).

### 2. Cancello degli obblighi

Il blocco lo fa il **cancello degli obblighi** (`apps/core/api/cancello_obblighi.py`), che
`JwtAuditAuthentication` chiama a ogni richiesta col Bearer, **dopo** l'autenticazione DRF:
e' il solo punto che conosce l'utente del token e che ogni view attraversa. Se la credenziale
ha `deve_cambiare_password`, passano solo le view che dichiarano l'obbligo in
`obblighi_ammessi`:

- `POST /api/v1/auth/change-password/`
- `POST /api/v1/auth/logout/`
- `GET /api/v1/core/me/`

Qualsiasi altro endpoint ritorna 403 `E_CAMBIO_PASSWORD_RICHIESTO` (a catalogo, classe
`NON_PERMESSO`). Il superuser **non** e' esentato. Se il DB non risponde la richiesta fallisce
con `E_DATABASE` (fail-closed), mai un «nessun obbligo».

Lo stesso cancello ospita l'obbligo del secondo fattore (`E_TOTP_CONFIGURAZIONE_RICHIESTA`), che
entra in vigore coi suoi endpoint di configurazione (lotto T-3 di
[brief-be-fe-sicurezza-header-token-mfa](../../../dev/work-done/2026/brief-be-fe-sicurezza-header-token-mfa.md)).
Fino al 2026-09-30 il blocco era `PasswordChangeRequiredMiddleware`, che guardava
`request.user` in `process_view`, prima dell'autenticazione DRF: per un Bearer non scattava mai.

### 3. Cambio password

L'operatore chiama `/change-password/` con vecchia e nuova password.
Al successo, il flag viene resettato e i token precedenti invalidati.

### 4. Navigazione libera

Con i nuovi token, tutte le API sono di nuovo accessibili.

---

## Dipendenze DB

| Oggetto | Scopo |
| --- | --- |
| `config.token_monouso` | Tabella token con hash SHA-256, scadenza, consumo: la toccano solo i verbi |
| `anagrafiche.fn_emetti_reset_password` · `fn_reset_del_token` · `fn_conferma_reset_password` | Il reset: emissione, lettura, conferma |
| `anagrafiche.fn_emetti_invito_veste` · `fn_invito_del_token` · `fn_accetta_invito_veste` | L'invito: emissione, lettura, accensione |
| `config.token_monouso.cleanup_at` | Scadenza della riga (30 giorni dopo la scadenza del token): la cancella il purge delle automazioni |
| `config.credenziali.deve_cambiare_password` | Flag cambio password della credenziale (fino al 2026-09-25 stava su ogni riga di `identita_digitali`) |
| `script.fn_get_deve_cambiare_password` / `fn_imposta_deve_cambiare_password` | Unica lettura e scrittura del flag |
| `script.fn_get_user_profile()` | Include `deve_cambiare_password` nel JSONB profilo (letto dalla credenziale) |

## File Python

| File | Scopo |
| --- | --- |
| `apps/core/db/token_repository.py` | Repository: le chiamate ai verbi del DB, nessuna query sulla tabella |
| `apps/core/services/token_service.py` | Service: genera il token, ne calcola l'hash, chiama i verbi |
| `apps/core/api/change_password_view.py` | Endpoint POST /auth/change-password/ |
| `apps/core/api/cancello_obblighi.py` | Blocco navigazione se flag attivo (cancello degli obblighi, dopo l'autenticazione DRF) |
| `apps/core/db/auth_repository.py` | `get/set_deve_cambiare_password(auth_user_id)` — della credenziale, senza veste |
| `apps/core/api/auth_views.py` | +flag password_change_required nella response login |

## Ordine middleware

```text
SecurityMiddleware
SessionMiddleware
CommonMiddleware
RequestContextMiddleware
FusoAziendaleMiddleware         ← fuso dell'azienda attivo per la richiesta
ApiExceptionMiddleware
UserLanguageMiddleware
CsrfViewMiddleware
AuthenticationMiddleware
JwtAuditMiddleware              ← reset GUC, guard BYPASSRLS (non autentica)
RequestLogMiddleware
MessageMiddleware
XFrameOptionsMiddleware
SolaLetturaMiddleware           ← ULTIMO: sola lettura attorno alla view delle GET/HEAD API
```

Nessun middleware del cambio password: il blocco e' nel cancello degli obblighi (§2).
