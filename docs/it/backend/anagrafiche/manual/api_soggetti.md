# API Soggetti (Anagrafiche)

## Scopo

Endpoint REST per la gestione completa dei soggetti anagrafici: persone fisiche (PF),
persone giuridiche (PG) ed enti. Copre CRUD soggetti, contatti, indirizzi, ruoli
e utility di validazione/generazione codice fiscale.

## Contesto

Tutti gli endpoint risiedono sotto `/api/v1/anagrafiche/soggetti/`.
L'autenticazione avviene tramite token JWT (`Authorization: Bearer <token>`).
Le risposte seguono l'envelope standard `{"data": ..., "meta": {...}}`.
Permesso: `model_permission = ("anagrafiche", "soggetto")` sugli endpoint
`soggetti/...` (lista, dettaglio, export, ruoli), `("anagrafiche", "contatto")` su
`soggetti/<id>/contatti/...` (§5, §6) e `("anagrafiche", "indirizzo")` su
`soggetti/<id>/indirizzi/...` (§7, §8): il livello del soggetto non limita quello dei
suoi figli ([guida permessi §4.3](../../../guide/architettura-permessi-e-autorizzazioni.md)); i lookup
`soggetti-ruoli/...` e `istanze-utility/...` hanno `skip_area_check` con scope emittente.
La logica di business e i default (stato IT, socio unico, liquidazione) sono gestiti
dal DB tramite funzioni e trigger; il backend orchestra e valida.

## Base URL

```
/api/v1/anagrafiche/soggetti/
```

---

## 1. Lista soggetti

Restituisce l'elenco paginato dei soggetti con ricerca full-text e filtro per tipo.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti/` |

### Parametri query

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `search` | string | No | Ricerca libera sulle colonne che il catalogo della lista `anagrafiche.soggetti` accende per l'operatore (le decide il catalogo, non il codice: `ricerca_full` nella configurazione della lista). Sotto 3 caratteri non filtra (nessun 400). Vale anche per l'export |
| `tipo_soggetto_dettaglio_id` | int | No | Filtra per tipo soggetto (PF, SRL, SPA, ecc.) |
| `da_verificare` | bool | No | `true` / `false`: i soggetti nati da un'iscrizione e ancora (o non più) da verificare. Assente = tutti. Anche ordinabile (`order_by=da_verificare`) e nell'export (dal 2026-12-08, R-B7-1 del brief-db-accessi-area-clienti) |
| `limit` | int | No | Righe per pagina (default 25, max 200) |
| `offset` | int | No | Offset per paginazione |
| `order_by` | string | No | `codice`, `ragione_sociale_completa` (default), `id_fiscale_univoco_cf_piva`, `tipo_descrizione`, `da_verificare`, `data_insert`; fuori whitelist → **400** `E_VALIDATION_INPUT` (dal 2026-10-20) |
| `order_dir` | string | No | `asc` o `desc`. Se omessa: `asc`, salvo `data_insert` che parte `desc` |

### Risposta (200)

```json
{
  "data": {
    "count": 42,
    "results": [
      {
        "id": "a1b2c3d4-...",
        "codice": "S000001",
        "ragione_sociale_completa": "Rossi Mario",
        "codice_fiscale": "RSSMRA80A01H501Z",
        "partita_iva": null,
        "id_fiscale_univoco_cf_piva": "RSSMRA80A01H501Z",
        "cognome": "Rossi",
        "nome": "Mario",
        "ragione_sociale": null,
        "da_verificare": false,
        "tipo_descrizione": "Privato",
        "tipo_soggetto_dettaglio_id": 1,
        "natura_soggetto": "PF",
        "ruoli": [
          { "soggetto_ruolo_id": 1, "codice": "CL", "descrizione": "Cliente" }
        ]
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

**`ruoli`** porta i soli ruoli che chi chiama vede: il cliente, il fornitore e il reseller di un'azienda fuori dal suo
perimetro non ci sono. Gli altri ruoli si vedono da ogni azienda. La stessa regola vale per il dettaglio (§3), per
l'export e per la lista dei ruoli (§9.1).

**Il soggetto senza natura** è in elenco, con `tipo_descrizione`, `tipo_soggetto_dettaglio_id` e
`natura_soggetto` a `null`: va visto per completarlo, perché finché la natura manca non riceve ruoli
(`E_RUOLO_NATURA_TIPO_DET_NULL`). Non c'è invece il soggetto di un processo automatico, cioè chi **non ha
natura** e ha un ruolo di un tipo che non la chiede (`config.tipi_ruoli.natura_richiesta = false`): non è
un'anagrafica. La stessa regola vale per l'export e per il dettaglio (§3, dove è un 404). Dal 2026-12-21
(D-R-36 di brief-db-reseller): prima il soggetto senza natura non compariva.

### Esempio

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/?search=rossi&limit=10"
```

---

## 2. Creazione soggetto

Crea un soggetto completo (PF o PG) in una singola transazione. Il tipo di soggetto
determina il percorso: PF richiede cognome/nome/CF, PG richiede ragione sociale.
Il DB risolve automaticamente i default (stato IT, socio unico, liquidazione) dalla
tabella `config.parameters`.

Se `auto_clone` e' `true` (default), il primo indirizzo fornito viene clonato per tutti
i tipi indirizzo obbligatori non compilati, secondo la matrice indirizzi del tipo soggetto.

**Permesso**: oltre al livello `TUTTO` su `soggetto`, serve `TUTTO` su `contatto` e su `indirizzo` (`post_figli_scritti`), anche se il corpo non ne porta: la nascita li scrive comunque. Senza, `403 E_PERMESSO_NEGATO`.

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipo_soggetto_dettaglio_id` | int | Si | ID del tipo soggetto (PF, SRL, SPA, ecc.) |
| `cognome` | string | Si (PF) | Cognome della persona fisica |
| `nome` | string | Si (PF) | Nome della persona fisica |
| `ragione_sociale` | string | Si (PG) | Ragione sociale della persona giuridica |
| `codice_fiscale` | string | Si (PF), facoltativo (PG) | Codice fiscale — validato per congruenza (PF) |
| `partita_iva` | string | No | Partita IVA — anche per la ditta individuale (PF), dove la pretende il DB |
| `stato_iso2` | string | No | Codice ISO2 dello stato dell'identificativo fiscale. Assente o `null` = lo stato proposto dal DB (parametro `STATO_PROPOSTO_ISO2`); il form lo preseleziona a video dal lookup degli stati (`proposto`) |
| `data_nascita` | string (ISO) | No | Data di nascita (PF), formato `YYYY-MM-DD` |
| `comune_nascita_id` | int | No | Comune di nascita (PF); per chi è nato all'estero, il comune dello stato. Nella tabella è `comune_id`: un rifiuto del DB sul luogo torna su questa chiave (vedi «Regole trasversali») |
| `sesso` | string | Secondo il tipo | `M`, `F` o `X` («serve, ma non si puo' stabilire»); vuoto = non indicato. **Nessun default**: quando serve lo dice `sesso_policy` del tipo (vedi sotto) |
| `auto_clone` | bool | No | Clona indirizzo per tipi obbligatori mancanti (default: `true`) |
| `contatto` | object | Si | Contatto principale (vedi sotto) |
| `contatto.nominativo` | string | Si | Nome del contatto |
| `contatto.email` | string | No | Email |
| `contatto.telefono` | string | No | Telefono |
| `contatto.cellulare` | string | No | Cellulare |
| `contatto.pec` | string | No | PEC |
| `contatto.tipo_contatto_id` | int | Si | ID tipo contatto |
| `contatto.unita_organizzativa_id` | int | No | ID unita' organizzativa |
| `contatto.note` | string | No | Note |
| `dati_societari` | object | No | Dati societari (società, enti e ditta individuale; dove la natura non li ammette li rifiuta il DB) |
| `dati_societari.forma_giuridica_id` | int | No | ID forma giuridica |
| `dati_societari.id_prov_iscri_rea` | int | No | Provincia iscrizione REA |
| `dati_societari.iscrizione_rea` | string | No | Numero iscrizione REA |
| `dati_societari.capitale_sociale` | decimal | No | Capitale sociale |
| `dati_societari.socio_unico` | string | No | `SU` o `SM` (default da config) |
| `dati_societari.liquidazione` | string | No | `LS` o `LN` (default da config) |
| `dati_societari.destinatario_fe` | string | No | Destinatario fatturazione elettronica |
| `dati_societari.pec_fatturazione` | string | No | PEC per fatturazione |
| `dati_societari.codice_sdi` | string | No | Codice SDI |
| `dati_societari.data_costituzione` | string (ISO) | No | Data di costituzione, `YYYY-MM-DD` |
| `indirizzi` | array | No | Lista indirizzi (vedi sezione Indirizzi) |
| `indirizzo` | object | No | Indirizzo singolo (alternativa a `indirizzi`) |

> **Regola contatto inline (refactor 28-04-2026)**: il backend applica
> `classify_contatto_payload` su `contatto`. Stati possibili:
>
> - `EMPTY` (nessun campo del contatto valorizzato) → vietato per il
>   soggetto, solleva `E_CONTATTO_INCOMPLETO` (il contatto e' obbligatorio
>   sempre per il soggetto)
> - `PARTIAL` (almeno un campo valorizzato MA mancano `nominativo` e/o
>   `tipo_contatto_id`) → solleva `E_CONTATTO_INCOMPLETO` con
>   `context.missing` (lista campi mancanti) per highlight UI
> - `VALID` (`nominativo` + `tipo_contatto_id` presenti) → procede

> **Sesso e natura (brief-db-sesso-senza-default, 2026-10-09)**: il backend
> non controlla il sesso e non lo inventa. Una persona fisica nasce con il
> **tipo scelto** (privato `PR` o ditta individuale `DI`) e la sua partita IVA:
> fino a quella data nasceva sempre `PR` e la P.IVA si perdeva. La regola la
> tiene il guard `anagrafiche.trgfn_soggetti_guard_sesso_policy`, che legge
> `config.tipi_soggetto_dettaglio.sesso_policy`:
>
> | `sesso_policy` | Tipi | Sesso vuoto | `M`/`F`/`X` |
> | --- | --- | --- | --- |
> | `REQUIRED` | privato | `E_SESSO_OBBLIGATORIO` (400) | ✅ |
> | `OPTIONAL` | ditta individuale | ✅ | ✅ |
> | `NONE` | societa', enti | ✅ | `E_SESSO_NON_AMMESSO` (400) |
>
> I due rifiuti portano `error.fields = ["sesso"]`; valgono anche sulla `PATCH`.

### Risposta (200)

```json
{
  "data": {
    "id": "a1b2c3d4-..."
  }
}
```

### Esempio — Persona Fisica

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/" \
  -d '{
    "tipo_soggetto_dettaglio_id": 1,
    "cognome": "Rossi",
    "nome": "Mario",
    "codice_fiscale": "RSSMRA80A01H501Z",
    "data_nascita": "1980-01-01",
    "sesso": "M",
    "contatto": {
      "nominativo": "Rossi Mario",
      "tipo_contatto_id": 1,
      "email": "mario.rossi@example.com",
      "telefono": "0212345678"
    },
    "indirizzo": {
      "tipo_indirizzo_codice_interno": "RES",
      "toponomastica_id": 1,
      "descrizione_via": "Garibaldi",
      "civico": 10,
      "comune_id": 1234,
      "codice_postale_id": 5678
    }
  }'
```

