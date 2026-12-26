# API Parametri di sistema — Impostazioni (Django)

> ⚠️ **Il parametro dell'IVA di default si chiama `DEFAULT_IVA` dal 2026-08-31**,
> e porta il **`codice_interno`** dell'aliquota — non il suo id. Si chiamava
> `DEFAULT_IVA_ID` e valeva `16`.
> ⛔ **Non si fa `int()` sul suo valore**: il `codice_interno` è `22`, cioè un
> numero, quindi il cast **non fallirebbe** — darebbe l'**id 22**, che oggi in
> `config.iva` non esiste ma che il modello ammette eccome. Si risolve col
> lookup su `config.iva.codice_interno`
> ([api_catalogo](../../catalogo/manual/api_catalogo.md), form-defaults articolo).

## Scopo

Esporre via HTTP la gestione dei parametri di sistema con risoluzione override multi-livello (user, categoria cliente, group, emittente fiscale) e CRUD override (personale, emittente, categoria cliente).

## Contesto

I parametri di sistema (`config.parameters`) definiscono valori di configurazione globali (es. `DEFAULT_IVA`, `UI_THEME`). Ogni parametro puo' essere sovrascritto a piu' livelli tramite `config.parameter_overrides`, con catena di priorita':

```
utente > categoria cliente > gruppo > emittente fiscale > sessione > funzione > default
```

La risoluzione e' gestita dalla funzione DB `script.fn_get_parameter_full()`. La lista completa con tutti i livelli e' fornita da `script.fn_list_parameters_for_user()`.

**Due profili di accesso** (il superuser Django non ne è uno: vale come ogni altro utente):

| Profilo | Cosa puo' fare |
|---------|----------------|
| Utente | Vede tutti i parametri, crea/modifica/elimina solo i propri override (`scope=user`), tranne quelli delle **soglie di autorizzazione** |
| Amministratore (`IsAdminZeroERP`: binding `SUPER_ADMIN`) | Come utente + override `scope=emittente` e `scope=categoria_cliente`, le soglie, e l'override personale di **un altro utente** (`django_user_id`) |

⛔ **Una soglia non la scrive l'interessato** (dal 2026-12-26). Un parametro con
`soglia_autorizzazione = true` (lo sconto e la maggiorazione massimi) decide che cosa si può
fare senza approvazione: il suo override, di ogni ambito, lo crea, modifica e cancella solo un
amministratore. La regola è del DB (`E_PERMESSO_NEGATO`); la view risponde prima, con
403 `E_PERMISSION_DENIED`. Il modello:
[configurazione e gestione parametri](../../../guide/configurazione-e-gestione-parametri.md).

---

## Endpoint

### 1. Risoluzione parametri (valori finali)

- Metodo: `GET`
- Path: `/api/v1/core/parameters/defaults/`
- Auth: JWT, `skip_area_check = True`
- Query param:
  - `codes` (string) — codici separati da virgola (es. `DEFAULT_IVA,DEFAULT_CURRENCY`). Se assente o vuoto la risposta e' `200` con `data: {}`. Oltre 20 codici l'eccedenza viene scartata in silenzio
- Output `200`:
```json
{
  "data": {
    "DEFAULT_IVA": "22",
    "DEFAULT_CURRENCY": "EUR"
  },
  "meta": { "request_id": "..." }
}
```
- Regole:
  - Risoluzione con override user → categoria cliente → group → emittente → default, identica per ogni utente (`SUPER_ADMIN` compreso); la categoria cliente qui non viene passata, quindi quel livello non scatta
  - Codici non trovati vengono esclusi dal risultato (nessun errore)
  - Limite massimo 20 codici per richiesta (protezione DOS): i successivi vengono ignorati
- Uso frontend: il composable `useParameterDefaults` (tabella «Frontend» in fondo)
```javascript
const { defaults, load } = useParameterDefaults(['DEFAULT_IVA'])
load()
// defaults.value.DEFAULT_IVA → "22"  (codice_interno, NON un id)
```

