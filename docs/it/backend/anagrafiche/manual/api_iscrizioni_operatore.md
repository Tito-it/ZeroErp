# API Domande d'iscrizione (operatore)

> **Ultimo aggiornamento**: 11 dicembre 2026

## Scopo

La coda delle domande d'iscrizione per l'operatore dell'azienda: la lista, il dettaglio di una domanda con ciò che
la persona ha dichiarato, «Approva» e «Rifiuta». Le domande arrivano dalla pagina anonima
([api_iscrizione](api_iscrizione.md)); quelle che la conferma non decide da sola restano in `RICHIESTA`. Il lavoro
sta nel brief `brief-db-accessi-area-clienti` (R-B6-1, §5.15.18), il modello nella guida
[architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §8.2.

## Contesto

Tutti sotto `/api/v1/anagrafiche/iscrizioni/`, autenticati, area `anagrafiche`, oggetto **`cliente`**: approvare crea
il cliente, e i due verbi chiedono il livello `TUTTO` sul cliente. «Approva» chiede anche `TUTTO` su `contatto` e su
`indirizzo`, perché il cliente nasce coi suoi: lo controllano la rotta (`post_figli_scritti`) e il verbo.

- **Il perimetro è del DB.** La lista e il dettaglio leggono `anagrafiche.vw_iscrizioni_lista` (`security_invoker`):
  la RLS della tabella dà all'operatore le sole domande delle aziende del suo perimetro. Il BE non filtra altro.
- **Chi può decidere** (livello, la domanda dell'azienda di chi agisce, solo una `RICHIESTA`) lo dicono i verbi
  `anagrafiche.fn_approva_iscrizione` e `fn_rifiuta_iscrizione`. L'azienda e lo stato li giudica
  `anagrafiche.fn_check_decisione_iscrizione`, la stessa check che la coda legge per spegnere i gesti (R-B6-2,
  §5.15.18); il livello resta al verbo.

## 1. La coda

```http
GET /api/v1/anagrafiche/iscrizioni/?stato=RICHIESTA
```

Lista configurabile `anagrafiche.iscrizioni` (lista 117). Envelope `{count, results}` (`pagina_con_totale`).

| Parametro | Tipo | Note |
|---|---|---|
| `search` | string | Ricerca del catalogo: nominativo, email, identificativo fiscale, testo del rifiuto |
| `stato` | string | `IN_ATTESA`, `RICHIESTA`, `CONFERMATA`, `RIFIUTATA`; assente = tutte. Fuori vocabolario: 400 `E_ANAG_VALIDAZIONE`. La schermata parte da `RICHIESTA` (il filtro di partenza è della schermata, non del preset) |
| `order_by`, `order_dir` | string | I `campo_sorgente` ordinabili del catalogo (tutti tranne `motivo_rifiuto`). Default `data_insert` crescente: la domanda più vecchia per prima |
| `limit`, `offset` | int | Paginazione |

Ogni riga porta le colonne della vista: `id`, `data_insert`, `stato` e **`stato_key`**, `porta_id`, `porta_url`,
`emittente_soggetto_ruolo_id`, `emittente_ragione_sociale`, `utility_id`, `utility_descrizione`, `email`,
`tipo_soggetto_dettaglio_id`, `natura_codice_interno`, `natura_descrizione`, `ragione_sociale_completa`,
`codice_fiscale`, `partita_iva`, `id_fiscale_univoco_cf_piva`, `motivo` e **`motivo_key`**, `motivo_rifiuto`,
`esito_at`, `soggetto_id`, `cliente_id`.

⭐ **Perché «Approva» e «Rifiuta» sono spenti** (R-B6-2): `approvazione_blocco_reason` / `_key` e
`rifiuto_blocco_reason` / `_key`, da `anagrafiche.vw_iscrizioni_azioni`, il primo motivo della check della decisione
(`ALTRA_AZIENDA`, `NON_IN_RICHIESTA`; chiavi `anagrafiche.iscrizioni.decisione_blocco.*`). NULL = il gesto si può
fare. Sono le colonne del registro `config.azioni_riga` (`APPROVA_ISCRIZIONE`, `RIFIUTA_ISCRIZIONE`): il FE le legge
col BB `useAzioneRiga`. La coda porta le domande di tutte le aziende del perimetro, e quelle di un'altra azienda
arrivano coi gesti spenti e il loro motivo.

⭐ **Due motivi, due significati** (Q-LI-1 (a)): `motivo` è il **codice** del sistema (perché la domanda è arrivata
all'operatore, o `VESTE_REVOCATA`), e si traduce con `motivo_key` (`anagrafiche.iscrizioni.motivo.*`); `motivo_rifiuto`
è il **testo** dell'operatore, e si mostra com'è. Lo stato si traduce con `stato_key`
(`anagrafiche.iscrizioni.stato.*`).

## 2. Il dettaglio

```http
GET /api/v1/anagrafiche/iscrizioni/<id>/
```

La riga della vista più ciò che la persona ha dichiarato: `stato_id` (`stato_nazione_descrizione`), `cognome`,
`nome`, `sesso`, `data_nascita`, `comune_nascita_id` (`comune_nascita_descrizione`), `ragione_sociale`, `referente`,
`forma_giuridica_id` (`forma_giuridica_descrizione`), `provincia_rea_id` (`provincia_rea_sigla`,
`provincia_rea_descrizione`), `iscrizione_rea`, `capitale_sociale`, `socio_unico`, `liquidazione`, `destinatario_fe`,
`pec_fatturazione`, `codice_sdi`, `data_costituzione`, e `indirizzi`: l'elenco dichiarato, ogni voce com'era nella
domanda più `tipo_indirizzo_descrizione`, `comune_descrizione`, `stato_descrizione`. Porta anche i quattro motivi
dei gesti, come la coda.

Una domanda che non c'è o non è nel perimetro è lo stesso 404 `E_ISCRIZIONE_NON_TROVATA`.

## 3. Approva

```http
POST /api/v1/anagrafiche/iscrizioni/<id>/approva/
```

Nessun corpo. Il verbo crea o aggancia soggetto, cliente, credenziale e veste `CLIENTE`, come la conferma. Se la
veste nasce spenta (`serve_invito`, una credenziale nuova), il BE manda **l'invito della veste** all'email della
domanda, dalla porta principale dell'azienda della domanda (BB `InvitoVeste.invita`, Q-BE-B6-1): il verbo e il
token stanno nella stessa transazione, l'email parte dopo.

```json
{ "data": { "esito": "CONFERMATA", "invito": { "inviato": true, "email": "m***@example.it", "is_cross": false } } }
```

| Campo | Significato |
|---|---|
| `esito` | `CONFERMATA`, oppure `RIFIUTATA` se la veste della persona presso l'azienda era revocata (la domanda chiude) |
| `invito` | `null` se non è partito niente (veste già accesa, o domanda chiusa); `inviato: false` = token emesso, email non partita |

## 4. Rifiuta

```http
POST /api/v1/anagrafiche/iscrizioni/<id>/rifiuta/
```

```json
{ "motivo": "Non è il titolare del contratto" }
```

Solo la chiave `motivo` (un'altra è 400 `E_ANAG_VALIDAZIONE`). Il testo va in `motivo_rifiuto`; il codice del sistema
resta in `motivo`. Risposta `{ "esito": "RIFIUTATA" }`.

Il verbo giudica prima l'azienda e lo stato, poi il testo: una domanda già chiusa, senza testo, risponde
`E_ISCRIZIONE_NON_IN_RICHIESTA`, non `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` (R-B6-2, 2026-12-09).

## Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_ANAG_VALIDAZIONE` | 400 | `stato` fuori vocabolario; chiave estranea nel corpo del rifiuto |
| `E_ISCRIZIONE_NON_TROVATA` | 404 | La domanda non c'è o non è nel perimetro (il dettaglio dal BE, i due verbi dal DB) |
| `E_ISCRIZIONE_ALTRA_AZIENDA` | 403 | La domanda non è dell'azienda di chi agisce |
| `E_ISCRIZIONE_NON_IN_RICHIESTA` | 409 | La domanda non è più in `RICHIESTA` (già decisa, o aspetta ancora la conferma della persona) |
| `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` | 400 | Rifiuto senza testo, o di soli spazi: campo `motivo` |
| `E_PERMESSO_NEGATO` | 403 | Manca il livello `TUTTO` sul cliente (`script.fn_guard_livello`, in testa ai due verbi), o, per «Approva», su `contatto` o `indirizzo` (la rotta, e lo stesso guard nel verbo) |

Lo stato HTTP dei codici del DB viene dalla loro classe in `config.codici_errore` (api.md §Tassonomia errori).
