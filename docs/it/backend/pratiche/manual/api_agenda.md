# API agenda dell'operatore (Django)

## Scopo

Dà al pannello dell'agenda le voci di chi è collegato, o del suo reparto, coi numeri per fascia che fanno da avvisi al login.
Il modello è nella guida [Gestione pratiche](/guide/gestione-pratiche), «L'agenda dell'operatore».

Che cosa è una voce, in quale fascia cade, in che ordine e chi può vedere il reparto li decide il database. Il backend valida la
vista e mette insieme voci e conteggi.

## Permesso

Ogni operatore, **senza** l'area `pratiche` (`skip_area_check`). Chi non può leggere le pratiche riceve le sole richieste
all'amministratore. La vista del reparto chiede l'azione di processo `vedi_agenda_reparto`, e la rifiuta il database.

L'utente e l'azienda sono quelli della sessione: non sono parametri.

## Endpoint

### `GET /api/v1/pratiche/agenda/`

- `vista`: `PERSONALE` (se assente) o `REPARTO`, coi sotto-reparti.
- `fascia`: solo le voci di quella fascia, una di quelle di `conteggi` (non `DA_PRENDERE`).
- `dal`, `al` (`YYYY-MM-DD`, insieme): solo il lavoro che scade in quei giorni, estremi compresi. Le fasce `RISPOSTA`, `IN_ATTESA` e
  `SOSPESA` restano fuori anche se hanno una data: chi guarda non ha un lavoro da fare quel giorno.
- `limit` (default 25, massimo 200), `offset`: la finestra sulle voci. I conteggi sono sempre di tutta la vista, qualunque filtro ci sia.

```json
{
  "data": {
    "vista": "PERSONALE",
    "vista_reparto_disponibile": true,
    "conteggi": [
      { "fascia": "SCADUTA", "giorni": null, "numero": 3 },
      { "fascia": "PRESTO", "giorni": 5, "numero": 1 }
    ],
    "count": 4,
    "results": []
  }
}
```

- `vista_reparto_disponibile`: chi chiama ha l'azione **e** un reparto. Serve a decidere se mostrare la scelta.
- `conteggi`: una riga per fascia, anche a zero, nell'ordine in cui si mostrano. `giorni` è la soglia dell'etichetta «entro N giorni».
  `DA_PRENDERE` non è una fascia dell'elenco: sono le attività che chi guarda può prendere in carico. Non c'è nella vista del
  reparto, né per chi non può leggere le pratiche.
- `results`: le colonne di [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci), più `ordinality`, la posizione che
  dà l'ordine. Per una richiesta all'amministratore `richiesta` è un oggetto con le colonne di
  [pratiche.vw_richieste_amministratore](/dbzero/pratiche/views/vw_richieste_amministratore); per le altre voci è `null`.
- `flusso_id` manca su una voce `PRATICA`: si apre la pratica, senza un passo.

I gesti sulle richieste sono in [api_richieste_amministratore](api_richieste_amministratore.md).

## Errori

| Codice | Status | Quando |
|---|---|---|
| `E_PRATICA_VALIDATION` | 400 | `vista` diversa dalle due ammesse |
| `E_PRATICA_VALIDATION` | 400 | `fascia` ignota; `dal` senza `al` o viceversa; `dal` dopo `al` |
| `E_VALIDATION_INPUT` | 400 | `dal` o `al` non è una data; `limit` fuori da 1..200, `offset` negativo, oppure `page`/`page_size` |
| `E_PERMESSO_NEGATO` | 403 | `vista=REPARTO` senza l'azione `vedi_agenda_reparto` |

## Dipendenze DB

- [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci)
- [pratiche.fn_agenda_conteggi](/dbzero/pratiche/funzioni/fn_agenda_conteggi)
- [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) e
  [script.fn_get_uo_id_for_user](/dbzero/script/funzioni/fn_get_uo_id_for_user): per `vista_reparto_disponibile`
