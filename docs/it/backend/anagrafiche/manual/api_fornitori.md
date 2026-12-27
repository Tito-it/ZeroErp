# API Fornitori (Anagrafiche)

## Scopo

Endpoint REST per la gestione dei fornitori. Il fornitore e' un ruolo specializzato
del soggetto base (pattern `soggetti → soggetti_ruoli → fornitori`), con **una riga per
soggetto e azienda**: codice, condizioni di pagamento, rating, stato e qualifica sono di
quell'azienda. Lista e dettaglio mostrano i fornitori delle aziende del perimetro di chi
legge (row level security); quello di un'altra azienda è un 404.

## Contesto

Tutti gli endpoint risiedono sotto `/api/v1/anagrafiche/fornitori/`.
L'autenticazione avviene tramite token JWT (`Authorization: Bearer <token>`).
Le risposte seguono l'envelope standard `{"data": ...}`.
La view usa `DomainAPIView` con `area_funzionale = "anagrafiche"` e permesso
`model_permission = ("anagrafiche", "fornitore")` (tutti gli endpoint, export compreso). La creazione
chiede anche `TUTTO` su `contatto` e su `indirizzo` (`post_figli_scritti`), o è `403 E_PERMESSO_NEGATO`.

## Base URL

```
/api/v1/anagrafiche/fornitori/
```

## Dipendenze DB

| Oggetto | Tipo | Ruolo |
| --- | --- | --- |
| `anagrafiche.fornitori` | Tabella | Tabella master fornitore |
| `anagrafiche.vw_fornitori_dettaglio` | Vista | Source per lista/search (join soggetto + config) |
| `config.stati_fornitore` | Tabella | Stati operativi (VE, AT, SO, CE, BL) |
| `config.regimi_fiscali` | Tabella | Catalogo dei regimi (FK di `regime_fiscale_rf`; la vista ne espone la descrizione) |
| `anagrafiche.fn_crea_fornitore` | Funzione | Creazione in un'istruzione: ruolo FO (get or create), fornitore in stato `VE`, contatto e indirizzi del ruolo |
| `config.sistema_codici` + `script.fn_generate_codice` | Funzione | Auto-generazione codice fornitore |
| `anagrafiche.trgfn_soggetti_ruoli_guard_indirizzi_required` | Trigger | Verifica indirizzi obbligatori su assegnazione ruolo |

---

## 1. Lista fornitori

Restituisce l'elenco paginato dei fornitori con ricerca full-text e filtri.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/fornitori/` |
| **Throttling** | `is_search_endpoint = True` |

### Parametri query

| Parametro | Tipo | Obbligatorio | Descrizione |
| --- | --- | --- | --- |
| `search` | string | No | Ricerca full guidata dal catalogo `anagrafiche.fornitori` sui campi `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva` |
| `stato_fornitore_id` | int | No | Filtra per stato operativo (FK `config.stati_fornitore`) |
| `attivo` | bool | No | Filtra per flag attivo (`true`/`false`). Se omesso: nessun filtro |
| `limit` | int | No | Risultati per pagina (default: 25, max: 200) |
| `offset` | int | No | Offset per paginazione |
| `order_by` | string | No | Campo di ordinamento (default: `ragione_sociale_completa`) |
| `order_dir` | string | No | Direzione: `asc` o `desc`. Se omessa: `asc` su ogni colonna, date comprese (dal 2026-11-24 nessuna colonna ha un verso di partenza proprio: la regola «le date partono `desc`» è ritirata) |

**Colonne ordinabili:** `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`,
`stato_descrizione`, `modalita_pagamento_desc`, `emittente_ragione_sociale`, `data_insert`, `data_update`
(`codice_fiscale`, `partita_iva` e `attivo` non sono ordinabili). Un valore fuori
whitelist ripiega sul default.

### Risposta (200)

> **Naming (2026-06-28)**: `stato_codice_interno` è il codice **immutabile** dello stato
> (per la logica/severity: `AT`/`SO`/`CE`/…); `stato_codice` porta il `codice` **mutabile**
> (display). Per il display preferire `stato_descrizione`. Vedi linee-guida-sql.md §6c.

