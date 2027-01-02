## 📘 Documentazione Concettuale – Tabella `vendite.ordini`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe dell'ordine
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — che cosa dell'ordine è già in bolla
> * [vendite.ordini_indirizzi](/dbzero/vendite/tabelle/ordini_indirizzi) — consegna e fatturazione
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — il vocabolario degli stati
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — i passaggi ammessi, e il permesso che chiedono
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_lista](/dbzero/vendite/views/vw_ordini_lista) — la lista configurabile, con la provenienza leggibile
> * [vendite.vw_ordini_vendita_azioni](/dbzero/vendite/views/vw_ordini_vendita_azioni) — l'azione «conferma la vendita»
> * [vendite.vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine) — spedito, reso, fatturato e residuo per riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_ordine](/dbzero/vendite/funzioni/fn_cambia_stato_ordine) — il verbo di stato dell'operatore
> * [vendite.fn_annulla_ordine](/dbzero/vendite/funzioni/fn_annulla_ordine) — il verbo d'annullo, con la conferma dei legami
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato che viene dalle bolle
> * [vendite.fn_ordine_conferma_vendita](/dbzero/vendite/funzioni/fn_ordine_conferma_vendita) — la vendita confermata a un cliente sospeso
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — che cosa ferma un passaggio
> * [vendite.trgfn_ordini_gen_numero](/dbzero/vendite/funzioni/trgfn_ordini_gen_numero) — il numero, alla nascita
> * [vendite.trgfn_ordini_normalize](/dbzero/vendite/funzioni/trgfn_ordini_normalize) — ciò che l'ordine prende dal billing account
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — che cosa si ferma dopo la bozza
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — si cancella solo la bozza vuota
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della provenienza
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine, dalla bozza all'evasione
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — le regole comuni a tutti i documenti
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — canali e vesti di chi accede

---

### 🎯 Scopo Principale

La testata dell'ordine di vendita: l'impegno a consegnare e fatturare a un cliente certe merci, a certe condizioni. Dice a chi, chi vende, da quale documento nasce, come si paga, quando si fattura e a che punto è.

Sta fra la proposta (preventivo, offerta) e ciò che la esegue: la bolla, che consegna, e la commessa, che porta in fattura. Le righe stanno in `vendite.ordini_righe`.

---

### Il cliente: uno, e per sempre

Il cliente è il **billing account**, e c'è sempre. Il ruolo del soggetto e la **utility** sono copie di ciò che il billing account dice, obbligatorie anche loro: se chi crea l'ordine non le scrive le
mette il database, se sono diverse l'ordine è rifiutato (`E_DOC_CLIENTE_DIVERSO_DA_BA`).

⭐ **Cambiare cliente è fare un altro ordine.** Billing account e ruolo non si cambiano dopo la creazione, nemmeno in bozza (`E_ORD_CLIENTE_IMMUTABILE`). Il blocco è del database e vale per ogni strada; per una
manutenzione straordinaria esiste lo sblocco esplicito dei lucchetti di colonna.

L'**agente** che ha venduto è facoltativo: serve a provvigioni e statistiche.

---

### Da quale documento nasce

L'ordine dice il documento da cui nasce con le colonne del modello della provenienza: il tipo (`sorgente_tipo_id`) e la chiave, in una sola fra `sorgente_id` e `sorgente_uid`
(`chk_ordini_sorgente_forma`). L'ordine creato a mano le ha tutte vuote. La provenienza è il documento intero, non una sua riga.

* **Il preventivo** può dare **più ordini**: riordini, consegne in momenti diversi.
* **L'offerta** ne dà al più **uno vivo** (`uq_ordini_v_sorgente_offerta`). Un ordine annullato conserva la provenienza e non consuma l'offerta, che può generarne un altro.
* **Il carrello del negozio** dà l'ordine che il cliente conferma da sé.

Il documento d'origine deve esistere ed essere visibile a chi scrive, e finché un ordine lo cita non si cancella. La provenienza la scrivono i verbi che generano l'ordine.

Le colonne `sorgente_*` non parlano di importazioni da altri sistemi: per quello c'è l'`uid`, unico.

---

### Il canale

`canale_origine` dice da dove l'ordine è stato creato: `ADMIN` (un operatore, il valore di nascita), `PORTALE`, `SHOP` (il negozio). Non si cambia dopo (`E_CANALE_ORIGINE_IMMUTABILE`).

Non decide chi vede l'ordine: il cliente vede i suoi da qualunque canale vengano.

---

### Il ciclo dell'ordine

```text
DRAFT → CONFERMATO ⇄ PARZIALMENTE_EVASO ⇄ EVASO
  └─────────┴──→ ANNULLATO
```

Fra confermato ed evaso si passa anche direttamente, nei due versi.

