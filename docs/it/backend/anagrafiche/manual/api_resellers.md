# API Reseller (Anagrafiche)

## Scopo

Endpoint REST per la gestione dei reseller: chi rivende e promuove le forniture di un'azienda. Il reseller è un
ruolo specializzato del soggetto (`soggetti → soggetti_ruoli → resellers`), con **una riga per soggetto e
azienda**: lo stesso soggetto, reseller di due aziende, ha due righe con due codici. Nasce su un soggetto
**esistente**, per l'azienda su cui lavora chi lo crea; un reseller dato a un cliente non si spegne, si **ritira**
con una data (`obsoleto_dal`).

## Contesto

Tutti gli endpoint stanno sotto `/api/v1/anagrafiche/resellers/`, con JWT e l'envelope standard `{"data": ...}`.
Le view sono le basi del building block delle specializzazioni (`apps/anagrafiche/api/views_specializzazioni.py`),
con `area_funzionale = "anagrafiche"` e `model_permission = ("anagrafiche", "reseller")` su tutti gli endpoint,
export compreso. La creazione chiede anche `TUTTO` su `contatto` e su `indirizzo` (`post_figli_scritti`), o è
`403 E_PERMESSO_NEGATO`. La logica è di `SpecializzazioniService(SPEC_RESELLER)`, sorgente `con_ritiro`; le
regole del dominio le applica il DB.

`anagrafiche.resellers` è sotto RLS: la lista mostra i reseller delle aziende del perimetro di chi chiama. La lista
ha il perimetro (`perimetro_emittente`): chi vede più aziende e non ne ha scelta una riceve
`422 E_UI_LISTA_EMITTENTE_DA_SCEGLIERE` dal cancello della base view, prima che parta la richiesta. Il cancello vale
per ogni metodo delle view che dichiarano la lista, cioè lista, **nascita** ed export; il dettaglio e la PATCH no. Il dare e togliere il reseller a un cliente sta in [api_clienti](api_clienti.md).

## Base URL

```
/api/v1/anagrafiche/resellers/
```

## Dipendenze DB

