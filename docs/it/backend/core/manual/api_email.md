# API Email — Sistema Email Generico

## Scopo

Sistema completo di invio email con risoluzione automatica account SMTP e template
per reparto/contesto. Supporta invio diretto, bozze editabili (outbox), allegati,
consultazione log. Ogni email e' tracciata in `config.email_log`.

## Contesto

Il sistema email e' un building block trasversale (Anello 0) usato da:

- Autenticazione: invito operatore, reset password, conferma cambio password
- Pratiche: comunicazioni ad-hoc dalla scheda pratica
- Documenti: la mail di una stampa alla controparte («Invia per email», dal 2026-12-20)
- Notifiche: SLA in allarme, lotto completato, ecc.

Due modalita' di invio:

- **Console mode** (sempre con `DEBUG` attivo, **qualunque** sia l'host dell'account): email
  loggata nel terminale Django + `email_log` con stato `SIMULATA`
- **SMTP reale** (fuori da `DEBUG`, host configurato): connessione SMTP per-account, con retry
  automatico

Fuori da `DEBUG`, un account con host vuoto o `smtp.example.com` **non spedisce**: l'invio
viene registrato come non riuscito, col motivo (`canale_invio` in `email_service.py`).

Ogni reparto (`config.unita_organizzative`) puo' avere il proprio account SMTP e template
personalizzati. Fallback automatico all'account/template di sistema (codice `SISTEMA`).

## Architettura a tre layer

```text
email_views.py (API)       — parsing, validazione input, envelope (il perimetro lo tiene la RLS)
  |
email_service.py           — risoluzione account/template, rendering, invio SMTP/console
email_outbox_service.py    — gestione bozze, allegati, conferma invio
  |
email_repository.py        — SQL raw, chiamate fn_resolve_*, CRUD su 5 tabelle config
  |
PostgreSQL                 — email_account, email_template, email_log, email_outbox, email_allegato
                             fn_resolve_email_account, fn_resolve_email_template
```

## Dipendenze DB

| Tabella | Scopo |
| --- | --- |
| `config.email_account` | Account SMTP per reparto (con password Fernet) |
| `config.email_template` | Template parametrizzabili con override per reparto/tipo/lingua |
| `config.email_log` | Log immutabile di ogni invio (corpo esatto, stato, retry) |
| `config.email_outbox` | Bozze editabili prima dell'invio |
| `config.email_allegato` | File allegati a outbox/log |

| Funzione | Scopo |
| --- | --- |
| `config.fn_resolve_email_account(uo_id)` | Fallback: reparto → SISTEMA |
| `config.fn_resolve_email_template(codice, uo_id, tipo_prest_id, lingua, sorgente_tipo_id)` | Fallback 5 livelli; la sorgente (facoltativa) sceglie l'override per tipo di documento |
| `config.fn_email_bozza_crea` / `_modifica` / `_conferma` / `_annulla` / `_allega_file` / `_allega_documento` / `_togli_allegato` / `_da_documento` | I verbi della bozza: l'unica via di scrittura di bozze e allegati (permesso `invia_email` in prima riga) |
| `config.fn_email_chiudi_esito` | L'esito di una mail d'azienda (dalla conferma o dal job); a esito finale porta la bozza e l'evento sul documento |
| `config.fn_accoda_email_sistema` / `config.fn_chiudi_email_sistema` | Le porte delle mail di SISTEMA (anche senza sessione) |
| `config.fn_email_destinatari_proposti` | I contatti proposti per la mail di una stampa |
| `documenti.vw_documenti_generati_azioni` | La capability «Invia per email» di una stampa (`invia_email_blocco_reason` / `_key`) |

---

## Endpoint Admin — Account SMTP

Base path: `/api/v1/amm-software/`
Autenticazione: JWT + ruolo `SUPER_ADMIN` (`AdminAPIView`)

### Lista account

```http
GET /api/v1/amm-software/email-accounts/
```

| Parametro | Tipo | Obbligatorio | Default | Note |
| --- | --- | :---: | --- | --- |
| `search` | string | No | — | Ricerca libera: le colonne le decide il catalogo della lista `config.email_account`. Da un carattere (tabella di configurazione) |
| `limit` | int | No | 25 | Max 200 |
| `offset` | int | No | 0 | — |
| `order_by` | string | No | `codice` | Colonna di ordinamento |
| `order_dir` | string | No | `asc` | `asc` / `desc` |

⭐ La lista porta **anche gli account spenti** (`attivo: false`), e così quella dei
template: un account o un template si toglie dall'uso spegnendolo, e si riaccende dal
suo dettaglio, a cui si arriva da qui. ⚠️ Fino al 2026-11-20 le due liste davano i
soli attivi: la riga spenta spariva e dall'interfaccia non si riaccendeva più.

Risposta:

```json
{
  "data": {
    "count": 2,
    "results": [
      {
        "id": 1,
        "codice": "SISTEMA",
        "descrizione": "Account di sistema",
        "unita_organizzativa_id": null,
        "unita_organizzativa_descrizione": null,
        "smtp_host": "smtp.gmail.com",
        "smtp_port": 587,
        "smtp_use_tls": true,
        "smtp_use_ssl": false,
        "smtp_username": "user@gmail.com",
        "email_from": "ZeroErp <user@gmail.com>",
        "email_reply_to": null,
        "attivo": true,
        "nata_dal_seed": true,
        "campi_del_software": []
      }
    ]
  }
}
```

⭐ **`nata_dal_seed` e `campi_del_software`** (dal 2026-11-20), in lista e nel
dettaglio, di account e template. Vengono dalle viste `config.vw_email_account_seed`
e `config.vw_email_template_seed`, che leggono le stesse funzioni del guard del seed
di primo impianto:

* `nata_dal_seed`: la riga l'ha installata il programma, non l'azienda;
* `campi_del_software`: i campi che su una riga nata dal seed l'installazione non
  modifica (il form li spegne). Lista vuota, mai `null`, su una riga creata
  dall'azienda; sugli account oggi e' vuota anche sul seed, sui template sono
  codice, reparto, tipo di prestazione, lingua e variabili disponibili. Cambiarne
  uno e' 409 `E_SEED_COLONNA_DEL_SOFTWARE`.

