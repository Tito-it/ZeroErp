# API eventi dell'agenda (Django)

## Scopo

Legge, crea, modifica ed elimina gli eventi dell'agenda di un operatore, e salta una data di un evento che si ripete.
Il modello è nella guida [Gestione pratiche](/guide/gestione-pratiche), «Gli eventi».

Le regole (durata, ripetizione, chi vede, di quale azienda, che cosa si può collegare) le decide il database. Il backend legge il
corpo e traduce i rifiuti sul campo da correggere.

## Permesso

Ogni operatore, **senza** l'area `pratiche` (`skip_area_check`), come il resto dell'[agenda](api_agenda.md). Un evento lo cambia
solo chi l'ha creato: su quelli degli altri il database risponde «non trovato», anche a un `SUPER_ADMIN`.

La vista del reparto chiede l'azione di processo `vedi_agenda_reparto`.

## Endpoint

### `GET /api/v1/pratiche/agenda/eventi/`

- `dal`, `al` (`YYYY-MM-DD`): obbligatori, estremi compresi, al massimo 366 giorni.
- `vista`: `PERSONALE` (se assente), i propri e quelli condivisi con chi guarda; `REPARTO`, i soli condivisi.

Risponde `{count, results}` con tutte le occorrenze che toccano il periodo, già in ordine: non è paginata, la limita il periodo.
`results` ha le colonne di [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi):

- una riga per **occorrenza**. `giorno` è quello in cui comincia, e la chiave per saltarla;
- `inizio` e `fine`, o `giorno_dal` e `giorno_al`, sono dell'occorrenza. Le colonne `serie_*` sono quelle scritte sull'evento;
- `mio`: l'ha creato chi chiama, l'unico che lo può cambiare;
- `collegato_leggibile` falso: il collegamento c'è, ma chi chiama non lo può leggere. Il proprietario riceve lo stesso `collegato_id`.

### `POST /api/v1/pratiche/agenda/eventi/`

Crea un evento di chi chiama e risponde `{evento_uid}`. Obbligatori `titolo` e `visibilita`, più una delle due forme di durata.

| Campo | Che cos'è |
|---|---|
| `titolo`, `note` | testo; il titolo fino a 200 caratteri |
| `visibilita` | `PERSONALE` o `REPARTO` |
| `inizio`, `fine` | istanti ISO 8601 **con l'offset** (`Z` o `+01:00`) |
| `giorno_dal`, `giorno_al` | in alternativa, le giornate intere |
| `ripeti_unita`, `ripeti_ogni` | `GIORNO`, `SETTIMANA`, `MESE`, `ANNO`; ogni quanti (1 se manca) |
| `ripeti_giorni` | solo con `SETTIMANA`: da 1 (lunedì) a 7 (domenica) |
| `ripeti_fino_al` | vuoto: senza fine |
| `billing_account_id`, `pratica_id` | il collegamento, uno dei due |

### `PUT /api/v1/pratiche/agenda/eventi/<evento_uid>/`

Riscrive l'evento per intero, con tutta la serie. ⚠️ Vuole **tutti** i campi della tabella, `null` per quelli vuoti: il database svuota
ciò che non riceve, e un campo dimenticato si perderebbe in silenzio.

- Durata: dalle colonne `serie_*`, non da quelle dell'occorrenza, che sposterebbero l'inizio della serie.
- Collegamento: `collegato_id` si rimanda com'è, anche se non è leggibile, in `billing_account_id` (tipo `CLIENTE`) o `pratica_id`
  (tipo `PRATICA`).

### `DELETE /api/v1/pratiche/agenda/eventi/<evento_uid>/`

Elimina l'evento; se si ripete, tutta la serie.

### `POST /api/v1/pratiche/agenda/eventi/<evento_uid>/salta/`

`giorno`: la data da togliere. Risponde `{serie_continua}`: falso vuol dire che era l'ultima, e l'evento non c'è più.

## Errori

| Codice | Status | Quando |
|---|---|---|
| `E_PRATICA_VALIDATION` | 400 | periodo mancante, `vista` ignota, campo sconosciuto o malformato, `PUT` senza tutti i campi |
| `E_PARAMETRO_INVALIDO` | 400 | una regola del database, col campo: durata, ripetizione, periodo troppo lungo, data che la serie non ha |
| `E_EVENTO_AGENDA_SENZA_REPARTO` | 400 | condiviso col reparto da chi non ne ha uno (campo `visibilita`) |
| `E_EMITTENTE_NON_RISOLTO` | 400 | su «Tutti gli emittenti», un evento condiviso o collegato |
| `E_EVENTO_AGENDA_NOT_FOUND` | 404 | l'evento non c'è, o è di un altro |
| `E_PRATICA_NOT_FOUND`, `E_BILLING_ACCOUNT_NOT_FOUND` | 404 | il collegato non c'è, o chi chiama non lo vede |
| `E_PERMESSO_NEGATO` | 403 | `vista=REPARTO` senza l'azione; collegare ciò che non si può leggere |

## Dipendenze DB

- [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi)
- [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda)
- [pratiche.fn_salta_data_evento_agenda](/dbzero/pratiche/funzioni/fn_salta_data_evento_agenda)
- [pratiche.fn_elimina_evento_agenda](/dbzero/pratiche/funzioni/fn_elimina_evento_agenda)
