# API pratica_assegnazione (Django)

## Scopo

Esporre via HTTP l'assegnazione di una pratica a risorsa umana e/o unita' organizzativa.

## Contesto

Endpoint di scrittura che delega a `pratiche_service.assegna_pratica`. Aggiorna i campi `risorsa_umana_id` e/o `unita_organizzativa_id` sulla pratica. Se nessun campo viene fornito, non viene eseguito alcun update.

## Input

- Metodo: `POST`
- Path canonico: `/api/v1/pratiche/<pratica_id>/assegnazione/`
- Header: `Content-Type: application/json`, `Authorization: Bearer <access_token>`
- Body:
  - `risorsa_umana_id` (int|null, opzionale) — ID risorsa umana; `null` = de-assegna
  - `unita_organizzativa_id` (int|null, opzionale) — ID unita' organizzativa; `null` = de-assegna

## Output

### 200:
```json
{ "data": { "status": "ok" } }
```

- `400`: `pratica_id` non valido (`E_INVALID_ID`)
- `401`: JWT mancante o non valido
- `404`: pratica non trovata, o non modificabile da chi chiama (`E_PRATICA_NOT_FOUND`): chi ha aperto una pratica riservata
  la legge ma non la assegna

## Regole

- `pratica_id` deve essere > 0.
- Se nessun campo di assegnazione viene fornito, il servizio non esegue update (noop).
- Aggiorna solo i campi le cui chiavi sono presenti: chiave assente = non toccata, `null` = azzerata,
  come [api_flusso_assegnazione](api_flusso_assegnazione.md).
- È il responsabile della **pratica**: non assegna gli step, che hanno ciascuno il loro operatore.
- Permission: `assegna_pratica` (area `pratiche`).
- Endpoint v1 richiede JWT.

## Dipendenze DB

- `pratiche.pratiche` (UPDATE campi assegnazione)

## Note di migrazione

- Usa `PraticheRepository.update_pratica` con dict dinamico dei soli campi forniti.
