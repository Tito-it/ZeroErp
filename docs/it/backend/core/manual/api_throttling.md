# API throttling (Core Django)

## Scopo
Limitare burst di chiamate sugli endpoint search per proteggere backend e DB, e i
tentativi ripetuti sugli endpoint anonimi di login e reset password.

## Contesto
Implementazione in `apps/core/api/throttling.py`:

| Classe | Scope | Rate | Chiave | Dove si applica |
|---|---|---|---|---|
| `SearchBurstRateThrottle` | `search_burst` | da settings (vedi sotto) | IP | default DRF (`DEFAULT_THROTTLE_CLASSES`), attivo solo sulle view con `is_search_endpoint = True` |
| `LoginRateThrottle` | `login` | `5/5m` (default; env `DJANGO_API_LOGIN_THROTTLE_RATE`) | IP | viste di login (`auth_views.py`) |
| `SecondoFattoreRateThrottle` | `login_secondo_fattore` | `5/5m` (default; env `DJANGO_API_SECONDO_FATTORE_THROTTLE_RATE`) | IP | secondo passo del login (`secondo_fattore_token_views.py`). ⭐ Contatore suo: condiviso con `login`, ogni accesso col secondo fattore ne consumava due (2026-10-02) |
| `SceltaVesteRateThrottle` | `login_scelta_veste` | `5/5m` (default; env `DJANGO_API_SCELTA_VESTE_THROTTLE_RATE`) | IP | passo della scelta della veste del login (`scelta_veste_views.py`, 2026-11-28). Contatore suo per la stessa ragione del secondo passo: chi ha più vesti fa un passo in più |
| `PasswordResetRateThrottle` | `password_reset` | `3/15m` (fisso nella classe) | IP | **richiesta** del link di reset (`PasswordResetRequestView`): manda un'email a chi digita un nome, quindi stretto |
| `PortaRateThrottle` | `porta` | `60/1m` (fisso nella classe) | IP | la domanda «da quale porta entro?» (`GET /core/porta/`, `PortaDellaPaginaView`, 2026-12-04): la pagina la chiede a ogni avvio, quindi largo; contatore suo, non consuma i tentativi del login |
| `ConfermaTokenRateThrottle` | `conferma_token` | `10/15m` (fisso nella classe) | IP | **conferma con un link**: nuova password del reset (`PasswordResetConfirmView`), attivazione dell'invito, per tutte le porte (`AttivazioneVesteView`), e link della domanda d'iscrizione (il POST di `IscrizioneTokenView`, 2026-12-08; il GET della verifica ha il suo, qui sotto). ⭐ Contatore suo (2026-10-02): condiviso con la richiesta, una password rifiutata dalle regole consumava uno dei tre tentativi. Il token, lungo, monouso e con scadenza, resta la vera protezione |
| `VerificaTokenRateThrottle` | `verifica_token` | `10/15m` (fisso nella classe) | IP | l'**apertura del link di reset** (`PasswordResetValidateView`, 2026-12-10): un link non valido scrive una riga nel giornale degli errori del DB, e la pagina è anonima. Contatore suo: riaprire il link non consuma i tentativi della conferma |
| `VerificaLinkIscrizioneRateThrottle` | `verifica_link_iscrizione` | `30/15m` (fisso nella classe) | IP | la **verifica del link d'iscrizione** (il GET di `IscrizioneTokenView`, 2026-12-10), per la stessa ragione. Più largo: la pagina ri-verifica il link dopo ogni conferma fallita. ⚠️ Nelle pagine dei link un 429 non vuol dire «link non valido»: la pagina dice di riprovare, e dopo una conferma fallita lascia il form. Lo stesso vale per la rete che manca e per un guasto del server (BB frontend `chiaveLinkNonVerificato`) |
| `IscrizioneRateThrottle` | `iscrizione` | `3/15m` (fisso nella classe) | IP | la **domanda d'iscrizione da sé** (`POST /auth/iscrizione/`, `IscrizioneDomandaView`, 2026-12-08): manda un'email a chi digita un indirizzo, quindi stretto come il reset. Accanto al freno del DB sulla provenienza (`fn_registra_iscrizione`) |
| `ModuloIscrizioneRateThrottle` | `modulo_iscrizione` | `60/1m` (fisso nella classe) | IP | le **letture del modulo d'iscrizione** (`GET /auth/iscrizione/modulo/`, `comuni/`, `codici-postali/`, `stradario/`, `stradario-generale/`, 2026-12-08): la pagina le chiede mentre si scrive, quindi largo; contatore suo, non consuma le domande |