Il backend non tiene nessun elenco di colonne: il campo spento e il rifiuto
vengono dalla stessa sede.

> **Nota sicurezza**: la password SMTP non e' mai esposta nelle API. E' salvata
> crittografata con Fernet (chiavi `DJANGO_FIELD_ENCRYPTION_KEYS`, separate dalla `SECRET_KEY`).

### Crea account

```http
POST /api/v1/amm-software/email-accounts/
```

| Campo | Tipo | Obbligatorio | Note |
| --- | --- | :---: | --- |
| `codice` | string | Si | Convertito a UPPER, univoco |
| `descrizione` | string | Si | — |
| `smtp_host` | string | No | Vuoto o `smtp.example.com` = l'account **non puo' spedire**: console mode in `DEBUG`, altrimenti invio rifiutato (vedi sotto) |
| `smtp_port` | int | No | Default 587 |
| `smtp_use_tls` | bool | No | Default true. Booleano JSON: `"false"`, `0` → 400 `E_VALIDATION_INPUT` col campo |
| `smtp_use_ssl` | bool | No | Default false (mutuamente esclusivo con TLS). Booleano JSON, come sopra |
| `smtp_username` | string | No | — |
| `smtp_password` | string | No | Accettata in chiaro, salvata crittografata |
| `email_from` | string | Si | Es. `"Ufficio Acquisti <acq@azienda.it>"` |
| `email_reply_to` | string | No | — |
| `unita_organizzativa_id` | int | No | NULL = account di sistema |
| `attivo` | bool | No | Default true. Booleano JSON, come sopra |

> **`codice_interno` (chiave logica immutabile)**: NON è un campo del payload. Alla
> create il backend lo valorizza automaticamente `= codice` e da lì resta **stabile
> e immutabile** (lockato a DB), mentre il `codice` può essere rinominato via PATCH.
> La logica di sistema (es. fallback account `SISTEMA` in `fn_resolve_email_account`)
> usa `codice_interno`, non il `codice` mutabile.

### Dettaglio / Modifica

```http
GET    /api/v1/amm-software/email-accounts/{id}/
PATCH  /api/v1/amm-software/email-accounts/{id}/
```

PATCH accetta gli stessi campi del POST (tutti opzionali). Se `smtp_password`
e' fornita, viene ri-crittografata.

⛔ **Un account non si elimina, si spegne** (`PATCH` con `attivo: false`), anche
dopo aver spedito: il `DELETE` non esiste (405) dal 2026-11-20. Il database
rifiuta ogni cancellazione (`E_DELETE_NOT_ALLOWED`; sull'account nato dal seed,
prima, `E_SEED_RIGA_NON_CANCELLABILE`), e le mail spedite restano storia che lo
nomina (Q24 di brief-db-seed-primo-impianto-non-si-riscrive).

### Test connessione SMTP

```http
POST /api/v1/amm-software/email-accounts/{id}/test/
```

Body vuoto. Tenta login SMTP senza inviare email.

⚠️ **Non risponde OK a un account che non puo' spedire.** In `DEBUG` e' sempre
console mode e il test torna successo **per qualunque account** (non c'e' niente
da provare, e nemmeno un host reale viene contattato). **Fuori** da `DEBUG`, con
host vuoto o `smtp.example.com`, torna **`success: false`** con il motivo — prima
rispondeva OK, ed e' il verde che ha ingannato una persona.

L'esito viene **persistito** in `config.email_account.meta` (chiavi
`last_test_outcome`, `last_test_at`, `last_test_message`) e ritornato nella
stessa risposta come parte del detail arricchito (Fase 6).

Risposta (success):

```json
{
  "data": {
    "success": true,
    "message": "Connessione SMTP riuscita.",
    "id": 12,
    "codice": "MAIN",
    "attivo": true,
    "smtp_host": "smtp.gmail.com",
    "can_test": true,
    "test_reason": null,
    "last_test_outcome": "SUCCESS",
    "last_test_at": "2026-04-29T22:00:00+00:00",
    "last_test_message": "Connessione SMTP riuscita."
  }
}
```

Risposta (failed):

```json
{
  "data": {
    "success": false,
    "message": "Errore SMTP: timeout",
    "id": 12,
    "can_test": true,
    "test_reason": null,
    "last_test_outcome": "FAILED",
    "last_test_at": "2026-04-29T22:01:00+00:00",
    "last_test_message": "Errore SMTP: timeout"
  }
}
```

### Capability test connessione (`can_test` / `test_reason`)

Il dettaglio account (`GET /email-accounts/{id}/`) include due campi che
guidano l'abilitazione del pulsante "Testa connessione" lato UI:

| Campo | Tipo | Significato |
| --- | --- | --- |
| `can_test` | bool | `true` se il pulsante test puo' essere abilitato |
| `test_reason` | string\|null | Chiave i18n del motivo quando `can_test=false` (tooltip) |
| `last_test_outcome` | string\|null | `SUCCESS`/`FAILED` dell'ultimo test, `null` se mai eseguito |
| `last_test_at` | string\|null | ISO-8601 UTC dell'ultimo test |
| `last_test_message` | string\|null | Messaggio diagnostico dell'ultimo test |

Logica di derivazione (`_derive_test_capability` in `email_views.py`):

1. Account non attivo → `can_test=False`, reason `amm.email_test_reason_inactive`.
2. Host vuoto o placeholder (`smtp.example.com`) → `can_test=True` anche senza
   password. ⚠️ Il pulsante resta **premibile di proposito**: dal 2026-09-11 il
   test dira' «SMTP non configurato» invece di OK, e spegnerlo qui toglierebbe a
   chi guarda l'unico modo di sentirselo dire.
3. Host SMTP reale + password non configurata → `can_test=False`, reason
   `amm.email_test_reason_no_password`.
4. Host SMTP reale + password configurata → `can_test=True`.

---

## Endpoint Admin — Template Email

Base path: `/api/v1/amm-software/`

### Lista template

```http
GET /api/v1/amm-software/email-templates/
```

