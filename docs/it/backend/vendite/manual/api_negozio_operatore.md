# API — Il negozio dell'area clienti, lato operatore

## Scopo

Ciò che un **operatore** fa sul negozio dell'area clienti. Oggi: le **richieste di prezzo**, cioè rispondere al cliente che
dal carrello ha chiesto quanto costa un articolo senza prezzo. Il lato del cliente è in
[api_negozio](../../portale/manual/api_negozio.md).

## Contesto

Rotte sotto `/api/v1/vendite/negozio/`, area funzionale `vendite`: il permesso sul negozio è quello delle vendite. Come
funziona una richiesta lo racconta la guida [Il negozio dell'area clienti](/guide/negozio-area-clienti) §7; le regole stanno
nei verbi del database.

⭐ Finché una richiesta è in attesa, il cliente **non può confermare** quel carrello.

## Le richieste di prezzo

| Rotta | Che cosa fa | Chi |
| --- | --- | --- |
| `GET /api/v1/vendite/negozio/richieste-prezzo/` | la coda, lista `shop.richieste_prezzo` | livello di lettura sulle vendite |
| `POST /api/v1/vendite/negozio/richieste-prezzo/{riga_id}/rispondi/` | dà il prezzo: `prezzo`, `valido_fino` | azione `prezzo_override_manuale` |
| `POST /api/v1/vendite/negozio/richieste-prezzo/{riga_id}/rifiuta/` | rifiuta: `motivo`, che il cliente legge | la stessa |
| `POST /api/v1/vendite/negozio/richieste-prezzo/{riga_id}/riparti-avviso/` | fa ripartire la mail di avviso rimasta fallita | la stessa |

La lista prende `search`, `limit`/`offset`, `order_by`/`order_dir` e `stato` (`IN_ATTESA`, `RISPOSTA`, `SCADUTA`,
`RIFIUTATA`, `PRONTA`, `NON_ORDINABILE`, `NON_VENDIBILE`; assente = tutte, fuori vocabolario 400). Porta solo le richieste dei
carrelli ancora **aperti**: esce quella di un carrello confermato, o di una riga tolta.

- ⭐ **Lo stato lo calcola il database**, ed è quello che legge il cliente: `PRONTA` è la richiesta che il listino nel
  frattempo ha superato.
- `prezzo` è per **una unità della riga**, senza IVA. Vale per quella richiesta e non entra nel listino.
- I motivi per cui un gesto è spento stanno nelle colonne `risposta_blocco_reason`, `rifiuto_blocco_reason` e
  `avviso_riparti_blocco_reason`, con la loro `_key`: sono le azioni 29 … 31 di `config.azioni_riga`.
- `avviso_stato` dice a che punto è la mail al cliente: la manda il processo `invia_conferme_negozio`.

## Errori

| Status | Codice | Campo |
| --- | --- | --- |
| 404 | `E_SHOP_RIGA_NON_TROVATA`: non c'è, è di un'altra azienda, o il carrello è confermato | |
| 409 | `E_SHOP_RICHIESTA_NON_APERTA`: già decisa, o superata dal listino | |
| 409 | `E_SHOP_AVVISO_NON_FALLITO` | |
| 400 | `E_SHOP_PREZZO_RISPOSTA_NON_VALIDO`: vuoto o non maggiore di zero | `prezzo` |
| 400 | `E_VALIDATION_INPUT`: oltre 999.999.999.999,999999 | `prezzo` |
| 400 | `E_SHOP_SCADENZA_NON_VALIDA`: vuota o passata | `valido_fino` |
| 400 | `E_SHOP_MOTIVO_OBBLIGATORIO` | `motivo` |

## Test

- `apps/vendite/tests/db/test_negozio_richieste_prezzo_db.py`: le rotte sul database vero (`ZEROERP_TEST_DB_E2E=1`);
- `frontend/src/vendite/views/NegozioRichiestePrezzoView.spec.js`: la pagina;
- le regole: i pgTAP `shop/test-negozio-richieste-prezzo-v1` e `shop/test-negozio-liste-operatore-v1`.

---
{% include-markdown "signature-core.md" %}