* **Lo stato non si scrive a mano.** L'ordine nasce nello stato iniziale del vocabolario e cambia stato solo attraverso la porta (`E_DOC_STATO_SOLO_DAL_VERBO`).
* **Confermare e annullare** li chiede l'operatore, dai verbi dell'ordine. La conferma dal negozio la scrive il verbo del carrello. Confermare è **emettere** l'ordine.
* **L'evasione** la scrive il database dai legami con le bolle: «evaso» vuol dire che la merce è in bolla. L'invio in commessa non cambia lo stato.
* **I passaggi sono righe di configurazione**, col permesso che chiedono. Quelli che non ci sono, o sono spenti, sono rifiutati (`E_ORDINE_TRANSIZIONE_NON_AMMESSA`).

`is_abortito_snapshot` ripete sulla riga se lo stato è di annullo, e la tiene il database: serve al vincolo «un solo ordine vivo per offerta».

---

### Il numero

L'ordine **nasce numerato**, in bozza: il numero viene dal registro dell'azienda, con il suo anno e la sua serie. Una bozza scartata lascia un buco nella progressione, ed è accettato.

Registro, anno, serie, numero e progressivo sono una cosa sola, la chiave del documento: si scrivono insieme, e non si cambiano nemmeno in bozza (`E_CODICE_NON_MODIFICABILE`). Il numero è unico per
registro, anno e serie. Il progressivo è il numero nudo del contatore, e c'è solo se il numero viene dal registro.

---

### La vendita confermata

A un cliente sospeso la merce parte solo se un operatore ha confermato la vendita. Il segno sta qui, in `vendita_confermata_at` e `vendita_confermata_da_auth_user_id`: quando e chi, tutti e due o nessuno
(`chk_ordini_vendita_confermata_intera`).

Ferma le **bolle** dell'ordine, non l'ordine: l'ordine si conferma e va avanti. Non c'entra con lo stato `CONFERMATO`. Lo scrive
[vendite.fn_ordine_conferma_vendita](/dbzero/vendite/funzioni/fn_ordine_conferma_vendita).

---

### Che cosa si cambia dopo la bozza

* **Fermi** appena l'ordine esce dalla bozza: data, valuta e cambio, utility, azienda che emette, modalità e termine di pagamento, agente, momento della fatturazione, documento d'origine.
* **`meta`** resta aperto finché l'ordine è vivo; annullato, l'ordine è chiuso (`E_DOC_CHIUSO`).
* **La corsia di fatturazione** resta aperta finché nessuna commessa viva ha righe dell'ordine.

In bozza la data dell'ordine non si sposta dopo una consegna già scritta su una riga (`E_DOC_DATA_OLTRE_CONSEGNA_RIGHE`).

---

### ⛔ Si cancella solo la bozza vuota

Un ordine si cancella nello stato in cui nasce e senza righe attive (`E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`). Altrimenti si annulla.

Alla modifica e alla cancellazione, dalla conferma in poi, testata e righe lasciano una copia nello storico.

---

### I totali

Imponibile, sconto, IVA e totale sono scritti in testata e li tiene il database: a ogni scrittura sulle righe si ricalcolano dal riepilogo IVA, nella stessa transazione. Nessuno li scrive a mano e non c'è un
job che li aggiorna dopo.

---

### Trasporto e pagamento

Causale, vettore, aspetto dei beni e addebito del trasporto **non stanno sull'ordine**: sono della bolla. Il costo del trasporto, se si addebita, è una riga-onere.

Modalità e termine di pagamento sono dell'ordine. Il termine decide anche come il lavoro si raggruppa a valle: ordini con termini diversi non finiscono nella stessa commessa.

---

### Quando si fattura: `fatturazione_trigger`

| Valore | Chi va in commessa |
| --- | --- |
| `CONFERMATO` | l'ordine, da confermato in poi |
| `SPEDITO` | la bolla, da quando è spedita |
| `CONSEGNATO` | la bolla, da quando è consegnata |

Se chi crea l'ordine non sceglie, vale ciò che il billing account prevede per gli ordini; se tace anche lui, `CONFERMATO`. La scelta scritta sull'ordine vince.

L'ordine non genera fatture da sé: manda righe in commessa, e da lì nascono attività e fatture.

---

### La corsia di fatturazione: `fatturazione_immediata`

Dice se l'ordine si fattura subito o nel giro differito.

| Valore | Corsia | Arriva a |
| --- | --- | --- |
| vero | immediata (lotto `GIORNALIERO`) | `DEFINITIVA`: si numera da sola |
| falso, il valore di nascita | differita (lotto `MASSIVO`) | `EMESSA`: la numerazione è un atto separato |

**Si stabilisce prima dell'invio a commessa.** Il valore si legge una volta sola, quando le righe vanno in commessa, e lì decide in quale commessa finiscono. Dopo non conta più, e la modifica è rifiutata
(`E_FATT_IMMEDIATA_NON_MODIFICABILE`). Chi cambia idea dopo usa l'emissione mirata per gruppo fatturabile.

⚠️ **Non governa il prezzo bloccato.** Sui preventivi i due valori vanno insieme; qui sono indipendenti, e vanno tenuti tali.

---

### L'azienda che emette, e chi vede l'ordine

