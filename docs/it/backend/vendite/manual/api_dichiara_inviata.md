# API «Dichiara inviata» (Django)

> **Ultimo aggiornamento**: 1 gennaio 2027

## Scopo

L'operatore dichiara che **una fattura, o tutte quelle di un lotto, sono uscite dall'azienda** per una strada che il
programma non vede: l'invio allo SDI non ancora costruito, un'azienda che lo SDI non lo ha. Da lì il numero non si
libera più, il PDF può uscire, e il cliente legge la fattura nell'area clienti. Alimenta il pulsante «Dichiara inviata»
del `FatturaDrawer` e del drawer del lotto.

## Contesto

Il modello è nella guida [fatturazione](../../../guide/fatturazione.md), «I tentativi di invio»; le decisioni nel brief
[brief-area-clienti-fatture-e-saldi](../../../dev/work-in-progress/brief-area-clienti-fatture-e-saldi.md) (§10.4).

View: `ApiFatturaDichiaraInviata`, `ApiLottoDichiaraInviate` (`apps.vendite.api.views_dichiara_inviata`) → service
`DichiaraInviataService` → `DichiaraInviataRepository` (il verbo `vendite.fn_dichiara_fatture_inviate` e il check
`script.fn_check_fattura_dichiarabile_inviata`).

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

## Output

La fattura: `{fattura_id, fattura_sdi_id, tentativo_num}`, il tentativo SDI scritto.

Il lotto: `{lotto_id, fatture: [{fattura_id, fattura_sdi_id, tentativo_num}, …]}`.

## Regole

- ⭐ **Tutte o nessuna.** Il lotto passa al verbo tutte le sue fatture in una chiamata sola: una fattura rifiutata
  ferma l'intera dichiarazione, col suo codice, e niente è scritto. Vale anche per una fattura del lotto **già**
  dichiarata inviata.
- Il lotto fuori dal perimetro dell'operatore è 404 `E_LOTTO_NON_TROVATO`, controllato prima di leggerne le fatture.
- Un lotto senza fatture è un 400 `E_VENDITE_VALIDATION`: al verbo un elenco vuoto direbbe un chiamante rotto.
- Nessun controllo di stato nel backend: permesso, perimetro, lucchetti e motivi stanno nel verbo.

## Errori

| Status | Codici |
| --- | --- |
| 403 | senza l'azione `dichiara_fatture_inviate` |
| 404 | `E_FATTURA_NON_TROVATA` (fuori perimetro o inesistente), `E_LOTTO_NON_TROVATO` |
| 409 | `E_DICHIARA_INVIATA_SENZA_NUMERO`, `E_DICHIARA_INVIATA_IN_CORREZIONE`, `E_DICHIARA_INVIATA_GIA_INVIATA`, `E_DICHIARA_INVIATA_SCARTATA`, `E_DICHIARA_INVIATA_INVIO_IN_CORSO` |
| 400 | `E_VENDITE_VALIDATION`: il lotto non ha fatture |

## Test

- `apps/vendite/tests/api/test_dichiara_inviata_api.py`: passaggio al service, idempotenza, permesso;
- `apps/vendite/tests/db/test_dichiara_inviata_db.py`: dal service al database vero, la fattura e il lotto
  (`ZEROERP_TEST_DB_E2E=1`);
- le regole del verbo: il pgTAP `vendite/test-dichiara-fatture-inviate-v1`.

---
{% include-markdown "signature-core.md" %}
