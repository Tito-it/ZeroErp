# API Iscrizione da sé (Anagrafiche)

> **Ultimo aggiornamento**: 11 dicembre 2026

## Scopo

Gli endpoint **anonimi** con cui una persona o un'azienda si iscrive da sé come cliente, dalla porta di
un'azienda: il modulo, la domanda, il link dell'email, la conferma. Il modello sta nella guida
[architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §8.2; il lavoro nel brief
`brief-db-accessi-area-clienti` §5.15.16 A.

## Contesto

Tutti sotto `/api/v1/auth/iscrizione/`, sul modello del reset della password
([api_password_reset](../../core/manual/api_password_reset.md)):

- **Nessuna autenticazione** (`AllowAny`, `authentication_classes = []`), nessuna sessione: i verbi del DB
  rifiutano una sessione aperta.
- **L'azienda la dice la porta** dell'indirizzo della richiesta (host più percorso della pagina, header
  `X-Pagina-Percorso`: BB `indirizzo_della_richiesta`), mai un campo del corpo. Un indirizzo che non è una
  porta accesa risponde `E_PORTA_NON_TROVATA` (404), anche sulle letture del modulo.
- **Throttle per IP**, accanto al freno del DB ([api_throttling](../../core/manual/api_throttling.md)):
  `IscrizioneRateThrottle` (3/15m) sulla domanda, `ConfermaTokenRateThrottle` (10/15m) sulla
  **conferma** del link, `VerificaLinkIscrizioneRateThrottle` (30/15m, dal 2026-12-10) sulla sua
  **verifica** (con un contatore separato),
  `ModuloIscrizioneRateThrottle` (60/1m) sulle letture del modulo.
- ⛔ **Nessuna lettura rivela chi esiste.** La domanda risponde sempre la stessa frase, salvo gli errori dei
  dati; la pagina pubblica non usa la validazione al volo del CF né il controllo dell'indirizzo duplicato
  (decisione di Tid del 2026-12-08): un CF sbagliato lo dice il DB all'invio, sotto il campo.

Il BE trasporta: porta, azienda, freno, utility aperte, dati del soggetto, scadenza ed esito sono del DB
(`anagrafiche.fn_registra_iscrizione`, `fn_iscrizione_del_token`, `fn_conferma_iscrizione`,
`fn_utility_aperte_iscrizione`).

## Flusso

```text
1. La pagina /iscrizione della porta chiede il modulo        GET  …/iscrizione/modulo/
   e, mentre si scrive, comuni, CAP, vie                     GET  …/iscrizione/{comuni,codici-postali,stradario,stradario-generale}/
2. Invia la domanda                                          POST …/iscrizione/
   → sempre { message }; parte l'email col link <url della porta>/iscrizione/<token>
3. Il link apre /iscrizione/<token>: serve la password?      POST …/iscrizione/link/
4. Conferma                                                  POST …/iscrizione/conferma/
   → { esito: CONFERMATA | RICHIESTA | RIFIUTATA, message }
```

---

## 1. Il modulo della porta

```http
GET /api/v1/auth/iscrizione/modulo/
```

Ciò che la pagina propone, in una lettura sola (Q-BE-A-1 (a)).

```json
{
  "data": {
    "utilities": [{ "utility_id": 3, "codice": "ACQ", "descrizione": "Acqua" }],
    "nature": [{ "id": 12, "codice_interno": "PR", "descrizione": "Privato", "natura_soggetto": "PF", "...": "..." }],
    "default_tipo_soggetto_dettaglio_id": 12,
    "per_natura": {
      "12": {
        "tipi_indirizzo": [{ "tipo_indirizzo_id": 1, "codice_interno": "RES", "obbligatorio": true, "ammesso": true, "...": "..." }],
        "forme_giuridiche": []
      }
    },
    "stati": [{ "id": 1, "codice_iso2": "IT", "descrizione": "Italia", "...": "..." }],
    "province": [{ "id": 1, "sigla": "RM", "descrizione": "Roma", "...": "..." }]
  }
}
```

| Chiave | Da dove |
|---|---|
| `utilities` | `fn_utility_aperte_iscrizione` sull'azienda della porta. Vuoto = iscrizione chiusa; una sola = nessuna scelta |
| `nature`, `default_tipo_soggetto_dettaglio_id` | Le nature che il ruolo cliente `CL` ammette oggi, dal BB del DB `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (la matrice delle macro-tipologie e il privato; la stessa regola che le giudica alla domanda e quando il ruolo nasce; R-A-2, 2026-12-09, e D-R-32 di brief-db-reseller, 2026-12-20), nella forma delle righe del lookup `tipi-soggetto-dettaglio`; il default dal parametro `DEFAULT_TIPO_SOGGETTO_DETTAGLIO_CL` con la cascata dell'azienda della porta. Vuoto = il ruolo è vincolato e oggi non ammette nessuna natura: la pagina dice «iscrizione chiusa», come per le utility (decisione di Tid, 2026-12-09). ⚠️ Fino al 2026-12-09 l'elenco lo calcolava una query del BE sulla matrice, che con le righe tutte spente proponeva ogni natura |
| `per_natura[<id>].tipi_indirizzo` | I tipi di indirizzo proponibili per la natura, col loro `obbligatorio` (come `lookup/tipi-soggetto-dettaglio/<id>/indirizzi/`) |
| `per_natura[<id>].forme_giuridiche` | Le forme giuridiche ammesse per la natura (come `lookup/forme-giuridiche/?tipo_soggetto_dettaglio_id=`) |
| `stati`, `province` | Come `stati/lookup/` e `province/lookup/` |

## 2. Le ricerche geografiche del modulo

Le stesse letture dell'operatore, dalla porta. Envelope uguale all'endpoint autenticato corrispondente.

| Endpoint | Parametri | Come | Risposta |
|---|---|---|---|
| `GET …/iscrizione/comuni/` | `search`, `limit` (1-100, default 20), `offset` | `lookup/comuni/` | `{count, results}` |
| `GET …/iscrizione/codici-postali/` | `comune_id` **obbligatorio**, `limit` (1-200, default 200) | `codici-postali/?comune_id=` | `{count, results}` |
| `GET …/iscrizione/stradario/` | `comune_id`, `search`, `limit` (1-100, default 30) | `search/stradario/` | `{results}` |
| `GET …/iscrizione/stradario-generale/` | `search` **obbligatorio** (almeno 2 caratteri, lo impone la funzione DB: `E_ADMIN_VALIDAZIONE`, 400), `toponomastica_id`, `limit` (1-100, default 30) | `search/stradario-generale/` | `{results}` |

⛔ `comune_id` mancante sui codici postali è un 400 (`comune_id_invalid`): senza, la lettura non filtra.
Un `limit` fuori dai limiti è un 400, non un taglio muto.

## 3. La domanda

```http
POST /api/v1/auth/iscrizione/
```

```json
{
  "email": "mario.rossi@example.com",
  "tipo_soggetto_dettaglio_id": 12,
  "utility_id": 3,
  "stato_iso2": "IT",
  "codice_fiscale": "RSSMRA79C11H501X",
  "cognome": "Rossi", "nome": "Mario", "sesso": "M", "data_nascita": "1979-03-11",
  "indirizzi": [{ "tipo_indirizzo_id": 1, "comune_id": 5190, "...": "..." }]
}
```

- Obbligatori: `email` (al massimo 254 caratteri) e `tipo_soggetto_dettaglio_id`.
- Facoltativi, con i nomi della firma di `fn_registra_iscrizione` senza `p_`: `utility_id`, `stato_iso2`,
  `codice_fiscale`, `partita_iva`, `cognome`, `nome`, `sesso`, `data_nascita`, `comune_nascita_id`,
  `ragione_sociale`, `referente`, `forma_giuridica_id`, `id_prov_iscri_rea`, `iscrizione_rea`,
  `capitale_sociale`, `socio_unico`, `liquidazione`, `destinatario_fe`, `pec_fatturazione`, `codice_sdi`,
  `data_costituzione`, `indirizzi` (elenco di oggetti indirizzo). Assente = il default del verbo; `null` o
  vuoto = «non detto».
- Un'eccezione al nome: la provincia REA si manda come `id_prov_iscri_rea`, il nome dei dati societari (il
  form è lo stesso), e il repository la passa al verbo come `p_provincia_rea_id`, il nome della domanda
  (`anagrafiche.iscrizioni.provincia_rea_id`, brief-db-accessi-area-clienti §5.15.19).
- Una chiave fuori da questo elenco è un 400 `E_ANAG_VALIDAZIONE` che la nomina, prima del DB.

**Risposta (sempre 200, salvo gli errori dei dati):**

```json
{ "data": { "message": "Ti abbiamo scritto: apri il link che trovi nell'email per completare l'iscrizione." } }
```

Il token lo genera il BE (`TokenService.nuova_coppia()`), al DB va l'hash. L'email (template
`ISCRIZIONE_CONFERMA`, variabili `azienda`, `link` e `scadenza`) parte best-effort fuori dalla transazione: se non parte, la
domanda resta e il log dice `iscrizione.email_non_spedita`, senza l'indirizzo.
`azienda` è la ragione sociale dell'azienda della porta (`nome_azienda_nelle_email`, 2026-12-11).
`scadenza` è la data e ora del link resa dal verbo (`format_datetime`, ora locale), non una durata: la
decide il DB (Q-RA1-1, 2026-12-09).

## 4. Il link

```http
POST /api/v1/auth/iscrizione/link/
```

```json
{ "token": "…" }
```

Il token sta nel corpo, mai nel percorso: il percorso finisce nei log (2026-12-25).

```json
{ "data": { "valid": true, "requires_password": true } }
```

Non consuma il token. Un token che non vale (inventato, scaduto, già usato) è `E_TOKEN`. `valid` è sempre
`true` quando risponde 200: è la forma delle pagine dei link del FE (`AttivazioneVestePage`).

## 5. La conferma

```http
POST /api/v1/auth/iscrizione/conferma/
```

```json
{ "token": "…", "new_password": "…", "new_password_confirm": "…" }
```

La password serve solo se il link la chiede (l'email non ha ancora una credenziale) e si giudica **prima** del
verbo, con le regole di Django: una password rifiutata è un 400 e il link resta buono.

```json
{ "data": { "esito": "CONFERMATA", "message": "Iscrizione completata: accedi con la tua email." } }
```

| `esito` | Significato |
|---|---|
| `CONFERMATA` | La credenziale e il cliente ci sono: il soggetto nasce **da verificare** |
| `RICHIESTA` | La domanda passa all'azienda, che la decide |
| `RIFIUTATA` | L'accesso presso questa azienda non è disponibile |

## Errori

| Codice | HTTP | Quando |
|---|---|---|
| `E_PORTA_NON_TROVATA` | 404 | L'indirizzo della richiesta non è una porta accesa |
| `E_AUTH_CHIAMATA_NON_VALIDA` | 500 (`TECNICO`) | Il percorso della pagina (`X-Pagina-Percorso`) non comincia con `/`; sulla domanda, anche l'IP del client non ricavabile |
| `E_ANAG_VALIDAZIONE` | 400 | Corpo non valido, chiave estranea, email o natura mancanti |
| `E_VALIDATION_INPUT` | 400 | Parametro di query non valido (`comune_id`, `limit`), o `token` che non è testo |
| `E_ISCRIZIONE_CHIUSA`, `E_ISCRIZIONE_UTILITY_NON_APERTA` | dal DB | L'azienda non tiene aperta nessuna utility, o non quella scelta |
| `E_RUOLO_NATURA_NON_AMMESSA` | 400 (`DATO_ERRATO`) | La natura dichiarata non è fra quelle che il ruolo cliente ammette oggi, col campo `tipo_soggetto_dettaglio_id` (`error.fields`). La giudica il verbo anche se il soggetto c'è già: il rifiuto dipende solo da ciò che si è scritto (R-A-2) |
| `E_ISCRIZIONE_PASSWORD_NON_VALIDA` | 400 | La password non va (vuota, diversa dalla conferma, rifiutata dalle regole), col campo `new_password` (`error.fields`, la chiave del corpo). La giudica il backend prima del verbo: il link resta buono (R-A-3, 2026-12-09) |
| `E_ISCRIZIONE_PASSWORD_MANCANTE` | dal DB | Il cancello del verbo: la conferma creerebbe la credenziale e la password non è arrivata. Il DB nomina `password`, l'envelope `new_password` |
| `E_TOKEN` | dal DB | Il link non vale |
| I codici delle regole del soggetto | dal DB | I dati del soggetto, col campo (`error.fields`) sulla chiave della domanda: il luogo di nascita, che i guard chiamano `comune_id`, torna come `comune_nascita_id` |
| — | 429 | Throttle |