L'azienda (`emittente_fiscale_id`) c'è sempre, ed è la chiave del perimetro. Se chi crea l'ordine non la dice, è quella predefinita dell'operatore; dev'essere comunque quella del billing account
(`E_DOC_EMITTENTE_BA_INCOERENTE`).

Le policy di riga sono due, ciascuna per la sua veste, e nessuna eredita la visibilità dell'altra:

* **l'operatore** legge e scrive gli ordini delle sue aziende;
* **il cliente** legge, senza scrivere, gli ordini dei suoi billing account **usciti dalla bozza**. Una bozza è lavoro interno.

In scrittura un guard rifiuta un ordine di un'azienda fuori dal perimetro (`E_SCOPE_EMITTENTE`), e una sessione applicativa senza utente (`E_SCOPE_SENZA_UTENTE`). Il proprietario del database è esente dalle
policy.

---

### ⚠️ Che cosa oggi non copre

* **Il segno della vendita confermata si scrive anche senza il suo verbo.** L'applicazione può scrivere direttamente le due colonne, e nessun guard le nomina: il permesso e la regola «non su un ordine annullato»
  valgono per chi passa dal verbo. È lo stesso caso della bolla. (DD-3)
* **Una bozza può diventare confermata senza il permesso di confermare.** Succede se qualcuno chiama la proiezione dell'evasione su un ordine in bozza: lo racconta
  [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione). (OR-1)
* **L'anno di un numero arrivato da fuori viene da oggi, non dalla data dell'ordine**, se chi crea l'ordine porta il numero e non l'anno. (OR-5)
* **Il registro di una utility può non essere scelto.** Se chi crea l'ordine non scrive la utility, il numero si assegna prima che il database la ricavi dal billing account: lo racconta
  [vendite.trgfn_ordini_gen_numero](/dbzero/vendite/funzioni/trgfn_ordini_gen_numero).

---

### Codici errore

I codici che la tabella solleva, per famiglia; quelli della conferma e dell'annullo stanno nella pagina del guard di transizione.

* Stato: `E_DOC_STATO_SOLO_DAL_VERBO`, `E_DOC_STATO_INIZIALE_NON_VALIDO`, `E_ORDINE_TRANSIZIONE_NON_AMMESSA`, `E_DOC_ANNULLO_CON_LEGAMI`.
* Cliente e origine: `E_ORD_CLIENTE_IMMUTABILE`, `E_DOC_CLIENTE_DIVERSO_DA_BA`, `E_DOC_EMITTENTE_BA_INCOERENTE`, `E_EMITTENTE_NON_RISOLTO`.
* Fuori bozza: `E_DOC_IDENTITA_FUORI_BOZZA`, `E_DOC_CLIENTE_FUORI_BOZZA`, `E_DOC_EMITTENTE_FUORI_BOZZA`, `E_DOC_CONDIZIONI_FUORI_BOZZA`, `E_DOC_SORGENTE_FUORI_BOZZA`, `E_DOC_CHIUSO`.
* Numero, canale, corsia: `E_CODICE_NON_MODIFICABILE`, `E_CANALE_ORIGINE_IMMUTABILE`, `E_FATT_IMMEDIATA_NON_MODIFICABILE`.
* Date: `E_DOC_DATA_OLTRE_CONSEGNA_RIGHE`.
* Cancellazione: `E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`.

---

### Test

* `db/pgtap/vendite/test-ordine-al-modello-v1.sql` — il verbo di stato, la porta, l'annullo, la proiezione.
* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario.
* `db/pgtap/vendite/test-ordini-lock-cliente.sql` — il cliente immutabile.
* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` — che cosa si cambia ancora dopo la bozza.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — cliente, ruolo e utility.
* `db/pgtap/vendite/test-sorgente-testate-ordini-contratti-v1.sql` — la provenienza.
* `db/pgtap/shop/test-negozio-freno-bolla-v1.sql` — la vendita confermata.

---

### Note di migrazione

* 2025-10-27 — le colonne del trasporto e i giorni di pagamento escono dalla testata: le prime sono della bolla.
* 2026-06-03 — introdotta la provenienza da preventivo e offerta, allora in due colonne dedicate `documento_origine_tipo` (`PREVENTIVO` / `OFFERTA`) e `documento_origine_id`, separate da
  `sorgente_*` che serviva all'idempotenza d'import.
* 2026-06-04 — il cliente diventa immutabile.
* 2026-07-27 — la corsia di fatturazione arriva su ordini, bolle e contratti; prima solo un preventivo si poteva fatturare subito (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-08-31 — il numero viene dal registro, non più dalla sequenza generica.
* 2026-10-09 — la utility diventa obbligatoria (brief-db-esecutivi-ba-coppia).
* 2026-10-25 — lo stato si scrive solo dai verbi (brief-modello-documento-vendita).
* 2026-11-06 — la provenienza passa nelle colonne `sorgente_*` del modello comune: ritirate `documento_origine_tipo` e `documento_origine_id`, e con loro gli indici `uq_ordini_v_sorgente_fk` e
  `uq_ordini_v_documento_origine_offerta`, sostituiti da `uq_ordini_v_sorgente_offerta` (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