---

### 2. Lista parametri con livelli override

- Metodo: `GET`
- Path: `/api/v1/core/parameters/settings/`
- Auth: JWT, `skip_area_check = True`
- Query params (tutti opzionali):
  - `categoria_cliente_id` (smallint) — attiva il livello `categoria_cliente` nella cascata visualizzata (fra `user` e `group`). Valorizza `categoria_cliente_value` e `categoria_cliente_override_id` nelle righe risposta. Non numerico o ≤ 0 → 400 `E_VALIDATION_INPUT`, come `billing_account_id`.
  - `billing_account_id` (int) — alternativa al precedente: il BE deriva la categoria dal BA col BB `categoria_cliente_da_query`. Non numerico o ≤ 0 → 400 `E_VALIDATION_INPUT`; BA inesistente **o fuori dallo scope** dell'operatore (la RLS di `anagrafiche.billing_account` non lo restituisce) → 404 `E_BILLING_ACCOUNT_NOT_FOUND` (dal 2026-11-27; prima `E_ANAG_NOT_FOUND`), senza distinguere i due casi. Ignorato se `categoria_cliente_id` esplicito è presente (priorità all'esplicito).
  - `django_user_id` (int) — admin: i livelli gruppo e utente, e il valore risolto, di questo utente invece che di chi chiama; l'emittente resta quello su cui lavora chi chiama. Un altro utente da non amministratore → 403 `E_PERMISSION_DENIED`; inesistente → 400 `E_PARAMETER_VALIDATION`
  - `code` (string) — il solo parametro con questo codice (uguaglianza esatta). Con `django_user_id` è la riga che il drawer legge per l'utente scelto
- Output `200`:
```json
{
  "data": [
    {
      "code": "DEFAULT_IVA",
      "description": "Aliquota IVA predefinita per documenti",
      "default_value": "22",
      "emittente_value": "10",
      "emittente_override_id": 7,
      "group_value": null,
      "categoria_cliente_value": null,
      "categoria_cliente_override_id": null,
      "user_value": "5",
      "user_override_id": 42,
      "resolved_value": "5",
      "ammette_override": true,
      "soglia_autorizzazione": false,
      "utenti_personalizzati": 1,
      "categorie_personalizzate": null
    },
    {
      "code": "VENDITE_MAX_SCONTO_PCT",
      "description": "Sconto massimo percentuale ammesso senza approvazione",
      "default_value": "10",
      "emittente_value": "12",
      "emittente_override_id": 8,
      "group_value": "20",
      "categoria_cliente_value": "5",
      "categoria_cliente_override_id": 314,
      "user_value": null,
      "user_override_id": null,
      "resolved_value": "5",
      "ammette_override": true,
      "soglia_autorizzazione": true,
      "utenti_personalizzati": null,
      "categorie_personalizzate": 1
    }
  ],
  "meta": { "request_id": "..." }
}
```
- Regole:
  - Restituisce **tutti** i parametri di `config.parameters`
  - Per ogni parametro: valore a ciascun livello di scope + valore risolto finale
  - Cascata di risoluzione (post brief DB 2026-05-19, migration `20260519-01-recreate-fn-list-parameters-for-user-categoria-cliente-mctit`): `user > categoria_cliente > group > emittente > default`
  - `user_override_id` / `emittente_override_id` / `categoria_cliente_override_id`: ID dei rispettivi override (null se assente), da usare nel DELETE con lo `scope` corrispondente. `categoria_cliente_override_id` è **bigint** (non integer) per coerenza con `config.parameter_overrides.id` (derivato via `%TYPE`).
  - `emittente_fiscale_id` risolto automaticamente: è l'emittente **di chi agisce** (BB `contesto_cascata`, cioè `script.fn_resolve_emittente_for_user`: l'emittente attivo, poi la riga di `config.user_emittenti_fiscali`). In «tutti gli emittenti» è NULL e il livello emittente si salta, come in `script.fn_get_parameter_di_sessione`. ⛔ Fino al 2026-11-25 ripiegava sul gestore globale (la riga `is_default` senza BA di `anagrafiche.emittenti_fiscali_billing_account`): il gestore globale non è l'emittente di nessuno che agisca ([architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) §7.1, «Su quale azienda agisce chi lavora»)
  - `billing_account_id` che non risulta (inesistente o fuori scope): 404 `E_BILLING_ACCOUNT_NOT_FOUND` (dal 2026-11-27, prima `E_ANAG_NOT_FOUND`; dal 2026-10-08; prima la categoria restava NULL senza errore)
  - `ammette_override`: la famiglia del parametro (`config.parameters.ammette_override`, NOT NULL, dal 2026-10-25, [brief-db-parametri-senza-override](../../../dev/work-done/2026/brief-db-parametri-senza-override.md)). Dove e' `false` il parametro vale per tutti: i livelli sono `null` e `resolved_value` e' il default per costruzione, perche' il DB rifiuta ogni override (endpoint 3). La UI non offre la personalizzazione su quelle righe
  - `soglia_autorizzazione`: il parametro è un permesso, e i suoi override li scrive solo chi amministra (dal 2026-12-26). La UI lo apre in sola consultazione a chi non amministra
  - `utenti_personalizzati` / `categorie_personalizzate` (int o `null`): per quanti utenti e per quante categorie cliente il parametro ha un override acceso (dal 2026-12-26, `20261226-51`). Le valorizza il DB solo quando chi chiama è `SUPER_ADMIN`, qualunque `django_user_id` sia passato; `null` agli altri e quando sono zero. I nomi li dà l'endpoint 5
  - `categoria_cliente_value` / `categoria_cliente_override_id` sono SEMPRE presenti come chiavi nello shape della risposta; restano `null` se la richiesta non ha passato né `categoria_cliente_id` né `billing_account_id`
  - Delega a `script.fn_list_parameters_for_user(p_django_user_id, p_group_ids, p_emittente_fiscale_id, p_categoria_cliente_id)` (firma 4-arg)