| Parametro | Tipo | Obbligatorio | Default | Note |
| --- | --- | :---: | --- | --- |
| `search` | string | No | — | Ricerca libera: le colonne le decide il catalogo della lista `config.email_template`. Da un carattere (tabella di configurazione) |
| `codice` | string | No | — | Filtro esatto per codice |
| `limit` | int | No | 25 | Max 200 |
| `offset` | int | No | 0 | — |
| `order_by` | string | No | codice + lingua | Colonna di ordinamento |
| `order_dir` | string | No | `asc` | `asc` / `desc` |

Risposta paginata come la lista account: envelope di lista `{count, results}` (`pagina_con_totale`, [api.md §Paginazione](../../../dev/api.md)).

### Crea template

```http
POST /api/v1/amm-software/email-templates/
```

| Campo | Tipo | Obbligatorio | Note |
| --- | --- | :---: | --- |
| `codice` | string | Si | UPPER, es. `INVITO_OPERATORE` |
| `oggetto` | string | Si | Supporta `{{variabili}}` |
| `corpo_html` | string | Si | Template HTML con `{{variabili}}` |
| `corpo_testo` | string | No | Versione plaintext |
| `lingua` | string | No | Default `it` |
| `unita_organizzativa_id` | int | No | NULL = template di sistema |
| `tipo_prestazione_id` | int | No | NULL = generico |
| `variabili_disponibili` | array | No | Es. `["nome", "link", "azienda"]` |
| `attivo` | bool | No | Default true. Booleano JSON, come sopra |

### Dettaglio / Modifica

```http
GET    /api/v1/amm-software/email-templates/{id}/
PATCH  /api/v1/amm-software/email-templates/{id}/
```

⛔ **Un template non si elimina, si spegne** (`attivo: false`): come per gli
account, il `DELETE` non esiste. Su un template nato dal seed i campi in
`campi_del_software` non si modificano (409 `E_SEED_COLONNA_DEL_SOFTWARE`);
oggetto, corpi e `attivo` si'.

### Preview template

```http
POST /api/v1/amm-software/email-templates/{id}/preview/
```

Body:

```json
{ "variabili": { "nome": "Mario", "azienda": "ZeroErp", "link": "https://..." } }
```

Risposta: oggetto e corpo renderizzati con le variabili fornite (senza invio).
Il `corpo_html` viene **sanificato** lato BE (Fase 6) tramite
`apps.core.services.html_sanitizer_service.sanitize_email_html`:

- Whitelist tag (`p`, `div`, `span`, `br`, `h1..h6`, `ul/ol/li`, `table/tr/td/th`,
  `a`, `img`, ecc.) — niente `<script>`, `<iframe>`, `<object>`, `<embed>`,
  `<form>`, `<style>`.
- Whitelist attributi per tag — niente attributi globali permissivi
  (rimossi `onclick`, `onerror`, ecc.).
- Whitelist protocolli URL: `http`, `https`, `mailto` — rimossi
  `javascript:`, `data:`, `file:`.
- Blocchi `<script>` e `<style>` rimossi insieme al loro contenuto
  (regex pre-bleach).
- Commenti HTML rimossi.

Il FE renderizza il `corpo_html` ricevuto dentro un `<iframe sandbox="" :srcdoc="">`
come **defense-in-depth**: anche se la sanificazione lato BE avesse una falla,
l'iframe sandbox (vuoto = nessun privilegio) impedisce esecuzione di script,
form, navigation, plugin, popup.

L'`oggetto` e' un header testuale (`Subject`) e non viene sanificato — solo
renderizzato con `render_template`.

---

## Endpoint Admin — Log Email

```http
GET /api/v1/amm-software/email-log/
GET /api/v1/amm-software/email-log/{id}/
```

Admin vede tutti gli ambiti. Filtri: `search`, `stato`, `ambito`, `pratica_id`,
`unita_organizzativa_id`, `data_da`/`data_a` (`YYYY-MM-DD`, giorni **dell'azienda** (fuso `SYSTEM_FUSO_ORARIO`, confini calcolati dal DB col BB `predicato_giorno_operativo`, dal 2026-10-09), `data_a` incluso; malformate → 400), `limit`, `offset`,
`order_by` (default `data_insert`), `order_dir` (default `desc`). Risposta paginata
come le altre liste admin. `search`: le colonne le decide il catalogo della lista
`config.email_log`; sotto 3 caratteri il termine non filtra (e' un registro, non
configurazione — fino al 2026-09-24 filtrava da un carattere). Ogni riga porta
`allegati_count`, il numero di file partiti con quel tentativo (dal 2026-12-21, la colonna
«Allegati»): conta le righe del registro, non quelle della bozza, e `order_by=allegati_count`
ordina su di lui.

Il dettaglio include `corpo_inviato_html` e `corpo_inviato_testo` (corpo esattamente
come inviato, anche se la bozza e' stata modificata prima dell'invio).

---

## Endpoint Operatore — Outbox (Bozze Email)

Base path: `/api/v1/core/`
Autenticazione: JWT (`DomainAPIView`). **Porta: l'azione di processo `invia_email`**, su
ogni view della bozza e degli allegati, in lettura e in scrittura (`<metodo>_permission`;
D-30 di [brief-db-email-documenti-stampati](../../../dev/work-done/2026/brief-db-email-documenti-stampati.md),
2026-12-20). Nessun livello d'area: un operatore di vendita spedisce la sua fattura senza
vedere la configurazione, e `invia_email` non ha tetto d'area (D-33). ⚠️ Fino al 2026-12-20
le view stavano sotto l'area `config` (`LETTURA` / `TUTTO`, Tid 2026-09-12), in attesa di
questa azione. Le letture del registro (§Endpoint Operatore — Log Email) e il download di un
allegato dichiarano invece `skip_area_check`.

⭐ **Ogni scrittura passa da un verbo del database** (`config.fn_email_bozza_*`), che chiede
di nuovo `invia_email` in prima riga e giudica stato, perimetro, formato e limiti. La view non
rilegge la bozza prima del verbo: i codici d'errore li dà il verbo (§Codici d'errore).

### Prepara bozza

```http
POST /api/v1/core/email/prepare/
```

Risolve template e account, renderizza variabili, fa nascere la bozza `DRAFT` con
`config.fn_email_bozza_crea` (stato e autore li scrive il verbo).

