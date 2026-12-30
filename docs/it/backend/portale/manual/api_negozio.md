# API — Il negozio dell'area clienti

## Scopo

Il lato HTTP del negozio come lo usa **il cliente**: scegliere per quale fornitura compra, sfogliare il catalogo coi
suoi prezzi, riempire il carrello, confermarlo e rileggere i propri ordini.

## Contesto

Dodici rotte sotto `/api/v1/portale/negozio/`, tutte su `PortaleAPIView`: JWT con una veste dell'area clienti. Le regole
del negozio (chi vede che cosa, il prezzo, gli stati di una riga, i motivi che fermano la conferma) stanno nel database
e le racconta la guida [Il negozio dell'area clienti](/guide/negozio-area-clienti): qui c'è solo come si chiamano.

🔴 **Il backend è sottile per obbligo.** Ogni rotta chiama una funzione `shop.fn_*` e ne rende la risposta. ⛔ Il backend
non chiama il risolutore del prezzo né quello dell'IVA dalla sessione del cliente: con la sua row level security il
listino non si vede, e un titolo IVA sparirebbe **senza errore**.

⭐ **Il cliente sta nell'indirizzo** (`clienti/{cliente_id}/…`), e il database lo controlla contro la veste a ogni
chiamata. Un cliente che non esiste e quello di un altro rispondono uguale: 404 `E_CLIENTE_NON_TROVATO`. Il negozio
chiuso è un 409 `E_SHOP_NEGOZIO_CHIUSO`. Le due letture degli ordini non prendono il cliente: rendono quelli di tutti i
clienti della veste, anche a negozio chiuso.

## Le letture

| Rotta | Funzione | Rende |
| --- | --- | --- |
| `GET /api/v1/portale/negozio/clienti/` | `shop.fn_clienti_negozio` | i clienti per cui il negozio è aperto. Zero righe non è un errore |
| `GET /api/v1/portale/negozio/clienti/{cliente_id}/categorie/` | `shop.fn_categorie` | le categorie con almeno un articolo in vista |
| `GET /api/v1/portale/negozio/clienti/{cliente_id}/articoli/` | `shop.fn_catalogo` | una pagina del catalogo |
| `GET /api/v1/portale/negozio/clienti/{cliente_id}/articoli/{articolo_id}/` | `shop.fn_articolo` | la scheda dell'articolo |
| `GET /api/v1/portale/negozio/clienti/{cliente_id}/indirizzi-consegna/` | `shop.fn_indirizzi_consegna` | gli indirizzi fra cui scegliere |
| `GET /api/v1/portale/negozio/clienti/{cliente_id}/carrello/` | `shop.fn_carrello` | il carrello aperto; senza carrello, la stessa forma vuota |
| `GET /api/v1/portale/negozio/ordini/` | `shop.fn_ordini` | una pagina degli ordini, dal più recente |
| `GET /api/v1/portale/negozio/ordini/{ordine_id}/` | `shop.fn_ordine` | il dettaglio di un ordine |

Gli elenchi hanno la forma `{count, results}`. Catalogo e ordini si paginano con `limit` e `offset`; il catalogo prende
anche `search` (contiene, su codice o descrizione) e `categoria_id`. ⛔ Nessun `order_by`: il prezzo si calcola sulle sole
righe della pagina, e ordinare per prezzo non è possibile.

⚠️ **I numeri arrivano in due forme.** Negli elenchi un importo è una stringa decimale (`"95.00"`), negli oggetti
composti (scheda, carrello, ordine) un numero JSON. Chi li mostra li formatta, non li confronta.

I campi, uno per uno, sono nella descrizione di ogni funzione, nella doc del database.

## I verbi

| Rotta | Funzione | Corpo |
| --- | --- | --- |
| `PUT /api/v1/portale/negozio/clienti/{cliente_id}/carrello/articoli/{articolo_id}/` | `shop.fn_carrello_metti` | `quantita`; `uom_id` facoltativo (assente: l'unità predefinita) |
| `PUT /api/v1/portale/negozio/clienti/{cliente_id}/carrello/consegna/` | `shop.fn_carrello_consegna` | `origine` (`RUOLO` o `SOGGETTO`) e `indirizzo_id`, presi da `indirizzi-consegna/` |
| `POST /api/v1/portale/negozio/clienti/{cliente_id}/carrello/righe/{riga_id}/chiedi-prezzo/` | `shop.fn_carrello_chiedi_prezzo` | nessuno |
| `POST /api/v1/portale/negozio/clienti/{cliente_id}/carrello/conferma/` | `shop.fn_carrello_conferma` | `carrello_id`, `versione`, `totale_visto` |

I primi tre rendono il carrello riletto, nella forma della sua lettura; la conferma rende l'ordine nato, nella forma del
dettaglio.

- ⭐ **Mettere un articolo è un PUT**: scrive la quantità **finale**, non un'aggiunta, e ripeterlo non cambia niente. La
  quantità zero toglie la riga, in qualunque stato sia.
- ⭐ **La conferma rimanda ciò che il cliente ha visto**: `versione` e `totale_visto` sono `versione` e
  `totale_con_iva` dell'ultima lettura mostrata a video. Se il contenuto è cambiato risponde 409
  `E_SHOP_CARRELLO_CAMBIATO`, se è cambiato un prezzo 409 `E_SHOP_TOTALE_CAMBIATO`: si rilegge il carrello e decide il
  cliente. ⛔ Non si riprova da soli coi valori nuovi.
- La conferma gira in modalità idempotente forte. Anche senza, un carrello già confermato rende lo stesso ordine.

## Il processo delle mail — `invia_conferme_negozio`

Due mail partono da sole: la conferma di un ordine, con la stampa allegata, e l'avviso che una richiesta di prezzo ha una
risposta o un rifiuto. Le prepara il command `invia_conferme_negozio`, svegliato ogni due minuti
(`zeroerp-conferme-negozio`), un'azienda alla volta con l'identità del suo utente tecnico.

```text
python manage.py invia_conferme_negozio [--limit 50]
```

1. `shop.fn_invio_lavoro` dice che cosa c'è da mandare: non c'è una coda.
2. Per una conferma serve la stampa: si usa l'ultima dell'ordine se si può ancora spedire, altrimenti se ne genera una.
3. La bozza nasce e si lega alla riga in una transazione; si conferma e si segna partita in un'altra. ⭐ Se il giro cade fra
   le due, quello dopo riparte dalla stessa bozza: il cliente riceve una mail sola.
4. ⛔ **Il processo non spedisce**: conferma la bozza, e la spedisce `send_pending_emails` passato il tempo riservato
   (`email_invio_attesa_minuti`).

Un errore resta della sua mail: conta un tentativo, con la frase che l'operatore legge, e dopo `SHOP_INVIO_MAX_TENTATIVI`
la mail è «fallita». Senza un contatto predefinito con un indirizzo non si stampa niente. La **corsa** chiude rossa solo
per un'azienda il cui giro non è partito, o che non ha un utente tecnico.

I testi sono i template `NEGOZIO_CONFERMA_ORDINE`, `NEGOZIO_PREZZO_RISPOSTA` e `NEGOZIO_PREZZO_RIFIUTO`.

## Errori

I codici li solleva il database, e lo status segue la loro classe. Il backend rifiuta da sé solo un corpo che non ha la
forma giusta, o una quantità che la riga non può contenere (oltre 999.999.999.999,999999): 400 `E_VALIDATION_INPUT`, col campo.

| Status | Codici |
| --- | --- |
| 404 | `E_CLIENTE_NON_TROVATO`, `E_SHOP_ARTICOLO_NON_TROVATO`, `E_SHOP_RIGA_NON_TROVATA`, `E_SHOP_CARRELLO_NON_TROVATO`, `E_ORD_NOT_FOUND` |
| 400 | `E_SHOP_UOM_NON_AMMESSA`, `E_SHOP_INDIRIZZO_NON_AMMESSO`, e le regole della quantità (`E_QTA_…`) |
| 409 | `E_SHOP_NEGOZIO_CHIUSO`, `E_SHOP_RIGA_FERMA`, `E_SHOP_PREZZO_NON_RICHIEDIBILE`, i due della conferma qui sopra, e i motivi che il carrello elenca già in `motivi` |

## Che cosa manca

**Le immagini.** Scheda, catalogo e carrello rendono `immagine_id`, ma nessuna rotta serve ancora il file: il cliente
non legge `catalogo.articoli_immagini`, e nessuna funzione del negozio gli dà la chiave del file.

## Test

- `apps/portale/tests/api/test_negozio_views.py`: la porta, i parametri, i corpi, senza database;
- `apps/portale/tests/db/test_negozio_db.py`: le rotte sul database vero, dal catalogo all'ordine
  (`ZEROERP_TEST_DB_E2E=1`);
- `apps/portale/tests/db/test_negozio_invio_db.py` e `tests/management/test_invia_conferme_negozio.py`: il processo delle
  mail, con la stampa vera, e il suo command;
- le regole del negozio: i pgTAP `shop/test-negozio-*`.

---
{% include-markdown "signature-core.md" %}