### Esempio — Persona Giuridica

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/" \
  -d '{
    "tipo_soggetto_dettaglio_id": 10,
    "ragione_sociale": "Acme SRL",
    "codice_fiscale": "01234567890",
    "partita_iva": "01234567890",
    "contatto": {
      "nominativo": "Ufficio Amministrazione",
      "tipo_contatto_id": 1,
      "email": "admin@acme.it",
      "pec": "acme@pec.it"
    },
    "dati_societari": {
      "forma_giuridica_id": 2,
      "capitale_sociale": 10000.00,
      "codice_sdi": "ABCDEFG"
    },
    "indirizzi": [
      {
        "tipo_indirizzo_codice_interno": "SEDELEG",
        "toponomastica_id": 1,
        "descrizione_via": "Roma",
        "civico": 42,
        "comune_id": 1234,
        "codice_postale_id": 5678
      }
    ]
  }'
```

---

## 3. Dettaglio soggetto

Restituisce il soggetto completo con contatti, indirizzi, ruoli, dati societari,
conti bancari e titoli IVA (tutti, senza paginazione). I ruoli CL, FO e RE sono filtrati per
scope emittente dell'operatore. `contatti`, `indirizzi` e `conti_bancari` escono **vuoti**
(`[]`) se chi legge ha quell'oggetto `BLOCCATO`: un elenco vuoto non vuol dire che non ce ne sono.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/` |

### Parametri path

| Parametro | Tipo | Descrizione |
|---|---|---|
| `soggetto_id` | string (UUID) | Identificativo del soggetto |

### Risposta (200)

```json
{
  "data": {
    "id": "a1b2c3d4-...",
    "ragione_sociale_completa": "Rossi Mario",
    "codice_fiscale": "RSSMRA80A01H501Z",
    "partita_iva": null,
    "stato_id": 1,
    "stato_iso2": "IT",
    "stato_descrizione": "Italia",
    "da_verificare": false,
    "cognome": "Rossi",
    "nome": "Mario",
    "ragione_sociale": null,
    "split_payment": "N",
    "cliente_pa": "N",
    "sesso": "M",
    "data_nascita": "1980-01-01",
    "comune_nascita_id": 1234,
    "comune_nascita_descrizione": "Roma",
    "comune_nascita_provincia_sigla": "RM",
    "tipo_soggetto_dettaglio_id": 1,
    "tipo_descrizione": "Privato",
    "natura_soggetto": "PF",
    "nature_proponibili": [
      { "tipo_soggetto_dettaglio_id": 1, "ammessa": true, "motivo_codice": null, "motivi": [] }
    ],
    "contatti": [
      {
        "id": 1,
        "nominativo": "Rossi Mario",
        "email": "mario.rossi@example.com",
        "telefono": "0212345678",
        "cellulare": null,
        "pec": null,
        "note": null,
        "tipo_contatto_id": 1,
        "tipo_contatto_descrizione": "Principale",
        "unita_organizzativa_id": null
      }
    ],
    "indirizzi": [
      { "...": "stessa forma della lista indirizzi (§7.1)" }
    ],
    "ruoli": [
      {
        "id": 1,
        "tipo_ruolo_id": 3,
        "ruolo_codice_interno": "CL",
        "ruolo_descrizione": "Cliente"
      }
    ],
    "dati_societari": null,
    "conti_bancari": [],
    "titoli_iva": [],
    "non_editable_fields": ["codice_fiscale"],
    "can_elimina_dati_societari": true,
    "can_elimina_dati_societari_reason": null,
    "can_elimina_dati_societari_reason_key": null,
    "can_elimina_dati_societari_dettaglio": null,
    "can_correggere_id_fiscale": true,
    "can_correggere_id_fiscale_reason": null,
    "can_correggere_id_fiscale_reason_key": null,
    "can_correggere_id_fiscale_dettaglio": null,
    "can_verifica_soggetto": true,
    "can_verifica_soggetto_reason": null,
    "can_verifica_soggetto_reason_key": null,
    "can_verifica_soggetto_dettaglio": null,
    "immagine_sha256": null,
    "can_modifica_immagine": true,
    "can_modifica_immagine_reason": null,
    "can_modifica_immagine_reason_key": null,
    "can_modifica_immagine_dettaglio": null
  },
  "meta": { "request_id": "..." }
}
```

Il dettaglio non porta `codice`. Lo stato dell'identificativo fiscale c'è dal
2026-12-08 (`stato_id`, `stato_iso2`, `stato_descrizione`: B8 di
brief-db-accessi-area-clienti), come il segno `da_verificare` (anche nella lista
di §1): il soggetto è nato da un'iscrizione dal portale e nessuno l'ha ancora
verificato (§15); le sue fatture non si emettono. `conti_bancari` ha la forma
dei legami soggetto-conto (`id`, `conto_bancario_id`, `uso`, `predefinito`,
`valido_dal`, `valido_al`, `intestazione_dichiarata`, `verificato`, `bloccato` e i
dati del conto); `titoli_iva` la forma della lista titoli IVA
([api_titoli_iva_soggetto.md](api_titoli_iva_soggetto.md)). Soggetto inesistente, o di un
processo automatico (§1) → 404 `E_ANAG_NOT_FOUND`.

Per il soggetto **senza natura** `tipo_soggetto_dettaglio_id`, `tipo_descrizione` e `natura_soggetto`
sono `null`: la natura si completa con la PATCH (§4).

### Campi meta-info edit (refactor 28-04-2026)

