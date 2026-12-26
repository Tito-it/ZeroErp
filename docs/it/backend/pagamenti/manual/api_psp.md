# API PSP (Pagamenti)

## Scopo

Endpoint REST per la gestione dei PSP, i prestatori dei servizi di pagamento che i canali d'incasso
(`pagamenti.enti_incasso` di tipo `PSP`) nominano. Il PSP è un ruolo specializzato del soggetto
(`soggetti → soggetti_ruoli → anagrafiche.psp`, una riga per ruolo). Nasce su una società **esistente**,
col ruolo `PSP` e la sua riga in un colpo solo; si spegne con `attivo`, ma non finché ha canali in uso (accesi e non ritirati).
La tabella sta in `anagrafiche`, la gestione in Pagamenti, accanto ai canali (D-T13-2).

## Contesto

Tutti gli endpoint stanno sotto `/api/v1/pagamenti/psp/`, con JWT e l'envelope standard
`{"data": ...}`. Le view sono le basi del building block delle specializzazioni
(`apps/anagrafiche/api/views_specializzazioni.py`), con `area_funzionale = "pagamenti"` e
`model_permission = ("pagamenti", "psp")` su tutti gli endpoint, export compreso. La creazione chiede
anche `TUTTO` su `contatto` e su `indirizzo`, dell'area `anagrafiche` (`post_figli_scritti`), o è
`403 E_PERMESSO_NEGATO`. La logica è di
`SpecializzazioniService(SPEC_PSP)`; le regole del dominio le applica il DB.

## Base URL

```
/api/v1/pagamenti/psp/
```

## Dipendenze DB

| Oggetto | Tipo | Ruolo |
| --- | --- | --- |
| `anagrafiche.psp` | Tabella | La specializzazione: codice, descrizione, attivo |
| `anagrafiche.vw_psp_dettaglio` | Vista | Sorgente di lista, dettaglio ed export (col soggetto e `canali_attivi`) |
| `anagrafiche.fn_crea_psp` | Funzione | La nascita: ruolo `PSP` (get or create), riga accesa, contatto e indirizzi del ruolo |
| `anagrafiche.trgfn_psp_guard_enti_incasso_attivi` | Trigger | Il PSP con canali in uso (accesi e non ritirati) non si spegne |
| `config.sistema_codici` | Tabella | Il codice generato quando non è dato |

---

## 1. Lista

| | |
|---|---|
| **Metodo** | `GET` |
| **URL** | `/api/v1/pagamenti/psp/` |
| **Throttling** | `is_search_endpoint = True` |

| Parametro | Tipo | Obbligatorio | Descrizione |
| --- | --- | --- | --- |
| `search` | string | No | Ricerca guidata dal catalogo `pagamenti.psp` su `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`, `descrizione` |
| `attivo` | bool | No | Filtra su `attivo`. Se omesso: nessun filtro |
| `limit`, `offset` | int | No | Paginazione (default 25, max 200) |
| `order_by`, `order_dir` | string | No | Ordinamento; senza, per `ragione_sociale_completa` (a parità, per `id`) |

**Colonne ordinabili:** `codice`, `ragione_sociale_completa`, `id_fiscale_univoco_cf_piva`,
`descrizione`, `attivo`, `canali_attivi`, `data_insert`, `data_update`.

Risposta: `{"data": {"count": N, "results": [...]}}`, una riga per PSP con le colonne della vista.
⚠️ `canali_attivi` conta i canali accesi e non ritirati **che chi legge vede** (i canali hanno la RLS e la vista è
`security_invoker`); il guard di spegnimento li conta tutti. Si può leggere 0 e ricevere il rifiuto.

## 2. Export

`GET /api/v1/pagamenti/psp/export/?formato=csv|xlsx`, con gli stessi `search`, `attivo`,
`order_by`, `order_dir` della lista. Colonne del catalogo della lista; oltre 10.000 righe
`422 E_UI_EXPORT_LIMIT_EXCEEDED`.

## 3. Dettaglio

`GET /api/v1/pagamenti/psp/<id>/`: la riga della vista. Inesistente: `404 E_ANAG_NOT_FOUND`.

## 4. Nascita

`POST /api/v1/pagamenti/psp/`

| Chiave | Tipo | Obbligatoria | Descrizione |
| --- | --- | --- | --- |
| `soggetto_id` | uuid | Sì | Il soggetto esistente |
| `descrizione` | string | Sì | La rifiuta il NOT NULL della colonna se assente |
| `codice` | string | No | Vuoto: lo genera il DB |
| `contatto` | object | No | Il contatto del ruolo, se compilato (incompleto: `E_CONTATTO_INCOMPLETO`) |
| `indirizzi` | array | No | Gli indirizzi del ruolo; gli obbligatori del requisito si copiano dal primo |

Risposta: `{"data": {"id": <psp_id>, "soggetto_ruolo_id": <id>}}`.

## 5. Modifica

`PATCH /api/v1/pagamenti/psp/<id>/` con `descrizione` e/o `attivo`. Altre chiavi o corpo vuoto:
`400 E_ANAG_VALIDAZIONE`.

## Errori

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_ANAG_VALIDAZIONE` | 400 | Chiave fuori contratto, `soggetto_id` assente, PATCH vuota, `descrizione` assente o vuota (NOT NULL) |
| `E_ANAG_DUPLICATO` | 409 | Il soggetto ha già il PSP (`uq_psp_ruolo`) o il codice esiste (`uq_psp_codice`, sul campo `codice`) |
| `E_ANAG_NOT_FOUND` | 404 | PSP inesistente |
| `E_RUOLO_NATURA_NON_AMMESSA` | 400 | La natura del soggetto non ammette il ruolo `PSP` (una persona fisica) |
| `E_PSP_ENTI_INCASSO_ATTIVI` | 409 | Spegnimento di un PSP con canali d'incasso in uso (accesi e non ritirati), almeno uno visibile a chi agisce |
| `E_MODIFICA_RISERVATA_AMMINISTRATORE` | 403 | Come sopra, ma i canali in uso non sono visibili a chi agisce: il messaggio è generico. Il `SUPER_ADMIN` legge il codice sopra |
| `E_CODICE_NON_MODIFICABILE`, `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` | — | Codice e ruolo li blocca il DB; la PATCH non li ammette come chiavi (400) |

