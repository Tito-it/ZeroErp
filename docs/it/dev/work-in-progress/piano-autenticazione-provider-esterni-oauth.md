# Piano — Autenticazione tramite provider esterni (OAuth/OIDC)

> **⏭️ Chi riparte — aggiornato al 2026-12-08**
>
> Riparte: **Tid**, con le domande aperte di §F (Q-4, Q-5, Q-7, Q-8-bis, Q-11). Nessuno sviluppa prima.
>
> | # | Chi | Che cosa | Dove | Aspetta |
> | --- | --- | --- | --- | --- |
> | 1 | Tid | Decide Q-4, Q-5, Q-7, Q-8-bis, Q-11; conferma Q-10 | §F | — |
> | 2 | Tid | Ok esplicito alla dipendenza `django-allauth` al momento di aggiungerla | §B.3.1 | 1 |
> | 3 | sessione DB | Brief DB: la tabella del collegamento, i metodi di accesso, il guard, i codici errore | §D | 1 |
> | 4 | BE/FE | Fasi di §C, in ordine | §B.3, §B.4 | 3 |
>
> Decisioni aperte di Tid: Q-4, Q-5, Q-7, Q-8-bis, Q-11 (Q-10 da confermare). Lavoro da committare:
> il riallineamento del 2026-12-08 di questo documento.
>
> **Brief vicini verificati** (2026-12-08):
> [analisi-modello-area-clienti](analisi-modello-area-clienti.md): decide D-M5 e D-M9, che chiudono
> Q-9 e metà di Q-8 (§B.0); resta il documento del modello dell'area clienti, questo resta quello
> dell'accesso col provider. [integrazione-server-mcp](integrazione-server-mcp.md): nomina OAuth solo
> come futuro trasporto del server MCP, tema diverso.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle tabelle e funzioni di §B.0, 2026-12-08):
> [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md): **lo sviluppo la
> contraddiceva**, nel testo dell'aprile/settembre (tre porte fisse, vesti `CLIENTE_PORTALE` e
> `SHOP_CUSTOMER`): il piano è stato riallineato alla guida in §B.0, ora **coerente**;
> [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md): coerente (credenziale,
> secondo fattore, token monouso); [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md),
> [contratto-guc-app](../../guide/contratto-guc-app.md), [emittenti-fiscali](../../guide/emittenti-fiscali.md):
> coerenti (il provider non tocca profili, GUC né porte); [storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md):
> da applicare alla tabella nuova (§B.2.1, D.2.d); le altre (pgTAP, processi pgAgent, soggetti e
> ruoli, note `_ultimo-super-admin` e `_sincronizzazione-accesso`) nominano `identita_digitali` per
> altro e non sono toccate. Quando la sede del collegamento è decisa (Q-4) lo script si rilancia
> sugli oggetti nuovi.
>
> **Tipo documento**: piano di lavoro (DB + backend + frontend).
>
> **Data**: 2026-10-02, riallineato al modello delle porte d'azienda il 2026-12-08 (§B.0) ·
> **Stato**: 📋 **PIANIFICATO — non in sviluppo.** Prima di partire si decidono le domande aperte di §F.
>
> **Da dove viene**: è la Parte B di
> [autenticazione-due-fattori-e-provider.md](../work-done/2026/autenticazione-due-fattori-e-provider.md),
> estratta il 2026-10-02 quando la Parte A (il secondo fattore TOTP) è stata costruita e quel
> documento archiviato (decisione di Tid). Il modello di partenza — una persona, una credenziale,
> più vesti; tre porte di login — sta nel §0 di quel documento e nella guida
> `guide/risorse-umane-e-accessi.md`; qui non si ripete.
>
> **Cosa c'è già, e OAuth riusa** (2026-10-02):
>
> * il **secondo passo del login**: dopo la prova giusta il login risponde con una **sfida
>   firmata** (porta, provenienza, scadenza) e il JWT nasce solo dopo il codice
>   (`apps/core/api/secondo_fattore_token_views.py`, manuale
>   `backend/core/manual/api_multi_veste_token.md`). Il flusso OAuth arriva allo stesso punto:
>   credenziale trovata → blocco → veste della porta → secondo fattore se richiesto → JWT (§E);
> * il **cancello degli obblighi** (`apps/core/api/cancello_obblighi.py`): cambio password e
>   secondo fattore da configurare fermano ogni richiesta finché non si chiudono;
> * il **freno della credenziale** sulla coppia credenziale + provenienza, e i log di sicurezza
>   di ogni accesso sbagliato (`security.login_fallito`, `security.secondo_fattore_fallito`) e
>   di ogni limite di frequenza (`security.limite_frequenza`).
>
> **Prerequisito**: il piano accessi
> ([piano-be-fe-accessi-credenziale-e-vesti.md](../work-done/2026/piano-be-fe-accessi-credenziale-e-vesti.md)),
> per i lotti che toccano il ciclo di vita della credenziale.
>
> ⚠️ Il testo di §B è quello del 2026-09-25: i riferimenti al «2FA» e al «passo 2» che lì sono
> futuri oggi sono costruiti (sopra). Dove dissente dal codice, vale il codice.
>
> ⚠️ **Riallineamento del 2026-12-08.** Il §B era scritto su tre porte fisse (admin, portale, shop)
> e sulle vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER`. L'area clienti
> ([analisi-modello-area-clienti](analisi-modello-area-clienti.md), dal 2026-11-25) le ha
> sostituite con le porte d'azienda e la veste `CLIENTE`, ha costruito l'iscrizione da sé e ha
> deciso D-M5 e D-M9. Il modello di oggi, e ciò che cambia nel piano, sta in **§B.0**; le sezioni
> superate portano un ⚠️ che rimanda lì.

---

# Parte B — Autenticazione tramite provider esterni (OAuth/OIDC)

## B.0 Il modello di oggi, su cui il piano si appoggia (2026-12-08)

Fonte: [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §3.2, §7.3, §8.2;
il manuale `backend/core/manual/api_multi_veste_token.md`.

### B.0.1 Porte e vesti

* **La porta dell'operatore** apre la veste `OPERATORE` (`/api/v1/admin/token/`).
* **La porta di un'azienda** è un indirizzo, host o host più percorso
  (`anagrafiche.emittenti_fiscali_porte`), riconosciuto dall'host della richiesta più l'header
  `X-Pagina-Percorso`. Le vesti che apre le dice il DB, `script.fn_vesti_della_porta(credenziale,
  indirizzo)`: le `CLIENTE` sull'azienda della porta e le `FORNITORE_PORTALE`. Le rotte restano
  `/api/v1/portale/token/…`.
* **`SHOP_CUSTOMER` è ritirata**: `/api/v1/shop/token/` non apre nessuna veste, e che cosa diventa lo
  shop è da decidere (guida §7.3). Il piano non ha più una porta shop da servire.
* La veste porta l'azienda; la visibilità la decide il soggetto, non il canale.

**Cosa cambia nel piano.** La porta del callback OAuth non si ricava dal path dell'API, ma come al
login: host più percorso della pagina, e poi `fn_vesti_della_porta`. Il provider però accetta solo
redirect URI registrati uno per uno nella sua console, e le porte d'azienda sono **dati** (si aprono
e si spengono a programma acceso). Da qui **Q-11** (§F): un callback unico, con la porta
d'origine portata nello `state` firmato, oppure un redirect URI per porta.

### B.0.2 Il login a passi

L'ordine di oggi, con la password: freno e blocco della credenziale → password → **secondo fattore**
se la credenziale lo ha (sfida firmata, `…/token/secondo-fattore/`) → **scelta della veste** se la
porta ne apre più d'una (`…/token/veste/`; col secondo fattore attivo l'elenco dei soggetti arriva
solo dopo il codice) → JWT. Il cancello degli obblighi ferma poi ogni richiesta finché cambio password
o configurazione del secondo fattore non si chiudono.

Il provider sostituisce **solo** il passo della password; il resto del percorso è lo stesso, con gli
stessi punti di emissione (sfida, scelta, JWT). Il §E e il §B.3.5 vanno letti così.

### B.0.3 Le decisioni dell'area clienti che chiudono domande di questo piano

* **D-M5** (Tid, 2026-11-25): il secondo fattore è obbligatorio per chi entra per un'azienda; è della
  credenziale, quindi chi ha anche una veste aziendale lo usa sempre. ✅ (2026-12-18) **Costruita** col
  [brief-db-secondo-fattore-vesti-aziendali](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md), archiviato: `script.fn_totp_obbligatorio` ha un terzo
  motivo, `SOGGETTO`, per chi ha una veste `CLIENTE` o `FORNITORE_PORTALE` utilizzabile su un soggetto che
  non è un privato (ditta individuale compresa; D-SF-1 … D-SF-6), dopo `CREDENZIALE` e `PROFILO`. ⚠️ Fino al
  2026-12-18 qui c'era «decisa ma non ancora costruita».
* **D-M9** (Tid, 2026-11-28): il **privato** sceglie fra (a) un provider, e allora la sicurezza
  dell'accesso è del provider e l'email è già verificata, **senza** la nostra email di conferma;
  (b) email e password, col secondo fattore proposto con forza ma non imposto. Per le **aziende** il
  nostro secondo fattore resta obbligatorio anche dopo il provider. → **Q-9 decisa**; Q-8 decisa per
  il privato nuovo (§F, Q-8-bis per ciò che resta).
* **M-1** (2026-11-25): l'email resta la chiave d'ingresso. Il rischio di §B.5.2 resta intero.
* **R-2**: il cliente già in anagrafica si aggancia da solo solo se l'email è già fra i suoi contatti,
  altrimenti diventa una richiesta che l'operatore approva.

### B.0.4 Pezzi costruiti che il piano riusa

* L'**iscrizione da sé** (guida §8.2): `POST /api/v1/auth/iscrizione/`, il link
  `/api/v1/auth/iscrizione/{link,conferma}/`, `anagrafiche.fn_registra_iscrizione`,
  `fn_conferma_iscrizione`, il suo freno sulla provenienza. L'iscrizione via provider del privato
  (D-M9 a) è una variante di questa, non un percorso nuovo: cambia la prova dell'email.
* I **token monouso** in una sede sola (`config.token_monouso`): l'OTP via email del collegamento
  (§B.5.2) ci va dentro, come un tipo nuovo.
* Il **reset della password** oggi non tocca il dispositivo del secondo fattore
  (`password_reset_views.py`: azzera i freni, non il blocco né il TOTP): è la proposta di Q-10.
* Il **frontend**: la base del router viene dalla porta (`GET /api/v1/core/porta/`). Dal
  2026-12-11 anche il canale del form di login viene dalla porta (`canaleDellaPagina` in
  `core/portaDellaPagina.js`): è la stessa lettura che serve al bottone del provider.

## B.1 Obiettivo e scope

> ⚠️ Le porte non sono più «admin, portale, shop»: sono la porta dell'operatore e le porte
> d'azienda; lo shop non apre vesti (§B.0.1).

Entrare da una o più porte (admin, portale, shop) con un provider OAuth/OIDC
esterno: **Google**, **Microsoft**, **Apple**, estendibile (GitHub, LinkedIn,
IdP aziendali come Okta o un tenant Azure AD).

**Invariante**: il login esterno produce **lo stesso JWT interno** del login
con password (`identita_id`, `ruolo_applicativo`, `sid`). Permessi, GUC e guard
di rotta **non cambiano**.

⭐ **Cosa cambia col modello a credenziale.** Il provider autentica la
**persona**, cioè fa lo stesso lavoro della password: sostituisce la *prova di
possesso della credenziale*, non la scelta della veste, che resta della porta
come oggi. Da qui la domanda di fondo della parte B: il collegamento col
provider sta sulla **credenziale** o sulla **veste**? È **Q-4**. Lo schema qui
sotto è scritto nella forma «sulla credenziale», coerente con D-6 e D-10, ma
**non è deciso**.

## B.2 Schema DB proposto (da confermare dopo Q-4)

### B.2.1 Tabella del collegamento col provider

* [ ] **B.2.1** — Brief al team DB. Forma «sulla credenziale»:

```sql
CREATE TABLE config.credenziali_provider (
    id               BIGSERIAL PRIMARY KEY,
    auth_user_id     INTEGER NOT NULL,        -- FK → django.auth_user in 90_end (forma di casa)
    provider         VARCHAR(50)  NOT NULL,   -- 'google', 'microsoft', 'apple'
    provider_sub     VARCHAR(500) NOT NULL,   -- subject dell'IdP, stabile per provider
    provider_email   VARCHAR(254),            -- email al momento del collegamento (audit/UI)
    provider_name    VARCHAR(255),            -- nome visualizzato (audit/UI)
    attivo           BOOLEAN NOT NULL DEFAULT true,
    linked_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    ultimo_login_at  TIMESTAMPTZ,
    meta             JSONB NOT NULL DEFAULT '{}',
    -- audit standard; storicizzazione: vedi sotto
);