| Campo | Tipo | Obbligatorio | Note |
| --- | --- | :---: | --- |
| `codice_template` | string | Si | Es. `INVITO_OPERATORE` |
| `destinatario` | string | Si | Email destinatario |
| `variabili` | object | No | Coppie chiave/valore per rendering |
| `destinatari_cc` | array | No | Indirizzi CC |
| `tipo_prestazione_id` | int | No | Per specializzazione template |
| `lingua` | string | No | Default `it` |
| `ambito` | string | **Si** | `SISTEMA`/`REPARTO`/`OPERATORE` — **nessun default**. `AZIENDA` e' nel vocabolario ma non e' di una persona: la rotta lo rifiuta con `400 E_EMAIL_OP` sul campo `ambito` (dal 2027-01-01; prima arrivava al DB ed era un 500) |
| `pratica_id` | int | No | Collegamento a pratica |
| `auth_user_id` | int | No | Operatore destinatario |

Regole sull'`ambito` (`E_EMAIL_OP`, 400):

- assente o fuori elenco → rifiutato: chi crea una bozza dichiara di che cosa e';
- diverso da `SISTEMA` → serve un'azienda attiva nel token: la bozza prende
  l'emittente **attivo** di chi la crea (per `SISTEMA` resta vuoto). Senza
  (modalita' «Tutti gli emittenti», di sola lettura) il rifiuto e'
  `E_EMITTENTE_NON_RISOLTO` (400): il rimedio e' scegliere l'azienda in alto;
- `REPARTO` → chi scrive deve avere un reparto.

Il reparto non si manda: e' quello di chi scrive (`PermissionResolver.get_unita_organizzativa_id`), e decide
l'account mittente, il template e chi vede la bozza. Per `SISTEMA` resta vuoto. Fino al 2026-12-25 lo diceva il
corpo, e una bozza poteva nascere a nome di un altro reparto.

Risposta: bozza completa con oggetto/corpo pre-compilati (editabili dal frontend).

### Bozza dalla stampa di un documento

```http
POST /api/v1/core/email/bozze/da-documento/
```

«Invia per email» da una stampa (`documenti.documenti_generati`).

| Campo | Tipo | Obbligatorio | Note |
| --- | --- | :---: | --- |
| `documento_generato_id` | int | Si | La stampa |
| `ambito` | string | No | `REPARTO` (default, D-2: la vedono i colleghi del reparto; chi non ha un reparto la riceve `OPERATORE` dal verbo) o `OPERATORE`; una mail di un documento non e' mai di sistema |

Il backend **rende il testo** (D-32): risolve il template `INVIO_DOCUMENTO` con la sorgente
del documento (override per tipo di documento, D-10) e le sei variabili `documento_tipo`
(`config.sorgenti.etichetta`), `documento_numero` (`script.fn_sorgente_documento`),
`documento_data`, `controparte` e `azienda` (ragione sociale) e `operatore` (il nome di chi
chiede). Il verbo `config.fn_email_bozza_da_documento` decide tutto il resto: azienda e
controparte dal documento, reparto (`REPARTO` senza reparto diventa `OPERATORE`), il
destinatario predefinito della controparte e **tutti i file della stampa** come allegati
`DOCUMENTO` (citati, non copiati).

`documento_data` (dal 2026-12-21, D-34) e' la data del documento che il catalogo delle
sorgenti dichiara (`script.fn_sorgente_documento.documento_data`), resa nel formato delle
date di stampa (`format_date`, `DD-MM-YYYY`). ⚠️ Un tipo di documento senza data la rende
NULL: la variabile non si passa vuota, `{{documento_data}}` resta scritto nella bozza e
l'operatore lo corregge prima di confermare.

Risposta: `{"bozza": {...}, "destinatari_proposti": [...]}` (vedi sotto). Rifiuti del DB:
`E_EMAIL_DOCUMENTO_NON_TROVATO` (404), `E_EMAIL_DOCUMENTO_SENZA_FILE` (409),
`E_EMAIL_AZIENDA_NON_SCELTA` (409: il super admin senza azienda scelta, D-31),
`E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` (500, tecnico: un `ambito` che non e' `REPARTO` ne'
`OPERATORE`, compreso `AZIENDA` chiesto da una persona; dal 2026-12-21 al posto di
`E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`, ritirato).

### Destinatari proposti

```http
GET /api/v1/core/email/destinatari-proposti/?documento_generato_id={id}
```

I contatti a cui si propone di scrivere la mail di una stampa
(`config.fn_email_destinatari_proposti`): una riga per contatto con la posta ordinaria
(`parte`, `soggetto_ruolo_id`, `contatto_id`, `nominativo`, `email`, `predefinito`), prima la
controparte col predefinito in testa, poi le altre parti che il catalogo dichiara (il vettore
di una bolla). La PEC non si propone. Risposta `{"results": [...]}`, vuota se la stampa non
si vede.

### Lista bozze

```http
GET /api/v1/core/email/outbox/
```

Il perimetro **non** e' un filtro della view: lo applica la RLS (§Ambito e
visibilita'). Una bozza `REPARTO` la vedono i colleghi del reparto, una
`OPERATORE` solo il suo autore.
Filtri: `stato`, `pratica_id`, `solo_mie` (le bozze di cui sono l'autore: un filtro, non
un permesso), `limit`, `offset`.

### Dettaglio / Modifica bozza

```http
GET   /api/v1/core/email/outbox/{id}/
PATCH /api/v1/core/email/outbox/{id}/
```

GET include lista allegati. La bozza porta `ambito`, `unita_organizzativa_id` (il reparto, NULL
se personale) e `creato_da_user_id` (l'autore: il drawer ci accende la scelta dell'ambito).
PATCH (`config.fn_email_bozza_modifica`) accetta: `oggetto`,
`corpo_html`, `corpo_testo`, `destinatari_cc`, `destinatario` (vuoto = NULL: una bozza puo'
non averlo ancora), `ambito`; un campo fuori elenco e' `E_CAMPO_NON_AMMESSO` dal verbo. Restano
del backend due regole della rotta: `destinatari_cc` e' una lista di stringhe, e un PATCH senza
campi e' un 400 (`E_OUTBOX`).

**L'ambito in composizione** (dal 2026-12-21, D-36 … D-39). `ambito` vale `REPARTO` o
`OPERATORE` (minuscole ammesse, come nella `POST` che fa nascere la bozza: il backend le porta in
maiuscolo), e lo cambia **solo l'autore** della bozza: un altro riceve
`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` (403), super admin compreso. Un `SISTEMA` chiesto, o una
bozza `SISTEMA` da cambiare, e' `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` (tecnico: il drawer non lo
propone). Reparto e account non si passano: li ricalcola il database come alla nascita
(`config.fn_email_ambito_bozza`). ⚠️ La risposta e' la bozza **riletta**, e il suo `ambito` e'
quello vero: chi non ha un reparto e chiede `REPARTO` resta `OPERATORE` (D-37), senza errore.
Il client mostra l'ambito della risposta, non quello chiesto.

