# API «Dichiara inviata» (Django)

> **Ultimo aggiornamento**: 2 gennaio 2027

## Scopo

L'operatore dichiara che **una fattura, o le fatture di un lotto, sono uscite dall'azienda** per una strada che il
programma non vede: l'invio allo SDI non ancora costruito, un'azienda che lo SDI non lo ha. Da lì il numero non si
libera più, il PDF può uscire, e il cliente legge la fattura nell'area clienti. Alimenta il pulsante «Dichiara inviata»
del `FatturaDrawer` e del drawer del lotto.

## Contesto

Il modello è nella guida [fatturazione](../../../guide/fatturazione.md), «I tentativi di invio»; le decisioni nel brief
[brief-area-clienti-fatture-e-saldi](../../../dev/work-done/2027/brief-area-clienti-fatture-e-saldi.md) (§10.4 la
fattura, §10.8 il lotto).

View: `ApiFatturaDichiaraInviata`, `ApiLottoDichiaraInviate` (`apps.vendite.api.views_dichiara_inviata`) → service
`DichiaraInviataService` → `DichiaraInviataRepository`: per la fattura il verbo `vendite.fn_dichiara_fatture_inviate`
e il check `script.fn_check_fattura_dichiarabile_inviata`; per il lotto il verbo `vendite.fn_dichiara_lotto_inviato`,
che sceglie lui le fatture.

⛔ **Non si torna indietro.** Una dichiarazione sbagliata si chiude con una nota di credito: l'interfaccia chiede
conferma prima di chiamare.

## Input

| Rotta | Corpo |
| --- | --- |
| `POST /api/v1/vendite/fatture/<fattura_id>/dichiara-inviata/` | vuoto |
| `POST /api/v1/vendite/lotti/<lotto_id>/dichiara-inviate/` | vuoto |

- Header: `Authorization: Bearer <access_token>` e `Idempotency-Key`, obbligatoria su tutte e due.
- Permesso: l'azione `dichiara_fatture_inviate` (area fatturazione, pericolosa). Il seed non la dà a nessun profilo. La
  chiede la rotta, e di nuovo il verbo.

**Se la fattura si può dichiarare** lo dice il [dettaglio della fattura](api_fattura_dettaglio.md), nella chiave
`dichiara_inviata`: `motivi` è l'elenco di ciò che la ferma, vuoto se si può. Ogni motivo porta `codice`, `reason` e
`reason_key` (`vendite.fatture.dichiara_inviata_reason.` + `fattura_non_trovata`, `fattura_senza_numero`,
`fattura_in_correzione`, `fattura_gia_inviata`, `fattura_scartata`, `invio_in_corso`). È la stessa funzione con cui il
verbo rifiuta.

**Se il lotto si può dichiarare** lo dice il dettaglio del lotto, nella capability
(`capabilities.available_actions`, da `script.fn_available_actions_lotto`): l'azione `dichiara_inviate` c'è solo per chi
ha il permesso, con `enabled` e `reasons`. I motivi sono quelli di `script.fn_check_lotto_dichiarabile_inviato`, la
stessa check con cui il verbo rifiuta: il motivo di una fattura com'è (le chiavi qui sopra), oppure
`vendite.lotti.azione_reason.niente_da_dichiarare_inviato`.

## Output

La fattura: `{fattura_id, fattura_sdi_id, tentativo_num}`, il tentativo SDI scritto.

Il lotto: `{lotto_id, fatture: [{fattura_id, fattura_sdi_id, tentativo_num}, …]}`. `fatture` porta le sole fatture
**dichiarate ora**: quelle già inviate non ci sono, e possono essere meno di quelle del lotto.

## Regole

- ⭐ **Tutte o nessuna.** Una fattura rifiutata ferma l'intera dichiarazione, col suo codice, e niente è scritto.
- ⭐ **Sul lotto le fatture le sceglie il database.** Il verbo dichiara quelle che si possono ancora dichiarare e
  **salta quelle già inviate**: un lotto di cui si è già dichiarata una fattura si dichiara lo stesso. Ogni altro motivo
  di una fattura (senza numero, in correzione, scartata, invio in corso) ferma tutto. Il backend non legge l'elenco
  delle fatture e non lo passa.
- Il lotto in cui non resta niente da dichiarare, perché è vuoto o le sue fatture sono già tutte inviate, è un 409
  `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO`.
- Il lotto che non c'è e quello fuori dal perimetro dell'operatore rispondono uguale, 404 `E_LOTTO_NON_TROVATO`: lo
  dice il verbo. Il solo lotto `0`, che la rotta lascia passare, lo dice il service con lo stesso codice: al verbo
  sarebbe una chiamata non valida, cioè un errore tecnico.
- Nessun controllo di stato nel backend: permesso, perimetro, lucchetti e motivi stanno nel verbo.

## Errori

| Status | Codici |
| --- | --- |
| 403 | senza l'azione `dichiara_fatture_inviate` |
| 404 | `E_FATTURA_NON_TROVATA` (fuori perimetro o inesistente), `E_LOTTO_NON_TROVATO` |
| 409 | `E_DICHIARA_INVIATA_SENZA_NUMERO`, `E_DICHIARA_INVIATA_IN_CORREZIONE`, `E_DICHIARA_INVIATA_GIA_INVIATA` (solo sulla fattura: il lotto la salta), `E_DICHIARA_INVIATA_SCARTATA`, `E_DICHIARA_INVIATA_INVIO_IN_CORSO`, `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO` (solo sul lotto) |

## Test

- `apps/vendite/tests/api/test_dichiara_inviata_api.py`: passaggio al service, idempotenza, permesso;
- `apps/vendite/tests/db/test_dichiara_inviata_db.py`: dal service al database vero, la fattura e il lotto (il motivo
  che ferma, le già inviate saltate, il lotto vuoto e quello che non c'è), e l'azione nella capability del lotto
  (`ZEROERP_TEST_DB_E2E=1`);
- le regole dei verbi: i pgTAP `vendite/test-dichiara-fatture-inviate-v1` e `vendite/test-dichiara-lotto-inviato-v1`.

---
{% include-markdown "signature-core.md" %}