-- Un subject di un provider appartiene a una sola credenziale
ALTER TABLE config.credenziali_provider
  ADD CONSTRAINT uq_credenziali_provider_provider_sub UNIQUE (provider, provider_sub);
```

Nella forma alternativa «sulla veste», la FK punterebbe a
`identita_digitali.id`: la stessa persona dovrebbe collegare Google una volta
per porta.

**Perché così**:

* **UNIQUE `(provider, provider_sub)`**: un account Google porta a una sola
  credenziale; evita il collegamento ombra.
* **FK verso `django.auth_user` in `90_end`**, con `preCondition tableExists` e
  `MARK_RAN`, come `auth_totp_device` e `credenziali`: in CI la FK non c'è.
* **Storico**: a differenza di `credenziali` (che cambia a ogni password
  sbagliata), collegare e scollegare è un atto raro e da tracciare. ❓ Serve lo
  storico sulla riga oppure un registro di eventi? Lo decide il team DB, e
  `ultimo_login_at` non deve generare uno snapshot a ogni accesso.

### B.2.2 I metodi di accesso della credenziale

La versione di aprile aggiungeva `identita_digitali.login_methods TEXT[]`,
tenuto allineato da un trigger. Nel modello attuale i metodi sono della
**credenziale**, e un array derivato da un'altra tabella è una copia che può
divergere.

* [ ] **B.2.2** — ❓ **Q-5**: servono un campo derivato, o bastano la presenza
  di una password utilizzabile più le righe attive di `credenziali_provider`,
  letti da una funzione? Questa pagina propone la **funzione** (nessuna copia),
  ma la decisione è aperta.

### B.2.3 Guard: la credenziale non resta senza modo di entrare

* [ ] **B.2.3** — Brief DB: un guard che rifiuti lo scollegamento dell'ultimo
  provider quando la credenziale non ha una password utilizzabile. Errore
  `E_CREDENZIALE_SENZA_METODO_LOGIN`. Il guard va sulla **credenziale** (è lei
  che resta chiusa fuori), non sulla veste.

## B.3 Backend

### B.3.1 Dipendenze

* [ ] **B.3.1** — Da aggiungere a `backend/requirements.in` (⛔ ok esplicito di Tid):

| Pacchetto                        | Versione | Scopo                              |
| -------------------------------- | -------- | ---------------------------------- |
| `django-allauth[socialaccount]`  | >= 0.57  | Framework OAuth multi-provider     |
| `requests-oauthlib`              | >= 1.3   | Client OAuth per i flussi custom   |

`django-allauth` è preferito a `social-auth-app-django`: è mantenuto, supporta
PKCE nativamente, ha hook espliciti (`pre_social_login`) per agganciarsi alla
nostra risoluzione di credenziale e veste, e supporta OIDC discovery.

### B.3.2 Configurazione

* [ ] **B.3.2** — `settings.py`: `INSTALLED_APPS` (`allauth`,
  `allauth.account`, `allauth.socialaccount` + provider),
  `SOCIALACCOUNT_PROVIDERS` con client id e secret da variabili d'ambiente
  (`OAUTH_PKCE_ENABLED: True`), `SOCIALACCOUNT_ADAPTER =
  'apps.core.api.oauth_adapter.ZeroErpSocialAdapter'`,
  `SOCIALACCOUNT_AUTO_SIGNUP = False`. I segreti stanno in `.env` in sviluppo e
  in un secret manager in produzione; **mai** committati.

### B.3.3 Adapter: dal provider alla credenziale, poi alla veste

> ⚠️ **Superato in parte (2026-12-08), vedi §B.0.** La porta non si ricava dal path ma come al
> login (host più percorso della pagina, poi `script.fn_vesti_della_porta`; il trasporto della porta
> fino al callback è Q-11). Dopo la credenziale e il blocco vengono il secondo fattore e la scelta
> della veste (§B.0.2), non la veste diretta. Nella tabella sotto le vesti `CLIENTE_PORTALE` e
> `SHOP_CUSTOMER` non esistono più: la porta d'azienda apre `CLIENTE` e `FORNITORE_PORTALE`, la
> porta shop nessuna. La registrazione via provider del privato è decisa (D-M9 a, §B.0.3); resta
> Q-8-bis.

* [ ] **B.3.3** — `apps/core/api/oauth_adapter.py`, `pre_social_login`:
  1. ricava la porta dal path;
  2. cerca `(provider, sub)` in `credenziali_provider`;
  3. se lo trova ed è attivo, controlla il **blocco dell'admin** sulla
     credenziale (`fn_check_blocco_login`: il blocco vale da **ogni** porta e
     con **ogni** metodo, Q-7), poi risolve la veste della porta con la stessa
     logica di `MultiVesteTokenSerializer` (senza veste attiva:
     `VesteNonAttivaError`, come oggi);
  4. se non lo trova:
     * porta **admin** → rifiuto `E_OAUTH_OPERATORE_NON_INVITATO` (gli
       operatori si invitano; il primo accesso OAuth collega la credenziale
       creata dall'invito);
     * porte **portale/shop** → ❓ nuova registrazione, oppure collegamento a
       una credenziale esistente per email? Con l'email unica (D-9) il rischio
       di presa di possesso è concreto (§B.5.2): **Q-8**;
  5. aggiorna `ultimo_login_at` ed emette il JWT (B.3.5).

| Porta del callback           | Veste                                   | Registrazione autonoma? |
| ---------------------------- | --------------------------------------- | ----------------------- |
| `/api/v1/admin/oauth/`       | `OPERATORE`                             | ❌ solo invito          |
| `/api/v1/portale/oauth/`     | `CLIENTE_PORTALE`, `FORNITORE_PORTALE`  | ❓ Q-8                  |
| `/api/v1/shop/oauth/`        | `SHOP_CUSTOMER`                         | ❓ Q-8                  |

### B.3.4 Endpoint OAuth per porta

> ⚠️ **Da rivedere dopo Q-11 (2026-12-08).** Le rotte `/{porta}/oauth/…` presuppongono una porta
> per prefisso; con le porte d'azienda la porta è un dato (§B.0.1). Il callback, dopo la
> credenziale, risponde come il login a password: sfida del secondo fattore (obbligatoria per le
> vesti aziendali, D-M5/D-M9), poi la scelta della veste se la porta ne apre più d'una, poi il JWT.

* [ ] **B.3.4**:
  * `GET /api/v1/{porta}/oauth/<provider>/authorize/`: redirect al provider;
    `state` e PKCE generati lato server e salvati in Redis (TTL 10 minuti,
    chiave `oauth_state:<uuid>`);
  * `GET /api/v1/{porta}/oauth/<provider>/callback/`: scambio del code,
    risoluzione (B.3.3), JWT. Se serve il secondo fattore (Q-9) risponde con la
    **sfida firmata** del secondo passo, come il login con password
    (`two_factor_required` + `sfida`, poi `/{porta}/token/secondo-fattore/`: esiste dal
    2026-10-02, `secondo_fattore_token_views.py`);
  * `POST /api/v1/auth/oauth/<provider>/link/`: collegamento da un utente già
    entrato (§B.5.2);
  * `POST /api/v1/auth/oauth/<id>/unlink/`: scollegamento (dall'utente stesso
    o dall'admin), soggetto al guard di §B.2.3.

### B.3.5 Emissione del JWT dopo OAuth

> ⚠️ (2026-12-08) Il punto in cui il provider entra non è l'emissione del JWT ma il **primo passo**:
> la prova della credenziale. Da lì il percorso è quello di oggi (sfida, scelta, JWT, §B.0.2),
> senza un secondo punto di emissione.

* [ ] **B.3.5** — Un metodo di `MultiVesteTokenSerializer` (o un helper
  condiviso con il login a password) che emetta la coppia di token per una
  credenziale e una porta **senza** verificare la password. Resta **una sola**
  risoluzione della veste e **un solo** punto di emissione, con metadati di
  sessione `metodo_login = 'oauth_<provider>'`.

### B.3.6 Codici errore

* [ ] **B.3.6** — In `codici_errore.csv` (con la rigenerazione di policy e ripiego):
  `E_OAUTH_STATE_INVALIDO`, `E_OAUTH_CODE_SCAMBIO_FALLITO`,
  `E_OAUTH_PROVIDER_SUB_MANCANTE`, `E_OAUTH_EMAIL_NON_VERIFICATA`,
  `E_OAUTH_OPERATORE_NON_INVITATO`, `E_OAUTH_MAPPING_GIA_LINKATO`,
  `E_OAUTH_PROVIDER_DISABILITATO`, `E_CREDENZIALE_SENZA_METODO_LOGIN`.

## B.4 Frontend

> (2026-12-11) Sulla porta d'azienda il form di login usa il canale del portale (§B.0.4), e il bottone del
> provider usa lo stesso. ⚠️ Il cliente entra davvero solo con R-PROFILO-1 di `brief-db-accessi-area-clienti`. La rotta dei provider segue Q-11.

* [ ] **B.4.1** — `LoginView.vue`: la sezione «Oppure accedi con» mostra i
  provider configurati **per quella porta** (`/api/v1/{porta}/oauth/providers/`).
  Il clic avvia un redirect vero del browser (non una chiamata XHR). Al ritorno
  il backend consegna il JWT al frontend. ❓ Come consegnarlo (frammento
  dell'URL o cookie di breve durata) è da decidere insieme al trasporto dei
  token di oggi.
* [ ] **B.4.2** — «Account collegati» nella sezione Sicurezza del profilo:
  elenco dei provider (provider, email, collegato il, ultimo accesso),
  «Collega…» e «Scollega», con avviso se lo scollegamento lascerebbe la
  credenziale senza modo di entrare.
* [ ] **B.4.3** — Pannello operatore (admin): i metodi di accesso **della
  credenziale** (password, provider, 2FA) e «Scollega provider» d'emergenza.

## B.5 Sicurezza — punti critici

### B.5.1 State CSRF e PKCE

`state` casuale di 32 byte URL-safe, in Redis con TTL 10 minuti, legato alla
sessione. PKCE su tutti i provider che lo supportano; con Apple è obbligatorio.

### B.5.2 Collegamento sicuro

**Lo scenario**: Mario ha la password su `mario@example.com`; qualcuno crea
`mario@example.com` presso un provider e prova a collegarlo. Collegare **per
email** significa consegnargli l'account. Con portale e shop che entrano per
email (D-9), l'email è una chiave: il rischio è maggiore, non minore. (2026-12-08: D-9 vale oggi come
M-1 dell'area clienti, «l'email resta la chiave d'ingresso», §B.0.3.)

**Decisione di aprile, confermata**: **mai** collegare automaticamente per
email. Il collegamento richiede sempre una di queste due cose:

* un utente già entrato con la password, più una conferma tramite OTP via email;
* per gli operatori, un collegamento preparato dall'admin al momento
  dell'invito.

### B.5.3 Revoca lato provider

Se il provider disabilita l'account, il JWT resta valido fino alla scadenza.
Si può ricontrollare presso il provider a ogni refresh (+1 chiamata), oppure
usare i webhook di revoca (fuori MVP). Il **blocco dell'admin** della
credenziale resta il modo immediato per chiudere, da ogni porta e con ogni
metodo.

### B.5.4 Email non verificata

Se il provider non dichiara `email_verified`, il login è rifiutato con
`E_OAUTH_EMAIL_NON_VERIFICATA`, su tutte le porte.

### B.5.5 GDPR (documentazione, non codice)

* [ ] **B.5.5** — Informativa privacy (quali dati del provider si conservano),
  DPA con i provider, prova del consenso (`linked_at` +
  `meta.consent_text_version`), diritto all'oblio (cancellazione del
  collegamento, e dello storico se c'è).

## B.6 Test

* [ ] **B.T.1** — Callback simulato: credenziale trovata, veste della porta
  risolta, JWT con i claim giusti.
* [ ] **B.T.2** — Porta admin senza invito → `E_OAUTH_OPERATORE_NON_INVITATO`.
* [ ] **B.T.3** — `state` scaduto → `E_OAUTH_STATE_INVALIDO`.
* [ ] **B.T.4** — Email non verificata → `E_OAUTH_EMAIL_NON_VERIFICATA`.
* [ ] **B.T.5** — Collegamento da utente entrato: OTP chiesto, verificato,
  collegamento creato.
* [ ] **B.T.6** — Scollegamento dell'ultimo metodo → `E_CREDENZIALE_SENZA_METODO_LOGIN`.
* [ ] **B.T.7** — 2FA dopo OAuth (Q-9): il callback emette il `two_factor_token`, non il JWT.
  ⚠️ (2026-12-08) Oggi è la **sfida** (`two_factor_required` + `sfida`), e Q-9 è decisa (D-M9):
  la si prova sulla veste aziendale, e si prova che il privato entrato col provider non la riceve.
* [ ] **B.T.11** — Porta d'azienda con più vesti utilizzabili: dopo il provider (e il secondo
  fattore) arriva la scelta della veste, non il JWT (§B.0.2).
* [ ] **B.T.12** — Porta spenta o indirizzo che non è una porta → `E_PORTA_NON_TROVATA`, come
  con la password.
* [ ] **B.T.8** — Lo stesso `provider_sub` non si collega a due credenziali (UNIQUE).
* [ ] **B.T.9** — Credenziale bloccata dall'admin → il login OAuth è rifiutato.
* [ ] **B.T.10** — Credenziale collegata senza la veste della porta →
  `VesteNonAttivaError`, come con la password.

## B.7 Infrastruttura

* **Variabili d'ambiente**: `OAUTH_GOOGLE_CLIENT_ID/SECRET`,
  `OAUTH_MICROSOFT_CLIENT_ID/SECRET/TENANT`,
  `OAUTH_APPLE_TEAM_ID/KEY_ID/PRIVATE_KEY_PATH`,
  `OAUTH_REDIRECT_URI_{ADMIN,PORTALE,SHOP}`. ⚠️ (2026-12-08) Superato: le porte d'azienda sono
  dati, il numero e la forma dei redirect URI li decide Q-11.
* **Console dei provider**: redirect URI in whitelist per ogni ambiente.
* **Redis**: quello che c'è (`django_redis`, `REDIS_URL`); in CI si usa
  `LocMemCache`, e per lo `state` basta.

---


# C. Stima e ordine consigliato

> ⚠️ (2026-12-08) Le fasi B.2 e B.4 nominano portale e shop: si leggono «porte d'azienda» (clienti
> e fornitori) e «iscrizione via provider del privato» (D-M9 a, §B.0.3). La porta shop non c'è più.

| Fase                                                          | Sprint | Complessità |
| ------------------------------------------------------------- | :----: | ----------- |
| **B.1 MVP OAuth** — Google sulla porta admin                  |   1    | Bassa-Media |
| **B.2** — Microsoft + porta portale                           |   1    | Bassa       |
| **B.3** — Collega/scollega + conferma OTP                     |  ~1    | Media       |
| **B.4** — Shop con registrazione autonoma + Apple (se Q-8 la ammette) |   1    | Media       |
| **B.5** — Rafforzamento: validazione al refresh, revoca, WebAuthn |   2+   | Alta        |

**Ordine**: si decide §F, poi il brief DB di §D, poi le fasi in ordine. Il secondo passo del
login e il cancello, che servono anche all'OAuth, esistono già.

---

# D. Brief DB (da passare al team DB, dopo §F)

* [ ] **D.2.a** — La tabella del collegamento col provider (§B.2.1), nella sede
  decisa da Q-4, con UNIQUE `(provider, provider_sub)` e FK in `90_end`.
* [ ] **D.2.b** — I metodi di accesso della credenziale (§B.2.2, Q-5).
* [ ] **D.2.c** — Il guard contro la credenziale senza metodo di accesso (§B.2.3).
* [ ] **D.2.d** — Storico o registro di eventi per collegamenti e scollegamenti.
* [ ] **D.2.e** — I codici errore (§B.3.6) in `codici_errore.csv`.

I changeSet seguono le convenzioni di
[linee-guida-sql.md](../../linee-guida-sql.md) e, per i guard,
[linee-guida-trigger.md](../../linee-guida-trigger.md).

---

# E. 2FA e OAuth insieme

* **Tutti e due sono della credenziale**: il 2FA protegge la persona, OAuth è
  un altro modo per dimostrare di essere lei. Il flusso composto è: OAuth →
  credenziale trovata → controllo del blocco → veste della porta → TOTP (se
  richiesto) → JWT. ⚠️ (2026-12-08) L'ordine di oggi è: OAuth → credenziale →
  blocco → TOTP (se `script.fn_totp_obbligatorio` lo chiede) → scelta della veste
  se più d'una → JWT (§B.0.2). ⚠️ (2026-12-14) Fino al 2026-12-14 qui c'era «TOTP
  (obbligatorio per le vesti aziendali, D-M5; non per il privato entrato col
  provider, D-M9)» come se valesse già. ✅ (2026-12-18) L'obbligo per le vesti
  aziendali (D-M5) è costruito: è il motivo `SOGGETTO` di `script.fn_totp_obbligatorio`
  ([brief-db-secondo-fattore-vesti-aziendali](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md), §B.0.3), e vale anche per chi
  entrerà col provider. Il privato entrato col provider resta senza il nostro obbligo (D-M9).
* Chi ha password e Google collegato continua a entrare con l'una se l'altra
  viene tolta; il guard di §B.2.3 impedisce di toglierle tutte.
* I codici di recupero valgono qualunque sia il metodo di accesso.
* **Il blocco dell'admin vale per tutti i metodi e per tutte le porte.**

---


# F. Domande aperte (da decidere con Tid prima dello sviluppo)

Le domande del secondo fattore (Q-1, Q-2, Q-3, Q-6) sono chiuse e stanno nel documento
d'origine. Restano queste; la Q-10 è di fatto decisa (il reset della password non tocca il
dispositivo) e va solo confermata. Il 2026-12-08: Q-9 e metà di Q-8 risultano decise dall'area
clienti (D-M9), nascono Q-8-bis e Q-11.

| # | Domanda | Possibili risposte | Dove pesa |
| --- | --- | --- | --- |
| **Q-4** | **Il collegamento col provider sta sulla credenziale o sulla veste?** | credenziale (un collegamento per persona, coerente con D-6 e D-10), oppure veste (un collegamento per porta) | B.2.1, B.3.3, D.2.a |
| **Q-5** | **I metodi di accesso sono un campo o una lettura?** | un campo derivato mantenuto da trigger, oppure una funzione che li calcola | B.2.2, D.2.b |
| **Q-7** | **Blocco dell'admin e OAuth**: la credenziale bloccata resta chiusa anche via provider? (Proposta: sì.) E il cambio password obbligatorio vale per chi entra solo via provider? | sì / no; per il cambio password: si ignora, oppure si chiede lo stesso | B.3.3, B.T.9 |
| ~~**Q-8**~~ | ~~**Registrazione autonoma via provider su portale e shop**: si ammette? Se l'email esiste già come credenziale, cosa succede?~~ ✅ **Decisa per il privato nuovo** da D-M9 (a) (Tid, 2026-11-28, §B.0.3): si iscrive col provider, senza la nostra email di conferma. Il resto è Q-8-bis | nessuna registrazione autonoma; oppure registrazione solo con email nuova; mai il collegamento automatico per email (§B.5.2) | B.3.3, B.4, §C fase B.4 |
| **Q-8-bis** | **Ciò che D-M9 non dice** (2026-12-08): (1) l'email del provider è già di una credenziale, o è fra i contatti di un cliente in anagrafica (R-2): il provider crea una domanda, o rifiuta e chiede di entrare con la password e collegare (§B.5.2)? (2) una partita IVA si può iscrivere via provider, sapendo che il secondo fattore lo deve configurare comunque (D-M5)? | (1) rifiuto e collegamento da utente entrato, oppure domanda all'operatore come R-2; (2) sì / no | B.3.3, §B.0.4 |
| ~~**Q-9**~~ | ~~**Il 2FA dopo OAuth**: richiesto sempre, oppure ci si fida dell'MFA dichiarato dal provider (claim `amr`)?~~ ✅ **Decisa** da D-M9 (Tid, 2026-11-28): per le vesti aziendali il nostro secondo fattore resta obbligatorio anche dopo il provider; il privato entrato col provider si affida alla sicurezza del provider | sempre (proposta di aprile, la più sicura); oppure fiducia verso una whitelist di provider | B.3.4, B.T.7 |
| **Q-10** | **Il reset della password tocca il 2FA?** Il reset dimostra solo il possesso dell'email; come il blocco dell'admin, il 2FA dovrebbe restare. Il codice di oggi fa già così (§B.0.4): resta da confermare come regola | il dispositivo resta (proposta); oppure il reset lo disattiva | A.2.1, `password-reset-confirm` |
| **Q-11** | **Come arriva la porta al callback** (2026-12-08, §B.0.1): le porte d'azienda sono dati, i redirect URI del provider si registrano a mano nella sua console | un callback unico per ambiente, con la porta d'origine (host più percorso) nello `state` firmato e ricontrollata con `fn_vesti_della_porta`; oppure un redirect URI per porta, registrato all'apertura della porta | B.3.4, B.4.1, B.7 |