| Oggetto | Tipo | Ruolo |
| --- | --- | --- |
| `anagrafiche.resellers` | Tabella | La specializzazione: codice, descrizione, attivo, ritiro, azienda |
| `anagrafiche.vw_resellers_dettaglio` | Vista | Sorgente di lista, dettaglio ed export (col soggetto e l'azienda) |
| `anagrafiche.fn_crea_reseller` | Funzione | La nascita: ruolo `RE` (get or create), riga accesa per l'azienda di chi agisce, contatto e indirizzi del ruolo |
| `script.fn_e_obsoleto` | Funzione | Il giudizio `ritirato` alla data operativa |
| `config.sistema_codici` | Tabella | Il codice generato quando non è dato (`RES-` e sette cifre) |

---

## 1. Lista

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/resellers/` |
| **Throttling** | `is_search_endpoint = True` |

| Parametro | Tipo | Obbligatorio | Descrizione |
| --- | --- | --- | --- |
| `search` | string | No | Ricerca guidata dal catalogo `anagrafiche.resellers` su `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`, `descrizione` |
| `attivo` | bool | No | Filtra su `attivo`. Se omesso: nessun filtro |
| `limit`, `offset` | int | No | Paginazione (default 25, max 200) |
| `order_by`, `order_dir` | string | No | Ordinamento; senza, `ragione_sociale_completa` (a parità, `id`). Il preset della lista lo manda il FE |

**Colonne ordinabili:** `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`, `descrizione`,
`emittente_ragione_sociale`, `attivo`, `obsoleto_dal` (il vuoto, «in uso», dopo ogni data), `data_insert`,
`data_update`.

Risposta: `{"data": {"count": N, "results": [...]}}`, una riga per reseller con le colonne della vista
(`emittente_ragione_sociale` è l'azienda della riga, `obsoleto_dal` il ritiro) e `ritirato` (bool, giudicato dal DB).

## 2. Export

`GET /api/v1/anagrafiche/resellers/export/?formato=csv|xlsx`, con gli stessi `search`, `attivo`, `order_by`,
`order_dir` della lista. Colonne del catalogo della lista; oltre 10.000 righe `422 E_UI_EXPORT_LIMIT_EXCEEDED`.

## 3. Dettaglio

`GET /api/v1/anagrafiche/resellers/<id>/`: la riga della vista, con `ritirato`. Inesistente o fuori perimetro:
`404 E_ANAG_NOT_FOUND`.

## 4. Nascita

`POST /api/v1/anagrafiche/resellers/`

| Chiave | Tipo | Obbligatoria | Descrizione |
| --- | --- | --- | --- |
| `soggetto_id` | uuid | Sì | Il soggetto esistente |
| `descrizione` | string | Sì | La rifiuta il NOT NULL della colonna se assente |
| `codice` | string | No | Vuoto: lo genera il DB |
| `contatto` | object | No | Il contatto del ruolo, se compilato (incompleto: `E_CONTATTO_INCOMPLETO`) |
| `indirizzi` | array | No | Gli indirizzi del ruolo; gli obbligatori del requisito si copiano dal primo |

L'azienda non si passa: è quella su cui lavora chi chiama. `attivo` e `obsoleto_dal` non sono chiavi della
nascita (400): si nasce accesi e in uso.

Risposta: `{"data": {"id": <reseller_id>, "soggetto_ruolo_id": <id>}}`.

## 5. Modifica

`PATCH /api/v1/anagrafiche/resellers/<id>/` con `descrizione`, `attivo` e/o `obsoleto_dal` (data ISO; `null`
rimette in uso, una data futura programma il ritiro). Altre chiavi o corpo vuoto: `400 E_ANAG_VALIDAZIONE`.
Inesistente o fuori perimetro: `404 E_ANAG_NOT_FOUND`.

Risposta: `{"data": {"updated": true}}`. Il dettaglio aggiornato, con il giudizio `ritirato`, si rilegge col `GET`.

## Errori

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | Chiave fuori contratto, `soggetto_id` assente, PATCH vuota, `descrizione` assente o vuota (NOT NULL), `obsoleto_dal` non è una data |
| `E_ANAG_DUPLICATO` | 409 | Il soggetto è già reseller dell'azienda (`uq_resellers_ruolo_emittente`) o il codice esiste (`uq_resellers_codice`, sul campo `codice`) |
| `E_ANAG_NOT_FOUND` | 404 | Reseller inesistente o fuori perimetro |
| `E_UI_LISTA_EMITTENTE_DA_SCEGLIERE` | 422 | Lista, export o nascita di chi vede più aziende senza averne scelta una |
| `E_EMITTENTE_NON_RISOLTO` | 400 | La madre non risolve l'azienda di lavoro di chi crea: la difesa del DB, dietro il cancello qui sopra |
| `E_ATTIVO_BLOCK_SI_RITIRA` | 409 | Spegnimento di un reseller nominato da un billing account o da una fattura: si ritira (campo `obsoleto_dal`) |
| `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` | 409 | Un reseller nuovo per un'azienda ritirata |
| `E_RUOLO_NATURA_NON_AMMESSA` | 400 | La natura del soggetto non ammette il ruolo `RE`: una macro-tipologia fuori dalla matrice, oppure un **privato** (il reseller non lo ammette, la ditta individuale sì: D-R-32). Lo giudica il DB; il form della nascita non lo propone (`config-resolver`, [api_soggetti](api_soggetti.md)) |
| `E_PERMESSO_NEGATO` | 403 | Manca il permesso su `reseller`, o in nascita la scrittura su `contatto` o `indirizzo` |
| `E_CODICE_NON_MODIFICABILE`, `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`, `E_COLONNA_NON_MODIFICABILE` | — | Codice, ruolo e azienda li blocca il DB; da questa API non arrivano, perché la PATCH non li ammette come chiavi (`400 E_ANAG_VALIDAZIONE`) |

Gli stati HTTP vengono dalla classe del codice (`error_policies_generated.py`).
