# API — Le fatture dell'area clienti

> **Ultimo aggiornamento**: 1 gennaio 2027

## Scopo

Il lato HTTP della pagina «Fatture» come la usa **il cliente**: leggere quanto gli resta da pagare e quanto è scaduto,
scorrere le sue fatture, aprirne il dettaglio (rate, pagamenti ricevuti, importi), scaricare il PDF e chiedere di
riceverlo per mail. Non si paga da qui.

## Contesto

Le rotte stanno sotto `/api/v1/portale/fatture/`, tutte su `PortaleAPIView`: JWT con una veste dell'area clienti. Non
sono del negozio: la pagina serve anche a chi non lo ha, e nessuna rotta chiede il negozio aperto.

View: `apps.portale.api.views_fatture` → `FattureService` → `FattureRepository`, una chiamata per funzione `shop.fn_*`.
Le decisioni sono nel brief
[brief-area-clienti-fatture-e-saldi](../../../dev/work-in-progress/brief-area-clienti-fatture-e-saldi.md) (§10.6, il
contratto campo per campo).

🔴 **Il backend è sottile per obbligo.** Quali fatture il cliente legge, i residui, lo scaduto, lo stato del pagamento e
i motivi che spengono un pulsante li decide il database. ⛔ Qui non si somma e non si confrontano date.

⭐ **Il cliente non sta nell'indirizzo.** Le fatture sono di tutti i clienti della veste, e il database la legge dalla
sessione: nessuna funzione prende il cliente come argomento.

⭐ **Il cliente legge una fattura da quando è inviata**, cioè uscita dall'azienda. La fattura di un altro, quella non
ancora inviata e quella che non esiste rispondono allo stesso modo: **assenti** dall'elenco e dai totali, 404
`E_FATTURA_NON_TROVATA` su dettaglio, PDF e mail. ⛔ Mai un 403: direbbe che lì c'è qualcosa.

## Le rotte

| Rotta | Funzione | Rende |
| --- | --- | --- |
| `GET /api/v1/portale/fatture/totali/` | `shop.fn_fatture_totali` | `alla_data` e `valute[]`: per valuta `da_pagare`, `scaduto`, `a_credito` |
| `GET /api/v1/portale/fatture/` | `shop.fn_fatture` | una pagina dell'elenco, dalla più recente: `{count, results}` |
| `GET /api/v1/portale/fatture/{fattura_id}/` | `shop.fn_fattura` | la fattura col dettaglio: le chiavi dell'elenco più `rate[]`, `pagamenti[]`, `altri_regolamenti[]`, `riepilogo_iva[]`, `imponibile`, `imposta`, `totale_documento` |
| `GET /api/v1/portale/fatture/{fattura_id}/pdf/` | `shop.fn_fattura_pdf` | il PDF, da scaricare |
| `POST /api/v1/portale/fatture/{fattura_id}/chiedi-mail/` | `shop.fn_fattura_chiedi_mail` | `fattura_id` e i quattro campi `mail_*`, già aggiornati |

I campi, uno per uno, sono nella descrizione di ogni funzione, nella doc del database.

### L'elenco

| Parametro | Che cosa fa |
| --- | --- |
| `filtro` | `TUTTE` (anche senza il parametro), `DA_PAGARE` (residuo da pagare), `SCADUTE` (scaduto maggiore di zero). Maiuscole e minuscole valgono uguale |
| `data_da`, `data_a` | il periodo sulla data della fattura, estremi compresi, in formato `YYYY-MM-DD` |
| `limit`, `offset` | la finestra, come in ogni lista |

- `count` segue i filtri, e lo conta il database: vale anche per una pagina oltre l'ultima.
- Un `filtro` fuori dal vocabolario è un 400 `E_VALIDATION_INPUT`, rifiutato **prima** della lettura e senza `fields`:
  è un parametro di query, non un campo di un form.
- Senza una veste cliente le letture rendono vuoto, non un errore.

### I totali

Una voce per valuta che ha qualcosa da pagare o un credito. `valute` vuoto: «niente da pagare». Un credito non scala
`da_pagare`: sono due numeri. `alla_data` è il giorno a cui valgono i numeri, da mostrare accanto al totale.

### Il PDF e la mail

- ⛔ **La rotta del PDF non produce la stampa.** Se non c'è risponde 409 `E_SHOP_PDF_NON_DISPONIBILE`; elenco e
  dettaglio lo dicono prima, con `pdf_disponibile` e `pdf_motivo_key`.
- La richiesta della mail **registra** la richiesta: la mail la prepara il processo `invia_conferme_negozio`, al giro
  dopo ([il processo delle mail](api_negozio.md)), e allega la stessa stampa che il cliente scaricherebbe.
- Elenco e dettaglio dicono se si può chiedere: `mail_richiedibile`, e se no `mail_motivo_key`
  (`portale.fatture.mail_reason.senza_pdf`, `.senza_contatto`, `.gia_richiesta`). Lo stato dell'ultima richiesta è in
  `mail_stato` (`NESSUNA`, `IN_CORSO`, `INVIATA`, `FALLITA`) e `mail_data`. L'indirizzo non esce mai.
- La `POST` vuole l'`Idempotency-Key`, come ogni scrittura.

## La cache

⭐ **Nessuna risposta dell'area clienti resta nella cache del browser.** `PortaleAPIView` mette
`Cache-Control: private, no-store` su ogni risposta che non dichiara una cache sua: portano documenti del cliente, e il
computer può non essere suo. La regola vale per tutte le rotte sotto `/api/v1/portale/`, non solo per queste. Fanno
eccezione le immagini, che dichiarano `private, no-cache` con l'`ETag`.

## Errori

I codici li solleva il database, e lo status segue la loro classe.

| Status | Codici |
| --- | --- |
| 404 | `E_FATTURA_NON_TROVATA`: di un altro, non inviata, inesistente |
| 400 | `E_VALIDATION_INPUT`: un filtro fuori vocabolario, una data che non è una data, la finestra |
| 409 | `E_SHOP_PDF_NON_DISPONIBILE`, `E_PORTALE_MAIL_SENZA_PDF`, `E_PORTALE_MAIL_SENZA_CONTATTO`, `E_PORTALE_MAIL_GIA_RICHIESTA` |

## Test

- `apps/portale/tests/api/test_fatture_views.py`: la porta, i parametri, la forma dell'elenco, la cache, senza database;
- `apps/portale/tests/db/test_fatture_db.py`: le rotte sul database vero, con fatture costruite; ciò che non è del
  cliente risponde 404 e mai 403; il PDF con uno storage temporaneo e la richiesta della mail
  (`ZEROERP_TEST_DB_E2E=1`);
- le regole (residui, scaduto, stato del pagamento, i rifiuti della mail): i pgTAP
  `shop/test-area-clienti-fatture-v1` e `shop/test-area-clienti-fattura-mail-v1`.

---
{% include-markdown "signature-core.md" %}
