# API Lookup dedicati di core (anagrafiche e config)

## Scopo

Descrivere i lookup **dedicati** di `core` che non hanno una pagina propria:
tipi soggetto dettaglio, tipi ruolo per natura, forme giuridiche, utility per
emittente, conti contabili, sistema codici e autocomplete dei comuni.

## Contesto

Sono lookup dedicati e non il generico
([api_lookup_codici.md](api_lookup_codici.md)) perché ciascuno espone colonne
o filtri che il generico non ha (policy di un tipo soggetto, `tipo_conto`, la
matrice utility dell'emittente…). Regola generale: api.md §«Lookup — due
pattern, una regola».

Tratti comuni a tutte le rotte di questa pagina:

- view `DomainAPIView` in `apps/core/api/views_lookup.py`, letture da
  `LookupRepository` (`apps/core/db/lookup_repository.py`);
- **`skip_area_check = True`**: cross-dominio, li usano anagrafiche, vendite,
  catalogo; serve solo l'autenticazione JWT;
- solo `GET`, envelope `{"data": {"results": [...]}}` salvo dove indicato
  (sistema codici è un oggetto, comuni ha anche `count`);
- nessuna paginazione salvo i comuni: tornano l'insieme intero.

## Base URL

```
/api/v1/core/lookup/
```

| Rotta | View | Sezione |
|---|---|---|
| `tipi-soggetto-dettaglio/` | `LookupTipiSoggettoDettaglioView` | 1 |
| `tipi-ruoli-natura/` | `LookupTipiRuoliPerNaturaView` | 2 |
| `forme-giuridiche/` | `LookupFormeGiuridicheView` | 3 |
| `utilities-per-emittente/` | `LookupUtilitiesPerEmittenteView` | 4 |
| `conti-contabili/` | `LookupContiContabiliView` | 5 |
| `sistema-codici/` | `LookupSistemaCodiciView` | 6 |
| `comuni/` | `LookupComuniView` | 7 |

---

## 1. Tipi soggetto dettaglio

`GET /api/v1/core/lookup/tipi-soggetto-dettaglio/` — nessun parametro.

Il frontend lo usa per guidare il form del soggetto: quali campi chiedere e
quali sono obbligatori per il tipo scelto.

| Campo | Fonte | Note |
|---|---|---|
| `id` | `config.tipi_soggetto_dettaglio.id` | |
| `codice_interno`, `descrizione` | idem | |
| `tipo_soggetto_id` | `config.tipi_soggetto.id` | codice della macro-tipologia (`PF`, `PG`, `ENC`) |
| `natura_soggetto` | `config.tipi_soggetto.natura_soggetto` | enum `config.natura_soggetto_enum` (`PF`/`PG`/`ENTE`), è il valore da passare al §2. Fino al 2026-10-11 qui usciva `tipi_soggetto.id` (per l'ente `ENC`, non `ENTE`) |
| `cf_obbligatorio`, `piva_obbligatoria` | `tipi_soggetto_dettaglio` | bool |
| `formato_cf`, `formato_piva` | `tipi_soggetto_dettaglio` | formato atteso di CF e P.IVA per il tipo |
| `cliente_pa_ammesso`, `split_payment_ammesso` | `tipi_soggetto_dettaglio` | bool: il form mostra i due flag di regime fiscale solo dove ammessi, oppure se il soggetto li ha già a «Sì», così l'operatore può riportarli a No (la regola la presidia il DB) |
| `titoli_iva_ammessi` | `tipi_soggetto_dettaglio` | bool: il tipo ammette almeno un titolo IVA, secondo `anagrafiche.fn_titolo_iva_ammesso`. Se è falso la scheda del soggetto non mostra i titoli IVA, salvo che ne abbia già uno |
| `dati_societari_policy` | `tipi_soggetto_dettaglio` | enum `config.presenza_policy_enum` (`NONE`/`OPTIONAL`/`REQUIRED`) |
| `sesso_policy` | `tipi_soggetto_dettaglio` | idem: `REQUIRED` asterisco, `OPTIONAL` vuoto ammesso, `NONE` campo nascosto (dal 2026-10-09) |

Ordine per `id`. Tornano **tutte** le righe: `config.tipi_soggetto_dettaglio`
non ha una colonna `attivo`, quindi non c'è un'attività da filtrare.

---

## 2. Tipi ruolo per natura

`GET /api/v1/core/lookup/tipi-ruoli-natura/`

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `natura_soggetto` | string | No | La natura, enum (`natura_soggetto` del §1, es. `ENTE`) |

Senza parametro: tutti i tipi ruolo. Con la natura: i tipi ruolo che oggi
ammettono almeno una natura di dettaglio di quella natura, secondo il BB del DB
`anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (la sede unica della regola
«natura ↔ ruolo»: la matrice `config.tipi_ruoli_nature_ammesse` e il flag
`config.tipi_ruoli.privato_ammesso`, la stessa lettura del guard): un ruolo
senza nessuna riga vale per ogni natura; un ruolo con righe, anche spente o
scadute, è vincolato e vale solo per quelle attive e valide oggi. ⚠️ La domanda
è per natura, non per natura di dettaglio: il reseller compare per `PF`, perché
ammette la ditta individuale, anche se non ammette il privato (D-R-32 di
brief-db-reseller, 2026-12-20). ⚠️ Fino al 2026-12-09 la regola era ricopiata
qui sulla matrice (R-A-2).

Righe: `id`, `codice_interno`, `descrizione` (fino al 2026-11-04 la chiave si chiamava `codice`);
ordine per descrizione.

---

## 3. Forme giuridiche

`GET /api/v1/core/lookup/forme-giuridiche/`

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipo_soggetto_dettaglio_id` | int | No | Solo le forme ammesse per quel tipo (matrice `config.forme_giuridiche_tipi_soggetto_dettaglio`, righe attive e valide oggi: predicato del guard `anagrafiche.fn_forma_giuridica_ammessa`). Non numerico → 400 |

Solo forme **attive**. Righe: `id`, `codice` (`fg.codice`: la tabella non ha `codice_interno`),
`descrizione`, `rea_policy`, `capitale_sociale_policy` (i due valori ammessi
li fissano i `CHECK` della tabella), `attivo`. Ordine per descrizione.

---

## 4. Utility per emittente

`GET /api/v1/core/lookup/utilities-per-emittente/`

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `emittente_fiscale_id` | int | No | PK dell'azienda (emittente fiscale): le utility che **gestisce** |
| `ruolo` | string | No | `codice_interno` del tipo ruolo del soggetto (es. `CL`, `FO`), confrontato esatto |
| `creazione_manuale` | bool | No | `true`: solo le utility che non chiedono il PDP (`config.utilities.richiede_pdp = false`). Assente o `false`: tutte. Non booleano: `400` |

Alimenta la combo «Utility»: le utility che le aziende **gestiscono**
([brief-db-utility-gestite-dall-emittente](/dev/work-done/2026/brief-db-utility-gestite-dall-emittente)
§10 R-2, 2026-11-27). La regola è del BB del DB `anagrafiche.fn_utilities_emittente`:
ammesse oggi per il ruolo `EF` nella matrice `config.utilities_tipi_ruolo`, con la
riga dell'azienda in `anagrafiche.emittenti_fiscali_utilities` ed emittente acceso.

- con `emittente_fiscale_id`: le utility di quell'azienda. Lo passano drawer e form,
  con l'azienda del documento (in creazione quella su cui scrive la sessione): un
  billing account o un documento su un'utility che l'azienda non gestisce il database
  lo rifiuta (`23503` sulle FK `*_utility_gestita`);
- senza: le utility gestite da **almeno un'azienda del perimetro** di chi chiede
  (scope applicativo sulla PK dell'emittente, sopra la RLS). Lo usano i filtri di lista;
- con `ruolo`: in più, ammesse per il ruolo del soggetto;
- con `creazione_manuale=true`: in più, senza PDP. Lo passa il drawer del cliente in
  creazione (combo e utility di default): il cliente creato a mano nasce su un'istanza
  fittizia, e su un'utility col PDP il salvataggio lo rifiuta
  (`ClientiService.crea_cliente`, «Utilizzare il motore pratiche»). ⛔ Fino al
  2026-12-01 la regola la applicava solo `GET /anagrafiche/utilities/manual-lookup/`,
  ritirata, che però non filtrava per azienda; la combo, che usava questo lookup,
  proponeva utility col PDP rifiutate poi al salvataggio.

Un `emittente_fiscale_id` fuori perimetro dà la lista vuota, come la RLS di ogni
lookup; non numerico è un `400`.

⛔ Fino al 2026-11-27 la combo leggeva la sola matrice: proponeva utility che
l'azienda non gestisce, rifiutate poi al salvataggio.

Righe: `id`, `codice`, `codice_interno`, `descrizione`; ordine per
descrizione. Il default lato FE (`useUtilityDefaultId`, parametro
`DEFAULT_UTILITY`) si sceglie dentro questo insieme: se l'azienda non gestisce
l'utility di default, il campo parte vuoto.

---

## 5. Conti contabili

`GET /api/v1/core/lookup/conti-contabili/`

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `tipo` | string | No | `A` (acquisto) o `V` (vendita), maiuscole indifferenti. Altro valore → 400 `E_VALIDATION_INPUT` |

Lookup dedicato perché espone `tipo_conto`, che il generico non restituisce;
lo usa il drawer dell'articolo per le due combo conto vendita / conto
acquisto. Righe: `id`, `codice`, `descrizione`, `tipo_conto`; ordine per
codice. Tornano tutti i conti del tipo chiesto: `config.conti_contabili` non
ha una colonna `attivo`.

---

## 6. Sistema codici

`GET /api/v1/core/lookup/sistema-codici/`

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `schema` | string | Sì | Schema della tabella |
| `tabella` | string | Sì | Nome della tabella |
| `colonna` | string | No | Colonna del codice, default `codice` |

Dice al form se il codice di un record lo genera il DB o va scritto a mano,
leggendo `config.sistema_codici`. `schema` o `tabella` assenti (o vuoti) →
400 `E_VALIDATION_INPUT`, col nome del parametro nel messaggio (dal
2026-10-14: prima valevano stringa vuota e la risposta era «non
configurato»). `colonna` assente vale `codice`.

Risposta (oggetto, non lista):

```json
{ "data": { "auto": true, "prefisso": "CL", "separatore": "-", "lunghezza_numero": 6 } }
```

`auto` è `usa_sequenza` della riga. Senza riga per la terna:
`{"data": {"auto": false}}`.

---

## 7. Comuni (autocomplete)

`GET /api/v1/core/lookup/comuni/` — endpoint di ricerca (`is_search_endpoint`,
throttle di ricerca).

| Parametro | Tipo | Obbligatorio | Descrizione |
|---|---|---|---|
| `search` | string | No | Contiene, maiuscole indifferenti, sulla denominazione |
| `limit` | int | No | Default 20, fra 1 e 100. Non intero o fuori da 1..100 → 400 `E_VALIDATION_INPUT` (`limit_fuori_limiti_1_100`) |
| `offset` | int | No | Default 0. Non intero o negativo → 400 `E_VALIDATION_INPUT` |

La finestra la legge `parse_list_params` → `pagina_da_query`: dal 2026-10-21
`page`/`page_size` e i valori fuori limite sono un 400 (prima un valore non
numerico ripiegava sul default e uno negativo valeva 0).

Risposta:

```json
{ "data": { "count": 7904, "results": [ { "id": 1, "descrizione": "Abano Terme", "provincia_sigla": "PD" } ] } }
```

`count` è il totale della ricerca, non le righe della pagina (BB
`fetch_paged_with_total`). Ordine per descrizione, poi `id`.

---

## Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_VALIDATION_INPUT` | 400 | `tipo` dei conti contabili fuori da `A`/`V`; `tipo_soggetto_dettaglio_id` non numerico ; per i comuni `limit`/`offset` non interi o fuori limiti, `page`/`page_size` presenti |
| `E_AUTHENTICATION_FAILED` | 401 | token assente o scaduto |

## Dipendenze DB

| Oggetto | Rotta |
|---|---|
| `config.tipi_soggetto_dettaglio`, `config.tipi_soggetto` | 1 |
| `config.tipi_ruoli`, `config.tipi_soggetto`, `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (compone `config.tipi_ruoli_nature_ammesse` e `config.tipi_ruoli.privato_ammesso`) | 2 |
| `config.forme_giuridiche`, `config.forme_giuridiche_tipi_soggetto_dettaglio` | 3 |
| `config.utilities`, `config.utilities_tipi_ruolo`, `config.tipi_ruoli`, `anagrafiche.emittenti_fiscali`, `anagrafiche.emittenti_fiscali_utilities` | 4 |
| `config.conti_contabili` | 5 |
| `config.sistema_codici` | 6 |
| `config.comuni`, `config.province` | 7 |

