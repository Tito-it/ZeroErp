# API Login/Refresh Multi-Veste (Core Django, §8.3 PR-B1)

## Scopo

Documenta il contratto HTTP degli endpoint di autenticazione post refactor
multi-face (§8.3.1-§8.3.5): 3 login + 3 refresh, uno per namespace
(admin / portale / shop), con i passi che seguono la password: il secondo
fattore e la scelta della veste («per chi entri?», dal 2026-11-28). E il
cambio di veste dentro una sessione aperta. Ogni namespace espone solo il subset di vesti
che gli compete; un utente con le credenziali giuste ma senza la veste
corretta riceve un 403 `E_VESTE_NON_ATTIVA` **senza che venga contato
come tentativo di login fallito** (no autoblock).

## Contesto

Post modello 1:N (migration `20260420-01..11`), un singolo `auth_user`
puo' avere piu' identita digitali attive con ruoli applicativi diversi.
Il login deve discriminare quale "veste" sta usando l'utente: il claim
`identita_id` iniettato nel JWT tiene traccia della veste scelta, e
`JwtAuditAuthentication` lo valida a ogni richiesta per popolare le GUC.

⭐ **Più vesti sulla stessa porta** (dal 2026-11-28, B5 di
brief-db-accessi-area-clienti §5.5.8, D-BE4-1): sui portali una persona può
essere referente di più soggetti (D-M8), e di un cliente e di un fornitore
insieme. Con più vesti utilizzabili sulla porta la password **non** apre la
sessione: la persona sceglie per chi entrare, e la sessione porta una veste
sola. L'elenco dei soggetti si mostra solo ad autenticazione finita, cioè dopo
il codice se il secondo fattore è attivo. L'operatore resta uno per
credenziale (D-G4-1): sulla porta admin la scelta non nasce.

⭐ **Quando una veste «vale» lo decide il DB** (dal 2026-10-07,
brief-db-veste-utilizzabile): `script.fn_veste_utilizzabile(identita_id)` —
accesa, oggi nelle sue date (estremi compresi), soggetto attivo e, per
l'operatore umano, rapporto di lavoro attivo e nelle sue date. Login, ogni
richiesta, refresh, secondo passo del secondo fattore e cambio password
chiedono a lui, e nessun punto del backend guarda `attivo` o le date da solo.
Spenta e fuori date hanno lo **stesso esito** (D-4): nessun codice per le date.

## Endpoint

### Login

| Path                          | Vesti ammesse                          | View               |
| ----------------------------- | -------------------------------------- | ------------------ |
| `POST /api/v1/admin/token/`   | `OPERATORE`                            | `AdminTokenView`   |
| `POST /api/v1/portale/token/` | `CLIENTE` (sull'azienda della porta), `FORNITORE_PORTALE` | `PortaleTokenView` |
| `POST /api/v1/shop/token/`    | nessuna (⏸️ D2)                        | `ShopTokenView`    |

Le vesti di ogni porta stanno in un punto solo, `RUOLI_DELLA_PORTA`
(`apps/core/services/auth_constants.py`): le leggono login, refresh, secondo
passo, scelta e cambio di veste.

⭐ **La porta del portale è per azienda** (dal 2026-12-04, brief-db-accessi-area-clienti
§5.10.5): le vesti le legge `script.fn_vesti_della_porta(auth_user_id, indirizzo)`, con
l'indirizzo della porta (`indirizzo_della_richiesta`: l'host della richiesta più il percorso della
**pagina**, header `X-Pagina-Percorso`, dal 2026-12-04; senza header il solo host; un percorso che non
comincia con `/` è 500 `E_AUTH_CHIAMATA_NON_VALIDA`); la veste
`CLIENTE` entra solo dalla porta della sua azienda. Le porte le gestisce il SUPER_ADMIN
(`/anagrafiche/emittenti-fiscali/<id>/porte/`).

⏸️ **Lo shop non fa entrare nessuno**: `SHOP_CUSTOMER` è ritirata (2026-12-03) e
`RUOLI_SHOP` è vuoto. Endpoint e namespace restano finché la decisione D2 non dice
che cosa diventa lo shop.

### Refresh

| Path                                  | Vesti ammesse                          | View                      |
| ------------------------------------- | -------------------------------------- | ------------------------- |
| `POST /api/v1/admin/token/refresh/`   | `OPERATORE`                            | `AdminTokenRefreshView`   |
| `POST /api/v1/portale/token/refresh/` | `CLIENTE`, `FORNITORE_PORTALE` | `PortaleTokenRefreshView` |
| `POST /api/v1/shop/token/refresh/`    | nessuna (⏸️ D2)                | `ShopTokenRefreshView`    |

## Input

### Login

La **chiave d'ingresso** è della porta (dal 2026-10-06, L-4 del piano accessi, D-9):

