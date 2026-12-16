# Pricing Service (resolver prezzi v5)

## Scopo

> **Ultimo aggiornamento**: 16 dicembre 2026

Wrapper Python sul resolver dei prezzi del DB (3 stadi: promo → contratto →
matrice categoria), che ha due porte:

* `resolve_prezzo` → `vendite.fn_resolve_prezzo_listino_v2`: un prezzo che non
  si trova e' un errore
* `resolve_prezzo_esito` → `vendite.fn_resolve_prezzo_listino_v2_esito`: un
  prezzo che non si trova torna come `prezzo_finale` nullo con `esito_codice`

Il servizio **non duplica** la logica di pricing (vive nel DB). Fa solo:

* validazione tipizzata dell'input (UUID, positive int, date)
* delega alla funzione DB
* traduzione delle `DatabaseError` (P0001 via `script.fn_log_and_raise_error`)
  in `ServiceError` preservando il codice di dominio originale quando
  riconosciuto

Riferimenti:
* [fn_resolve_prezzo_listino_v2](/dbzero/vendite/manual/fn_resolve_prezzo_listino_v2)
* `fn_resolve_prezzo_composito` — **ritirata** (brief `brief-db-drop-fn-resolve-prezzo-composito`)

## Contesto

Il chiamante tipico del servizio e' la pipeline di creazione commessa
attivita' / fatturazione che deve calcolare il prezzo unitario di una
riga e salvare lo snapshot su `commesse_attivita` /
`attivita_fatturabili`. `emittente_soggetto_ruolo_id` e'
derivato dal JWT dell'operatore (mapping 1-a-1) **dal chiamante**, non
dal service. Il service riceve l'id gia' risolto.

## Input

### `PricingService.resolve_prezzo(...)` e `resolve_prezzo_esito(...)`

| Parametro | Tipo | Obbligatorio | Regola |
|---|---|---|---|
| `articolo_id` | UUID \| str | si | UUID valido (coercito a str normalizzata) |
| `uom_id` | int | si | > 0 |
| `data_riferimento` | date | si | oggetto `datetime.date` (no stringa ISO) |
| `ba_id` | int | si | > 0 |
| `utility_id` | int | si | > 0 |
| `emittente_soggetto_ruolo_id` | int | si | > 0 |
| `classe_utenza_id` | int \| None | no | > 0 se presente |
| `articolo_padre_contesto` | UUID \| str \| None | no | il kit di cui l'articolo e' componente: il prezzo e' quello che ha dentro il kit |
| `listino_versione_id_preferito` | int \| None | no | > 0 se presente. La versione da cui prendere il prezzo, senza cercare il contratto |
| `contratto_id` | int \| None | no | > 0 se presente (dal 2026-12-16). Il contratto su cui prezzare, anche cessato, invece di quello trovato per cliente e data. Il prezzo del listino esce con la sua variazione globale e la sua periodicita' |

`contratto_id` e `listino_versione_id_preferito` sono **alternativi**: insieme il DB
li rifiuta (`E_PARAMETRO_INVALIDO`), come un contratto di un altro billing account.

## Output

### `resolve_prezzo` → `dict`

Schema coerente con `fn_resolve_prezzo_listino_v2`:

```json
{
  "prezzo_finale": "12.5000",
  "prezzo_base_snapshot": "10.0000",
  "tipo_variazione_applicata": "PERCENTUALE",
  "valore_variazione_applicata": "25.0000",
  "origine": "CATEGORIA",
  "listino_id": 42,
  "listino_versione_id": 7,
  "listino_riga_id": 1001,
  "contratto_id": null,
  "promo_id": null,
  "categoria_cliente_listino_id": 15
}
```

### `resolve_prezzo_composito` — ritirato

Ritirato dal Python col cleanup del 2026-05-14 (modello unificato dei
componenti): i prezzi dei componenti di un kit arrivano dalle anteprime
`fn_*_riga_componenti_preview` dei documenti, che portano anche il modo di
esposizione in fattura (`esposizione_in_fattura`: `NASCOSTO` / `DESCRITTIVO` /
`VALORIZZATO`, dal 2026-10-01). Questa sezione ne descriveva la forma, ed era
rimasta indietro.

## Regole

### Mapping errori DB → ServiceError

Quando la funzione DB solleva un errore applicativo (P0001 via
`fn_log_and_raise_error`), il service cerca un marker noto nel MESSAGE:

| MESSAGE (substring) | Codice applicativo preservato |
|---|---|
| "Nessuna mappa categoria" | `E_CATEGORIA_LISTINO_NON_MAPPATA` |
| "Riga listino non trovata" | `E_PREZZO_LISTINO_RIGA_NON_TROVATA` |
| "non negoziato" | `E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C` |

Se nessun marker matcha: fallback `E_VENDITE_PRICING_FAILED`. Il MESSAGE
originale viene sempre propagato in `detail` del ServiceError, cosi' il
frontend puo' mostrarlo se ha `DJANGO_API_EXPOSE_TECHNICAL_DETAILS=1`.

### Validazione input

Tutti i parametri sono validati prima della chiamata DB:

* UUID: coercito via `uuid.UUID(value)` — errore → `E_VENDITE_VALIDATION`
* `uom_id`/`ba_id`/`utility_id`/`emittente_soggetto_ruolo_id`: int > 0
  stretto (rifiuta bool e stringhe). Usa `PayloadValidator.guard_positive_int`.
* `data_riferimento`: deve essere `datetime.date`. Le stringhe ISO vanno
  parsate dal chiamante via `parse_iso_date`.
* `classe_utenza_id`, `listino_versione_id_preferito`, `contratto_id`: opzionali;
  se presenti devono essere int > 0.
* `articolo_padre_contesto`: opzionale; se presente deve essere un UUID.

### Logging

Il validator e' istanziato con `log_to_db=True`: ogni errore di validazione
viene loggato su `script.log_errori` con `function_name="pricing_service"`.
Gli errori propagati dal DB hanno invece `function_name=fn_resolve_prezzo_*`
al livello del trigger che li ha sollevati.

## Dipendenze DB

* `vendite.fn_resolve_prezzo_listino_v2(uuid, bigint, date, bigint, integer, bigint, integer, uuid, bigint, bigint)`
* `vendite.fn_resolve_prezzo_listino_v2_esito`, con gli stessi argomenti
* `script.fn_log_and_raise_error` (helper errori DB)
* Tabelle consultate dalle funzioni: `vendite.promo_articoli`,
  `vendite.contratti`, `vendite.contratti_righe`, `vendite.listini*`,
  `anagrafiche.categorie_clienti_listini`, `anagrafiche.billing_account`