```json
{
  "data": {
    "count": 42,
    "results": [
      {
        "id": 1,
        "soggetto_ruolo_id": 50,
        "codice": "FO-000001",
        "attivo": true,
        "stato_codice_interno": "AT",
        "stato_codice": "AT",
        "stato_descrizione": "Attivo",
        "blocca_ordini": false,
        "soggetto_id": "a1b2c3d4-...",
        "ragione_sociale_completa": "Acme Srl",
        "codice_fiscale": "01234567890",
        "partita_iva": "01234567890",
        "id_fiscale_univoco_cf_piva": "01234567890",
        "valuta_iso": "EUR",
        "modalita_pagamento_codice": "BB",
        "modalita_pagamento_desc": "Bonifico Bancario",
        "termine_pagamento_codice": "30GG",
        "ritenuta_acconto": false,
        "regime_fiscale_rf": "RF01",
        "rating": 80,
        "qualifica_scadenza": null,
        "emittente_ragione_sociale": "Azienda Srl",
        "data_insert": "2026-01-15T10:30:00+01:00",
        "data_update": "2026-03-20T14:00:00+01:00"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

---

## 2. Crea fornitore

Crea un fornitore con un'unica chiamata a `anagrafiche.fn_crea_fornitore`
(atomica): assegna il ruolo FO al soggetto (get or create), inserisce il record
fornitore con stato iniziale `VE` (In verifica), il contatto del ruolo (se
presente) e gli indirizzi del ruolo.

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/fornitori/` |
| **Body** | JSON |
| **Handler** | `handle_post_json` |

### Prerequisiti

- Chi crea deve avere un'azienda di lavoro: il fornitore nasce per quella, e non si passa nel corpo
- Il soggetto deve esistere
- Il soggetto deve avere tutti gli indirizzi obbligatori definiti nella matrice
  `config.tipi_ruolo_tipi_indirizzo` per il tipo ruolo FORNITORE (verificato
  dal trigger DB `trgfn_soggetti_ruoli_guard_indirizzi_required`)

### Parametri body

| Campo | Tipo | Obbligatorio | Descrizione |
| --- | --- | --- | --- |
| `soggetto_id` | UUID | **Si** | ID del soggetto base |
| `codice` | string | No | Codice fornitore; se omesso lo genera `config.sistema_codici` |
| `valuta_id` | int | No | FK `config.valute` |
| `modalita_pagamento_id` | int | No | FK `config.modalita_pagamento` |
| `termine_pagamento_id` | int | No | FK `config.termini_pagamento` |
| `ritenuta_acconto` | bool | No | Soggetto a ritenuta d'acconto |
| `ritenuta_aliquota` | float | No | Aliquota ritenuta (obbligatoria se `ritenuta_acconto = true`, validato da trigger DB) |
| `regime_fiscale_rf` | string | No | Codice del catalogo `config.regimi_fiscali` (`codice_interno`, es. `RF01`), FK `fk_fornitori_regimi_fiscali` |
| `rating` | int | No | Rating qualifica 0-100 |
| `qualifica_scadenza` | date | No | Data scadenza qualifica (ISO 8601) |
| `note` | string | No | Note libere |
| `contatto` | object | No | Contatto del ruolo (`nominativo`, `tipo_contatto_id`, `email`, `telefono`, `cellulare`, `pec`, `unita_organizzativa_id`, `note`); vedi regola sotto |
| `indirizzi` | array | No | Indirizzi del ruolo (stessa grammatica degli indirizzi ruolo: `tipo_indirizzo_codice_interno` + indirizzo libero, `indirizzo_dettaglio_id` o via da risolvere). Non lista → 400 `E_ANAG_VALIDAZIONE` |

I booleani vanno inviati come booleani JSON (`true`/`false`); stringhe o numeri → 400 `E_VALIDATION_INPUT`.
Le stringhe vuote e i `null` valgono come campo assente (default DB).
Una chiave fuori da questa tabella → 400 `E_ANAG_VALIDAZIONE` (dal 2026-11-21: prima veniva
scartata in silenzio).

⚠️ **Campi ritirati il 2026-11-21** (brief-db-fornitore-doppioni-del-soggetto): `giorni_pagamento` e
`fine_mese` stanno nel termine (`termine_pagamento_id`); `split_payment` sul soggetto; `canale_fe` e
`pec_email` nei dati societari del soggetto; `bollo_esente` non ha sede sul fornitore. `regime_fiscale`
e' diventato `regime_fiscale_rf`. Mandarli e' un 400.

### Risposta (200)

```json
{
  "data": {
    "id": 1,
    "soggetto_ruolo_id": 50
  },
  "meta": { "request_id": "..." }
}
```

### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | `soggetto_id` mancante o non valido; chiave fuori contratto; `indirizzi` non lista; elemento indirizzo non oggetto; `regime_fiscale_rf` fuori catalogo (campo `regime_fiscale_rf`) |
| `E_ANAG_DUPLICATO` | 409 | Il soggetto è già fornitore dell'azienda (`uq_fornitori_ruolo_emittente`) o il codice esiste (`uq_fornitori_codice`, sul campo `codice`) |
| `E_EMITTENTE_NON_RISOLTO` | 400 | Chi crea non ha un'azienda di lavoro (per esempio il super admin su «tutte le aziende») |
| `E_ATTIVO_PADRE_NON_ATTIVO` | 409 | `regime_fiscale_rf` di un regime del catalogo **spento** (`attivo = false`): un regime spento non si assegna (D-6 di brief-db-fornitore-doppioni-del-soggetto, require del DB). `error.fields` = `regime_fiscale_rf` |
| `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` | 400 | Indirizzi obbligatori mancanti per il ruolo FO (trigger DB) |
| `E_FORNITORI_RITENUTA_ALIQUOTA_OBBLIGATORIA` | 400 | `ritenuta_acconto = true` senza `ritenuta_aliquota > 0` (trigger DB `trgfn_fornitori_guard_normalize`) |
| `E_CONTATTO_INCOMPLETO` | 400 | Payload `contatto` parziale: almeno un campo valorizzato MA mancano `nominativo` o `tipo_contatto_id`. Il `context.missing` lista i campi mancanti |

#### Regola contatto inline (refactor 28-04-2026)

Il contatto e' opzionale per il fornitore. Stati possibili applicati da
`classify_contatto_payload`:

- `EMPTY` (nessun campo valorizzato) → contatto NON creato, fornitore
  creato senza contatto inline
- `PARTIAL` (campi valorizzati MA mancano `nominativo`/`tipo_contatto_id`)
  → solleva `E_CONTATTO_INCOMPLETO` (sostituisce il vecchio silent
  skip che faceva perdere dati)
- `VALID` (`nominativo` + `tipo_contatto_id` presenti) → procede

#### Normalizzazione fiscale automatica (trigger DB)

Il trigger `trgfn_fornitori_guard_normalize` applica:

- se `ritenuta_acconto = false` → `ritenuta_aliquota` forzato a `NULL`
- se `ritenuta_acconto = true` con aliquota non valida → solleva
  `E_FORNITORI_RITENUTA_ALIQUOTA_OBBLIGATORIA`

---

### Valori proposti — `GET /api/v1/anagrafiche/fornitori/form-defaults/`

I valori che il form di un fornitore nuovo propone: `valuta_id`, `valuta_codice`, `valuta_descrizione`. È la valuta
dell'azienda di chi lavora o, senza, quella del gestore (`resolve_valuta_default`, la stessa dei documenti di vendita);
`null` se nessuna delle due c'è. È solo una proposta: una creazione senza `valuta_id` la lascia vuota.

---

## 3. Dettaglio fornitore

Restituisce il dettaglio completo di un fornitore con dati soggetto e decodifiche FK.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/fornitori/{fornitore_id}/` |

### Risposta (200)

```json
{
  "data": {
    "id": 1,
    "uid": "019bac81-0000-...",
    "codice": "FO-000001",
    "attivo": true,
    "soggetto_ruolo_id": 50,
    "stato_fornitore_id": 2,
    "emittente_ragione_sociale": "Azienda Srl",
    "soggetto_id": "a1b2c3d4-...",
    "ragione_sociale_completa": "Acme Srl",
    "codice_fiscale": "01234567890",
    "partita_iva": "01234567890",
    "valuta_id": 1,
    "valuta_iso": "EUR",
    "modalita_pagamento_id": 3,
    "modalita_pagamento_descrizione": "Bonifico Bancario",
    "termine_pagamento_id": null,
    "termine_pagamento_descrizione": null,
    "ritenuta_acconto": false,
    "ritenuta_aliquota": null,
    "regime_fiscale_rf": "RF01",
    "regime_fiscale_codice": "RF01",
    "regime_fiscale_descrizione": "Ordinario",
    "rating": 80,
    "qualifica_scadenza": null,
    "stato_codice_interno": "AT",
    "stato_codice": "AT",
    "stato_descrizione": "Attivo",
    "blocca_ordini": false,
    "note": null,
    "data_insert": "2026-01-15T10:30:00+01:00",
    "data_update": "2026-03-20T14:00:00+01:00"
  },
  "meta": { "request_id": "..." }
}
```

### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_ANAG_NOT_FOUND` | 404 | Fornitore inesistente o di un'azienda fuori dal perimetro |