Bozza inesistente (o fuori perimetro) esce con `E_EMAIL_BOZZA_NOT_FOUND`, HTTP
**404**: le due cose escono uguali, di proposito. Una bozza che non e' piu' `DRAFT`
rifiuta modifica, invio e annullo con `E_EMAIL_NON_BOZZA` (409).

### Conferma e invia

```http
POST /api/v1/core/email/outbox/{id}/send/
```

Due passi, in quest'ordine:

1. **La conferma** (`config.fn_email_bozza_conferma`), in un passo solo: nasce la riga del
   registro `PENDING` col testo, i destinatari, l'ambito, l'azienda, l'**autore della bozza**
   (non chi preme «invia», D-5) e la controparte; gli allegati della bozza si **copiano** sulla
   riga (D-29); la bozza passa `READY` e punta alla riga. L'account si risolve **adesso** per il
   reparto della mail, non e' quello della preparazione. La riga nasce col prossimo tentativo
   spostato di `email_invio_attesa_minuti` (10): il tempo in cui la spedisce l'applicazione e
   non il job. La conferma e' **committata prima dello SMTP**.
2. **La spedizione** della riga, con la sede unica condivisa col job
   (`EmailDispatchService.spedisci_riga_registro`): canale dell'account, allegati riletti dal
   registro (un allegato `DOCUMENTO` dallo storage dei documenti), esito chiuso con
   `config.fn_email_chiudi_esito`.

Esiti della bozza, scritti dal **DB** a esito finale (D-28): `SENT`, `SIMULATA` (console:
mostrata, non spedita), oppure **`READY` finche' il job riprova** dopo un fallimento con
tentativi residui (la schermata dice «in invio»: nessun secondo «invia» possibile nel mezzo),
e `DRAFT` a tentativi esauriti, quando riprova l'operatore. Un file che non si legge fa
fallire l'invio (`FAILED`): una mail non parte senza l'allegato promesso.

Se l'applicazione cade fra conferma e spedizione, scaduto il tempo riservato la riga la prende
il job: una mail confermata non resta ferma (D-21).

Rifiuti della conferma: `E_EMAIL_BOZZA_SENZA_DESTINATARIO` (400),
`E_EMAIL_ACCOUNT_NON_CONFIGURATO` (500, la bozza resta `DRAFT`), `E_EMAIL_NON_BOZZA` (409).

⚠️ Fino al 2026-12-20 il backend scriveva da se' la riga del registro (`send_raw`), poi
legava log e bozza, copiava gli allegati e riportava la bozza a `DRAFT` al primo fallimento:
la mail poteva partire due volte (W1 del brief).

### Annulla bozza

```http
POST /api/v1/core/email/outbox/{id}/cancel/
```

Transizione: DRAFT → CANCELLED (`config.fn_email_bozza_annulla`): il verbo toglie le righe
degli allegati e rende i percorsi dei file che nessun'altra riga cita piu'; il backend
cancella **quei** file dallo storage **dopo** il commit.

---

## Endpoint Operatore — Allegati

### Upload allegato

```http
POST /api/v1/core/email/outbox/{id}/allegati/
Content-Type: multipart/form-data
```

Campo: `file` (multipart). Il backend scrive il file in
`{EMAIL_ATTACHMENTS_ROOT}/{anno}/{mese}/{uuid}.{ext}`, poi la riga col verbo
`config.fn_email_bozza_allega_file`; se il verbo rifiuta, il file si toglie.

**Formato, peso e numero li giudica il DB** (D-14, D-26):

| Regola | Sede | Codice |
| --- | --- | --- |
| Formati ammessi | `config.email_formati_ammessi` (uguali per tutte le mail) | `E_EMAIL_FORMATO_NON_AMMESSO` (400) |
| Peso massimo di un allegato | parametro `email_allegato_max_mb` (per azienda) | `E_EMAIL_ALLEGATO_TROPPO_GRANDE` (400) |
| Numero massimo per mail | parametro `email_allegati_max_numero` (per azienda) | `E_EMAIL_ALLEGATI_LIMITE` (409) |

⚠️ Fino al 2026-12-20 il backend ne teneva una copia (`ALLOWED_MIME_TYPES`, settings
`EMAIL_ATTACHMENT_MAX_SIZE_MB` / `EMAIL_ATTACHMENT_MAX_COUNT`): ritirata.

### Allega il file di una stampa

```http
POST /api/v1/core/email/outbox/{id}/allegati/documento/
```

Corpo `{"documento_generato_file_id": <id>}`. Il picker «allega documento»
(`config.fn_email_bozza_allega_documento`): la riga **cita** il file della stampa, non lo
copia; idempotente. Rifiuti del DB: `E_EMAIL_FILE_STAMPA_NON_TROVATO` (404),
`E_EMAIL_ALLEGATO_ALTRA_AZIENDA` e `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE` (400).

### Lista allegati

```http
GET /api/v1/core/email/outbox/{id}/allegati/list/
```

### Elimina allegato

```http
DELETE /api/v1/core/email/allegati/{allegato_id}/
```

