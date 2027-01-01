# API — Il negozio dell'area clienti, lato operatore

## Scopo

Ciò che un **operatore** fa sul negozio dell'area clienti: cura la **vetrina** (quali articoli sono in vendita, in quali
categorie) e risponde alle **richieste di prezzo** dei clienti. Il lato del cliente è in
[api_negozio](../../portale/manual/api_negozio.md).

## Contesto

Rotte sotto `/api/v1/negozio/`, area funzionale `shop` («Negozio»), distinta dalle vendite: chi cura il negozio non per
questo emette ordini. Le regole stanno nei verbi del database, e le racconta la guida
[Il negozio dell'area clienti](/guide/negozio-area-clienti) (§3 la vetrina, §7 le richieste di prezzo, §10 chi può fare che
cosa).

⛔ Non `/api/v1/shop/`: quello è il namespace della porta shop. Nel frontend le pagine stanno sotto `/negozio/`, dominio
«Negozio» del menu.

⭐ **Una riga può essere di un'azienda oppure comune a tutte.** Le liste della vetrina tengono le righe delle aziende di chi
guarda e quelle comuni (`generale`, azienda vuota). Una riga comune la scrive il solo super admin: agli altri il verbo
risponde 403 `E_MODIFICA_RISERVATA_AMMINISTRATORE`.

## La vetrina

| Rotta | Che cosa fa | Chi |
| --- | --- | --- |
| `GET /api/v1/negozio/vetrina/` | gli articoli in vendita, lista `shop.articoli_vendibili` | livello di lettura sul negozio |
| `PUT /api/v1/negozio/vetrina/` | mette un articolo in vendita, o lo toglie, con omaggio e categorie | livello di scrittura sul negozio |
| `GET /api/v1/negozio/categorie/` | le categorie, lista `shop.categorie` | lettura |
| `POST /api/v1/negozio/categorie/` | crea una categoria | scrittura |
| `PUT /api/v1/negozio/categorie/{categoria_id}/` | codice, nome, ordine, acceso o spento | scrittura |
| `GET /api/v1/negozio/categorie/sceglibili/` | le categorie accese fra cui scegliere per una riga in vendita | lettura |

Le due liste prendono `search`, `limit`/`offset`, `order_by`/`order_dir`; la vetrina anche `vendibile`, le categorie
`attivo` (assente = tutte). Ogni riga della vetrina porta `categoria_ids`, gli id delle sue categorie, oltre ai nomi.

- ⭐ **«In vendita» è una PUT sulla coppia (articolo, azienda)**: scrive lo stato finale, la riga nasce o si aggiorna, e
  ripeterla non cambia niente. Corpo: `articolo_id`, `vendibile`, e facoltativi `omaggio`, `categoria_ids`.
  `categoria_ids` assente non tocca le categorie; una lista vuota le toglie tutte. ⚠️ `omaggio` no: assente vale «no», e
  toglie il segno a una riga che l'aveva. Chi riscrive una riga manda l'omaggio che ha.
- **Quali articoli si possono mettere in vendita** lo dice il picker di riga che c'è già,
  `GET /api/v1/catalogo/articoli/lookup/?documento=ARTICOLO_VENDIBILE&search=…`, senza `documento_id`: ogni articolo
  arriva col suo `motivo` (`null` = ammesso), prima gli ammessi. Ciò che non è merce resta in elenco col motivo
  `NATURA_NON_MERCE` (`shop.vetrina.articolo_reason.natura_non_merce`). Picker e PUT leggono la stessa check del DB, e
  non possono dire due cose diverse.
- **Per quale azienda si scrive.** `generale: true`: la riga comune a tutte. `emittente_soggetto_ruolo_id` nel corpo: la
  riga di quell'azienda, quando si riscrive una riga che c'è già. Altrimenti l'azienda su cui chi agisce sta lavorando:
  senza un'azienda scelta in alto è un 400 `E_EMITTENTE_NON_RISOLTO`.
- **Una categoria non si cancella: si spegne**, e spenta non compare più nel negozio. La sua azienda non si cambia.
  Spenta, resta sulle righe che la portano: `sceglibili/` non la propone, e chi riscrive una riga la rimanda in
  `categoria_ids` insieme a quelle scelte (il drawer lo fa da sé), perché l'insieme mandato sostituisce quello che c'era.