`LoginRateThrottle`, `SecondoFattoreRateThrottle`, `SceltaVesteRateThrottle`, `PasswordResetRateThrottle`, `PortaRateThrottle`, `ConfermaTokenRateThrottle`, `VerificaTokenRateThrottle`, `VerificaLinkIscrizioneRateThrottle`, `IscrizioneRateThrottle` e `ModuloIscrizioneRateThrottle` derivano da `AnonRateThrottle`, con un
parsing del rate che accetta anche periodi in minuti/ore (`5m`, `15m`, `1h`). Una view che
dichiara `throttle_classes` sostituisce il default.

**Quale «IP».** Tutte le classi prendono la chiave da `get_client_ip`
(`apps/core/services/request_context.py`), non dalla lettura propria di DRF: il valore
di `X-Forwarded-For` di cui fidarsi lo decide il setting obbligatorio
`TRUSTED_PROXY_COUNT` (env `DJANGO_TRUSTED_PROXY_COUNT`, 1 con Nginx), contando **da
destra**. I valori a sinistra li scrive il client, e cambiarli non dà un contatore nuovo.
Le richieste di cui l'IP non si ricava condividono un contatore solo (`ip-sconosciuto`).
⭐ Un indirizzo **IPv6 conta per la sua rete /64** (`chiave_di_provenienza`, 2026-12-25): gli ultimi
64 bit li sceglie la macchina, e con l'indirizzo intero nessun contatore scatterebbe mai. Un IPv4
scritto in forma IPv6 (`::ffff:1.2.3.4`) torna IPv4. La stessa chiave vale per il freno del login a DB.
Registri e audit tengono l'indirizzo intero.
⛔ Un throttle nuovo deriva da queste classi: `get_ident` di DRF, con `NUM_PROXIES` non
impostato, userebbe l'header intero.

⚠️ **`LoginRateThrottle` non e' il freno dei tentativi falliti.** Conta le
**richieste** per IP, qualunque credenziale provino: ferma chi inonda l'endpoint.
Il freno per credenziale + provenienza (DB, `config.credenziali`) conta le
**password sbagliate** su una credenziale: ferma chi la prova. Due regole, anche
se oggi i numeri (5 e 5) coincidono — vedi
[guida multi-face §3.1-bis](../../../guide/architettura-multi-face-auth.md).

Il resto di questo documento riguarda `SearchBurstRateThrottle`.

## Input
- Request API
- View DRF con attributo `is_search_endpoint = True`

## Output
- Applicazione rate limit scope `search_burst`.
- Nessun throttling automatico sulle view che non marcano `is_search_endpoint`.

## Regole
- Attivazione selettiva: il throttle opera solo su endpoint search dichiarati.
- Configurazione rate da settings:
  - env `DJANGO_API_SEARCH_THROTTLE_RATE`
  - default `30/min`.
- Login, secondo passo e scelta della veste hanno il loro ritmo, per IP: env
  `DJANGO_API_LOGIN_THROTTLE_RATE`, `DJANGO_API_SECONDO_FATTORE_THROTTLE_RATE` e
  `DJANGO_API_SCELTA_VESTE_THROTTLE_RATE`, default `5/5m`. ⚠️ Il default è il presidio di produzione contro i tentativi a
  raffica: si alzano **solo in sviluppo**, dove gli smoke chiamano da un IP solo
  (2026-10-13: metà del giro degli smoke era attesa sui freni).
- In superamento limite, DRF risponde con `429`.
- Ogni limite che scatta scrive nel log `security` (WARNING) `security.limite_frequenza scope=<scope> provenienza=<IP fidato> path=<path> attesa_s=<secondi>`, dalla base comune dei throttle (`_ClientIpIdentMixin.allow_request`), quindi per tutti gli scope. È l'unica traccia di un 429 sugli endpoint anonimi (login, secondo passo, reset): `dbops.request_log` registra le sole richieste autenticate (dal 2026-10-02). ⭐ **Una riga per episodio di blocco**, non una per richiesta respinta: la prima scrive e mette in cache un segnaposto (`throttle_log_<scope>_<ident>`, `cache.add`, atomico fra i worker) che dura quanto l'attesa; finito il blocco, il successivo ha di nuovo la sua riga. Sotto una raffica, chi martella l'endpoint non decide quanto log si scrive.

## Dipendenze DB
- Nessuna diretta.

## Note di migrazione
- Per nuove API search, impostare sempre `is_search_endpoint = True`.
- Per endpoint write, valutare throttling dedicato separato da quello search.