| Porta | Corpo | Ricerca della credenziale |
| --- | --- | --- |
| `admin` | `{"username": "tid", "password": "***"}` | nome utente esatto (`ModelBackend`) |
| `portale`, `shop` | `{"email": "ada@example.it", "password": "***"}` | email senza maiuscole: `script.fn_get_auth_user_id_for_email`, via `CredenzialePerEmailBackend` |

* Il campo si normalizza nel serializer (spazi ai bordi; l'email anche in
  minuscolo), e **lo stesso valore** va al lookup, ad `authenticate` e
  all'impronta del nome tentato del freno (R-7): con un'email inesistente,
  `Ada@x.it` e `ada@x.it` sono lo stesso nome frenato.
* Il campo dell'altra porta non è il contratto: `{"username": …}` sul portale
  è un **400** (campo `email` obbligatorio), non un tentativo.
* La password arriva com'è digitata, su ogni porta (S-5).
* Sede: `_IngressoPerEmailSerializer` (`username_field = "email"`,
  `trova_credenziale`) in `multi_veste_token_serializer.py`; BB
  `apps/core/services/credenziale_ingresso.py`; `AUTHENTICATION_BACKENDS` in
  `settings.py` (il backend dell'email non si lega a una chiamata con `username`).

Headers: nessun auth necessario (endpoint pubblico `AllowAny`).

### Refresh (tutti e 3)

Corpo **vuoto**: il refresh token arriva dal cookie `zeroerp_refresh`, che il
browser manda da solo (vedi [Cookie di refresh](#cookie-di-refresh)).

```http
POST /api/v1/admin/token/refresh/
X-Requested-With: XMLHttpRequest
Cookie: zeroerp_refresh=eyJhbGciOi...
```

Headers:

- nessun `Authorization`: la sessione la porta il solo cookie;
- `X-Requested-With: XMLHttpRequest` **obbligatorio** (anti-CSRF): e' l'unico
  endpoint autenticato dal solo cookie, e un form o un link di un altro sito
  non puo' mandare un header custom. Senza l'header → 403 `E_PERMISSION_DENIED`,
  prima ancora di leggere il cookie.

Senza cookie (o con cookie vuoto) → 401 `E_AUTHENTICATION_FAILED`
(`InvalidToken`): il client torna al login.

## Output

### Login success (HTTP 200)

```http
HTTP/1.1 200 OK
Set-Cookie: zeroerp_refresh=eyJhbGciOi...; HttpOnly; Max-Age=43200; Path=/api/v1/; SameSite=Strict; Secure
```

```json
{
  "access": "eyJhbGciOi...",
  "password_change_required": true
}
```

Il corpo porta solo l'`access`: il refresh esce nel `Set-Cookie`, mai nel
corpo. La sessione la apre `apri_sessione` (`auth_views`), la sede comune ai
passi che la aprono: emette i token nella veste e chiude l'accesso (freno,
ultimo accesso, GUC, riga `LOGIN`).

`password_change_required` e' presente (valore `true`) solo se la
**credenziale** ha l'obbligo di cambio password (`fn_get_deve_cambiare_password`:
e' della credenziale, non della veste — vale su ogni porta); altrimenti la
chiave **manca** (non vale mai `false`).

### Login col secondo fattore attivo (HTTP 200, nessun token)

Se la credenziale ha il secondo fattore **attivo** (`script.fn_get_totp_device`
→ `ATTIVO`), la password giusta **non** apre la sessione: niente `access`, niente
cookie, niente successo sul freno della credenziale né riga `LOGIN`.

```json
{
  "two_factor_required": true,
  "sfida": "eJyrVkrLz1eyUlA...",
  "scade_in_secondi": 300
}
```

La sfida è firmata (`apps/core/services/sfida_secondo_fattore.py`, specie `CODICE`),
vale 5 minuti e porta credenziale, veste, porta e provenienza. Con più vesti sulla
porta la sfida **non** porta la veste, e la risposta non porta l'elenco dei soggetti:
la scelta arriva dopo il codice. Dal 2026-11-28 il serializer non emette token (prima
SimpleJWT ne emetteva una coppia che non usciva dalla view).

### Login con più vesti sulla porta (HTTP 200, nessun token)

Senza secondo fattore, e con più vesti utilizzabili sulla porta, la password chiude
l'autenticazione ma non l'accesso: niente `access`, niente cookie, niente successo sul
freno né riga `LOGIN`.

```json
{
  "veste_da_scegliere": true,
  "sfida": "eJyrVkrLz1eyUlA...",
  "scade_in_secondi": 300,
  "vesti": [
    { "identita_id": 41, "ruolo_applicativo": "CLIENTE", "emittente_soggetto_ruolo_id": 12, "denominazione": "Rossi Srl" },
    { "identita_id": 57, "ruolo_applicativo": "CLIENTE", "emittente_soggetto_ruolo_id": 12, "denominazione": "Mario Rossi" }
  ]
}
```

Le vesti sono in ordine di denominazione. La sfida è di specie `SCELTA`: si presenta
al passo della scelta (sotto), e non vale come codice del secondo fattore.

### Secondo passo del login (secondo fattore)

| Path | View |
| --- | --- |
| `POST /api/v1/admin/token/secondo-fattore/` | `AdminSecondoFattoreTokenView` |
| `POST /api/v1/portale/token/secondo-fattore/` | `PortaleSecondoFattoreTokenView` |
| `POST /api/v1/shop/token/secondo-fattore/` | `ShopSecondoFattoreTokenView` |

Corpo: `{"sfida", "codice"}` (l'app di autenticazione) oppure `{"sfida",
"codice_recupero"}`. Risposta nell'envelope:

```json
{ "data": { "access": "eyJ...", "password_change_required": true, "codici_recupero_rimasti": 7 } }
```

col refresh nel `Set-Cookie` (solo su 200). `codici_recupero_rimasti` c'è solo se
si è entrati con un codice di recupero.

Se la sfida non porta la veste (più vesti al primo passo), dopo il codice le vesti
della porta si **rileggono**: una sola → la sessione come sopra; più d'una → la
risposta della scelta, nell'envelope e senza cookie (`veste_da_scegliere`, `sfida`
di specie `SCELTA`, `scade_in_secondi`, `vesti`), con `codici_recupero_rimasti` se si
è usato un codice di recupero; nessuna → `E_TOTP_SFIDA_NON_VALIDA`. Rifiuti:

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_TOTP_SFIDA_NON_VALIDA` | 401 | sfida scaduta, manomessa, di un'altra specie, porta o provenienza; veste, device o credenziale cambiati fra i due passi, password compresa (dal 2026-12-25 la sfida ne porta un'impronta). Si riparte dalla password |
| `E_TOTP_CODICE_NON_VALIDO` | 400 | codice sbagliato — conta come una password sbagliata |
| `E_TOTP_PASSO_GIA_USATO` | 400 | codice già usato — conta come una password sbagliata |
| `E_TOTP_RECOVERY_NON_VALIDO` | 400 | codice di recupero sbagliato o già usato — conta |
| `E_CREDENZIALE_BLOCCATA` / `E_UTENTE_BLOCCATO` / `E_LOGIN_ATTESA` | 403 | il freno, ricontrollato prima del codice |

Il successo sul freno si registra dove si apre la sessione (`apri_sessione` →
`chiudi_accesso_riuscito`): qui, o al passo della scelta. La password giusta non
azzera i tentativi del codice. La riga `LOGIN` porta `dettaglio.secondo_fattore`
(`TOTP` / `CODICE_RECUPERO`), anche quando la sessione la apre la scelta (la sfida
della scelta lo porta con sé). Throttle proprio, `SecondoFattoreRateThrottle`
([api_throttling.md](api_throttling.md)). Configurazione del secondo fattore:
[api_secondo_fattore.md](api_secondo_fattore.md).

### Passo della scelta della veste

| Path | View |
| --- | --- |
| `POST /api/v1/admin/token/veste/` | `AdminSceltaVesteTokenView` |
| `POST /api/v1/portale/token/veste/` | `PortaleSceltaVesteTokenView` |
| `POST /api/v1/shop/token/veste/` | `ShopSceltaVesteTokenView` |

Corpo: `{"sfida", "identita_id"}`, la sfida della scelta e una veste dell'elenco.
Ricontrolla la credenziale (attiva, e con la password con cui è nata la sfida) e il blocco dell'amministratore, poi apre la
sessione sulla veste se è ancora fra quelle utilizzabili della porta. Risposta
nell'envelope, refresh nel `Set-Cookie` (solo su 200):

```json
{ "data": { "access": "eyJ...", "password_change_required": true } }
```

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_TOTP_SFIDA_NON_VALIDA` | 401 | sfida scaduta, manomessa, del codice e non della scelta, di un'altra porta o provenienza; credenziale disattivata, o password cambiata dopo la sfida; veste non fra quelle utilizzabili della porta. Si riparte dalla password |
| `E_VALIDATION_INPUT` | 400 | `identita_id` assente o non un intero positivo |
| `E_CREDENZIALE_BLOCCATA` / `E_UTENTE_BLOCCATO` / `E_LOGIN_ATTESA` | 403 | il freno, ricontrollato |

⚠️ La sfida della scelta **non è monouso** (D-B5-1, Tid 2026-11-28): è legata a porta e
provenienza, dura 5 minuti e la riceve solo chi ha finito l'autenticazione, quindi vale
quanto l'access che sta per ricevere. Ripresentata apre un'altra sessione. Throttle
proprio, `SceltaVesteRateThrottle` (5 ogni 5 minuti per IP, scope `login_scelta_veste`).

### La veste della sessione: «Entra per un altro soggetto»

| Path | View |
| --- | --- |
| `GET /api/v1/core/me/veste/` | `VesteDiSessioneView` |
| `POST /api/v1/core/me/veste/` | `VesteDiSessioneView` |

Autenticati col Bearer, su qualunque porta. La porta è quella della veste del token. Vale per **ogni veste**, anche per il cliente entrato dalla porta (`ogni_veste = True`, Q-PROFILO-1, 2026-12-12): agisce sul chiamante. Le altre rotte senza area sono della sola veste `OPERATORE` ([zeroerp_permission](zeroerp_permission.md)).

- `GET` → `{"data": {"identita_id": 41, "altre": [{"identita_id", "ruolo_applicativo",
  "denominazione"}]}}`: le altre vesti utilizzabili della credenziale sulla porta,
  tolta quella della sessione. Vuoto con una veste sola, cioè sempre per l'operatore.
- `POST {"identita_id"}` (con `Idempotency-Key`) → `{"data": {"access": "eyJ..."}}` e il
  refresh nel `Set-Cookie`: una sessione **nuova** (`sid` nuovo) nella veste scelta.
  La sessione di prima si **chiude** (D-B5-2, BB `chiudi_sessione`): i suoi refresh in
  blacklist per `sid`, riga `LOGOUT` con `dettaglio.cambio_veste_a`, riga `LOGIN`
  della nuova con `dettaglio.cambio_veste_da`. Una veste che non è fra le «altre» è 404
  `E_VESTE_NON_TROVATA`. Il client tiene l'access nuovo e riparte dal boot, come col
  cambio di emittente.
  ⛔ Il cambio parte solo da una sessione **aperta** (`sessione_aperta`, sotto lock
  nella stessa transazione): l'access di una sessione chiusa (logout, un cambio già
  fatto) vale fino alla scadenza, ma qui risponde 404 `E_SESSIONE_NOT_FOUND` e non
  apre niente. La sessione nuova **finisce quando finiva quella di prima**: il cambio
  non chiede la password, e non la allunga. Un secondo invio dello stesso cambio, quindi, non lascia aperta una
  sessione in più; la `Idempotency-Key` da sola non lo garantisce (la base ne
  controlla la presenza, il client ne genera una per chiamata).

### Refresh success (HTTP 200)

```http
HTTP/1.1 200 OK
Set-Cookie: zeroerp_refresh=eyJhbGciOi...; HttpOnly; Max-Age=43200; Path=/api/v1/; SameSite=Strict; Secure
```

```json
{
  "access": "eyJhbGciOi..."
}
```

Il nuovo refresh e' rotato (`SIMPLE_JWT.ROTATE_REFRESH_TOKENS=True`), il
vecchio blacklistato (`BLACKLIST_AFTER_ROTATION=True`), e torna nel
`Set-Cookie` al posto del precedente. I claim custom (`identita_id`,
`ruolo_applicativo`, `sid`, `emittente_attivo_id`) sono **preservati** nel
nuovo refresh.

- ⭐ **La sessione finisce 12 ore dopo il login** (D-VS-2, 2026-12-25): il successore
  eredita l'`exp` del refresh presentato (`RefreshDiSessione`), cambiano solo `jti` e
  `iat`. L'ultimo access può superarla di 10 minuti.
- ⛔ **Rinnovo e revoca si mettono in fila** (`lucchetto_sessioni`, la riga `auth_user`
  della credenziale): una revoca concorrente blocca anche il successore. Dal 2026-12-26 vi
  passa anche l'**apertura**: un blocco dell'amministratore (403 `E_CREDENZIALE_BLOCCATA`) o
  un cambio password (401 `E_TOTP_SFIDA_NON_VALIDA`) arrivato durante il login ferma la
  sessione nuova, e una credenziale bloccata non rinnova (401).
- ⛔ **Un refresh già ruotato che torna indietro** è 401. Oltre 10 secondi dalla rotazione
  (`TOLLERANZA_RIUSO_REFRESH`, due schede che rinnovano insieme) e a sessione ancora aperta
  **chiude la sessione**: riga `LOGOUT` con `dettaglio.motivo = RIUSO_REFRESH` e warning
  `security.refresh_riusato`.

La validazione (firma,
scadenza, blacklist, rotazione) e' quella di `TokenViewBase.post`, col refresh
preso dal cookie (`AuditTokenRefreshView._rinnova`).

### Cookie di refresh

Dal 2026-09-28 il refresh token non viaggia mai nel corpo, ne' in entrata ne'
in uscita: sta in un cookie che lo script della pagina non puo' leggere. La
sede unica di nome, attributi, lettura, scrittura e cancellazione e' il
building block `apps/core/api/refresh_cookie.py`.

| Attributo  | Valore                                                                                          |
| ---------- | ----------------------------------------------------------------------------------------------- |
| Nome       | `zeroerp_refresh`                                                                               |
| `HttpOnly` | sempre                                                                                          |
| `SameSite` | `Strict`                                                                                        |
| `Path`     | `/api/v1/` — il refresh serve anche a logout, cambio password e cambio emittente attivo, che stanno fuori da `/token/` |
| `Secure`   | setting `REFRESH_COOKIE_SECURE` (segue `SESSION_COOKIE_SECURE`: attivo fuori da `DEBUG`)       |
| `Max-Age`  | `SIMPLE_JWT.REFRESH_TOKEN_LIFETIME` (12 ore) contate dal rinnovo; il token dentro scade con la sessione |

Lo scrivono login e refresh dei tre canali, il cambio password e il cambio
emittente attivo; lo legge il logout, che lo cancella
([api_logout.md](api_logout.md)).

L'access token resta nel corpo, dura `SIMPLE_JWT.ACCESS_TOKEN_LIFETIME` =
**10 minuti**, e il frontend lo tiene solo in memoria, rinnovandolo in silenzio
dal cookie.

## Claim JWT custom

Oltre ai claim standard SimpleJWT (`token_type`, `exp`, `iat`, `jti`,
`user_id`), il JWT emesso da `MultiVesteTokenSerializer` contiene i claim seguenti.
Li inietta `emetti_refresh_veste(user, identita)`, la catena **unica** di chi apre una
sessione: il login e — dal 2026-09-24 — il cambio password
([api_token_cambio_password.md](api_token_cambio_password.md)).

| Claim               | Tipo   | Fonte                                             | Scopo                                                                                                                                                                        |
| ------------------- | ------ | ------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `identita_id`       | int    | `anagrafiche.identita_digitali.id`                | Discriminatore veste. Usato da `JwtAuditAuthentication` per popolare GUC `app.current_identita_id` + validare che l'identita sia ancora attiva                               |
| `ruolo_applicativo` | string | `anagrafiche.identita_digitali.ruolo_applicativo` | `OPERATORE` \| `CLIENTE` \| `FORNITORE_PORTALE` \| `API_CLIENT` (`DISABILITATO` non e' piu' un tipo di veste dal 2026-10-02, R-DB-1; `CLIENTE_PORTALE` e `SHOP_CUSTOMER` dal 2026-12-03). Letto da guard cross-namespace del refresh + esposto in `/me/` |
| `sid`               | uuid   | `SidTokenObtainPairSerializer.get_token`          | Session ID stabile (invariato tra rotazioni). Usato dall'audit sessioni                                                                                                      |
| `emittente_attivo_id` | int  | `EmittenteAttivoService.risolvi_per_login`        | **Opzionale, solo veste `OPERATORE`**: emittente attivo (impersonazione di scope). Claim assente = «Tutti gli emittenti». Popola la GUC `app.current_emittente_id`, rivalidata (emittente ancora attivo) a ogni richiesta |
| `user_id`           | int    | `auth_user.id`                                    | Standard SimpleJWT                                                                                                                                                           |

I claim sono iniettati sul **refresh token**; SimpleJWT li copia
automaticamente sull'access token via property `access_token` (eccezione:
i `no_copy_claims` standard `exp`, `jti`, `token_type`).

Le costanti Python per i claim custom vivono in
`apps/core/services/auth_constants.py`:

```python
JWT_CLAIM_IDENTITA_ID = "identita_id"
JWT_CLAIM_RUOLO_APPLICATIVO = "ruolo_applicativo"
JWT_CLAIM_SID = "sid"
JWT_CLAIM_EMITTENTE_ATTIVO_ID = "emittente_attivo_id"
```

**Mai hardcodare i nomi** nei consumer: importare le costanti.

## Guard applicati

### 1. Guard "veste" al login (MultiVesteTokenSerializer, §8.3.2)

Dopo la verifica credenziali (il solo `TokenObtainSerializer.validate` di
SimpleJWT, che non emette token), il serializer elenca le vesti
**utilizzabili** che la porta apre all'utente
(`AuthRepository.list_vesti_della_porta`: per il portale le decide il DB
dall'indirizzo della richiesta, `script.fn_vesti_della_porta`; una porta
sconosciuta o spenta risponde `E_PORTA_NON_TROVATA`) e le consegna alla view:
una veste scaduta non compare. Con una sola si entra, con più d'una si
sceglie (sopra). Se nessuna:

- **Esito**: `VesteNonAttivaError` → HTTP 403 `E_VESTE_NON_ATTIVA`
- **No autoblock**: `AuditTokenObtainPairView` intercetta l'eccezione
  prima del catch-all `AuthenticationFailed` e **non** chiama
  `registra_tentativo_login(successo=False)`. Un operatore che
  sbaglia namespace (es. tenta `/portale/token/`) non si autoblocca.

### 2. Guard cross-namespace al refresh (§8.3.5)

Prima della validazione SimpleJWT (`_rinnova`), `AuditTokenRefreshView.post()`
controlla l'header anti-CSRF, legge il refresh dal cookie, ne
estrae il claim `ruolo_applicativo` e verifica che
rientri nei tipi della porta chiamata (`ruoli_della_porta(porta)`):

- Refresh OPERATORE su `/portale/token/refresh/` → 403 `E_VESTE_NON_ATTIVA`
- Refresh OPERATORE su `/admin/token/refresh/` → OK
- Refresh nostro senza claim `ruolo_applicativo` → 403 `E_VESTE_NON_ATTIVA`
  (il guard gira **prima** della validazione SimpleJWT, che ruoterebbe il token).
- Refresh illeggibile o con una firma non nostra → 401 `E_AUTHENTICATION_FAILED`:
  la veste si legge solo da claim con la **firma verificata** (BB
  `claims_refresh_firmati`, lo stesso del logout; E-8, chiuso 2026-09-28).

Non c'e' escalation di privilegio (il claim veste viene dal token firmato),
ma chiude l'ambiguita' semantica cross-path.

### 2-bis. Veste non utilizzabile al refresh (D-5, 2026-10-02; date dal 2026-10-07)

Subito dopo il guard cross-namespace, e **prima** della rotazione,
`AuditTokenRefreshView.post()` controlla che la veste del claim `identita_id`
sia ancora utilizzabile sulla credenziale del token (`_veste_utilizzabile` →
`AuthRepository.get_veste_utilizzabile`: id della veste + `user_id` +
`script.fn_veste_utilizzabile`, lo stesso building block di `set_jwt_gucs`):

- Veste utilizzabile → si prosegue col rinnovo.
- Veste spenta, fuori dalle sue date (o, per l'operatore, col rapporto chiuso),
  inesistente o di un'altra credenziale, oppure claim
  `identita_id` assente → 401 `E_AUTHENTICATION_FAILED`, nessuna rotazione, e
  la sessione del token presentato (per `sid`) finisce in blacklist: una veste
  riaccesa dopo **non** la resuscita, si rientra col login.
- Guasto nella lettura della veste → l'errore propaga (500): il refresh non si
  concede su un dubbio.

La regola vale per **qualunque** strada spenga la veste (interruttore
«Accesso attivo», «Disabilita», portale, shop) e per una data che passa. Fino al 2026-10-02 il controllo
stava solo in `set_jwt_gucs`, dopo la rotazione, e un esito negativo era un
warning: la richiesta veniva rifiutata (401 `E_IDENTITA_NON_ATTIVA`, §3), ma il
refresh ruotava ancora.

### 3. Guard identita al request authenticated (§8.3.4)

Ad **ogni** richiesta con Bearer, `JwtAuditAuthentication.authenticate()`:

1. Estrae `identita_id` dal claim. Se assente → 401 `E_JWT_SENZA_IDENTITA`.
   Poi verifica il claim `sid`: se assente o vuoto → 401 `E_JWT_SENZA_SID`.
2. Query CTE che valida `(auth_user, identita_id)` con
   `script.fn_veste_utilizzabile` + popola 6 GUC di sessione in singola
   round-trip. Se count = 0 → 401 `E_IDENTITA_NON_ATTIVA`: una veste che
   scade a sessione aperta chiude la sessione alla richiesta successiva.
3. Setta marker `request._zeroerp_jwt_guc_set = True` per il reset
   simmetrico via middleware a response.

## Codici errore

| Codice                    | HTTP | UI action         | Quando                                                                         | Policy        |
| ------------------------- | ---- | ----------------- | ------------------------------------------------------------------------------ | ------------- |
| `E_AUTHENTICATION_FAILED` | 401  | show_error_banner | Credenziali errate; refresh senza cookie `zeroerp_refresh` o con refresh non valido/scaduto/in blacklist; refresh di una veste non utilizzabile (§2-bis) | Pre-esistente |
| `E_NOT_AUTHENTICATED`     | 401  | show_error_banner | Header `Authorization` assente su endpoint protetto                            | Pre-esistente |
| `E_PERMISSION_DENIED`     | 403  | show_error_banner | Refresh senza header `X-Requested-With: XMLHttpRequest` (anti-CSRF)            | 2026-09-28    |
| `E_VESTE_NON_ATTIVA`      | 403  | show_error_banner | Utente senza una veste utilizzabile (accesa e nelle sue date) del namespace chiamato (login) / refresh cross-namespace | §8.3.2        |
| `E_JWT_SENZA_IDENTITA`    | 401  | redirect_login    | JWT senza claim `identita_id` (token pre-refactor)                             | §8.3.4        |
| `E_JWT_SENZA_SID`         | 401  | redirect_login    | JWT senza claim `sid` (o con `sid` vuoto)                                      | —             |
| `E_IDENTITA_NON_ATTIVA`   | 401  | redirect_login    | `identita_id` non corrisponde a una veste utilizzabile (spenta, fuori date, rapporto chiuso) | §8.3.4        |
| `E_CREDENZIALE_BLOCCATA`  | 403  | show_error_banner | Credenziale bloccata dall'amministratore: tutte le porte, non scade, il reset non la toglie | 2026-09-25 |
| `E_UTENTE_BLOCCATO`       | 403  | show_error_banner | Freno sulla **provenienza**: troppe password sbagliate di fila da questo IP (frase chiusa, i minuti restano nel contesto del DB) | Pre-esistente, per credenziale + provenienza dal 2026-09-25 |
| `E_LOGIN_ATTESA`          | 403  | show_error_banner | Attesa crescente sulla credenziale oltre il tetto di fallimenti da qualunque provenienza; non arriva da una provenienza **nota** (un accesso riuscito negli ultimi 30 giorni); i secondi nel `message` (⚠️ non in `detail`, che porta la causa del catalogo) | 2026-09-25 |
| `E_AUTH_CHIAMATA_NON_VALIDA` | 500 | show_error_banner | Provenienza (IP fidato) non ricavabile: il login si rifiuta prima di cercare lo username. Anche un `X-Pagina-Percorso` che non comincia con `/` | 2026-09-25 |

La classe di ogni codice sta in `apps/core/services/error_policies_generated.py`
(`CLASSE_PER_CODICE`), i tre `redirect_login` in
`apps/core/services/error_ui_overrides.py`, i messaggi in
`apps/core/services/error_messages_fallback.py`.

> Il 401 da token scaduto o invalido (`InvalidToken` di SimpleJWT) esce
> nell'envelope come `E_AUTHENTICATION_FAILED` (E-3, chiuso 2026-09-27).
>
> I tre rifiuti della credenziale sono 403, non 429: il 429 e' il throttle
> per IP, che il frontend intercetta prima di leggere il codice. Modello
> delle tre regole: [guida multi-face §3.1-bis](../../../guide/architettura-multi-face-auth.md).

## Audit sessione

A ogni login/refresh con successo, le view registrano eventi in
`dbops.sessioni_utente`:

- `record_login(user_id, request, jti)` dopo login
- `record_refresh(user_id, request, jti)` dopo refresh

Prima dell'INSERT, le view popolano manualmente le GUC di sessione
tramite `set_jwt_gucs(username, user_id, identita_id, request)`:
senza questo passaggio i trigger di audit scriverebbero
`user_insert = 'zeroerp_app'` invece dell'username effettivo (il login
**non** passa dalla DRF auth chain, quindi `JwtAuditAuthentication`
non e' in gioco).

Se `set_jwt_gucs` ritorna `False` (identita_id assente o identita
revocata), viene loggato `security.{login,refresh}_guc_mancate` e
l'audit procede comunque con GUC vuote.

## Regole

- **Rename breaking (§8.3.1)**: il vecchio path `/api/v1/auth/token/`
  non esiste piu'. I client devono aggiornarsi a `/api/v1/admin/token/`.
  Nessun alias/grace period.
- Le view base `AuditTokenObtainPairView` e `AuditTokenRefreshView` sono
  **astratte**: registrarne una direttamente in una rotta fa sollevare
  `RuntimeError` al primo `post()` (guardia esplicita, non un `assert`).
  Usare SEMPRE le subclass namespace-specific.
- Il claim `sid` e' preservato da `SidTokenObtainPairSerializer`: il
  `MultiVesteTokenSerializer` eredita da Sid (non da `TokenObtainPairSerializer`
  diretto) — senza questa catena l'audit sessioni si romperebbe.
- Il throttle `LoginRateThrottle` (per IP; tasso da `DJANGO_API_LOGIN_THROTTLE_RATE`, default `5/5m`) e' applicato
  su **tutte e 3** le view di login (ereditato da `AuditTokenObtainPairView`).
  ⚠️ E' una regola diversa dal freno sulla provenienza (N password sbagliate
  sulla **stessa credenziale** dallo stesso IP): il throttle ferma chi inonda
  l'endpoint, il freno chi prova una credenziale.

## Dipendenze DB

| Tabella/Funzione                     | Schema        | Ruolo                                                                                                          |
| ------------------------------------ | ------------- | -------------------------------------------------------------------------------------------------------------- |
| `anagrafiche.identita_digitali`      | `anagrafiche` | Bridge auth_user ↔ soggetto_ruolo per veste. `UNIQUE(auth_user_id, ruolo_applicativo) WHERE attivo` post migration 20260420 |
| `django.auth_user`                   | `django`      | Credenziali                                                                                                    |
| `dbops.sessioni_utente`              | `dbops`       | Audit login/refresh                                                                                            |
| `script.fn_check_blocco_login`       | `script`      | Blocco dell'admin, freno per provenienza, attesa — prima della password                                        |
| `script.fn_registra_tentativo_login` | `script`      | Esito del tentativo per credenziale + provenienza                                                              |
| `script.fn_get_deve_cambiare_password` | `script`    | Cambio password obbligatorio della credenziale                                                                 |

## File backend

| File                                            | Ruolo                                                                                                                                                                                                                               |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `apps/core/api/auth_views.py`                   | `AuditTokenObtainPairView` (astratta) + 3 subclass login; `AuditTokenRefreshView` (astratta) + 3 subclass refresh; `apri_sessione` e `apri_sessione_o_scelta` (la sessione o la scelta della veste, `chiudi_accesso_riuscito`); la veste del guard del refresh da `claims_refresh_firmati` di `refresh_cookie.py` |
| `apps/core/api/multi_veste_token_serializer.py` | `MultiVesteTokenSerializer` + 3 subclass (Admin/Portale/Shop), `VesteNonAttivaError`, `emetti_refresh_veste`                                                                                                                         |
| `apps/core/api/secondo_fattore_token_views.py`  | Il secondo passo (codice), per porta                                                                                                                                                                                                 |
| `apps/core/api/scelta_veste_views.py`           | Il passo della scelta della veste, per porta (`AuditSceltaVesteTokenView`), e la veste della sessione (`VesteDiSessioneView`, `/core/me/veste/`)                                                                                    |
| `apps/core/services/sfida_secondo_fattore.py`   | Le sfide firmate, specie `CODICE` e `SCELTA`                                                                                                                                                                                         |
| `apps/core/api/jwt_audit_authentication.py`     | `JwtAuditAuthentication` (legge claim + popola GUC), `set_jwt_gucs`, `JwtSenzaIdentitaError`, `IdentitaNonAttivaError`                                                                                                              |
| `apps/core/api/token_serializers.py`            | `SidTokenObtainPairSerializer` (parent di MultiVeste, aggiunge `sid`)                                                                                                                                                               |
| `apps/core/db/auth_repository.py`               | `list_vesti_della_porta`, `get_veste_utilizzabile`, `get_identita_dettaglio`, `check_blocco_login`, `registra_tentativo_login`, `get_deve_cambiare_password`                                                                                          |
| `apps/core/services/auth_constants.py`          | Costanti `JWT_CLAIM_*` + `RUOLO_APPLICATIVO_*`; `RUOLI_DELLA_PORTA`, `ruoli_della_porta`, `porta_di_login`                                                                                                                           |
| `apps/core/services/error_policies_generated.py` | Classe di `E_VESTE_NON_ATTIVA`, `E_JWT_SENZA_IDENTITA`, `E_JWT_SENZA_SID`, `E_IDENTITA_NON_ATTIVA` (`CLASSE_PER_CODICE`)                                                                                                             |
| `apps/core/api/error_responses.py`              | `drf_exception_handler` — priorita' a `default_code` E_* delle subclass AuthenticationFailed                                                                                                                                        |
| `backend/zeroerp_backend/urls.py`               | 12 route registrate: 3 login, 3 refresh, 3 `token/secondo-fattore/`, 3 `token/veste/` (`/core/me/veste/` sta in `apps/core/api/urls_v1.py`)                                                                                                                                   |

## Note di migrazione

- Pre-§8.3: esistevano solo `POST /api/v1/auth/token/` e `/refresh/`, senza
  claim custom nel JWT. Tutti gli utenti con credenziali valide ottenevano
  accesso indistintamente.
- Post-§8.3: il path originale e' stato rimosso (no alias). I 3 namespace
  isolano i canali. I claim custom (`identita_id`, `ruolo_applicativo`)
  permettono a `JwtAuditAuthentication` di distinguere la veste su ogni
  request, sostituendo il vecchio approccio "prima identita attiva"
  ambiguo col modello 1:N.
- Token pre-refactor (senza `identita_id`) vengono rifiutati con
  `E_JWT_SENZA_IDENTITA` (401) — richiesto nuovo login. Grace period 0.
- 2026-11-28 (B5 di brief-db-accessi-area-clienti §5.5.8): con più vesti
  utilizzabili sulla porta il login non prende più «la prima»
  (`find_veste_utilizzabile_per_ruoli`, `ORDER BY id LIMIT 1`) e fa scegliere;
  il serializer non emette token; nascono il passo della scelta e
  `/core/me/veste/`. Le sfide del secondo fattore aperte al rilascio restano
  valide (stesso sale).

## Documenti correlati

- [Auth Views Audit](auth_views_audit.md) — architettura audit sessioni
- [API User Profile](api_user_profile.md) — `/me/` che espone il blocco `identita`
- [API Invito Operatore](api_invito_operatore.md) — invito + attivazione operatori
- [API Password Reset](api_password_reset.md) — reset password
- [WIP Multi-face Auth](../../../dev/work-done/2026/pr-b-shop-b2c-cambio-modello.md) §8 PR-B1