| Campo | Tipo | Descrizione |
| --- | --- | --- |
| `nature_proponibili` | object[] | Ogni natura di dettaglio col suo esito, da `anagrafiche.fn_nature_proponibili_soggetto` (la stessa check del guard): `tipo_soggetto_dettaglio_id`, `ammessa`, `motivo_codice` (il primo), `motivi` (tutti, nella forma di §13). Il frontend mostra la tendina da questa lista, le non ammesse spente col motivo. |
| `non_editable_fields` | string[] | Lista dei campi anagrafici NON modificabili nello stato corrente (es. `["codice_fiscale", "partita_iva", "stato_id"]`), dal DB (`dbops.fn_non_editable_fields`). Il frontend spegne CF, P.IVA e stato da questa lista. Vuoto = niente bloccato. |
| `can_elimina_dati_societari` (+ `_reason`, `_reason_key`, `_dettaglio`) | bool + terna | «Elimina i dati societari»: il primo motivo di `anagrafiche.fn_check_elimina_dati_societari` (es. `E_DATI_SOCIETARI_NON_ELIMINABILI`). ⚠️ `true` anche quando non c'è niente da eliminare: il gesto si mostra solo con `dati_societari` valorizzato. |
| `can_correggere_id_fiscale` (+ `_reason`, `_reason_key`, `_dettaglio`) | bool + terna | La finestra di correzione dell'identificativo fiscale (dal 2026-12-08): il primo motivo di `anagrafiche.fn_check_correzione_id_fiscale` (`E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE` o `_GERARCHIA_CONTI` se il documento o il conto è nel perimetro di chi agisce; altrimenti il generico `E_MODIFICA_RISERVATA_AMMINISTRATORE`, chiave `common.azione_reason.riservata_amministratore`). È la **frase** che il form mostra sotto i tre campi spenti; **quali** campi sono spenti lo dice `non_editable_fields` (un campo vuoto si riempie anche a finestra chiusa, e senza il livello `TUTTO` i campi sono spenti senza un motivo qui). |
| `can_verifica_soggetto` (+ `_reason`, `_reason_key`, `_dettaglio`) | bool + terna | «Verifica» (§15, dal 2026-12-08): il primo motivo di `anagrafiche.fn_check_verifica_soggetto` (`E_SOGGETTO_VERIFICA_FUORI_AZIENDA`: l'azienda di chi agisce non ha un conto del soggetto). Il livello `TUTTO` sul cliente la check non lo giudica: lo applica il verbo, e il frontend nasconde il gesto senza. Ha senso solo con `da_verificare` vero. |

> **Nota**: questi campi sono backend-driven per evitare drift della
> regola di immutabilita'/mutabilita' tra layer. Estendibili senza
> rilascio frontend (es. nuovo campo immutabile post stato avanzato).

### Esempio

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../"
```

---

## 4. Aggiornamento soggetto

Aggiorna uno o piu' campi del soggetto. Invia solo i campi da modificare.

**Permesso**: `TUTTO` su `soggetto`. Se il corpo porta `indirizzi` o `indirizzi_ruoli` (il cambio di
natura) serve anche `TUTTO` su `indirizzo`, o è `403 E_PERMESSO_NEGATO`.

| | |
|---|---|
| **Metodo** | `PATCH` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/` |

### Parametri path

| Parametro | Tipo | Descrizione |
|---|---|---|
| `soggetto_id` | string (UUID) | Identificativo del soggetto |

### Body (JSON)

| Campo | Tipo | Descrizione |
|---|---|---|
| `cognome` | string / `null` | Cognome (PF) |
| `nome` | string / `null` | Nome (PF) |
| `ragione_sociale` | string / `null` | Ragione sociale (PG) |
| `codice_fiscale` | string | Codice fiscale |
| `partita_iva` | string | Partita IVA |
| `stato_id` | int | Lo stato dell'identificativo fiscale (dal 2026-12-08). Si corregge con CF e P.IVA, nella stessa finestra; `null` → 400 `E_ANAG_VALIDAZIONE` (la colonna è NOT NULL) |
| `sesso` | string | `M`, `F`, `X`; vuoto = `NULL`. Lo giudica il guard secondo `sesso_policy` (vedi la creazione) |
| `data_nascita`, `comune_nascita_id` | string (ISO) / int | Dati di nascita (PF) |
| `cliente_pa`, `split_payment` | string | `S` / `N` (minuscole e spazi normalizzati). Ammessi solo dove la natura lo dice (`cliente_pa_ammesso`, `split_payment_ammesso` del lookup dei tipi): altrimenti `E_CLIENTE_PA_NON_AMMESSO` / `E_SPLIT_PAYMENT_NON_AMMESSO` (400, `error.fields` = il flag) |
| `tipo_soggetto_dettaglio_id` | int | La natura di dettaglio (quelle `ammessa` di `nature_proponibili`). Cosa la natura nuova ammette — flag, forma giuridica, titoli IVA in vigore — lo giudicano i guard del DB |
| `dati_societari` | object | La sezione dati societari, **stato intero**: crea o aggiorna la riga col verbo `anagrafiche.fn_scrivi_dati_societari`. Chiavi: `forma_giuridica_id`, `id_prov_iscri_rea`, `iscrizione_rea`, `capitale_sociale`, `socio_unico`, `liquidazione`, `destinatario_fe`, `pec_fatturazione`, `codice_sdi`, `data_costituzione`. Una chiave assente vale `null` |
| `indirizzi` | array | Solo **col** `tipo_soggetto_dettaglio_id` (dal 2026-11-18, R-7 di brief-db-fornitore-privato-indirizzi): gli indirizzi del soggetto che la natura nuova chiede (`indirizzi_mancanti` di §13), nella forma della creazione (§7.2), **senza** la copia negli obbligatori |
| `indirizzi_ruoli` | array | Come `indirizzi`, per i ruoli: `[{"soggetto_ruolo_id": int, "indirizzi": [...]}]`. Il ruolo dev'essere del soggetto |

Inviare solo i campi che si intende modificare. Una chiave fuori dall'elenco
sopra → 400 `E_ANAG_VALIDAZIONE`; un corpo vuoto (o con `dati_societari: {}`) →
400 `E_ANAG_VALIDAZIONE` (dal 2026-10-20: prima 404, come un soggetto inesistente). ⚠️ Fa eccezione `dati_societari`:
se c'e', porta la sezione **intera** (il verbo non distingue «non toccare» da
«svuota»).

**Completare la natura di un soggetto che non l'ha** (dal 2026-12-21, D-R-36 di brief-db-reseller): il
nome della natura che non vale più va mandato a `null` nello stesso corpo — `ragione_sociale: null` verso
una persona fisica, `cognome: null` e `nome: null` verso una società o un ente. ⚠️ Il backend non lo fa
da sé: `ragione_sociale_completa` prende per prima la ragione sociale, e quella vecchia resterebbe il
nome mostrato. Gli indirizzi che la natura chiede vanno in `indirizzi` (li elenca §13).

```json
{
  "tipo_soggetto_dettaglio_id": 1,
  "cognome": "Rossi",
  "nome": "Mario",
  "ragione_sociale": null,
  "codice_fiscale": "RSSMRA80A01H501Z",
  "sesso": "M",
  "indirizzi": [{ "tipo_indirizzo_codice_interno": "RES", "indirizzo_dettaglio_id": 123 }]
}
```

**Ordine e atomicita'** (dal 2026-10-10, brief-db-dati-fiscali-e-societari-del-soggetto):
prima l'UPDATE del soggetto, poi il verbo dei dati societari, nella **stessa
transazione**. Natura e forma giuridica si cambiano cosi' nello stesso
salvataggio: il guard della forma la confronta con la natura nuova, e il guard
al COMMIT (`trgfn_soggetti_guard_forma_giuridica_natura`) vede le due
scritture insieme. Con i soli `dati_societari` il soggetto non si tocca, e un
soggetto inesistente risponde `E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO` (404).

**Gli indirizzi del cambio di natura** (dal 2026-11-18): `indirizzi` e `indirizzi_ruoli` si scrivono
**dopo** la riga e i dati societari, nella stessa transazione: il guard del tipo li giudica sulla natura
nuova, che può ammettere un tipo che quella di prima vietava. Gli obbligatori del soggetto e dei ruoli
li giudicano guard **differiti**, sullo stato finale al commit: un cambio di natura che lascia un
obbligatorio scoperto è rifiutato col codice del layer.

| Codice | Status | Causa |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | `indirizzi` / `indirizzi_ruoli` senza `tipo_soggetto_dettaglio_id`, o con la natura che il soggetto ha già (non è un cambio: gli indirizzi si scrivono da §7.2); voce di `indirizzi_ruoli` con chiavi fuori da `soggetto_ruolo_id`, `indirizzi`; ruolo di un altro soggetto (`error.fields` = la chiave) |
| `E_ANAG_NOT_FOUND` | 404 | `soggetto_ruolo_id` inesistente |
| `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO` | 400 | Al commit, al soggetto manca un indirizzo che la natura nuova chiede, né c'è il ripiego |
| `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` | 400 | Al commit, a un ruolo manca un indirizzo obbligatorio, né c'è il ripiego |

**Rifiuti dei guard, col campo da accendere** (`error.fields`):

| Codice | Status | Campo |
| --- | --- | --- |
| `E_FORMA_GIURIDICA_NON_AMMESSA_PER_TIPO_SOGGETTO` | 400 | `forma_giuridica_id` |
| `E_TIPO_SOGGETTO_FORMA_GIURIDICA_NON_AMMESSA` | 400 | `forma_giuridica_id` (natura cambiata, forma no) |
| `E_REA_OBBLIGATORIO` / `E_REA_NON_AMMESSO` | 400 | `iscrizione_rea` |
| `E_CAPITALE_SOCIALE_OBBLIGATORIO` / `E_CAPITALE_SOCIALE_NON_AMMESSO` | 400 | `capitale_sociale` |
| `E_DATI_SOCIETARI_CODICE_SDI_*`, `E_DATI_SOCIETARI_PEC_FATTURAZIONE_MANCANTE` | 400 | `codice_sdi` / `pec_fatturazione` |
| `E_CLIENTE_PA_NON_AMMESSO` / `E_SPLIT_PAYMENT_NON_AMMESSO` | 400 | `cliente_pa` / `split_payment` |
| `E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI` | 409 | — (chiudere prima il titolo in vigore) |
| `E_SOGGETTO_ID_FISCALE_IMMUTABILE` | 409 | `codice_fiscale` / `partita_iva` / `stato_id`: valore già scritto, e chi agisce non può correggerlo (né `SUPER_ADMIN` né livello `TUTTO` dentro la finestra), oppure lo svuota |
| `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE` / `_GERARCHIA_CONTI` | 409 | La colonna: la finestra di correzione è chiusa, col suo motivo |
| `E_MODIFICA_RISERVATA_AMMINISTRATORE` | 403 | La colonna: la finestra è chiusa per un dato che chi agisce non vede, e il messaggio non dice quale. Prende il posto di `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA`, che un operatore non legge più (dal 2026-12-26) |

### Risposta (200)

```json
{
  "data": {
    "updated": true
  }
}
```

### Esempio

```bash
curl -s -X PATCH -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../" \
  -d '{"cognome": "Bianchi"}'
```

---

## 5. Contatti del soggetto

### 5.1 Lista contatti

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/contatti/` |

I soli contatti **del soggetto** (senza ruolo), con `is_default`. Dal 2026-11-25 i contatti dei ruoli non ci
sono più: li elenca `GET /ruoli/{soggetto_ruolo_id}/contatti/`, insieme a quelli del soggetto con la loro
`fonte` ([api_contatti_ruolo](api_contatti_ruolo.md)). Anche modifica, eliminazione e «rendi predefinito» di
queste rotte toccano solo i contatti del soggetto: un contatto di un ruolo è `404 E_ANAG_NOT_FOUND`.

### Risposta (200)

```json
{
  "data": {
    "results": [
      {
        "id": 1,
        "nominativo": "Rossi Mario",
        "email": "mario.rossi@example.com",
        "telefono": "0212345678",
        "cellulare": null,
        "pec": null,
        "tipo_contatto_id": null,
        "note": null,
        "is_default": true
      }
    ]
  }
}
```

### Esempio

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../contatti/"
```

### 5.2 Creazione contatto

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/contatti/` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `nominativo` | string | Si | Nome del contatto |
| `email` | string | No | Email |
| `telefono` | string | No | Telefono |
| `cellulare` | string | No | Cellulare |
| `pec` | string | No | PEC |
| `tipo_contatto_id` | int | Si | ID tipo contatto (uno per tipo sul soggetto) |
| `unita_organizzativa_id` | int | No | ID unita' organizzativa |
| `note` | string | No | Note |

> **Rifiuti (dal 2026-10-09, BB `crea_contatto_validato`)**: il contatto deve
> essere valido (`nominativo` + `tipo_contatto_id`), altrimenti
> `400 E_CONTATTO_INCOMPLETO` con i campi mancanti in `error.fields`. Un
> contatto per tipo: un secondo contatto con lo stesso tipo risponde
> `409 E_ANAG_DUPLICATO` col campo `tipo_contatto_id`. Fino a quella data
> entrambi uscivano come `400 E_DATABASE` generico.

### Risposta (200)

```json
{
  "data": {
    "id": 2
  }
}
```

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../contatti/" \
  -d '{
    "nominativo": "Ufficio Acquisti",
    "tipo_contatto_id": 2,
    "email": "acquisti@acme.it",
    "telefono": "0298765432"
  }'
```

---

## 6. Modifica ed eliminazione contatto

### 6.1 Aggiornamento contatto

| | |
|---|---|
| **Metodo** | `PATCH` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/contatti/{contatto_id}/` |

### Parametri path

| Parametro | Tipo | Descrizione |
|---|---|---|
| `soggetto_id` | string (UUID) | Identificativo del soggetto |
| `contatto_id` | int | Identificativo del contatto |

### Body (JSON)

Inviare solo i campi da modificare (stessi campi della creazione). Una chiave
fuori da quell'elenco → 400 `E_ANAG_VALIDAZIONE`.

### Risposta (200)

```json
{
  "data": {
    "updated": true
  }
}
```

### Esempio

```bash
curl -s -X PATCH -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../contatti/1/" \
  -d '{"email": "nuova@email.it"}'
```

### 6.2 Eliminazione contatto

| | |
|---|---|
| **Metodo** | `DELETE` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/contatti/{contatto_id}/` |

### Risposta (200)

```json
{
  "data": {
    "deleted": true
  }
}
```

### Esempio

```bash
curl -s -X DELETE -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../contatti/1/"
```

Il predefinito non si cancella finché nel suo contesto (soggetto, ruolo, istanza) ci sono altri
contatti: `409 E_CONTATTO_PREDEFINITO_DA_SOSTITUIRE`, campo `is_default`. Prima si rende
predefinito un altro contatto (§6.3). L'ultimo contatto del contesto di un ruolo si cancella; quello del
**soggetto** no: `soggetti.default_contatto_id` lo punta, e la chiave esterna lo rifiuta. Oggi esce come
`400 E_DATABASE` generico (misurato il 2026-11-26): il codice parlante è del DB, col contatto obbligatorio di T6
(brief-db-revisione-anagrafiche §22.7).

**L'email dell'azienda a negozio aperto** (dal 2026-12-31). Se il contatto è di un'azienda con il negozio aperto
su una sua utility, la modifica che toglie l'`email` o la cancellazione che lascia l'azienda senza un'email fra i
contatti predefiniti è `409 E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`, campo `email`, bersaglio `SOGGETTO` (il
soggetto dell'azienda). Il guard del DB giudica alla fine della transazione della richiesta. Il verso opposto,
aprire il negozio senza quell'email, è in [api_emittenti_fiscali](api_emittenti_fiscali.md).

### 6.3 Rendi predefinito

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/contatti/{contatto_id}/predefinito/` |

Il contatto diventa il predefinito del suo contesto (soggetto, ruolo, istanza); quello di prima
perde il segno da sé, e il predefinito del contesto del soggetto è anche
`soggetti.default_contatto_id` (lo scrive il database). È l'unico modo di cambiare il predefinito:
`is_default` non è fra le chiavi della modifica, e il segno non si toglie mai
(`E_CONTATTO_PREDEFINITO_OBBLIGATORIO`). Sul contatto che è già il predefinito è una riscrittura
uguale. Corpo vuoto (`{}`); serve l'`Idempotency-Key` come ogni POST. La regola è nella guida
[gestione dei contatti](../../../guide/gestione-dei-contatti.md), §«Il contatto predefinito».

Risposta (200): `{"data": {"is_default": true}}`. Contatto inesistente o di un altro soggetto →
`404 E_ANAG_NOT_FOUND`.

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" -H "Idempotency-Key: $(uuidgen)" \
  -H "Content-Type: application/json" -d '{}' \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../contatti/2/predefinito/"
```

---

## 7. Indirizzi del soggetto

### 7.1 Lista indirizzi

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/indirizzi/` |

### Risposta (200)

```json
{
  "data": {
    "results": [
      {
        "id": 1,
        "tipo_indirizzo_id": 2,
        "tipo_indirizzo_descrizione": "Sede legale",
        "tipo_indirizzo_codice_interno": "SEDELEG",
        "indirizzo_dettaglio_id": 100,
        "indirizzo_libero": null,
        "stato_id": null,
        "comune_id": null,
        "indirizzo_display": "VIA GARIBALDI 10",
        "stradario_id": 7,
        "civico": 10,
        "estensione_civico": null,
        "palazzina": null,
        "scala": null,
        "piano": null,
        "interno": null,
        "stradario_display": "VIA GARIBALDI",
        "det_comune_id": 1234,
        "descrizione_comune": "Milano"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

`indirizzo_display` e' l'indirizzo libero se c'e', altrimenti l'indirizzo
normalizzato del dettaglio; `det_comune_id`/`descrizione_comune` sono il comune
dello stradario. Ordinati per tipo indirizzo.

### Esempio

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/"
```

### 7.2 Creazione indirizzo soggetto

Crea un nuovo indirizzo associato al soggetto. Il payload supporta due modalita':

- **Indirizzo strutturato**: specificare `indirizzo_dettaglio_id` (se gia' esistente)
  oppure i campi via (toponomastica, descrizione, civico, comune, CAP) per creare
  automaticamente stradario e dettaglio.
- **Indirizzo libero**: specificare `indirizzo_libero` (testo libero, per indirizzi esteri).

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/indirizzi/` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipo_indirizzo_codice_interno` | string | Si | Codice tipo indirizzo (es. `SEDELEG`, `RES`, `FATT`, `SPED`) |
| `indirizzo_dettaglio_id` | int | No | ID indirizzo dettaglio esistente |
| `stradario_id` | int | No | ID di una via già nello stradario (al posto di `toponomastica_id` + `descrizione_via`) |
| `toponomastica_id` | int | No | ID tipo strada (Via, Piazza, ecc.) |
| `descrizione_via` | string | No | Nome della via |
| `civico` | int | No | Numero civico |
| `estensione_civico` | string | No | Estensione civico (es. `/A`, `bis`) |
| `comune_id` | int | No | ID comune |
| `codice_postale_id` | int | No | ID codice postale |
| `palazzina` | string | No | Palazzina |
| `scala` | string | No | Scala |
| `piano` | string | No | Piano |
| `interno` | string | No | Interno |
| `indirizzo_libero` | string | No | Indirizzo in testo libero (indirizzi esteri) |
| `stato_id` | int | No | ID stato (per indirizzo libero) |
| `locality`, `sublocality`, `administrative_area`, `postal_code` | string | No | Località, frazione, regione o provincia e codice postale dell'indirizzo libero, per uno stato senza catalogo dei comuni (altrimenti `comune_id` e `codice_postale_id`) |

### Risposta (200)

```json
{
  "data": {
    "id": 2
  }
}
```

### Esempio — Indirizzo strutturato (nuova via)

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/" \
  -d '{
    "tipo_indirizzo_codice_interno": "SPED",
    "toponomastica_id": 1,
    "descrizione_via": "Mazzini",
    "civico": 5,
    "comune_id": 1234,
    "codice_postale_id": 5678
  }'
```

### Esempio — Indirizzo libero (estero)

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/" \
  -d '{
    "tipo_indirizzo_codice_interno": "FATT",
    "indirizzo_libero": "123 Main Street",
    "stato_id": 42,
    "locality": "New York",
    "administrative_area": "NY",
    "postal_code": "10001"
  }'
```

---

## 8. Sostituzione ed eliminazione indirizzo

### 8.1 Sostituzione indirizzo

Sostituisce un indirizzo soggetto esistente. Funzionalmente e' una modifica, ma
internamente elimina il vecchio collegamento e ne crea uno nuovo (perche' il dettaglio
indirizzo e' condiviso tra soggetti).

| | |
|---|---|
| **Metodo** | `PUT` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/indirizzi/{indirizzo_soggetto_id}/` |

### Parametri path

| Parametro | Tipo | Descrizione |
|---|---|---|
| `soggetto_id` | string (UUID) | Identificativo del soggetto |
| `indirizzo_soggetto_id` | int | Identificativo dell'associazione indirizzo-soggetto |

### Body (JSON)

Stessi campi della creazione indirizzo (sezione 7.2).

### Risposta (200)

```json
{
  "data": {
    "id": 3
  }
}
```

Cancellazione e scrittura stanno in **una** transazione: il guard degli obbligatori (differito)
giudica lo stato finale, quindi sostituire l'unico indirizzo obbligatorio con uno dello stesso tipo
passa. Con un tipo diverso, senza il ripiego → 400 `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO`.

### Esempio

```bash
curl -s -X PUT -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/1/" \
  -d '{
    "tipo_indirizzo_codice_interno": "SEDELEG",
    "toponomastica_id": 1,
    "descrizione_via": "Verdi",
    "civico": 20,
    "comune_id": 1234,
    "codice_postale_id": 5678
  }'
```

### 8.2 Eliminazione indirizzo

| | |
|---|---|
| **Metodo** | `DELETE` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/indirizzi/{indirizzo_soggetto_id}/` |

### Risposta (200)

```json
{
  "data": {
    "deleted": true
  }
}
```

L'unico indirizzo di un tipo che la natura del soggetto dichiara obbligatorio, senza il ripiego →
400 `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO` (dal 2026-11-17, giro 4 di
brief-db-fornitore-privato-indirizzi). Per cambiarlo si usa la sostituzione (§8.1).

### Esempio

```bash
curl -s -X DELETE -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/1/"
```

### 8.3 Copia di un indirizzo in altri tipi («Copia come…»)

Copia un indirizzo del soggetto in uno o più tipi: la stessa riga, col tipo sostituito. Tutto o
niente: se un tipo è rifiutato, non nasce nessuna riga.

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/indirizzi/{indirizzo_soggetto_id}/copia/` |
| **Verbo DB** | `anagrafiche.fn_copia_indirizzo_soggetto` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipi_indirizzo_codice_interno` | string[] | Sì | I tipi di destinazione, per codice interno. Lista non vuota; nessun'altra chiave ammessa |

### Risposta (200)

Gli id delle righe nuove, nell'ordine dei tipi.

```json
{ "data": { "ids": [412, 413] } }
```

### Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_ANAG_VALIDAZIONE` | 400 | Corpo sbagliato: lista assente, vuota o con voci non testuali, o chiavi in più (`error.fields` = `tipi_indirizzo_codice_interno`). Il backend controlla solo la **forma** |
| `E_ANAG_NOT_FOUND` | 404 | Soggetto inesistente |
| `E_INDIRIZZO_SOGGETTO_NON_TROVATO` | 404 | L'indirizzo non esiste o non è di quel soggetto |
| `E_INDIRIZZO_COPIA_NESSUN_TIPO` | 409 | Nessun tipo proponibile per la copia: è il motivo con cui `anagrafiche.vw_indirizzi_soggetti_azioni` spegne l'azione di riga (`anagrafiche.fn_check_copia_indirizzo_soggetto`) |
| `E_TIPO_INDIRIZZO_NON_TROVATO` | 400 | Un codice che il catalogo `config.tipi_indirizzi` non ha |
| `E_INDIRIZZO_SOGGETTO_TIPO_GIA_PRESENTE` | 400 | Il soggetto ha già un indirizzo di quel tipo, anche se il tipo è ripetuto nell'elenco |
| `E_TIPO_INDIRIZZO_TIPO_SOGGETTO_NON_PERMESSO` | 400 | La natura del soggetto non ammette quel tipo |

### Regole

- Ogni riga la scrive la singolare `anagrafiche.fn_crea_indirizzo_soggetto`: valgono i suoi guard,
  come per la creazione (§7.2).
- Il tipo inesistente, ripetuto, già presente o non ammesso lo dice il **verbo**, col suo codice:
  il backend non ricopia quelle regole.
- La copia di un indirizzo del soggetto su un suo ruolo non è di questo endpoint: è
  `ruoli/{id}/indirizzi-soggetto/{id}/copia/` ([api_indirizzi_ruolo.md](api_indirizzi_ruolo.md) §5-bis).

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../indirizzi/1/copia/" \
  -d '{"tipi_indirizzo_codice_interno": ["SPEDIZIONE", "FATTURAZIONE"]}'
```

---

## 9. Ruoli del soggetto

### 9.1 Lista ruoli

Restituisce i ruoli assegnati al soggetto (es. Cliente, Fornitore, Vettore) che chi chiama vede: il cliente, il
fornitore e il reseller di un'azienda fuori dal suo perimetro non ci sono.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/ruoli/` |

### Risposta (200)

```json
{
  "data": {
    "results": [
      {
        "id": 1,
        "tipo_ruolo_id": 3,
        "ruolo_codice_interno": "CL",
        "ruolo_descrizione": "Cliente"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

`id` e' il `soggetto_ruolo_id`; `ruolo_codice_interno` e' il codice interno del tipo ruolo
(o il codice, se manca). Ordinati per descrizione; il ruolo CL e' filtrato per
scope emittente.

### Esempio

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../ruoli/"
```

### 9.2 Assegnazione ruolo

Assegna un ruolo al soggetto. L'operazione e' idempotente: se il ruolo e' gia'
assegnato, non viene duplicato.

**Permesso**: `TUTTO` su `soggetto` e su `indirizzo` (il ruolo nasce con la copia degli indirizzi
obbligatori), o è `403 E_PERMESSO_NEGATO`.

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/ruoli/` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `codice_ruolo` | string | Si | Codice (`GESTORE`) o codice interno (`GE`) del tipo ruolo |
| `indirizzi` | array | Secondo il ruolo | Indirizzi **del ruolo**, stessa forma della creazione soggetto. Necessari per i ruoli con indirizzi obbligatori (`config.tipi_ruolo_tipi_indirizzo`, es. GE) |

> **Ruoli con un flusso dedicato (dal 2026-10-09)**: `CL`, `FO`, `EF` e
> `RIS_UMANA` non si assegnano da qui: `400 E_ANAG_VALIDAZIONE` sul campo
> `codice_ruolo`, con il rimando al flusso (Clienti, Fornitori, Emittenti
> fiscali, Risorse umane). Il ruolo è solo il primo anello della loro catena:
> un CL nasce con la prima istanza e il suo billing account, e creato «nudo»
> da qui non aveva clienti né era visibile a un operatore con emittente.

> **Indirizzi del ruolo (dal 2026-10-09)**: gli obbligatori del ruolo (per GE
> la sede legale `SEDELEG` e la fatturazione `FATT`) sono indirizzi del **ruolo**, non
> del soggetto: li pretende il guard differito
> `anagrafiche.trgfn_soggetti_ruoli_guard_indirizzi_required` al commit. Ruolo e
> indirizzi nascono nella stessa transazione, con `create_indirizzi_ruolo`
> (come nei flussi clienti e fornitori): il primo indirizzo viene clonato per
> ogni obbligatorio mancante. Senza `indirizzi`, un ruolo che ne ha di
> obbligatori risponde `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` (prima di questa
> data l'endpoint non li accettava, quindi per quei ruoli rispondeva sempre
> così). Ogni indirizzo deve essere ammesso anche per il tipo soggetto
> (`config.tipi_soggetto_dettaglio_tipi_indirizzo`).

### Risposta (200)

```json
{
  "data": {
    "id": 2
  }
}
```

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../ruoli/" \
  -d '{"codice_ruolo": "GESTORE", "indirizzi": [{"tipo_indirizzo_codice_interno": "SEDELEG", "indirizzo_dettaglio_id": 123}]}'
```

### 9.3 Lookup ricco soggetti-ruoli (selezione contesto pratica)

Ricerca cross-dominio per autocomplete: restituisce **una riga per
`soggetto_ruolo`** ("Rossi Srl — Cliente", "Rossi Srl — Fornitore" come
opzioni distinte) piu' **una riga "senza ruolo"** (`soggetto_ruolo_id` e
`ruolo_codice_interno` NULL) per i soggetti privi di qualunque ruolo — per esempio
appena censiti. Non hanno istanze: l'istanza nasce col suo billing account, e il
ruolo CLIENTE con la prima istanza (vedi
[guide/generazione-cliente.md](../../../guide/generazione-cliente.md)).
Consumato dal drawer pratiche per valorizzare `(soggetto_id,
soggetto_ruolo_id)` in una selezione sola, e dai campi del DDT che salvano un
`soggetto_ruolo_id` (destinatario, mittente) con `con_ruolo=true`: li'
una riga "senza ruolo" non ha niente da salvare. Il vettore del DDT
(`tipo_ruolo=VT`) e il PSP del canale d'incasso (`tipo_ruolo=PSP`) chiedono
`solo_utilizzabili=true`: il DB li rifiuta spenti, e il picker non li propone.

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti-ruoli/lookup/` |

### Query params

| Param | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `q` | string | Si | Termine di ricerca (min 2 char). Matcha ragione sociale, CF, P.IVA |
| `tipo_ruolo` | string | No | Filtra per codice tipo ruolo (`CL`, `FO`, ...). Esclude le righe "senza ruolo" |
| `con_ruolo` | bool | No | `true`: solo righe con un ruolo, di qualunque tipo (esclude le righe "senza ruolo"). Assente o `false`: nessun filtro. Valore non riconosciuto: 400 `E_VALIDATION_INPUT` |
| `solo_utilizzabili` | bool | No | `true`: solo i ruoli che si scelgono per il nuovo, cioe' `utilizzabile` di `anagrafiche.vw_soggetti_ruoli_stato` (la specializzazione accesa e non ritirata; un tipo senza specializzazione e' acceso per costruzione). Esclude anche le righe "senza ruolo". Il backend non conosce la mappa «tipo di ruolo → tabella»: la legge dalla vista (D-BE-1, 2026-11-29). Assente o `false`: nessun filtro. Valore non riconosciuto: 400 `E_VALIDATION_INPUT` |
| `limit` | int | No | Max risultati (default 20, max 50) |

### Risposta (200)

```json
{
  "data": {
    "results": [
      {
        "soggetto_id": "a1b2c3d4-...",
        "soggetto_ruolo_id": 165,
        "ruolo_codice_interno": "CL",
        "ruolo_descrizione": "Cliente",
        "ragione_sociale_completa": "Azienda ConTutto",
        "id_fiscale": "01234567890",
        "soggetto_codice": "SOG-00042",
        "n_billing_account": 1,
        "billing_account_unico_id": 412,
        "billing_account_unico_codice": "BA-0000412"
      },
      {
        "soggetto_id": "b2c3d4e5-...",
        "soggetto_ruolo_id": null,
        "ruolo_codice_interno": null,
        "ruolo_descrizione": null,
        "ragione_sociale_completa": "Soggetto Senza Ruolo",
        "id_fiscale": "SGGSNZ80A01H501U",
        "soggetto_codice": "SOG-00043",
        "n_billing_account": 0,
        "billing_account_unico_id": null,
        "billing_account_unico_codice": null
      }
    ],
    "total_count": 2,
    "limit": 20
  }
}
```

Note:

- `n_billing_account`: le **forniture** del ruolo, cioe' i suoi billing
  account (uno per coppia istanza+utility), con o senza la riga cliente. Per i
  ruoli non-CL e per le righe "senza ruolo" e' 0: un BA e' sempre di un ruolo
  CLIENTE, e la pratica lo accetta solo dal suo ruolo
  (`E_PRATICHE_BA_NON_COERENTE`). Il FE lo usa per decidere se proporre il
  campo "Fornitura" (lookup
  `/anagrafiche/istanze-utility/lookup/?soggetto_id=...&soggetto_ruolo_id=...`,
  una riga per BA, filtrato con lo stesso perimetro).
- `billing_account_unico_id` / `billing_account_unico_codice`: valorizzati SOLO
  se il conteggio e' 1 — il FE auto-deriva il BA della pratica e nasconde il
  picker; con piu' BA restano NULL e la scelta e' dell'operatore.
- ⚠️ Fino al 2026-10-08 i campi erano `n_istanze` / `istanza_unica_*` e
  contavano le istanze legate al ruolo via `clienti`: un ruolo col BA e senza
  la riga cliente risultava senza forniture, e un'istanza con due utility
  contava uno (brief-db-istanza-nasce-col-ba, D-9).
- Scope emittente sul ruolo CL: stesso comportamento della lista ruoli (un
  operatore scoped vede il CL solo se il soggetto ha un cliente su un BA dei
  suoi emittenti). Le righe "senza ruolo" non sono scoped.
- Endpoint di ricerca (`is_search_endpoint`): throttling dedicato, JWT.

### 9.4 Restore by-id del lookup

Ricostruisce la riga lookup gia' selezionata quando un form riapre in edit
(pattern restore AutoComplete, gemello di `billing-account/<id>/lookup/`).
Chiavi **alternative** in query string — esattamente una delle due:

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/soggetti-ruoli/lookup-by-id/` |

| Param | Tipo | Descrizione |
|---|---|---|
| `soggetto_ruolo_id` | int | Restore di una riga ruolo |
| `soggetto_id` | string (UUID) | Restore di una riga "senza ruolo" |

Risposta: stessa shape della riga di `results` in 9.3 (incl. `n_billing_account`).
Errori: `E_ANAG_VALIDAZIONE` (zero o due chiavi, UUID malformato, id non
positivo), `E_ANAG_NOT_FOUND` (record inesistente **o fuori scope**).

**Perimetro**: la stessa **regola** di scope emittente della ricerca 9.3,
non lo stesso insieme di righe.

* **Riga ruolo** (`soggetto_ruolo_id`): identica alla ricerca — vale la regola
  del ruolo CL.
* **Riga «senza ruolo»** (`soggetto_id`): il soggetto è restituito se
  **nessuno** dei suoi ruoli è fuori scope (lo scope tocca solo il ruolo CL).
  ⚠️ È **più largo** della ricerca, di proposito: la ricerca propone la riga
  «senza ruolo» solo ai soggetti privi di qualunque ruolo, il restore
  ricostruisce una selezione già fatta, e il soggetto può aver preso ruoli
  dopo. Un soggetto scelto quando non aveva ruoli resta ricostruibile dopo che
  è diventato cliente, ma solo da chi quel cliente lo vede; con soli ruoli
  diversi da CL, da chiunque.

Un id fuori scope risponde come un id inesistente: non rivela di esistere. ⛔ Fino al 2026-10-08 il restore non
applicava nessuno scope (la view ha `skip_area_check`).

### 9.5 Restore by-id del lookup forniture (istanze utility)

Ricostruisce la riga del lookup forniture (`/anagrafiche/istanze-utility/lookup/`,
citato in 9.3) quando un form che conosce solo l'id dell'istanza riapre in edit
(es. preventivo aperto da una pratica senza BA).

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/istanze-utility/{istanza_utility_id}/lookup/` |
| **View** | `IstanzaUtilityLookupByIdView` — `skip_area_check`, JWT |

Nessun parametro query, nessun corpo.

### Risposta (200)

```json
{
  "data": {
    "id": 100,
    "codice": "IU-0000100",
    "fittizia": false,
    "soggetto_id": "a1b2c3d4-...",
    "ragione_sociale_completa": "Azienda ConTutto",
    "id_fiscale": "01234567890",
    "indirizzo_dettaglio_id": 42,
    "indirizzo_display": "VIA ROMA 10",
    "pdp_id": 7,
    "pdp_codice": "IT001E00000000",
    "billing_account_id": 412,
    "billing_account_codice": "BA-0000412",
    "utility_id": 1,
    "utility_codice": "EE",
    "utility_descrizione": "Energia elettrica",
    "da_verificare": false
  },
  "meta": { "request_id": "..." }
}
```

`da_verificare` (dal 2026-12-08, B7 di brief-db-accessi-area-clienti): il soggetto nato da un'iscrizione
che l'operatore non ha ancora verificato (§15). Lo porta anche la ricerca del lookup forniture; il FE ne fa
un badge nella voce.

I campi del billing account (`billing_account_*`, `utility_*`) sono valorizzati
solo se l'istanza ha **un solo** BA; con piu' BA (piu' utility) restano `null`.

**Perimetro**: lo stesso scope emittente della ricerca; un id fuori scope
risponde come un id inesistente.

### Errori

| Codice | HTTP | Causa |
|---|---|---|
| `E_ANAG_VALIDAZIONE` | 400 | `istanza_utility_id` non positivo |
| `E_ANAG_NOT_FOUND` | 404 | Istanza inesistente o fuori scope emittente |

---

## 10. Validazione CF e P.IVA

Verifica che il codice fiscale corrisponda ai dati della persona e segnala
eventuali duplicati nel sistema. Per la P.IVA, verifica solo i duplicati.
Restituisce `errors` (da correggere) e `warnings` (informativi): è un referto,
risponde sempre 200.

La coerenza la giudica il database, con la stessa regola del guard che rifiuta al
salvataggio ([script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente)):
un `errors[]` per ogni parte che non torna. Si confronta solo il dato presente, e
il sesso `X` non si confronta. Dal 2026-12-07; prima la diceva una copia Python
che non confrontava cognome e nome.

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/valida-cf-piva/` |

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `codice_fiscale` | string | No | Codice fiscale da validare (16 caratteri per la coerenza) |
| `partita_iva` | string | No | Partita IVA da verificare per duplicati |
| `cognome` | string | No | Cognome — per la coerenza (lettere 1-3) |
| `nome` | string | No | Nome — per la coerenza (lettere 4-6) |
| `sesso` | string | No | `M`, `F` o `X` — per la coerenza (`X` non si confronta) |
| `data_nascita` | string (ISO) | No | Data di nascita — per la coerenza. Malformata: 400 `E_ANAG_VALIDAZIONE` sul campo |
| `comune_nascita_id` | int | No | ID comune di nascita — per la coerenza (comune, o stato per chi è nato all'estero) |

### Risposta (200)

```json
{
  "data": {
    "errors": [
      {
        "field": "codice_fiscale",
        "campo": "sesso",
        "codice": "E_CF_INCOERENTE_SESSO",
        "message": "Il codice fiscale non corrisponde al sesso indicato."
      }
    ],
    "warnings": [
      {
        "field": "partita_iva",
        "message": "P.IVA gia' presente: Acme SRL (S000010)"
      }
    ]
  }
}
```

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/valida-cf-piva/" \
  -d '{
    "codice_fiscale": "RSSMRA80A01H501Z",
    "cognome": "Rossi",
    "nome": "Mario",
    "sesso": "M",
    "data_nascita": "1980-01-01",
    "comune_nascita_id": 1234
  }'
```

---

## 11. Generazione codice fiscale

Il codice fiscale proposto dai dati della persona fisica («Genera CF»). Lo calcola il database,
`script.fn_codice_fiscale_calcolato` (8-bis di brief-db-accessi-area-clienti §5.15.17, dal 2026-12-09): le stesse
quattro parti e lo stesso carattere di controllo con cui `fn_check_codice_fiscale_coerente` confronta il codice
coi dati, quindi il codice proposto è sempre coerente coi dati da cui nasce. Chi è nato all'estero riceve il
codice dello stato (`Z…`). Il backend trasporta: forma dei campi qui, regole al DB. Rende il codice **base**:
la variante omocodica la assegna l'Agenzia delle entrate e si scrive a mano, il duplicato lo dice la
validazione (§10).

| | |
|---|---|
| **Metodo** | `POST` |
| **URL** | `/api/v1/anagrafiche/soggetti/genera-cf/` |

### Body (JSON)

| Campo | Tipo | Descrizione |
|---|---|---|
| `cognome` | string | Cognome, con almeno una lettera |
| `nome` | string | Nome, con almeno una lettera |
| `data_nascita` | string (ISO) | Data di nascita, `YYYY-MM-DD` (una data che non si legge: 400 `E_ANAG_VALIDAZIONE`) |
| `sesso` | string | `M` o `F` (spazi e minuscole ammessi). Con `X` il giorno non si sa scrivere: rifiutato |
| `comune_nascita_id` | int | Il comune di nascita; per chi è nato all'estero, il comune dello stato |

Un valore della forma sbagliata (non una stringa, una data che non si legge, un id non intero) è un 400
`E_ANAG_VALIDAZIONE` del backend, col campo. Un dato che manca o non va lo rifiuta la funzione, nell'ordine, col
**campo** del corpo:

| Codice | HTTP | Campo |
|---|---|---|
| `E_CF_CALCOLO_COGNOME_MANCANTE` | 400 | `cognome` |
| `E_CF_CALCOLO_NOME_MANCANTE` | 400 | `nome` |
| `E_CF_CALCOLO_SESSO_NON_VALIDO` | 400 | `sesso` |
| `E_CF_CALCOLO_DATA_NASCITA_MANCANTE` | 400 | `data_nascita` |
| `E_CF_CALCOLO_COMUNE_MANCANTE` | 400 | `comune_nascita_id` (assente, o non è un comune del catalogo) |
| `E_CF_CALCOLO_LUOGO_SENZA_CODICE` | 501 (classe `NON_DISPONIBILE`) | `comune_nascita_id`: il catalogo non sa il codice del comune, e il codice si scrive a mano |

⚠️ Il DB nomina il luogo `comune_id`, la colonna del soggetto; il BE lo porta sulla chiave del corpo e del form,
`comune_nascita_id` (`translate_db_errors`, `campi_payload` = `CAMPI_PAYLOAD_SOGGETTO`).

### Risposta (200)

```json
{
  "data": {
    "codice_fiscale": "RSSMRA80A01H501U"
  }
}
```

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "https://host/api/v1/anagrafiche/soggetti/genera-cf/" \
  -d '{
    "cognome": "Rossi",
    "nome": "Mario",
    "data_nascita": "1980-01-01",
    "sesso": "M",
    "comune_nascita_id": 1234
  }'
```

---

## 12. Config resolver per tipo ruolo

Restituisce la configurazione per il SoggettoResolver frontend: nature
ammesse, tipi soggetto dettaglio compatibili, default e parametri UX.
Usato per adattare ricerca soggetti e form di creazione al ruolo target
(cliente, fornitore, emittente fiscale, ecc.).

| | |
| --- | --- |
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/ruoli/{tipo_ruolo_codice}/config-resolver/` |

### Parametri path

| Parametro | Tipo | Descrizione |
| --- | --- | --- |
| `tipo_ruolo_codice` | string | Codice interno del tipo ruolo (`codice_interno`, es. `CL`, `FO`, `EF`). Confronto **esatto**: `cl` non trova `CL` (404), come nelle rotte `lookup/tipi-ruolo/{codice}/…`. Fino al 2026-11-04 era case insensitive. |

### Risposta (200)

```json
{
  "data": {
    "tipo_ruolo": "CL",
    "tipo_ruolo_descrizione": "Cliente",
    "nature_ammesse": ["PF", "PG", "ENTE"],
    "tipi_soggetto_dettaglio": [
      {
        "id": 1,
        "codice_interno": "PR",
        "descrizione": "Privato",
        "natura_soggetto": "PF",
        "cf_obbligatorio": true,
        "piva_obbligatoria": false,
        "formato_cf": "ALFANUM_16",
        "formato_piva": "NON_APPLICABILE",
        "dati_societari_policy": "NONE",
        "sesso_policy": "REQUIRED",
        "cliente_pa_ammesso": false,
        "split_payment_ammesso": false,
        "titoli_iva_ammessi": false
      }
    ],
    "default_tipo_soggetto_dettaglio_id": 1,
    "min_search_length": 3
  }
}
```

`tipi_soggetto_dettaglio` sono le **nature di dettaglio** che il ruolo ammette oggi, dal BB del DB
`anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (la stessa regola del guard che giudica il ruolo quando
nasce): la matrice `config.tipi_ruoli_nature_ammesse` per la macro-tipologia **e** il flag
`config.tipi_ruoli.privato_ammesso` per il privato (D-R-32 di brief-db-reseller, 2026-12-20). Il reseller
ammette la ditta individuale e non il privato. Un ruolo senza righe nella matrice e che ammette il privato le
ammette tutte; un ruolo con righe, anche spente o scadute, è vincolato.
**Un elenco vuoto vuol dire «nessuna natura ammessa»**, non «nessun filtro».

`nature_ammesse` è il riassunto: le nature (l'enum) che hanno almeno una natura di dettaglio ammessa,
nell'ordine dell'enum. ⚠️ Non è la regola: «`PF` ammessa» non dice che il privato lo sia. Chi giudica un
soggetto confronta il suo `tipo_soggetto_dettaglio_id` con `tipi_soggetto_dettaglio`, come fa la ricerca del
`SoggettoResolver`, che mostra spento col motivo il soggetto di una natura non ammessa. Il soggetto senza
natura ha un motivo suo, che nomina il ruolo: prima la natura, poi i ruoli (D-R-36, 2026-12-21).

⚠️ Fino al 2026-12-20 il BE leggeva la sola matrice (`fn_nature_ammesse_per_ruolo`) e filtrava le nature di
dettaglio per macro-tipologia: per il reseller proponeva il privato, che il DB rifiutava al salvataggio. Fino
al 2026-12-09 leggeva la matrice da sé, e con le righe tutte spente rendeva ogni natura (dall'enum).

### Campi aggiunti nel refactor 27-04-2026

| Campo | Tipo | Descrizione |
| --- | --- | --- |
| `default_tipo_soggetto_dettaglio_id` | int / null | ID del tipo dettaglio di default per questo ruolo, risolto via `config.parameters` (chiave `DEFAULT_TIPO_SOGGETTO_DETTAGLIO_<RUOLO>`). Si risolve con la cascata di chi agisce (utente, gruppi, emittente: `script.fn_get_parameter_full`). Il parametro è facoltativo: `null` se non è dichiarato, o se il codice non è fra i `tipi_soggetto_dettaglio` ammessi oggi — il frontend ripiega sul primo elemento. |
| `min_search_length` | int | Lunghezza minima della ricerca del resolver: la soglia a catalogo della lista `anagrafiche.soggetti` (`ui.lista_definizione.ricerca_min_caratteri`, BB `soglia_ricerca`), perché il resolver cerca con quella lista. Non è una costante. |

### Errori

| Codice | HTTP | Causa |
| --- | --- | --- |
| `E_ANAG_NOT_FOUND` | 404 | `tipo_ruolo_codice` non corrisponde a nessun `config.tipi_ruoli` (confronto esatto sul codice interno; non filtra su `attivo`) |

### Esempio config-resolver

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/ruoli/CL/config-resolver/"
```

---

## 13. Cambio di natura — i motivi

Una **lettura**: tutti i motivi per cui il soggetto non passerebbe alla natura proposta, in
ordine. È la stessa check che il guard solleva al PATCH (§4), dove però arriva solo il primo:
qui il frontend li mostra tutti prima del salvataggio.

| | |
|---|---|
| **Metodo** | `POST` (lettura) |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/cambio-natura/motivi/` |
| **Permesso** | lettura del soggetto (`post_accesso = "view"`); niente `Idempotency-Key` |
| **Funzione DB** | `anagrafiche.fn_check_cambio_natura_soggetto` |

⚠️ Viaggia in `POST`, come `valida-cf-piva/` (§10): il corpo porta la P.IVA proposta, che in una
query string finirebbe nei log delle richieste.

### Body (JSON)

| Campo | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipo_soggetto_dettaglio_id` | int | Sì | La natura di dettaglio proposta |
| `partita_iva` | string \| null | No | La P.IVA proposta |
| `cliente_pa` | string | No | `S` / `N` proposto |
| `split_payment` | string | No | `S` / `N` proposto |

P.IVA e flag si leggono **per presenza**, come nel PATCH: una chiave assente vale il valore
salvato del soggetto, perché è quello che il guard vedrebbe se il salvataggio non la tocca.

### Risposta (200)

`motivi: []` = il cambio passa (anche quando la natura non cambia). Ogni motivo ha la forma
comune delle check: `codice`, `reason`, `reason_key`, `dettaglio`, `valori`.

`indirizzi_mancanti` esce vuoto se chi legge ha `indirizzo` `BLOCCATO`: un cambio che ne chiede
non lo può fare, e glielo rifiuta il PATCH.

```json
{
  "data": {
    "motivi": [
      {
        "codice": "E_CAMBIO_NATURA_CON_DATI_SOCIETARI",
        "reason": "…",
        "reason_key": "…",
        "dettaglio": {},
        "valori": {}
      }
    ],
    "indirizzi_mancanti": [
      {
        "soggetto_ruolo_id": 7,
        "tipo_ruolo_id": 2,
        "ruolo_descrizione": "Fornitore",
        "tipo_indirizzo_id": 4,
        "tipo_indirizzo_codice_interno": "SPED",
        "tipo_indirizzo_descrizione": "Consegna",
        "ripiego_tipo_indirizzo_id": null,
        "ripiego_tipo_indirizzo_codice_interno": null,
        "ripiego_tipo_indirizzo_descrizione": null
      }
    ]
  }
}
```

`indirizzi_mancanti` (dal 2026-11-18, R-7 di brief-db-fornitore-privato-indirizzi): gli indirizzi
obbligatori che la natura proposta chiede e che il soggetto o i suoi ruoli non hanno, da
`anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`, la stessa lettura dei guard degli
obbligatori. Prima il soggetto (`soggetto_ruolo_id`, `tipo_ruolo_id` e `ruolo_descrizione` `null`),
poi ogni ruolo; il ripiego, se c'è, soddisfa il requisito al posto del tipo. Il frontend li chiede e
li manda nel PATCH (§4, `indirizzi` / `indirizzi_ruoli`). Non sono motivi: il cambio non è vietato,
manca un dato.

I motivi possibili, nell'ordine in cui la funzione li valuta:

| Codice | Quando |
|---|---|
| `E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA` | La natura proposta è di un'altra macro-tipologia (da solo) |
| `E_CAMBIO_NATURA_CON_DOCUMENTI` | L'identità fiscale cambia (la P.IVA nasce o sparisce) e il soggetto è in un documento, in qualunque ruolo. Nomina il primo documento che chi agisce vede |
| `E_CAMBIO_NATURA_PIVA_NON_APPLICABILE` | P.IVA proposta su una natura che non ne ha |
| `E_CLIENTE_PA_NON_AMMESSO` · `E_SPLIT_PAYMENT_NON_AMMESSO` | Flag proposto a `S` dove la natura non lo ammette |
| `E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI` | Titoli IVA vigenti, visibili a chi agisce, non ammessi dalla natura nuova |
| `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` | Come sopra, ma di altri emittenti (non visibili per RLS). Lo legge solo il `SUPER_ADMIN` che ha scelto un'azienda di lavoro: sceglie l'azienda a cui i titoli sono stati presentati, li chiude, torna a quella di prima e cambia la natura. Togliere la scelta non serve: senza un'azienda di lavoro la lista dei soggetti non si apre |
| `E_CAMBIO_NATURA_CON_DATI_SOCIETARI` | Il soggetto ha i dati societari e la natura nuova non li prevede: si eliminano prima (§14) |
| `E_CAMBIO_NATURA_INDIRIZZI_NON_AMMESSI` | Indirizzi di un tipo che la natura nuova non ammette |
| `E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI` | Indirizzi di un ruolo del soggetto, di un tipo che la natura nuova non ammette: si eliminano dal ruolo prima (`dettaglio.indirizzi` quanti, `dettaglio.ruolo` il ruolo). Se il ruolo è di un'azienda che chi agisce non vede, lo legge solo il `SUPER_ADMIN` |
| `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI` | Un ruolo del soggetto, acceso o spento, non ammette la natura nuova: la regola della nascita del ruolo (`anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, la matrice e il privato). Morde dentro la stessa macro-tipologia: la ditta individuale reseller che diventa privato. `dettaglio.ruoli` quanti, `dettaglio.ruolo` il primo; campo `tipo_soggetto_dettaglio_id`, quindi la natura resta spenta (D-R-34 di brief-db-reseller, 2026-12-20) |
| `E_MODIFICA_RISERVATA_AMMINISTRATORE` | Al posto dei motivi su documenti, ruoli, titoli IVA e indirizzi dei ruoli, quando il dato è di un'azienda che chi agisce non vede e chi agisce non è `SUPER_ADMIN`. È generico di proposito: niente tipo, ruolo né quantità, `valori` vuoto, `dettaglio` col solo `campo`. Sta in coda ed esce una volta sola; sul PATCH è un 403 (`script.fn_motivo_fuori_perimetro`, D-VS-14 di brief-be-fe-db-verifica-sicurezza-2026-12, 2026-12-26) |

Il cambio **non pulisce niente**: i motivi si tolgono a mano. Forma giuridica, sesso e indirizzi
obbligatori non sono motivi: li giudicano i guard sullo stato finale, al PATCH.

### Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_ANAG_VALIDAZIONE` | 400 | Chiavi non ammesse; `tipo_soggetto_dettaglio_id` assente, non positivo o **inesistente** (`error.fields` = il campo). ⛔ La funzione DB lascerebbe passare una natura inesistente con `[]`, che qui direbbe «il cambio passa»: il backend la rifiuta prima |
| `E_ANAG_NOT_FOUND` | 404 | Soggetto inesistente |

---

## 14. Eliminazione dei dati societari

Elimina **a mano** la riga dei dati societari del soggetto. È un'azione separata dal cambio di
natura, che non la chiama: chi cambia una ditta in privato elimina prima i dati societari (§13,
`E_CAMBIO_NATURA_CON_DATI_SOCIETARI`).

| | |
|---|---|
| **Metodo** | `DELETE` |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/dati-societari/` |
| **Verbo DB** | `anagrafiche.fn_elimina_dati_societari` (`SECURITY DEFINER`: è l'unica porta della cancellazione, come `fn_scrivi_dati_societari` lo è della scrittura) |

### Risposta (200)

`eliminati: false` = non c'era niente da eliminare (non è un errore).

```json
{ "data": { "eliminati": true } }
```

### Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_ANAG_NOT_FOUND` | 404 | Soggetto inesistente |
| `E_DATI_SOCIETARI_NON_ELIMINABILI` | 409 | La natura attuale li pretende (`dati_societari_policy` REQUIRED): il motivo di `anagrafiche.fn_check_elimina_dati_societari` |

### Regole

- Lo storico conserva la riga eliminata.
- Il permesso lo controlla il backend (`model_permission` del soggetto); il verbo non ha guard di
  livello.

### Esempio

```bash
curl -s -X DELETE -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../dati-societari/"
```

---

## 15. Verifica del soggetto

Spegne il segno `da_verificare` di un soggetto nato da un'iscrizione dal portale: l'operatore ne ha
controllato i dati, e le sue fatture si possono emettere. La scheda del soggetto mostra il gesto;
il drawer del cliente lo **propone** dopo aver creato un cliente su un soggetto da verificare.
(brief-db-accessi-area-clienti punto 7, dal 2026-12-08.)

| | |
|---|---|
| **Metodo** | `POST` (senza corpo) |
| **URL** | `/api/v1/anagrafiche/soggetti/{soggetto_id}/verifica/` |
| **Verbo DB** | `anagrafiche.fn_verifica_soggetto` (`SECURITY DEFINER`: l'unica porta che spegne il segno) |
| **Permesso** | `TUTTO` sull'oggetto `cliente` dell'area `anagrafiche` (`model_permission`), lo stesso livello che il verbo chiede (`fn_guard_livello`) |

### Risposta (200)

`verificato: false` = il segno era già spento (non è un errore).

```json
{ "data": { "verificato": true } }
```

### Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_ANAG_NOT_FOUND` | 404 | Soggetto inesistente |
| `E_SOGGETTO_VERIFICA_FUORI_AZIENDA` | 403 | L'azienda di chi agisce non ha un conto del soggetto: da qui non si verifica (il motivo di `fn_check_verifica_soggetto`, la terna `can_verifica_soggetto_*` del dettaglio) |

### Esempio

```bash
curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  "https://host/api/v1/anagrafiche/soggetti/a1b2c3d4-.../verifica/"
```

---

## 16. Immagine del soggetto

Il logo di un'azienda o la foto di una persona, dal 2026-12-29. Tre porte sulla stessa immagine:

| Rotta | Di chi | Permesso |
|---|---|---|
| `GET` / `PUT` / `DELETE` `/api/v1/anagrafiche/soggetti/{soggetto_id}/immagine/` | un soggetto qualunque | livello sul soggetto: `LETTURA` per leggere, `TUTTO` per scrivere |
| `GET` / `PUT` / `DELETE` `/api/v1/anagrafiche/immagine-propria/` | chi è collegato, dalla sessione | nessuna area; ogni veste legge la propria, la cambia il solo operatore |
| `GET` `/api/v1/anagrafiche/emittenti-fiscali/{emittente_fiscale_id}/logo/` | un'azienda nel perimetro dell'operatore | nessuna area; fuori perimetro 404 |

Chi può scrivere lo decide comunque il verbo del DB (`anagrafiche.fn_check_immagine_soggetto_modificabile`): il logo di
un'azienda emittente che non è la propria è riservato all'amministratore. Il dettaglio del soggetto (§3) lo dice prima,
con `can_modifica_immagine`, e porta l'impronta in `immagine_sha256` (`null` = nessuna immagine).

**GET**: PNG di lato massimo 256 px, con `ETag` e `Cache-Control: private, no-cache`; `304` con `If-None-Match` uguale. Il
permesso si controlla prima dell'`ETag`. Senza immagine: 404 `E_ANAG_NOT_FOUND`.

**PUT** (`multipart/form-data`, campo `file`): carica o sostituisce. Il formato si riconosce dai byte; l'immagine si
riscrive nello stesso formato, dritta, di lato massimo 1024 px e senza metadati. Risposta:
`{"data": {"immagine_sha256": "..."}}`.

**DELETE**: toglie; ripeterla non è un errore. Risposta: `{"data": {"immagine_sha256": null}}`.

| Codice | HTTP | Quando |
|---|---|---|
| `E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO` | 400 | non è PNG, JPEG o WebP (`config.soggetti_immagini_formati`); `fields: ["file"]` |
| `E_ANAG_VALIDAZIONE` | 400 | file assente, vuoto, rovinato, oltre `soggetto_immagine_upload_max_mb` o oltre 40 milioni di pixel; `fields: ["file"]` |
| `E_PERMESSO_NEGATO`, `E_MODIFICA_RISERVATA_AMMINISTRATORE` | 403 | il rifiuto del verbo |
| `E_SOGGETTO_NOT_FOUND` | 404 | il soggetto non esiste |
| `E_DOCUMENTI_STORAGE_FAILED` | 500 | il file salvato non si legge dallo storage |

---

## Regole trasversali

- **Autenticazione**: tutti gli endpoint richiedono `Authorization: Bearer <token>`.
- **Envelope**: tutte le risposte sono racchiuse in `{"data": ..., "meta": {...}}`.
- **Errori**: in caso di errore viene restituito `{"error": {"code": "...", "message": "..."}}` con HTTP status appropriato (400, 404, 409, 500).
- **Il luogo di nascita nell'errore** (dal 2026-12-09): i guard del soggetto (il codice fiscale coerente, `E_CF_INCOERENTE_LUOGO_NASCITA`) nominano la colonna `comune_id`; creazione (§2) e aggiornamento (§4) la riportano in `error.fields` come `comune_nascita_id`, la chiave del corpo e del form (BB `campi_db_sul_corpo`). Gli altri errori del DB arrivano come prima.
- **UUID**: l'identificativo `soggetto_id` e' di tipo UUID (stringa).
- **Ownership**: le operazioni su contatti e indirizzi verificano che la risorsa appartenga al soggetto indicato nel path.
- **Idempotenza**: l'assegnazione ruolo e' idempotente; la creazione soggetto con CF/PIVA duplicata restituisce errore.
- **Transazionalita'**: la creazione soggetto (con contatto e indirizzi) avviene in una singola transazione atomica. I trigger DEFERRED verificano i vincoli al COMMIT.

## Dipendenze DB

- `anagrafiche.soggetti` — tabella principale soggetti
- `anagrafiche.contatti_soggetto` — contatti associati
- `anagrafiche.indirizzi_soggetto` — associazione soggetto-indirizzo
- `anagrafiche.indirizzi_dettaglio` — dettaglio indirizzo condiviso
- `anagrafiche.soggetti_ruoli` — ruoli assegnati
- `anagrafiche.dati_societari` — dati societari PG
- `anagrafiche.stradario_generale` — stradario condiviso
- `config.parameters` — default (stato, socio unico, liquidazione)
- `config.matrice_indirizzi` — tipi indirizzo obbligatori per tipo soggetto
