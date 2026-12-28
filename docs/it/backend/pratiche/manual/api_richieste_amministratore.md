# API richieste all'amministratore (Django)

## Scopo

Chi è fermato da `E_MODIFICA_RISERVATA_AMMINISTRATORE` chiede dal software, e un amministratore risponde.
Il modello è nella guida [Gestione pratiche](/guide/gestione-pratiche), «La richiesta all'amministratore».

Le regole stanno nei verbi del database: chi può, in che stato, quando una richiesta è un doppione. Il backend legge il
corpo, chiama il verbo e traduce il rifiuto.

## Permesso

| Rotta | Porta |
|---|---|
| invia, ritira, segna letta, le proprie | ogni operatore, **senza** l'area `pratiche` (`skip_area_check`): agisce solo sulle sue richieste |
| tutte le aziende, chiudi | `SUPER_ADMIN` (`AdminAPIView`) |

Il pannello dell'agenda non chiama le due letture: prende le richieste dalla [sua](api_agenda.md), nella colonna `richiesta`.

La presa in carico resta quella dei flussi, [api_prendi_in_carico](api_prendi_in_carico.md), col `flusso_id` della riga.

## Endpoint

### `GET /api/v1/pratiche/richieste-amministratore/`

Le richieste di chi chiama, anche se è un `SUPER_ADMIN`. Prima le risposte da leggere, poi le aperte, dalla più recente.

- `anche_concluse` (bool): assente, solo quelle **da seguire** — aspettano una risposta, anche se sospese, oppure la risposta
  c'è e non è ancora stata letta.
- `limit`, `offset`.

Risposta: `{"data": {"count": 1, "results": [...]}}`. Le righe hanno le colonne di
[pratiche.vw_richieste_amministratore](/dbzero/pratiche/views/vw_richieste_amministratore).

### `POST /api/v1/pratiche/richieste-amministratore/`

```json
{
  "target_tipo": "PSP",
  "target_chiave": "12",
  "codice_rifiuto": "E_MODIFICA_RISERVATA_AMMINISTRATORE",
  "campo": "attivo",
  "nota": "Il contratto è finito",
  "data_scadenza": "2027-01-10"
}
```

- I primi tre sono obbligatori e vengono dal rifiuto: `error.targets[0]` (tipo e chiave) ed `error.code`.
- `campo` viene da `error.fields`. Senza `data_scadenza` la richiesta scade oggi.
- Una chiave fuori da queste è un `400`. La «modifica voluta» che il verbo del database accetta non è esposta: chi chiede la
  scrive nella nota.

Risposta: `{"data": {"pratica_id": 7, "gia_aperta": false}}`. Con `gia_aperta` vero la stessa richiesta era già aperta: è
quella, e non cambia.

### `POST /api/v1/pratiche/richieste-amministratore/<pratica_id>/ritira/`

Corpo vuoto. Solo chi ha chiesto, finché nessuno ha cominciato a lavorarla. Risposta: `{"data": {"status": "ok"}}`.

### `POST /api/v1/pratiche/richieste-amministratore/<pratica_id>/letta/`

Corpo vuoto. Solo chi ha chiesto, a risposta data. Risposta: `{"data": {"risposta_letta_il": "..."}}`; ripeterlo non sposta la
data.

### `GET /api/v1/pratiche/richieste-amministratore/tutte-le-aziende/`

Le richieste di ogni azienda, qualunque sia quella scelta: le aperte per scadenza, poi le sospese. Stessi parametri e stesse
colonne della lista delle proprie, più `ordinality`, la posizione che dà l'ordine; con `anche_concluse=true` in coda ci sono le
concluse.

### `POST /api/v1/pratiche/richieste-amministratore/<pratica_id>/chiudi/`

```json
{ "esito": "ESEGUITA", "risposta": "Fatto: il PSP è spento." }
```

- `esito`: `ESEGUITA`, `SBLOCCATA` o `RIFIUTATA`. Li giudica il database.
- `risposta` obbligatoria. La legge chi ha chiesto: non deve nominare altre aziende.
- Si chiude dentro l'azienda della richiesta: con un'altra azienda scelta è `404`.

Risposta: `{"data": {"status": "ok"}}`.

## Errori

| Codice | Status | Quando |
|---|---|---|
| `E_PRATICA_VALIDATION` | 400 | corpo incompleto, o con una chiave ignota |
| `E_PARAMETRO_INVALIDO` | 400 | oggetto o rifiuto non validi, scadenza passata, esito sconosciuto; `error.fields` dice quale |
| `E_EMITTENTE_NON_RISOLTO` | 400 | chi chiede non ha un'azienda di lavoro |
| `E_PERMESSO_NEGATO` | 403 | chi invia non è un operatore |
| `E_ACCESSO_RISERVATO_ADMIN` | 403 | tutte le aziende e chiudi, senza essere `SUPER_ADMIN`: si ferma alla porta, prima del database |
| `E_PRATICA_NOT_FOUND` | 404 | non è una sua richiesta, o è fuori dall'azienda scelta |
| `E_RICHIESTA_AMMINISTRATORE_NON_APERTA` | 409 | già chiusa, ritirata o sospesa |
| `E_RICHIESTA_AMMINISTRATORE_IN_LAVORAZIONE` | 409 | ritiro a lavorazione cominciata |
| `E_RICHIESTA_AMMINISTRATORE_SENZA_RISPOSTA` | 409 | letta prima della risposta |

## Dipendenze DB

- [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore)
- [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore)
- [pratiche.fn_ritira_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_ritira_richiesta_amministratore)
- [pratiche.fn_segna_letta_risposta_amministratore](/dbzero/pratiche/funzioni/fn_segna_letta_risposta_amministratore)
- [pratiche.fn_richieste_amministratore_di_tutte_le_aziende](/dbzero/pratiche/funzioni/fn_richieste_amministratore_di_tutte_le_aziende)
- [pratiche.vw_richieste_amministratore](/dbzero/pratiche/views/vw_richieste_amministratore)
- [pratiche.vw_stati_pratica_vivi](/dbzero/pratiche/views/vw_stati_pratica_vivi): quali richieste sono «da seguire»