- `sceglibili/` prende `generale=true` (le sole categorie comuni: una riga comune non ne prende altre) oppure
  `emittente_soggetto_ruolo_id` (quelle dell'azienda e le comuni); senza, vale l'azienda su cui si sta lavorando.

## Le richieste di prezzo

⭐ Finché una richiesta è in attesa, il cliente **non può confermare** quel carrello.

| Rotta | Che cosa fa | Chi |
| --- | --- | --- |
| `GET /api/v1/negozio/richieste-prezzo/` | la coda, lista `shop.richieste_prezzo` | livello di lettura sul negozio |
| `POST /api/v1/negozio/richieste-prezzo/{riga_id}/rispondi/` | dà il prezzo: `prezzo`, `valido_fino` | azione `rispondi_prezzo_negozio` |
| `POST /api/v1/negozio/richieste-prezzo/{riga_id}/rifiuta/` | rifiuta: `motivo`, che il cliente legge | la stessa |
| `POST /api/v1/negozio/richieste-prezzo/{riga_id}/riparti-avviso/` | fa ripartire la mail di avviso rimasta fallita | la stessa |

⛔ Non `prezzo_override_manuale`: quella è il prezzo manuale sui documenti di vendita, e ha il tetto sull'area vendite.

La lista prende `search`, `limit`/`offset`, `order_by`/`order_dir` e `stato` (`IN_ATTESA`, `RISPOSTA`, `SCADUTA`,
`RIFIUTATA`, `PRONTA`, `NON_ORDINABILE`, `NON_VENDIBILE`; assente = tutte, fuori vocabolario 400). Porta solo le richieste dei
carrelli ancora **aperti**: esce quella di un carrello confermato, o di una riga tolta.

- ⭐ **Lo stato lo calcola il database**, ed è quello che legge il cliente: `PRONTA` è la richiesta che il listino nel
  frattempo ha superato.
- `prezzo` è per **una unità della riga**, senza IVA. Vale per quella richiesta e non entra nel listino.
- I motivi per cui un gesto è spento stanno nelle colonne `risposta_blocco_reason`, `rifiuto_blocco_reason` e
  `avviso_riparti_blocco_reason`, con la loro `_key`: sono le azioni 29 … 31 di `config.azioni_riga`.
- `avviso_stato` dice a che punto è la mail al cliente: la manda il processo `invia_conferme_negozio`.

«Fai ripartire la conferma per mail» di un ordine sta sull'ordine ([api_ordini](../../vendite/manual/api_ordini.md)), ma
chiede anche lei il livello di scrittura sul negozio.

## Errori

| Status | Codice | Campo |
| --- | --- | --- |
| 403 | `E_MODIFICA_RISERVATA_AMMINISTRATORE`: la riga o la categoria comune a tutte le aziende | |
| 403 | `E_SCOPE_EMITTENTE`: l'azienda non è fra quelle di chi agisce | |
| 400 | `E_SHOP_ARTICOLO_NON_MERCE`: l'articolo non c'è, o non è merce | `articolo_id` |
| 409 | `E_ARTICOLO_OBSOLETO`: l'articolo è ritirato, e la riga sarebbe nuova. La riga che c'era già si salva ancora | `articolo_id` |
| 400 | `E_SHOP_OMAGGIO_SOLO_AZIENDA`, `E_SHOP_CATEGORIA_ALTRA_AZIENDA` | |
| 404 | `E_SHOP_CATEGORIA_NON_TROVATA`: non c'è, o è di un'azienda che chi agisce non gestisce | `categoria_id`, `categoria_ids` |
| 400 | `E_VALIDATION_INPUT`: esiste già una categoria con quel codice nell'azienda | `codice` |
| 404 | `E_SHOP_RIGA_NON_TROVATA`: non c'è, è di un'altra azienda, o il carrello è confermato | |
| 409 | `E_SHOP_RICHIESTA_NON_APERTA`: già decisa, o superata dal listino | |
| 409 | `E_SHOP_AVVISO_NON_FALLITO` | |
| 400 | `E_SHOP_PREZZO_RISPOSTA_NON_VALIDO`: vuoto o non maggiore di zero | `prezzo` |
| 400 | `E_VALIDATION_INPUT`: oltre 999.999.999.999,999999 | `prezzo` |
| 400 | `E_SHOP_SCADENZA_NON_VALIDA`: vuota o passata | `valido_fino` |
| 400 | `E_SHOP_MOTIVO_OBBLIGATORIO` | `motivo` |

## Test

- `apps/shop/tests/db/test_vetrina_db.py` e `test_richieste_prezzo_db.py`: le rotte sul database vero
  (`ZEROERP_TEST_DB_E2E=1`);
- `apps/shop/tests/test_vetrina_service.py`: per quale azienda si scrive, senza database;
- `frontend/src/negozio/views/vetrina.spec.js` e `RichiestePrezzoView.spec.js`: le pagine;
- le regole: i pgTAP `shop/test-negozio-letture-e-prezzo-v1`, `shop/test-negozio-richieste-prezzo-v1`,
  `shop/test-negozio-liste-operatore-v1` e `shop/test-negozio-area-propria-v1`.

---
{% include-markdown "signature-core.md" %}
