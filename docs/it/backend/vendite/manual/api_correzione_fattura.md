# API correzione di una fattura numerata (Django)

> **Ultimo aggiornamento**: 26 dicembre 2026

## Scopo

Correggere **una fattura già numerata tenendo numero e data**, in due momenti: «apri» la svuota e la riporta in bozza,
poi una persona corregge il documento di origine, e «chiudi» la rigenera. Alimenta le azioni «Correggi» e «Chiudi
correzione» del `FatturaDrawer`.

## Contesto

Il modello è nella guida [fatturazione](../../../guide/fatturazione.md); le decisioni nel brief
[brief-db-be-correzione-fattura-numerata](../../../dev/work-in-progress/brief-db-be-correzione-fattura-numerata.md).

View: `ApiFatturaCorrezioneApri`, `ApiFatturaCorrezioneChiudi` (`apps.vendite.api.views_correzione_fattura`) → service
`CorrezioneFatturaService` → `CorrezioniFattureRepository` (i verbi del database) e `VenditePipelineRepository` (i passi
della pipeline per una fattura sola).

## Input

| Rotta | Corpo |
| --- | --- |
| `POST /api/v1/vendite/fatture/<fattura_id>/correzione/apri/` | `{"motivo": "…"}`, obbligatorio |
| `POST /api/v1/vendite/fatture/<fattura_id>/correzione/chiudi/` | vuoto |

- Header: `Authorization: Bearer <access_token>` e `Idempotency-Key`, obbligatoria su tutte e due.
- Permesso: l'azione `correggi_fattura_numerata`. Il seed non la dà a nessun profilo.

**Se si può aprire** lo dice il [dettaglio della fattura](api_fattura_dettaglio.md), nella chiave `correzione`: `aperta`
(id, lotto, motivo, data, utente, oppure `null`) e `motivi`, la risposta di `script.fn_check_fattura_correggibile`.

## Output

- `200`, apri: `{"data": {"correzione_id": 3, "fattura_id": 7}}`
- `200`, chiudi:

```json
{
  "data": {
    "correzione_id": 3, "fattura_id": 7, "stato_doc_fiscale_id": 8, "fattura_sdi_id": null,
    "attivita": 4, "righe_scoperte": 0, "stampa_accodata": true
  }
}
```

`fattura_sdi_id` è il tentativo nuovo, solo se il lotto è INVIATA. `righe_scoperte` conta le righe che il plafond non ha
coperto per intero: la parte scoperta è passata all'IVA ordinaria.

- `400`: `E_CORREZIONE_MOTIVO_OBBLIGATORIO` (motivo assente o di soli spazi), `E_VENDITE_VALIDATION` (motivo che non è una
  stringa), `E_IDEMPOTENCY_KEY_REQUIRED`
- `403`: senza l'azione
- `404`: `E_FATTURA_NON_TROVATA`, inesistente **oppure fuori perimetro**
- `409`, apri: gli altri `E_CORREZIONE_*` della check, `E_FATTURE_LEGAMI_FERMANO`. Con più motivi si solleva il primo
  dell'elenco `motivi`
- `409`, chiudi: `E_CORREZIONE_NON_APERTA`, `E_CORREZIONE_ATTIVITA_NON_PRONTE`, `E_CORREZIONE_TESTATA_DIVERSA`,
  `E_CORREZIONE_DOCUMENTO_INCOERENTE`, `E_FATTURA_SENZA_RIGHE`, e i rifiuti dei passi della pipeline
- `500`, chiudi: `E_PIPELINE_NOT_FOUND`, lo step EMESSA del lotto non è configurato

## Regole

- **Una successiva la chiude**: se il cliente ha già una fattura numerata successiva nello stesso registro,
  `E_CORREZIONE_ESISTE_SUCCESSIVA`, e si fa una nota di credito. La sola eccezione è la scartata dallo SDI non ancora
  rispedita. Anche una nota di credito numerata è una successiva: una fattura rettificata porta questo motivo, oltre a
  `E_FATTURE_LEGAMI_FERMANO`.
- **Finché è aperta ferma la numerazione** delle altre fatture del cliente nello stesso registro:
  `E_FATTURA_CLIENTE_DA_RISOLVERE` ([fatturazione](api_fatturazione.md)).
- **La chiusura è la pipeline di una fattura sola**, in una transazione: attività riprese, righe, indirizzi e
  intestazione, EMESSA, fondi, riepilogo e totali, rate, plafond, controlli e stato del lotto, stampa in coda. Se un passo
  si ferma, la correzione resta aperta. ⚠️ Un passo nuovo in uno step della pipeline che scrive sulla fattura va aggiunto
  anche in `CorrezioneFatturaService.chiudi`.
- ⛔ **La testata non si cerca per chiave**: le righe vanno sulla fattura data (`rigenera_righe_fattura`).
- I fondi si applicano solo se lo fa lo step EMESSA di quel lotto, coi suoi parametri. Uno step senza configurazione ferma
  la chiusura (`E_PIPELINE_NOT_FOUND`), come nel giro del lotto.
- **Una fattura in correzione non si stampa**: `FatturaDocumentContextBuilder` rifiuta con `E_CORREZIONE_GIA_APERTA`
  (409), a richiesta, in anteprima e dalla coda. Il controllo viene dopo le letture. La ristampa fedele di un PDF già uscito resta ammessa.
- **Una stampa cominciata prima non si salva**: chi stampa legge la versione del documento prima del resto, e il database
  la ricontrolla al salvataggio. Se la correzione si è aperta e chiusa nel mezzo, `E_DOCUMENTI_SORGENTE_CAMBIATA` (409).
  L'apertura toglie anche la riga già presa dalla coda: il worker la conta come `ritirate` e prosegue.
- La lista delle fatture e quella del lotto portano `in_correzione`.
