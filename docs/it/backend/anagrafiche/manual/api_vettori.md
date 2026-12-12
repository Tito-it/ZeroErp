# API Vettori (Anagrafiche)

## Scopo

Endpoint REST per la gestione dei vettori: chi trasporta la merce della bolla. Il vettore è un ruolo
specializzato del soggetto (`soggetti → soggetti_ruoli → vettori`, una riga per ruolo). Nasce su un
soggetto **esistente**, col ruolo `VT` e la sua riga in un colpo solo; si spegne con `attivo`.

## Contesto

Tutti gli endpoint stanno sotto `/api/v1/anagrafiche/vettori/`, con JWT e l'envelope standard
`{"data": ...}`. Le view sono le basi del building block delle specializzazioni
(`apps/anagrafiche/api/views_specializzazioni.py`), con `area_funzionale = "anagrafiche"` e
`model_permission = ("anagrafiche", "vettore")` su tutti gli endpoint, export compreso. La creazione chiede
anche `TUTTO` su `contatto` e su `indirizzo` (`post_figli_scritti`), o è `403 E_PERMESSO_NEGATO`. La logica è di
`SpecializzazioniService(SPEC_VETTORE)`; le regole del dominio le applica il DB.

## Base URL

```
/api/v1/anagrafiche/vettori/
```

## Dipendenze DB

| Oggetto | Tipo | Ruolo |
| --- | --- | --- |
| `anagrafiche.vettori` | Tabella | La specializzazione: codice, descrizione, attivo |
| `anagrafiche.vw_vettori_dettaglio` | Vista | Sorgente di lista, dettaglio ed export (col soggetto) |
| `anagrafiche.fn_crea_vettore` | Funzione | La nascita: ruolo `VT` (get or create), riga accesa, contatto e indirizzi del ruolo |
| `config.sistema_codici` | Tabella | Il codice generato quando non è dato |

---

## 1. Lista

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/anagrafiche/vettori/` |
| **Throttling** | `is_search_endpoint = True` |

| Parametro | Tipo | Obbligatorio | Descrizione |
| --- | --- | --- | --- |
| `search` | string | No | Ricerca guidata dal catalogo `anagrafiche.vettori` su `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`, `descrizione` |
| `attivo` | bool | No | Filtra su `attivo`. Se omesso: nessun filtro |
| `limit`, `offset` | int | No | Paginazione (default 25, max 200) |
| `order_by`, `order_dir` | string | No | Ordinamento; senza, per `ragione_sociale_completa` (a parità, per `id`) |

**Colonne ordinabili:** `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`,
`descrizione`, `attivo`, `data_insert`, `data_update`.

Risposta: `{"data": {"count": N, "results": [...]}}`, una riga per vettore con le colonne della vista.

## 2. Export

`GET /api/v1/anagrafiche/vettori/export/?formato=csv|xlsx`, con gli stessi `search`, `attivo`,
`order_by`, `order_dir` della lista. Colonne del catalogo della lista; oltre 10.000 righe
`422 E_UI_EXPORT_LIMIT_EXCEEDED`.

## 3. Dettaglio

`GET /api/v1/anagrafiche/vettori/<id>/`: la riga della vista. Inesistente: `404 E_ANAG_NOT_FOUND`.

## 4. Nascita

`POST /api/v1/anagrafiche/vettori/`

| Chiave | Tipo | Obbligatoria | Descrizione |
| --- | --- | --- | --- |
| `soggetto_id` | uuid | Sì | Il soggetto esistente |
| `descrizione` | string | Sì | La rifiuta il NOT NULL della colonna se assente |
| `codice` | string | No | Vuoto: lo genera il DB |
| `contatto` | object | No | Il contatto del ruolo, se compilato (incompleto: `E_CONTATTO_INCOMPLETO`) |
| `indirizzi` | array | No | Gli indirizzi del ruolo; gli obbligatori del requisito si copiano dal primo |

Risposta: `{"data": {"id": <vettore_id>, "soggetto_ruolo_id": <id>}}`.

## 5. Modifica

`PATCH /api/v1/anagrafiche/vettori/<id>/` con `descrizione` e/o `attivo`. Altre chiavi o corpo vuoto:
`400 E_ANAG_VALIDAZIONE`.

## Errori

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | Chiave fuori contratto, `soggetto_id` assente, PATCH vuota, `descrizione` assente o vuota (NOT NULL) |
| `E_ANAG_DUPLICATO` | 409 | Il soggetto ha già il vettore (`uq_vettori_ruolo`) o il codice esiste (`uq_vettori_codice`, sul campo `codice`) |
| `E_ANAG_NOT_FOUND` | 404 | Vettore inesistente |
| `E_RUOLO_NATURA_NON_AMMESSA` | 400 | La natura del soggetto non ammette il ruolo `VT` |
| `E_CODICE_NON_MODIFICABILE`, `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` | — | Codice e ruolo li blocca il DB; la PATCH non li ammette come chiavi (400) |