---

## 4. Aggiorna fornitore

Aggiornamento parziale (delta) dei campi editabili del fornitore.
Solo i campi inclusi nel payload vengono modificati. Il corpo deve essere un
oggetto JSON con sole chiavi della tabella sotto: una chiave fuori contratto → 400.

| | |
|---|---|
| **Metodo** | `PATCH` |
| **URL** | `/api/v1/anagrafiche/fornitori/{fornitore_id}/` |
| **Body** | JSON oggetto |

### Campi editabili

| Campo | Tipo | Note |
| --- | --- | --- |
| `stato_fornitore_id` | int | FK `config.stati_fornitore` (trigger require_attivo) |
| `attivo` | bool | Flag attivazione |
| `valuta_id` | int | Nullable |
| `modalita_pagamento_id` | int | Nullable |
| `termine_pagamento_id` | int | Nullable (trigger require_attivo) |
| `ritenuta_acconto` | bool | |
| `ritenuta_aliquota` | float | Nullable (obbligatoria se ritenuta_acconto, trigger DB) |
| `regime_fiscale_rf` | string | Nullable; codice di `config.regimi_fiscali` (FK `fk_fornitori_regimi_fiscali`) |
| `rating` | int | Nullable, 0-100 (check DB) |
| `qualifica_scadenza` | date | Nullable |
| `note` | string | Nullable |

**Normalizzazione:** le stringhe vuote nei campi nullable vengono convertite a `NULL`.

### Risposta (200)

```json
{
  "data": { "updated": true },
  "meta": { "request_id": "..." }
}
```

### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | Chiave fuori contratto (anche i campi ritirati il 2026-11-21, vedi la creazione); corpo vuoto (dal 2026-10-14: prima 404); `regime_fiscale_rf` fuori catalogo (campo `regime_fiscale_rf`) |
| `E_VALIDATION_INPUT` | 400 | Corpo non JSON o non oggetto |
| `E_ATTIVO_PADRE_NON_ATTIVO` | 409 | `regime_fiscale_rf` di un regime del catalogo **spento** (`attivo = false`): un regime spento non si assegna (D-6 di brief-db-fornitore-doppioni-del-soggetto, require del DB). `error.fields` = `regime_fiscale_rf`; anche `attivo: true` su un fornitore che tiene un regime spento nel frattempo |
| `E_ANAG_NOT_FOUND` | 404 | Fornitore non trovato |

---

## Regole di business (DB-first)

Le seguenti regole sono gestite dal database tramite trigger e vincoli, non dal
backend Python:

| Regola | Oggetto DB |
| --- | --- |
| Validazione ruolo FO | `trgfn_fornitori_guard_ruolo_fornitore` |
| Coerenza ritenuta (aliquota obbligatoria se ritenuta_acconto = true) | `trgfn_fornitori_guard_normalize` |
| Blocco modifica codice | `script.trgfn_lock_columns('codice')` |
| Blocco delete senza GUC | `script.trgfn_delete_block_by_guc('zeroerp.maintenance_ruoli_delete')` |
| Require attivo su stato_fornitore_id | `dbops.trgfn_child_requires_active_parent` |
| Require attivo su termine_pagamento_id | `dbops.trgfn_child_requires_active_parent` |
| Indirizzi obbligatori per ruolo FO | `trgfn_soggetti_ruoli_guard_indirizzi_required` |
| Rating range 0-100 | `chk_fornitori_rating` |
| Ritenuta aliquota range | `chk_fornitori_ritenuta_aliquota` |
| Regime fiscale dal catalogo | `fk_fornitori_regimi_fiscali` → `config.regimi_fiscali(codice_interno)` |
| Auto-generazione codice | `config.sistema_codici` + `script.fn_generate_codice` |
| Storicizzazione | `script.trgfn_storico_generic('fornitori_id')` |
| Audit timestamp/user | `script.trgfn_audit_data_user_generic` |

## Note di migrazione

Nessuna — gli endpoint sono nuovi, non sostituiscono API esistenti.