Il verbo `config.fn_email_bozza_togli_allegato` toglie la riga e rende il percorso del file
solo se nessun'altra riga lo cita; il backend lo cancella dopo il commit. Il file di una stampa
resta dov'e'. Rifiuti: `E_EMAIL_ALLEGATO_NOT_FOUND` (404), `E_EMAIL_NON_BOZZA` (409),
`E_EMAIL_ALLEGATO_DI_UN_TENTATIVO` (409: l'allegato e' legato a una riga del registro, e'
storia).

### Download allegato

```http
GET /api/v1/core/email/allegati/{allegato_id}/download/
```

Una lettura: `skip_area_check`, l'allegato lo decide la RLS (quella della bozza o della riga
del registro a cui e' legato), cosi' lo scarica anche chi consulta lo storico. Un allegato
`DOCUMENTO` si legge dallo storage dei documenti, gli altri dal disco delle mail col guard
anti-path-traversal (BB `contenuto_allegato` / `percorso_allegato`, gli stessi dell'invio).
Risposta con `Content-Disposition: attachment`. Il frontend usa la stessa rotta per «Vedi» e per «Scarica»; nessun
evento, nemmeno su un allegato `DOCUMENTO`.

---

## Endpoint Operatore — Log Email

```http
GET /api/v1/core/email/log/
GET /api/v1/core/email/log/{id}/
```

Il perimetro **non** e' un filtro della view: lo applica la RLS su `config.email_log` per
**ambito** ed **emittente** (§Ambito e visibilita'); in piu' il processo
`send_pending_emails` vede le mail del suo perimetro, per poterle ritentare. Dal 2026-12-20
(D-15) la posta d'azienda si vede dentro **un'azienda scelta**, anche dal super admin: senza,
la lista da' le sole mail `SISTEMA`.

Filtri della lista: `search`, `stato`, `pratica_id`, `data_da`/`data_a` (`YYYY-MM-DD`,
giorni dell'azienda), e i **filtri dello storico** (2026-12-20):

| Filtro | Che cosa trova |
| --- | --- |
| `soggetto_ruolo_id` | lo storico di una controparte |
| `documento_generato_id` | le mail che allegano un file di quella stampa |
| `sorgente_codice` + `sorgente_id` | le mail di **tutte** le stampe di un documento: il tipo col suo codice interno (`config.sorgenti.codice_interno`, per esempio `PREVENTIVO`), la chiave (id o uid) la risolve il DB (`script.fn_sorgente_chiave`). I due vanno insieme, e un codice sconosciuto **o di una sorgente spenta** è un 400 sul campo, non una lista vuota (`E_EMAIL_OP` in tutti e due i casi; il codice lo traduce `SorgentiRepository.get_sorgente_attiva`) |
| `solo_mie` | le mail di cui sono l'autore |

Sono filtri, non permessi: vedere il documento non da' la sua mail (D-4). Poi `limit`
(default 25, max 200), `offset`, `order_by` (default `data_insert`), `order_dir`. Risposta
`{"count", "results"}`; ogni riga porta anche `creato_da_user_id`, `soggetto_ruolo_id`,
`email_outbox_id` e `allegati_count` (il numero degli allegati partiti, come sulla porta
dell'admin). `search` e' la ricerca della lista `config.email_log` (stessa query).

Il **dettaglio** (`/log/{id}/`) da' la riga intera (testo inviato, esito, tentativi,
account, template) e i suoi **allegati**, che sono storia (D-20). Fuori perimetro:
`E_EMAIL_LOG_NOT_FOUND` (404).

**Chi entra** (dal 2026-09-26, decisione di Tid): **ogni operatore** —
`skip_area_check`, nessuna `area_funzionale`. Chi vede quale mail lo decide la
RLS per ambito (sopra), e un livello d'area in piu' sarebbe una seconda regola.

### Stati del log (lookup)

```http
GET /api/v1/core/email/log/stati/
```

Il vocabolario del filtro `stato`, stessa porta della lista. Risposta
`{"data": {"results": [{codice, descrizione, ordering}, ...]}}`, nell'ordine
dichiarato (`SENT` per primo). Sede: `email_constants.STATI_EMAIL_LOG_DESCRIZIONI`,
confrontata col `CHECK` `chk_email_log_stato` da
`core/tests/db/test_email_log_stati_guardrail.py`.

---

## Codici d'errore

`E_EMAIL_OP`, `E_OUTBOX` ed `E_EMAIL_ADMIN` restano per i soli **dati errati** della
richiesta che il backend controlla da se' (campo obbligatorio, forma dei CC, PATCH vuoto),
HTTP 400. Dal 2026-12-20 quasi tutti gli altri li solleva il **database** dai verbi della
bozza e dai guard del registro; arrivano all'envelope con la classe del catalogo.

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_EMAIL_BOZZA_NOT_FOUND` | 404 | bozza inesistente o fuori perimetro |
| `E_EMAIL_NON_BOZZA` | 409 | la mail non e' piu' in bozza: modifica, invio, annullo, allegati |
| `E_CAMPO_NON_AMMESSO` | 400 | un campo fuori elenco nella creazione o nella modifica della bozza |
| `E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` | 403 | l'ambito di una bozza lo cambia solo chi l'ha scritta (D-36) |
| `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` | 500 | errore tecnico: un ambito che non e' `REPARTO` ne' `OPERATORE`, chiesto o gia' sulla bozza (D-39), oppure `AZIENDA` chiesto da chi non e' il processo delle mail del negozio. Dal 2026-12-21 sostituisce `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`, ritirato |
| `E_EMAIL_AZIENDA_SENZA_INDIRIZZO` | 409 | una bozza `AZIENDA` per un'azienda senza un'email fra i contatti predefiniti. Lo riceve il processo delle mail del negozio, che lo conta come tentativo non riuscito |
| `E_EMAIL_BOZZA_SENZA_DESTINATARIO` | 400 | conferma di una bozza senza destinatario |
| `E_EMAIL_ACCOUNT_NON_CONFIGURATO` | 500 | nessun account email acceso da cui spedire |
| `E_EMAIL_TEMPLATE_NON_CONFIGURATO` | 500 | nessun template per l'invio, dopo il ripiego (codice del backend) |
| `E_EMAIL_FORMATO_NON_AMMESSO` | 400 | formato del file fuori da `config.email_formati_ammessi` |
| `E_EMAIL_ALLEGATO_TROPPO_GRANDE` | 400 | il file supera `email_allegato_max_mb` |
| `E_EMAIL_ALLEGATI_LIMITE` | 409 | la mail ha gia' il numero massimo di allegati |
| `E_EMAIL_ALLEGATO_NOT_FOUND` | 404 | allegato inesistente o fuori perimetro (download, rimozione) |
| `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO` | 409 | l'allegato e' legato a una riga del registro: non si tocca |
| `E_EMAIL_ALLEGATO_NON_BOZZA` | 409 | il guard della tabella degli allegati (`config.trgfn_email_allegato_guard_solo_bozza`): una scrittura su un allegato fuori da una bozza `DRAFT` che non passa da un verbo. Dai verbi arriva prima `E_EMAIL_NON_BOZZA` |
| `E_EMAIL_ALLEGATO_ALTRA_AZIENDA` / `…_ALTRA_CONTROPARTE` | 400 | il documento allegato non e' dell'azienda o della controparte della mail |
| `E_EMAIL_FILE_STAMPA_NON_TROVATO` | 404 | il file della stampa da allegare non c'e' o non si vede |
| `E_EMAIL_DOCUMENTO_NON_TROVATO` | 404 | la stampa della rotta `da-documento` non c'e' o non si vede (anche pre-check del backend, stesso codice) |
| `E_EMAIL_DOCUMENTO_SENZA_FILE` | 409 | la stampa non ha un file da spedire |
| `E_EMAIL_AZIENDA_NON_SCELTA` | 409 | il super admin senza azienda scelta davanti a un documento (D-31) |
| `E_EMAIL_ALLEGATO_FILE_MANCANTE` | 500 | la riga dell'allegato c'e', il file sullo storage no |
| `E_EMAIL_ALLEGATO_PERCORSO_NON_VALIDO` | 500 | il `file_path` (dal database) esce dall'archivio |
| `E_EMAIL_LOG_NOT_FOUND` | 404 | riga del registro inesistente o fuori perimetro (dettaglio operatore e admin) |
| `E_EMAIL_LOG_IMMUTABILE` / `E_EMAIL_LOG_DELETE_VIETATA` | 409 | una riga del registro non si modifica (salvo l'esito) e non si elimina |
| `E_EMAIL_LOG_ESITO_CHIUSO` | 409 | l'esito di una riga e' gia' definitivo |
| `E_EMAIL_LOG_DI_SISTEMA` | 500 | l'esito di una mail di sistema chiesto dalla porta delle aziende (guasto del codice) |
| `E_EMAIL_LOG_NON_DI_SISTEMA` | 500 | il rovescio: l'esito di una mail d'azienda chiesto dalla porta di sistema (`config.fn_chiudi_email_sistema`, guasto del codice) |
| `E_DELETE_EMAIL_CON_TENTATIVI` | 409 | una bozza con tentativi di invio non si elimina |
| `E_EMITTENTE_NON_RISOLTO` | 400 | bozza non di sistema senza azienda attiva (modalita' «Tutti gli emittenti») |
| `E_EMAIL_ACCOUNT_NOT_FOUND` | 404 | admin: account inesistente (dettaglio, modifica, test) |
| `E_EMAIL_TEMPLATE_NOT_FOUND` | 404 | admin: template inesistente (dettaglio, modifica, anteprima) |
| `E_SEED_COLONNA_DEL_SOFTWARE` | 409 | admin: su una riga nata dal seed si e' cambiato un campo di `campi_del_software` |

⚠️ `E_EMAIL_LOG_NOT_FOUND` non e' `E_EMAIL_LOG_INESISTENTE` (500): quello nasce
nel database su un id che ha scritto il backend un istante prima; qui l'id lo
sceglie chi consulta il registro.

⭐ Una sede per lettura: la bozza la legge `EmailOutboxService.get_bozza` (le letture senza
verbo e le risposte dopo un verbo); nessuna view rilegge la bozza o l'allegato **prima** di un
verbo. Account e template admin passano da `_account_o_404` / `_template_o_404`.

---

## Risoluzione Account — Catena di Fallback

```text
Richiesta invio email (unita_organizzativa_id = 42)
  → fn_resolve_email_account(42)
  → 1. Account specifico del reparto 42 (attivo)
  → 2. Account di sistema (codice_interno = 'SISTEMA', attivo)
  → NULL se nessuno trovato → errore E_EMAIL_ACCOUNT_NON_CONFIGURATO (500)
```

## Risoluzione Template — Catena di Fallback (5 livelli)

```text
Richiesta template (codice='INVITO', uo_id=42, tipo_prest_id=7, lingua='en')
  → fn_resolve_email_template('INVITO', 42, 7, 'en')
  → 1. Reparto 42 + tipo 7 + lingua 'en'
  → 2. Reparto 42 + lingua 'en' (senza tipo)
  → 3. Sistema + tipo 7 + lingua 'en'
  → 4. Sistema + lingua 'en' (senza tipo)
  → 5. Sistema + lingua 'it' (fallback finale)
  → NULL se nessuno trovato → errore E_EMAIL_TEMPLATE_NON_CONFIGURATO (500)
```

## Rendering Variabili

I template supportano variabili con sintassi `{{nome_variabile}}`.
Variabili non trovate nel dizionario restano invariate nel testo
(es. `{{link}}` rimane se `link` non e' tra le variabili).

Nel `corpo_html` i valori entrano come **testo** (`render_html`, escape HTML, dal 2026-12-11): il markup
sta nel template, mai in una variabile. Oggetto e corpo testo li ricevono com'e'. L'anteprima fa lo stesso.

## Ambito e Visibilita'

Ogni email (outbox e log) ha un campo `ambito`:

| Ambito | Significato | Visibilita' |
| --- | --- | --- |
| `SISTEMA` | Email infrastrutturali (inviti, reset) | Solo super admin |
| `REPARTO` | Email del reparto (comunicazioni a clienti/fornitori) | Operatori dell'unita' organizzativa + super admin |
| `OPERATORE` | Email personale dell'operatore | Solo l'autore (`creato_da_user_id`) + super admin |
| `AZIENDA` | Email che l'azienda manda da sola, a suo nome (le mail del negozio dell'area clienti) | Chiunque lavori dentro quell'azienda |

**La mail d'azienda** (dal 2026-12-31). `AZIENDA` non si sceglie da una rotta: la bozza la prepara il solo
processo `invia_conferme_negozio` (`apps/portale/services/negozio_invio_service.py`). Bozza e riga del
registro portano `rispondi_a`, l'email del contatto predefinito dell'azienda: la scrive il DB alla nascita
della bozza, e chi la passa riceve `E_CAMPO_NON_AMMESSO`. Il dettaglio della bozza e quello del registro,
e la lista del registro, la rendono (`null` su ogni altro ambito). Alla spedizione
(`EmailDispatchService.spedisci_riga_registro`) l'intestazione `Reply-To` e' `rispondi_a` della riga, se
c'e', altrimenti `email_reply_to` dell'account: la mail parte dalla casella di sempre.

⭐ **La regola la applica il database, dal 2026-09-25**: le policy RLS di
`config.email_log`, `config.email_outbox` e `config.email_allegato` passano tutte
da `script.fn_scope_email_ambito`, in lettura e in scrittura. Su `REPARTO` e
`OPERATORE` l'emittente della mail deve essere anche nel perimetro di chi guarda
(`AND`). Gli allegati si vedono se si vede la bozza o il log a cui appartengono.
Il backend non ne tiene una copia. Brief:
[brief-db-email-visibilita-per-ambito](../../../dev/work-done/2026/brief-db-email-visibilita-per-ambito.md).

⚠️ `auth_user_id` **non** e' l'autore: e' l'utente **di cui la mail parla**
(l'operatore invitato, l'utente del reset password).

Email con `pratica_id` sono visibili anche dalla scheda pratica: ⏸ **regola del
modello non ancora applicata**, rimandata al cantiere della scheda pratica (D-3).

## Management Command

```bash
# Processa email in coda
python manage.py send_pending_emails

# Preview senza invio
python manage.py send_pending_emails --dry-run

# Limita a 10 email (default 50)
python manage.py send_pending_emails --limit 10
```

Che cosa sia «in coda» lo dice la vista `config.vw_email_in_coda`: le `PENDING`
sempre, piu' le `RETRY`/`FAILED` che hanno ancora tentativi e il cui prossimo
tentativo e' dovuto. Una `PENDING` appena confermata dall'operatore entra in coda solo
scaduto il tempo riservato (`email_invio_attesa_minuti`): fino ad allora la spedisce
l'applicazione (D-21). Il command lo sveglia un timer systemd (`backend/deploy/sveglie.json`).
Per ogni email in coda usa l'`email_account_id` della riga se e' acceso, altrimenti risolve
sul reparto; spedisce con `EmailDispatchService.spedisci_riga_registro`, la stessa sede
della conferma, e l'esito di una mail d'azienda lo chiude `config.fn_email_chiudi_esito`,
che a esito finale porta con se' la bozza (D-28).

Ogni mail e' isolata dalle altre (dal 2026-12-25): un errore la chiude `FAILED`, consuma un
tentativo, e il giro prosegue. Un a capo nell'oggetto diventa uno spazio.

## Sicurezza

- Password SMTP crittografata con Fernet (chiavi `DJANGO_FIELD_ENCRYPTION_KEYS`, separate dalla `SECRET_KEY`) — mai in chiaro in DB o API
- Guard su password NULL: `decrypt()` e `test_connection` gestiscono account senza password configurata
- Perimetro di bozze, allegati e registro dalla RLS (`script.fn_scope_email_ambito`); ogni scrittura della bozza da un verbo del DB che chiede `invia_email` in prima riga
- Path traversal guard su download e invio degli allegati (`normpath` + `startswith`, BB `percorso_allegato`)
- Formati degli allegati dal DB (`config.email_formati_ammessi`), non da una whitelist del backend
- Template rendering sicuro: solo sostituzione `{{chiave}}`, nessuna esecuzione codice; nel corpo HTML i valori passano dall'escape
- Outbox: lo stato lo scrive il DB dall'esito della riga del registro (SENT, SIMULATA in console mode, READY finche' il job riprova, DRAFT a tentativi esauriti)
- SMTP catch specifico: `(SMTPException, OSError, ValueError)` — errori di programmazione non mascherati
- Connessione SMTP chiusa in `finally` (no connection leak)

## Settings Django

| Setting | Default | Scopo |
| --- | --- | --- |
| `MAILERS['default']['BACKEND']` | `console` | Mailer Django (non usato dal service, che parla SMTP per-account). Sostituisce `EMAIL_BACKEND`, deprecato da Django 6.1 |
| `EMAIL_ATTACHMENTS_ROOT` | `{BASE_DIR}/email_attachments` | Root storage allegati |

⛔ Ritirati il 2026-12-20 `EMAIL_ATTACHMENT_MAX_SIZE_MB` ed `EMAIL_ATTACHMENT_MAX_COUNT`: i
limiti degli allegati sono parametri del DB (`email_allegato_max_mb`,
`email_allegati_max_numero`, con override per azienda), giudicati dal verbo.

## File Python

| File | Scopo |
| --- | --- |
| `apps/core/services/crypto_service.py` | Fernet encrypt/decrypt |
| `apps/core/db/email_repository.py` | Repository: verbi della bozza (`config.fn_email_bozza_*`), registro, account, template, fn_resolve |
| `apps/core/services/email_service.py` | EmailDispatchService: resolve, render, `send_raw` (SISTEMA), `spedisci_riga_registro` |
| `apps/core/services/email_outbox_service.py` | EmailOutboxService: bozze (anche da una stampa), conferma e invio, allegati |
| `apps/core/services/email_allegati_storage.py` | Radice e percorso degli allegati su disco (guard path traversal); `contenuto_allegato`, il lettore del file (anche di una stampa) |
| `apps/amm_software/api/email_views.py` | API admin (account, template, log) |
| `apps/core/api/email_views.py` | API operatore (outbox, allegati, log) |
| `apps/core/management/commands/send_pending_emails.py` | Command coda email |
| `apps/core/api/constants.py` | DEFAULT_LIMIT, MAX_LIMIT condivisi |