---

### 3. Crea o aggiorna override

- Metodo: `POST`
- Path: `/api/v1/core/parameters/settings/override/`
- Auth: JWT, `skip_area_check = True`
- Body JSON:
  - `parameter_code` (string, **obbligatorio**) — codice parametro da sovrascrivere
  - `value` (string) — nuovo valore dell'override, **obbligatorio**: assente o `null` → 400 `E_PARAMETER_VALIDATION` (campo `value`), niente scritto (dal 2026-10-21: prima diventava un override con stringa vuota e risposta 200). `""` esplicito resta un valore
  - `scope` (string, opzionale, default `"user"`) — uno fra:
    - `"user"` — override personale (default, qualunque utente)
    - `"emittente"` — override per emittente fiscale (admin-only; EF derivato dal profilo utente)
    - `"categoria_cliente"` — override per categoria cliente (admin-only; richiede `categoria_cliente_id` esplicito, Phase B 2026-05-19)
  - `categoria_cliente_id` (int, **obbligatorio se `scope="categoria_cliente"`**) — ID smallint della categoria; il BE rifiuta valori non-positivi
  - `django_user_id` (int, opzionale, solo con `scope="user"`) — l'utente a cui vale l'override. Assente = chi chiama; un altro utente solo da amministratore
- Output `200`:
```json
{
  "data": {
    "override_id": 42,
    "scope": "categoria_cliente"
  },
  "meta": { "request_id": "..." }
}
```
- Regole:
  - Esegue UPSERT su `config.parameter_overrides` di un override per **un** ambito, la sola dimensione dello scope valorizzata:
    - `user` → `django_user_id` = l'utente indicato, o chi chiama
    - `emittente` → `emittente_fiscale_id` = l'emittente su cui scrive chi agisce (BB `emittente_per_scrivere`); in «tutti gli emittenti» **400 `E_EMITTENTE_NON_RISOLTO`**, niente scritto
    - `categoria_cliente` → `categoria_cliente_id = <id>`
    Che le altre dimensioni siano NULL lo garantisce il DB (`chk_parameter_overrides_un_ambito`, dal 2026-10-07): le righe miste non esistono. Fino ad allora il perimetro lo teneva il repository (F-5 dell'[analisi difetti](../../../dev/work-done/2026/analisi-be-difetti-emersi-verifica-doc-api-core.md)).
  - Se l'override esiste gia' sullo stesso ambito, aggiorna il valore e `data_update` e lo **riattiva** (`attivo = true`): impostare un override vuol dire volerlo in vigore. L'upsert e' un `INSERT … ON CONFLICT ON CONSTRAINT uq_overrides_full_scope_v6 DO UPDATE` (unicita' `NULLS NOT DISTINCT`): due richieste concorrenti sullo stesso ambito non creano un doppione e non rispondono errore, la seconda aggiorna (dal 2026-10-07; prima il vincolo v4 non scattava e il doppione era possibile). Fino al 2026-09-28 una riga spenta (`attivo` false o NULL) veniva aggiornata e restava spenta — risposta con l'id, ma override ignorato dalla risoluzione e assente dalla lista, che leggono solo `attivo = true`
  - Se il `parameter_code` non esiste in `config.parameters` → **404 `E_PARAMETER_NOT_FOUND`**, niente scritto (dal 2026-09-28, E-9: prima `E_DATABASE` 400 dalla violazione del NOT NULL)
  - Se il parametro vale per tutti (`ammette_override = false`) → **400 `E_PARAMETER_OVERRIDE_NON_AMMESSO`** dal guard del DB (`config.trgfn_parameter_overrides_guard_ammette_override`), niente scritto. Il rimedio e' cambiare il default. Fino al 2026-10-25 l'override nasceva e il lettore del default lo ignorava
- Errori:
  - `E_PARAMETER_VALIDATION` (400) — codice parametro vuoto, `value` assente o `null`, `scope` non ammesso, `categoria_cliente_id` mancante/non-positivo per scope categoria, `django_user_id` malformato o inesistente
  - `E_EMITTENTE_NON_RISOLTO` (400) — scope `emittente` in «tutti gli emittenti»: si sceglie l'emittente in alto
  - `E_PERMISSION_DENIED` (403) — da non-admin: scope `emittente` o `categoria_cliente`, una soglia di autorizzazione, l'override di un altro utente
  - `E_SCOPE_EMITTENTE` (403, dal DB) — override su un emittente fuori dal perimetro di chi scrive. Il BE scrive solo sull'emittente di chi agisce e non lo incontra; è la rete del guard `config.trgfn_parameter_overrides_guard_emittente_scope` (`20261124-13`), che guarda la riga di prima e di dopo
  - `E_PARAMETER_NOT_FOUND` (404) — `parameter_code` inesistente
  - `E_PARAMETER_OVERRIDE_NON_AMMESSO` (400, dal DB) — parametro che vale per tutti (`ammette_override = false`)

---

### 4. Rimuovi override

- Metodo: `DELETE`
- Path: `/api/v1/core/parameters/settings/override/<override_id>/`
- Auth: JWT, `skip_area_check = True`
- Path param:
  - `override_id` (int, **obbligatorio**) — ID dell'override da rimuovere (ottenuto da endpoint 2: `user_override_id` / `categoria_cliente_override_id` / equivalente per emittente)
- Query param:
  - `scope` (string, opzionale, default `"user"`) — coerente col POST: `user` / `emittente` / `categoria_cliente`
  - `categoria_cliente_id` (int, **obbligatorio se `scope="categoria_cliente"`**)
  - `django_user_id` (int, opzionale, solo con `scope="user"`) — l'utente dell'override. Assente = chi chiama; un altro utente solo da amministratore. Malformato → 400 `E_VALIDATION_INPUT`
- Output `200`:
```json
{
  "data": {
    "deleted": true,
    "scope": "categoria_cliente"
  },
  "meta": { "request_id": "..." }
}
```
- Regole:
  - Si cancella l'override per id **e** scope: l'id di un altro proprietario non basta:
  - `user` → `django_user_id` = l'utente indicato, o chi chiama. Una soglia la toglie solo un amministratore: senza l'override restrittivo la soglia si alza
  - `emittente` → `emittente_fiscale_id` = l'emittente di chi agisce (admin-only, BB `emittente_per_scrivere`; in «tutti gli emittenti» 400 `E_EMITTENTE_NON_RISOLTO`)
  - `categoria_cliente` → `categoria_cliente_id = <id query param>` (admin-only). Difesa anti-tampering: niente cancellazione cross-categoria.
- Errori:
  - `E_PARAMETER_NOT_FOUND` (404) — override non trovato o non appartenente allo scope
  - `E_PARAMETER_VALIDATION` (400) — ID override non valido, `scope` non ammesso o `categoria_cliente_id` mancante/non-positivo
  - `E_EMITTENTE_NON_RISOLTO` (400) — scope `emittente` in «tutti gli emittenti»
  - `E_PERMISSION_DENIED` (403) — da non-admin: scope `emittente` o `categoria_cliente`, una soglia di autorizzazione, l'override di un altro utente
  - `E_SCOPE_EMITTENTE` (403, dal DB) — la rete del guard di scope anche sul DELETE (`20261124-13`); il filtro del BE sull'emittente di chi agisce non la fa scattare

---

### 5. Per chi è personalizzato un parametro

- Metodo: `GET`
- Path: `/api/v1/core/parameters/settings/personalizzazioni/`
- Auth: JWT, solo `SUPER_ADMIN` (`AdminAPIView`): nomina ogni utente. Agli altri 403
- Query param:
  - `code` (string, **obbligatorio**) — codice del parametro, uguaglianza esatta
- Output `200`:
```json
{
  "data": {
    "utenti": [
      {
        "override_id": 42, "auth_user_id": 8, "username": "m.rossi", "denominazione": "Rossi Mario",
        "is_active": true, "value": "7", "user_update": "admin", "data_update": "2026-12-26T10:12:00+01:00"
      }
    ],
    "categorie_cliente": [
      {
        "override_id": 50, "categoria_cliente_id": 3, "codice": "ORO", "descrizione": "Oro",
        "is_active": true, "value": "5", "user_update": "admin", "data_update": "2026-12-26T10:15:00+01:00"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```
- Regole:
  - Solo gli override accesi: uno spento non vale, e non è in elenco
  - `is_active` è dell'utente (o della categoria): un utente disattivato resta in elenco, perché il suo override esiste ancora
  - `denominazione` è `null` se la credenziale non ha una persona dietro
  - Un codice inesistente dà due elenchi vuoti
  - Si toglie con l'endpoint 4: `override_id`, lo `scope`, e l'id dell'utente o della categoria
- Errori:
  - `E_PARAMETER_VALIDATION` (400) — `code` assente o vuoto

---

## Dipendenze DB

| Risorsa | Tipo | Uso |
|---------|------|-----|
| `config.parameters` | Tabella | Definizione parametri (code, default_value, description) |
| `config.parameter_overrides` | Tabella | Override per scope (user, group, emittente, session, function) |
| `script.fn_get_parameter_full()` | Funzione | Risoluzione singolo parametro con catena di priorita' |
| `script.fn_list_parameters_for_user()` | Funzione | Lista completa parametri con valori a ogni livello per l'utente |
| `script.fn_resolve_emittente_for_user()` | Funzione | L'emittente di chi agisce: l'emittente attivo se valido per l'utente, poi la riga di `config.user_emittenti_fiscali`; NULL in «tutti gli emittenti». Nessun ripiego sul gestore globale (dal 2026-11-25) |
| `config.trgfn_parameter_overrides_guard_emittente_scope()` | Funzione trigger | Guard di scope degli override per emittente, su INSERT, UPDATE e DELETE (`20261124-13`) |

## Codici errore

| Codice | HTTP | Descrizione |
|--------|------|-------------|
| `E_PARAMETER_NOT_FOUND` | 404 | Parametro o override non trovato |
| `E_PARAMETER_VALIDATION` | 400 | Valore parametro non valido o parametri di input mancanti |
| `E_PARAMETER_OVERRIDE_NON_AMMESSO` | 400 | Override su un parametro che vale per tutti (`ammette_override = false`): lo rifiuta il DB |
| `E_EMITTENTE_NON_RISOLTO` | 400 | Override per emittente in «tutti gli emittenti» |
| `E_PERMISSION_DENIED` | 403 | Da non amministratore: scope `emittente` / `categoria_cliente`, una soglia di autorizzazione, i parametri di un altro utente |
| `E_PERMESSO_NEGATO` | 403 | Dal DB: la rete del guard `config.trgfn_parameter_overrides_guard_soglia` sulle soglie |
| `E_SCOPE_EMITTENTE` | 403 | Dal DB: override per emittente fuori dal perimetro di chi scrive (INSERT, UPDATE, DELETE) |

## Architettura backend

```
views_parameters.py (5 APIView)
    |
    ├── get_user_context(request, svc) — helper condiviso estrazione contesto
    |
    v
parameter_service.py (ParameterService)
    |
    v
parameter_repository.py (ParameterRepository)
    |
    ├── get_parameter()       → fn_get_parameter_full()
    ├── get_parameters()      → fn_get_parameter_full() x N
    ├── list_for_user()       → fn_list_parameters_for_user()
    ├── list_personalizzazioni() → override accesi per utente e per categoria
    ├── upsert_{user,emittente,categoria_cliente}_override() → INSERT … ON CONFLICT ON CONSTRAINT uq_overrides_full_scope_v6 DO UPDATE
    └── delete_{user,emittente,categoria_cliente}_override() → DELETE con verifica di appartenenza allo scope
```

## Frontend

| Componente | Percorso | Scopo |
|------------|----------|-------|
| `fetchParameterSettings` | `core/apiCore.js` | GET lista parametri con livelli |
| `fetchParameterPersonalizzazioni` | `core/apiCore.js` | GET per chi è personalizzato un parametro |
| `upsertParameterOverride` | `core/apiCore.js` | POST upsert override |
| `deleteParameterOverride` | `core/apiCore.js` | DELETE override |
| `useParameterSettings` | `core/composables/useParameterSettings.js` | Composable generico load/save/remove |
| `useParameterDefaults` | `core/composables/useParameterDefaults.js` | Composable risoluzione default per form |
| `ParameterFallback` | `core/components/ParameterFallback.vue` | Visualizzazione catena fallback (riutilizzabile) |
| `resolveParameterLevel`, `puoPersonalizzare` | `core/utils/parameterLevel.js` | Livello di provenienza; a chi si offre la personalizzazione |
| `OperatoreLookup` | `core/components/OperatoreLookup.vue` | La scelta dell'utente nel drawer (solo amministratori) |
| `ImpostazioniView` | `config/views/ImpostazioniView.vue` | Pagina principale |
| `ImpostazioniSearchTable` | `config/components/ImpostazioniSearchTable.vue` | Lista a catalogo (`config.parametri_impostazioni`) con le azioni di riga |
| `ImpostazioniOverrideDrawer` | `config/components/ImpostazioniOverrideDrawer.vue` | Drawer edit override con catena fallback |
| `PersonalizzazioniParametro` | `config/components/PersonalizzazioniParametro.vue` | Nel drawer, chi ha un valore suo: il clic lo apre nel form, il cestino lo toglie |
| `useImpostazioniStore` | `config/stores/impostazioni.js` | Store-lista (`createListaStore`): pagina, ricerca e ordinamento dal backend; override |
